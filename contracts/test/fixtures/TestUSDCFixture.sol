// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {IERC20Minimal} from "../../src/interfaces/IERC20Minimal.sol";

/// @title TestUSDCFixture
/// @notice Controlled local Foundry test fixture for 6-decimal USDC and adversarial ERC-20 behavior.
contract TestUSDCFixture is IERC20Minimal {
    uint8 public constant decimals = 6;

    mapping(address => uint256) public override balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    bool public forceFailTransfer;
    bool public forceFailTransferFrom;
    uint256 public feeOnTransferAmount;
    uint256 public outgoingFeeAmount;

    address public reenterTarget;
    bytes public reenterCalldata;
    bool public lastReenterSuccess;
    bytes public lastReenterReturnData;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function setForceFailTransfer(bool fail) external {
        forceFailTransfer = fail;
    }

    function setForceFailTransferFrom(bool fail) external {
        forceFailTransferFrom = fail;
    }

    function setFeeOnTransferAmount(uint256 fee) external {
        feeOnTransferAmount = fee;
    }

    function setOutgoingFeeAmount(uint256 fee) external {
        outgoingFeeAmount = fee;
    }

    function setReenterHook(address target, bytes calldata data) external {
        reenterTarget = target;
        reenterCalldata = data;
    }

    function transfer(
        address to,
        uint256 value
    ) external override returns (bool) {
        if (forceFailTransfer) {
            return false;
        }
        require(balanceOf[msg.sender] >= value, "insufficient");
        balanceOf[msg.sender] -= value;
        uint256 credited = value > outgoingFeeAmount
            ? value - outgoingFeeAmount
            : 0;
        balanceOf[to] += credited;

        if (reenterTarget != address(0)) {
            address target = reenterTarget;
            bytes memory payload = reenterCalldata;
            reenterTarget = address(0);
            (bool ok, bytes memory ret) = target.call(payload);
            lastReenterSuccess = ok;
            lastReenterReturnData = ret;
        }
        return true;
    }

    function transferFrom(
        address from,
        address to,
        uint256 value
    ) external override returns (bool) {
        if (forceFailTransferFrom) {
            return false;
        }
        uint256 allowed = allowance[from][msg.sender];
        require(allowed >= value, "allowance");
        require(balanceOf[from] >= value, "insufficient");

        allowance[from][msg.sender] = allowed - value;
        balanceOf[from] -= value;

        uint256 credited = value > feeOnTransferAmount
            ? value - feeOnTransferAmount
            : 0;
        balanceOf[to] += credited;

        if (reenterTarget != address(0)) {
            address target = reenterTarget;
            bytes memory payload = reenterCalldata;
            reenterTarget = address(0);
            (bool ok, bytes memory ret) = target.call(payload);
            lastReenterSuccess = ok;
            lastReenterReturnData = ret;
        }
        return true;
    }
}
