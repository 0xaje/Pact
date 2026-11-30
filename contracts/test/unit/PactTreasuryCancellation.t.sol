// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";

import {
    PactTreasury
} from "../../src/core/PactTreasury.sol";

import {
    IPactOrganizationRegistry
} from "../../src/interfaces/IPactOrganizationRegistry.sol";

import {
    TestUSDCFixture
} from "../fixtures/TestUSDCFixture.sol";

import {
    SafeERC20Minimal
} from "../../src/interfaces/IERC20Minimal.sol";

interface VmCancellation {
    struct Log {
        bytes32[] topics;
        bytes data;
        address emitter;
    }

    function recordLogs() external;
    function getRecordedLogs()
        external returns (Log[] memory);

    function prank(address) external;
    function expectRevert(bytes4) external;
    function expectRevert(bytes calldata) external;
}

contract CancellationGatewayFixture {}

contract PactTreasuryCancellationTest {
    VmCancellation private constant vm =
        VmCancellation(
            address(uint160(uint256(
                keccak256("hevm cheat code")
            )))
        );

    address private constant ADMIN = address(0xA001);
    address private constant MANAGER = address(0xA002);
    address private constant EXECUTOR = address(0xA003);
    address private constant VERIFIER = address(0xA004);
    address private constant DEPOSITOR = address(0xA005);
    address private constant BENEFICIARY = address(0xBEEF);
    address private constant PROTOCOL_ADMIN = address(0x1111);

    TestUSDCFixture private usdc;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;
    CancellationGatewayFixture private gateway;

    bytes32 private orgId;

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();

        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            PROTOCOL_ADMIN
        );

        gateway = new CancellationGatewayFixture();

        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(gateway));

        orgId = registry.createOrganization(
            "Cancellation Organization",
            ADMIN
        );

        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            MANAGER,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );

        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            EXECUTOR,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );

        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            VERIFIER,
            IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
        );

        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId,
            84532,
            EXECUTOR,
            true
        );
    }

    function _deposit(uint256 amount) internal {
        usdc.mint(DEPOSITOR, amount);

        vm.prank(DEPOSITOR);
        usdc.approve(address(treasury), amount);

        vm.prank(DEPOSITOR);
        treasury.deposit(orgId, amount);
    }

    function _approve(
        bytes32 proposalRef,
        address beneficiary,
        uint256 amount
    ) internal returns (bytes32 id) {
        id = treasury.computeCommitmentId(
            84532,
            EXECUTOR,
            orgId,
            proposalRef
        );

        vm.prank(EXECUTOR);
        treasury.approveCommitment(
            orgId,
            id,
            84532,
            EXECUTOR,
            proposalRef,
            beneficiary,
            amount
        );
    }

    function _settle(
        bytes32 id,
        uint256 sequence,
        address beneficiary,
        uint256 amount
    ) internal returns (uint8) {
        vm.prank(VERIFIER);

        return treasury.settleMilestone(
            orgId,
            id,
            sequence,
            beneficiary,
            amount
        );
    }


    function _cancel(
        bytes32 id,
        bytes32 ref
    ) internal returns (uint8) {
        vm.prank(ADMIN);

        return treasury.cancelCommitment(
            orgId, id, 84532, EXECUTOR, ref
        );
    }

    function _assertAccounting(
        uint256 balance,
        uint256 reserved,
        uint256 available,
        uint256 paid,
        uint256 released
    ) internal view {
        (
            uint256 b,
            uint256 r,
            uint256 a,
            uint256 p,
            uint256 l
        ) = treasury.getOrgAccounting(orgId);

        assert(b == balance);
        assert(r == reserved);
        assert(a == available);
        assert(p == paid);
        assert(l == released);

        assert(r <= b);
        assert(a == b - r);

        assert(treasury.globalBalance() == balance);
        assert(treasury.globalReserved() == reserved);
        assert(treasury.actualUsdcCustody() == balance);
        assert(treasury.custodyDeficit() == 0);
    }

    function _assertCancelled(
        bytes32 id,
        uint256 original,
        uint256 paid,
        uint256 released,
        bool funded
    ) internal view {
        (
            address recipient,
            uint256 amount,
            uint256 paidAmount,
            uint256 outstanding,
            uint256 releasedAmount,
            uint8 status,
            bool wasFunded
        ) = treasury.getCommitment(orgId, id);

        assert(amount == original);
        assert(paidAmount == paid);
        assert(outstanding == 0);
        assert(releasedAmount == released);
        assert(wasFunded == funded);

        assert(status == uint8(
            PactTreasury.CommitmentStatus.CANCELLED
        ));

        assert(!treasury.isQueuedUnfunded(orgId, id));

        if (original > 0) {
            assert(recipient == BENEFICIARY);
        } else {
            assert(recipient == address(0));
        }

        if (funded) {
            assert(original == paid + released);
        }
    }

    function testCancelFullyFundedCommitment() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("fully-funded");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        uint8 status = _cancel(id, ref);

        assert(status == uint8(
            PactTreasury.CommitmentStatus.CANCELLED
        ));

        _assertAccounting(
            100_000_000, 0, 100_000_000,
            0, 70_000_000
        );

        _assertCancelled(
            id, 70_000_000, 0, 70_000_000, true
        );

        assert(usdc.balanceOf(BENEFICIARY) == 0);
    }

    function testCancelPartiallyPaidCommitment() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("partially-paid");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);
        _cancel(id, ref);

        _assertAccounting(
            80_000_000, 0, 80_000_000,
            20_000_000, 50_000_000
        );

        _assertCancelled(
            id, 70_000_000, 20_000_000,
            50_000_000, true
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);

        bytes32 milestoneId =
            treasury.computeMilestoneId(id, 1);

        PactTreasury.MilestoneRecord memory record =
            treasury.getMilestone(orgId, id, milestoneId);

        assert(record.settled);
        assert(record.amount == 20_000_000);
        assert(record.recipient == BENEFICIARY);
    }

    function testCancelUnfundedCommitment() public {
        _deposit(30_000_000);

        bytes32 ref = keccak256("unfunded");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        assert(treasury.isQueuedUnfunded(orgId, id));

        _cancel(id, ref);

        _assertAccounting(
            30_000_000, 0, 30_000_000, 0, 0
        );

        _assertCancelled(
            id, 70_000_000, 0, 0, false
        );

        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(state.count == 0);
        assert(state.head == bytes32(0));
        assert(state.tail == bytes32(0));
        assert(state.scanCursor == bytes32(0));
        assert(state.remainingInPass == 0);
    }

    function testDuplicateCancellationIsIdempotent() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("duplicate");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _cancel(id, ref);
        _cancel(id, ref);
        _cancel(id, ref);

        _assertAccounting(
            80_000_000, 0, 80_000_000,
            20_000_000, 50_000_000
        );

        _assertCancelled(
            id, 70_000_000, 20_000_000,
            50_000_000, true
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);
    }

    function testCancellationBeforeApproval() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("out-of-order");

        bytes32 id = treasury.computeCommitmentId(
            84532, EXECUTOR, orgId, ref
        );

        _cancel(id, ref);

        _assertCancelled(id, 0, 0, 0, false);

        vm.prank(EXECUTOR);
        uint8 status = treasury.approveCommitment(
            orgId, id, 84532, EXECUTOR, ref,
            BENEFICIARY, 70_000_000
        );

        assert(status == uint8(
            PactTreasury.CommitmentStatus.CANCELLED
        ));

        _assertCancelled(id, 0, 0, 0, false);

        _assertAccounting(
            100_000_000, 0, 100_000_000, 0, 0
        );
    }

    function testRejectCancellationAfterCompletion() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("completed");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _settle(id, 1, BENEFICIARY, 70_000_000);

        vm.expectRevert(
            PactTreasury.CommitmentAlreadyFinalized.selector
        );

        _cancel(id, ref);

        _assertAccounting(
            30_000_000, 0, 30_000_000,
            70_000_000, 0
        );
    }

    function testRejectNewSettlementAfterCancellation() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("cancelled-payment");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);
        _cancel(id, ref);

        vm.expectRevert(
            PactTreasury.CommitmentAlreadyFinalized.selector
        );

        _settle(id, 2, BENEFICIARY, 1);

        // Previously settled instruction remains idempotent.
        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000, 0, 80_000_000,
            20_000_000, 50_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);
    }

    function testCancellationPreservesOtherCommitments() public {
        _deposit(100_000_000);

        bytes32 refA = keccak256("commitment-A");
        bytes32 a = _approve(
            refA, BENEFICIARY, 70_000_000
        );

        bytes32 b = _approve(
            keccak256("commitment-B"),
            address(0xCAFE),
            50_000_000
        );

        bytes32 c = _approve(
            keccak256("commitment-C"),
            address(0x1234),
            20_000_000
        );

        _settle(a, 1, BENEFICIARY, 20_000_000);
        _cancel(a, refA);

        _assertAccounting(
            80_000_000, 20_000_000, 60_000_000,
            20_000_000, 50_000_000
        );

        assert(treasury.isQueuedUnfunded(orgId, b));

        (,,,uint256 outstanding,,uint8 status,) =
            treasury.getCommitment(orgId, c);

        assert(outstanding == 20_000_000);

        assert(status == uint8(
            PactTreasury.CommitmentStatus.FUNDED
        ));
    }

    function testFuzzDynamicCancellation(
        uint96 rawCommitment,
        uint96 rawPayment,
        uint96 extra
    ) public {
        uint256 committed = uint256(rawCommitment) + 2;
        uint256 payment =
            uint256(rawPayment) % (committed - 1) + 1;

        uint256 deposited = committed + uint256(extra);
        uint256 released = committed - payment;

        _deposit(deposited);

        bytes32 ref = keccak256("dynamic-cancellation");

        bytes32 id = _approve(
            ref, BENEFICIARY, committed
        );

        _settle(id, 17, BENEFICIARY, payment);

        _cancel(id, ref);
        _cancel(id, ref);

        _assertAccounting(
            deposited - payment,
            0,
            deposited - payment,
            payment,
            released
        );

        _assertCancelled(
            id, committed, payment, released, true
        );

        assert(usdc.balanceOf(BENEFICIARY) == payment);
    }

    function testRejectUnauthorizedCancellation() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("unauthorized");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        address[4] memory callers = [
            MANAGER,
            VERIFIER,
            DEPOSITOR,
            address(0xBAD)
        ];

        for (uint256 i; i < callers.length; i++) {
            vm.expectRevert(
                abi.encodeWithSelector(
                    PactTreasury
                        .UnauthorizedCancellationCaller.selector,
                    orgId,
                    callers[i]
                )
            );

            vm.prank(callers[i]);

            treasury.cancelCommitment(
                orgId, id, 84532, EXECUTOR, ref
            );
        }

        _assertAccounting(
            100_000_000, 70_000_000,
            30_000_000, 0, 0
        );
    }

    function testRejectIncorrectCancellationIdentity() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("canonical");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        vm.expectRevert(
            PactTreasury.InvalidCommitmentId.selector
        );

        vm.prank(ADMIN);

        treasury.cancelCommitment(
            orgId,
            id,
            84532,
            EXECUTOR,
            keccak256("incorrect-reference")
        );

        _assertAccounting(
            100_000_000, 70_000_000,
            30_000_000, 0, 0
        );
    }

    function testRejectUnauthorizedRemoteCancellation() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("remote-unauthorized");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedCancellationGateway.selector,
                ADMIN
            )
        );

        vm.prank(ADMIN);

        treasury.cancelRemoteCommitment(
            orgId, id, 84532, EXECUTOR, ref,
            84532, EXECUTOR
        );

        _assertAccounting(
            100_000_000, 70_000_000,
            30_000_000, 0, 0
        );
    }

    function testRejectGatewayLocalCancellationBypass() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("gateway-bypass");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        vm.expectRevert(
            PactTreasury
                .GatewayMustUseRemoteCancellation.selector
        );

        vm.prank(address(gateway));

        treasury.cancelCommitment(
            orgId, id, 84532, EXECUTOR, ref
        );

        _assertAccounting(
            100_000_000, 70_000_000,
            30_000_000, 0, 0
        );
    }

    function testRejectIncorrectRemoteCancellationSource() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("incorrect-source");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        address incorrectSource = address(0xBAD);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedOrigin.selector,
                orgId,
                uint256(84532),
                incorrectSource
            )
        );

        vm.prank(address(gateway));

        treasury.cancelRemoteCommitment(
            orgId, id, 84532, EXECUTOR, ref,
            84532, incorrectSource
        );

        _assertAccounting(
            100_000_000, 70_000_000,
            30_000_000, 0, 0
        );
    }

    function testLocalAndRemoteCancellationReplay() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("remote-replay");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        vm.prank(address(gateway));

        treasury.cancelRemoteCommitment(
            orgId, id, 84532, EXECUTOR, ref,
            84532, EXECUTOR
        );

        _cancel(id, ref);

        vm.prank(address(gateway));

        treasury.cancelRemoteCommitment(
            orgId, id, 84532, EXECUTOR, ref,
            84532, EXECUTOR
        );

        _assertAccounting(
            80_000_000, 0, 80_000_000,
            20_000_000, 50_000_000
        );

        _assertCancelled(
            id, 70_000_000, 20_000_000,
            50_000_000, true
        );

        assert(
            usdc.balanceOf(BENEFICIARY) == 20_000_000
        );
    }

    function testAuthorizedExecutorCancellation() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("executor-cancel");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        vm.prank(EXECUTOR);

        treasury.cancelCommitment(
            orgId, id, 84532, EXECUTOR, ref
        );

        _assertAccounting(
            100_000_000, 0, 100_000_000,
            0, 70_000_000
        );

        _assertCancelled(
            id, 70_000_000, 0,
            70_000_000, true
        );
    }

    function testRejectRevokedRemoteCancellationOrigin() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("revoked-remote");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        address remoteOrigin = address(0x3002);

        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId, 11155111, remoteOrigin, true
        );

        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId, 11155111, remoteOrigin, false
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedOrigin.selector,
                orgId,
                uint256(11155111),
                remoteOrigin
            )
        );

        vm.prank(address(gateway));

        treasury.cancelRemoteCommitment(
            orgId, id, 84532, EXECUTOR, ref,
            11155111, remoteOrigin
        );

        _assertAccounting(
            100_000_000, 70_000_000,
            30_000_000, 0, 0
        );
    }

    function testAdminCancellationAfterOriginRevocation() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("revoked-original");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId, 84532, EXECUTOR, false
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedCancellationCaller.selector,
                orgId,
                EXECUTOR
            )
        );

        vm.prank(EXECUTOR);

        treasury.cancelCommitment(
            orgId, id, 84532, EXECUTOR, ref
        );

        _cancel(id, ref);

        _assertAccounting(
            100_000_000, 0, 100_000_000,
            0, 70_000_000
        );

        _assertCancelled(
            id, 70_000_000, 0,
            70_000_000, true
        );
    }

    function testRejectPrivilegedGatewayCancellationBypass() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("privileged-gateway");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            address(gateway),
            IPactOrganizationRegistry.OrgRole.ORG_ADMIN
        );

        vm.expectRevert(
            PactTreasury
                .GatewayMustUseRemoteCancellation.selector
        );

        vm.prank(address(gateway));

        treasury.cancelCommitment(
            orgId, id, 84532, EXECUTOR, ref
        );

        _assertAccounting(
            100_000_000, 70_000_000,
            30_000_000, 0, 0
        );
    }

    function testCrossOrganizationCancellationIsolation() public {
        _deposit(100_000_000);

        bytes32 refA = keccak256("org-A-cancel");
        bytes32 idA = _approve(
            refA, BENEFICIARY, 70_000_000
        );

        address adminB = address(0xB001);
        address executorB = address(0xB003);

        bytes32 orgB = registry.createOrganization(
            "Independent Cancellation Organization",
            adminB
        );

        vm.prank(adminB);
        registry.grantRole(
            orgB,
            executorB,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );

        vm.prank(adminB);
        registry.configureOrigin(
            orgB, 84532, executorB, true
        );

        usdc.mint(DEPOSITOR, 83_000_000);

        vm.prank(DEPOSITOR);
        usdc.approve(address(treasury), 83_000_000);

        vm.prank(DEPOSITOR);
        treasury.deposit(orgB, 83_000_000);

        bytes32 refB = keccak256("org-B-cancel");

        bytes32 idB = treasury.computeCommitmentId(
            84532, executorB, orgB, refB
        );

        vm.prank(executorB);
        treasury.approveCommitment(
            orgB, idB, 84532, executorB, refB,
            address(0xBEEF), 41_000_000
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedCancellationCaller.selector,
                orgId,
                adminB
            )
        );

        vm.prank(adminB);
        treasury.cancelCommitment(
            orgId, idA, 84532, EXECUTOR, refA
        );

        vm.expectRevert(
            PactTreasury.InvalidCommitmentId.selector
        );

        vm.prank(adminB);
        treasury.cancelCommitment(
            orgB, idA, 84532, EXECUTOR, refA
        );

        _cancel(idA, refA);

        _assertCancelled(
            idA, 70_000_000, 0,
            70_000_000, true
        );

        (
            uint256 balanceB,
            uint256 reservedB,
            uint256 availableB,
            uint256 paidB,
            uint256 releasedB
        ) = treasury.getOrgAccounting(orgB);

        assert(balanceB == 83_000_000);
        assert(reservedB == 41_000_000);
        assert(availableB == 42_000_000);
        assert(paidB == 0);
        assert(releasedB == 0);

        assert(treasury.globalBalance() == 183_000_000);
        assert(treasury.globalReserved() == 41_000_000);
        assert(treasury.actualUsdcCustody() == 183_000_000);
        assert(treasury.custodyDeficit() == 0);

        (,,,uint256 outstanding,,uint8 status,) =
            treasury.getCommitment(orgB, idB);

        assert(outstanding == 41_000_000);

        assert(status == uint8(
            PactTreasury.CommitmentStatus.FUNDED
        ));
    }

    function testCancellationDuringCustodyDeficit() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("deficit-cancellation");
        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        // Local adversarial fixture: introduce a custody shortfall.
        vm.prank(address(treasury));
        assert(usdc.transfer(address(0xDEAD), 10_000_000));

        assert(treasury.custodyDeficit() == 10_000_000);

        _cancel(id, ref);
        _cancel(id, ref);

        (
            uint256 balance,
            uint256 reserved,
            uint256 available,
            uint256 paid,
            uint256 released
        ) = treasury.getOrgAccounting(orgId);

        assert(balance == 80_000_000);
        assert(reserved == 0);
        assert(available == 80_000_000);
        assert(paid == 20_000_000);
        assert(released == 50_000_000);

        assert(treasury.globalBalance() == 80_000_000);
        assert(treasury.globalReserved() == 0);
        assert(treasury.actualUsdcCustody() == 70_000_000);
        assert(treasury.custodyDeficit() == 10_000_000);

        _assertCancelled(
            id, 70_000_000, 20_000_000,
            50_000_000, true
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);

        // Released reservations must not bypass custody protection.
        bytes32 newRef = keccak256("deficit-new-approval");

        bytes32 newId = treasury.computeCommitmentId(
            84532, EXECUTOR, orgId, newRef
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.CustodyDeficit.selector,
                uint256(80_000_000),
                uint256(70_000_000)
            )
        );

        vm.prank(EXECUTOR);

        treasury.approveCommitment(
            orgId, newId, 84532, EXECUTOR, newRef,
            BENEFICIARY, 10_000_000
        );
    }

    function _createThreeQueuedCommitments()
        internal
        returns (bytes32 a, bytes32 b, bytes32 c)
    {
        _deposit(10_000_000);

        a = _approve(
            keccak256("queue-A"),
            BENEFICIARY,
            30_000_000
        );

        b = _approve(
            keccak256("queue-B"),
            BENEFICIARY,
            40_000_000
        );

        c = _approve(
            keccak256("queue-C"),
            BENEFICIARY,
            50_000_000
        );

        _assertQueue(a, c, a, 3, 3);
    }

    function _assertQueue(
        bytes32 head,
        bytes32 tail,
        bytes32 cursor,
        uint256 count,
        uint256 lastSequence
    ) internal view {
        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(state.head == head);
        assert(state.tail == tail);
        assert(state.scanCursor == cursor);
        assert(state.count == count);
        assert(state.lastSequence == lastSequence);
        assert(state.remainingInPass == 0);
        assert(state.passEndSequence == 0);
    }

    function testQueueRemoveHead() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _cancel(a, keccak256("queue-A"));

        _assertQueue(b, c, b, 2, 3);

        assert(!treasury.isQueuedUnfunded(orgId, a));
        assert(treasury.isQueuedUnfunded(orgId, b));
        assert(treasury.isQueuedUnfunded(orgId, c));

        _assertAccounting(
            10_000_000, 0, 10_000_000, 0, 0
        );
    }

    function testQueueRemoveTail() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _cancel(c, keccak256("queue-C"));

        _assertQueue(a, b, a, 2, 3);

        assert(treasury.isQueuedUnfunded(orgId, a));
        assert(treasury.isQueuedUnfunded(orgId, b));
        assert(!treasury.isQueuedUnfunded(orgId, c));

        _cancel(b, keccak256("queue-B"));

        _assertQueue(a, a, a, 1, 3);
    }

    function testQueueRemoveMiddle() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _cancel(b, keccak256("queue-B"));

        _assertQueue(a, c, a, 2, 3);

        assert(!treasury.isQueuedUnfunded(orgId, b));

        _cancel(a, keccak256("queue-A"));

        _assertQueue(c, c, c, 1, 3);

        _cancel(c, keccak256("queue-C"));

        _assertQueue(
            bytes32(0), bytes32(0), bytes32(0), 0, 3
        );
    }

    function testQueueDuplicateRemoval() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _cancel(b, keccak256("queue-B"));
        _cancel(b, keccak256("queue-B"));
        _cancel(b, keccak256("queue-B"));

        _assertQueue(a, c, a, 2, 3);

        _assertAccounting(
            10_000_000, 0, 10_000_000, 0, 0
        );
    }

    function testQueueDuplicateApproval() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        bytes32 duplicate = _approve(
            keccak256("queue-B"),
            BENEFICIARY,
            40_000_000
        );

        assert(duplicate == b);

        _assertQueue(a, c, a, 3, 3);

        assert(treasury.isQueuedUnfunded(orgId, b));
    }

    function testQueueReuseAfterEmpty() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _cancel(a, keccak256("queue-A"));
        _cancel(b, keccak256("queue-B"));
        _cancel(c, keccak256("queue-C"));

        _assertQueue(
            bytes32(0), bytes32(0), bytes32(0), 0, 3
        );

        for (uint256 i; i < 25; i++) {
            bytes32 ref = keccak256(
                abi.encode("reusable-queue", i)
            );

            bytes32 id = _approve(
                ref,
                BENEFICIARY,
                20_000_000 + i * 1_000_000
            );

            _assertQueue(id, id, id, 1, 4 + i);

            _cancel(id, ref);

            _assertQueue(
                bytes32(0),
                bytes32(0),
                bytes32(0),
                0,
                4 + i
            );
        }

        _assertAccounting(
            10_000_000, 0, 10_000_000, 0, 0
        );
    }

    function _reconsider(uint256 limit)
        internal
        returns (
            uint256 scanned,
            uint256 funded,
            bool continuation
        )
    {
        vm.prank(ADMIN);

        return treasury.reconsiderCommitments(
            orgId, limit
        );
    }

    function _assertFunded(
        bytes32 id,
        uint256 amount
    ) internal view {
        (
            address recipient,
            uint256 original,
            uint256 paid,
            uint256 outstanding,
            uint256 released,
            uint8 status,
            bool wasFunded
        ) = treasury.getCommitment(orgId, id);

        assert(recipient == BENEFICIARY);
        assert(original == amount);
        assert(paid == 0);
        assert(outstanding == amount);
        assert(released == 0);
        assert(wasFunded);

        assert(status == uint8(
            PactTreasury.CommitmentStatus.FUNDED
        ));

        assert(!treasury.isQueuedUnfunded(orgId, id));
    }

    function testReconsiderSignatureJourney() public {
        _deposit(100_000_000);

        bytes32 refA = keccak256("signature-A");

        bytes32 a = _approve(
            refA, BENEFICIARY, 70_000_000
        );

        bytes32 b = _approve(
            keccak256("signature-B"),
            BENEFICIARY,
            50_000_000
        );

        assert(treasury.isQueuedUnfunded(orgId, b));

        _settle(a, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000, 50_000_000,
            30_000_000, 20_000_000, 0
        );

        _cancel(a, refA);

        _assertAccounting(
            80_000_000, 0,
            80_000_000, 20_000_000, 50_000_000
        );

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(b, 50_000_000);

        _assertCancelled(
            a, 70_000_000, 20_000_000,
            50_000_000, true
        );

        _assertAccounting(
            80_000_000, 50_000_000,
            30_000_000, 20_000_000, 50_000_000
        );

        assert(
            usdc.balanceOf(BENEFICIARY) == 20_000_000
        );
    }

    function testReconsiderAfterDeposit() public {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("deposit-reconsider"),
            BENEFICIARY,
            35_000_000
        );

        assert(treasury.isQueuedUnfunded(orgId, id));

        _deposit(40_000_000);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(id, 35_000_000);

        _assertAccounting(
            50_000_000, 35_000_000,
            15_000_000, 0, 0
        );
    }

    function testReconsiderZeroFundedContinuation() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(1);

        assert(scanned == 1);
        assert(funded == 0);
        assert(continuation);

        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(state.head == a);
        assert(state.scanCursor == b);
        assert(state.remainingInPass == 2);

        (scanned, funded, continuation) = _reconsider(1);

        assert(scanned == 1);
        assert(funded == 0);
        assert(continuation);

        state = treasury.getReconsiderationState(orgId);

        assert(state.scanCursor == c);
        assert(state.remainingInPass == 1);

        (scanned, funded, continuation) = _reconsider(1);

        assert(scanned == 1);
        assert(funded == 0);
        assert(!continuation);

        _assertQueue(a, c, a, 3, 3);
    }

    function testReconsiderSkipsUnaffordableHead() public {
        _deposit(10_000_000);

        bytes32 a = _approve(
            keccak256("large-head"),
            BENEFICIARY,
            100_000_000
        );

        bytes32 b = _approve(
            keccak256("affordable-tail"),
            BENEFICIARY,
            30_000_000
        );

        _deposit(40_000_000);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 2);
        assert(funded == 1);
        assert(!continuation);

        assert(treasury.isQueuedUnfunded(orgId, a));

        _assertFunded(b, 30_000_000);

        _assertAccounting(
            50_000_000, 30_000_000,
            20_000_000, 0, 0
        );

        _assertQueue(a, a, a, 1, 2);
    }

    function testReconsiderStopsAtZeroAvailable() public {
        _deposit(10_000_000);

        bytes32 a = _approve(
            keccak256("exact-liquidity-A"),
            BENEFICIARY,
            30_000_000
        );

        bytes32 b = _approve(
            keccak256("exact-liquidity-B"),
            BENEFICIARY,
            40_000_000
        );

        _deposit(20_000_000);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(a, 30_000_000);

        assert(treasury.isQueuedUnfunded(orgId, b));

        _assertAccounting(
            30_000_000, 30_000_000, 0, 0, 0
        );

        _assertQueue(b, b, b, 1, 2);
    }

    function testReconsiderEmptyQueue() public {
        _deposit(100_000_000);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 0);
        assert(funded == 0);
        assert(!continuation);

        _assertAccounting(
            100_000_000, 0, 100_000_000, 0, 0
        );
    }

    function testReconsiderRepeatedCallNoDoubleReservation()
        public
    {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("repeat-reconsider"),
            BENEFICIARY,
            25_000_000
        );

        _deposit(40_000_000);

        _reconsider(25);

        for (uint256 i; i < 5; i++) {
            (
                uint256 scanned,
                uint256 funded,
                bool continuation
            ) = _reconsider(25);

            assert(scanned == 0);
            assert(funded == 0);
            assert(!continuation);
        }

        _assertFunded(id, 25_000_000);

        _assertAccounting(
            50_000_000, 25_000_000,
            25_000_000, 0, 0
        );
    }

    function _assertActivePass(
        bytes32 cursor,
        uint256 remaining,
        uint256 count,
        uint256 boundary
    ) internal view {
        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(state.scanCursor == cursor);
        assert(state.remainingInPass == remaining);
        assert(state.count == count);
        assert(state.passEndSequence == boundary);
    }

    function testActivePassRemoveCursor() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _reconsider(1);

        _assertActivePass(b, 2, 3, 3);

        _cancel(b, keccak256("queue-B"));

        _assertActivePass(c, 1, 2, 3);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(1);

        assert(scanned == 1);
        assert(funded == 0);
        assert(!continuation);

        _assertQueue(a, c, a, 2, 3);
    }

    function testActivePassRemoveInspectedNode() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _reconsider(1);

        _cancel(a, keccak256("queue-A"));

        _assertActivePass(b, 2, 2, 3);

        _reconsider(1);

        _assertActivePass(c, 1, 2, 3);

        _reconsider(1);

        _assertQueue(b, c, b, 2, 3);
    }

    function testActivePassRemovePendingTail() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _reconsider(1);

        _cancel(c, keccak256("queue-C"));

        _assertActivePass(b, 1, 2, 3);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(1);

        assert(scanned == 1);
        assert(funded == 0);
        assert(!continuation);

        _assertQueue(a, b, a, 2, 3);
    }

    function testActivePassAppendNewCommitment() public {
        (bytes32 a, bytes32 b,) =
            _createThreeQueuedCommitments();

        _reconsider(1);

        bytes32 d = _approve(
            keccak256("queue-D"),
            BENEFICIARY,
            60_000_000
        );

        _assertActivePass(b, 2, 4, 3);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 2);
        assert(funded == 0);
        assert(!continuation);

        _assertQueue(a, d, a, 4, 4);

        assert(treasury.isQueuedUnfunded(orgId, d));
    }

    function testActivePassRemoveNewlyAppendedNode() public {
        (bytes32 a, bytes32 b, bytes32 c) =
            _createThreeQueuedCommitments();

        _reconsider(1);

        bytes32 ref = keccak256("new-tail");

        bytes32 d = _approve(
            ref, BENEFICIARY, 60_000_000
        );

        _assertActivePass(b, 2, 4, 3);

        _cancel(d, ref);

        _assertActivePass(b, 2, 3, 3);

        _reconsider(25);

        _assertQueue(a, c, a, 3, 4);
    }

    function testActivePassNewLiquidityRevisitsHead() public {
        _deposit(10_000_000);

        bytes32 a = _approve(
            keccak256("revisit-A"),
            BENEFICIARY,
            30_000_000
        );

        bytes32 b = _approve(
            keccak256("revisit-B"),
            BENEFICIARY,
            100_000_000
        );

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(1);

        assert(scanned == 1);
        assert(funded == 0);
        assert(continuation);

        _assertActivePass(b, 1, 2, 2);

        _deposit(30_000_000);

        (scanned, funded, continuation) =
            _reconsider(1);

        assert(scanned == 1);
        assert(funded == 0);
        assert(continuation);

        (scanned, funded, continuation) =
            _reconsider(25);

        assert(scanned == 2);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(a, 30_000_000);

        assert(treasury.isQueuedUnfunded(orgId, b));

        _assertAccounting(
            40_000_000, 30_000_000,
            10_000_000, 0, 0
        );

        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(
            state.completedLiquidityVersion ==
            state.liquidityVersion
        );
    }

    function testActivePassCancellationReleasesLiquidity()
        public
    {
        _deposit(100_000_000);

        bytes32 ref = keccak256("funded-reservation");

        bytes32 reserved = _approve(
            ref, BENEFICIARY, 90_000_000
        );

        bytes32 a = _approve(
            keccak256("release-A"),
            BENEFICIARY,
            40_000_000
        );

        bytes32 b = _approve(
            keccak256("release-B"),
            BENEFICIARY,
            120_000_000
        );

        _reconsider(1);

        _assertActivePass(b, 1, 2, 2);

        _cancel(reserved, ref);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(1);

        assert(scanned == 1);
        assert(funded == 0);
        assert(continuation);

        (scanned, funded, continuation) =
            _reconsider(25);

        assert(scanned == 2);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(a, 40_000_000);

        _assertAccounting(
            100_000_000, 40_000_000,
            60_000_000, 0, 90_000_000
        );
    }

    function testActivePassCancellationCompletesPass()
        public
    {
        _deposit(10_000_000);

        bytes32 a = _approve(
            keccak256("finish-A"),
            BENEFICIARY,
            30_000_000
        );

        bytes32 b = _approve(
            keccak256("finish-B"),
            BENEFICIARY,
            40_000_000
        );

        _deposit(5_000_000);

        _reconsider(1);

        _assertActivePass(b, 1, 2, 2);

        _cancel(b, keccak256("finish-B"));

        _assertQueue(a, a, a, 1, 2);

        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(state.passLiquidityVersion == 0);

        assert(
            state.completedLiquidityVersion ==
            state.liquidityVersion
        );
    }

    function _remoteReconsider(uint256 limit)
        internal
        returns (
            uint256 scanned,
            uint256 funded,
            bool continuation
        )
    {
        vm.prank(address(gateway));

        return treasury.reconsiderRemoteCommitments(
            orgId, limit
        );
    }

    function testCancellationPreservesNewLiquidity()
        public
    {
        _deposit(10_000_000);

        bytes32 a = _approve(
            keccak256("pending-liquidity-A"),
            BENEFICIARY,
            30_000_000
        );

        bytes32 refB = keccak256(
            "pending-liquidity-B"
        );

        bytes32 b = _approve(
            refB, BENEFICIARY, 100_000_000
        );

        _deposit(5_000_000);

        _remoteReconsider(1);

        _assertActivePass(b, 1, 2, 2);

        _deposit(25_000_000);

        _cancel(b, refB);

        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(state.remainingInPass == 0);
        assert(state.passLiquidityVersion == 0);

        assert(
            state.liquidityVersion >
            state.completedLiquidityVersion
        );

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _remoteReconsider(25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(a, 30_000_000);

        _assertAccounting(
            40_000_000, 30_000_000,
            10_000_000, 0, 0
        );
    }

    function testRemoteCompletedPassCannotRestart()
        public
    {
        (bytes32 a,,bytes32 c) =
            _createThreeQueuedCommitments();

        _deposit(1_000_000);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _remoteReconsider(25);

        assert(scanned == 3);
        assert(funded == 0);
        assert(!continuation);

        for (uint256 i; i < 10; i++) {
            (scanned, funded, continuation) =
                _remoteReconsider(25);

            assert(scanned == 0);
            assert(funded == 0);
            assert(!continuation);
        }

        _assertQueue(a, c, a, 3, 3);

        _assertAccounting(
            11_000_000, 0, 11_000_000, 0, 0
        );
    }

    function testRemoteNewLiquidityRestartsPass()
        public
    {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("remote-restart"),
            BENEFICIARY,
            30_000_000
        );

        _deposit(5_000_000);

        _remoteReconsider(25);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _remoteReconsider(25);

        assert(scanned == 0);
        assert(funded == 0);
        assert(!continuation);

        _deposit(25_000_000);

        (scanned, funded, continuation) =
            _remoteReconsider(25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(id, 30_000_000);

        _assertAccounting(
            40_000_000, 30_000_000,
            10_000_000, 0, 0
        );
    }

    function testManualRecoveryAfterCompletedPass()
        public
    {
        (bytes32 a,,bytes32 c) =
            _createThreeQueuedCommitments();

        _deposit(1_000_000);

        _remoteReconsider(25);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 3);
        assert(funded == 0);
        assert(!continuation);

        _assertQueue(a, c, a, 3, 3);

        _assertAccounting(
            11_000_000, 0, 11_000_000, 0, 0
        );
    }

    function testRejectUnauthorizedReconsideration()
        public
    {
        _createThreeQueuedCommitments();

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedReconsiderationCaller.selector,
                orgId,
                DEPOSITOR
            )
        );

        vm.prank(DEPOSITOR);
        treasury.reconsiderCommitments(orgId, 25);

        _assertAccounting(
            10_000_000, 0, 10_000_000, 0, 0
        );
    }

    function testRejectVerifierOnlyReconsideration()
        public
    {
        _createThreeQueuedCommitments();

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedReconsiderationCaller.selector,
                orgId,
                VERIFIER
            )
        );

        vm.prank(VERIFIER);
        treasury.reconsiderCommitments(orgId, 25);
    }

    function testAuthorizedManagerReconsideration()
        public
    {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("manager-reconsider"),
            BENEFICIARY,
            30_000_000
        );

        _deposit(30_000_000);

        vm.prank(MANAGER);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = treasury.reconsiderCommitments(orgId, 25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(id, 30_000_000);

        _assertAccounting(
            40_000_000, 30_000_000,
            10_000_000, 0, 0
        );
    }

    function testAuthorizedExecutorReconsideration()
        public
    {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("executor-reconsider"),
            BENEFICIARY,
            30_000_000
        );

        _deposit(30_000_000);

        vm.prank(EXECUTOR);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = treasury.reconsiderCommitments(orgId, 25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(id, 30_000_000);
    }

    function testRejectUnauthorizedRemoteReconsideration()
        public
    {
        _createThreeQueuedCommitments();

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedReconsiderationGateway.selector,
                ADMIN
            )
        );

        vm.prank(ADMIN);
        treasury.reconsiderRemoteCommitments(orgId, 25);
    }

    function testRejectPrivilegedGatewayReconsiderationBypass()
        public
    {
        _createThreeQueuedCommitments();

        vm.prank(ADMIN);

        registry.grantRole(
            orgId,
            address(gateway),
            IPactOrganizationRegistry.OrgRole.ORG_ADMIN
        );

        vm.expectRevert(
            PactTreasury
                .GatewayMustUseRemoteReconsideration.selector
        );

        vm.prank(address(gateway));
        treasury.reconsiderCommitments(orgId, 25);
    }

    function testRejectInvalidReconsiderationLimits()
        public
    {
        _createThreeQueuedCommitments();

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .InvalidReconsiderationScanLimit.selector,
                uint256(0),
                uint256(25)
            )
        );

        vm.prank(ADMIN);
        treasury.reconsiderCommitments(orgId, 0);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .InvalidReconsiderationScanLimit.selector,
                uint256(26),
                uint256(25)
            )
        );

        vm.prank(address(gateway));
        treasury.reconsiderRemoteCommitments(orgId, 26);
    }

    function testReconsiderSkipsRevokedOrigin()
        public
    {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("revoked-reconsider"),
            BENEFICIARY,
            30_000_000
        );

        _deposit(30_000_000);

        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId, 84532, EXECUTOR, false
        );

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _remoteReconsider(25);

        assert(scanned == 1);
        assert(funded == 0);
        assert(!continuation);

        assert(treasury.isQueuedUnfunded(orgId, id));

        _assertAccounting(
            40_000_000, 0, 40_000_000, 0, 0
        );

        // A revoked executor cannot initiate local recovery.
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedReconsiderationCaller.selector,
                orgId,
                EXECUTOR
            )
        );

        vm.prank(EXECUTOR);
        treasury.reconsiderCommitments(orgId, 25);
    }

    function testReconsiderAfterOriginReauthorization()
        public
    {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("reauthorized-reconsider"),
            BENEFICIARY,
            30_000_000
        );

        _deposit(30_000_000);

        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId, 84532, EXECUTOR, false
        );

        _remoteReconsider(25);

        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId, 84532, EXECUTOR, true
        );

        // Authorized manual recovery after reauthorization.
        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(id, 30_000_000);

        _assertAccounting(
            40_000_000, 30_000_000,
            10_000_000, 0, 0
        );
    }

    function testReconsiderRejectsCustodyDeficit()
        public
    {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("deficit-reconsider"),
            BENEFICIARY,
            30_000_000
        );

        _deposit(30_000_000);

        // Local adversarial fixture only.
        vm.prank(address(treasury));

        assert(
            usdc.transfer(
                address(0xDEAD), 5_000_000
            )
        );

        assert(treasury.custodyDeficit() == 5_000_000);

        bytes memory expected = abi.encodeWithSelector(
            PactTreasury.CustodyDeficit.selector,
            uint256(40_000_000),
            uint256(35_000_000)
        );

        vm.expectRevert(expected);

        vm.prank(ADMIN);
        treasury.reconsiderCommitments(orgId, 25);

        vm.expectRevert(expected);

        vm.prank(address(gateway));
        treasury.reconsiderRemoteCommitments(orgId, 25);

        assert(treasury.isQueuedUnfunded(orgId, id));
        assert(treasury.globalReserved() == 0);
        assert(treasury.globalBalance() == 40_000_000);
        assert(treasury.actualUsdcCustody() == 35_000_000);

        // Restore custody without increasing recorded liabilities.
        usdc.mint(address(treasury), 5_000_000);

        assert(treasury.custodyDeficit() == 0);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _remoteReconsider(25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        _assertFunded(id, 30_000_000);

        _assertAccounting(
            40_000_000, 30_000_000,
            10_000_000, 0, 0
        );
    }

    event ReconsiderationGasMeasured(
        uint256 scanned,
        uint256 funded,
        uint256 gasConsumed
    );

    function testRejectInactiveOrgReconsideration()
        public
    {
        _createThreeQueuedCommitments();

        _deposit(100_000_000);

        vm.prank(ADMIN);
        registry.setOrganizationActive(orgId, false);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.OrganizationNotActive.selector,
                orgId
            )
        );

        vm.prank(ADMIN);
        treasury.reconsiderCommitments(orgId, 25);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.OrganizationNotActive.selector,
                orgId
            )
        );

        vm.prank(address(gateway));
        treasury.reconsiderRemoteCommitments(orgId, 25);

        assert(treasury.globalReserved() == 0);

        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(state.count == 3);
        assert(state.remainingInPass == 0);
    }

    function testCrossOrganizationReconsiderationIsolation()
        public
    {
        _deposit(10_000_000);

        bytes32 idA = _approve(
            keccak256("isolated-reconsider-A"),
            BENEFICIARY,
            30_000_000
        );

        address adminB = address(0xB001);
        address executorB = address(0xB003);

        bytes32 orgB = registry.createOrganization(
            "Independent Reconsideration Organization",
            adminB
        );

        vm.prank(adminB);
        registry.grantRole(
            orgB,
            executorB,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );

        vm.prank(adminB);
        registry.configureOrigin(
            orgB, 84532, executorB, true
        );

        bytes32 refB = keccak256(
            "isolated-reconsider-B"
        );

        bytes32 idB = treasury.computeCommitmentId(
            84532, executorB, orgB, refB
        );

        vm.prank(executorB);
        treasury.approveCommitment(
            orgB, idB, 84532, executorB, refB,
            BENEFICIARY, 40_000_000
        );

        usdc.mint(DEPOSITOR, 100_000_000);

        vm.prank(DEPOSITOR);
        usdc.approve(
            address(treasury), 100_000_000
        );

        vm.prank(DEPOSITOR);
        treasury.deposit(orgB, 100_000_000);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedReconsiderationCaller.selector,
                orgId,
                adminB
            )
        );

        vm.prank(adminB);
        treasury.reconsiderCommitments(orgId, 25);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury
                    .UnauthorizedReconsiderationCaller.selector,
                orgB,
                ADMIN
            )
        );

        vm.prank(ADMIN);
        treasury.reconsiderCommitments(orgB, 25);

        // Organization A cannot consume B's liquidity.
        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _reconsider(25);

        assert(scanned == 1);
        assert(funded == 0);
        assert(!continuation);

        assert(treasury.isQueuedUnfunded(orgId, idA));
        assert(treasury.isQueuedUnfunded(orgB, idB));

        vm.prank(adminB);

        (scanned, funded, continuation) =
            treasury.reconsiderCommitments(orgB, 25);

        assert(scanned == 1);
        assert(funded == 1);
        assert(!continuation);

        assert(treasury.isQueuedUnfunded(orgId, idA));
        assert(!treasury.isQueuedUnfunded(orgB, idB));

        _assertIndependentOrgAccounting(
            orgId, 10_000_000, 0, 10_000_000
        );

        _assertIndependentOrgAccounting(
            orgB, 100_000_000,
            40_000_000, 60_000_000
        );

        assert(treasury.globalBalance() == 110_000_000);
        assert(treasury.globalReserved() == 40_000_000);
        assert(treasury.actualUsdcCustody() == 110_000_000);
        assert(treasury.custodyDeficit() == 0);
    }

    function _assertIndependentOrgAccounting(
        bytes32 targetOrg,
        uint256 balance,
        uint256 reserved,
        uint256 available
    ) internal view {
        (
            uint256 b,
            uint256 r,
            uint256 a,
            uint256 paid,
            uint256 released
        ) = treasury.getOrgAccounting(targetOrg);

        assert(b == balance);
        assert(r == reserved);
        assert(a == available);
        assert(paid == 0);
        assert(released == 0);
        assert(r <= b);
        assert(a == b - r);
    }

    function testReconsiderMoreThanMaximumBatch()
        public
    {
        bytes32[60] memory ids;

        for (uint256 i; i < ids.length; i++) {
            ids[i] = _approve(
                keccak256(
                    abi.encode("capacity", i)
                ),
                BENEFICIARY,
                1_000_000
            );
        }

        _deposit(60_000_000);

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _remoteReconsider(25);

        assert(scanned == 25);
        assert(funded == 25);
        assert(continuation);

        _assertActivePass(ids[25], 35, 35, 60);

        _assertAccounting(
            60_000_000, 25_000_000,
            35_000_000, 0, 0
        );

        (scanned, funded, continuation) =
            _remoteReconsider(25);

        assert(scanned == 25);
        assert(funded == 25);
        assert(continuation);

        _assertActivePass(ids[50], 10, 10, 60);

        (scanned, funded, continuation) =
            _remoteReconsider(25);

        assert(scanned == 10);
        assert(funded == 10);
        assert(!continuation);

        for (uint256 i; i < ids.length; i++) {
            _assertFunded(ids[i], 1_000_000);
        }

        _assertQueue(
            bytes32(0), bytes32(0),
            bytes32(0), 0, 60
        );

        _assertAccounting(
            60_000_000, 60_000_000, 0, 0, 0
        );

        (scanned, funded, continuation) =
            _remoteReconsider(25);

        assert(scanned == 0);
        assert(funded == 0);
        assert(!continuation);
    }

    function testMeasureMaximumFundedBatchGas()
        public
    {
        for (uint256 i; i < 25; i++) {
            _approve(
                keccak256(
                    abi.encode("funded-gas", i)
                ),
                BENEFICIARY,
                2_000_000
            );
        }

        _deposit(50_000_000);

        vm.prank(address(gateway));

        uint256 gasBefore = gasleft();

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = treasury.reconsiderRemoteCommitments(
            orgId, 25
        );

        uint256 consumed = gasBefore - gasleft();

        emit ReconsiderationGasMeasured(
            scanned, funded, consumed
        );

        assert(scanned == 25);
        assert(funded == 25);
        assert(!continuation);

        _assertAccounting(
            50_000_000, 50_000_000, 0, 0, 0
        );
    }

    function testMeasureMaximumSkippedBatchGas()
        public
    {
        for (uint256 i; i < 25; i++) {
            _approve(
                keccak256(
                    abi.encode("skipped-gas", i)
                ),
                BENEFICIARY,
                100_000_000
            );
        }

        _deposit(10_000_000);

        vm.prank(address(gateway));

        uint256 gasBefore = gasleft();

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = treasury.reconsiderRemoteCommitments(
            orgId, 25
        );

        uint256 consumed = gasBefore - gasleft();

        emit ReconsiderationGasMeasured(
            scanned, funded, consumed
        );

        assert(scanned == 25);
        assert(funded == 0);
        assert(!continuation);

        _assertAccounting(
            10_000_000, 0, 10_000_000, 0, 0
        );

        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        assert(state.count == 25);
        assert(state.remainingInPass == 0);
    }

    function _assertTreasuryEvent(
        VmCancellation.Log[] memory logs,
        bytes32 signature,
        bytes32[] memory indexedValues,
        bytes memory expectedData,
        uint256 expectedCount
    ) internal view {
        uint256 found;

        for (uint256 i; i < logs.length; i++) {
            if (
                logs[i].emitter != address(treasury) ||
                logs[i].topics.length == 0 ||
                logs[i].topics[0] != signature
            ) {
                continue;
            }

            assert(
                logs[i].topics.length ==
                indexedValues.length + 1
            );

            for (
                uint256 j;
                j < indexedValues.length;
                j++
            ) {
                assert(
                    logs[i].topics[j + 1] ==
                    indexedValues[j]
                );
            }

            assert(
                keccak256(logs[i].data) ==
                keccak256(expectedData)
            );

            found++;
        }

        assert(found == expectedCount);
    }

    function _orgEventTopics()
        internal view returns (bytes32[] memory topics)
    {
        topics = new bytes32[](1);
        topics[0] = orgId;
    }

    function testEventDepositLiquidity() public {
        _deposit(10_000_000);

        _approve(
            keccak256("event-deposit"),
            BENEFICIARY,
            30_000_000
        );

        vm.recordLogs();

        _deposit(25_000_000);

        _assertTreasuryEvent(
            vm.getRecordedLogs(),
            keccak256(
                "LiquidityAvailable(bytes32,uint256)"
            ),
            _orgEventTopics(),
            abi.encode(uint256(35_000_000)),
            1
        );
    }

    function testEventNoLiquidityWithoutQueue() public {
        vm.recordLogs();

        _deposit(100_000_000);

        _assertTreasuryEvent(
            vm.getRecordedLogs(),
            keccak256(
                "LiquidityAvailable(bytes32,uint256)"
            ),
            _orgEventTopics(),
            bytes(""),
            0
        );
    }

    function testEventCancellationLiquidity() public {
        _deposit(100_000_000);

        bytes32 ref = keccak256("event-cancel-A");

        bytes32 a = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _approve(
            keccak256("event-cancel-B"),
            BENEFICIARY,
            50_000_000
        );

        _settle(a, 1, BENEFICIARY, 20_000_000);

        vm.recordLogs();

        _cancel(a, ref);

        _assertTreasuryEvent(
            vm.getRecordedLogs(),
            keccak256(
                "LiquidityAvailable(bytes32,uint256)"
            ),
            _orgEventTopics(),
            abi.encode(uint256(80_000_000)),
            1
        );
    }

    function testEventReconsiderationFunding() public {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("event-funding"),
            BENEFICIARY,
            30_000_000
        );

        _deposit(30_000_000);

        bytes32[] memory topics = new bytes32[](2);
        topics[0] = orgId;
        topics[1] = id;

        vm.recordLogs();

        _remoteReconsider(25);

        VmCancellation.Log[] memory logs =
            vm.getRecordedLogs();

        _assertTreasuryEvent(
            logs,
            keccak256(
                "CommitmentReconsideredAndFunded(bytes32,bytes32,uint256,uint256,uint256)"
            ),
            topics,
            abi.encode(
                uint256(30_000_000),
                uint256(30_000_000),
                uint256(10_000_000)
            ),
            1
        );

        _assertTreasuryEvent(
            logs,
            keccak256(
                "ReconsiderationBatchProcessed(bytes32,uint256,uint256,uint256,bool)"
            ),
            _orgEventTopics(),
            abi.encode(
                uint256(1),
                uint256(1),
                uint256(0),
                false
            ),
            1
        );
    }

    function testEventZeroFundedContinuation() public {
        _createThreeQueuedCommitments();

        _deposit(1_000_000);

        vm.recordLogs();

        _remoteReconsider(1);

        VmCancellation.Log[] memory logs =
            vm.getRecordedLogs();

        PactTreasury.ReconsiderationState memory state =
            treasury.getReconsiderationState(orgId);

        _assertTreasuryEvent(
            logs,
            keccak256(
                "ReconsiderationBatchProcessed(bytes32,uint256,uint256,uint256,bool)"
            ),
            _orgEventTopics(),
            abi.encode(
                uint256(1),
                uint256(0),
                uint256(2),
                true
            ),
            1
        );

        _assertTreasuryEvent(
            logs,
            keccak256(
                "ReconsiderationContinuationRequired(bytes32,uint256,uint256)"
            ),
            _orgEventTopics(),
            abi.encode(
                uint256(2),
                state.liquidityVersion
            ),
            1
        );

        assert(state.remainingInPass == 2);
    }

    function testEventCompletedPassNoContinuation()
        public
    {
        _createThreeQueuedCommitments();

        _deposit(1_000_000);

        vm.recordLogs();

        _remoteReconsider(25);

        VmCancellation.Log[] memory logs =
            vm.getRecordedLogs();

        _assertTreasuryEvent(
            logs,
            keccak256(
                "ReconsiderationBatchProcessed(bytes32,uint256,uint256,uint256,bool)"
            ),
            _orgEventTopics(),
            abi.encode(
                uint256(3),
                uint256(0),
                uint256(0),
                false
            ),
            1
        );

        _assertTreasuryEvent(
            logs,
            keccak256(
                "ReconsiderationContinuationRequired(bytes32,uint256,uint256)"
            ),
            _orgEventTopics(),
            bytes(""),
            0
        );

        vm.recordLogs();

        _remoteReconsider(25);

        logs = vm.getRecordedLogs();

        _assertTreasuryEvent(
            logs,
            keccak256(
                "ReconsiderationContinuationRequired(bytes32,uint256,uint256)"
            ),
            _orgEventTopics(),
            bytes(""),
            0
        );

        _assertTreasuryEvent(
            logs,
            keccak256(
                "ReconsiderationBatchProcessed(bytes32,uint256,uint256,uint256,bool)"
            ),
            _orgEventTopics(),
            bytes(""),
            0
        );
    }

    function testLateFundedApprovalAfterCancellation()
        public
    {
        _deposit(100_000_000);

        bytes32 ref = keccak256("late-funded");

        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _cancel(id, ref);

        bytes32 replay = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        assert(replay == id);

        _assertCancelled(
            id, 70_000_000, 20_000_000,
            50_000_000, true
        );

        _assertAccounting(
            80_000_000, 0, 80_000_000,
            20_000_000, 50_000_000
        );
    }

    function testLateUnfundedApprovalAfterCancellation()
        public
    {
        _deposit(10_000_000);

        bytes32 ref = keccak256("late-unfunded");

        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _cancel(id, ref);

        _deposit(100_000_000);

        bytes32 replay = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        assert(replay == id);

        _assertCancelled(
            id, 70_000_000, 0, 0, false
        );

        _assertAccounting(
            110_000_000, 0, 110_000_000, 0, 0
        );

        assert(
            treasury.getReconsiderationState(orgId)
                .count == 0
        );
    }

    function testRejectConflictingAmountAfterCancellation()
        public
    {
        _deposit(100_000_000);

        bytes32 ref = keccak256("conflict-amount");

        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _cancel(id, ref);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.ConflictingCommitment.selector,
                orgId,
                id
            )
        );

        vm.prank(EXECUTOR);

        treasury.approveCommitment(
            orgId,
            id,
            84532,
            EXECUTOR,
            ref,
            BENEFICIARY,
            80_000_000
        );

        _assertCancelled(
            id, 70_000_000, 0, 70_000_000, true
        );

        _assertAccounting(
            100_000_000, 0, 100_000_000,
            0, 70_000_000
        );
    }

    function testRejectConflictingBeneficiaryAfterCancellation()
        public
    {
        _deposit(100_000_000);

        bytes32 ref = keccak256("conflict-beneficiary");

        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _cancel(id, ref);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.ConflictingCommitment.selector,
                orgId,
                id
            )
        );

        vm.prank(EXECUTOR);

        treasury.approveCommitment(
            orgId,
            id,
            84532,
            EXECUTOR,
            ref,
            address(0xCAFE),
            70_000_000
        );

        _assertCancelled(
            id, 70_000_000, 0, 70_000_000, true
        );

        _assertAccounting(
            100_000_000, 0, 100_000_000,
            0, 70_000_000
        );
    }

    function testSettlementBeforeApprovalThenRetry()
        public
    {
        _deposit(100_000_000);

        bytes32 ref = keccak256("early-settlement");

        bytes32 id = treasury.computeCommitmentId(
            84532, EXECUTOR, orgId, ref
        );

        vm.expectRevert(
            PactTreasury.CommitmentNotFound.selector
        );

        vm.prank(VERIFIER);

        treasury.settleMilestone(
            orgId, id, 1, BENEFICIARY, 20_000_000
        );

        _assertAccounting(
            100_000_000, 0, 100_000_000, 0, 0
        );

        assert(
            _approve(
                ref, BENEFICIARY, 70_000_000
            ) == id
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000, 50_000_000, 30_000_000,
            20_000_000, 0
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000, 50_000_000, 30_000_000,
            20_000_000, 0
        );
    }

    function testSettlementBeforeFundingThenRetry()
        public
    {
        _deposit(10_000_000);

        bytes32 id = _approve(
            keccak256("early-unfunded-settlement"),
            BENEFICIARY,
            70_000_000
        );

        vm.expectRevert(
            PactTreasury.CommitmentNotFunded.selector
        );

        vm.prank(VERIFIER);

        treasury.settleMilestone(
            orgId, id, 1, BENEFICIARY, 20_000_000
        );

        _assertAccounting(
            10_000_000, 0, 10_000_000, 0, 0
        );

        _deposit(90_000_000);

        _reconsider(25);

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000,
            0, 0
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000, 50_000_000, 30_000_000,
            20_000_000, 0
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000, 50_000_000, 30_000_000,
            20_000_000, 0
        );
    }

    function testReconsiderationCannotRestoreCancelled()
        public
    {
        _deposit(10_000_000);

        bytes32 ref = keccak256("cancelled-queue");

        bytes32 id = _approve(
            ref, BENEFICIARY, 70_000_000
        );

        _cancel(id, ref);

        _deposit(100_000_000);

        _reconsider(25);
        _remoteReconsider(25);
        _reconsider(25);

        _assertCancelled(
            id, 70_000_000, 0, 0, false
        );

        _assertAccounting(
            110_000_000, 0, 110_000_000, 0, 0
        );

        assert(
            treasury.getReconsiderationState(orgId)
                .count == 0
        );
    }

    struct DynamicJourney {
        uint256 committed;
        uint256 payment;
        uint256 extra;
        uint256 released;
        uint256 second;
        uint256 limit;
    }

    function testFuzzDynamicFinancialJourney(
        uint64 rawCommitment,
        uint64 rawPayment,
        uint64 rawExtra,
        uint64 rawSecond,
        uint8 rawBatch,
        bytes32 salt
    ) public {
        DynamicJourney memory j;

        j.committed = uint256(rawCommitment) + 2;

        j.payment =
            uint256(rawPayment) %
            (j.committed - 1) + 1;

        j.extra = uint256(rawExtra);

        j.released = j.committed - j.payment;

        j.second =
            j.extra + 1 +
            uint256(rawSecond) % j.released;

        j.limit = uint256(rawBatch) % 25 + 1;

        _executeDynamicFinancialJourney(j, salt);
    }

    function _executeDynamicFinancialJourney(
        DynamicJourney memory j,
        bytes32 salt
    ) internal {
        _deposit(j.committed + j.extra);

        bytes32 refA = keccak256(
            abi.encode("dynamic-A", salt)
        );

        bytes32 a = _approve(
            refA, BENEFICIARY, j.committed
        );

        bytes32 b = _approve(
            keccak256(
                abi.encode("dynamic-B", salt)
            ),
            BENEFICIARY,
            j.second
        );

        assert(
            treasury.isQueuedUnfunded(orgId, b)
        );

        _assertAccounting(
            j.committed + j.extra,
            j.committed,
            j.extra,
            0,
            0
        );

        _settle(a, 1, BENEFICIARY, j.payment);

        _assertAccounting(
            j.committed + j.extra - j.payment,
            j.released,
            j.extra,
            j.payment,
            0
        );

        _cancel(a, refA);
        _cancel(a, refA);

        _assertCancelled(
            a,
            j.committed,
            j.payment,
            j.released,
            true
        );

        _assertAccounting(
            j.released + j.extra,
            0,
            j.released + j.extra,
            j.payment,
            j.released
        );

        {
            (
                uint256 scanned,
                uint256 funded,
                bool continuation
            ) = _remoteReconsider(j.limit);

            assert(scanned == 1);
            assert(funded == 1);
            assert(!continuation);
        }

        _assertFunded(b, j.second);

        _assertAccounting(
            j.released + j.extra,
            j.second,
            j.released + j.extra - j.second,
            j.payment,
            j.released
        );

        _settle(b, 1, BENEFICIARY, j.second);
        _settle(b, 1, BENEFICIARY, j.second);

        _assertAccounting(
            j.released + j.extra - j.second,
            0,
            j.released + j.extra - j.second,
            j.payment + j.second,
            j.released
        );

        {
            (
                uint256 scanned,
                uint256 funded,
                bool continuation
            ) = _remoteReconsider(j.limit);

            assert(scanned == 0);
            assert(funded == 0);
            assert(!continuation);
        }
    }

    function testRepeatedIndependentFinancialJourneys()
        public
    {
        uint256 cumulativePaid;
        uint256 cumulativeReleased;

        for (uint256 i; i < 10; i++) {
            uint256 amount =
                (i + 10) * 1_000_000;

            uint256 payment = amount / 3;
            uint256 remainder = amount - payment;

            _deposit(amount);

            bytes32 refA = keccak256(
                abi.encode("repeat-A", i)
            );

            bytes32 a = _approve(
                refA, BENEFICIARY, amount
            );

            bytes32 b = _approve(
                keccak256(
                    abi.encode("repeat-B", i)
                ),
                BENEFICIARY,
                remainder
            );

            assert(
                treasury.isQueuedUnfunded(orgId, b)
            );

            _settle(a, 1, BENEFICIARY, payment);

            _cancel(a, refA);

            cumulativePaid += payment;
            cumulativeReleased += remainder;

            _assertAccounting(
                remainder,
                0,
                remainder,
                cumulativePaid,
                cumulativeReleased
            );

            _remoteReconsider(i % 25 + 1);

            _assertFunded(b, remainder);

            _settle(b, 1, BENEFICIARY, remainder);

            cumulativePaid += remainder;

            _assertAccounting(
                0,
                0,
                0,
                cumulativePaid,
                cumulativeReleased
            );

            assert(
                treasury.getReconsiderationState(orgId)
                    .count == 0
            );
        }

        assert(cumulativePaid == 145_000_000);
    }

    function testDynamicBeneficiaryIsolation()
        public
    {
        address beneficiaryB = address(0xCAFE);

        uint256 beforeA =
            usdc.balanceOf(BENEFICIARY);

        uint256 beforeB =
            usdc.balanceOf(beneficiaryB);

        _deposit(100_000_000);

        bytes32 refA = keccak256(
            "beneficiary-isolation-A"
        );

        bytes32 a = _approve(
            refA, BENEFICIARY, 80_000_000
        );

        bytes32 b = _approve(
            keccak256("beneficiary-isolation-B"),
            beneficiaryB,
            60_000_000
        );

        _settle(a, 1, BENEFICIARY, 25_000_000);

        _cancel(a, refA);

        _remoteReconsider(25);

        _settle(b, 1, beneficiaryB, 60_000_000);

        assert(
            usdc.balanceOf(BENEFICIARY) ==
            beforeA + 25_000_000
        );

        assert(
            usdc.balanceOf(beneficiaryB) ==
            beforeB + 60_000_000
        );

        _assertAccounting(
            15_000_000,
            0,
            15_000_000,
            85_000_000,
            55_000_000
        );

        _settle(b, 1, beneficiaryB, 60_000_000);

        assert(
            usdc.balanceOf(beneficiaryB) ==
            beforeB + 60_000_000
        );

        _assertAccounting(
            15_000_000,
            0,
            15_000_000,
            85_000_000,
            55_000_000
        );
    }

    struct QueueJourney {
        uint256 liquidity;
        uint256 available;
        uint256 reserved;
        uint256 funded;
        uint256 count;
        uint256 limit;
        bytes32[] ids;
        uint256[] amounts;
        bool[] expectedFunded;
    }

    function testFuzzRandomizedQueueFunding(
        bytes32 seed,
        uint8 rawCount,
        uint8 rawBatch,
        uint64 rawLiquidity
    ) public {
        QueueJourney memory q;

        q.count = uint256(rawCount) % 12 + 2;
        q.limit = uint256(rawBatch) % 25 + 1;

        q.liquidity =
            uint256(rawLiquidity) %
            1_000_000_000 + 1;

        q.available = q.liquidity;

        q.ids = new bytes32[](q.count);
        q.amounts = new uint256[](q.count);
        q.expectedFunded = new bool[](q.count);

        _prepareRandomizedQueue(q, seed);
        _calculateExpectedQueueFunding(q);

        _deposit(q.liquidity);

        _executeRandomizedQueue(q);
        _verifyRandomizedQueue(q);
    }

    function _prepareRandomizedQueue(
        QueueJourney memory q,
        bytes32 seed
    ) internal {
        for (uint256 i; i < q.count; i++) {
            q.amounts[i] =
                uint256(
                    keccak256(
                        abi.encode(seed, i, "amount")
                    )
                ) % 200_000_000 + 1;

            q.ids[i] = _approve(
                keccak256(
                    abi.encode(seed, i, "proposal")
                ),
                BENEFICIARY,
                q.amounts[i]
            );

            assert(
                treasury.isQueuedUnfunded(
                    orgId, q.ids[i]
                )
            );
        }

        assert(
            treasury.getReconsiderationState(orgId)
                .count == q.count
        );

        _assertAccounting(0, 0, 0, 0, 0);
    }

    function _calculateExpectedQueueFunding(
        QueueJourney memory q
    ) internal pure {
        for (uint256 i; i < q.count; i++) {
            if (q.amounts[i] <= q.available) {
                q.expectedFunded[i] = true;

                q.available -= q.amounts[i];
                q.reserved += q.amounts[i];
                q.funded++;
            }
        }
    }

    function _executeRandomizedQueue(
        QueueJourney memory q
    ) internal {
        uint256 totalScanned;
        uint256 totalFunded;
        bool continuation = true;

        for (
            uint256 i;
            i < q.count + 1 && continuation;
            i++
        ) {
            (
                uint256 scanned,
                uint256 funded,
                bool more
            ) = _remoteReconsider(q.limit);

            assert(scanned <= q.limit);
            assert(funded <= scanned);

            totalScanned += scanned;
            totalFunded += funded;

            continuation = more;
        }

        assert(!continuation);
        assert(totalScanned <= q.count);
        assert(totalFunded == q.funded);

        if (q.available > 0) {
            assert(totalScanned == q.count);
        }
    }

    function _verifyRandomizedQueue(
        QueueJourney memory q
    ) internal {
        for (uint256 i; i < q.count; i++) {
            if (q.expectedFunded[i]) {
                _assertFunded(
                    q.ids[i], q.amounts[i]
                );

                assert(
                    !treasury.isQueuedUnfunded(
                        orgId, q.ids[i]
                    )
                );
            } else {
                assert(
                    treasury.isQueuedUnfunded(
                        orgId, q.ids[i]
                    )
                );
            }
        }

        assert(
            treasury.getReconsiderationState(orgId)
                .count == q.count - q.funded
        );

        _assertAccounting(
            q.liquidity,
            q.reserved,
            q.available,
            0,
            0
        );

        (
            uint256 scanned,
            uint256 funded,
            bool continuation
        ) = _remoteReconsider(q.limit);

        assert(scanned == 0);
        assert(funded == 0);
        assert(!continuation);

        _assertAccounting(
            q.liquidity,
            q.reserved,
            q.available,
            0,
            0
        );
    }
}
