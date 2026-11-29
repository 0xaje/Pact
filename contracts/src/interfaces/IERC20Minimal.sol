// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

/// @title IERC20Minimal
/// @notice Minimal ERC-20 interface for Pact's Base Sepolia USDC custody.
interface IERC20Minimal {
    function balanceOf(address account) external view returns (uint256);

    function transfer(address to, uint256 value) external returns (bool);

    function transferFrom(
        address from,
        address to,
        uint256 value
    ) external returns (bool);
}

/// @title SafeERC20Minimal
/// @notice Minimal safe ERC-20 transfer helpers that validate both call success and return data.
library SafeERC20Minimal {
    error ERC20TransferFailed();
    error ERC20TransferFromFailed();

    function safeTransfer(
        IERC20Minimal token,
        address to,
        uint256 value
    ) internal {
        (bool success, bytes memory data) = address(token).call(
            abi.encodeWithSelector(token.transfer.selector, to, value)
        );
        if (!success || (data.length != 0 && !abi.decode(data, (bool)))) {
            revert ERC20TransferFailed();
        }
    }

    function safeTransferFrom(
        IERC20Minimal token,
        address from,
        address to,
        uint256 value
    ) internal {
        (bool success, bytes memory data) = address(token).call(
            abi.encodeWithSelector(
                token.transferFrom.selector,
                from,
                to,
                value
            )
        );
        if (!success || (data.length != 0 && !abi.decode(data, (bool)))) {
            revert ERC20TransferFromFailed();
        }
    }
}
