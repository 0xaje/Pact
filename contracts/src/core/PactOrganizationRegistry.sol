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
    mapping(bytes32 => uint64) private _orgEpochs;

    mapping(bytes32 => mapping(uint256 => uint64))
        public override originGeneration;

    error InvalidAddress();
    error InvalidName();
    error InvalidRole();
    error OrganizationNotFound();
    error OrganizationInactive();
    error UnauthorizedOrgAdmin(bytes32 orgId, address caller);
    error UnsupportedOriginChain(uint256 chainId);
    error CannotRevokePrimaryAdmin();

    error RemoteAuthorizationRequiresBase();
    error InvalidRemoteOrigin();
    error RemoteOriginNotAuthorized();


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

    event OriginConfigurationSnapshot(
        bytes32 indexed orgId,
        uint256 indexed chainId,
        address indexed emitter,
        bool active,
        uint64 generation
    );

    event OrgEpochUpdated(bytes32 indexed orgId, uint64 newEpoch);

    /// @notice Complete authoritative organization lifecycle snapshot.
    event OrgLifecycleSnapshot(
        bytes32 indexed orgId,
        address indexed admin,
        uint64 epoch,
        bool active
    );

    /// @notice Authoritative authorization for a remote scope.
    event RemoteScopeAuthorized(
        bytes32 indexed orgId,
        uint256 indexed destinationChainId,
        address indexed originContract,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation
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

    /// @notice Requests authenticated activation of a remote scope.
    /// @dev Repeated requests permit recovery of delayed or failed
    ///      delivery. Remote activation must be idempotent.
    function authorizeRemoteScope(
        bytes32 orgId,
        uint256 destinationChainId,
        address originContract
    ) external {
        if (block.chainid != BASE_SEPOLIA) {
            revert RemoteAuthorizationRequiresBase();
        }

        Organization storage org = _organizations[orgId];

        if (org.createdAt == 0) {
            revert OrganizationNotFound();
        }

        if (!org.active) {
            revert OrganizationInactive();
        }

        if (msg.sender != org.admin) {
            revert UnauthorizedOrgAdmin(orgId, msg.sender);
        }

        if (
            destinationChainId != ETHEREUM_SEPOLIA &&
            destinationChainId != UNICHAIN_SEPOLIA
        ) {
            revert UnsupportedOriginChain(destinationChainId);
        }

        if (originContract == address(0)) {
            revert InvalidRemoteOrigin();
        }

        OriginConfig storage cfg =
            _origins[orgId][destinationChainId];

        if (!cfg.active || cfg.emitter != originContract) {
            revert RemoteOriginNotAuthorized();
        }

        emit RemoteScopeAuthorized(
            orgId,
            destinationChainId,
            originContract,
            org.admin,
            _orgEpochs[orgId],
            originGeneration[orgId][destinationChainId]
        );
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
        _orgEpochs[orgId] = 1;

        emit OrganizationCreated(orgId, initialAdmin, name, currentNonce);
        emit RoleGranted(orgId, initialAdmin, OrgRole.ORG_ADMIN, msg.sender);
        emit OrgEpochUpdated(orgId, 1);
        _emitLifecycleSnapshot(orgId);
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
        uint64 nextEpoch = _orgEpochs[orgId] + 1;
        _orgEpochs[orgId] = nextEpoch;

        emit OrgAdminTransferred(orgId, previousAdmin, newAdmin);
        emit RoleGranted(orgId, newAdmin, OrgRole.ORG_ADMIN, msg.sender);
        emit RoleRevoked(orgId, previousAdmin, OrgRole.ORG_ADMIN, msg.sender);
        emit OrgEpochUpdated(orgId, nextEpoch);
        _emitLifecycleSnapshot(orgId);
    }

    /// @notice Activates or deactivates `orgId`.
    function setOrganizationActive(
        bytes32 orgId,
        bool active
    ) external override onlyOrgAdmin(orgId) {
        if (_organizations[orgId].active == active) {
            return;
        }
        _organizations[orgId].active = active;
        uint64 nextEpoch = _orgEpochs[orgId] + 1;
        _orgEpochs[orgId] = nextEpoch;
        emit OrganizationStatusUpdated(orgId, active);
        emit OrgEpochUpdated(orgId, nextEpoch);
        _emitLifecycleSnapshot(orgId);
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

        OriginConfig storage previous =
            _origins[orgId][chainId];

        uint64 generation =
            originGeneration[orgId][chainId];

        bool changed =
            generation == 0 ||
            previous.emitter != emitter ||
            previous.active != active;

        if (changed) {
            generation += 1;

            originGeneration[orgId][chainId] =
                generation;

            _origins[orgId][chainId] = OriginConfig({
                emitter: emitter,
                active: active
            });
        }

        // Preserve the legacy event for existing consumers.
        emit OriginConfigured(
            orgId, chainId, emitter, active
        );

        // Authoritative versioned snapshot.
        // Identical requests re-emit the current generation
        // without creating a new authority generation.
        emit OriginConfigurationSnapshot(
            orgId,
            chainId,
            emitter,
            active,
            generation
        );
    }

    /// @dev Emits all lifecycle fields from the same registry state.
    function _emitLifecycleSnapshot(bytes32 orgId) internal {
        Organization storage org = _organizations[orgId];

        emit OrgLifecycleSnapshot(
            orgId,
            org.admin,
            _orgEpochs[orgId],
            org.active
        );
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

    /// @notice Returns the authoritative lifecycle epoch for `orgId`.
    function orgEpoch(bytes32 orgId) external view override returns (uint64) {
        return _orgEpochs[orgId];
    }
}
