// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactCallbackSecurity
} from "../security/PactServiceSecurity.sol";

import {
    IReactiveOmniSystem
} from "../interfaces/IReactiveOmni.sol";

contract PactDestinationProbe is PactCallbackSecurity {

    uint256 public constant DESTINATION_CHAIN = 84532;

    struct Execution {
        bytes32 requestId;
        uint256 originChain;
        address originContract;
        address requester;
        uint256 amount;
        uint256 executedAt;
        uint256 executedBlock;
        bool completed;
    }

    mapping(bytes32 => Execution) public executions;

    uint256 public executionCount;
    uint256 public totalRecordedAmount;

    error InvalidExecution();
    error UnsupportedOrigin();
    error InvalidExecutionId();
    error ConflictingExecution();
    error IncorrectDestinationChain();

    event CommitmentExecuted(
        bytes32 indexed executionId,
        bytes32 indexed requestId,
        uint256 indexed originChain,
        address originContract,
        address requester,
        uint256 amount
    );

    event DuplicateExecutionIgnored(
        bytes32 indexed executionId
    );

    constructor(
        address callbackProxy,
        address reactiveSender
    )
        PactCallbackSecurity(
            callbackProxy,
            reactiveSender
        )
    {
        if (block.chainid != DESTINATION_CHAIN) {
            revert IncorrectDestinationChain();
        }
    }

    function executeCommitment(
        address reactiveSender,
        bytes32 executionId,
        bytes32 requestId,
        uint256 originChain,
        address originContract,
        address requester,
        uint256 amount
    )
        external
        onlyAuthenticatedCallback(reactiveSender)
    {
        if (
            originChain != 84532 &&
            originChain != 11155111 &&
            originChain != 1301
        ) {
            revert UnsupportedOrigin();
        }

        if (
            requestId == bytes32(0) ||
            originContract == address(0) ||
            requester == address(0) ||
            amount == 0
        ) {
            revert InvalidExecution();
        }

        bytes32 expectedId = keccak256(
            abi.encode(
                originChain,
                originContract,
                requestId
            )
        );

        if (executionId != expectedId) {
            revert InvalidExecutionId();
        }

        Execution storage previous =
            executions[executionId];

        if (previous.completed) {
            if (
                previous.requestId != requestId ||
                previous.originChain != originChain ||
                previous.originContract != originContract ||
                previous.requester != requester ||
                previous.amount != amount
            ) {
                revert ConflictingExecution();
            }

            emit DuplicateExecutionIgnored(
                executionId
            );

            return;
        }

        executions[executionId] = Execution({
            requestId: requestId,
            originChain: originChain,
            originContract: originContract,
            requester: requester,
            amount: amount,
            executedAt: block.timestamp,
            executedBlock: block.number,
            completed: true
        });

        executionCount += 1;
        totalRecordedAmount += amount;

        emit CommitmentExecuted(
            executionId,
            requestId,
            originChain,
            originContract,
            requester,
            amount
        );
    }

    function outstandingDebt()
        external
        view
        returns (uint256)
    {
        return IReactiveOmniSystem(
            serviceProvider
        ).debt(address(this));
    }
}
