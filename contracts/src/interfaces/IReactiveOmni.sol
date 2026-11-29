// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

// Minimal ABI declarations for Reactive Omni interoperability.
// Reference:
// https://github.com/Reactive-Network/reactive-lib-omni
// Inspected commit:
// 3ade0dcf1d27e67e5783ef807e73a1b9e0c0cce8

interface IReactiveOmniSystem {
    struct CallbackConfig {
        uint256 chainId;
        address recipient;
        uint64 gasLimit;
        bytes payload;
    }

    function subscribe(
        uint256 chainId,
        address emitter,
        uint256 topic0,
        uint256 topic1,
        uint256 topic2,
        uint256 topic3
    ) external;

    function unsubscribe(
        uint256 chainId,
        address emitter,
        uint256 topic0,
        uint256 topic1,
        uint256 topic2,
        uint256 topic3
    ) external;

    function requestCallbackV_1_0(
        CallbackConfig calldata config
    ) external;

    function debt(
        address account
    ) external view returns (uint256);
}

interface IReactiveOmniReceiver {
    struct LogRecord {
        uint256 chainId;
        address contractAddress;
        uint256 topic0;
        uint256 topic1;
        uint256 topic2;
        uint256 topic3;
        bytes data;
        uint256 blockNumber;
        uint256 opCode;
        uint256 blockHash;
        uint256 txHash;
        uint256 logIndex;
    }

    function react(LogRecord calldata record) external;
}

interface IReactiveServicePayer {
    function pay(uint256 amount) external;

    receive() external payable;
}
