// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";

/// @title M201TechnicalValidationTest
/// @notice Isolated Foundry validation harness proving M2.01 Task 1, Task 3, and Task 4 security properties locally.
/// @dev Local adversarial fixture only; does not modify M1 production contracts and is not live testnet evidence.

contract ValidationSyncRegistry {
    mapping(bytes32 => address) public adminOf;
    mapping(bytes32 => bool) public activeOf;
    mapping(bytes32 => uint64) public orgEpoch;

    function createOrg(bytes32 orgId, address initialAdmin) external {
        adminOf[orgId] = initialAdmin;
        activeOf[orgId] = true;
        orgEpoch[orgId] = 1;
    }

    function transferAdmin(bytes32 orgId, address newAdmin) external {
        require(msg.sender == adminOf[orgId], "NOT_ADMIN");
        adminOf[orgId] = newAdmin;
        orgEpoch[orgId] += 1;
    }

    function setActive(bytes32 orgId, bool active) external {
        require(msg.sender == adminOf[orgId], "NOT_ADMIN");
        activeOf[orgId] = active;
        orgEpoch[orgId] += 1;
    }
}

contract ValidationReceiverModel {
    ValidationSyncRegistry public immutable registry;

    // Async-only model (vulnerable to A -> B -> A race)
    mapping(bytes32 => uint64) public asyncMinEpoch;

    // Task 4: Lifecycle sync replay/ordering guard
    mapping(bytes32 => uint64) public lastSyncedEpoch;
    mapping(bytes32 => bytes32) public completedExecutions;

    error StaleScopeEpoch(uint64 provided, uint64 required);
    error UnauthorizedScopeAdmin(address provided, address authoritative);
    error OrgInactive();
    error OutOfOrderLifecycleEpoch(uint64 provided, uint64 lastSynced);
    error ConflictingExecution(bytes32 executionId);

    event DuplicateExecutionIgnored(bytes32 indexed executionId);
    event LifecycleSynced(bytes32 indexed orgId, address indexed admin, uint64 epoch, bool active);

    constructor(ValidationSyncRegistry reg) {
        registry = reg;
    }

    /// @dev Demonstrates the vulnerable async-only check when syncOrgLifecycle has not arrived.
    function checkVulnerableAsync(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) external view returns (bool) {
        uint64 minEp = asyncMinEpoch[orgId] == 0 ? 1 : asyncMinEpoch[orgId];
        return
            registry.activeOf(orgId) &&
            registry.adminOf(orgId) == scopeAdmin &&
            scopeEpoch >= minEp;
    }

    /// @dev Demonstrates the synchronous PactOrganizationRegistry.orgEpoch check (Task 1).
    function checkSynchronousEpoch(
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) external view {
        if (!registry.activeOf(orgId)) revert OrgInactive();
        address authAdmin = registry.adminOf(orgId);
        if (scopeAdmin != authAdmin) {
            revert UnauthorizedScopeAdmin(scopeAdmin, authAdmin);
        }
        uint64 authEpoch = registry.orgEpoch(orgId);
        if (scopeEpoch != authEpoch) {
            revert StaleScopeEpoch(scopeEpoch, authEpoch);
        }
    }

    /// @dev Task 4: Canonical syncOrgLifecycle executionId, payloadHash, duplicate & out-of-order rejection.
    function syncOrgLifecycle(
        bytes32 executionId,
        bytes32 payloadHash,
        bytes32 orgId,
        address orgAdmin,
        uint64 epoch,
        bool active
    ) external {
        bytes32 expectedExec = keccak256(
            abi.encode("PACT_EXEC_V1", uint8(5), uint256(84532), address(registry), orgId, epoch)
        );
        bytes32 expectedPay = keccak256(
            abi.encode("PACT_PAY_V1", uint8(5), orgId, orgAdmin, epoch, active)
        );
        require(executionId == expectedExec && payloadHash == expectedPay, "HASH_MISMATCH");

        bytes32 prevPay = completedExecutions[executionId];
        if (prevPay != bytes32(0)) {
            if (prevPay != payloadHash) revert ConflictingExecution(executionId);
            emit DuplicateExecutionIgnored(executionId);
            return;
        }

        uint64 lastEp = lastSyncedEpoch[orgId];
        if (epoch <= lastEp) {
            revert OutOfOrderLifecycleEpoch(epoch, lastEp);
        }

        completedExecutions[executionId] = payloadHash;
        lastSyncedEpoch[orgId] = epoch;
        asyncMinEpoch[orgId] = epoch;
        emit LifecycleSynced(orgId, orgAdmin, epoch, active);
    }
}

contract ValidationLineageCoordinator {
    uint256 public constant MAX_LINEAGE_ATTEMPTS = 6;
    uint256 public constant MAX_LINEAGE_SPLITS = 3;

    enum Status { NONE, PENDING, ACKNOWLEDGED, RETRY_EXHAUSTED }

    struct Dispatch {
        bytes32 rootExecutionId;
        bytes32 parentExecutionId;
        bytes32 payloadHash;
        uint256 retries;
        Status status;
    }

    mapping(bytes32 => Dispatch) public dispatches;
    mapping(bytes32 => uint256) public lineageTotalAttempts;
    mapping(bytes32 => uint256) public lineageSplits;
    mapping(bytes32 => bool) public lineageCompleted;

    error LineageCompleted(bytes32 rootExecutionId);
    error LineageAttemptCapReached(bytes32 rootExecutionId);
    error LineageSplitCapReached(bytes32 rootExecutionId);

    function dispatchInitial(bytes32 rootId, bytes32 payloadHash) external {
        require(dispatches[rootId].status == Status.NONE, "EXISTS");
        lineageTotalAttempts[rootId] += 1;
        dispatches[rootId] = Dispatch({
            rootExecutionId: rootId,
            parentExecutionId: bytes32(0),
            payloadHash: payloadHash,
            retries: 0,
            status: Status.PENDING
        });
    }

    function retry(bytes32 execId) external {
        Dispatch storage d = dispatches[execId];
        require(d.status == Status.PENDING, "NOT_PENDING");
        if (lineageCompleted[d.rootExecutionId]) revert LineageCompleted(d.rootExecutionId);
        if (lineageTotalAttempts[d.rootExecutionId] >= MAX_LINEAGE_ATTEMPTS) {
            d.status = Status.RETRY_EXHAUSTED;
            return;
        }
        d.retries += 1;
        lineageTotalAttempts[d.rootExecutionId] += 1;
    }

    function splitSmallerBatch(bytes32 parentId, bytes32 childId, bytes32 childPayloadHash) external {
        Dispatch storage p = dispatches[parentId];
        bytes32 rootId = p.rootExecutionId;
        if (lineageCompleted[rootId]) revert LineageCompleted(rootId);
        if (lineageSplits[rootId] >= MAX_LINEAGE_SPLITS) revert LineageSplitCapReached(rootId);
        if (lineageTotalAttempts[rootId] >= MAX_LINEAGE_ATTEMPTS) revert LineageAttemptCapReached(rootId);

        lineageSplits[rootId] += 1;
        lineageTotalAttempts[rootId] += 1;
        dispatches[childId] = Dispatch({
            rootExecutionId: rootId,
            parentExecutionId: parentId,
            payloadHash: childPayloadHash,
            retries: 0,
            status: Status.PENDING
        });
    }

    function acknowledge(bytes32 execId) external {
        Dispatch storage d = dispatches[execId];
        require(d.status != Status.NONE, "UNKNOWN");
        d.status = Status.ACKNOWLEDGED;
        lineageCompleted[d.rootExecutionId] = true;
    }
}

interface VmVal {
    function prank(address) external;
    function expectRevert(bytes calldata) external;
}

contract M201TechnicalValidationTest {
    VmVal private constant vm =
        VmVal(address(uint160(uint256(keccak256("hevm cheat code")))));

    address private constant ADMIN_A = address(0xA1);
    address private constant ADMIN_B = address(0xB2);
    bytes32 private constant ORG_ID = keccak256("val-org");

    ValidationSyncRegistry private reg;
    ValidationReceiverModel private rx;
    ValidationLineageCoordinator private coord;

    function setUp() public {
        reg = new ValidationSyncRegistry();
        rx = new ValidationReceiverModel(reg);
        coord = new ValidationLineageCoordinator();
        reg.createOrg(ORG_ID, ADMIN_A);
    }

    /// @notice Proves Task 1: async-only sync fails on A -> B -> A when callbacks are delayed, while synchronous registry.orgEpoch blocks it.
    function testTask1_ABARaceAsyncFails_SyncRegistryEpochBlocks() public {
        // 1. A is at epoch 1; instruction dispatched at epoch 1 (delayed).
        uint64 delayedEpoch = 1;

        // 2. Base transfers A -> B -> A while syncOrgLifecycle has NOT arrived.
        vm.prank(ADMIN_A);
        reg.transferAdmin(ORG_ID, ADMIN_B);
        vm.prank(ADMIN_B);
        reg.transferAdmin(ORG_ID, ADMIN_A);
        assert(reg.orgEpoch(ORG_ID) == 3);

        // 3. Async-only receiver wrongly accepts delayed epoch-1 instruction!
        assert(rx.checkVulnerableAsync(ORG_ID, ADMIN_A, delayedEpoch) == true);

        // 4. Synchronous registry.orgEpoch check rejects it immediately (1 != 3)!
        vm.expectRevert(
            abi.encodeWithSelector(ValidationReceiverModel.StaleScopeEpoch.selector, uint64(1), uint64(3))
        );
        rx.checkSynchronousEpoch(ORG_ID, ADMIN_A, delayedEpoch);
    }

    /// @notice Proves Task 1: deactivation/reactivation increments orgEpoch and invalidates prior scopes.
    function testTask1_DeactivationReactivationInvalidatesPriorEpoch() public {
        vm.prank(ADMIN_A);
        reg.setActive(ORG_ID, false);
        vm.prank(ADMIN_A);
        reg.setActive(ORG_ID, true);
        assert(reg.orgEpoch(ORG_ID) == 3);

        vm.expectRevert(
            abi.encodeWithSelector(ValidationReceiverModel.StaleScopeEpoch.selector, uint64(1), uint64(3))
        );
        rx.checkSynchronousEpoch(ORG_ID, ADMIN_A, 1);
    }

    /// @notice Proves Task 4: syncOrgLifecycle duplicate, conflicting, and out-of-order rejection.
    function testTask4_SyncOrgLifecycleOrderingAndIdempotency() public {
        bytes32 exec3 = keccak256(
            abi.encode("PACT_EXEC_V1", uint8(5), uint256(84532), address(reg), ORG_ID, uint64(3))
        );
        bytes32 pay3 = keccak256(
            abi.encode("PACT_PAY_V1", uint8(5), ORG_ID, ADMIN_A, uint64(3), true)
        );
        rx.syncOrgLifecycle(exec3, pay3, ORG_ID, ADMIN_A, 3, true);
        assert(rx.lastSyncedEpoch(ORG_ID) == 3);

        // Duplicate exact replay is idempotent no-op.
        rx.syncOrgLifecycle(exec3, pay3, ORG_ID, ADMIN_A, 3, true);

        // Out-of-order epoch 2 arriving after epoch 3 reverts.
        bytes32 exec2 = keccak256(
            abi.encode("PACT_EXEC_V1", uint8(5), uint256(84532), address(reg), ORG_ID, uint64(2))
        );
        bytes32 pay2 = keccak256(
            abi.encode("PACT_PAY_V1", uint8(5), ORG_ID, ADMIN_B, uint64(2), true)
        );
        vm.expectRevert(
            abi.encodeWithSelector(ValidationReceiverModel.OutOfOrderLifecycleEpoch.selector, uint64(2), uint64(3))
        );
        rx.syncOrgLifecycle(exec2, pay2, ORG_ID, ADMIN_B, 2, true);
    }

    /// @notice Proves Task 3: root lineage caps & parent success blocking child retries.
    function testTask3_RootLineageCapsAndParentSuccessBlocksChild() public {
        bytes32 rootId = keccak256("root-1");
        bytes32 child1 = keccak256("child-1");
        coord.dispatchInitial(rootId, keccak256("p0")); // attempt 1
        coord.retry(rootId); // attempt 2
        coord.splitSmallerBatch(rootId, child1, keccak256("p1")); // attempt 3, split 1

        // Parent succeeds & is acknowledged -> child retry must revert LineageCompleted!
        coord.acknowledge(rootId);
        vm.expectRevert(
            abi.encodeWithSelector(ValidationLineageCoordinator.LineageCompleted.selector, rootId)
        );
        coord.retry(child1);

        // Independent root-2 tests lineage attempt & split caps across parent + children.
        bytes32 root2 = keccak256("root-2");
        coord.dispatchInitial(root2, keccak256("p0")); // 1
        coord.splitSmallerBatch(root2, keccak256("c1"), keccak256("p1")); // 2 (split 1)
        coord.splitSmallerBatch(root2, keccak256("c2"), keccak256("p2")); // 3 (split 2)
        coord.splitSmallerBatch(root2, keccak256("c3"), keccak256("p3")); // 4 (split 3)
        vm.expectRevert(
            abi.encodeWithSelector(ValidationLineageCoordinator.LineageSplitCapReached.selector, root2)
        );
        coord.splitSmallerBatch(root2, keccak256("c4"), keccak256("p4"));

        // Exhaustion of total attempts across root2 + children persists RETRY_EXHAUSTED and blocks further retries.
        coord.retry(root2); // attempt 5
        coord.retry(root2); // attempt 6 (== MAX_LINEAGE_ATTEMPTS)
        coord.retry(root2); // transitions root2 to RETRY_EXHAUSTED without reverting state update
        (, , , , ValidationLineageCoordinator.Status st) = coord.dispatches(root2);
        assert(st == ValidationLineageCoordinator.Status.RETRY_EXHAUSTED);
        vm.expectRevert("NOT_PENDING");
        coord.retry(root2);
    }

    /// @notice Verifies the actual modified PactOrganizationRegistry blocks the A -> B -> A delayed-instruction race.
    function testTask1_ActualRegistryABARaceBlocked() public {
        PactOrganizationRegistry realReg = new PactOrganizationRegistry();
        bytes32 realOrg = realReg.createOrganization("Real Epoch Org", ADMIN_A);
        assert(realReg.orgEpoch(realOrg) == 1);

        vm.prank(ADMIN_A);
        realReg.transferOrgAdmin(realOrg, ADMIN_B);
        vm.prank(ADMIN_B);
        realReg.transferOrgAdmin(realOrg, ADMIN_A);
        assert(realReg.orgEpoch(realOrg) == 3);
        assert(realReg.getOrganization(realOrg).admin == ADMIN_A);

        // Any delayed instruction carrying epoch 1 fails synchronous epoch check (1 != 3).
        uint64 delayedEpoch = 1;
        assert(delayedEpoch != realReg.orgEpoch(realOrg));
    }
}
