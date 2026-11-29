// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactDestinationProbe
} from "../../src/probes/PactDestinationProbe.sol";

import {
    PactServiceSecurity
} from "../../src/security/PactServiceSecurity.sol";

interface VmDestination {
    function chainId(uint256) external;
    function prank(address) external;
    function deal(address, uint256) external;
    function expectRevert(bytes4) external;
    function expectRevert(bytes calldata) external;
}

contract PactDestinationProbeTest {

    VmDestination private constant vm =
        VmDestination(
            address(uint160(uint256(
                keccak256("hevm cheat code")
            )))
        );

    address private constant PROXY = address(0x1001);
    address private constant REACTIVE = address(0x1002);
    address private constant ORIGIN = address(0x1003);
    address private constant REQUESTER = address(0x1004);
    address private constant ATTACKER = address(0x1005);

    uint256 private constant ORIGIN_CHAIN = 11155111;
    uint256 private constant AMOUNT = 70_000_000;

    bytes32 private constant REQUEST_ID =
        keccak256("pact-test-request");

    PactDestinationProbe private destination;

    function setUp() public {
        vm.chainId(84532);

        destination = new PactDestinationProbe(
            PROXY,
            REACTIVE
        );
    }

    function executionId()
        private
        pure
        returns (bytes32)
    {
        return keccak256(
            abi.encode(
                ORIGIN_CHAIN,
                ORIGIN,
                REQUEST_ID
            )
        );
    }

    function executeValid(uint256 amount) private {
        vm.prank(PROXY);

        destination.executeCommitment(
            REACTIVE,
            executionId(),
            REQUEST_ID,
            ORIGIN_CHAIN,
            ORIGIN,
            REQUESTER,
            amount
        );
    }

    function testValidCallback() public {
        executeValid(AMOUNT);

        require(destination.executionCount() == 1);

        require(
            destination.totalRecordedAmount() == AMOUNT
        );

        (
            bytes32 requestId,
            uint256 originChain,
            address originContract,
            address requester,
            uint256 amount,
            uint256 executedAt,
            uint256 executedBlock,
            bool completed
        ) = destination.executions(executionId());

        require(requestId == REQUEST_ID);
        require(originChain == ORIGIN_CHAIN);
        require(originContract == ORIGIN);
        require(requester == REQUESTER);
        require(amount == AMOUNT);
        require(executedAt == block.timestamp);
        require(executedBlock == block.number);
        require(completed);
    }

    function testRejectUnauthorizedProxy() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                PactServiceSecurity
                    .UnauthorizedService.selector,
                ATTACKER
            )
        );

        vm.prank(ATTACKER);

        destination.executeCommitment(
            REACTIVE,
            executionId(),
            REQUEST_ID,
            ORIGIN_CHAIN,
            ORIGIN,
            REQUESTER,
            AMOUNT
        );
    }

    function testRejectIncorrectReactiveSender() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                PactServiceSecurity
                    .UnauthorizedReactiveSender.selector,
                ATTACKER
            )
        );

        vm.prank(PROXY);

        destination.executeCommitment(
            ATTACKER,
            executionId(),
            REQUEST_ID,
            ORIGIN_CHAIN,
            ORIGIN,
            REQUESTER,
            AMOUNT
        );
    }

    function testRejectInvalidExecutionId() public {
        vm.expectRevert(
            PactDestinationProbe
                .InvalidExecutionId.selector
        );

        vm.prank(PROXY);

        destination.executeCommitment(
            REACTIVE,
            bytes32(uint256(1)),
            REQUEST_ID,
            ORIGIN_CHAIN,
            ORIGIN,
            REQUESTER,
            AMOUNT
        );
    }

    function testDuplicateCallbackIsIdempotent() public {
        executeValid(AMOUNT);
        executeValid(AMOUNT);

        require(destination.executionCount() == 1);

        require(
            destination.totalRecordedAmount() == AMOUNT
        );
    }

    function testRejectConflictingDuplicate() public {
        executeValid(AMOUNT);

        vm.expectRevert(
            PactDestinationProbe
                .ConflictingExecution.selector
        );

        executeValid(AMOUNT + 1);
    }

    function testRejectZeroAmount() public {
        vm.expectRevert(
            PactDestinationProbe
                .InvalidExecution.selector
        );

        executeValid(0);
    }

    function testRejectUnsupportedOrigin() public {
        vm.expectRevert(
            PactDestinationProbe
                .UnsupportedOrigin.selector
        );

        vm.prank(PROXY);

        destination.executeCommitment(
            REACTIVE,
            executionId(),
            REQUEST_ID,
            421614,
            ORIGIN,
            REQUESTER,
            AMOUNT
        );
    }

    function testRejectWrongDestinationChain() public {
        vm.chainId(11155111);

        vm.expectRevert(
            PactDestinationProbe
                .IncorrectDestinationChain.selector
        );

        new PactDestinationProbe(PROXY, REACTIVE);
    }

    function testRejectUnauthorizedPayment() public {
        vm.deal(address(destination), 1 ether);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactServiceSecurity
                    .UnauthorizedService.selector,
                ATTACKER
            )
        );

        vm.prank(ATTACKER);
        destination.pay(0.1 ether);
    }

    function testAuthorizedServicePayment() public {
        vm.deal(address(destination), 1 ether);

        uint256 beforeBalance = PROXY.balance;

        vm.prank(PROXY);
        destination.pay(0.1 ether);

        require(
            address(destination).balance == 0.9 ether
        );

        require(
            PROXY.balance == beforeBalance + 0.1 ether
        );
    }

    function testRejectExcessivePayment() public {
        vm.deal(address(destination), 0.1 ether);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactServiceSecurity
                    .InsufficientOperationalFunds.selector,
                1 ether,
                0.1 ether
            )
        );

        vm.prank(PROXY);
        destination.pay(1 ether);
    }

    function testFuzzDuplicateProtection(
        uint128 amount
    ) public {
        uint256 positiveAmount =
            uint256(amount) + 1;

        executeValid(positiveAmount);
        executeValid(positiveAmount);

        require(destination.executionCount() == 1);

        require(
            destination.totalRecordedAmount()
                == positiveAmount
        );
    }
}
