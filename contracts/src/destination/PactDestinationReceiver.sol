// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {IPactDestinationReceiverV2} from "../interfaces/IPactDestinationReceiverV2.sol";
import {IPactOrganizationRegistry} from "../interfaces/IPactOrganizationRegistry.sol";
import {PactTreasury} from "../core/PactTreasury.sol";
import {PactCallbackSecurity} from "../security/PactServiceSecurity.sol";

/// @notice M2.04 destination execution gateway. Only the authenticated
/// Reactive CallbackProxy can submit a callback. Failed treasury calls revert,
/// preserving retryability and never emitting a false success acknowledgment.
contract PactDestinationReceiver is IPactDestinationReceiverV2, PactCallbackSecurity {
    uint256 public constant BASE_SEPOLIA = 84532;
    uint8 public constant ACTION_APPROVE = 1;
    uint8 public constant ACTION_SETTLE = 2;
    uint8 public constant ACTION_CANCEL = 3;
    uint8 public constant ACTION_RECONSIDER = 4;
    uint8 public constant RESULT_EXECUTED = 2;

    PactTreasury public immutable treasury;
    IPactOrganizationRegistry public immutable registry;
    mapping(bytes32 => bytes32) public executedPayload;
    mapping(bytes32 => uint8) public executedAction;

    error IncorrectDestinationChain();
    error InvalidExecutionIdentity();
    error InvalidPayloadIdentity();
    error InvalidOrganizationAuthority();
    error InvalidSourceOrigin();
    error StaleOriginGeneration();
    error ConflictingExecution();

    constructor(address proxy, address reactiveSender, address treasuryAddress)
        PactCallbackSecurity(proxy, reactiveSender)
    {
        if (block.chainid != BASE_SEPOLIA) revert IncorrectDestinationChain();
        if (treasuryAddress == address(0) || treasuryAddress.code.length == 0) revert InvalidAddress();
        treasury = PactTreasury(treasuryAddress);
        registry = treasury.registry();
    }

    function _authority(bytes32 orgId, address scopeAdmin, uint64 scopeEpoch) internal view {
        IPactOrganizationRegistry.Organization memory org = _organization(orgId);
        if (!org.active || org.admin != scopeAdmin || registry.orgEpoch(orgId) != scopeEpoch)
            revert InvalidOrganizationAuthority();
    }

    function _organization(bytes32 orgId) internal view returns (IPactOrganizationRegistry.Organization memory org) {
        // getOrganization is implemented by the authoritative PactOrganizationRegistry.
        (bool ok, bytes memory data) = address(registry).staticcall(
            abi.encodeWithSignature("getOrganization(bytes32)", orgId)
        );
        if (!ok || data.length == 0) revert InvalidOrganizationAuthority();
        org = abi.decode(data, (IPactOrganizationRegistry.Organization));
    }

    function _origin(bytes32 orgId, uint256 chainId, address emitter) internal view {
        if (!registry.isAuthorizedOrigin(orgId, chainId, emitter))
            revert InvalidSourceOrigin();
    }

    function _generation(bytes32 orgId, uint256 chainId, uint64 generation) internal view {
        if (generation == 0 || registry.originGeneration(orgId, chainId) != generation)
            revert StaleOriginGeneration();
    }

    function _duplicate(bytes32 id, bytes32 hash, uint8 action) internal returns (bool) {
        bytes32 existing = executedPayload[id];
        if (existing == bytes32(0)) return false;
        if (existing != hash || executedAction[id] != action) revert ConflictingExecution();
        emit DuplicateExecutionIgnored(id);
        emit CallbackExecutionAcknowledged(id, hash, action, RESULT_EXECUTED);
        return true;
    }

    function _ack(bytes32 id, bytes32 hash, uint8 action) internal {
        executedPayload[id] = hash;
        executedAction[id] = action;
        emit CallbackExecutionAcknowledged(id, hash, action, RESULT_EXECUTED);
    }

    function executeApprove(
        address reactiveSender, bytes32 id, bytes32 hash, bytes32 orgId,
        address admin, uint64 epoch, uint64 generation, bytes32 commitmentId,
        uint256 chainId, address emitter, bytes32 proposal, address recipient, uint256 amount
    ) external onlyAuthenticatedCallback(reactiveSender) {
        _authority(orgId, admin, epoch);
        _origin(orgId, chainId, emitter);
        _generation(orgId, chainId, generation);
        if (id != keccak256(abi.encode("PACT_EXEC_V2", ACTION_APPROVE, chainId, emitter, orgId, epoch, generation, commitmentId)))
            revert InvalidExecutionIdentity();
        if (hash != keccak256(abi.encode("PACT_PAY_V2", ACTION_APPROVE, orgId, admin, epoch, generation, commitmentId, chainId, emitter, proposal, recipient, amount)))
            revert InvalidPayloadIdentity();
        if (_duplicate(id, hash, ACTION_APPROVE)) return;
        treasury.approveCommitment(orgId, commitmentId, chainId, emitter, proposal, recipient, amount);
        _ack(id, hash, ACTION_APPROVE);
    }

    function executeSettle(
        address reactiveSender, bytes32 id, bytes32 hash, bytes32 orgId,
        address admin, uint64 epoch, uint64 generation, bytes32 commitmentId,
        uint256 sequence, address beneficiary, uint256 amount, uint256 sourceChain, address source
    ) external onlyAuthenticatedCallback(reactiveSender) {
        _authority(orgId, admin, epoch);
        _origin(orgId, sourceChain, source);
        _generation(orgId, sourceChain, generation);
        if (id != keccak256(abi.encode("PACT_EXEC_V2", ACTION_SETTLE, sourceChain, source, orgId, epoch, generation, commitmentId, sequence)))
            revert InvalidExecutionIdentity();
        if (hash != keccak256(abi.encode("PACT_PAY_V2", ACTION_SETTLE, orgId, admin, epoch, generation, commitmentId, sequence, beneficiary, amount, sourceChain, source)))
            revert InvalidPayloadIdentity();
        if (_duplicate(id, hash, ACTION_SETTLE)) return;
        treasury.settleRemoteMilestone(orgId, commitmentId, sequence, beneficiary, amount, sourceChain, source);
        _ack(id, hash, ACTION_SETTLE);
    }

    function executeCancel(
        address reactiveSender, bytes32 id, bytes32 hash, bytes32 orgId,
        address admin, uint64 epoch, uint64 generation, bytes32 commitmentId,
        uint256 originChain, address origin, bytes32 proposal, uint256 sourceChain, address source
    ) external onlyAuthenticatedCallback(reactiveSender) {
        _authority(orgId, admin, epoch);
        _origin(orgId, sourceChain, source);
        _generation(orgId, sourceChain, generation);
        if (id != keccak256(abi.encode("PACT_EXEC_V2", ACTION_CANCEL, sourceChain, source, orgId, epoch, generation, commitmentId)))
            revert InvalidExecutionIdentity();
        if (hash != keccak256(abi.encode("PACT_PAY_V2", ACTION_CANCEL, orgId, admin, epoch, generation, commitmentId, originChain, origin, proposal, sourceChain, source)))
            revert InvalidPayloadIdentity();
        if (_duplicate(id, hash, ACTION_CANCEL)) return;
        treasury.cancelRemoteCommitment(orgId, commitmentId, originChain, origin, proposal, sourceChain, source);
        _ack(id, hash, ACTION_CANCEL);
    }

    function executeReconsider(
        address reactiveSender, bytes32 id, bytes32 hash, bytes32 orgId,
        uint256 maxScan, uint256 sourceTxHash, uint256 sourceLogIndex,
        bytes32 parentExecutionId, uint256 recoveryNonce
    ) external onlyAuthenticatedCallback(reactiveSender) {
        if (!registry.isActiveOrg(orgId)) revert InvalidOrganizationAuthority();
        if (id != keccak256(abi.encode("PACT_EXEC_V1", ACTION_RECONSIDER, BASE_SEPOLIA, address(treasury), sourceTxHash, sourceLogIndex, parentExecutionId, recoveryNonce)))
            revert InvalidExecutionIdentity();
        if (hash != keccak256(abi.encode("PACT_PAY_V1", ACTION_RECONSIDER, orgId, maxScan, sourceTxHash, sourceLogIndex, parentExecutionId, recoveryNonce)))
            revert InvalidPayloadIdentity();
        if (_duplicate(id, hash, ACTION_RECONSIDER)) return;
        treasury.reconsiderRemoteCommitments(orgId, maxScan);
        _ack(id, hash, ACTION_RECONSIDER);
    }
}
