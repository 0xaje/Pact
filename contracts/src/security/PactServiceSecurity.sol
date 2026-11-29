// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    IReactiveServicePayer
} from "../interfaces/IReactiveOmni.sol";

abstract contract PactServiceSecurity
    is IReactiveServicePayer
{
    error InvalidAddress();
    error UnauthorizedService(address caller);
    error UnauthorizedReactiveSender(address sender);
    error InsufficientOperationalFunds(
        uint256 required,
        uint256 available
    );
    error ServicePaymentFailed();

    address public immutable serviceProvider;

    event OperationalFundingReceived(
        address indexed sender,
        uint256 amount
    );

    event ServicePaymentCompleted(
        address indexed provider,
        uint256 amount
    );

    constructor(address provider) {
        if (provider == address(0)) {
            revert InvalidAddress();
        }

        serviceProvider = provider;
    }

    modifier onlyServiceProvider() {
        if (msg.sender != serviceProvider) {
            revert UnauthorizedService(msg.sender);
        }
        _;
    }

    receive() external payable virtual override {
        emit OperationalFundingReceived(
            msg.sender,
            msg.value
        );
    }

    function pay(uint256 amount)
        external
        override
        onlyServiceProvider
    {
        uint256 available = address(this).balance;

        if (amount > available) {
            revert InsufficientOperationalFunds(
                amount,
                available
            );
        }

        if (amount != 0) {
            (bool success, ) =
                payable(serviceProvider).call{
                    value: amount
                }("");

            if (!success) {
                revert ServicePaymentFailed();
            }
        }

        emit ServicePaymentCompleted(
            serviceProvider,
            amount
        );
    }
}

abstract contract PactCallbackSecurity
    is PactServiceSecurity
{
    address public immutable authorizedReactive;

    constructor(
        address proxy,
        address reactiveSender
    ) PactServiceSecurity(proxy) {
        if (reactiveSender == address(0)) {
            revert InvalidAddress();
        }

        authorizedReactive = reactiveSender;
    }

    modifier onlyAuthenticatedCallback(
        address reactiveSender
    ) {
        if (msg.sender != serviceProvider) {
            revert UnauthorizedService(msg.sender);
        }

        if (reactiveSender != authorizedReactive) {
            revert UnauthorizedReactiveSender(
                reactiveSender
            );
        }

        _;
    }
}
