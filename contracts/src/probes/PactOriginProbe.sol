// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

contract PactOriginProbe {
    error UnauthorizedOperator(address caller);
    error InvalidOperator();
    error InvalidAmount();

    address public immutable operator;
    uint256 public sequence;

    event CommitmentRequested(
        bytes32 indexed requestId,
        address indexed requester,
        uint256 amount
    );

    constructor(address initialOperator) {
        if (initialOperator == address(0)) {
            revert InvalidOperator();
        }

        operator = initialOperator;
    }

    function requestCommitment(uint256 amount)
        external
        returns (bytes32 requestId)
    {
        if (msg.sender != operator) {
            revert UnauthorizedOperator(msg.sender);
        }

        if (amount == 0) {
            revert InvalidAmount();
        }

        sequence += 1;

        requestId = keccak256(
            abi.encode(
                block.chainid,
                address(this),
                sequence
            )
        );

        emit CommitmentRequested(
            requestId,
            msg.sender,
            amount
        );
    }
}
