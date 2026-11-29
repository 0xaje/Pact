// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactReactiveProbe
} from "../../src/probes/PactReactiveProbe.sol";

import {
    PactServiceSecurity
} from "../../src/security/PactServiceSecurity.sol";

import {
    IReactiveOmniReceiver
} from "../../src/interfaces/IReactiveOmni.sol";

interface VmReactive {
    function prank(address) external;
    function deal(address, uint256) external;
    function expectRevert(bytes4) external;
    function expectRevert(bytes calldata) external;
}

contract PactReactiveProbeTest {

    VmReactive private constant vm =
        VmReactive(
            address(uint160(uint256(
                keccak256("hevm cheat code")
            )))
        );

    address private constant SYSTEM =
        0x8888888888888888888888888888888888888888;

    address private constant ATTACKER =
        address(0x1001);

    address private constant DESTINATION =
        address(0x1002);

    address private constant ORIGIN =
        address(0x1003);

    address private constant OPERATOR =
        address(0x1004);

    PactReactiveProbe private reactive;

    function setUp() public {
        reactive = new PactReactiveProbe(
            address(this)
        );
    }

    function testInitialConfiguration() public view {
        require(
            reactive.administrator() == address(this)
        );

        require(
            reactive.serviceProvider() == SYSTEM
        );

        require(
            reactive.DESTINATION_CHAIN() == 84532
        );

        require(reactive.destination() == address(0));
        require(reactive.dispatchCount() == 0);
    }

    function testRejectInvalidAdministrator() public {
        vm.expectRevert(
            PactServiceSecurity.InvalidAddress.selector
        );

        new PactReactiveProbe(address(0));
    }

    function testConfigureDestination() public {
        reactive.configureDestination(DESTINATION);

        require(
            reactive.destination() == DESTINATION
        );
    }

    function testRejectUnauthorizedConfiguration() public {
        vm.expectRevert(
            PactReactiveProbe
                .UnauthorizedAdministrator.selector
        );

        vm.prank(ATTACKER);

        reactive.configureDestination(DESTINATION);
    }

    function testRejectZeroDestination() public {
        vm.expectRevert(
            PactServiceSecurity.InvalidAddress.selector
        );

        reactive.configureDestination(address(0));
    }

    function testRejectDestinationReplacement() public {
        reactive.configureDestination(DESTINATION);

        vm.expectRevert(
            PactReactiveProbe
                .DestinationAlreadyConfigured.selector
        );

        reactive.configureDestination(ATTACKER);
    }

    function testRejectUnauthorizedOriginRegistration()
        public
    {
        reactive.configureDestination(DESTINATION);

        vm.expectRevert(
            PactReactiveProbe
                .UnauthorizedAdministrator.selector
        );

        vm.prank(ATTACKER);

        reactive.registerOrigin(
            11155111,
            ORIGIN,
            OPERATOR
        );
    }

    function testRejectUnsupportedOrigin() public {
        reactive.configureDestination(DESTINATION);

        vm.expectRevert(
            PactReactiveProbe.UnsupportedOrigin.selector
        );

        reactive.registerOrigin(
            421614,
            ORIGIN,
            OPERATOR
        );
    }

    function testRejectZeroOriginAddress() public {
        reactive.configureDestination(DESTINATION);

        vm.expectRevert(
            PactServiceSecurity.InvalidAddress.selector
        );

        reactive.registerOrigin(
            11155111,
            address(0),
            OPERATOR
        );
    }

    function testRejectZeroOperator() public {
        reactive.configureDestination(DESTINATION);

        vm.expectRevert(
            PactServiceSecurity.InvalidAddress.selector
        );

        reactive.registerOrigin(
            11155111,
            ORIGIN,
            address(0)
        );
    }

    function testRejectRegistrationBeforeDestination()
        public
    {
        vm.expectRevert(
            PactReactiveProbe
                .DestinationNotConfigured.selector
        );

        reactive.registerOrigin(
            11155111,
            ORIGIN,
            OPERATOR
        );
    }

    function emptyRecord()
        private
        pure
        returns (
            IReactiveOmniReceiver.LogRecord memory record
        )
    {
        record.chainId = 11155111;
        record.contractAddress = ORIGIN;
        record.data = abi.encode(uint256(70_000_000));
    }

    function testRejectUnauthorizedReaction() public {
        reactive.configureDestination(DESTINATION);

        IReactiveOmniReceiver.LogRecord memory record =
            emptyRecord();

        vm.expectRevert(
            abi.encodeWithSelector(
                PactServiceSecurity
                    .UnauthorizedService.selector,
                ATTACKER
            )
        );

        vm.prank(ATTACKER);

        reactive.react(record);
    }

    function testRejectUnregisteredOriginEvent() public {
        reactive.configureDestination(DESTINATION);

        IReactiveOmniReceiver.LogRecord memory record =
            emptyRecord();

        vm.expectRevert(
            PactReactiveProbe.InvalidOriginEvent.selector
        );

        vm.prank(SYSTEM);

        reactive.react(record);
    }

    function testRejectReactionBeforeDestination()
        public
    {
        IReactiveOmniReceiver.LogRecord memory record =
            emptyRecord();

        vm.expectRevert(
            PactReactiveProbe
                .DestinationNotConfigured.selector
        );

        vm.prank(SYSTEM);

        reactive.react(record);
    }

    function testRejectUnauthorizedPayment() public {
        vm.deal(address(reactive), 1 ether);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactServiceSecurity
                    .UnauthorizedService.selector,
                ATTACKER
            )
        );

        vm.prank(ATTACKER);

        reactive.pay(0.1 ether);
    }

    function testRejectExcessivePayment() public {
        vm.deal(address(reactive), 0.1 ether);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactServiceSecurity
                    .InsufficientOperationalFunds.selector,
                1 ether,
                0.1 ether
            )
        );

        vm.prank(SYSTEM);

        reactive.pay(1 ether);
    }

    function testFuzzRejectUnauthorizedAdministrator(
        address caller
    ) public {
        if (caller == address(this)) {
            return;
        }

        vm.expectRevert(
            PactReactiveProbe
                .UnauthorizedAdministrator.selector
        );

        vm.prank(caller);

        reactive.configureDestination(DESTINATION);
    }
}
