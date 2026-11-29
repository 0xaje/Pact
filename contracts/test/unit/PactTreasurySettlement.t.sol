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

interface VmSettlement {
    function prank(address) external;
    function expectRevert(bytes4) external;
    function expectRevert(bytes calldata) external;
}

contract SettlementGatewayFixture {}

contract PactTreasurySettlementTest {
    VmSettlement private constant vm =
        VmSettlement(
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
    SettlementGatewayFixture private gateway;

    bytes32 private orgId;

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();

        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            PROTOCOL_ADMIN
        );

        gateway = new SettlementGatewayFixture();

        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(gateway));

        orgId = registry.createOrganization(
            "Settlement Organization",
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

    function _assertAccounting(
        uint256 balance,
        uint256 reserved,
        uint256 available,
        uint256 paid
    ) internal view {
        (
            uint256 b,
            uint256 r,
            uint256 a,
            uint256 p,
            uint256 released
        ) = treasury.getOrgAccounting(orgId);

        assert(b == balance);
        assert(r == reserved);
        assert(a == available);
        assert(p == paid);
        assert(released == 0);

        assert(treasury.globalBalance() == balance);
        assert(treasury.globalReserved() == reserved);
        assert(treasury.actualUsdcCustody() == balance);
        assert(treasury.custodyDeficit() == 0);
    }

    function testMandatorySettlementScenario() public {
        _deposit(100_000_000);

        bytes32 a = _approve(
            keccak256("commitment-A"),
            BENEFICIARY,
            70_000_000
        );

        bytes32 b = _approve(
            keccak256("commitment-B"),
            address(0xCAFE),
            50_000_000
        );

        _assertAccounting(
            100_000_000,
            70_000_000,
            30_000_000,
            0
        );

        assert(treasury.isQueuedUnfunded(orgId, b));

        uint8 status = _settle(
            a, 1, BENEFICIARY, 20_000_000
        );

        assert(status == uint8(
            PactTreasury.CommitmentStatus.PARTIALLY_PAID
        ));

        _assertAccounting(
            80_000_000,
            50_000_000,
            30_000_000,
            20_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);

        // Exact duplicate must not transfer additional funds.
        _settle(a, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000,
            50_000_000,
            30_000_000,
            20_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);

        status = _settle(
            a, 2, BENEFICIARY, 50_000_000
        );

        assert(status == uint8(
            PactTreasury.CommitmentStatus.COMPLETED
        ));

        _assertAccounting(
            30_000_000,
            0,
            30_000_000,
            70_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 70_000_000);
        assert(treasury.isQueuedUnfunded(orgId, b));

        // Replay after completion must also remain harmless.
        _settle(a, 2, BENEFICIARY, 50_000_000);

        assert(usdc.balanceOf(BENEFICIARY) == 70_000_000);

        _assertAccounting(
            30_000_000,
            0,
            30_000_000,
            70_000_000
        );
    }

    function testMultipleDynamicMilestones() public {
        _deposit(137_500_000);

        address recipient = address(0x123456);

        bytes32 id = _approve(
            keccak256("dynamic-commitment"),
            recipient,
            91_750_000
        );

        _settle(id, 17, recipient, 11_250_000);
        _settle(id, 93, recipient, 30_500_000);
        _settle(id, 201, recipient, 50_000_000);

        assert(usdc.balanceOf(recipient) == 91_750_000);

        _assertAccounting(
            45_750_000,
            0,
            45_750_000,
            91_750_000
        );

        bytes32 milestoneId =
            treasury.computeMilestoneId(id, 93);

        PactTreasury.MilestoneRecord memory record =
            treasury.getMilestone(
                orgId,
                id,
                milestoneId
            );

        assert(record.settled);
        assert(record.amount == 30_500_000);
        assert(record.recipient == recipient);
    }

    function testFuzzDynamicSettlement(
        uint96 rawCommitment,
        uint96 rawPayment,
        uint96 extra,
        uint256 sequence
    ) public {
        uint256 committed = uint256(rawCommitment) + 1;
        uint256 payment =
            (uint256(rawPayment) % committed) + 1;

        uint256 surplus = uint256(extra);
        uint256 deposited = committed + surplus;

        if (sequence == 0) sequence = 1;

        _deposit(deposited);

        bytes32 id = _approve(
            keccak256("fuzz-commitment"),
            BENEFICIARY,
            committed
        );

        _settle(id, sequence, BENEFICIARY, payment);

        _assertAccounting(
            deposited - payment,
            committed - payment,
            surplus,
            payment
        );

        assert(usdc.balanceOf(BENEFICIARY) == payment);

        // Repeat the same instruction.
        _settle(id, sequence, BENEFICIARY, payment);

        assert(usdc.balanceOf(BENEFICIARY) == payment);

        _assertAccounting(
            deposited - payment,
            committed - payment,
            surplus,
            payment
        );

        if (payment < committed) {
            uint256 nextSequence =
                sequence == type(uint256).max
                    ? 1
                    : sequence + 1;

            _settle(
                id,
                nextSequence,
                BENEFICIARY,
                committed - payment
            );
        }

        assert(usdc.balanceOf(BENEFICIARY) == committed);

        _assertAccounting(
            surplus,
            0,
            surplus,
            committed
        );
    }

    function testRejectUnauthorizedSettlement() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("unauthorized-payment"),
            BENEFICIARY,
            70_000_000
        );

        address[5] memory unauthorized = [
            ADMIN,
            MANAGER,
            EXECUTOR,
            DEPOSITOR,
            address(0xDEAD)
        ];

        for (uint256 i = 0; i < unauthorized.length; i++) {
            vm.prank(unauthorized[i]);

            vm.expectRevert(
                abi.encodeWithSelector(
                    PactTreasury.UnauthorizedRole.selector,
                    orgId,
                    unauthorized[i],
                    IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
                )
            );

            treasury.settleMilestone(
                orgId,
                id,
                1,
                BENEFICIARY,
                20_000_000
            );
        }

        _assertAccounting(
            100_000_000,
            70_000_000,
            30_000_000,
            0
        );

        assert(usdc.balanceOf(BENEFICIARY) == 0);
    }

    function testRejectRevokedVerifier() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("revoked-verifier"),
            BENEFICIARY,
            70_000_000
        );

        vm.prank(ADMIN);
        registry.revokeRole(
            orgId,
            VERIFIER,
            IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedRole.selector,
                orgId,
                VERIFIER,
                IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
            )
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        assert(usdc.balanceOf(BENEFICIARY) == 0);

        _assertAccounting(
            100_000_000,
            70_000_000,
            30_000_000,
            0
        );
    }

    function testRejectInvalidSettlementInputs() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("invalid-inputs"),
            BENEFICIARY,
            70_000_000
        );

        vm.expectRevert(
            PactTreasury.InvalidMilestoneSequence.selector
        );
        _settle(id, 0, BENEFICIARY, 20_000_000);

        vm.expectRevert(
            PactTreasury.InvalidBeneficiary.selector
        );
        _settle(id, 1, address(0xDEAD), 20_000_000);

        vm.expectRevert(
            PactTreasury.InvalidBeneficiary.selector
        );
        _settle(id, 1, address(0), 20_000_000);

        vm.expectRevert(
            PactTreasury.InvalidBeneficiary.selector
        );
        _settle(id, 1, address(treasury), 20_000_000);

        vm.expectRevert(
            PactTreasury.InvalidAmount.selector
        );
        _settle(id, 1, BENEFICIARY, 0);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.ExceedsOutstanding.selector,
                70_000_001,
                70_000_000
            )
        );
        _settle(id, 1, BENEFICIARY, 70_000_001);

        _assertAccounting(
            100_000_000,
            70_000_000,
            30_000_000,
            0
        );

        assert(usdc.balanceOf(BENEFICIARY) == 0);
    }

    function testRejectConflictingMilestoneReplay() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("conflicting-replay"),
            BENEFICIARY,
            70_000_000
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        bytes32 milestoneId =
            treasury.computeMilestoneId(id, 1);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.ConflictingMilestone.selector,
                milestoneId
            )
        );
        _settle(id, 1, BENEFICIARY, 25_000_000);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.ConflictingMilestone.selector,
                milestoneId
            )
        );
        _settle(id, 1, address(0xDEAD), 20_000_000);

        _assertAccounting(
            80_000_000,
            50_000_000,
            30_000_000,
            20_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);
    }

    function testRejectUnfundedSettlement() public {
        _deposit(30_000_000);

        bytes32 id = _approve(
            keccak256("unfunded-payment"),
            BENEFICIARY,
            70_000_000
        );

        vm.expectRevert(
            PactTreasury.CommitmentNotFunded.selector
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        assert(treasury.isQueuedUnfunded(orgId, id));

        _assertAccounting(
            30_000_000,
            0,
            30_000_000,
            0
        );

        assert(usdc.balanceOf(BENEFICIARY) == 0);
    }

    function testRejectNewPaymentAfterCompletion() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("completed-payment"),
            BENEFICIARY,
            70_000_000
        );

        _settle(id, 1, BENEFICIARY, 70_000_000);

        vm.expectRevert(
            PactTreasury.CommitmentAlreadyFinalized.selector
        );

        _settle(id, 2, BENEFICIARY, 1);

        _assertAccounting(
            30_000_000,
            0,
            30_000_000,
            70_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 70_000_000);
    }

    function testRejectUnknownCommitment() public {
        vm.expectRevert(
            PactTreasury.CommitmentNotFound.selector
        );

        _settle(
            keccak256("unknown-commitment"),
            1,
            BENEFICIARY,
            1
        );

        _assertAccounting(0, 0, 0, 0);
    }

    function testCrossOrganizationSettlementIsolation() public {
        _deposit(100_000_000);

        bytes32 idA = _approve(
            keccak256("organization-A"),
            BENEFICIARY,
            70_000_000
        );

        address adminB = address(0xB001);
        address verifierB = address(0xB002);
        address executorB = address(0xB003);
        address recipientB = address(0xB004);

        bytes32 orgB = registry.createOrganization(
            "Independent Organization",
            adminB
        );

        vm.prank(adminB);
        registry.grantRole(
            orgB,
            verifierB,
            IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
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

        bytes32 refB = keccak256("organization-B");

        bytes32 idB = treasury.computeCommitmentId(
            84532, executorB, orgB, refB
        );

        vm.prank(executorB);
        treasury.approveCommitment(
            orgB,
            idB,
            84532,
            executorB,
            refB,
            recipientB,
            41_000_000
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedRole.selector,
                orgId,
                verifierB,
                IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
            )
        );

        vm.prank(verifierB);
        treasury.settleMilestone(
            orgId, idA, 1, BENEFICIARY, 20_000_000
        );

        vm.expectRevert(
            PactTreasury.CommitmentNotFound.selector
        );

        vm.prank(verifierB);
        treasury.settleMilestone(
            orgB, idA, 1, BENEFICIARY, 20_000_000
        );

        _settle(idA, 1, BENEFICIARY, 20_000_000);

        vm.prank(verifierB);
        treasury.settleMilestone(
            orgB, idB, 1, recipientB, 13_000_000
        );

        {
            (uint256 b, uint256 r, uint256 a,
             uint256 paid, ) =
                treasury.getOrgAccounting(orgId);

            assert(b == 80_000_000);
            assert(r == 50_000_000);
            assert(a == 30_000_000);
            assert(paid == 20_000_000);
        }

        {
            (uint256 b, uint256 r, uint256 a,
             uint256 paid, ) =
                treasury.getOrgAccounting(orgB);

            assert(b == 70_000_000);
            assert(r == 28_000_000);
            assert(a == 42_000_000);
            assert(paid == 13_000_000);
        }

        assert(treasury.globalBalance() == 150_000_000);
        assert(treasury.globalReserved() == 78_000_000);
        assert(treasury.actualUsdcCustody() == 150_000_000);

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);
        assert(usdc.balanceOf(recipientB) == 13_000_000);
    }

    function testGatewayAndLocalReplayProtection() public {
        _deposit(100_000_000);

        address remoteOrigin = address(0x3002);

        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId, 11155111, remoteOrigin, true
        );

        bytes32 ref = keccak256("remote-settlement");

        bytes32 id = treasury.computeCommitmentId(
            11155111, remoteOrigin, orgId, ref
        );

        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            id,
            11155111,
            remoteOrigin,
            ref,
            BENEFICIARY,
            70_000_000
        );

        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId,
            id,
            1,
            BENEFICIARY,
            20_000_000,
            11155111,
            remoteOrigin
        );

        // Local replay of remote execution.
        _settle(id, 1, BENEFICIARY, 20_000_000);

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);

        _settle(id, 2, BENEFICIARY, 10_000_000);

        // Remote replay of local execution.
        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId,
            id,
            2,
            BENEFICIARY,
            10_000_000,
            11155111,
            remoteOrigin
        );

        assert(usdc.balanceOf(BENEFICIARY) == 30_000_000);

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
        treasury.settleRemoteMilestone(
            orgId,
            id,
            3,
            BENEFICIARY,
            40_000_000,
            11155111,
            remoteOrigin
        );

        // Authorized local recovery remains possible.
        _settle(id, 3, BENEFICIARY, 40_000_000);

        _assertAccounting(
            30_000_000, 0, 30_000_000, 70_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 70_000_000);
    }

    function testSettlementTransferFailureRollsBackCompletely() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("failed-transfer"),
            BENEFICIARY,
            70_000_000
        );

        bytes32 milestoneId =
            treasury.computeMilestoneId(id, 1);

        usdc.setForceFailTransfer(true);

        vm.expectRevert(
            SafeERC20Minimal.ERC20TransferFailed.selector
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );

        assert(usdc.balanceOf(BENEFICIARY) == 0);

        assert(
            !treasury.getMilestone(
                orgId, id, milestoneId
            ).settled
        );

        usdc.setForceFailTransfer(false);

        // Retry the original instruction.
        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000, 50_000_000, 30_000_000, 20_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);
    }

    function testRejectSettlementTransferMismatch() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("transfer-mismatch"),
            BENEFICIARY,
            70_000_000
        );

        usdc.setOutgoingFeeAmount(1_000_000);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.TransferAmountMismatch.selector,
                uint256(20_000_000),
                uint256(20_000_000),
                uint256(19_000_000)
            )
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );

        assert(usdc.balanceOf(BENEFICIARY) == 0);

        assert(
            !treasury.getMilestone(
                orgId,
                id,
                treasury.computeMilestoneId(id, 1)
            ).settled
        );

        usdc.setOutgoingFeeAmount(0);

        _settle(id, 1, BENEFICIARY, 20_000_000);

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);
    }

    function testSettlementReentrancyBlocked() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("reentrancy"),
            BENEFICIARY,
            70_000_000
        );

        // Grant the fixture role to ensure the attack
        // is stopped by reentrancy protection itself.
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            address(usdc),
            IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
        );

        usdc.setReenterHook(
            address(treasury),
            abi.encodeWithSelector(
                treasury.settleMilestone.selector,
                orgId,
                id,
                uint256(2),
                BENEFICIARY,
                uint256(10_000_000)
            )
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        assert(!usdc.lastReenterSuccess());

        assert(
            keccak256(usdc.lastReenterReturnData()) ==
            keccak256(
                abi.encodeWithSelector(
                    PactTreasury.ReentrancyGuardReentrantCall.selector
                )
            )
        );

        assert(
            !treasury.getMilestone(
                orgId,
                id,
                treasury.computeMilestoneId(id, 2)
            ).settled
        );

        _assertAccounting(
            80_000_000, 50_000_000, 30_000_000, 20_000_000
        );

        assert(usdc.balanceOf(BENEFICIARY) == 20_000_000);
    }

    function testCustodyDeficitBlocksFinancialOutflows() public {
        _deposit(100_000_000);

        bytes32 id = _approve(
            keccak256("custody-deficit"),
            BENEFICIARY,
            70_000_000
        );

        // Local adversarial fixture only:
        // reproduce an external reduction in token custody.
        vm.prank(address(treasury));
        usdc.transfer(address(0xDEAD), 10_000_000);

        assert(treasury.actualUsdcCustody() == 90_000_000);
        assert(treasury.globalBalance() == 100_000_000);
        assert(treasury.custodyDeficit() == 10_000_000);

        bytes memory expectedError = abi.encodeWithSelector(
            PactTreasury.CustodyDeficit.selector,
            uint256(100_000_000),
            uint256(90_000_000)
        );

        vm.expectRevert(expectedError);
        _settle(id, 1, BENEFICIARY, 20_000_000);

        vm.expectRevert(expectedError);
        vm.prank(MANAGER);
        treasury.withdrawAvailable(
            orgId, BENEFICIARY, 10_000_000
        );

        bytes32 newRef =
            keccak256("new-reservation-during-deficit");

        bytes32 newId = treasury.computeCommitmentId(
            84532,
            EXECUTOR,
            orgId,
            newRef
        );

        vm.expectRevert(expectedError);
        vm.prank(EXECUTOR);

        treasury.approveCommitment(
            orgId,
            newId,
            84532,
            EXECUTOR,
            newRef,
            BENEFICIARY,
            10_000_000
        );

        assert(treasury.globalBalance() == 100_000_000);
        assert(treasury.globalReserved() == 70_000_000);
        assert(usdc.balanceOf(BENEFICIARY) == 0);

        // Restore custody without creating new ledger credit.
        vm.prank(address(0xDEAD));
        usdc.transfer(address(treasury), 10_000_000);

        assert(treasury.custodyDeficit() == 0);

        _settle(id, 1, BENEFICIARY, 20_000_000);

        _assertAccounting(
            80_000_000, 50_000_000, 30_000_000, 20_000_000
        );
    }

    function _prepareAuthorizationTest()
        internal returns (bytes32 id)
    {
        _deposit(100_000_000);

        id = _approve(
            keccak256("authorization-test"),
            BENEFICIARY,
            70_000_000
        );
    }

    function _configureSettlementOrigin(
        uint256 chainId,
        address emitter,
        bool active
    ) internal {
        vm.prank(ADMIN);
        registry.configureOrigin(
            orgId, chainId, emitter, active
        );
    }

    function testRejectUnauthorizedRemoteCaller() public {
        bytes32 id = _prepareAuthorizationTest();

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedSettlementGateway.selector,
                VERIFIER
            )
        );

        vm.prank(VERIFIER);
        treasury.settleRemoteMilestone(
            orgId, id, 1, BENEFICIARY,
            20_000_000, 84532, EXECUTOR
        );

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );
    }

    function testRejectGatewayLocalSettlementBypass() public {
        bytes32 id = _prepareAuthorizationTest();

        vm.expectRevert(
            PactTreasury.GatewayMustUseRemoteSettlement.selector
        );

        vm.prank(address(gateway));
        treasury.settleMilestone(
            orgId, id, 1, BENEFICIARY, 20_000_000
        );

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );
    }

    function testRejectPrivilegedGatewayLocalBypass() public {
        bytes32 id = _prepareAuthorizationTest();

        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            address(gateway),
            IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
        );

        vm.expectRevert(
            PactTreasury.GatewayMustUseRemoteSettlement.selector
        );

        vm.prank(address(gateway));
        treasury.settleMilestone(
            orgId, id, 1, BENEFICIARY, 20_000_000
        );

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );
    }

    function testRejectIncorrectActualSourceContract() public {
        bytes32 id = _prepareAuthorizationTest();

        address validOrigin = address(0x3002);
        address invalidOrigin = address(0xDEAD);

        _configureSettlementOrigin(
            11155111, validOrigin, true
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedOrigin.selector,
                orgId,
                uint256(11155111),
                invalidOrigin
            )
        );

        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId, id, 1, BENEFICIARY,
            20_000_000, 11155111, invalidOrigin
        );

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );
    }

    function testRejectUnsupportedSettlementSourceChain() public {
        bytes32 id = _prepareAuthorizationTest();

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnsupportedOriginChain.selector,
                uint256(421614)
            )
        );

        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId, id, 1, BENEFICIARY,
            20_000_000, 421614, EXECUTOR
        );

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );
    }

    function testRejectRevokedActualSettlementOrigin() public {
        bytes32 id = _prepareAuthorizationTest();

        address remoteOrigin = address(0x3002);

        _configureSettlementOrigin(
            11155111, remoteOrigin, true
        );

        _configureSettlementOrigin(
            11155111, remoteOrigin, false
        );

        // Original approval origin remains authorized.
        assert(
            registry.isAuthorizedOrigin(
                orgId, 84532, EXECUTOR
            )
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
        treasury.settleRemoteMilestone(
            orgId, id, 1, BENEFICIARY,
            20_000_000, 11155111, remoteOrigin
        );

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );
    }

    function testRejectCrossOrganizationSettlementOrigin() public {
        bytes32 id = _prepareAuthorizationTest();

        address otherAdmin = address(0xB001);
        address otherOrigin = address(0xB002);

        bytes32 otherOrg = registry.createOrganization(
            "Independent Organization",
            otherAdmin
        );

        vm.prank(otherAdmin);
        registry.configureOrigin(
            otherOrg, 11155111, otherOrigin, true
        );

        assert(
            registry.isAuthorizedOrigin(
                otherOrg, 11155111, otherOrigin
            )
        );

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedOrigin.selector,
                orgId,
                uint256(11155111),
                otherOrigin
            )
        );

        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId, id, 1, BENEFICIARY,
            20_000_000, 11155111, otherOrigin
        );

        _assertAccounting(
            100_000_000, 70_000_000, 30_000_000, 0
        );
    }

    function testAcceptDifferentAuthorizedSettlementOrigin() public {
        bytes32 id = _prepareAuthorizationTest();

        address ethereumOrigin = address(0x3002);
        address unichainOrigin = address(0x3003);

        _configureSettlementOrigin(
            11155111, ethereumOrigin, true
        );

        _configureSettlementOrigin(
            1301, unichainOrigin, true
        );

        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId, id, 1, BENEFICIARY,
            20_000_000, 11155111, ethereumOrigin
        );

        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId, id, 2, BENEFICIARY,
            15_000_000, 1301, unichainOrigin
        );

        _settle(id, 3, BENEFICIARY, 35_000_000);

        _assertAccounting(
            30_000_000, 0, 30_000_000, 70_000_000
        );

        assert(
            usdc.balanceOf(BENEFICIARY) == 70_000_000
        );
    }

    function testRejectConflictingLocalRemoteReplay() public {
        bytes32 id = _prepareAuthorizationTest();

        address remoteOrigin = address(0x3002);

        _configureSettlementOrigin(
            11155111, remoteOrigin, true
        );

        _settle(id, 1, BENEFICIARY, 20_000_000);

        bytes32 milestoneId =
            treasury.computeMilestoneId(id, 1);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.ConflictingMilestone.selector,
                milestoneId
            )
        );

        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId, id, 1, BENEFICIARY,
            25_000_000, 11155111, remoteOrigin
        );

        // Exact replay remains idempotent.
        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId, id, 1, BENEFICIARY,
            20_000_000, 11155111, remoteOrigin
        );

        _assertAccounting(
            80_000_000, 50_000_000, 30_000_000, 20_000_000
        );

        assert(
            usdc.balanceOf(BENEFICIARY) == 20_000_000
        );
    }

}
