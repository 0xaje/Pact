// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {Script} from "forge-std/Script.sol";
import {PactOrganizationRegistry} from "../src/core/PactOrganizationRegistry.sol";
import {PactTreasury} from "../src/core/PactTreasury.sol";
import {PactGovernanceOrigin} from "../src/origin/PactGovernanceOrigin.sol";
import {PactDestinationReceiver} from "../src/destination/PactDestinationReceiver.sol";

/// @notice Base Sepolia deployment stage. Simulation is the default when --broadcast is omitted.
/// @dev The Reactive coordinator must be deployed on Lasna between the core and receiver stages.
///      No cross-network state is assumed to exist before it is verified.
contract DeployBaseCore is Script {
    address constant BASE_USDC = 0x036CbD53842c5426634e7929541eC2318f3dCF7e;

    function run() external {
        require(block.chainid == 84532, "Base Sepolia only");
        address admin = vm.envAddress("PACT_DEPLOYER_ADDRESS");
        require(admin != address(0), "admin missing");
        vm.startBroadcast(admin);
        PactOrganizationRegistry registry = new PactOrganizationRegistry();
        PactTreasury treasury = new PactTreasury(BASE_USDC, address(registry), admin);
        PactGovernanceOrigin origin = new PactGovernanceOrigin(address(registry));
        vm.stopBroadcast();
        console2.log("Registry:", address(registry));
        console2.log("Treasury:", address(treasury));
        console2.log("Base origin:", address(origin));
        console2.log("Record these addresses from actual receipts before Lasna deployment");
    }
}

contract DeployBaseReceiver is Script {
    address constant BASE_CALLBACK_PROXY = 0x476F44b11F5C942c58f4c8E3d0300E5710743585;

    function run() external {
        require(block.chainid == 84532, "Base Sepolia only");
        address admin = vm.envAddress("PACT_DEPLOYER_ADDRESS");
        address treasuryAddress = vm.envAddress("PACT_TREASURY_ADDRESS");
        address coordinatorAddress = vm.envAddress("PACT_COORDINATOR_ADDRESS");
        require(treasuryAddress.code.length > 0, "treasury not deployed");
        require(coordinatorAddress != address(0), "coordinator missing");
        vm.startBroadcast(admin);
        PactDestinationReceiver receiver =
            new PactDestinationReceiver(BASE_CALLBACK_PROXY, coordinatorAddress, treasuryAddress);
        PactTreasury(treasuryAddress).setReactiveGateway(address(receiver));
        vm.stopBroadcast();
        console2.log("Receiver:", address(receiver));
        console2.log("Verify receiver gateway and coordinator destination before proceeding");
    }
}
