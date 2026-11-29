// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOriginProbe
} from "../../src/probes/PactOriginProbe.sol";

contract PactOriginProbeTest {

    PactOriginProbe private origin;

    function setUp() public {
        origin = new PactOriginProbe(address(this));
    }

    function testAuthorizedRequest() public {
        bytes32 requestId =
            origin.requestCommitment(70_000_000);

        require(
            requestId != bytes32(0),
            "Empty request ID"
        );

        require(
            origin.sequence() == 1,
            "Incorrect sequence"
        );
    }

    function testRequestIdDerivation() public {
        bytes32 expected = keccak256(
            abi.encode(
                block.chainid,
                address(origin),
                uint256(1)
            )
        );

        bytes32 actual =
            origin.requestCommitment(70_000_000);

        require(
            actual == expected,
            "Incorrect request ID"
        );
    }

    function testUniqueRequestIds() public {
        bytes32 first =
            origin.requestCommitment(70_000_000);

        bytes32 second =
            origin.requestCommitment(50_000_000);

        require(first != second, "Duplicate ID");
        require(origin.sequence() == 2);
    }

    function testRejectZeroAmount() public {
        (bool success, bytes memory reason) =
            address(origin).call(
                abi.encodeCall(
                    origin.requestCommitment,
                    (uint256(0))
                )
            );

        require(!success, "Zero amount accepted");

        require(
            bytes4(reason) ==
                PactOriginProbe.InvalidAmount.selector,
            "Unexpected error"
        );

        require(origin.sequence() == 0);
    }

    function testRejectUnauthorizedOperator() public {
        PactOriginProbe restricted =
            new PactOriginProbe(address(0xBEEF));

        (bool success, bytes memory reason) =
            address(restricted).call(
                abi.encodeCall(
                    restricted.requestCommitment,
                    (uint256(70_000_000))
                )
            );

        require(!success, "Unauthorized request");

        require(
            bytes4(reason) ==
                PactOriginProbe
                    .UnauthorizedOperator.selector,
            "Unexpected error"
        );

        require(restricted.sequence() == 0);
    }

    function testRejectInvalidOperator() public {
        try new PactOriginProbe(address(0))
            returns (PactOriginProbe)
        {
            revert("Invalid operator accepted");
        } catch (bytes memory reason) {
            require(
                bytes4(reason) ==
                    PactOriginProbe
                        .InvalidOperator.selector,
                "Unexpected error"
            );
        }
    }

    function testFuzzPositiveAmount(
        uint256 amount
    ) public {
        if (amount == 0) {
            amount = 1;
        }

        bytes32 requestId =
            origin.requestCommitment(amount);

        require(requestId != bytes32(0));
        require(origin.sequence() == 1);
    }
}
