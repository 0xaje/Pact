// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {PactDestinationReceiver} from "../../src/destination/PactDestinationReceiver.sol";
import {PactOrganizationRegistry} from "../../src/core/PactOrganizationRegistry.sol";
import {PactTreasury} from "../../src/core/PactTreasury.sol";
import {TestUSDCFixture} from "../fixtures/TestUSDCFixture.sol";

interface VmReceiver {
    function chainId(uint256) external;
    function etch(address, bytes calldata) external;
    function prank(address) external;
    function expectRevert() external;
    function expectRevert(bytes4) external;
    function expectRevert(bytes calldata) external;
}

contract PactDestinationReceiverTest {
    VmReceiver private constant vm = VmReceiver(address(uint160(uint256(keccak256("hevm cheat code")))));
    address private constant PROXY = address(0xA101);
    address private constant REACTIVE = address(0xA102);
    address private constant ADMIN = address(0xA103);
    address private constant PROTOCOL_ADMIN = address(0xA104);
    address private constant ORIGIN = address(0xA105);
    address private constant BENEFICIARY = address(0xA106);
    uint256 private constant ORIGIN_CHAIN = 11155111;
    uint64 private constant GENERATION = 1;

    PactDestinationReceiver private receiver;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;
    TestUSDCFixture private usdc;
    bytes32 private orgId;
    bytes32 private proposal;
    bytes32 private commitmentId;
    bytes32 private executionId;
    bytes32 private payloadHash;

    function setUp() public {
        vm.chainId(84532);
        TestUSDCFixture fixture = new TestUSDCFixture();
        address approvedUsdc = 0x036CbD53842c5426634e7929541eC2318f3dCF7e;
        vm.etch(approvedUsdc, address(fixture).code);
        usdc = TestUSDCFixture(approvedUsdc);
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(address(usdc), address(registry), PROTOCOL_ADMIN);
        receiver = new PactDestinationReceiver(PROXY, REACTIVE, address(treasury));
        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(receiver));
        orgId = registry.createOrganization("Receiver Integration", ADMIN);
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, ORIGIN_CHAIN, ORIGIN, true);
        proposal = keccak256("receiver-proposal");
        commitmentId = treasury.computeCommitmentId(ORIGIN_CHAIN, ORIGIN, orgId, proposal);
        uint64 epoch = registry.orgEpoch(orgId);
        executionId = keccak256(abi.encode("PACT_EXEC_V2", uint8(1), ORIGIN_CHAIN, ORIGIN, orgId, epoch, GENERATION, commitmentId));
        payloadHash = keccak256(abi.encode("PACT_PAY_V2", uint8(1), orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, uint256(20_000_000)));
    }

    function _approve(bytes32 id, bytes32 hash) internal {
        uint64 epoch = registry.orgEpoch(orgId);
        vm.prank(PROXY);
        receiver.executeApprove(REACTIVE, id, hash, orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, 20_000_000);
    }

    function testAuthenticatedApprovalUpdatesRealTreasuryAndDuplicateDoesNotDoubleReserve() public {
        usdc.mint(ADMIN, 30_000_000);
        vm.prank(ADMIN);
        usdc.approve(address(treasury), 30_000_000);
        vm.prank(ADMIN);
        treasury.deposit(orgId, 30_000_000);
        _approve(executionId, payloadHash);
        assert(treasury.globalReserved() == 20_000_000);
        assert(receiver.executedPayload(executionId) == payloadHash);
        _approve(executionId, payloadHash);
        assert(treasury.globalReserved() == 20_000_000);
    }

    function testRejectDirectCaller() public {
        uint64 epoch = registry.orgEpoch(orgId);
        vm.expectRevert(abi.encodeWithSelector(bytes4(keccak256("UnauthorizedService(address)")), address(this)));
        receiver.executeApprove(REACTIVE, executionId, payloadHash, orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, 20_000_000);
    }

    function testRejectIncorrectReactiveSender() public {
        uint64 epoch = registry.orgEpoch(orgId);
        vm.expectRevert(abi.encodeWithSelector(bytes4(keccak256("UnauthorizedReactiveSender(address)")), address(0xBAD)));
        vm.prank(PROXY);
        receiver.executeApprove(address(0xBAD), executionId, payloadHash, orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, 20_000_000);
    }

    function testRejectTamperedPayload() public {
        uint64 epoch = registry.orgEpoch(orgId);
        vm.expectRevert(PactDestinationReceiver.InvalidPayloadIdentity.selector);
        vm.prank(PROXY);
        receiver.executeApprove(REACTIVE, executionId, keccak256("tampered"), orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, 20_000_000);
        assert(receiver.executedPayload(executionId) == bytes32(0));
    }

    function testRejectForgedExecutionIdentity() public {
        uint64 epoch = registry.orgEpoch(orgId);
        vm.expectRevert(PactDestinationReceiver.InvalidExecutionIdentity.selector);
        vm.prank(PROXY);
        receiver.executeApprove(REACTIVE, keccak256("forged"), payloadHash, orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, 20_000_000);
    }

    function testRejectRevokedOrigin() public {
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, ORIGIN_CHAIN, ORIGIN, false);
        uint64 epoch = registry.orgEpoch(orgId);
        vm.expectRevert(PactDestinationReceiver.InvalidSourceOrigin.selector);
        vm.prank(PROXY);
        receiver.executeApprove(REACTIVE, executionId, payloadHash, orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, 20_000_000);
    }
    function _fundAndApprove() internal {
        usdc.mint(ADMIN, 30_000_000);
        vm.prank(ADMIN);
        usdc.approve(address(treasury), 30_000_000);
        vm.prank(ADMIN);
        treasury.deposit(orgId, 30_000_000);
        _approve(executionId, payloadHash);
    }

    function _settlementIdentity(uint256 sequence, uint256 amount)
        internal view returns (bytes32 id, bytes32 hash, uint64 epoch)
    {
        epoch = registry.orgEpoch(orgId);
        id = keccak256(abi.encode("PACT_EXEC_V2", uint8(2), ORIGIN_CHAIN, ORIGIN, orgId, epoch, GENERATION, commitmentId, sequence));
        hash = keccak256(abi.encode("PACT_PAY_V2", uint8(2), orgId, ADMIN, epoch, GENERATION, commitmentId, sequence, BENEFICIARY, amount, ORIGIN_CHAIN, ORIGIN));
    }

    function _settle(bytes32 id, bytes32 hash, uint64 epoch, uint256 sequence, uint256 amount) internal {
        vm.prank(PROXY);
        receiver.executeSettle(REACTIVE, id, hash, orgId, ADMIN, epoch, GENERATION, commitmentId, sequence, BENEFICIARY, amount, ORIGIN_CHAIN, ORIGIN);
    }

    function testSettlementTransfersUsdcAndDuplicateCannotPayTwice() public {
        _fundAndApprove();
        (bytes32 id, bytes32 hash, uint64 epoch) = _settlementIdentity(1, 8_000_000);
        _settle(id, hash, epoch, 1, 8_000_000);
        assert(usdc.balanceOf(BENEFICIARY) == 8_000_000);
        assert(treasury.globalReserved() == 12_000_000);
        assert(receiver.executedPayload(id) == hash);
        _settle(id, hash, epoch, 1, 8_000_000);
        assert(usdc.balanceOf(BENEFICIARY) == 8_000_000);
        assert(treasury.globalReserved() == 12_000_000);
    }

    function testSettlementTransferRevertRollsBackAndCanRetry() public {
        _fundAndApprove();
        (bytes32 id, bytes32 hash, uint64 epoch) = _settlementIdentity(1, 8_000_000);
        usdc.setForceFailTransfer(true);
        vm.prank(PROXY);
        (bool succeeded, bytes memory revertData) = address(receiver).call(
            abi.encodeCall(
                PactDestinationReceiver.executeSettle,
                (REACTIVE, id, hash, orgId, ADMIN, epoch, GENERATION, commitmentId, 1, BENEFICIARY, 8_000_000, ORIGIN_CHAIN, ORIGIN)
            )
        );
        assert(!succeeded);
        assert(revertData.length >= 4);
        bytes4 actualSelector;
        assembly { actualSelector := mload(add(revertData, 32)) }
        assert(actualSelector == bytes4(keccak256("ERC20TransferFailed()")));
        assert(receiver.executedPayload(id) == bytes32(0));
        assert(treasury.globalReserved() == 20_000_000);
        assert(usdc.balanceOf(BENEFICIARY) == 0);
        usdc.setForceFailTransfer(false);
        _settle(id, hash, epoch, 1, 8_000_000);
        assert(receiver.executedPayload(id) == hash);
        assert(usdc.balanceOf(BENEFICIARY) == 8_000_000);
    }

    function testRejectStaleGenerationAfterOriginReauthorization() public {
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, ORIGIN_CHAIN, ORIGIN, false);
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, ORIGIN_CHAIN, ORIGIN, true);
        assert(registry.originGeneration(orgId, ORIGIN_CHAIN) == 3);
        uint64 epoch = registry.orgEpoch(orgId);
        vm.expectRevert(PactDestinationReceiver.StaleOriginGeneration.selector);
        vm.prank(PROXY);
        receiver.executeApprove(REACTIVE, executionId, payloadHash, orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, 20_000_000);
    }

    function testAcceptCurrentGenerationAfterOriginReauthorization() public {
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, ORIGIN_CHAIN, ORIGIN, false);
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, ORIGIN_CHAIN, ORIGIN, true);
        uint64 generation = registry.originGeneration(orgId, ORIGIN_CHAIN);
        uint64 epoch = registry.orgEpoch(orgId);
        bytes32 id = keccak256(abi.encode("PACT_EXEC_V2", uint8(1), ORIGIN_CHAIN, ORIGIN, orgId, epoch, generation, commitmentId));
        bytes32 hash = keccak256(abi.encode("PACT_PAY_V2", uint8(1), orgId, ADMIN, epoch, generation, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, uint256(20_000_000)));
        vm.prank(PROXY);
        receiver.executeApprove(REACTIVE, id, hash, orgId, ADMIN, epoch, generation, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, BENEFICIARY, 20_000_000);
        assert(receiver.executedPayload(id) == hash);
    }

    function _cancelIdentity(uint64 generation) internal view returns (bytes32 id, bytes32 hash, uint64 epoch) {
        epoch = registry.orgEpoch(orgId);
        id = keccak256(abi.encode("PACT_EXEC_V2", uint8(3), ORIGIN_CHAIN, ORIGIN, orgId, epoch, generation, commitmentId));
        hash = keccak256(abi.encode("PACT_PAY_V2", uint8(3), orgId, ADMIN, epoch, generation, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, ORIGIN_CHAIN, ORIGIN));
    }

    function _cancel(bytes32 id, bytes32 hash, uint64 epoch, uint64 generation) internal {
        vm.prank(PROXY);
        receiver.executeCancel(REACTIVE, id, hash, orgId, ADMIN, epoch, generation, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, ORIGIN_CHAIN, ORIGIN);
    }

    function testCancelReleasesReserveAndDuplicateCannotReleaseTwice() public {
        _fundAndApprove();
        (bytes32 id, bytes32 hash, uint64 epoch) = _cancelIdentity(GENERATION);
        _cancel(id, hash, epoch, GENERATION);
        assert(treasury.globalReserved() == 0);
        assert(receiver.executedPayload(id) == hash);
        _cancel(id, hash, epoch, GENERATION);
        assert(treasury.globalReserved() == 0);
        assert(usdc.balanceOf(BENEFICIARY) == 0);
    }

    function testRejectStaleCancellationAfterOriginReauthorization() public {
        _fundAndApprove();
        (bytes32 id, bytes32 hash, uint64 epoch) = _cancelIdentity(GENERATION);
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, ORIGIN_CHAIN, ORIGIN, false);
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, ORIGIN_CHAIN, ORIGIN, true);
        vm.expectRevert(PactDestinationReceiver.StaleOriginGeneration.selector);
        vm.prank(PROXY);
        receiver.executeCancel(REACTIVE, id, hash, orgId, ADMIN, epoch, GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal, ORIGIN_CHAIN, ORIGIN);
        assert(treasury.globalReserved() == 20_000_000);
        assert(receiver.executedPayload(id) == bytes32(0));
    }

    function _reconsiderIdentity(uint256 maxScan) internal view returns (bytes32 id, bytes32 hash) {
        uint256 sourceTxHash = 12345;
        uint256 sourceLogIndex = 7;
        id = keccak256(abi.encode("PACT_EXEC_V1", uint8(4), uint256(84532), address(treasury), sourceTxHash, sourceLogIndex, bytes32(0), uint256(0)));
        hash = keccak256(abi.encode("PACT_PAY_V1", uint8(4), orgId, maxScan, sourceTxHash, sourceLogIndex, bytes32(0), uint256(0)));
    }

    function _reconsider(bytes32 id, bytes32 hash, uint256 maxScan) internal {
        vm.prank(PROXY);
        receiver.executeReconsider(REACTIVE, id, hash, orgId, maxScan, 12345, 7, bytes32(0), 0);
    }

    function testReconsiderNoWorkAcknowledgesAndDuplicateIsIdempotent() public {
        (bytes32 id, bytes32 hash) = _reconsiderIdentity(25);
        _reconsider(id, hash, 25);
        assert(receiver.executedPayload(id) == hash);
        assert(receiver.executedAction(id) == 4);
        assert(treasury.globalReserved() == 0);
        _reconsider(id, hash, 25);
        assert(treasury.globalReserved() == 0);
    }

    function testReconsiderRejectsTamperedPayloadWithoutAcknowledgment() public {
        (bytes32 id,) = _reconsiderIdentity(25);
        vm.expectRevert(PactDestinationReceiver.InvalidPayloadIdentity.selector);
        vm.prank(PROXY);
        receiver.executeReconsider(REACTIVE, id, keccak256("tampered"), orgId, 25, 12345, 7, bytes32(0), 0);
        assert(receiver.executedPayload(id) == bytes32(0));
    }

    function testReconsiderRejectsInvalidScanWithoutAcknowledgment() public {
        (bytes32 id, bytes32 hash) = _reconsiderIdentity(0);
        vm.expectRevert();
        vm.prank(PROXY);
        receiver.executeReconsider(REACTIVE, id, hash, orgId, 0, 12345, 7, bytes32(0), 0);
        assert(receiver.executedPayload(id) == bytes32(0));
    }

    /// @notice The live failed callback left no treasury record. A valid fresh callback
    /// must create an unfunded commitment and acknowledge it without reserving USDC.
    function testFreshAuthenticatedUnfundedApprovalAndDuplicateAcknowledgment() public {
        _approve(executionId, payloadHash);
        (
            address recipient,
            uint256 originalAmount,
            uint256 paidAmount,
            uint256 outstandingAmount,
            uint256 releasedAmount,
            uint8 status,
            bool wasFunded
        ) = treasury.getCommitment(orgId, commitmentId);
        assert(recipient == BENEFICIARY);
        assert(originalAmount == 20_000_000);
        assert(paidAmount == 0);
        assert(outstandingAmount == 0); // Unfunded approvals have no funded outstanding obligation.
        assert(releasedAmount == 0);
        assert(status == 1); // APPROVED_UNFUNDED
        assert(!wasFunded);
        assert(treasury.globalReserved() == 0);
        assert(receiver.executedPayload(executionId) == payloadHash);

        _approve(executionId, payloadHash);
        assert(treasury.globalReserved() == 0);
        assert(receiver.executedPayload(executionId) == payloadHash);
    }

    /// @notice A wrong Reactive sender must not create a treasury commitment.
    function testUnauthorizedSenderCannotCreateUnfundedCommitment() public {
        uint64 epoch = registry.orgEpoch(orgId);
        vm.expectRevert(abi.encodeWithSelector(
            bytes4(keccak256("UnauthorizedReactiveSender(address)")),
            address(0xBAD)
        ));
        vm.prank(PROXY);
        receiver.executeApprove(
            address(0xBAD), executionId, payloadHash, orgId, ADMIN, epoch,
            GENERATION, commitmentId, ORIGIN_CHAIN, ORIGIN, proposal,
            BENEFICIARY, 20_000_000
        );
        (, uint256 amount,,,, uint8 status,) = treasury.getCommitment(orgId, commitmentId);
        assert(amount == 0);
        assert(status == 0);
        assert(receiver.executedPayload(executionId) == bytes32(0));
    }

}
