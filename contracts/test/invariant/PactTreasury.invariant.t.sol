// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";
import {PactTreasury} from "../../src/core/PactTreasury.sol";
import {
    IPactOrganizationRegistry
} from "../../src/interfaces/IPactOrganizationRegistry.sol";
import {TestUSDCFixture} from "../fixtures/TestUSDCFixture.sol";
import {
    PactTreasuryInvariantHandler,
    GatewayStub
} from "./PactTreasuryInvariantHandler.sol";

interface VmTestSetup {
    function prank(address) external;
    function expectRevert(bytes calldata) external;
    function expectRevert(bytes4) external;
}

/// @title PactTreasuryInvariantTest
/// @notice Stateful invariant verification for PactTreasury (M1.06).
/// forge-config: default.invariant.fail-on-revert = true
/// forge-config: default.invariant.runs = 256
/// forge-config: default.invariant.depth = 64
contract PactTreasuryInvariantTest {
    struct FuzzSelector {
        address addr;
        bytes4[] selectors;
    }

    VmTestSetup private constant vm =
        VmTestSetup(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    TestUSDCFixture private usdc;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;
    GatewayStub private gateway;
    PactTreasuryInvariantHandler private handler;

    address[] private _targetContracts;
    FuzzSelector[] private _targetSelectors;

    function targetContracts() external view returns (address[] memory) {
        return _targetContracts;
    }

    function targetSelectors() external view returns (FuzzSelector[] memory) {
        return _targetSelectors;
    }

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            address(0x1111)
        );
        gateway = new GatewayStub();

        vm.prank(address(0x1111));
        treasury.setReactiveGateway(address(gateway));

        handler = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );

        bytes4[] memory selectors = new bytes4[](13);
        selectors[0] = handler.deposit.selector;
        selectors[1] = handler.withdraw.selector;
        selectors[2] = handler.approveCommitment.selector;
        selectors[3] = handler.settleMilestone.selector;
        selectors[4] = handler.cancelCommitment.selector;
        selectors[5] = handler.reconsider.selector;
        selectors[6] = handler.toggleRole.selector;
        selectors[7] = handler.toggleOrigin.selector;
        selectors[8] = handler.toggleOrgActive.selector;
        selectors[9] = handler.toggleTokenFailure.selector;
        selectors[10] = handler.sendUnsolicitedUsdc.selector;
        selectors[11] = handler.injectOrRecoverCustodyDeficit.selector;
        selectors[12] = handler.attemptUnauthorizedCalls.selector;

        _targetContracts.push(address(handler));
        _targetSelectors.push(
            FuzzSelector({addr: address(handler), selectors: selectors})
        );
    }

    function invariant_orgAccountingMatchesIndependentGhost() public view {
        for (uint256 i = 0; i < 2; i++) {
            bytes32 orgId = handler.orgIds(i);
            (
                uint256 bal,
                uint256 res,
                uint256 avail,
                uint256 paid,
                uint256 rel
            ) = treasury.getOrgAccounting(orgId);

            (
                uint256 gBal,
                uint256 gRes,
                uint256 gPaid,
                uint256 gRel,
                ,
                ,
                ,
                ,
                ,
                ,

            ) = handler.ghostOrgs(orgId);

            assert(res <= bal);
            assert(avail == bal - res);
            assert(bal == gBal);
            assert(res == gRes);
            assert(paid == gPaid);
            assert(rel == gRel);
        }
    }

    function invariant_aggregateAccountingEqualsSumOfOrgs() public view {
        uint256 sumBal;
        uint256 sumRes;
        for (uint256 i = 0; i < 2; i++) {
            (uint256 bal, uint256 res, , , ) = treasury.getOrgAccounting(
                handler.orgIds(i)
            );
            sumBal += bal;
            sumRes += res;
        }
        assert(treasury.globalBalance() == sumBal);
        assert(treasury.globalReserved() == sumRes);
        assert(treasury.globalReserved() <= treasury.globalBalance());
        assert(treasury.globalBalance() == handler.ghostGlobalBalance());
        assert(treasury.globalReserved() == handler.ghostGlobalReserved());
    }

    function invariant_commitmentsConservationAndStatus() public view {
        uint256 totalOutstanding;
        for (uint256 i = 0; i < 2; i++) {
            bytes32 orgId = handler.orgIds(i);
            uint256 count = handler.getOrgCommitmentCount(orgId);
            uint256 orgOutstanding;
            (, uint256 orgRes, , , ) = treasury.getOrgAccounting(orgId);

            for (uint256 j = 0; j < count; j++) {
                bytes32 cid = handler.getOrgCommitmentIdAt(orgId, j);
                orgOutstanding += _verifyCommitmentAndMilestones(orgId, cid);
            }
            assert(orgOutstanding == orgRes);
            totalOutstanding += orgOutstanding;
        }
        assert(totalOutstanding == treasury.globalReserved());
    }

    function _verifyCommitmentAndMilestones(
        bytes32 orgId,
        bytes32 cid
    ) internal view returns (uint256 outstanding) {
        PactTreasuryInvariantHandler.GhostCommitment memory gc = handler
            .getGhostCommitment(orgId, cid);
        {
            (
                address rec,
                uint256 orig,
                uint256 paid,
                uint256 outst,
                uint256 rel,
                uint8 st,
                bool wasFunded
            ) = treasury.getCommitment(orgId, cid);

            assert(rec == gc.recipient);
            assert(wasFunded == gc.wasFunded);
            assert(orig == gc.originalAmount);
            assert(paid == gc.paidAmount);
            assert(rel == gc.releasedAmount);

            uint8 expectedStatus;
            if (!gc.exists) {
                expectedStatus = uint8(PactTreasury.CommitmentStatus.NONE);
            } else if (gc.cancelled || gc.tombstone) {
                expectedStatus = uint8(PactTreasury.CommitmentStatus.CANCELLED);
            } else if (!gc.wasFunded) {
                expectedStatus = uint8(
                    PactTreasury.CommitmentStatus.APPROVED_UNFUNDED
                );
            } else if (gc.paidAmount == 0) {
                expectedStatus = uint8(PactTreasury.CommitmentStatus.FUNDED);
            } else if (gc.paidAmount < gc.originalAmount) {
                expectedStatus = uint8(
                    PactTreasury.CommitmentStatus.PARTIALLY_PAID
                );
            } else {
                expectedStatus = uint8(PactTreasury.CommitmentStatus.COMPLETED);
            }
            assert(st == expectedStatus);

            if (wasFunded) {
                assert(orig == paid + outst + rel);
                outstanding = outst;
            } else {
                assert(paid == 0);
                assert(rel == 0);
                assert(outst == 0);
            }
        }

        for (uint256 s = 1; s <= gc.lastMilestoneSeq; s++) {
            PactTreasuryInvariantHandler.GhostMilestone memory gm = handler
                .getGhostMilestone(orgId, cid, s);
            if (gm.settled) {
                bytes32 mid = treasury.computeMilestoneId(cid, s);
                PactTreasury.MilestoneRecord memory mr = treasury.getMilestone(
                    orgId,
                    cid,
                    mid
                );
                assert(mr.settled);
                assert(mr.amount == gm.amount);
                assert(mr.recipient == gm.beneficiary);
            }
        }
    }

    function invariant_custodyReconciliation() public view {
        uint256 actual = treasury.actualUsdcCustody();
        uint256 gBal = treasury.globalBalance();
        uint256 gUnsol = handler.ghostUnsolicitedCustody();
        uint256 gDef = handler.ghostExternalDeficit();

        assert(actual + gDef == gBal + gUnsol);
        if (actual >= gBal) {
            assert(treasury.custodyDeficit() == 0);
            assert(treasury.unallocatedUsdcCustody() == actual - gBal);
        } else {
            assert(treasury.custodyDeficit() == gBal - actual);
            assert(treasury.unallocatedUsdcCustody() == 0);
        }
    }

    function invariant_queueStructureConsistent() public view {
        for (uint256 i = 0; i < 2; i++) {
            _verifyOrgQueue(handler.orgIds(i));
        }
    }

    function _verifyOrgQueue(bytes32 orgId) internal view {
        PactTreasury.ReconsiderationState memory rs = treasury
            .getReconsiderationState(orgId);
        {
            (
                ,
                uint256 rRem,
                uint256 rLastSeq,
                uint256 rPassEnd,
                uint256 rLiqVer,
                uint256 rPassLiqVer,
                uint256 rCompLiqVer
            ) = handler.getRefQueueMeta(orgId);

            assert(rs.count == handler.getRefQueueLength(orgId));
            assert(rs.remainingInPass == rRem);
            assert(rs.lastSequence == rLastSeq);
            assert(rs.passEndSequence == rPassEnd);
            assert(rs.liquidityVersion == rLiqVer);
            assert(rs.passLiquidityVersion == rPassLiqVer);
            assert(rs.completedLiquidityVersion == rCompLiqVer);
            assert(rs.passEndSequence <= rs.lastSequence);
            assert(rs.completedLiquidityVersion <= rs.liquidityVersion);
        }

        if (rs.count == 0) {
            assert(rs.head == bytes32(0));
            assert(rs.tail == bytes32(0));
            assert(rs.remainingInPass == 0);
        } else {
            assert(rs.head != bytes32(0));
            assert(rs.tail != bytes32(0));
            assert(rs.remainingInPass <= rs.count);
            _traverseAndVerifyLinks(orgId, rs);
        }

        // Verify no orphaned queued nodes among all org commitments
        uint256 total = handler.getOrgCommitmentCount(orgId);
        uint256 queuedCount;
        for (uint256 j = 0; j < total; j++) {
            bytes32 cid = handler.getOrgCommitmentIdAt(orgId, j);
            (bytes32 p, bytes32 n, bool q, uint256 seq) = handler
                .loadUnfundedNode(orgId, cid);
            if (q) {
                queuedCount += 1;
            } else {
                assert(p == bytes32(0));
                assert(n == bytes32(0));
                assert(seq == 0);
            }
        }
        assert(queuedCount == rs.count);
    }

    function _traverseAndVerifyLinks(
        bytes32 orgId,
        PactTreasury.ReconsiderationState memory rs
    ) internal view {
        bytes32 curr = rs.head;
        bytes32 prev = bytes32(0);
        uint256 visited;
        uint256 prevSeq;
        bool cursorSeen;
        uint256 pendingCount;
        uint256 cursorSeq;

        if (rs.scanCursor != bytes32(0)) {
            (, , bool cq, uint256 cseq) = handler.loadUnfundedNode(
                orgId,
                rs.scanCursor
            );
            assert(cq);
            cursorSeq = cseq;
        }

        while (curr != bytes32(0) && visited <= rs.count) {
            (bytes32 nPrev, bytes32 nNext, bool nQueued, uint256 nSeq) = handler
                .loadUnfundedNode(orgId, curr);
            assert(nQueued);
            assert(nPrev == prev);
            assert(nSeq > prevSeq);
            assert(curr == handler.getRefQueueAt(orgId, visited));
            (, , , , , uint8 st, ) = treasury.getCommitment(orgId, curr);
            assert(
                st == uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED)
            );

            if (curr == rs.scanCursor) {
                cursorSeen = true;
            }
            if (
                rs.remainingInPass > 0 &&
                nSeq >= cursorSeq &&
                nSeq <= rs.passEndSequence
            ) {
                pendingCount += 1;
            }

            prev = curr;
            prevSeq = nSeq;
            curr = nNext;
            visited += 1;
        }

        assert(curr == bytes32(0)); // No cycle
        assert(visited == rs.count);
        assert(prev == rs.tail);
        if (rs.scanCursor != bytes32(0)) {
            assert(cursorSeen);
        }
        if (rs.remainingInPass > 0) {
            assert(pendingCount == rs.remainingInPass);
        }
    }

    function invariant_zeroUnexpectedFailures() public view {
        uint256 total = _uf(handler.opDeposit) +
            _uf(handler.opWithdraw) +
            _uf(handler.opApproveFunded) +
            _uf(handler.opApproveUnfunded) +
            _uf(handler.opSettlePartial) +
            _uf(handler.opSettleComplete) +
            _uf(handler.opCancelFunded) +
            _uf(handler.opCancelUnfunded) +
            _uf(handler.opCancelTombstone) +
            _uf(handler.opReconsiderRejected) +
            _uf(handler.opTokenFailure) +
            _uf(handler.opDepositTokenFail) +
            _uf(handler.opWithdrawTokenFail) +
            _uf(handler.opSettleLocalTokenFail) +
            _uf(handler.opSettleRemoteTokenFail) +
            _uf(handler.opUnauthorized);
        assert(total == 0);
    }

    function invariant_unapprovedCommitmentRemainsNone() public view {
        bytes32 org0 = handler.orgIds(0);
        bytes32 absentId = treasury.computeCommitmentId(
            84532,
            address(0xA201),
            org0,
            keccak256("never-approved-or-cancelled")
        );
        assert(!handler.getGhostCommitment(org0, absentId).exists);

        (
            address rec,
            uint256 orig,
            uint256 paid,
            uint256 outst,
            uint256 rel,
            uint8 st,
            bool wf
        ) = treasury.getCommitment(org0, absentId);
        assert(st == uint8(PactTreasury.CommitmentStatus.NONE));
        assert(rec == address(0));
        assert(orig == 0 && paid == 0 && outst == 0 && rel == 0 && !wf);
        assert(!treasury.isQueuedUnfunded(org0, absentId));

        (bytes32 p, bytes32 n, bool q, uint256 seq) = handler.loadUnfundedNode(
            org0,
            absentId
        );
        assert(p == bytes32(0) && n == bytes32(0) && !q && seq == 0);

        bytes32 mid = treasury.computeMilestoneId(absentId, 1);
        assert(!treasury.getMilestone(org0, absentId, mid).settled);
    }

    function _uf(
        function() external view returns (uint256, uint256, uint256, uint256) fn
    ) internal view returns (uint256 uf) {
        (, , uf, ) = fn();
    }
}

/// @title PactTreasuryAdversarialTest
/// @notice Deterministic adversarial & active-pass mutation sequences for M106-F05, F08, F10.
contract PactTreasuryAdversarialTest {
    VmTestSetup private constant vm =
        VmTestSetup(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    address private constant PROTOCOL_ADMIN = address(0x1111);
    address private constant ADMIN = address(0xA001);
    address private constant MANAGER = address(0xA002);
    address private constant VERIFIER = address(0xA003);
    address private constant ORIGIN = address(0xA004);
    address private constant BENEFICIARY = address(0xBEEF);

    TestUSDCFixture private usdc;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;
    GatewayStub private gateway;
    bytes32 private orgId;

    event OpCoverage(
        string action,
        uint256 succeeded,
        uint256 expectedRejected,
        uint256 unexpectedFailed,
        uint256 idempotentNoOp
    );

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            PROTOCOL_ADMIN
        );
        gateway = new GatewayStub();
        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(gateway));

        orgId = registry.createOrganization("Adversarial Org", ADMIN);
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            MANAGER,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            ORIGIN,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            VERIFIER,
            IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
        );
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, 84532, ORIGIN, true);
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, 11155111, ORIGIN, true);
    }

    function _deposit(uint256 amt) internal {
        usdc.mint(ADMIN, amt);
        vm.prank(ADMIN);
        usdc.approve(address(treasury), amt);
        vm.prank(ADMIN);
        treasury.deposit(orgId, amt);
    }

    function testDeterministic_CustodyDeficitAllEntryPoints() public {
        _deposit(100_000_000);
        bytes32 p1 = keccak256("p1");
        bytes32 c1 = treasury.computeCommitmentId(84532, ORIGIN, orgId, p1);
        vm.prank(ORIGIN);
        treasury.approveCommitment(
            orgId,
            c1,
            84532,
            ORIGIN,
            p1,
            BENEFICIARY,
            50_000_000
        );

        vm.prank(address(treasury));
        usdc.transfer(address(0xDEAD), 20_000_000);
        assert(treasury.custodyDeficit() == 20_000_000);

        bytes memory deficitErr = abi.encodeWithSelector(
            PactTreasury.CustodyDeficit.selector,
            uint256(100_000_000),
            uint256(80_000_000)
        );

        vm.prank(MANAGER);
        vm.expectRevert(deficitErr);
        treasury.withdrawAvailable(orgId, BENEFICIARY, 10_000_000);

        vm.prank(VERIFIER);
        vm.expectRevert(deficitErr);
        treasury.settleMilestone(orgId, c1, 1, BENEFICIARY, 10_000_000);

        vm.prank(address(gateway));
        vm.expectRevert(deficitErr);
        treasury.settleRemoteMilestone(
            orgId,
            c1,
            1,
            BENEFICIARY,
            10_000_000,
            84532,
            ORIGIN
        );

        bytes32 p2 = keccak256("p2");
        bytes32 c2 = treasury.computeCommitmentId(84532, ORIGIN, orgId, p2);
        vm.prank(ORIGIN);
        vm.expectRevert(deficitErr);
        treasury.approveCommitment(
            orgId,
            c2,
            84532,
            ORIGIN,
            p2,
            BENEFICIARY,
            20_000_000
        );

        bytes32 p3 = keccak256("p3");
        bytes32 c3 = treasury.computeCommitmentId(84532, ORIGIN, orgId, p3);
        vm.prank(ORIGIN);
        uint8 st3 = treasury.approveCommitment(
            orgId,
            c3,
            84532,
            ORIGIN,
            p3,
            BENEFICIARY,
            80_000_000
        );
        assert(st3 == uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED));

        vm.prank(ADMIN);
        vm.expectRevert(deficitErr);
        treasury.reconsiderCommitments(orgId, 5);

        vm.prank(address(gateway));
        vm.expectRevert(deficitErr);
        treasury.reconsiderRemoteCommitments(orgId, 5);

        _deposit(10_000_000);
        assert(treasury.custodyDeficit() == 20_000_000);

        vm.prank(ADMIN);
        treasury.cancelCommitment(orgId, c1, 84532, ORIGIN, p1);
        (, uint256 resAfterCancel, , , ) = treasury.getOrgAccounting(orgId);
        assert(resAfterCancel == 0);

        usdc.mint(address(this), 20_000_000);
        usdc.transfer(address(treasury), 20_000_000);
        assert(treasury.custodyDeficit() == 0);
        assert(treasury.unallocatedUsdcCustody() == 0);

        vm.prank(MANAGER);
        treasury.withdrawAvailable(orgId, BENEFICIARY, 10_000_000);
        assert(usdc.balanceOf(BENEFICIARY) == 10_000_000);
    }

    function testDeterministic_ZeroFunded26ItemContinuation() public {
        for (uint256 i = 0; i < 25; i++) {
            bytes32 p = keccak256(abi.encode("big", i));
            bytes32 cid = treasury.computeCommitmentId(84532, ORIGIN, orgId, p);
            vm.prank(ORIGIN);
            treasury.approveCommitment(
                orgId,
                cid,
                84532,
                ORIGIN,
                p,
                BENEFICIARY,
                100_000_000
            );
        }

        bytes32 p26 = keccak256("small-26");
        bytes32 cid26 = treasury.computeCommitmentId(84532, ORIGIN, orgId, p26);
        vm.prank(ORIGIN);
        treasury.approveCommitment(
            orgId,
            cid26,
            84532,
            ORIGIN,
            p26,
            BENEFICIARY,
            10_000_000
        );

        _deposit(10_000_000);

        vm.prank(address(gateway));
        (uint256 s1, uint256 f1, bool cont1) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        assert(s1 == 25);
        assert(f1 == 0);
        assert(cont1);

        vm.prank(address(gateway));
        (uint256 s2, uint256 f2, bool cont2) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        assert(s2 == 1);
        assert(f2 == 1);
        assert(!cont2);
        assert(!treasury.isQueuedUnfunded(orgId, cid26));
        assert(treasury.getReconsiderationState(orgId).count == 25);
    }

    function testDeterministic_ActivePassQueueMutations() public {
        PactTreasuryInvariantHandler h = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );
        bytes32 o0 = h.orgIds(0);

        // Queue 4 unfunded commitments: [0]=50, [1]=50, [2]=50, [3]=50
        h.approveCommitment(0, 0, 0, 49_999_999, false);
        h.approveCommitment(0, 0, 0, 49_999_999, false);
        h.approveCommitment(0, 0, 0, 49_999_999, false);
        h.approveCommitment(0, 0, 0, 49_999_999, false);

        // Deposit 10 USDC (insufficient for 50 USDC), start active pass scanning 2 items
        h.deposit(0, 9_999_999);
        h.reconsider(0, 1, false); // maxScan=2 -> scans [0],[1], funds 0, cursor at [2], rem=2
        assert(treasury.getReconsiderationState(o0).remainingInPass == 2);
        assert(
            treasury.getReconsiderationState(o0).scanCursor ==
                h.getOrgCommitmentIdAt(o0, 2)
        );

        // 1. Remove already-inspected node [0] (head) during active pass
        h.cancelCommitment(0, 0, false, false);
        assert(treasury.getReconsiderationState(o0).remainingInPass == 2);
        assert(
            treasury.getReconsiderationState(o0).head ==
                h.getOrgCommitmentIdAt(o0, 1)
        );

        // 2. Remove current scanCursor [2] during active pass
        h.cancelCommitment(0, 2, false, false);
        assert(treasury.getReconsiderationState(o0).remainingInPass == 1);
        assert(
            treasury.getReconsiderationState(o0).scanCursor ==
                h.getOrgCommitmentIdAt(o0, 3)
        );

        // 3. Append new unfunded commitment [4] (20 USDC > 10 USDC avail) during active pass
        h.approveCommitment(0, 0, 0, 19_999_999, false);
        assert(treasury.getReconsiderationState(o0).count == 3); // [1],[3],[4]
        assert(treasury.getReconsiderationState(o0).remainingInPass == 1);

        // 4. Remove pending tail [4] during active pass, then re-append [5] (20 USDC)
        h.cancelCommitment(0, 4, false, false);
        h.approveCommitment(0, 0, 0, 19_999_999, false);

        // 5. Additional deposit + funded commitment cancellation releasing liquidity mid-pass
        h.deposit(0, 39_999_999); // +40 USDC -> avail = 50 USDC
        h.approveCommitment(0, 0, 0, 9_999_999, false); // funded [6] 10 USDC -> avail = 40 USDC
        h.cancelCommitment(0, 6, false, false); // releases 10 USDC -> avail = 50 USDC

        // 6. Finish active pass (maxScan=1 -> inspects [3]=50 USDC -> funds [3]!)
        h.reconsider(0, 0, false); // scanSeed=0 -> maxScan=1
        assert(
            h.getGhostCommitment(o0, h.getOrgCommitmentIdAt(o0, 3)).wasFunded
        );
        assert(treasury.getReconsiderationState(o0).remainingInPass == 0);
        assert(h.getRefQueueLength(o0) == treasury.getReconsiderationState(o0).count);
    }

    function testDeterministic_AllTransitionsAndCoverage() public {
        PactTreasuryInvariantHandler h = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );

        // 1. Deposits & Withdrawals across 2 orgs
        h.deposit(0, 99_999_999); // 100 USDC
        h.deposit(1, 49_999_999); // 50 USDC
        h.withdraw(0, 0, 9_999_999); // 10 USDC -> Org 0 bal = 90 USDC

        // 2. Funded & Unfunded approvals + duplicate + conflict
        h.approveCommitment(0, 0, 0, 59_999_999, false); // id 0: 60 USDC funded
        h.approveCommitment(0, 1, 1, 79_999_999, false); // id 1: 80 USDC unfunded
        h.approveCommitment(0, 0, 0, 0, true); // duplicate funded
        h.approveCommitment(0, 0, 0, 1, true); // conflicting funded

        // 3. Local partial, duplicate partial, conflicting milestones, remote complete, duplicate complete
        h.settleMilestone(0, 0, 19_999_999, false, 0); // local partial 20 USDC (seq 1)
        h.settleMilestone(0, 0, 0, true, 4); // remote duplicate replay on seq 1
        h.settleMilestone(0, 0, 0, true, 1); // conflicting amount on seq 1 -> ConflictingMilestone
        h.settleMilestone(0, 0, 0, false, 2); // conflicting beneficiary on seq 1 -> ConflictingMilestone
        h.settleMilestone(0, 0, 3, true, 0); // remote complete remaining 40 USDC (seq 2)
        h.settleMilestone(0, 0, 0, false, 4); // local duplicate complete no-op on seq 2

        // 4. Local & Remote funded cancellations + partial cancel + duplicate
        h.approveCommitment(0, 2, 2, 9_999_999, false); // id 2: 10 USDC funded
        h.cancelCommitment(0, 2, false, false); // local cancel funded
        h.cancelCommitment(0, 2, true, false); // duplicate cancel no-op

        h.approveCommitment(0, 0, 2, 19_999_999, false); // id 3: 20 USDC funded
        h.settleMilestone(0, 3, 10_000_000, true, 0); // remote partial 10_000_001
        h.cancelCommitment(0, 3, true, false); // remote cancel partially paid

        // 5. Unfunded cancel & tombstone + late approval rejection
        h.cancelCommitment(0, 1, true, false); // cancel unfunded
        h.cancelCommitment(0, 0, false, true); // tombstone (id 4)
        h.approveCommitment(0, 0, 4, 1, true); // late approval after tombstone

        // 6. Local & remote reconsideration + zero-funded advance + completed pass + no-op
        h.approveCommitment(1, 1, 0, 89_999_999, false); // 90 USDC unfunded
        h.deposit(1, 49_999_999); // +50 USDC -> bal 100
        h.reconsider(1, 5, false); // local reconsider productive

        h.approveCommitment(1, 2, 1, 79_999_999, false); // 80 USDC unfunded
        h.deposit(1, 79_999_999); // +80 USDC -> avail 90
        h.reconsider(1, 5, true); // remote reconsider productive
        h.reconsider(1, 5, true); // remote reconsider idempotent no-op

        // 7. Token failure injection & recovery
        h.toggleTokenFailure(true, true);
        h.deposit(0, 1_000_000); // expected rejected ERC20TransferFromFailed
        h.withdraw(0, 0, 1_000_000); // expected rejected ERC20TransferFailed
        h.toggleTokenFailure(false, false);
        h.deposit(0, 999_999); // recovery succeeds

        // 8. Custody deficit, unsolicited, role/origin/org toggles + restore + unauthorized
        h.injectOrRecoverCustodyDeficit(true, 10_000_000);
        h.withdraw(0, 0, 1_000_000); // expected rejected CustodyDeficit
        h.injectOrRecoverCustodyDeficit(false, 10_000_000);
        h.sendUnsolicitedUsdc(5_000_000);

        h.toggleRole(0, 0); // revoke manager
        h.withdraw(0, 0, 1_000_000); // rejected UnauthorizedRole
        h.toggleRole(0, 0); // restore manager

        h.toggleOrigin(0, 1); // revoke eth origin
        h.approveCommitment(0, 1, 0, 1_000_000, false); // rejected UnauthorizedOrigin
        h.toggleOrigin(0, 1); // restore eth origin

        h.toggleOrgActive(0); // deactivate org 0
        h.deposit(0, 1_000_000); // rejected OrganizationNotActive
        h.toggleOrgActive(0); // reactivate org 0

        h.attemptUnauthorizedCalls(1);

        _assertAndEmit("deposit", h.opDeposit, true, true, false);
        _assertAndEmit("withdraw", h.opWithdraw, true, true, false);
        _assertAndEmit("approveFunded", h.opApproveFunded, true, true, true);
        _assertAndEmit("approveUnfunded", h.opApproveUnfunded, true, false, false);
        _assertAndEmit("settlePartial", h.opSettlePartial, true, true, false);
        _assertAndEmit("settleComplete", h.opSettleComplete, true, false, true);
        _assertAndEmit("cancelFunded", h.opCancelFunded, true, false, true);
        _assertAndEmit("cancelUnfunded", h.opCancelUnfunded, true, false, false);
        _assertAndEmit("cancelTombstone", h.opCancelTombstone, true, false, false);
        _assertAndEmit("reconsiderProductive", h.opReconsiderProductive, true, false, false);
        _assertAndEmit("reconsiderNoOp", h.opReconsiderNoOp, false, false, true);
        _assertAndEmit("tokenFailure", h.opTokenFailure, true, true, false);
        _assertAndEmit("depositTokenFail", h.opDepositTokenFail, false, true, false);
        _assertAndEmit("withdrawTokenFail", h.opWithdrawTokenFail, false, true, false);
        _assertAndEmit("unsolicited", h.opUnsolicited, true, false, false);
        _assertAndEmit("deficitInject", h.opDeficitInject, true, false, false);
        _assertAndEmit("deficitRecover", h.opDeficitRecover, true, false, false);
        _assertAndEmit("unauthorized", h.opUnauthorized, false, true, false);

        (uint256 cfS, , , ) = h.opCancelFunded();
        assert(cfS == 2);
    }

    function testDeterministic_FailedSettlementAndRecovery() public {
        PactTreasuryInvariantHandler h = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );
        bytes32 o0 = h.orgIds(0);
        address ben0 = h.beneficiaries(0);

        h.deposit(0, 99_999_999); // 100 USDC
        h.approveCommitment(0, 0, 0, 59_999_999, false); // 60 USDC funded
        bytes32 cid = h.getOrgCommitmentIdAt(o0, 0);

        // Force outgoing token failure
        h.toggleTokenFailure(true, false);

        // Local settlement fails atomically
        h.settleMilestone(0, 0, 19_999_999, false, 0);
        (, uint256 erLocal, uint256 ufLocal, ) = h.opSettleLocalTokenFail();
        assert(erLocal == 1 && ufLocal == 0);
        assert(usdc.balanceOf(ben0) == 0);
        {
            (uint256 b1, uint256 r1, , uint256 p1, ) = treasury
                .getOrgAccounting(o0);
            assert(b1 == 100_000_000 && r1 == 60_000_000 && p1 == 0);
        }

        // Remote settlement fails atomically
        h.settleMilestone(0, 0, 19_999_999, true, 0);
        (, uint256 erRem1, uint256 ufRem1, ) = h.opSettleRemoteTokenFail();
        assert(erRem1 == 1 && ufRem1 == 0);
        assert(usdc.balanceOf(ben0) == 0);

        // Restore normal token behavior and retry local partial settlement (20 USDC)
        h.toggleTokenFailure(false, false);
        h.settleMilestone(0, 0, 19_999_999, false, 0);
        assert(usdc.balanceOf(ben0) == 20_000_000);
        {
            (uint256 b2, uint256 r2, , uint256 p2, ) = treasury
                .getOrgAccounting(o0);
            assert(b2 == 80_000_000 && r2 == 40_000_000 && p2 == 20_000_000);
        }

        // Replay local partial settlement -> no duplicate payment
        h.settleMilestone(0, 0, 0, false, 4);
        assert(usdc.balanceOf(ben0) == 20_000_000);

        // Force outgoing failure on remote complete settlement, then recover & replay
        h.toggleTokenFailure(true, false);
        h.settleMilestone(0, 0, 3, true, 0);
        (, uint256 erRem2, , ) = h.opSettleRemoteTokenFail();
        assert(erRem2 == 2);
        assert(usdc.balanceOf(ben0) == 20_000_000);

        h.toggleTokenFailure(false, false);
        h.settleMilestone(0, 0, 3, true, 0); // remote complete (40 USDC)
        assert(usdc.balanceOf(ben0) == 60_000_000);
        {
            (uint256 b3, uint256 r3, , uint256 p3, ) = treasury
                .getOrgAccounting(o0);
            assert(b3 == 40_000_000 && r3 == 0 && p3 == 60_000_000);
        }
        (, , , , , uint8 stFinal, ) = treasury.getCommitment(o0, cid);
        assert(stFinal == uint8(PactTreasury.CommitmentStatus.COMPLETED));

        // Replay remote complete settlement -> idempotent no-op
        h.settleMilestone(0, 0, 0, true, 4);
        assert(usdc.balanceOf(ben0) == 60_000_000);
        emit OpCoverage("settleLocalTokenFail", 0, 1, 0, 0);
        emit OpCoverage("settleRemoteTokenFail", 0, 2, 0, 0);
    }

    function testDeterministic_PermissionAndOrgRecoveryJourneys() public {
        PactTreasuryInvariantHandler h = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );
        bytes32 o0 = h.orgIds(0);
        address ben0 = h.beneficiaries(0);

        h.deposit(0, 99_999_999); // 100 USDC

        // 1. Treasury manager revoke -> reject -> restore -> succeed
        h.toggleRole(0, 0); // revoke manager
        h.withdraw(0, 0, 9_999_999);
        assert(treasury.availableFunds(o0) == 100_000_000);
        h.toggleRole(0, 0); // restore manager
        h.withdraw(0, 0, 9_999_999); // 10 USDC withdrawn
        assert(treasury.availableFunds(o0) == 90_000_000);
        assert(usdc.balanceOf(ben0) == 10_000_000);

        // 2. Governance executor revoke -> reject -> restore -> succeed
        h.toggleRole(0, 1); // revoke executor
        h.approveCommitment(0, 0, 0, 29_999_999, false);
        assert(treasury.availableFunds(o0) == 90_000_000);
        h.toggleRole(0, 1); // restore executor
        h.approveCommitment(0, 0, 0, 29_999_999, false); // 30 USDC funded
        (, uint256 resAfterApp, uint256 availAfterApp, , ) = treasury
            .getOrgAccounting(o0);
        assert(resAfterApp == 30_000_000 && availAfterApp == 60_000_000);

        // 3. Milestone verifier revoke -> reject -> restore -> succeed
        h.toggleRole(0, 2); // revoke verifier
        h.settleMilestone(0, 0, 9_999_998, false, 0);
        assert(usdc.balanceOf(ben0) == 10_000_000);
        h.toggleRole(0, 2); // restore verifier
        h.settleMilestone(0, 0, 9_999_998, false, 0); // 9_999_999 settled (9_999_998%3 != 0)
        assert(usdc.balanceOf(ben0) == 19_999_999);
        (uint256 balAfterSet, uint256 resAfterSet, , , ) = treasury
            .getOrgAccounting(o0);
        assert(balAfterSet == 80_000_001 && resAfterSet == 20_000_001);

        // 4. Origin deauthorize -> reject remote approval -> reauthorize -> remote approval & settlement succeed
        h.toggleOrigin(0, 1); // revoke eth origin
        h.approveCommitment(0, 1, 0, 9_999_999, false);
        h.toggleOrigin(0, 1); // restore eth origin
        h.approveCommitment(0, 1, 0, 9_999_999, false); // 10 USDC funded via eth
        h.settleMilestone(0, 1, 3, true, 0); // remote complete 10 USDC
        assert(usdc.balanceOf(ben0) == 29_999_999);

        // 5. Organization deactivate -> reject deposit/withdraw/approve/settle/cancel/reconsider -> reactivate -> succeed
        h.toggleOrgActive(0); // deactivate
        h.deposit(0, 9_999_999);
        h.withdraw(0, 0, 4_999_999);
        h.approveCommitment(0, 0, 0, 4_999_999, false);
        h.settleMilestone(0, 0, 3, false, 0);
        h.cancelCommitment(0, 0, false, false);
        h.reconsider(0, 1, false);
        (uint256 balInact, uint256 resInact, , , ) = treasury.getOrgAccounting(
            o0
        );
        assert(balInact == 70_000_001 && resInact == 20_000_001);

        h.toggleOrgActive(0); // reactivate
        h.settleMilestone(0, 0, 3, false, 0); // complete remaining 20_000_001
        assert(usdc.balanceOf(ben0) == 50_000_000);
        (uint256 balFinal, uint256 resFinal, , uint256 paidFinal, ) = treasury
            .getOrgAccounting(o0);
        assert(
            balFinal == 50_000_000 &&
                resFinal == 0 &&
                paidFinal == 40_000_000
        );
    }

    function _assertAndEmit(
        string memory name,
        function() external view returns (uint256, uint256, uint256, uint256) fn,
        bool reqSucc,
        bool reqRej,
        bool reqNoOp
    ) internal {
        (uint256 s, uint256 er, uint256 uf, uint256 noOp) = fn();
        assert(uf == 0);
        if (reqSucc) assert(s > 0);
        if (reqRej) assert(er > 0);
        if (reqNoOp) assert(noOp > 0);
        emit OpCoverage(name, s, er, uf, noOp);
    }
}
