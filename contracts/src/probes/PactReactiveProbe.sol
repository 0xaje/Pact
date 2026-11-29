// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    IReactiveOmniSystem,
    IReactiveOmniReceiver
} from "../interfaces/IReactiveOmni.sol";

import {
    PactServiceSecurity
} from "../security/PactServiceSecurity.sol";

contract PactReactiveProbe is
    PactServiceSecurity,
    IReactiveOmniReceiver
{
    address public constant SYSTEM =
        0x8888888888888888888888888888888888888888;

    uint256 public constant IGNORE =
        0xa65f96fc951c35ead38878e0f0b7a3c744a6f5ccc1476b313353ce31712313ad;

    uint256 public constant EVENT_TOPIC =
        uint256(
            keccak256(
                "CommitmentRequested(bytes32,address,uint256)"
            )
        );

    uint256 public constant DESTINATION_CHAIN = 84532;
    uint64 public constant CALLBACK_GAS_LIMIT = 1_000_000;

    address public immutable administrator;

    address public destination;

    mapping(uint256 => address) public origins;
    mapping(uint256 => address) public originOperators;
    mapping(bytes32 => bool) public dispatched;

    uint256 public dispatchCount;

    error UnauthorizedAdministrator();
    error UnsupportedOrigin();
    error OriginAlreadyRegistered();
    error InvalidOriginEvent();
    error DestinationNotConfigured();
    error DestinationAlreadyConfigured();

    event DestinationConfigured(
        address indexed destination
    );

    event OriginRegistered(
        uint256 indexed chainId,
        address indexed emitter,
        address indexed operator
    );

    event CallbackRequested(
        bytes32 indexed executionId,
        bytes32 indexed requestId,
        uint256 indexed originChain,
        address requester,
        uint256 amount,
        uint256 originTxHash,
        uint256 originLogIndex
    );

    event DuplicateEventIgnored(
        bytes32 indexed executionId
    );

    constructor(address admin)
        PactServiceSecurity(SYSTEM)
    {
        if (admin == address(0)) {
            revert InvalidAddress();
        }

        administrator = admin;
    }

    modifier onlyAdministrator() {
        if (msg.sender != administrator) {
            revert UnauthorizedAdministrator();
        }
        _;
    }

    function configureDestination(address target)
        external
        onlyAdministrator
    {
        if (target == address(0)) {
            revert InvalidAddress();
        }

        if (destination != address(0)) {
            revert DestinationAlreadyConfigured();
        }

        destination = target;

        emit DestinationConfigured(target);
    }

    function registerOrigin(
        uint256 chainId,
        address emitter,
        address operator
    ) external onlyAdministrator {
        if (
            chainId != 84532 &&
            chainId != 11155111 &&
            chainId != 1301
        ) {
            revert UnsupportedOrigin();
        }

        if (
            emitter == address(0) ||
            operator == address(0)
        ) {
            revert InvalidAddress();
        }

        if (destination == address(0)) {
            revert DestinationNotConfigured();
        }

        if (origins[chainId] != address(0)) {
            revert OriginAlreadyRegistered();
        }

        origins[chainId] = emitter;
        originOperators[chainId] = operator;

        IReactiveOmniSystem(SYSTEM).subscribe(
            chainId,
            emitter,
            EVENT_TOPIC,
            IGNORE,
            uint256(uint160(operator)),
            IGNORE
        );

        emit OriginRegistered(
            chainId,
            emitter,
            operator
        );
    }

    function react(LogRecord calldata record)
        external
        override
        onlyServiceProvider
    {
        if (destination == address(0)) {
            revert DestinationNotConfigured();
        }

        if (
            origins[record.chainId] == address(0) ||
            origins[record.chainId] !=
                record.contractAddress ||
            record.topic0 != EVENT_TOPIC ||
            record.topic2 != uint256(
                uint160(originOperators[record.chainId])
            ) ||
            record.data.length != 32
        ) {
            revert InvalidOriginEvent();
        }

        bytes32 requestId = bytes32(record.topic1);

        address requester =
            address(uint160(record.topic2));

        uint256 amount =
            abi.decode(record.data, (uint256));

        if (
            requestId == bytes32(0) ||
            amount == 0
        ) {
            revert InvalidOriginEvent();
        }

        bytes32 executionId = keccak256(
            abi.encode(
                record.chainId,
                record.contractAddress,
                requestId
            )
        );

        if (dispatched[executionId]) {
            emit DuplicateEventIgnored(executionId);
            return;
        }

        dispatched[executionId] = true;
        dispatchCount += 1;

        bytes memory payload = abi.encodeWithSignature(
            "executeCommitment(address,bytes32,bytes32,uint256,address,address,uint256)",
            address(0),
            executionId,
            requestId,
            record.chainId,
            record.contractAddress,
            requester,
            amount
        );

        IReactiveOmniSystem(SYSTEM)
            .requestCallbackV_1_0(
                IReactiveOmniSystem.CallbackConfig({
                    chainId: DESTINATION_CHAIN,
                    recipient: destination,
                    gasLimit: CALLBACK_GAS_LIMIT,
                    payload: payload
                })
            );

        emit CallbackRequested(
            executionId,
            requestId,
            record.chainId,
            requester,
            amount,
            record.txHash,
            record.logIndex
        );
    }

    function outstandingDebt()
        external
        view
        returns (uint256)
    {
        return IReactiveOmniSystem(SYSTEM)
            .debt(address(this));
    }
}
