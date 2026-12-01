// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";
import {
    IPactOrganizationRegistry
} from "../../src/interfaces/IPactOrganizationRegistry.sol";
import {
    PactGovernanceOrigin
} from "../../src/origin/PactGovernanceOrigin.sol";

interface VmOrigin {
    function prank(address) external;
    function chainId(uint256) external;
    function expectRevert(bytes calldata) external;
    function expectRevert(bytes4) external;
    function expectEmit(bool, bool, bool, bool) external;
}

contract PactGovernanceOriginTest {
    VmOrigin private constant vm =
        VmOrigin(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    address private constant ADMIN_A = address(0xA001);
    address private constant ADMIN_B = address(0xB001);
    address private constant EXEC_A = address(0xA002);
    address private constant VERIFIER_A = address(0xA003);
    address private constant EXEC_B = address(0xB002);
    address private constant ATTACKER = address(0xDEAD);
    address private constant RECIPIENT_1 = address(0x1111);
    address private constant RECIPIENT_2 = address(0x2222);

    PactGovernanceOrigin private remoteOrigin;
    address private constant CALLBACK_PROXY = address(0xCA11);
    address private constant REACTIVE_SENDER = address(0xBEEF);
    PactOrganizationRegistry private registry;
    PactGovernanceOrigin private baseOrigin;

    bytes32 private orgA;
    bytes32 private orgB;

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

    event ExistingOrgSynced(
        bytes32 indexed orgId,
        address indexed orgAdmin,
        uint64 scopeEpoch,
        bool active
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

    function setUp() public {
        vm.chainId(11155111);
        remoteOrigin = new PactGovernanceOrigin(address(0));
        remoteOrigin.configureRemoteCallback(address(this), REACTIVE_SENDER);
        vm.chainId(84532);
        registry = new PactOrganizationRegistry();
        baseOrigin = new PactGovernanceOrigin(address(registry));

        orgA = registry.createOrganization("Org A", ADMIN_A);
        orgB = registry.createOrganization("Org B", ADMIN_B);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 84532, address(baseOrigin), true);
        vm.prank(ADMIN_B);
        registry.configureOrigin(orgB, 84532, address(baseOrigin), true);

        _activate(orgA, ADMIN_A, 1, 1);
        vm.prank(ADMIN_A);
        remoteOrigin.setScopeRole(orgA, 1, EXEC_A, 1, true);
        vm.prank(ADMIN_A);
        remoteOrigin.setScopeRole(orgA, 1, VERIFIER_A, 2, true);

        _activate(orgB, ADMIN_B, 1, 1);
        vm.prank(ADMIN_B);
        remoteOrigin.setScopeRole(orgB, 1, EXEC_B, 1, true);
    }

    function _activate(bytes32 orgId, address admin, uint64 epoch, uint64 generation) internal {
        vm.chainId(11155111);
        remoteOrigin.activateAuthorizedScope(REACTIVE_SENDER, orgId, admin, epoch, generation);
    }

    function testIndependentOrganizationIsolation() public {
        bytes32 prop = keccak256("prop-iso");
        vm.prank(EXEC_B);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnauthorizedScopeRole.selector,
                orgA,
                ADMIN_A,
                uint64(1),
                EXEC_B,
                uint8(1)
            )
        );
        remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            prop,
            RECIPIENT_1,
            10_000_000
        );
    }

    function testUnauthorizedCallerCannotControlAdminScope() public {
        // Attacker initializing (orgA, ATTACKER, 1) cannot grant roles or act under (orgA, ADMIN_A, 1).
        vm.prank(ATTACKER);
        vm.expectRevert(PactGovernanceOrigin.RemoteScopeRequiresCallback.selector);
        remoteOrigin.initializeOrgScope(orgA, 1);

        vm.prank(ATTACKER);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.ScopeAdminMismatch.selector,
                ADMIN_A,
                ATTACKER
            )
        );
        remoteOrigin.setScopeRole(orgA, 2, ATTACKER, 1, true);

        vm.prank(ATTACKER);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnauthorizedScopeRole.selector,
                orgA,
                ADMIN_A,
                uint64(1),
                ATTACKER,
                uint8(1)
            )
        );
        remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            keccak256("p"),
            RECIPIENT_1,
            1_000_000
        );
    }

    function testHistoricalPermissionsNotInheritedByNewEpoch() public {
        _activate(orgA, ADMIN_A, 2, 2);

        // EXEC_A and VERIFIER_A from epoch 1 have zero roles in epoch 2.
        vm.prank(EXEC_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnauthorizedScopeRole.selector,
                orgA,
                ADMIN_A,
                uint64(2),
                EXEC_A,
                uint8(1)
            )
        );
        remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            2,
            keccak256("p-ep2"),
            RECIPIENT_1,
            5_000_000
        );
    }

    function testExecutorAndVerifierRoleSeparation() public {
        bytes32 p = keccak256("sep-1");
        vm.prank(VERIFIER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnauthorizedScopeRole.selector,
                orgA,
                ADMIN_A,
                uint64(1),
                VERIFIER_A,
                uint8(1)
            )
        );
        remoteOrigin.approveCommitment(orgA, ADMIN_A, 1, p, RECIPIENT_1, 100);

        vm.prank(VERIFIER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnauthorizedScopeRole.selector,
                orgA,
                ADMIN_A,
                uint64(1),
                VERIFIER_A,
                uint8(1)
            )
        );
        remoteOrigin.cancelCommitment(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p
        );

        vm.prank(EXEC_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnauthorizedScopeRole.selector,
                orgA,
                ADMIN_A,
                uint64(1),
                EXEC_A,
                uint8(2)
            )
        );
        remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p,
            1,
            RECIPIENT_1,
            50
        );
    }

    function testRevokedRoleCannotEmitAuthorizedInstructions() public {
        vm.prank(ADMIN_A);
        remoteOrigin.setScopeRole(orgA, 1, EXEC_A, 1, false);

        vm.prank(EXEC_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnauthorizedScopeRole.selector,
                orgA,
                ADMIN_A,
                uint64(1),
                EXEC_A,
                uint8(1)
            )
        );
        remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            keccak256("revoked"),
            RECIPIENT_1,
            1_000_000
        );
    }

    function testFuzzDynamicAmountsAndBeneficiaries(
        address beneficiary,
        uint96 amount,
        bytes32 propRef
    ) public {
        if (beneficiary == address(0) || amount == 0 || propRef == bytes32(0)) {
            return;
        }

        vm.chainId(11155111);
        vm.prank(EXEC_A);
        bytes32 cid = remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            propRef,
            beneficiary,
            amount
        );
        bytes32 expected = keccak256(
            abi.encode(block.chainid, address(remoteOrigin), orgA, propRef)
        );
        assert(cid == expected);

        vm.prank(VERIFIER_A);
        (bytes32 mCid, bytes32 mid) = remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            block.chainid,
            address(remoteOrigin),
            propRef,
            1,
            beneficiary,
            amount
        );
        assert(mCid == cid);
        assert(mid == keccak256(abi.encode(cid, uint256(1))));
    }

    function testMultipleCommitmentsCrossChainIdentityAndEventEncoding() public {
        bytes32 p1 = keccak256("multi-1");
        vm.expectEmit(true, true, true, true);
        emit OriginCommitmentApproved(
            orgA,
            p1,
            ADMIN_A,
            1,
            1,
            RECIPIENT_1,
            12_345_678,
            EXEC_A
        );
        vm.prank(EXEC_A);
        bytes32 cid1 = remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            p1,
            RECIPIENT_1,
            12_345_678
        );

        // Cross-chain milestone & cancellation referencing Ethereum Sepolia (11155111) origin.
        address ethOrigin = address(0xE111);
        bytes32 pEth = keccak256("eth-prop");
        vm.prank(VERIFIER_A);
        (bytes32 ethCid, ) = remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            ethOrigin,
            pEth,
            1,
            RECIPIENT_2,
            7_000_000
        );
        assert(
            ethCid ==
                keccak256(abi.encode(uint256(11155111), ethOrigin, orgA, pEth))
        );
        assert(ethCid != cid1);

        vm.prank(EXEC_A);
        bytes32 cancelledCid = remoteOrigin.cancelCommitment(
            orgA,
            ADMIN_A,
            1,
            11155111,
            ethOrigin,
            pEth
        );
        assert(cancelledCid == ethCid);
    }

    function testDuplicateAndConflictingInstructions() public {
        bytes32 p = keccak256("dup-1");
        vm.prank(EXEC_A);
        bytes32 cid1 = remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            p,
            RECIPIENT_1,
            10_000_000
        );

        // Exact duplicate is idempotent.
        vm.prank(EXEC_A);
        bytes32 cid2 = remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            p,
            RECIPIENT_1,
            10_000_000
        );
        assert(cid1 == cid2);

        // Conflicting amount reverts.
        vm.prank(EXEC_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.ConflictingProposal.selector,
                orgA,
                p
            )
        );
        remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            p,
            RECIPIENT_1,
            20_000_000
        );
    }

    function testLegitimateReauthorizationUnderNewEpoch() public {
        // M202-F02: Complete reauthorization lifecycle across approval, milestone, and cancellation.
        bytes32 prop = keccak256("reauth-prop");
        bytes32 expectedCid = remoteOrigin.computeCommitmentId(
            11155111,
            address(remoteOrigin),
            orgA,
            prop
        );
        bytes32 expectedMid = remoteOrigin.computeMilestoneId(expectedCid, 1);

        // 1. Original instructions under epoch 1.
        vm.chainId(11155111);
        vm.prank(EXEC_A);
        assert(
            remoteOrigin.approveCommitment(
                orgA,
                ADMIN_A,
                1,
                prop,
                RECIPIENT_1,
                5_000_000
            ) == expectedCid
        );

        vm.prank(VERIFIER_A);
        (bytes32 mCid1, bytes32 mid1) = remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            prop,
            1,
            RECIPIENT_1,
            2_000_000
        );
        assert(mCid1 == expectedCid && mid1 == expectedMid);

        vm.prank(EXEC_A);
        assert(
            remoteOrigin.cancelCommitment(
                orgA,
                ADMIN_A,
                1,
                11155111,
                address(remoteOrigin),
                prop
            ) == expectedCid
        );

        // 2. Advance authoritative Base registry lifecycle A -> B -> A (epoch 1 -> 2 -> 3).
        vm.prank(ADMIN_A);
        registry.transferOrgAdmin(orgA, ADMIN_B);
        vm.prank(ADMIN_B);
        registry.transferOrgAdmin(orgA, ADMIN_A);
        assert(registry.orgEpoch(orgA) == 3);

        // 3. Establish fresh permissions under epoch 3.
        _activate(orgA, ADMIN_A, 3, 3);
        vm.prank(ADMIN_A);
        remoteOrigin.setScopeRole(orgA, 3, EXEC_A, 1, true);
        vm.prank(ADMIN_A);
        remoteOrigin.setScopeRole(orgA, 3, VERIFIER_A, 2, true);

        // 4. Reauthorize same approval, milestone, and cancellation under epoch 3; verify unchanged IDs & new events.
        vm.expectEmit(true, true, true, true);
        emit OriginCommitmentApproved(
            orgA,
            prop,
            ADMIN_A,
            3,
            3,
            RECIPIENT_1,
            5_000_000,
            EXEC_A
        );
        vm.prank(EXEC_A);
        assert(
            remoteOrigin.approveCommitment(
                orgA,
                ADMIN_A,
                3,
                prop,
                RECIPIENT_1,
                5_000_000
            ) == expectedCid
        );

        vm.expectEmit(true, true, true, true);
        emit OriginMilestoneAuthorized(
            orgA,
            expectedCid,
            ADMIN_A,
            3,
            3,
            1,
            RECIPIENT_1,
            2_000_000,
            VERIFIER_A
        );
        vm.prank(VERIFIER_A);
        (mCid1, mid1) = remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            3,
            11155111,
            address(remoteOrigin),
            prop,
            1,
            RECIPIENT_1,
            2_000_000
        );
        assert(mCid1 == expectedCid && mid1 == expectedMid);

        vm.expectEmit(true, true, true, true);
        emit OriginCommitmentCancelled(
            orgA,
            expectedCid,
            ADMIN_A,
            3,
            3,
            11155111,
            address(remoteOrigin),
            prop,
            EXEC_A
        );
        vm.prank(EXEC_A);
        assert(
            remoteOrigin.cancelCommitment(
                orgA,
                ADMIN_A,
                3,
                11155111,
                address(remoteOrigin),
                prop
            ) == expectedCid
        );

        // 5. Historical epoch 1 permissions remain isolated from epoch 2 or uninitialized scopes.
        vm.prank(EXEC_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.ScopeEpochMismatch.selector,
                uint64(3),
                uint64(2)
            )
        );
        remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            2,
            prop,
            RECIPIENT_1,
            5_000_000
        );
    }

    function testRejectUnsupportedChainsAndArbitrum() public {
        vm.prank(VERIFIER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnsupportedOriginChain.selector,
                uint256(421614)
            )
        );
        remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            421614,
            address(0x9999),
            keccak256("arb"),
            1,
            RECIPIENT_1,
            100
        );

        vm.chainId(421614);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnsupportedChain.selector,
                uint256(421614)
            )
        );
        new PactGovernanceOrigin(address(0));
    }

    function testBaseOriginRegistrySyncAndAuthoritativeRoleEnforcement() public {
        vm.chainId(84532);
        vm.expectEmit(true, true, false, true);
        emit ExistingOrgSynced(orgA, ADMIN_A, 1, true);
        baseOrigin.syncExistingOrg(orgA);

        vm.prank(ADMIN_A);
        registry.grantRole(
            orgA,
            EXEC_A,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );

        vm.prank(EXEC_A);
        bytes32 cid = baseOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            keccak256("base-prop"),
            RECIPIENT_1,
            4_000_000
        );
        assert(cid != bytes32(0));
    }

    function testM202F01_MonotonicEpochAndBaseScopeGuard() public {
        // Remote origin rejects non-monotonic / backdated epoch (1 <= 1).
        vm.prank(ADMIN_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.RemoteScopeRequiresCallback.selector
            )
        );
        remoteOrigin.initializeOrgScope(orgA, 1);

        // Base origin rejects premature future epoch (2 != 1).
        vm.prank(ADMIN_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.ScopeEpochMismatch.selector,
                uint64(1),
                uint64(2)
            )
        );
        baseOrigin.initializeOrgScope(orgA, 2);

        // Base origin rejects wrong admin initializing orgA.
        vm.prank(ATTACKER);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.ScopeAdminMismatch.selector,
                ADMIN_A,
                ATTACKER
            )
        );
        baseOrigin.initializeOrgScope(orgA, 1);
    }

    function testM202F03_NetworkConstructorConfigurations() public {
        // Base Sepolia (84532) accepts valid registry contract, rejects address(0) & EOA.
        vm.chainId(84532);
        PactGovernanceOrigin b = new PactGovernanceOrigin(address(registry));
        assert(address(b.registry()) == address(registry));

        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.DependencyMustBeContract.selector,
                address(0)
            )
        );
        new PactGovernanceOrigin(address(0));

        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.DependencyMustBeContract.selector,
                address(0xBEEF)
            )
        );
        new PactGovernanceOrigin(address(0xBEEF));

        // Ethereum Sepolia (11155111) & Unichain Sepolia (1301) accept address(0), reject non-zero registry.
        vm.chainId(11155111);
        PactGovernanceOrigin e = new PactGovernanceOrigin(address(0));
        assert(address(e.registry()) == address(0));
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnexpectedRegistryOnRemoteChain.selector,
                address(registry)
            )
        );
        new PactGovernanceOrigin(address(registry));

        vm.chainId(1301);
        PactGovernanceOrigin u = new PactGovernanceOrigin(address(0));
        assert(address(u.registry()) == address(0));
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnexpectedRegistryOnRemoteChain.selector,
                address(registry)
            )
        );
        new PactGovernanceOrigin(address(registry));

        // Unsupported mainnet (1) reverts.
        vm.chainId(1);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnsupportedChain.selector,
                uint256(1)
            )
        );
        new PactGovernanceOrigin(address(0));
    }

    function testM202F04_CompleteInstructionAndLifecycleCoverage() public {
        vm.chainId(11155111);
        bytes32 p = keccak256("cov-prop");
        bytes32 cid = remoteOrigin.computeCommitmentId(
            11155111,
            address(remoteOrigin),
            orgA,
            p
        );

        // 1. Duplicate approval emits DuplicateOriginInstructionIgnored.
        vm.prank(EXEC_A);
        remoteOrigin.approveCommitment(orgA, ADMIN_A, 1, p, RECIPIENT_1, 100);
        vm.expectEmit(true, true, false, false);
        emit DuplicateOriginInstructionIgnored(orgA, cid);
        vm.prank(EXEC_A);
        remoteOrigin.approveCommitment(orgA, ADMIN_A, 1, p, RECIPIENT_1, 100);

        // 2. Multiple milestones & duplicate milestone & conflicting amount/beneficiary.
        bytes32 mid1 = remoteOrigin.computeMilestoneId(cid, 1);
        bytes32 mid2 = remoteOrigin.computeMilestoneId(cid, 2);
        assert(mid1 != mid2);

        vm.prank(VERIFIER_A);
        remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p,
            1,
            RECIPIENT_1,
            40
        );
        vm.prank(VERIFIER_A);
        remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p,
            2,
            RECIPIENT_2,
            60
        );

        // Duplicate milestone 1 emits DuplicateOriginInstructionIgnored.
        vm.expectEmit(true, true, false, false);
        emit DuplicateOriginInstructionIgnored(orgA, mid1);
        vm.prank(VERIFIER_A);
        remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p,
            1,
            RECIPIENT_1,
            40
        );

        // Conflicting milestone amount reverts.
        vm.prank(VERIFIER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.ConflictingMilestone.selector,
                cid,
                uint256(1)
            )
        );
        remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p,
            1,
            RECIPIENT_1,
            45
        );

        // Conflicting milestone beneficiary reverts.
        vm.prank(VERIFIER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.ConflictingMilestone.selector,
                cid,
                uint256(1)
            )
        );
        remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p,
            1,
            RECIPIENT_2,
            40
        );

        // 3. Repeated cancellation emits DuplicateOriginInstructionIgnored.
        vm.prank(EXEC_A);
        remoteOrigin.cancelCommitment(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p
        );
        vm.expectEmit(true, true, false, false);
        emit DuplicateOriginInstructionIgnored(orgA, cid);
        vm.prank(EXEC_A);
        remoteOrigin.cancelCommitment(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p
        );

        // 4. Invalid input rejections.
        vm.prank(EXEC_A);
        vm.expectRevert(PactGovernanceOrigin.InvalidProposalRef.selector);
        remoteOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            bytes32(0),
            RECIPIENT_1,
            10
        );

        vm.prank(EXEC_A);
        vm.expectRevert(PactGovernanceOrigin.InvalidAmount.selector);
        remoteOrigin.approveCommitment(orgA, ADMIN_A, 1, p, RECIPIENT_1, 0);

        vm.prank(VERIFIER_A);
        vm.expectRevert(PactGovernanceOrigin.InvalidMilestoneSequence.selector);
        remoteOrigin.authorizeMilestone(
            orgA,
            ADMIN_A,
            1,
            11155111,
            address(remoteOrigin),
            p,
            0,
            RECIPIENT_1,
            10
        );

        // 5. Base registry role revocation, deactivation/reactivation & repeated syncExistingOrg.
        vm.prank(ADMIN_A);
        registry.grantRole(
            orgA,
            EXEC_A,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );
        vm.prank(ADMIN_A);
        registry.revokeRole(
            orgA,
            EXEC_A,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );
        vm.prank(EXEC_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactGovernanceOrigin.UnauthorizedScopeRole.selector,
                orgA,
                ADMIN_A,
                uint64(1),
                EXEC_A,
                uint8(1)
            )
        );
        baseOrigin.approveCommitment(orgA, ADMIN_A, 1, p, RECIPIENT_1, 100);

        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgA, false);
        vm.expectEmit(true, true, false, true);
        emit ExistingOrgSynced(orgA, ADMIN_A, 2, false);
        baseOrigin.syncExistingOrg(orgA);

        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgA, true);
        vm.expectEmit(true, true, false, true);
        emit ExistingOrgSynced(orgA, ADMIN_A, 3, true);
        baseOrigin.syncExistingOrg(orgA);
    }
}
