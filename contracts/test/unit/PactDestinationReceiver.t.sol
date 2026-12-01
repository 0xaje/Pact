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
}
