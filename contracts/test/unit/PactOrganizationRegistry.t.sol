// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";
import {
    IPactOrganizationRegistry
} from "../../src/interfaces/IPactOrganizationRegistry.sol";

interface VmRegistry {
    function prank(address) external;
    function expectRevert(bytes4) external;
    function expectRevert(bytes calldata) external;
}

contract PactOrganizationRegistryTest {
    VmRegistry private constant vm =
        VmRegistry(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    address private constant ADMIN_A = address(0xA001);
    address private constant ADMIN_B = address(0xB001);
    address private constant MANAGER_A = address(0xA002);
    address private constant EXECUTOR_A = address(0xA003);
    address private constant VERIFIER_A = address(0xA004);
    address private constant ATTACKER = address(0xDEAD);
    address private constant ORIGIN_BASE = address(0x1001);
    address private constant ORIGIN_ETH = address(0x1002);
    address private constant ORIGIN_UNI = address(0x1003);

    PactOrganizationRegistry private registry;

    function setUp() public {
        registry = new PactOrganizationRegistry();
    }

    function testCreateOrganizationAndInitialAdmin() public {
        bytes32 orgId = registry.createOrganization("Org Alpha", ADMIN_A);
        assert(orgId != bytes32(0));
        assert(registry.isActiveOrg(orgId));
        assert(
            registry.checkRole(
                orgId,
                ADMIN_A,
                IPactOrganizationRegistry.OrgRole.ORG_ADMIN
            )
        );
        assert(
            !registry.checkRole(
                orgId,
                ADMIN_B,
                IPactOrganizationRegistry.OrgRole.ORG_ADMIN
            )
        );
        assert(registry.orgNonce() == 1);
    }

    function testRejectInvalidOrganizationCreation() public {
        vm.expectRevert(PactOrganizationRegistry.InvalidName.selector);
        registry.createOrganization("", ADMIN_A);

        vm.expectRevert(PactOrganizationRegistry.InvalidAddress.selector);
        registry.createOrganization("Org Alpha", address(0));
    }

    function testGrantAndRevokeRoles() public {
        bytes32 orgId = registry.createOrganization("Org Alpha", ADMIN_A);

        vm.prank(ADMIN_A);
        registry.grantRole(
            orgId,
            MANAGER_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        assert(
            registry.checkRole(
                orgId,
                MANAGER_A,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            )
        );

        vm.prank(ADMIN_A);
        registry.revokeRole(
            orgId,
            MANAGER_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        assert(
            !registry.checkRole(
                orgId,
                MANAGER_A,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            )
        );
    }

    function testCannotRevokePrimaryAdminWithoutTransfer() public {
        bytes32 orgId = registry.createOrganization("Org Alpha", ADMIN_A);

        vm.prank(ADMIN_A);
        vm.expectRevert(
            PactOrganizationRegistry.CannotRevokePrimaryAdmin.selector
        );
        registry.revokeRole(
            orgId,
            ADMIN_A,
            IPactOrganizationRegistry.OrgRole.ORG_ADMIN
        );

        vm.prank(ADMIN_A);
        registry.transferOrgAdmin(orgId, ADMIN_B);
        assert(
            registry.checkRole(
                orgId,
                ADMIN_B,
                IPactOrganizationRegistry.OrgRole.ORG_ADMIN
            )
        );
        assert(
            !registry.checkRole(
                orgId,
                ADMIN_A,
                IPactOrganizationRegistry.OrgRole.ORG_ADMIN
            )
        );
    }

    function testTransferOrgAdminSelfTransferIsSafelyIdempotent() public {
        bytes32 orgId = registry.createOrganization("Org Alpha", ADMIN_A);

        vm.prank(ADMIN_A);
        registry.transferOrgAdmin(orgId, ADMIN_A);

        assert(
            registry.checkRole(
                orgId,
                ADMIN_A,
                IPactOrganizationRegistry.OrgRole.ORG_ADMIN
            )
        );
        assert(registry.getOrganization(orgId).admin == ADMIN_A);

        // Verify ADMIN_A can still perform admin actions after self-transfer
        vm.prank(ADMIN_A);
        registry.grantRole(
            orgId,
            MANAGER_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        assert(
            registry.checkRole(
                orgId,
                MANAGER_A,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            )
        );
    }

    function testCrossOrganizationIsolation() public {
        bytes32 orgA = registry.createOrganization("Org Alpha", ADMIN_A);
        bytes32 orgB = registry.createOrganization("Org Beta", ADMIN_B);
        assert(orgA != orgB);

        // ADMIN_A cannot grant roles on orgB
        vm.prank(ADMIN_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactOrganizationRegistry.UnauthorizedOrgAdmin.selector,
                orgB,
                ADMIN_A
            )
        );
        registry.grantRole(
            orgB,
            ADMIN_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );

        // ADMIN_A cannot deactivate orgB
        vm.prank(ADMIN_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactOrganizationRegistry.UnauthorizedOrgAdmin.selector,
                orgB,
                ADMIN_A
            )
        );
        registry.setOrganizationActive(orgB, false);

        // ADMIN_A cannot configure origin on orgB
        vm.prank(ADMIN_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactOrganizationRegistry.UnauthorizedOrgAdmin.selector,
                orgB,
                ADMIN_A
            )
        );
        registry.configureOrigin(orgB, 84532, ORIGIN_BASE, true);
    }

    function testConfigureSupportedOriginsAndRejectArbitrum() public {
        bytes32 orgId = registry.createOrganization("Org Alpha", ADMIN_A);

        vm.prank(ADMIN_A);
        registry.configureOrigin(orgId, 84532, ORIGIN_BASE, true);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgId, 11155111, ORIGIN_ETH, true);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgId, 1301, ORIGIN_UNI, true);

        assert(registry.isAuthorizedOrigin(orgId, 84532, ORIGIN_BASE));
        assert(registry.isAuthorizedOrigin(orgId, 11155111, ORIGIN_ETH));
        assert(registry.isAuthorizedOrigin(orgId, 1301, ORIGIN_UNI));

        // Revoking origin immediately invalidates it
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgId, 11155111, ORIGIN_ETH, false);
        assert(!registry.isAuthorizedOrigin(orgId, 11155111, ORIGIN_ETH));

        // Arbitrum Sepolia (421614) is excluded
        vm.prank(ADMIN_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactOrganizationRegistry.UnsupportedOriginChain.selector,
                421614
            )
        );
        registry.configureOrigin(orgId, 421614, ORIGIN_BASE, true);
    }

    function testInactiveOrganizationDisablesRolesAndOrigins() public {
        bytes32 orgId = registry.createOrganization("Org Alpha", ADMIN_A);

        vm.prank(ADMIN_A);
        registry.grantRole(
            orgId,
            EXECUTOR_A,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgId, 84532, ORIGIN_BASE, true);

        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgId, false);

        assert(!registry.isActiveOrg(orgId));
        assert(
            !registry.checkRole(
                orgId,
                EXECUTOR_A,
                IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
            )
        );
        assert(!registry.isAuthorizedOrigin(orgId, 84532, ORIGIN_BASE));
    }

    function testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation(
        address judgeAdmin,
        address intruder
    ) public {
        if (
            judgeAdmin == address(0) ||
            intruder == address(0) ||
            judgeAdmin == intruder
        ) {
            return;
        }

        bytes32 orgA = registry.createOrganization("Org Alpha", ADMIN_A);
        bytes32 judgeOrg = registry.createOrganization("Judge Org", judgeAdmin);
        assert(orgA != judgeOrg);

        vm.prank(intruder);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactOrganizationRegistry.UnauthorizedOrgAdmin.selector,
                judgeOrg,
                intruder
            )
        );
        registry.grantRole(
            judgeOrg,
            intruder,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );

        // A wallet may legitimately administer multiple organizations.
        if (judgeAdmin == ADMIN_A) {
            vm.prank(judgeAdmin);
            registry.grantRole(
                orgA,
                judgeAdmin,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            );

            assert(
                registry.checkRole(
                    orgA,
                    judgeAdmin,
                    IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
                )
            );

            assert(
                !registry.checkRole(
                    judgeOrg,
                    judgeAdmin,
                    IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
                )
            );
        } else {
            vm.prank(judgeAdmin);
            vm.expectRevert(
                abi.encodeWithSelector(
                    PactOrganizationRegistry.UnauthorizedOrgAdmin.selector,
                    orgA,
                    judgeAdmin
                )
            );
            registry.grantRole(
                orgA,
                judgeAdmin,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            );
        }

        assert(
            !registry.checkRole(
                judgeOrg,
                intruder,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            )
        );
    }

    function testOrgEpochLifecycleAndNoOpConsistency() public {
        bytes32 orgId = registry.createOrganization("Epoch Org", ADMIN_A);
        assert(registry.orgEpoch(orgId) == 1);

        // Role grants, revokes, and origin configs do not bump orgEpoch.
        vm.prank(ADMIN_A);
        registry.grantRole(
            orgId,
            MANAGER_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        assert(registry.orgEpoch(orgId) == 1);

        // Redundant setOrganizationActive(true) is a no-op.
        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgId, true);
        assert(registry.orgEpoch(orgId) == 1);

        // Redundant self-transfer is a no-op.
        vm.prank(ADMIN_A);
        registry.transferOrgAdmin(orgId, ADMIN_A);
        assert(registry.orgEpoch(orgId) == 1);

        // A -> B -> A transfer advances epoch 1 -> 2 -> 3.
        vm.prank(ADMIN_A);
        registry.transferOrgAdmin(orgId, ADMIN_B);
        assert(registry.orgEpoch(orgId) == 2);

        vm.prank(ADMIN_B);
        registry.transferOrgAdmin(orgId, ADMIN_A);
        assert(registry.orgEpoch(orgId) == 3);

        // Deactivation and reactivation advance epoch 3 -> 4 -> 5.
        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgId, false);
        assert(registry.orgEpoch(orgId) == 4);

        // Redundant deactivation is a no-op.
        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgId, false);
        assert(registry.orgEpoch(orgId) == 4);

        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgId, true);
        assert(registry.orgEpoch(orgId) == 5);
    }

    function testOrgEpochCrossOrgIsolation() public {
        bytes32 orgA = registry.createOrganization("Org A", ADMIN_A);
        bytes32 orgB = registry.createOrganization("Org B", ADMIN_B);
        assert(registry.orgEpoch(orgA) == 1);
        assert(registry.orgEpoch(orgB) == 1);

        vm.prank(ADMIN_A);
        registry.transferOrgAdmin(orgA, MANAGER_A);
        assert(registry.orgEpoch(orgA) == 2);
        assert(registry.orgEpoch(orgB) == 1);
    }
}
