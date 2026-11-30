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

interface VmGas {
    function prank(address) external;
}

contract GasGatewayStub {
    function ping() external pure returns (bool) {
        return true;
    }
}

abstract contract PactTreasuryGasBase {
    VmGas internal constant vm =
        VmGas(address(uint160(uint256(keccak256("hevm cheat code")))));

    address internal constant PROTOCOL_ADMIN = address(0x1111);
    address internal constant ADMIN = address(0xA001);
    address internal constant ORIGIN = address(0xA004);
    address internal constant BENEFICIARY = address(0xBEEF);

    TestUSDCFixture internal usdc;
    PactOrganizationRegistry internal registry;
    PactTreasury internal treasury;
    GasGatewayStub internal gateway;
    bytes32 internal orgId;

    event ScenarioGas(string scenario, bool reverted, uint256 gasUsed);

    function _initTreasury() internal {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            PROTOCOL_ADMIN
        );
        gateway = new GasGatewayStub();
        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(gateway));

        orgId = registry.createOrganization("Gas Profile Org", ADMIN);
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            ORIGIN,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );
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

    function _enqueueCommitments(
        bytes32 tag,
        uint256 count,
        uint256 amount
    ) internal returns (bytes32[] memory cids) {
        cids = new bytes32[](count);
        for (uint256 i = 0; i < count; i++) {
            bytes32 p = keccak256(abi.encode(tag, i));
            bytes32 cid = treasury.computeCommitmentId(
                11155111,
                ORIGIN,
                orgId,
                p
            );
            cids[i] = cid;
            vm.prank(address(gateway));
            treasury.approveCommitment(
                orgId,
                cid,
                11155111,
                ORIGIN,
                p,
                BENEFICIARY,
                amount
            );
        }
    }
}

/// @title PactTreasuryGasProfileTest
/// @notice Historical same-transaction M107-P03 scenario-specific local gas measurements (preserved with full assertions).
contract PactTreasuryGasProfileTest is PactTreasuryGasBase {
    function setUp() public {
        _initTreasury();
    }

    function testGasProfile_RemoteApprovalSettlementAndCancellation() public {
        _deposit(200_000_000);
        uint8 st;

        // 1. Funded remote approval (same-tx after deposit)
        bytes32 p1 = keccak256("gas-p1");
        bytes32 c1 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p1);
        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        st = treasury.approveCommitment(
            orgId,
            c1,
            11155111,
            ORIGIN,
            p1,
            BENEFICIARY,
            60_000_000
        );
        emit ScenarioGas("approveRemote_funded_cold", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.FUNDED));

        // 2. Unfunded remote approval (same-tx queue head)
        bytes32 p2 = keccak256("gas-p2");
        bytes32 c2 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p2);
        vm.prank(address(gateway));
        g0 = gasleft();
        st = treasury.approveCommitment(
            orgId,
            c2,
            11155111,
            ORIGIN,
            p2,
            BENEFICIARY,
            500_000_000
        );
        emit ScenarioGas("approveRemote_unfunded_cold", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED));
        assert(treasury.isQueuedUnfunded(orgId, c2));

        // 3. Partial remote settlement (first transfer to beneficiary)
        vm.prank(address(gateway));
        g0 = gasleft();
        st = treasury.settleRemoteMilestone(
            orgId,
            c1,
            1,
            BENEFICIARY,
            20_000_000,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("settleRemote_partial_cold", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.PARTIALLY_PAID));
        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);

        // 4. Duplicate remote settlement (idempotent no-op)
        vm.prank(address(gateway));
        g0 = gasleft();
        st = treasury.settleRemoteMilestone(
            orgId,
            c1,
            1,
            BENEFICIARY,
            20_000_000,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("settleRemote_duplicate_noop", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.PARTIALLY_PAID));
        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);

        // 5. Conflicting remote settlement (verifies exact ConflictingMilestone selector)
        vm.prank(address(gateway));
        g0 = gasleft();
        try
            treasury.settleRemoteMilestone(
                orgId,
                c1,
                1,
                BENEFICIARY,
                25_000_000,
                11155111,
                ORIGIN
            )
        {
            assert(false);
        } catch (bytes memory reason) {
            emit ScenarioGas(
                "settleRemote_conflicting_revert",
                true,
                g0 - gasleft()
            );
            assert(reason.length >= 4);
            assert(
                bytes4(reason) == PactTreasury.ConflictingMilestone.selector
            );
        }

        // 6. Complete remote settlement (warm beneficiary)
        vm.prank(address(gateway));
        g0 = gasleft();
        st = treasury.settleRemoteMilestone(
            orgId,
            c1,
            2,
            BENEFICIARY,
            40_000_000,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("settleRemote_complete_warm", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.COMPLETED));
        assert(usdc.balanceOf(BENEFICIARY) == 60_000_000);

        // 7. Funded unpaid cancellation
        bytes32 p3 = keccak256("gas-p3");
        bytes32 c3 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p3);
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            c3,
            11155111,
            ORIGIN,
            p3,
            BENEFICIARY,
            30_000_000
        );
        vm.prank(address(gateway));
        g0 = gasleft();
        st = treasury.cancelRemoteCommitment(
            orgId,
            c3,
            11155111,
            ORIGIN,
            p3,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("cancelRemote_funded_unpaid", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.CANCELLED));

        // 8. Partially paid cancellation
        bytes32 p4 = keccak256("gas-p4");
        bytes32 c4 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p4);
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            c4,
            11155111,
            ORIGIN,
            p4,
            BENEFICIARY,
            30_000_000
        );
        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId,
            c4,
            1,
            BENEFICIARY,
            10_000_000,
            11155111,
            ORIGIN
        );
        vm.prank(address(gateway));
        g0 = gasleft();
        st = treasury.cancelRemoteCommitment(
            orgId,
            c4,
            11155111,
            ORIGIN,
            p4,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("cancelRemote_partially_paid", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.CANCELLED));
        (, uint256 resAfter8, , uint256 paidAfter8, uint256 relAfter8) = treasury
            .getOrgAccounting(orgId);
        assert(resAfter8 == 0);
        assert(paidAfter8 == 70_000_000);
        assert(relAfter8 == 50_000_000);

        // 9. Unfunded cancellation
        vm.prank(address(gateway));
        g0 = gasleft();
        st = treasury.cancelRemoteCommitment(
            orgId,
            c2,
            11155111,
            ORIGIN,
            p2,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("cancelRemote_unfunded", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.CANCELLED));
        assert(!treasury.isQueuedUnfunded(orgId, c2));

        // 10. Cancellation tombstone creation
        bytes32 p5 = keccak256("gas-p5");
        bytes32 c5 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p5);
        vm.prank(address(gateway));
        g0 = gasleft();
        st = treasury.cancelRemoteCommitment(
            orgId,
            c5,
            11155111,
            ORIGIN,
            p5,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("cancelRemote_tombstone", false, g0 - gasleft());
        assert(st == uint8(PactTreasury.CommitmentStatus.CANCELLED));
    }

    function testGasProfile_Reconsideration25AffordableAndSkippedAndMixed()
        public
    {
        // A. 25 affordable commitments (same-tx after enqueue)
        _enqueueCommitments("aff", 25, 1_000_000);
        _deposit(25_000_000);
        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        (uint256 sA, uint256 fA, bool contA) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas("reconsiderRemote_25_affordable", false, g0 - gasleft());
        assert(sA == 25 && fA == 25 && !contA);

        // B. 25 unaffordable commitments + 1 small 26th -> 25 skipped (zero-funded continuation)
        _enqueueCommitments("skip", 25, 100_000_000);
        _enqueueCommitments("mixed-26", 1, 5_000_000);
        _deposit(5_000_000);

        vm.prank(address(gateway));
        g0 = gasleft();
        (uint256 sB, uint256 fB, bool contB) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas(
            "reconsiderRemote_25_unaffordable_cont",
            false,
            g0 - gasleft()
        );
        assert(sB == 25 && fB == 0 && contB);

        // C. Continuation funding 26th
        vm.prank(address(gateway));
        g0 = gasleft();
        (uint256 sC, uint256 fC, bool contC) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas(
            "reconsiderRemote_1_affordable_cont",
            false,
            g0 - gasleft()
        );
        assert(sC == 1 && fC == 1 && !contC);
    }
}

/// @notice Fresh-transaction cold-storage measurement: 25 affordable commitments.
contract PactTreasuryGasProfile_FreshReconsider25AffordableTest is
    PactTreasuryGasBase
{
    function setUp() public {
        _initTreasury();
        _enqueueCommitments("fresh-aff", 25, 1_000_000);
        _deposit(25_000_000);
    }

    function testGas_FreshTx_Reconsider25Affordable() public {
        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        (uint256 scanned, uint256 funded, bool cont) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas(
            "freshTx_reconsiderRemote_25_affordable",
            false,
            g0 - gasleft()
        );

        assert(scanned == 25 && funded == 25 && !cont);
        (, uint256 reserved, uint256 available, , ) = treasury.getOrgAccounting(
            orgId
        );
        assert(reserved == 25_000_000 && available == 0);
        assert(treasury.getReconsiderationState(orgId).count == 0);
    }
}

/// @notice Fresh-transaction cold-storage measurement: 25 unaffordable commitments + 26th remaining.
contract PactTreasuryGasProfile_FreshReconsider25UnaffordableTest is
    PactTreasuryGasBase
{
    function setUp() public {
        _initTreasury();
        _enqueueCommitments("fresh-skip", 25, 100_000_000);
        _enqueueCommitments("fresh-tail", 1, 5_000_000);
        _deposit(5_000_000);
    }

    function testGas_FreshTx_Reconsider25Unaffordable() public {
        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        (uint256 scanned, uint256 funded, bool cont) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas(
            "freshTx_reconsiderRemote_25_unaffordable_cont",
            false,
            g0 - gasleft()
        );

        assert(scanned == 25 && funded == 0 && cont);
        (, uint256 reserved, uint256 available, , ) = treasury.getOrgAccounting(
            orgId
        );
        assert(reserved == 0 && available == 5_000_000);
        PactTreasury.ReconsiderationState memory rs = treasury
            .getReconsiderationState(orgId);
        assert(rs.scanCursor != bytes32(0) && rs.count == 26 && rs.remainingInPass == 1);
    }
}

/// @notice Fresh-transaction cold-storage measurement: single batch with both funded and skipped commitments.
contract PactTreasuryGasProfile_FreshReconsiderMixedTest is
    PactTreasuryGasBase
{
    function setUp() public {
        _initTreasury();
        for (uint256 i = 0; i < 25; i++) {
            bytes32 p = keccak256(abi.encode("fresh-mix", i));
            bytes32 cid = treasury.computeCommitmentId(
                11155111,
                ORIGIN,
                orgId,
                p
            );
            // Interleave 5 affordable (1_000_000) and 20 unaffordable (100_000_000) commitments.
            uint256 amt = (i % 5 == 0) ? 1_000_000 : 100_000_000;
            vm.prank(address(gateway));
            treasury.approveCommitment(
                orgId,
                cid,
                11155111,
                ORIGIN,
                p,
                BENEFICIARY,
                amt
            );
        }
        _deposit(6_000_000);
    }

    function testGas_FreshTx_ReconsiderMixed() public {
        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        (uint256 scanned, uint256 funded, bool cont) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas(
            "freshTx_reconsiderRemote_25_mixed",
            false,
            g0 - gasleft()
        );

        assert(scanned == 25 && funded == 5 && !cont);
        (, uint256 reserved, uint256 available, , ) = treasury.getOrgAccounting(
            orgId
        );
        assert(reserved == 5_000_000 && available == 1_000_000);
        assert(treasury.getReconsiderationState(orgId).count == 20);
    }
}

/// @notice Fresh-transaction cold-storage measurements for active-pass queue mutations and continuation.
contract PactTreasuryGasProfile_ActivePassMutationsTest is
    PactTreasuryGasBase
{
    bytes32 private fundedCid;
    bytes32 private fundedProp;
    bytes32 private cursorCid;
    bytes32 private cursorProp;
    bytes32 private tailCid;

    function setUp() public {
        _initTreasury();
        // Fund one 50_000_000 commitment first so later cancellation can release liquidity.
        _deposit(50_000_000);
        fundedProp = keccak256("active-funded");
        fundedCid = treasury.computeCommitmentId(
            11155111,
            ORIGIN,
            orgId,
            fundedProp
        );
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            fundedCid,
            11155111,
            ORIGIN,
            fundedProp,
            BENEFICIARY,
            50_000_000
        );

        // Enqueue 3 unfunded commitments: item 0 (100M, skipped), item 1 (cursor, 100M), item 2 (tail, 50M).
        _enqueueCommitments("active-head", 1, 100_000_000);
        cursorProp = keccak256(abi.encode("active-cursor", uint256(0)));
        cursorCid = treasury.computeCommitmentId(
            11155111,
            ORIGIN,
            orgId,
            cursorProp
        );
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            cursorCid,
            11155111,
            ORIGIN,
            cursorProp,
            BENEFICIARY,
            100_000_000
        );
        bytes32[] memory tails = _enqueueCommitments(
            "active-tail",
            1,
            50_000_000
        );
        tailCid = tails[0];

        // Start an active pass by scanning 1 item (advances cursor to cursorCid, remainingInPass == 2).
        _deposit(1_000_000);
        vm.prank(address(gateway));
        (uint256 s0, uint256 f0, bool cont0) = treasury
            .reconsiderRemoteCommitments(orgId, 1);
        assert(s0 == 1 && f0 == 0 && cont0);
    }

    function testGas_FreshTx_ActivePassCursorRemoval() public {
        PactTreasury.ReconsiderationState memory beforeState = treasury
            .getReconsiderationState(orgId);
        assert(
            beforeState.remainingInPass > 0 &&
                beforeState.scanCursor == cursorCid
        );

        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        uint8 st = treasury.cancelRemoteCommitment(
            orgId,
            cursorCid,
            11155111,
            ORIGIN,
            cursorProp,
            11155111,
            ORIGIN
        );
        emit ScenarioGas(
            "freshTx_activePass_cursorRemoval",
            false,
            g0 - gasleft()
        );

        assert(st == uint8(PactTreasury.CommitmentStatus.CANCELLED));
        PactTreasury.ReconsiderationState memory afterState = treasury
            .getReconsiderationState(orgId);
        assert(afterState.scanCursor == tailCid);
        assert(afterState.count == 2);
        assert(afterState.remainingInPass == 1);
    }

    function testGas_FreshTx_ActivePassCancellationReleasesLiquidity() public {
        uint256 verBefore = treasury
            .getReconsiderationState(orgId)
            .liquidityVersion;

        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        uint8 st = treasury.cancelRemoteCommitment(
            orgId,
            fundedCid,
            11155111,
            ORIGIN,
            fundedProp,
            11155111,
            ORIGIN
        );
        emit ScenarioGas(
            "freshTx_activePass_cancelReleasesLiquidity",
            false,
            g0 - gasleft()
        );

        assert(st == uint8(PactTreasury.CommitmentStatus.CANCELLED));
        (, uint256 reserved, uint256 available, , uint256 totalReleased) = treasury
            .getOrgAccounting(orgId);
        assert(reserved == 0 && available == 51_000_000 && totalReleased == 50_000_000);
        assert(
            treasury.getReconsiderationState(orgId).liquidityVersion ==
                verBefore + 1
        );
    }
}

/// @notice Fresh-transaction cold-storage measurement: continuation following active-pass mutation.
contract PactTreasuryGasProfile_FreshContinuationAfterMutationTest is
    PactTreasuryGasBase
{
    bytes32 private tailCid;

    function setUp() public {
        _initTreasury();
        _deposit(50_000_000);
        bytes32 fundedProp = keccak256("mut-funded");
        bytes32 fundedCid = treasury.computeCommitmentId(
            11155111,
            ORIGIN,
            orgId,
            fundedProp
        );
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            fundedCid,
            11155111,
            ORIGIN,
            fundedProp,
            BENEFICIARY,
            50_000_000
        );

        _enqueueCommitments("mut-head", 1, 100_000_000);
        bytes32 cursorProp = keccak256("mut-cursor");
        bytes32 cursorCid = treasury.computeCommitmentId(
            11155111,
            ORIGIN,
            orgId,
            cursorProp
        );
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            cursorCid,
            11155111,
            ORIGIN,
            cursorProp,
            BENEFICIARY,
            100_000_000
        );
        bytes32[] memory tails = _enqueueCommitments("mut-tail", 1, 50_000_000);
        tailCid = tails[0];

        _deposit(1_000_000);
        vm.prank(address(gateway));
        (uint256 s0, uint256 f0, bool cont0) = treasury
            .reconsiderRemoteCommitments(orgId, 1);
        assert(s0 == 1 && f0 == 0 && cont0);

        // Mutate active pass in setUp(): remove cursor item and release 50M liquidity.
        vm.prank(address(gateway));
        treasury.cancelRemoteCommitment(
            orgId,
            cursorCid,
            11155111,
            ORIGIN,
            cursorProp,
            11155111,
            ORIGIN
        );
        vm.prank(address(gateway));
        treasury.cancelRemoteCommitment(
            orgId,
            fundedCid,
            11155111,
            ORIGIN,
            fundedProp,
            11155111,
            ORIGIN
        );
    }

    function testGas_FreshTx_ContinuationAfterActivePassMutation() public {
        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        (uint256 scanned, uint256 funded, bool cont) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas(
            "freshTx_activePass_continuationAfterMutation",
            false,
            g0 - gasleft()
        );

        assert(scanned == 1 && funded == 1 && cont);
        (, , , , , uint8 tailStatus, bool tailFunded) = treasury.getCommitment(
            orgId,
            tailCid
        );
        assert(
            tailStatus == uint8(PactTreasury.CommitmentStatus.FUNDED) &&
                tailFunded
        );
    }
}
