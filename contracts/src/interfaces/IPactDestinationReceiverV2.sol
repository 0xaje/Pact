// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

/// @notice V2 destination callback ABI, matched to the selectors dispatched by
/// PactReactiveCoordinator. This interface is not a deployed receiver.
/// The reactiveSender parameter is supplied through Reactive CallbackProxy.
interface IPactDestinationReceiverV2 {
    function executeApprove(
        address reactiveSender,
        bytes32 executionId,
        bytes32 payloadHash,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation,
        bytes32 commitmentId,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef,
        address recipient,
        uint256 amount
    ) external;

    function executeSettle(
        address reactiveSender,
        bytes32 executionId,
        bytes32 payloadHash,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation,
        bytes32 commitmentId,
        uint256 milestoneSequence,
        address beneficiary,
        uint256 amount,
        uint256 sourceChainId,
        address sourceContract
    ) external;

    function executeCancel(
        address reactiveSender,
        bytes32 executionId,
        bytes32 payloadHash,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation,
        bytes32 commitmentId,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef,
        uint256 sourceChainId,
        address sourceContract
    ) external;

    function executeReconsider(
        address reactiveSender,
        bytes32 executionId,
        bytes32 payloadHash,
        bytes32 orgId,
        uint256 maxScan,
        uint256 sourceTxHash,
        uint256 sourceLogIndex,
        bytes32 parentExecutionId,
        uint256 recoveryNonce
    ) external;

    event CallbackExecutionAcknowledged(
        bytes32 indexed executionId,
        bytes32 indexed payloadHash,
        uint8 actionType,
        uint8 resultCode
    );
    event DuplicateExecutionIgnored(bytes32 indexed executionId);
}
