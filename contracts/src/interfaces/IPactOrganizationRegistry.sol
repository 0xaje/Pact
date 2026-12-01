// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

/// @title IPactOrganizationRegistry
/// @notice Interface for Pact organization onboarding, per-org RBAC, and origin emitter allowlists.
interface IPactOrganizationRegistry {
    enum OrgRole {
        NONE,
        ORG_ADMIN,
        TREASURY_MANAGER,
        GOVERNANCE_EXECUTOR,
        MILESTONE_VERIFIER
    }

    struct Organization {
        bytes32 orgId;
        string name;
        address admin;
        bool active;
        uint64 createdAt;
    }

    struct OriginConfig {
        address emitter;
        bool active;
    }

    function createOrganization(
        string calldata name,
        address initialAdmin
    ) external returns (bytes32 orgId);

    function grantRole(
        bytes32 orgId,
        address account,
        OrgRole role
    ) external;

    function revokeRole(
        bytes32 orgId,
        address account,
        OrgRole role
    ) external;

    function transferOrgAdmin(bytes32 orgId, address newAdmin) external;

    function setOrganizationActive(bytes32 orgId, bool active) external;

    function configureOrigin(
        bytes32 orgId,
        uint256 chainId,
        address emitter,
        bool active
    ) external;

    function isActiveOrg(bytes32 orgId) external view returns (bool);

    function checkRole(
        bytes32 orgId,
        address account,
        OrgRole role
    ) external view returns (bool);

    function isAuthorizedOrigin(
        bytes32 orgId,
        uint256 chainId,
        address emitter
    ) external view returns (bool);

    function orgEpoch(bytes32 orgId) external view returns (uint64);

    function originGeneration(bytes32 orgId, uint256 chainId) external view returns (uint64);
}
