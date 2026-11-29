// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    IPactOrganizationRegistry
} from "../interfaces/IPactOrganizationRegistry.sol";

/// @title PactOrganizationRegistry
/// @notice Manages isolated Pact organizations, per-organization operational roles, and authorized governance origins.
contract PactOrganizationRegistry is IPactOrganizationRegistry {
    uint256 public constant BASE_SEPOLIA = 84532;
    uint256 public constant ETHEREUM_SEPOLIA = 11155111;
    uint256 public constant UNICHAIN_SEPOLIA = 1301;

    uint256 public orgNonce;

    mapping(bytes32 => Organization) private _organizations;
    mapping(bytes32 => mapping(address => mapping(OrgRole => bool)))
        private _roles;
    mapping(bytes32 => mapping(uint256 => OriginConfig)) private _origins;

    error InvalidAddress();
    error InvalidName();
    error InvalidRole();
    error OrganizationNotFound();
    error OrganizationInactive();
    error UnauthorizedOrgAdmin(bytes32 orgId, address caller);
    error UnsupportedOriginChain(uint256 chainId);
    error CannotRevokePrimaryAdmin();

    event OrganizationCreated(
        bytes32 indexed orgId,
        address indexed admin,
        string name,
        uint256 nonce
    );

    event OrganizationStatusUpdated(bytes32 indexed orgId, bool active);

    event OrgAdminTransferred(
        bytes32 indexed orgId,
        address indexed previousAdmin,
        address indexed newAdmin
    );

    event RoleGranted(
        bytes32 indexed orgId,
        address indexed account,
        OrgRole indexed role,
        address sender
    );

    event RoleRevoked(
        bytes32 indexed orgId,
        address indexed account,
        OrgRole indexed role,
        address sender
    );

    event OriginConfigured(
        bytes32 indexed orgId,
        uint256 indexed chainId,
        address indexed emitter,
        bool active
    );

    modifier onlyOrgAdmin(bytes32 orgId) {
        if (_organizations[orgId].createdAt == 0) {
            revert OrganizationNotFound();
        }
        if (!_roles[orgId][msg.sender][OrgRole.ORG_ADMIN]) {
            revert UnauthorizedOrgAdmin(orgId, msg.sender);
        }
        _;
    }

    /// @notice Creates a new isolated organization with `initialAdmin` as its ORG_ADMIN.
    function createOrganization(
        string calldata name,
        address initialAdmin
    ) external override returns (bytes32 orgId) {
        if (bytes(name).length == 0) {
            revert InvalidName();
        }
        if (initialAdmin == address(0)) {
            revert InvalidAddress();
        }

        uint256 currentNonce = orgNonce;
        orgNonce = currentNonce + 1;

        orgId = keccak256(
            abi.encode(block.chainid, address(this), initialAdmin, currentNonce)
        );

        _organizations[orgId] = Organization({
            orgId: orgId,
            name: name,
            admin: initialAdmin,
            active: true,
            createdAt: uint64(block.timestamp)
        });

        _roles[orgId][initialAdmin][OrgRole.ORG_ADMIN] = true;

        emit OrganizationCreated(orgId, initialAdmin, name, currentNonce);
        emit RoleGranted(orgId, initialAdmin, OrgRole.ORG_ADMIN, msg.sender);
    }

    /// @notice Grants a role within `orgId` to `account`. Only callable by an ORG_ADMIN of `orgId`.
    function grantRole(
        bytes32 orgId,
        address account,
        OrgRole role
    ) external override onlyOrgAdmin(orgId) {
        if (account == address(0)) {
            revert InvalidAddress();
        }
        if (role == OrgRole.NONE) {
            revert InvalidRole();
        }

        if (!_roles[orgId][account][role]) {
            _roles[orgId][account][role] = true;
            emit RoleGranted(orgId, account, role, msg.sender);
        }
    }

    /// @notice Revokes a role within `orgId` from `account`. Primary admin's ORG_ADMIN role cannot be revoked without transfer.
    function revokeRole(
        bytes32 orgId,
        address account,
        OrgRole role
    ) external override onlyOrgAdmin(orgId) {
        if (account == address(0)) {
            revert InvalidAddress();
        }
        if (role == OrgRole.NONE) {
            revert InvalidRole();
        }
        if (
            role == OrgRole.ORG_ADMIN && account == _organizations[orgId].admin
        ) {
            revert CannotRevokePrimaryAdmin();
        }

        if (_roles[orgId][account][role]) {
            _roles[orgId][account][role] = false;
            emit RoleRevoked(orgId, account, role, msg.sender);
        }
    }

    /// @notice Transfers primary admin ownership of `orgId` to `newAdmin`.
    function transferOrgAdmin(
        bytes32 orgId,
        address newAdmin
    ) external override onlyOrgAdmin(orgId) {
        if (newAdmin == address(0)) {
            revert InvalidAddress();
        }

        address previousAdmin = _organizations[orgId].admin;
        if (msg.sender != previousAdmin) {
            revert UnauthorizedOrgAdmin(orgId, msg.sender);
        }
        if (newAdmin == previousAdmin) {
            return;
        }

        _organizations[orgId].admin = newAdmin;
        _roles[orgId][newAdmin][OrgRole.ORG_ADMIN] = true;
        _roles[orgId][previousAdmin][OrgRole.ORG_ADMIN] = false;

        emit OrgAdminTransferred(orgId, previousAdmin, newAdmin);
        emit RoleGranted(orgId, newAdmin, OrgRole.ORG_ADMIN, msg.sender);
        emit RoleRevoked(orgId, previousAdmin, OrgRole.ORG_ADMIN, msg.sender);
    }

    /// @notice Activates or deactivates `orgId`.
    function setOrganizationActive(
        bytes32 orgId,
        bool active
    ) external override onlyOrgAdmin(orgId) {
        _organizations[orgId].active = active;
        emit OrganizationStatusUpdated(orgId, active);
    }

    /// @notice Registers or updates an authorized governance origin contract for `orgId` on a supported chain.
    function configureOrigin(
        bytes32 orgId,
        uint256 chainId,
        address emitter,
        bool active
    ) external override onlyOrgAdmin(orgId) {
        if (
            chainId != BASE_SEPOLIA &&
            chainId != ETHEREUM_SEPOLIA &&
            chainId != UNICHAIN_SEPOLIA
        ) {
            revert UnsupportedOriginChain(chainId);
        }
        if (emitter == address(0)) {
            revert InvalidAddress();
        }

        _origins[orgId][chainId] = OriginConfig({
            emitter: emitter,
            active: active
        });

        emit OriginConfigured(orgId, chainId, emitter, active);
    }

    function isActiveOrg(bytes32 orgId) external view override returns (bool) {
        return _organizations[orgId].active;
    }

    function checkRole(
        bytes32 orgId,
        address account,
        OrgRole role
    ) external view override returns (bool) {
        if (!_organizations[orgId].active || role == OrgRole.NONE) {
            return false;
        }
        return _roles[orgId][account][role];
    }

    function isAuthorizedOrigin(
        bytes32 orgId,
        uint256 chainId,
        address emitter
    ) external view override returns (bool) {
        if (!_organizations[orgId].active || emitter == address(0)) {
            return false;
        }
        OriginConfig storage cfg = _origins[orgId][chainId];
        return cfg.active && cfg.emitter == emitter;
    }

    function getOrganization(
        bytes32 orgId
    ) external view returns (Organization memory) {
        return _organizations[orgId];
    }

    function getOriginConfig(
        bytes32 orgId,
        uint256 chainId
    ) external view returns (OriginConfig memory) {
        return _origins[orgId][chainId];
    }
}
