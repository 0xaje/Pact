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

interface VmReservations {
    function prank(address) external;
    function expectRevert(bytes4) external;
    function expectRevert(bytes calldata) external;
}

contract DummyGateway {
    function ping() external pure returns (bool) {
        return true;
    }
}

contract PactTreasuryReservationsTest {
    VmReservations private constant vm =
        VmReservations(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    address private constant PROTOCOL_ADMIN = address(0x1111);
    address private constant ADMIN_A = address(0xA001);
    address private constant MANAGER_A = address(0xA002);
    address private constant EXECUTOR_A = address(0xA003);
    address private constant DEPOSITOR_A = address(0xA004);
    address private constant RECIPIENT_1 = address(0xBEEF);
    address private constant RECIPIENT_2 = address(0xCAFE);
    address private constant ATTACKER = address(0xDEAD);

    address private constant ORIGIN_BASE = EXECUTOR_A;
    address private constant ORIGIN_ETH = address(0x3002);
    address private constant ORIGIN_UNI = address(0x3003);

    TestUSDCFixture private usdc;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;
    DummyGateway private gateway;

    bytes32 private orgA;

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            PROTOCOL_ADMIN
        );
        gateway = new DummyGateway();

        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(gateway));

        orgA = registry.createOrganization("Org Alpha", ADMIN_A);

        vm.prank(ADMIN_A);
        registry.grantRole(
            orgA,
            MANAGER_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        vm.prank(ADMIN_A);
        registry.grantRole(
            orgA,
            EXECUTOR_A,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 84532, ORIGIN_BASE, true);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, ORIGIN_ETH, true);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 1301, ORIGIN_UNI, true);
    }

    function _depositToOrgA(uint256 amount) internal {
        usdc.mint(DEPOSITOR_A, amount);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), amount);
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, amount);
    }

    function testMandatoryReservationScenario() public {
        // 1. Deposit 100 USDC
        _depositToOrgA(100_000_000);

        // 2. Approve commitment A for 70 USDC
        bytes32 propA = keccak256("proposal-A");
        bytes32 idA = treasury.computeCommitmentId(
            84532,
            ORIGIN_BASE,
            orgA,
            propA
        );

        vm.prank(EXECUTOR_A);
        uint8 statusA = treasury.approveCommitment(
            orgA,
            idA,
            84532,
            ORIGIN_BASE,
            propA,
            RECIPIENT_1,
            70_000_000
        );
        assert(statusA == uint8(PactTreasury.CommitmentStatus.FUNDED));

        // 3. Approve commitment B for 50 USDC -> APPROVED_UNFUNDED
        bytes32 propB = keccak256("proposal-B");
        bytes32 idB = treasury.computeCommitmentId(
            11155111,
            ORIGIN_ETH,
            orgA,
            propB
        );

        vm.prank(address(gateway));
        uint8 statusB = treasury.approveCommitment(
            orgA,
            idB,
            11155111,
            ORIGIN_ETH,
            propB,
            RECIPIENT_2,
            50_000_000
        );
        assert(
            statusB == uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED)
        );
        assert(treasury.isQueuedUnfunded(orgA, idB));
        assert(treasury.getReconsiderationState(orgA).count == 1);

        // 4. Verify balance = 100, reserved = 70, available = 30
        {
            (
                uint256 bal,
                uint256 res,
                uint256 avail,
                uint256 paid,
                uint256 rel
            ) = treasury.getOrgAccounting(orgA);
            assert(bal == 100_000_000);
            assert(res == 70_000_000);
            assert(avail == 30_000_000);
            assert(paid == 0);
            assert(rel == 0);
            assert(treasury.globalBalance() == 100_000_000);
            assert(treasury.globalReserved() == 70_000_000);
        }

        // 5. Duplicate approvals cannot increase reservations
        vm.prank(EXECUTOR_A);
        assert(
            treasury.approveCommitment(
                orgA,
                idA,
                84532,
                ORIGIN_BASE,
                propA,
                RECIPIENT_1,
                70_000_000
            ) == uint8(PactTreasury.CommitmentStatus.FUNDED)
        );
        assert(treasury.globalReserved() == 70_000_000);

        vm.prank(address(gateway));
        assert(
            treasury.approveCommitment(
                orgA,
                idB,
                11155111,
                ORIGIN_ETH,
                propB,
                RECIPIENT_2,
                50_000_000
            ) == uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED)
        );
        assert(treasury.getReconsiderationState(orgA).count == 1);

        // 6. Reserved funds cannot be withdrawn
        vm.prank(MANAGER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.InsufficientAvailableFunds.selector,
                30_000_001,
                30_000_000
            )
        );
        treasury.withdrawAvailable(orgA, MANAGER_A, 30_000_001);

        // Available 30 USDC can be withdrawn
        vm.prank(MANAGER_A);
        treasury.withdrawAvailable(orgA, MANAGER_A, 30_000_000);
        assert(treasury.availableFunds(orgA) == 0);
    }

    function testCompetingApprovalsReverseOrderRemainsSolvent() public {
        _depositToOrgA(100_000_000);

        bytes32 propB = keccak256("proposal-B");
        bytes32 idB = treasury.computeCommitmentId(
            1301,
            ORIGIN_UNI,
            orgA,
            propB
        );
        vm.prank(address(gateway));
        uint8 statusB = treasury.approveCommitment(
            orgA,
            idB,
            1301,
            ORIGIN_UNI,
            propB,
            RECIPIENT_2,
            50_000_000
        );
        assert(statusB == uint8(PactTreasury.CommitmentStatus.FUNDED));

        bytes32 propA = keccak256("proposal-A");
        bytes32 idA = treasury.computeCommitmentId(
            84532,
            ORIGIN_BASE,
            orgA,
            propA
        );
        vm.prank(EXECUTOR_A);
        uint8 statusA = treasury.approveCommitment(
            orgA,
            idA,
            84532,
            ORIGIN_BASE,
            propA,
            RECIPIENT_1,
            70_000_000
        );
        assert(
            statusA == uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED)
        );
        assert(treasury.globalReserved() == 50_000_000);
        assert(treasury.availableFunds(orgA) == 50_000_000);
    }

    function testLocalCallerCannotImpersonateRemoteOrigin() public {
        _depositToOrgA(100_000_000);

        bytes32 propEth = keccak256("eth-prop");
        bytes32 idEth = treasury.computeCommitmentId(
            11155111,
            ORIGIN_ETH,
            orgA,
            propEth
        );

        vm.prank(EXECUTOR_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.LocalCallerCannotImpersonateRemoteOrigin.selector,
                11155111,
                EXECUTOR_A
            )
        );
        treasury.approveCommitment(
            orgA,
            idEth,
            11155111,
            ORIGIN_ETH,
            propEth,
            RECIPIENT_1,
            20_000_000
        );
    }

    function testRejectConflictingApprovalAndInvalidIds() public {
        _depositToOrgA(100_000_000);

        bytes32 propA = keccak256("proposal-A");
        bytes32 idA = treasury.computeCommitmentId(
            84532,
            ORIGIN_BASE,
            orgA,
            propA
        );

        // Wrong commitmentId
        vm.prank(EXECUTOR_A);
        vm.expectRevert(PactTreasury.InvalidCommitmentId.selector);
        treasury.approveCommitment(
            orgA,
            keccak256("wrong"),
            84532,
            ORIGIN_BASE,
            propA,
            RECIPIENT_1,
            20_000_000
        );

        // Valid approval
        vm.prank(EXECUTOR_A);
        treasury.approveCommitment(
            orgA,
            idA,
            84532,
            ORIGIN_BASE,
            propA,
            RECIPIENT_1,
            20_000_000
        );

        // Conflicting amount
        vm.prank(EXECUTOR_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.ConflictingCommitment.selector,
                orgA,
                idA
            )
        );
        treasury.approveCommitment(
            orgA,
            idA,
            84532,
            ORIGIN_BASE,
            propA,
            RECIPIENT_1,
            25_000_000
        );

        // Unauthorized caller
        vm.prank(ATTACKER);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedRole.selector,
                orgA,
                ATTACKER,
                IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
            )
        );
        treasury.approveCommitment(
            orgA,
            idA,
            84532,
            ORIGIN_BASE,
            propA,
            RECIPIENT_1,
            20_000_000
        );
    }

    function testFuzzCompetingApprovalsPreserveSolvency(
        uint64 dep,
        uint64 amt1,
        uint64 amt2
    ) public {
        if (dep == 0) dep = 1;
        if (amt1 == 0) amt1 = 1;
        if (amt2 == 0) amt2 = 1;
        _depositToOrgA(uint256(dep));

        bytes32 p1 = keccak256(abi.encode("p1", amt1));
        bytes32 id1 = treasury.computeCommitmentId(84532, ORIGIN_BASE, orgA, p1);
        vm.prank(EXECUTOR_A);
        treasury.approveCommitment(
            orgA,
            id1,
            84532,
            ORIGIN_BASE,
            p1,
            RECIPIENT_1,
            uint256(amt1)
        );

        bytes32 p2 = keccak256(abi.encode("p2", amt2));
        bytes32 id2 = treasury.computeCommitmentId(11155111, ORIGIN_ETH, orgA, p2);
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgA,
            id2,
            11155111,
            ORIGIN_ETH,
            p2,
            RECIPIENT_2,
            uint256(amt2)
        );

        (uint256 bal, uint256 res, uint256 avail, , ) = treasury
            .getOrgAccounting(orgA);
        uint256 expected = amt1 <= dep ? uint256(amt1) : 0;
        bool funded1 = expected != 0;
        bool funded2 = uint256(amt2) <= uint256(dep) - expected;

        if (funded2) expected += uint256(amt2);

        assert(bal == uint256(dep));
        assert(res == expected);
        assert(avail == uint256(dep) - expected);
        assert(treasury.globalReserved() == expected);
        assert(treasury.globalBalance() == uint256(dep));
        assert(treasury.actualUsdcCustody() == uint256(dep));

        assert(treasury.isQueuedUnfunded(orgA, id1) == !funded1);
        assert(treasury.isQueuedUnfunded(orgA, id2) == !funded2);

        uint256 expectedCount =
            (funded1 ? uint256(0) : uint256(1)) +
            (funded2 ? uint256(0) : uint256(1));

        assert(treasury.getReconsiderationState(orgA).count == expectedCount);
    }

    function testRejectLocalOriginImpersonation() public {
        _depositToOrgA(100_000_000);

        address otherExecutor = address(0x9001);

        vm.prank(ADMIN_A);
        registry.grantRole(
            orgA,
            otherExecutor,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );

        bytes32 ref = keccak256("impersonation");
        bytes32 id = treasury.computeCommitmentId(
            84532, ORIGIN_BASE, orgA, ref
        );

        vm.prank(otherExecutor);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.LocalOriginCallerMismatch.selector,
                otherExecutor,
                ORIGIN_BASE
            )
        );

        treasury.approveCommitment(
            orgA, id, 84532, ORIGIN_BASE,
            ref, RECIPIENT_1, 70_000_000
        );

        assert(treasury.globalReserved() == 0);
        assert(treasury.availableFunds(orgA) == 100_000_000);
    }

    function testRejectTreasuryAsRecipient() public {
        _depositToOrgA(100_000_000);

        bytes32 ref = keccak256("self-recipient");
        bytes32 id = treasury.computeCommitmentId(
            84532, ORIGIN_BASE, orgA, ref
        );

        vm.prank(EXECUTOR_A);
        vm.expectRevert(PactTreasury.InvalidAddress.selector);

        treasury.approveCommitment(
            orgA, id, 84532, ORIGIN_BASE,
            ref, address(treasury), 20_000_000
        );

        vm.prank(MANAGER_A);
        vm.expectRevert(PactTreasury.InvalidAddress.selector);

        treasury.withdrawAvailable(
            orgA, address(treasury), 20_000_000
        );

        assert(treasury.globalReserved() == 0);
        assert(treasury.globalBalance() == 100_000_000);
        assert(treasury.actualUsdcCustody() == 100_000_000);
    }

    function testCrossOrganizationReservationIsolation() public {
        _depositToOrgA(100_000_000);

        address adminB = address(0x9002);
        bytes32 orgB = registry.createOrganization(
            "Org Beta", adminB
        );

        vm.prank(adminB);
        registry.configureOrigin(
            orgB, 11155111, ORIGIN_ETH, true
        );

        bytes32 ref = keccak256("shared-proposal");

        bytes32 idA = treasury.computeCommitmentId(
            11155111, ORIGIN_ETH, orgA, ref
        );

        bytes32 idB = treasury.computeCommitmentId(
            11155111, ORIGIN_ETH, orgB, ref
        );

        assert(idA != idB);

        vm.prank(address(gateway));
        uint8 statusA = treasury.approveCommitment(
            orgA, idA, 11155111, ORIGIN_ETH,
            ref, RECIPIENT_1, 70_000_000
        );

        vm.prank(address(gateway));
        uint8 statusB = treasury.approveCommitment(
            orgB, idB, 11155111, ORIGIN_ETH,
            ref, RECIPIENT_2, 50_000_000
        );

        assert(statusA == uint8(
            PactTreasury.CommitmentStatus.FUNDED
        ));

        assert(statusB == uint8(
            PactTreasury.CommitmentStatus.APPROVED_UNFUNDED
        ));

        assert(treasury.availableFunds(orgA) == 30_000_000);
        assert(treasury.availableFunds(orgB) == 0);
        assert(treasury.globalReserved() == 70_000_000);
        assert(treasury.globalBalance() == 100_000_000);
        assert(treasury.isQueuedUnfunded(orgB, idB));
        assert(!treasury.isQueuedUnfunded(orgA, idB));

        usdc.mint(DEPOSITOR_A, 60_000_000);

        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), 60_000_000);

        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgB, 60_000_000);

        bytes32 refB2 = keccak256("second-proposal");

        bytes32 idB2 = treasury.computeCommitmentId(
            11155111, ORIGIN_ETH, orgB, refB2
        );

        vm.prank(address(gateway));
        uint8 statusB2 = treasury.approveCommitment(
            orgB, idB2, 11155111, ORIGIN_ETH,
            refB2, RECIPIENT_2, 40_000_000
        );

        assert(statusB2 == uint8(
            PactTreasury.CommitmentStatus.FUNDED
        ));

        assert(treasury.availableFunds(orgA) == 30_000_000);
        assert(treasury.availableFunds(orgB) == 20_000_000);
        assert(treasury.globalReserved() == 110_000_000);
        assert(treasury.globalBalance() == 160_000_000);
        assert(treasury.actualUsdcCustody() == 160_000_000);
    }


    function testRejectRevokedOriginApproval() public {
        _depositToOrgA(100_000_000);

        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, ORIGIN_ETH, false);

        bytes32 ref = keccak256("revoked");
        bytes32 id = treasury.computeCommitmentId(
            11155111, ORIGIN_ETH, orgA, ref
        );

        vm.prank(address(gateway));
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedOrigin.selector,
                orgA, uint256(11155111), ORIGIN_ETH
            )
        );

        treasury.approveCommitment(
            orgA, id, 11155111, ORIGIN_ETH,
            ref, RECIPIENT_1, 20_000_000
        );

        assert(treasury.globalReserved() == 0);
        assert(treasury.getReconsiderationState(orgA).count == 0);
    }

    function testRejectInactiveOrganizationApproval() public {
        _depositToOrgA(100_000_000);

        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgA, false);

        bytes32 ref = keccak256("inactive");
        bytes32 id = treasury.computeCommitmentId(
            84532, ORIGIN_BASE, orgA, ref
        );

        vm.prank(EXECUTOR_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.OrganizationNotActive.selector, orgA
            )
        );

        treasury.approveCommitment(
            orgA, id, 84532, ORIGIN_BASE,
            ref, RECIPIENT_1, 20_000_000
        );

        assert(treasury.globalReserved() == 0);
    }

    function testRejectUnsupportedApprovalChain() public {
        bytes32 ref = keccak256("unsupported");
        bytes32 id = treasury.computeCommitmentId(
            421614, ORIGIN_ETH, orgA, ref
        );

        vm.prank(address(gateway));
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnsupportedOriginChain.selector,
                uint256(421614)
            )
        );

        treasury.approveCommitment(
            orgA, id, 421614, ORIGIN_ETH,
            ref, RECIPIENT_1, 20_000_000
        );

        assert(treasury.globalReserved() == 0);
    }

    function testRejectInvalidApprovalInputs() public {
        _depositToOrgA(100_000_000);

        bytes32 ref = keccak256("invalid-inputs");
        bytes32 id = treasury.computeCommitmentId(
            84532, ORIGIN_BASE, orgA, ref
        );

        vm.prank(EXECUTOR_A);
        vm.expectRevert(PactTreasury.InvalidAddress.selector);
        treasury.approveCommitment(
            orgA, id, 84532, ORIGIN_BASE,
            ref, address(0), 20_000_000
        );

        vm.prank(EXECUTOR_A);
        vm.expectRevert(PactTreasury.InvalidAmount.selector);
        treasury.approveCommitment(
            orgA, id, 84532, ORIGIN_BASE,
            ref, RECIPIENT_1, 0
        );

        vm.prank(EXECUTOR_A);
        vm.expectRevert(PactTreasury.InvalidProposalRef.selector);
        treasury.approveCommitment(
            orgA, id, 84532, ORIGIN_BASE,
            bytes32(0), RECIPIENT_1, 20_000_000
        );

        assert(treasury.globalReserved() == 0);
        assert(treasury.availableFunds(orgA) == 100_000_000);
        assert(treasury.getReconsiderationState(orgA).count == 0);
    }

    function testRejectConflictingBeneficiary() public {
        _depositToOrgA(100_000_000);

        bytes32 ref = keccak256("beneficiary");
        bytes32 id = treasury.computeCommitmentId(
            84532, ORIGIN_BASE, orgA, ref
        );

        vm.prank(EXECUTOR_A);
        treasury.approveCommitment(
            orgA, id, 84532, ORIGIN_BASE,
            ref, RECIPIENT_1, 20_000_000
        );

        vm.prank(EXECUTOR_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.ConflictingCommitment.selector,
                orgA, id
            )
        );

        treasury.approveCommitment(
            orgA, id, 84532, ORIGIN_BASE,
            ref, RECIPIENT_2, 20_000_000
        );

        (address recipient,,,,,,) = treasury.getCommitment(orgA, id);

        assert(recipient == RECIPIENT_1);
        assert(treasury.globalReserved() == 20_000_000);
        assert(treasury.availableFunds(orgA) == 80_000_000);
    }

    function testRejectCrossOrganizationExecutor() public {
        bytes32 orgB = registry.createOrganization(
            "Org Beta", address(0x9002)
        );

        vm.prank(address(0x9002));
        registry.configureOrigin(orgB, 84532, ORIGIN_BASE, true);

        bytes32 ref = keccak256("cross-org-executor");
        bytes32 id = treasury.computeCommitmentId(
            84532, ORIGIN_BASE, orgB, ref
        );

        vm.prank(EXECUTOR_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedRole.selector,
                orgB,
                EXECUTOR_A,
                IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
            )
        );

        treasury.approveCommitment(
            orgB, id, 84532, ORIGIN_BASE,
            ref, RECIPIENT_1, 20_000_000
        );

        assert(treasury.globalReserved() == 0);
        assert(treasury.getReconsiderationState(orgB).count == 0);
    }

}
