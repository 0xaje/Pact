// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    IERC20Minimal,
    SafeERC20Minimal
} from "../interfaces/IERC20Minimal.sol";
import {
    IPactOrganizationRegistry
} from "../interfaces/IPactOrganizationRegistry.sol";

/// @title PactTreasury
/// @notice Authoritative Base Sepolia USDC custody and per-organization accounting engine (M1.02 scope).
contract PactTreasury {
    using SafeERC20Minimal for IERC20Minimal;

    struct OrgAccounting {
        uint256 balance;
        uint256 reserved;
        uint256 totalPaid;
        uint256 totalReleased;
    }

    IERC20Minimal public immutable usdc;
    IPactOrganizationRegistry public immutable registry;
    address public immutable protocolAdmin;

    address public reactiveGateway;

    uint256 public globalBalance;
    uint256 public globalReserved;

    mapping(bytes32 => OrgAccounting) private _orgAccounting;

    uint256 private _lockStatus = 1;

    error InvalidAddress();
    error InvalidAmount();
    error OrganizationNotActive(bytes32 orgId);
    error UnauthorizedRole(
        bytes32 orgId,
        address caller,
        IPactOrganizationRegistry.OrgRole requiredRole
    );
    error UnauthorizedProtocolAdmin(address caller);
    error GatewayAlreadyConfigured();
    error InsufficientAvailableFunds(uint256 requested, uint256 available);
    error DepositAmountMismatch(uint256 expected, uint256 actual);
    error ReentrancyGuardReentrantCall();

    event ReactiveGatewayConfigured(address indexed gateway);

    event TreasuryDeposited(
        bytes32 indexed orgId,
        address indexed sender,
        uint256 amount,
        uint256 newOrgBalance,
        uint256 newGlobalBalance
    );

    event TreasuryWithdrawn(
        bytes32 indexed orgId,
        address indexed manager,
        address indexed recipient,
        uint256 amount,
        uint256 newOrgBalance,
        uint256 newGlobalBalance
    );

    modifier nonReentrant() {
        if (_lockStatus != 1) {
            revert ReentrancyGuardReentrantCall();
        }
        _lockStatus = 2;
        _;
        _lockStatus = 1;
    }

    constructor(address usdcAddress, address registryAddress, address admin) {
        if (
            usdcAddress == address(0) ||
            registryAddress == address(0) ||
            admin == address(0)
        ) {
            revert InvalidAddress();
        }

        usdc = IERC20Minimal(usdcAddress);
        registry = IPactOrganizationRegistry(registryAddress);
        protocolAdmin = admin;
    }

    /// @notice One-time initialization of the authenticated Reactive destination gateway.
    function setReactiveGateway(address gateway) external {
        if (msg.sender != protocolAdmin) {
            revert UnauthorizedProtocolAdmin(msg.sender);
        }
        if (gateway == address(0)) {
            revert InvalidAddress();
        }
        if (reactiveGateway != address(0)) {
            revert GatewayAlreadyConfigured();
        }

        reactiveGateway = gateway;
        emit ReactiveGatewayConfigured(gateway);
    }

    /// @notice Deposits integer USDC base units into `orgId`'s isolated treasury balance.
    function deposit(bytes32 orgId, uint256 amount) external nonReentrant {
        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }
        if (amount == 0) {
            revert InvalidAmount();
        }

        uint256 balanceBefore = usdc.balanceOf(address(this));
        usdc.safeTransferFrom(msg.sender, address(this), amount);
        uint256 balanceAfter = usdc.balanceOf(address(this));

        uint256 actualReceived = balanceAfter - balanceBefore;
        if (actualReceived != amount) {
            revert DepositAmountMismatch(amount, actualReceived);
        }

        OrgAccounting storage acct = _orgAccounting[orgId];
        acct.balance += actualReceived;
        globalBalance += actualReceived;

        emit TreasuryDeposited(
            orgId,
            msg.sender,
            actualReceived,
            acct.balance,
            globalBalance
        );
    }

    /// @notice Withdraws unreserved USDC from `orgId` to `recipient`. Restricted to `orgId`'s TREASURY_MANAGER.
    function withdrawAvailable(
        bytes32 orgId,
        address recipient,
        uint256 amount
    ) external nonReentrant {
        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }
        if (
            !registry.checkRole(
                orgId,
                msg.sender,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            )
        ) {
            revert UnauthorizedRole(
                orgId,
                msg.sender,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            );
        }
        if (recipient == address(0)) {
            revert InvalidAddress();
        }
        if (amount == 0) {
            revert InvalidAmount();
        }

        OrgAccounting storage acct = _orgAccounting[orgId];
        uint256 available = acct.balance - acct.reserved;
        if (amount > available) {
            revert InsufficientAvailableFunds(amount, available);
        }

        acct.balance -= amount;
        globalBalance -= amount;

        usdc.safeTransfer(recipient, amount);

        emit TreasuryWithdrawn(
            orgId,
            msg.sender,
            recipient,
            amount,
            acct.balance,
            globalBalance
        );
    }

    /// @notice Returns the unreserved spendable USDC balance for `orgId`.
    function availableFunds(bytes32 orgId) external view returns (uint256) {
        OrgAccounting storage acct = _orgAccounting[orgId];
        return acct.balance - acct.reserved;
    }

    /// @notice Returns complete accounting metrics for `orgId`.
    function getOrgAccounting(
        bytes32 orgId
    )
        external
        view
        returns (
            uint256 balance,
            uint256 reserved,
            uint256 available,
            uint256 totalPaid,
            uint256 totalReleased
        )
    {
        OrgAccounting storage acct = _orgAccounting[orgId];
        balance = acct.balance;
        reserved = acct.reserved;
        available = acct.balance - acct.reserved;
        totalPaid = acct.totalPaid;
        totalReleased = acct.totalReleased;
    }

    /// @notice Returns actual USDC custody held by this contract.
    function actualUsdcCustody() external view returns (uint256) {
        return usdc.balanceOf(address(this));
    }

    /// @notice Returns unsolicited/uncredited USDC custody that is not spendable by any organization.
    function unallocatedUsdcCustody() external view returns (uint256) {
        uint256 custody = usdc.balanceOf(address(this));
        return custody > globalBalance ? custody - globalBalance : 0;
    }
}
