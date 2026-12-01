// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    IPactOrganizationRegistry
} from "../interfaces/IPactOrganizationRegistry.sol";

interface IPactRegistryOriginView is IPactOrganizationRegistry {
    function originGeneration(
        bytes32 orgId,
        uint256 chainId
    ) external view returns (uint64);

    function getOrganization(
        bytes32 orgId
    ) external view returns (Organization memory);
}

/// @title PactGovernanceOrigin
/// @notice Epoch-scoped governance origin emitter for Base Sepolia, Ethereum Sepolia, and Unichain Sepolia.
contract PactGovernanceOrigin {
    uint256 public constant BASE_SEPOLIA = 84532;
    uint256 public constant ETHEREUM_SEPOLIA = 11155111;
    uint256 public constant UNICHAIN_SEPOLIA = 1301;
    uint256 private constant LOCAL_TESTNET = 31337;

    uint8 public constant ROLE_EXECUTOR = 1;
    uint8 public constant ROLE_VERIFIER = 2;

    IPactRegistryOriginView public immutable registry;

    address public immutable configurationAdmin;
    address public callbackProxy;
    address public authorizedReactive;


    mapping(bytes32 => address) public remoteScopeAdmin;
    mapping(bytes32 => uint64) public remoteScopeEpoch;
    mapping(bytes32 => uint64) public remoteScopeGeneration;

    mapping(bytes32 => bool) public scopeInitialized;
    mapping(bytes32 => mapping(address => uint64)) public highestInitializedEpoch;
    mapping(bytes32 => mapping(address => uint8)) public scopeRoles;
    mapping(bytes32 => mapping(bytes32 => bytes32)) private _proposalHashes;
    mapping(bytes32 => mapping(bytes32 => bytes32)) private _milestoneHashes;
    mapping(bytes32 => mapping(bytes32 => bool)) private _cancelledCommitments;

    error UnsupportedChain(uint256 chainId);
    error UnsupportedOriginChain(uint256 chainId);
    error DependencyMustBeContract(address dependency);
    error UnexpectedRegistryOnRemoteChain(address supplied);
    error RegistryNotConfigured();
    error OrganizationNotFound(bytes32 orgId);
    error OrganizationNotActive(bytes32 orgId);
    error InvalidAddress();
    error InvalidAmount();
    error InvalidProposalRef();
    error InvalidMilestoneSequence();
    error InvalidEpoch();
    error InvalidGeneration();
    error StaleOriginGeneration(
        uint64 requested,
        uint64 current
    );

    error RemoteScopeRequiresCallback();
    error UnauthorizedConfiguration();
    error CallbackAlreadyConfigured();
    error InvalidCallbackProxy();
    error UnauthorizedCallback();
    error UnauthorizedReactiveIdentity();
    error RemoteConfigurationOnly();
    error InsufficientOperationalFunds(
        uint256 required,
        uint256 available
    );
    error ServicePaymentFailed();

    error NonMonotonicEpoch(uint64 requested, uint64 highest);
    error InvalidRoleMask();
    error ScopeAlreadyInitialized(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    );
    error ScopeNotInitialized(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    );
    error UnauthorizedScopeRole(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        address caller,
        uint8 requiredRole
    );
    error ScopeAdminMismatch(address expected, address actual);
    error ScopeEpochMismatch(uint64 expected, uint64 actual);
    error ConflictingProposal(bytes32 orgId, bytes32 proposalRef);
    error ConflictingMilestone(bytes32 commitmentId, uint256 milestoneSequence);

    event OperationalFundingReceived(
        address indexed sender,
        uint256 amount
    );

    event ServicePaymentCompleted(
        address indexed provider,
        uint256 amount
    );

    event RemoteCallbackConfigured(
        address indexed proxy,
        address indexed reactive
    );

    event DuplicateScopeActivationIgnored(
        bytes32 indexed orgId,
        address indexed scopeAdmin,
        uint64 indexed scopeEpoch
    );

    event OrgScopeInitialized(
        bytes32 indexed orgId,
        address indexed scopeAdmin,
        uint64 indexed scopeEpoch
    );

    event RemoteScopeActivated(
        bytes32 indexed orgId,
        address indexed scopeAdmin,
        uint64 indexed scopeEpoch,
        uint64 generation
    );

    event ScopeRoleUpdated(
        bytes32 indexed orgId,
        address indexed scopeAdmin,
        uint64 scopeEpoch,
        address indexed account,
        uint8 roleMask
    );

    event ExistingOrgSynced(
        bytes32 indexed orgId,
        address indexed orgAdmin,
        uint64 scopeEpoch,
        bool active
    );

    event OriginCommitmentApproved(
        bytes32 indexed orgId,
        bytes32 indexed proposalRef,
        address indexed scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation,
        address recipient,
        uint256 amount,
        address executor
    );

    event OriginMilestoneAuthorized(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId,
        address indexed scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation,
        uint256 milestoneSequence,
        address beneficiary,
        uint256 amount,
        address verifier
    );

    event OriginCommitmentCancelled(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId,
        address indexed scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef,
        address executor
    );

    event DuplicateOriginInstructionIgnored(
        bytes32 indexed orgId,
        bytes32 indexed instructionId
    );

    constructor(address initialRegistry) {
        if (
            block.chainid != BASE_SEPOLIA &&
            block.chainid != ETHEREUM_SEPOLIA &&
            block.chainid != UNICHAIN_SEPOLIA &&
            block.chainid != LOCAL_TESTNET
        ) {
            revert UnsupportedChain(block.chainid);
        }

        if (block.chainid == BASE_SEPOLIA) {
            if (initialRegistry == address(0) || initialRegistry.code.length == 0) {
                revert DependencyMustBeContract(initialRegistry);
            }
        } else if (
            block.chainid == ETHEREUM_SEPOLIA ||
            block.chainid == UNICHAIN_SEPOLIA
        ) {
            if (initialRegistry != address(0)) {
                revert UnexpectedRegistryOnRemoteChain(initialRegistry);
            }
        } else if (initialRegistry != address(0)) {
            if (initialRegistry.code.length == 0) {
                revert DependencyMustBeContract(initialRegistry);
            }
        }

        registry = IPactRegistryOriginView(initialRegistry);
        configurationAdmin = msg.sender;
    }

    /// @notice Configures remote callback authentication once.
    function configureRemoteCallback(
        address proxy,
        address reactive
    ) external {
        if (
            block.chainid != ETHEREUM_SEPOLIA &&
            block.chainid != UNICHAIN_SEPOLIA
        ) {
            revert RemoteConfigurationOnly();
        }

        if (msg.sender != configurationAdmin) {
            revert UnauthorizedConfiguration();
        }

        if (callbackProxy != address(0)) {
            revert CallbackAlreadyConfigured();
        }

        if (
            proxy == address(0) ||
            proxy.code.length == 0
        ) {
            revert InvalidCallbackProxy();
        }

        if (reactive == address(0)) {
            revert InvalidAddress();
        }

        callbackProxy = proxy;
        authorizedReactive = reactive;

        emit RemoteCallbackConfigured(proxy, reactive);
    }

    /// @notice Receives native operational funding on remote origins.
    receive() external payable {
        if (
            block.chainid != ETHEREUM_SEPOLIA &&
            block.chainid != UNICHAIN_SEPOLIA
        ) {
            revert RemoteConfigurationOnly();
        }

        emit OperationalFundingReceived(
            msg.sender,
            msg.value
        );
    }

    /// @notice Pays authenticated callback service charges.
    function pay(uint256 amount) external {
        if (
            block.chainid != ETHEREUM_SEPOLIA &&
            block.chainid != UNICHAIN_SEPOLIA
        ) {
            revert RemoteConfigurationOnly();
        }

        if (
            callbackProxy == address(0) ||
            msg.sender != callbackProxy
        ) {
            revert UnauthorizedCallback();
        }

        uint256 available = address(this).balance;

        if (amount > available) {
            revert InsufficientOperationalFunds(
                amount,
                available
            );
        }

        if (amount != 0) {
            (bool success, ) = payable(callbackProxy).call{
                value: amount
            }("");

            if (!success) {
                revert ServicePaymentFailed();
            }
        }

        emit ServicePaymentCompleted(
            callbackProxy,
            amount
        );
    }

    /// @notice Activates a scope through authenticated Reactive delivery.
    function activateAuthorizedScope(
        address reactiveSender,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation
    ) external {
        if (
            block.chainid != ETHEREUM_SEPOLIA &&
            block.chainid != UNICHAIN_SEPOLIA
        ) {
            revert RemoteConfigurationOnly();
        }

        if (
            callbackProxy == address(0) ||
            msg.sender != callbackProxy
        ) {
            revert UnauthorizedCallback();
        }

        if (reactiveSender != authorizedReactive) {
            revert UnauthorizedReactiveIdentity();
        }

        if (
            orgId == bytes32(0) ||
            scopeAdmin == address(0)
        ) {
            revert InvalidAddress();
        }

        if (scopeEpoch == 0) {
            revert InvalidEpoch();
        }

        if (generation == 0) {
            revert InvalidGeneration();
        }

        uint64 currentGeneration =
            remoteScopeGeneration[orgId];

        if (generation < currentGeneration) {
            revert StaleOriginGeneration(
                generation,
                currentGeneration
            );
        }

        uint64 highest = remoteScopeEpoch[orgId];

        if (scopeEpoch < highest) {
            revert NonMonotonicEpoch(scopeEpoch, highest);
        }

        if (
            scopeEpoch == highest &&
            remoteScopeAdmin[orgId] != scopeAdmin
        ) {
            revert ScopeAdminMismatch(
                remoteScopeAdmin[orgId],
                scopeAdmin
            );
        }

        bytes32 key = computeRemoteScopeKey(
            orgId,
            scopeAdmin,
            scopeEpoch,
            generation
        );

        if (scopeInitialized[key]) {
            emit DuplicateScopeActivationIgnored(
                orgId,
                scopeAdmin,
                scopeEpoch
            );

            // Repeat acknowledgement without changing roles
            // or restoring historical authority.
            emit RemoteScopeActivated(
                orgId,
                scopeAdmin,
                scopeEpoch,
                generation
            );
            return;
        }

        remoteScopeAdmin[orgId] = scopeAdmin;
        remoteScopeEpoch[orgId] = scopeEpoch;
        remoteScopeGeneration[orgId] = generation;

        highestInitializedEpoch[orgId][scopeAdmin] =
            scopeEpoch;

        scopeInitialized[key] = true;

        emit RemoteScopeActivated(
            orgId,
            scopeAdmin,
            scopeEpoch,
            generation
        );
    }

    function computeScopeKey(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) public pure returns (bytes32) {
        return keccak256(abi.encode(orgId, scopeAdmin, scopeEpoch));
    }

    function computeRemoteScopeKey(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation
    ) public pure returns (bytes32) {
        return keccak256(
            abi.encode(
                orgId,
                scopeAdmin,
                scopeEpoch,
                generation
            )
        );
    }

    function _currentScopeKey(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) internal view returns (bytes32) {
        if (address(registry) != address(0)) {
            return computeScopeKey(
                orgId,
                scopeAdmin,
                scopeEpoch
            );
        }

        return computeRemoteScopeKey(
            orgId,
            scopeAdmin,
            scopeEpoch,
            remoteScopeGeneration[orgId]
        );
    }

    function _currentOriginGeneration(
        bytes32 orgId
    ) internal view returns (uint64 generation) {
        if (address(registry) != address(0)) {
            generation = registry.originGeneration(
                orgId,
                block.chainid
            );

            if (!registry.isAuthorizedOrigin(
                orgId,
                block.chainid,
                address(this)
            )) {
                revert InvalidGeneration();
            }
        } else {
            generation = remoteScopeGeneration[orgId];
        }

        if (generation == 0) {
            revert InvalidGeneration();
        }
    }

    function computeCommitmentId(
        uint256 originChainId,
        address originContract,
        bytes32 orgId,
        bytes32 proposalRef
    ) public pure returns (bytes32) {
        return
            keccak256(
                abi.encode(originChainId, originContract, orgId, proposalRef)
            );
    }

    function computeMilestoneId(
        bytes32 commitmentId,
        uint256 milestoneSequence
    ) public pure returns (bytes32) {
        return keccak256(abi.encode(commitmentId, milestoneSequence));
    }

    /// @notice Initializes an isolated (orgId, msg.sender, scopeEpoch) scope with monotonic epoch enforcement.
    /// @dev Direct initialization requires an authoritative local registry.
    ///      Remote scopes require authenticated callback activation.
    function initializeOrgScope(bytes32 orgId, uint64 scopeEpoch) external {
        if (address(registry) == address(0)) {
            revert RemoteScopeRequiresCallback();
        }

        if (orgId == bytes32(0)) {
            revert OrganizationNotFound(orgId);
        }
        if (scopeEpoch == 0) {
            revert InvalidEpoch();
        }
        if (address(registry) != address(0)) {
            if (!registry.isActiveOrg(orgId)) {
                revert OrganizationNotActive(orgId);
            }
            address authAdmin = registry.getOrganization(orgId).admin;
            if (msg.sender != authAdmin) {
                revert ScopeAdminMismatch(authAdmin, msg.sender);
            }
            uint64 authEpoch = registry.orgEpoch(orgId);
            if (scopeEpoch != authEpoch) {
                revert ScopeEpochMismatch(authEpoch, scopeEpoch);
            }
        }
        uint64 prevHighest = highestInitializedEpoch[orgId][msg.sender];
        if (scopeEpoch <= prevHighest) {
            revert NonMonotonicEpoch(scopeEpoch, prevHighest);
        }
        bytes32 scopeKey = _currentScopeKey(
            orgId,
            msg.sender,
            scopeEpoch
        );
        if (scopeInitialized[scopeKey]) {
            revert ScopeAlreadyInitialized(orgId, msg.sender, scopeEpoch);
        }
        highestInitializedEpoch[orgId][msg.sender] = scopeEpoch;
        scopeInitialized[scopeKey] = true;
        emit OrgScopeInitialized(orgId, msg.sender, scopeEpoch);
    }

    /// @notice Grants or revokes executor/verifier bitmask roles strictly within (orgId, msg.sender, scopeEpoch).
    function setScopeRole(
        bytes32 orgId,
        uint64 scopeEpoch,
        address account,
        uint8 roleMask,
        bool active
    ) external {
        if (address(registry) == address(0)) {
            _requireCurrentRemoteScope(
                orgId,
                msg.sender,
                scopeEpoch
            );
        } else {
            if (!registry.isActiveOrg(orgId)) {
                revert OrganizationNotActive(orgId);
            }

            address currentAdmin =
                registry.getOrganization(orgId).admin;

            if (msg.sender != currentAdmin) {
                revert ScopeAdminMismatch(
                    currentAdmin,
                    msg.sender
                );
            }

            uint64 currentEpoch = registry.orgEpoch(orgId);

            if (scopeEpoch != currentEpoch) {
                revert ScopeEpochMismatch(
                    currentEpoch,
                    scopeEpoch
                );
            }
        }

        bytes32 scopeKey = _currentScopeKey(
            orgId,
            msg.sender,
            scopeEpoch
        );
        if (!scopeInitialized[scopeKey]) {
            revert ScopeNotInitialized(orgId, msg.sender, scopeEpoch);
        }
        if (account == address(0)) {
            revert InvalidAddress();
        }
        if (roleMask == 0 || (roleMask & ~(ROLE_EXECUTOR | ROLE_VERIFIER)) != 0) {
            revert InvalidRoleMask();
        }

        uint8 updated = active
            ? (scopeRoles[scopeKey][account] | roleMask)
            : (scopeRoles[scopeKey][account] & ~roleMask);
        scopeRoles[scopeKey][account] = updated;
        emit ScopeRoleUpdated(orgId, msg.sender, scopeEpoch, account, updated);
    }

    /// @notice Emits authoritative Base Sepolia organization state for orgs created before Coordinator subscription.
    function syncExistingOrg(bytes32 orgId) external {
        if (address(registry) == address(0)) {
            revert RegistryNotConfigured();
        }
        IPactOrganizationRegistry.Organization memory org = registry
            .getOrganization(orgId);
        if (org.createdAt == 0) {
            revert OrganizationNotFound(orgId);
        }
        emit ExistingOrgSynced(
            orgId,
            org.admin,
            registry.orgEpoch(orgId),
            org.active
        );
    }

    /// @notice Approves a commitment originating on this chain.
    function approveCommitment(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        bytes32 proposalRef,
        address recipient,
        uint256 amount
    ) external returns (bytes32 commitmentId) {
        if (proposalRef == bytes32(0)) {
            revert InvalidProposalRef();
        }
        if (recipient == address(0)) {
            revert InvalidAddress();
        }
        if (amount == 0) {
            revert InvalidAmount();
        }

        bytes32 scopeKey = _requireAuthorized(
            orgId,
            scopeAdmin,
            scopeEpoch,
            ROLE_EXECUTOR,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );

        commitmentId = computeCommitmentId(
            block.chainid,
            address(this),
            orgId,
            proposalRef
        );

        bytes32 curHash = keccak256(abi.encode(recipient, amount));
        bytes32 prevHash = _proposalHashes[scopeKey][proposalRef];
        if (prevHash != bytes32(0)) {
            if (prevHash != curHash) {
                revert ConflictingProposal(orgId, proposalRef);
            }
            emit DuplicateOriginInstructionIgnored(orgId, commitmentId);
            return commitmentId;
        }

        _proposalHashes[scopeKey][proposalRef] = curHash;
        _emitOriginCommitmentApproved(
            orgId,
            proposalRef,
            scopeAdmin,
            scopeEpoch,
            recipient,
            amount
        );
    }

    /// @notice Authorizes a milestone payment for a commitment from any supported origin of the same orgId.
    function authorizeMilestone(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef,
        uint256 milestoneSequence,
        address beneficiary,
        uint256 amount
    ) external returns (bytes32 commitmentId, bytes32 milestoneId) {
        _requireSupportedOriginChain(originChainId);
        if (originContract == address(0) || beneficiary == address(0)) {
            revert InvalidAddress();
        }
        if (proposalRef == bytes32(0)) {
            revert InvalidProposalRef();
        }
        if (milestoneSequence == 0) {
            revert InvalidMilestoneSequence();
        }
        if (amount == 0) {
            revert InvalidAmount();
        }

        bytes32 scopeKey = _requireAuthorized(
            orgId,
            scopeAdmin,
            scopeEpoch,
            ROLE_VERIFIER,
            IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
        );

        commitmentId = computeCommitmentId(
            originChainId,
            originContract,
            orgId,
            proposalRef
        );
        milestoneId = computeMilestoneId(commitmentId, milestoneSequence);

        bytes32 curHash = keccak256(abi.encode(beneficiary, amount));
        bytes32 prevHash = _milestoneHashes[scopeKey][milestoneId];
        if (prevHash != bytes32(0)) {
            if (prevHash != curHash) {
                revert ConflictingMilestone(commitmentId, milestoneSequence);
            }
            emit DuplicateOriginInstructionIgnored(orgId, milestoneId);
            return (commitmentId, milestoneId);
        }

        _milestoneHashes[scopeKey][milestoneId] = curHash;
        _emitOriginMilestoneAuthorized(
            orgId,
            commitmentId,
            scopeAdmin,
            scopeEpoch,
            milestoneSequence,
            beneficiary,
            amount
        );
    }

    /// @notice Cancels a commitment from any supported origin of the same orgId.
    function cancelCommitment(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef
    ) external returns (bytes32 commitmentId) {
        _requireSupportedOriginChain(originChainId);
        if (originContract == address(0)) {
            revert InvalidAddress();
        }
        if (proposalRef == bytes32(0)) {
            revert InvalidProposalRef();
        }

        bytes32 scopeKey = _requireAuthorized(
            orgId,
            scopeAdmin,
            scopeEpoch,
            ROLE_EXECUTOR,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );

        commitmentId = computeCommitmentId(
            originChainId,
            originContract,
            orgId,
            proposalRef
        );

        if (_cancelledCommitments[scopeKey][commitmentId]) {
            emit DuplicateOriginInstructionIgnored(orgId, commitmentId);
            return commitmentId;
        }

        _cancelledCommitments[scopeKey][commitmentId] = true;
        _emitOriginCommitmentCancelled(
            orgId,
            commitmentId,
            scopeAdmin,
            scopeEpoch,
            originChainId,
            originContract,
            proposalRef
        );
    }

    function _emitOriginCommitmentApproved(
        bytes32 orgId,
        bytes32 proposalRef,
        address scopeAdmin,
        uint64 scopeEpoch,
        address recipient,
        uint256 amount
    ) internal {
        emit OriginCommitmentApproved(
            orgId,
            proposalRef,
            scopeAdmin,
            scopeEpoch,
            _currentOriginGeneration(orgId),
            recipient,
            amount,
            msg.sender
        );
    }

    function _emitOriginMilestoneAuthorized(
        bytes32 orgId,
        bytes32 commitmentId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint256 milestoneSequence,
        address beneficiary,
        uint256 amount
    ) internal {
        emit OriginMilestoneAuthorized(
            orgId,
            commitmentId,
            scopeAdmin,
            scopeEpoch,
            _currentOriginGeneration(orgId),
            milestoneSequence,
            beneficiary,
            amount,
            msg.sender
        );
    }

    function _emitOriginCommitmentCancelled(
        bytes32 orgId,
        bytes32 commitmentId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef
    ) internal {
        emit OriginCommitmentCancelled(
            orgId,
            commitmentId,
            scopeAdmin,
            scopeEpoch,
            _currentOriginGeneration(orgId),
            originChainId,
            originContract,
            proposalRef,
            msg.sender
        );
    }

    function _requireSupportedOriginChain(uint256 chainId) internal pure {
        if (
            chainId != BASE_SEPOLIA &&
            chainId != ETHEREUM_SEPOLIA &&
            chainId != UNICHAIN_SEPOLIA
        ) {
            revert UnsupportedOriginChain(chainId);
        }
    }

    /// @dev Rejects historical remote authority.
    function _requireCurrentRemoteScope(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) internal view {
        address currentAdmin = remoteScopeAdmin[orgId];
        uint64 currentEpoch = remoteScopeEpoch[orgId];

        if (currentEpoch == 0) {
            revert ScopeNotInitialized(
                orgId,
                scopeAdmin,
                scopeEpoch
            );
        }

        if (scopeAdmin != currentAdmin) {
            revert ScopeAdminMismatch(
                currentAdmin,
                scopeAdmin
            );
        }

        if (scopeEpoch != currentEpoch) {
            revert ScopeEpochMismatch(
                currentEpoch,
                scopeEpoch
            );
        }
    }

    function _requireAuthorized(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint8 requiredMask,
        IPactOrganizationRegistry.OrgRole requiredRegistryRole
    ) internal view returns (bytes32 scopeKey) {
        if (orgId == bytes32(0) || scopeAdmin == address(0)) {
            revert InvalidAddress();
        }
        if (scopeEpoch == 0) {
            revert InvalidEpoch();
        }
        scopeKey = _currentScopeKey(
            orgId,
            scopeAdmin,
            scopeEpoch
        );

        if (address(registry) != address(0)) {
            if (!registry.isActiveOrg(orgId)) {
                revert OrganizationNotActive(orgId);
            }
            address authAdmin = registry.getOrganization(orgId).admin;
            if (scopeAdmin != authAdmin) {
                revert ScopeAdminMismatch(authAdmin, scopeAdmin);
            }
            uint64 authEpoch = registry.orgEpoch(orgId);
            if (scopeEpoch != authEpoch) {
                revert ScopeEpochMismatch(authEpoch, scopeEpoch);
            }
            if (!registry.checkRole(orgId, msg.sender, requiredRegistryRole)) {
                revert UnauthorizedScopeRole(
                    orgId,
                    scopeAdmin,
                    scopeEpoch,
                    msg.sender,
                    requiredMask
                );
            }
        } else {
            _requireCurrentRemoteScope(
                orgId,
                scopeAdmin,
                scopeEpoch
            );

            if (!scopeInitialized[scopeKey]) {
                revert ScopeNotInitialized(orgId, scopeAdmin, scopeEpoch);
            }
            if ((scopeRoles[scopeKey][msg.sender] & requiredMask) == 0) {
                revert UnauthorizedScopeRole(
                    orgId,
                    scopeAdmin,
                    scopeEpoch,
                    msg.sender,
                    requiredMask
                );
            }
        }
    }
}
