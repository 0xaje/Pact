// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {PactReactiveCoordinator} from "../src/reactive/PactReactiveCoordinator.sol";

interface VmLasna {
    function envAddress(string calldata name) external returns (address);
    function startBroadcast(address signer) external;
    function stopBroadcast() external;
}

/// @notice Stage 2: Reactive Lasna coordinator. Run WITHOUT --broadcast first.
/// @dev Requires verified deployed Base addresses. Does not fund service operations.
///      Registration, subscriptions, debt, and callbacks need separate live verification.
contract DeployReactiveCoordinator {
    VmLasna private constant vm = VmLasna(
        address(uint160(uint256(keccak256("hevm cheat code"))))
    );

    function run() external {
        require(block.chainid == 5318007, "Reactive Lasna only");

        address deployer = vm.envAddress("PACT_DEPLOYER_ADDRESS");
        address registry = vm.envAddress("PACT_REGISTRY_ADDRESS");
        address treasury = vm.envAddress("PACT_TREASURY_ADDRESS");
        address baseOrigin = vm.envAddress("PACT_BASE_ORIGIN_ADDRESS");

        require(deployer != address(0), "deployer missing");
        require(registry != address(0), "registry missing");
        require(treasury != address(0), "treasury missing");
        require(baseOrigin != address(0), "base origin missing");

        vm.startBroadcast(deployer);
        new PactReactiveCoordinator(registry, treasury, baseOrigin, deployer);
        vm.stopBroadcast();
    }
}

/// @notice Stage 4: configure coordinator after Base receiver is deployed.
/// @dev Separate stage because destination receiver requires the coordinator address.
contract ConfigureReactiveDestination {
    VmLasna private constant vm = VmLasna(
        address(uint160(uint256(keccak256("hevm cheat code"))))
    );

    function run() external {
        require(block.chainid == 5318007, "Reactive Lasna only");
        address deployer = vm.envAddress("PACT_DEPLOYER_ADDRESS");
        address coordinator = vm.envAddress("PACT_COORDINATOR_ADDRESS");
        address receiver = vm.envAddress("PACT_RECEIVER_ADDRESS");
        require(deployer != address(0), "deployer missing");
        require(coordinator.code.length != 0, "coordinator not deployed");
        require(receiver != address(0), "receiver missing");
        require(PactReactiveCoordinator(payable(coordinator)).administrator() == deployer,
            "coordinator admin mismatch");
        require(PactReactiveCoordinator(payable(coordinator)).destination() == address(0),
            "destination already configured");
        vm.startBroadcast(deployer);
        PactReactiveCoordinator(payable(coordinator)).configureDestination(receiver);
        vm.stopBroadcast();
    }
}
