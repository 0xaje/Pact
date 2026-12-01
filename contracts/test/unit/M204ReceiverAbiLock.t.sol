// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {IPactDestinationReceiverV2} from "../../src/interfaces/IPactDestinationReceiverV2.sol";

/// @notice Selector compatibility gate; no simulated financial execution.
contract M204ReceiverAbiLockTest {
    function testApproveSelectorMatchesCoordinator() public pure {
        assert(
            IPactDestinationReceiverV2.executeApprove.selector ==
                bytes4(keccak256("executeApprove(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,bytes32,address,uint256)"))
        );
    }

    function testSettleSelectorMatchesCoordinator() public pure {
        assert(
            IPactDestinationReceiverV2.executeSettle.selector ==
                bytes4(keccak256("executeSettle(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,uint256,uint256,address)"))
        );
    }

    function testCancelSelectorMatchesCoordinator() public pure {
        assert(
            IPactDestinationReceiverV2.executeCancel.selector ==
                bytes4(keccak256("executeCancel(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,bytes32,uint256,address)"))
        );
    }

    function testReconsiderSelectorMatchesCoordinator() public pure {
        assert(
            IPactDestinationReceiverV2.executeReconsider.selector ==
                bytes4(0x37ce20e8)
        );
    }

    function testCallbackAckTopicMatchesCoordinator() public pure {
        assert(
            keccak256("CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)") ==
                0x24bd423609ef75a072aa0ec9f9616d896623cecec97cd22cb130888f62093a4e
        );
    }
}
