// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

interface Vm {
    function envAddress(string calldata name) external returns (address);
    function startBroadcast(address signer) external;
    function stopBroadcast() external;
}

abstract contract PactDeployScript {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
}
import {PactTreasury} from "../src/core/PactTreasury.sol";
import {PactDestinationReceiver} from "../src/destination/PactDestinationReceiver.sol";

/// @notice Replacement treasury stage, reusing the existing authoritative registry.
/// @dev The Reactive coordinator must be deployed on Lasna between the core and receiver stages.
///      No cross-network state is assumed to exist before it is verified.
contract DeployReplacementTreasury is PactDeployScript {
    address constant BASE_USDC = 0x036CbD53842c5426634e7929541eC2318f3dCF7e;

    function run() external {
        require(block.chainid == 84532, "Base Sepolia only");
        address admin = vm.envAddress("PACT_DEPLOYER_ADDRESS");
        address registry = vm.envAddress("PACT_REGISTRY_ADDRESS");
        require(admin != address(0), "admin missing");
        require(registry.code.length != 0, "existing registry missing");
        require(BASE_USDC.code.length != 0, "USDC missing");
        vm.startBroadcast(admin);
        new PactTreasury(BASE_USDC, registry, admin);
        vm.stopBroadcast();
    }
}

contract DeployBaseReceiver is PactDeployScript {
    address constant BASE_CALLBACK_PROXY = 0x476F44b11F5C942c58f4c8E3d0300E5710743585;

    function run() external {
        require(block.chainid == 84532, "Base Sepolia only");
        address admin = vm.envAddress("PACT_DEPLOYER_ADDRESS");
        address treasuryAddress = vm.envAddress("PACT_TREASURY_ADDRESS");
        address coordinatorAddress = vm.envAddress("PACT_COORDINATOR_ADDRESS");
        address registryAddress = vm.envAddress("PACT_REGISTRY_ADDRESS");
        require(admin != address(0), "admin missing");
        require(treasuryAddress.code.length > 0, "treasury not deployed");
        require(coordinatorAddress != address(0), "coordinator missing");
        require(registryAddress.code.length > 0, "registry missing");
        require(BASE_CALLBACK_PROXY.code.length > 0, "callback proxy missing");
        require(address(PactTreasury(treasuryAddress).registry()) == registryAddress, "treasury registry mismatch");
        require(address(PactTreasury(treasuryAddress).usdc()) == 0x036CbD53842c5426634e7929541eC2318f3dCF7e,
            "treasury USDC mismatch");
        require(PactTreasury(treasuryAddress).protocolAdmin() == admin, "treasury admin mismatch");
        require(PactTreasury(treasuryAddress).reactiveGateway() == address(0), "gateway already configured");
        vm.startBroadcast(admin);
        PactDestinationReceiver receiver =
            new PactDestinationReceiver(BASE_CALLBACK_PROXY, coordinatorAddress, treasuryAddress);
        PactTreasury(treasuryAddress).setReactiveGateway(address(receiver));
        vm.stopBroadcast();
    }
}
