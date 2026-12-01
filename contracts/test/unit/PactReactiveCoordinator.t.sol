// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";
import {
    IPactOrganizationRegistry
} from "../../src/interfaces/IPactOrganizationRegistry.sol";
import {
    IReactiveOmniSystem,
    IReactiveOmniReceiver
} from "../../src/interfaces/IReactiveOmni.sol";
import {
    PactGovernanceOrigin
} from "../../src/origin/PactGovernanceOrigin.sol";
import {
    PactReactiveCoordinator
} from "../../src/reactive/PactReactiveCoordinator.sol";
import {PactDestinationReceiver} from "../../src/destination/PactDestinationReceiver.sol";
import {PactTreasury} from "../../src/core/PactTreasury.sol";
import {TestUSDCFixture} from "../fixtures/TestUSDCFixture.sol";

interface VmCoord {
    struct Log {
        bytes32[] topics;
        bytes data;
        address emitter;
    }

    function recordLogs() external;
    function getRecordedLogs() external returns (Log[] memory);

    function prank(address) external;
    function deal(address, uint256) external;
    function etch(address, bytes calldata) external;
    function chainId(uint256) external;
    function warp(uint256) external;
    function expectRevert(bytes calldata) external;
    function expectRevert() external;
    function expectRevert(bytes4) external;
}

/// @dev Local mock of Reactive Omni SYSTEM (0x8888...8888) for local Foundry unit/integration verification only.
contract MockReactiveOmniSystem is IReactiveOmniSystem {
    struct Sub {
        uint256 chainId;
        address emitter;
        uint256 topic0;
        uint256 topic1;
        bool active;
    }

    Sub[] public subscriptions;
    CallbackConfig[] public callbacks;
    mapping(address => uint256) public debts;

    function subscribe(
        uint256 chainId,
        address emitter,
        uint256 topic0,
        uint256 topic1,
        uint256,
        uint256
    ) external override {
        subscriptions.push(Sub(chainId, emitter, topic0, topic1, true));
    }

    function unsubscribe(
        uint256 chainId,
        address emitter,
        uint256 topic0,
        uint256 topic1,
        uint256,
        uint256
    ) external override {
        subscriptions.push(Sub(chainId, emitter, topic0, topic1, false));
    }

    function requestCallbackV_1_0(
        CallbackConfig calldata config
    ) external override {
        callbacks.push(config);
    }

    function debt(address account) external view override returns (uint256) {
        return debts[account];
    }

    function setDebt(address account, uint256 amount) external {
        debts[account] = amount;
    }

    receive() external payable {
        if (debts[msg.sender] >= msg.value) {
            debts[msg.sender] -= msg.value;
        } else {
            debts[msg.sender] = 0;
        }
    }

    function callbackCount() external view returns (uint256) {
        return callbacks.length;
    }

    function lastCallback() external view returns (CallbackConfig memory) {
        return callbacks[callbacks.length - 1];
    }

    function subscriptionCount() external view returns (uint256) {
        return subscriptions.length;
    }
}

contract PactReactiveCoordinatorTest {
    VmCoord private constant vm =
        VmCoord(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    address private constant SYSTEM =
        0x8888888888888888888888888888888888888888;

    address private constant COORD_ADMIN = address(0xC001);
    address private constant ADMIN_A = address(0xA001);
    address private constant ADMIN_B = address(0xB001);
    address private constant EXEC_A = address(0xA002);
    address private constant VERIFIER_A = address(0xA003);
    address private constant EXEC_B = address(0xB002);
    address private constant RECIPIENT = address(0x1111);
    address private constant DESTINATION = address(0xD001);
    address private constant TREASURY = address(0x7777);

    MockReactiveOmniSystem private sys;
    PactOrganizationRegistry private registry;
    PactGovernanceOrigin private baseOrigin;
    PactGovernanceOrigin private ethOrigin;
    PactGovernanceOrigin private uniOrigin;
    PactReactiveCoordinator private coord;

    bytes32 private orgA;
    bytes32 private orgB;

    function setUp() public {
        MockReactiveOmniSystem sysImpl = new MockReactiveOmniSystem();
        vm.etch(SYSTEM, address(sysImpl).code);
        sys = MockReactiveOmniSystem(payable(SYSTEM));

        vm.chainId(84532);
        registry = new PactOrganizationRegistry();
        baseOrigin = new PactGovernanceOrigin(address(registry));
        vm.chainId(11155111);
        ethOrigin = new PactGovernanceOrigin(address(0));
        vm.chainId(1301);
        uniOrigin = new PactGovernanceOrigin(address(0));

        vm.chainId(5318007);
        coord = new PactReactiveCoordinator{value: 1 ether}(
            address(registry),
            TREASURY,
            address(baseOrigin),
            COORD_ADMIN
        );
        vm.prank(COORD_ADMIN);
        coord.configureDestination(DESTINATION);
        // Legacy unit fixtures use blockNumber=1. Explicitly activate the
        // coordinator; production replacements must use verified heights.
        vm.prank(COORD_ADMIN);
        coord.lockMigrationCutoffs(1, 1, 1);

        // Create orgA and orgB on Base Sepolia (84532) and sync to Coordinator.
        vm.chainId(84532);
        orgA = registry.createOrganization("Org A", ADMIN_A);
        orgB = registry.createOrganization("Org B", ADMIN_B);

        _syncOrgCreated(orgA, ADMIN_A);
        _syncOrgCreated(orgB, ADMIN_B);
        _syncOriginConfigured(orgA, 11155111, address(ethOrigin), true);
        _syncOriginConfigured(orgA, 1301, address(uniOrigin), true);
        _syncOriginConfigured(orgA, 84532, address(baseOrigin), true);
        _syncOriginConfigured(orgB, 11155111, address(ethOrigin), true);
    }

    function _log(
        uint256 chainId,
        address emitter,
        uint256 topic0,
        uint256 topic1,
        uint256 topic2,
        uint256 topic3,
        bytes memory data,
        uint256 txHash,
        uint256 logIndex
    ) internal pure returns (IReactiveOmniReceiver.LogRecord memory) {
        return
            IReactiveOmniReceiver.LogRecord({
                chainId: chainId,
                contractAddress: emitter,
                topic0: topic0,
                topic1: topic1,
                topic2: topic2,
                topic3: topic3,
                data: data,
                blockNumber: 1,
                opCode: 0,
                blockHash: 1,
                txHash: txHash,
                logIndex: logIndex
            });
    }

    function _syncOrgCreated(bytes32 orgId, address admin) internal {
        _syncLifecycle(orgId, admin, 1, true);
    }

    function _syncLifecycle(
        bytes32 orgId,
        address admin,
        uint64 epoch,
        bool active
    ) internal {
        _deliverLifecycle(
            address(registry),
            "OrgLifecycleSnapshot(bytes32,address,uint64,bool)",
            orgId,
            admin,
            epoch,
            active
        );
    }

    function _deliverLifecycle(
        address emitter,
        string memory signature,
        bytes32 orgId,
        address admin,
        uint64 epoch,
        bool active
    ) internal {
        vm.prank(SYSTEM);
        coord.react(
            _log(
                84532,
                emitter,
                uint256(keccak256(bytes(signature))),
                uint256(orgId),
                uint256(uint160(admin)),
                0,
                abi.encode(epoch, active),
                uint256(epoch),
                0
            )
        );
    }

    function _assertLifecycle(
        bytes32 orgId,
        address admin,
        uint64 epoch,
        bool active
    ) internal view {
        assert(coord.orgAdmins(orgId) == admin);
        assert(coord.orgEpochs(orgId) == epoch);
        assert(coord.orgActive(orgId) == active);
    }

    function _relayRecordedSnapshot(
        bytes32 orgId,
        address admin,
        uint64 epoch,
        bool active
    ) internal {
        VmCoord.Log[] memory logs = vm.getRecordedLogs();

        bytes32 signature = keccak256(
            "OrgLifecycleSnapshot(bytes32,address,uint64,bool)"
        );

        uint256 matches;

        for (uint256 i; i < logs.length; ++i) {
            if (
                logs[i].emitter != address(registry) ||
                logs[i].topics.length == 0 ||
                logs[i].topics[0] != signature
            ) {
                continue;
            }

            assert(logs[i].topics.length == 3);
            assert(logs[i].topics[1] == orgId);
            assert(
                logs[i].topics[2] ==
                bytes32(uint256(uint160(admin)))
            );
            assert(
                keccak256(logs[i].data) ==
                keccak256(abi.encode(epoch, active))
            );

            ++matches;

            vm.prank(SYSTEM);
            coord.react(
                _log(
                    84532,
                    logs[i].emitter,
                    uint256(logs[i].topics[0]),
                    uint256(logs[i].topics[1]),
                    uint256(logs[i].topics[2]),
                    0,
                    logs[i].data,
                    uint256(epoch),
                    i
                )
            );
        }

        assert(matches == 1);
        _assertLifecycle(orgId, admin, epoch, active);
    }

    function _syncOriginConfigured(
        bytes32 orgId,
        uint256 chainId,
        address emitter,
        bool active
    ) internal {
        vm.prank(SYSTEM);
        coord.react(
            _log(
                84532,
                address(registry),
                uint256(
                    keccak256("OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)")
                ),
                uint256(orgId),
                chainId,
                uint256(uint160(emitter)),
                abi.encode(active, uint64(1)),
                2,
                0
            )
        );
    }

    function _authorizeRemoteScope(
        uint256 chainId,
        address emitter,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) internal {
        vm.prank(SYSTEM);
        coord.react(
            _log(
                84532,
                address(registry),
                uint256(keccak256("RemoteScopeAuthorized(bytes32,uint256,address,address,uint64,uint64)")),
                uint256(orgId),
                chainId,
                uint256(uint160(emitter)),
                abi.encode(scopeAdmin, scopeEpoch, uint64(1)),
                4,
                0
            )
        );
    }

    function _authorizeRemoteScopeAtGeneration(uint256 chainId, address emitter, bytes32 orgId, address scopeAdmin, uint64 scopeEpoch, uint64 generation) internal {
        vm.prank(SYSTEM);
        coord.react(_log(84532, address(registry), uint256(keccak256("RemoteScopeAuthorized(bytes32,uint256,address,address,uint64,uint64)")), uint256(orgId), chainId, uint256(uint160(emitter)), abi.encode(scopeAdmin, scopeEpoch, generation), 45, 0));
    }

    function _ackRemoteScopeAtGeneration(uint256 chainId, address emitter, bytes32 orgId, address scopeAdmin, uint64 scopeEpoch, uint64 generation) internal {
        vm.prank(SYSTEM);
        coord.react(_log(chainId, emitter, uint256(keccak256("RemoteScopeActivated(bytes32,address,uint64,uint64)")), uint256(orgId), uint256(uint160(scopeAdmin)), uint256(scopeEpoch), abi.encode(generation), 46, 0));
    }

    function _activateRemoteScope(
        uint256 chainId,
        address emitter,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) internal {
        _authorizeRemoteScope(chainId, emitter, orgId, scopeAdmin, scopeEpoch);
        vm.prank(SYSTEM);
        coord.react(
            _log(
                chainId,
                emitter,
                uint256(
                    keccak256("RemoteScopeActivated(bytes32,address,uint64,uint64)")
                ),
                uint256(orgId),
                uint256(uint160(scopeAdmin)),
                uint256(scopeEpoch),
                abi.encode(uint64(1)),
                3,
                0
            )
        );
    }

    function testMultiOrgAllOriginsApprovalSettleCancelAndEncoding() public {
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        _activateRemoteScope(1301, address(uniOrigin), orgA, ADMIN_A, 1);
        _activateRemoteScope(11155111, address(ethOrigin), orgB, ADMIN_B, 1);

        // Execute real PactGovernanceOrigin on Ethereum Sepolia (11155111) for orgA.
        vm.chainId(11155111);
        ethOrigin.configureRemoteCallback(address(this), address(coord));
        ethOrigin.activateAuthorizedScope(address(coord), orgA, ADMIN_A, 1, 1);
        vm.prank(ADMIN_A);
        ethOrigin.setScopeRole(orgA, 1, EXEC_A, 1, true);
        bytes32 prop = keccak256("m203-p1");
        vm.prank(EXEC_A);
        bytes32 cid = ethOrigin.approveCommitment(
            orgA,
            ADMIN_A,
            1,
            prop,
            RECIPIENT,
            25_000_000
        );

        // Feed corresponding LogRecord to Coordinator.
        vm.prank(SYSTEM);
        coord.react(
            _log(
                11155111,
                address(ethOrigin),
                uint256(
                    keccak256(
                        "OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)"
                    )
                ),
                uint256(orgA),
                uint256(prop),
                uint256(uint160(ADMIN_A)),
                abi.encode(uint64(1), uint64(1), RECIPIENT, uint256(25_000_000), EXEC_A),
                10,
                0
            )
        );
        assert(coord.dispatchCount() == 1);
        IReactiveOmniSystem.CallbackConfig memory cb1 = sys.lastCallback();
        assert(cb1.chainId == 84532 && cb1.recipient == DESTINATION);
        assert(cb1.gasLimit == coord.governanceGasLimit());
        assert(cb1.gasLimit == 1_200_000);
        assert(bytes4(cb1.payload) == bytes4(keccak256("executeApprove(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,bytes32,address,uint256)")));

        // Settle from Unichain Sepolia (1301) referencing Ethereum Sepolia commitment.
        vm.prank(SYSTEM);
        coord.react(
            _log(
                1301,
                address(uniOrigin),
                uint256(
                    keccak256(
                        "OriginMilestoneAuthorized(bytes32,bytes32,address,uint64,uint64,uint256,address,uint256,address)"
                    )
                ),
                uint256(orgA),
                uint256(cid),
                uint256(uint160(ADMIN_A)),
                abi.encode(
                    uint64(1),
                    uint64(1),
                    uint256(1),
                    RECIPIENT,
                    uint256(10_000_000),
                    VERIFIER_A
                ),
                11,
                0
            )
        );
        assert(coord.dispatchCount() == 2);
        assert(bytes4(sys.lastCallback().payload) == bytes4(keccak256("executeSettle(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,uint256,uint256,address)")));

        // Cancel from Base Sepolia (84532).
        vm.prank(SYSTEM);
        coord.react(
            _log(
                84532,
                address(baseOrigin),
                uint256(
                    keccak256(
                        "OriginCommitmentCancelled(bytes32,bytes32,address,uint64,uint64,uint256,address,bytes32,address)"
                    )
                ),
                uint256(orgA),
                uint256(cid),
                uint256(uint160(ADMIN_A)),
                abi.encode(
                    uint64(1),
                    uint64(1),
                    uint256(11155111),
                    address(ethOrigin),
                    prop,
                    EXEC_A
                ),
                12,
                0
            )
        );
        assert(coord.dispatchCount() == 3);
        assert(bytes4(sys.lastCallback().payload) == bytes4(keccak256("executeCancel(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,bytes32,uint256,address)")));
    }

    function testExistingOrgOnboardingAndDelayedReorderedLifecycle() public {
        // Create orgPre without emitting OrganizationCreated to Coordinator yet.
        vm.chainId(84532);
        bytes32 orgPre = registry.createOrganization("Pre Org", ADMIN_A);
        _syncOriginConfigured(orgPre, 11155111, address(ethOrigin), true);

        // 1. Out-of-order: OrgScopeInitialized arrives BEFORE ExistingOrgSynced!
        _activateRemoteScope(11155111, address(ethOrigin), orgPre, ADMIN_A, 1);
        bytes32 key1 = coord.computeRemoteScopeInstanceKey(
            11155111,
            address(ethOrigin),
            orgPre,
            ADMIN_A,
            1,
            1
        );
        // The registry has not arrived: no remote callback can be requested.
        assert(coord.remoteAuthorizationDispatchCount() == 0);
        assert(coord.scopeStatuses(key1) == PactReactiveCoordinator.ScopeStatus.UNSEEN);

        // 2. ExistingOrgSynced arrives from baseOrigin -> promotes pending scope to ACTIVATED!
        vm.prank(SYSTEM);
        coord.react(
            _log(
                84532,
                address(baseOrigin),
                uint256(
                    keccak256("ExistingOrgSynced(bytes32,address,uint64,bool)")
                ),
                uint256(orgPre),
                uint256(uint160(ADMIN_A)),
                0,
                abi.encode(uint64(1), true),
                20,
                0
            )
        );
        // A delayed lifecycle snapshot does not retroactively dispatch.
        // Explicit delivery now sees authoritative matching registry state.
        coord.deliverRemoteAuthorization(key1);
        assert(coord.remoteAuthorizationDispatchCount() == 1);
        _ackRemoteScopeAtGeneration(11155111, address(ethOrigin), orgPre, ADMIN_A, 1, 1);
        assert(coord.scopeStatuses(key1) == PactReactiveCoordinator.ScopeStatus.ACTIVATED);
    }

    function testAdminABATransferRejectsPrematureAndStaleAndAllowsReauth()
        public
    {
        // A initializes epoch 1, and also attempts to pre-initialize future epoch 3 while still at epoch 1.
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 3);
        bytes32 prematureKey3 = coord.computeRemoteScopeInstanceKey(
            11155111,
            address(ethOrigin),
            orgA,
            ADMIN_A,
            3,
            1
        );
        // A known future epoch must not be cached for later delivery.
        (,,,,,, bool prematureExists,,) = coord.remoteAuthorizations(prematureKey3);
        assert(!prematureExists);
        assert(coord.scopeStatuses(prematureKey3) == PactReactiveCoordinator.ScopeStatus.UNSEEN);

        // Actual Base registry transfer A -> B.
        vm.chainId(84532);
        vm.recordLogs();
        vm.prank(ADMIN_A);
        registry.transferOrgAdmin(orgA, ADMIN_B);
        _relayRecordedSnapshot(orgA, ADMIN_B, 2, true);

        // The early epoch-3 acknowledgment was ignored, not activated.
        assert(coord.scopeStatuses(prematureKey3) != PactReactiveCoordinator.ScopeStatus.ACTIVATED);

        // Actual Base registry transfer B -> A.
        vm.recordLogs();
        vm.prank(ADMIN_B);
        registry.transferOrgAdmin(orgA, ADMIN_A);
        _relayRecordedSnapshot(orgA, ADMIN_A, 3, true);

        bytes32 prop = keccak256("aba-prop");
        vm.prank(SYSTEM);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactReactiveCoordinator.ScopeEpochMismatch.selector,
                uint64(3),
                uint64(1)
            )
        );
        coord.react(
            _log(
                11155111,
                address(ethOrigin),
                uint256(
                    keccak256(
                        "OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)"
                    )
                ),
                uint256(orgA),
                uint256(prop),
                uint256(uint160(ADMIN_A)),
                abi.encode(uint64(1), uint64(1), RECIPIENT, uint256(100), EXEC_A),
                23,
                0
            )
        );

        // Delivering the rejected early key must do nothing even after
        // the registry reaches epoch 3. A fresh authenticated event is required.
        uint256 priorAuthDispatches = coord.remoteAuthorizationDispatchCount();
        coord.deliverRemoteAuthorization(prematureKey3);
        assert(coord.remoteAuthorizationDispatchCount() == priorAuthDispatches);
        (,,,,,, bool stillAbsent,,) = coord.remoteAuthorizations(prematureKey3);
        assert(!stillAbsent);

        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 3);
        assert(coord.scopeStatuses(prematureKey3) == PactReactiveCoordinator.ScopeStatus.ACTIVATED);
        vm.prank(SYSTEM);
        coord.react(
            _log(
                11155111,
                address(ethOrigin),
                uint256(
                    keccak256(
                        "OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)"
                    )
                ),
                uint256(orgA),
                uint256(prop),
                uint256(uint160(ADMIN_A)),
                abi.encode(uint64(3), uint64(1), RECIPIENT, uint256(100), EXEC_A),
                24,
                0
            )
        );
        assert(coord.dispatchCount() == 1);
    }

    function testFutureEpochAuthorizationCannotBeReplayedAfterTransfer() public {
        // A future epoch event is rejected while the registry is at epoch 1.
        bytes32 key = coord.computeRemoteScopeInstanceKey(
            11155111, address(ethOrigin), orgA, ADMIN_A, 3, 1
        );
        _authorizeRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 3);
        (,,,,,, bool existsBefore,,) = coord.remoteAuthorizations(key);
        assert(!existsBefore);
        assert(coord.remoteAuthorizationDispatchCount() == 0);

        // A -> B -> A advances the authoritative registry to epoch 3.
        _syncLifecycle(orgA, ADMIN_B, 2, true);
        _syncLifecycle(orgA, ADMIN_A, 3, true);
        coord.deliverRemoteAuthorization(key);
        (,,,,,, bool existsAfter,,) = coord.remoteAuthorizations(key);
        assert(!existsAfter);
        assert(coord.remoteAuthorizationDispatchCount() == 0);

        // Only a new authenticated authorization event can dispatch.
        _authorizeRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 3);
        (,,,,,, bool existsFresh, bool requestedFresh,) = coord.remoteAuthorizations(key);
        assert(existsFresh);
        assert(requestedFresh);
        assert(coord.remoteAuthorizationDispatchCount() == 1);
        _ackRemoteScopeAtGeneration(11155111, address(ethOrigin), orgA, ADMIN_A, 3, 1);
        assert(coord.scopeStatuses(key) == PactReactiveCoordinator.ScopeStatus.ACTIVATED);
    }

    function testOldEpochAuthorizationReplayCannotReactivateAfterAdminTransfer() public {
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        bytes32 oldKey = coord.computeRemoteScopeInstanceKey(
            11155111, address(ethOrigin), orgA, ADMIN_A, 1, 1
        );
        assert(coord.scopeStatuses(oldKey) == PactReactiveCoordinator.ScopeStatus.ACTIVATED);
        uint256 dispatchesBefore = coord.remoteAuthorizationDispatchCount();

        _syncLifecycle(orgA, ADMIN_B, 2, true);
        _authorizeRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        _ackRemoteScopeAtGeneration(11155111, address(ethOrigin), orgA, ADMIN_A, 1, 1);
        coord.deliverRemoteAuthorization(oldKey);
        assert(coord.remoteAuthorizationDispatchCount() == dispatchesBefore);
        assert(coord.orgAdmins(orgA) == ADMIN_B);
        assert(coord.orgEpochs(orgA) == 2);
    }

    function testRemoteAuthorizationRetryEnforcesAuthorityCooldownAndAck() public {
        _authorizeRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        bytes32 key = coord.computeRemoteScopeInstanceKey(
            11155111, address(ethOrigin), orgA, ADMIN_A, 1, 1
        );
        assert(coord.remoteAuthorizationDispatchCount() == 1);
        assert(coord.remoteAuthorizationAttempts(key) == 1);

        vm.prank(ADMIN_B);
        vm.expectRevert(PactReactiveCoordinator.AuthorizationRetryUnauthorized.selector);
        coord.retryRemoteAuthorization(key);

        vm.prank(ADMIN_A);
        vm.expectRevert(PactReactiveCoordinator.AuthorizationRetryTooEarly.selector);
        coord.retryRemoteAuthorization(key);

        vm.warp(block.timestamp + coord.AUTHORIZATION_RETRY_DELAY());
        vm.prank(ADMIN_A);
        coord.retryRemoteAuthorization(key);
        assert(coord.remoteAuthorizationDispatchCount() == 2);
        assert(coord.remoteAuthorizationAttempts(key) == 2);

        _ackRemoteScopeAtGeneration(11155111, address(ethOrigin), orgA, ADMIN_A, 1, 1);
        vm.prank(ADMIN_A);
        vm.expectRevert(PactReactiveCoordinator.AuthorizationNotRecoverable.selector);
        coord.retryRemoteAuthorization(key);
        assert(coord.remoteAuthorizationDispatchCount() == 2);
    }

    function testRemoteAuthorizationRetryBlockedAfterRevocation() public {
        _authorizeRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        bytes32 key = coord.computeRemoteScopeInstanceKey(
            11155111, address(ethOrigin), orgA, ADMIN_A, 1, 1
        );
        _syncLifecycle(orgA, ADMIN_B, 2, true);
        vm.warp(block.timestamp + coord.AUTHORIZATION_RETRY_DELAY());

        vm.prank(COORD_ADMIN);
        vm.expectRevert(PactReactiveCoordinator.AuthorizationNotRecoverable.selector);
        coord.retryRemoteAuthorization(key);
        assert(coord.remoteAuthorizationDispatchCount() == 1);
    }

    function testCallbackAckRejectsUntrustedChainAndEmitter() public {
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        bytes32 proposalRef = keccak256("ack-source-proposal");
        vm.prank(SYSTEM);
        coord.react(_log(
            11155111, address(ethOrigin),
            uint256(keccak256("OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)")),
            uint256(orgA), uint256(proposalRef), uint256(uint160(ADMIN_A)),
            abi.encode(uint64(1), uint64(1), RECIPIENT, uint256(100), EXEC_A),
            81, 0
        ));
        bytes32 commitmentId = keccak256(abi.encode(
            uint256(11155111), address(ethOrigin), orgA, proposalRef
        ));
        bytes32 executionId = keccak256(abi.encode(
            "PACT_EXEC_V2", uint8(1), uint256(11155111),
            address(ethOrigin), orgA, uint64(1), uint64(1), commitmentId
        ));
        bytes32 payloadHash = coord.getDispatch(executionId).payloadHash;
        uint256 ackTopic = uint256(keccak256(
            "CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)"
        ));

        vm.prank(SYSTEM);
        vm.expectRevert();
        coord.react(_log(
            11155111, DESTINATION, ackTopic, uint256(executionId),
            uint256(payloadHash), 0, abi.encode(uint8(1), uint8(2)), 82, 0
        ));
        assert(!coord.lineageCompleted(executionId));

        vm.prank(SYSTEM);
        vm.expectRevert();
        coord.react(_log(
            84532, address(0xBAD), ackTopic, uint256(executionId),
            uint256(payloadHash), 0, abi.encode(uint8(1), uint8(2)), 83, 0
        ));
        assert(!coord.lineageCompleted(executionId));
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.PENDING);

        _deliverCallbackAck(executionId, payloadHash, 1, 2);
        assert(coord.lineageCompleted(executionId));
    }

    function testCallbackAckUnrecognizedResultCannotCompleteFinancialLineage() public {
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        bytes32 proposalRef = keccak256("unknown-result-proposal");
        vm.prank(SYSTEM);
        coord.react(_log(
            11155111, address(ethOrigin),
            uint256(keccak256("OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)")),
            uint256(orgA), uint256(proposalRef), uint256(uint160(ADMIN_A)),
            abi.encode(uint64(1), uint64(1), RECIPIENT, uint256(100), EXEC_A),
            91, 0
        ));
        bytes32 commitmentId = keccak256(abi.encode(
            uint256(11155111), address(ethOrigin), orgA, proposalRef
        ));
        bytes32 executionId = keccak256(abi.encode(
            "PACT_EXEC_V2", uint8(1), uint256(11155111),
            address(ethOrigin), orgA, uint64(1), uint64(1), commitmentId
        ));
        bytes32 payloadHash = coord.getDispatch(executionId).payloadHash;
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.PENDING);

        // Undefined results must never become financial success. The receiver
        // result-code ABI is not yet finalized; this test deliberately fails
        // against the existing permissive coordinator implementation.
        _deliverCallbackAck(executionId, payloadHash, 1, 255);
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.PENDING);
        assert(!coord.lineageCompleted(executionId));
    }

    function testCallbackAckUnknownAndConflictingCannotCompleteLineage() public {
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        bytes32 proposalRef = keccak256("ack-identity-proposal");
        vm.prank(SYSTEM);
        coord.react(_log(
            11155111,
            address(ethOrigin),
            uint256(keccak256("OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)")),
            uint256(orgA),
            uint256(proposalRef),
            uint256(uint160(ADMIN_A)),
            abi.encode(uint64(1), uint64(1), RECIPIENT, uint256(100), EXEC_A),
            71,
            0
        ));

        bytes32 commitmentId = keccak256(
            abi.encode(uint256(11155111), address(ethOrigin), orgA, proposalRef)
        );
        bytes32 executionId = keccak256(abi.encode(
            "PACT_EXEC_V2", uint8(1), uint256(11155111),
            address(ethOrigin), orgA, uint64(1), uint64(1), commitmentId
        ));
        bytes32 payloadHash = coord.getDispatch(executionId).payloadHash;
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.PENDING);

        _deliverCallbackAck(keccak256("unknown-execution"), payloadHash, 1, 2);
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.PENDING);
        assert(!coord.lineageCompleted(executionId));

        _deliverCallbackAck(executionId, keccak256("wrong-payload"), 1, 2);
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.PENDING);
        assert(!coord.lineageCompleted(executionId));

        _deliverCallbackAck(executionId, payloadHash, 2, 2);
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.PENDING);
        assert(!coord.lineageCompleted(executionId));

        // Result code 2 is used in existing tests; its meaning remains an M2.04 receiver contract gate.
        _deliverCallbackAck(executionId, payloadHash, 1, 2);
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.ACKNOWLEDGED);
        assert(coord.lineageCompleted(executionId));
        _deliverCallbackAck(executionId, payloadHash, 1, 2);
        assert(coord.dispatchCount() == 1);
    }

    function _deliverCallbackAck(
        bytes32 executionId,
        bytes32 payloadHash,
        uint8 actionType,
        uint8 resultCode
    ) internal {
        vm.prank(SYSTEM);
        coord.react(_log(
            84532,
            DESTINATION,
            uint256(keccak256("CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)")),
            uint256(executionId),
            uint256(payloadHash),
            0,
            abi.encode(actionType, resultCode),
            72,
            0
        ));
    }

    function testOriginRevocationReplacementDuplicateAckAndFunding() public {
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);

        // Revoke ethOrigin for orgA -> approval from ethOrigin reverts UnauthorizedOrigin.
        // Revocation is a new authoritative configuration generation (2).
        vm.prank(SYSTEM);
        coord.react(_log(84532, address(registry), uint256(keccak256("OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)")), uint256(orgA), 11155111, uint256(uint160(address(ethOrigin))), abi.encode(false, uint64(2)), 29, 0));
        bytes32 prop = keccak256("rev-prop");
        vm.prank(SYSTEM);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactReactiveCoordinator.UnauthorizedOrigin.selector,
                orgA,
                uint256(11155111),
                address(ethOrigin)
            )
        );
        coord.react(
            _log(
                11155111,
                address(ethOrigin),
                uint256(
                    keccak256(
                        "OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)"
                    )
                ),
                uint256(orgA),
                uint256(prop),
                uint256(uint160(ADMIN_A)),
                abi.encode(uint64(1), uint64(1), RECIPIENT, uint256(100), EXEC_A),
                30,
                0
            )
        );

        // Replace with new origin address(0xE222) and activate scope -> succeeds.
        address ethOrigin2 = address(0xE222);
        // Replacement advances the origin authority generation to 3.
        vm.prank(SYSTEM);
        coord.react(_log(84532, address(registry), uint256(keccak256("OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)")), uint256(orgA), 11155111, uint256(uint160(ethOrigin2)), abi.encode(true, uint64(3)), 30, 0));
        // The replacement is generation 3; its activation must use that generation.
        _authorizeRemoteScopeAtGeneration(11155111, ethOrigin2, orgA, ADMIN_A, 1, 3);
        _ackRemoteScopeAtGeneration(11155111, ethOrigin2, orgA, ADMIN_A, 1, 3);

        IReactiveOmniReceiver.LogRecord memory rec = _log(
            11155111,
            ethOrigin2,
            uint256(
                keccak256(
                    "OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)"
                )
            ),
            uint256(orgA),
            uint256(prop),
            uint256(uint160(ADMIN_A)),
            abi.encode(uint64(1), uint64(3), RECIPIENT, uint256(100), EXEC_A),
            31,
            0
        );
        vm.prank(SYSTEM);
        coord.react(rec);
        assert(coord.dispatchCount() == 1);

        // Duplicate event is ignored idempotently.
        vm.prank(SYSTEM);
        coord.react(rec);
        assert(coord.dispatchCount() == 1);

        // Ack updates status to ACKNOWLEDGED.
        bytes32 cid = keccak256(
            abi.encode(uint256(11155111), ethOrigin2, orgA, prop)
        );
        bytes32 execId = keccak256(
            abi.encode(
                "PACT_EXEC_V2",
                uint8(1),
                uint256(11155111),
                ethOrigin2,
                orgA,
                uint64(1),
                uint64(3),
                cid
            )
        );
        bytes32 payHash = keccak256(
            abi.encode(
                "PACT_PAY_V2",
                uint8(1),
                orgA,
                ADMIN_A,
                uint64(1),
                uint64(3),
                cid,
                uint256(11155111),
                ethOrigin2,
                prop,
                RECIPIENT,
                uint256(100)
            )
        );
        vm.prank(SYSTEM);
        coord.react(
            _log(
                84532,
                DESTINATION,
                uint256(
                    keccak256(
                        "CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)"
                    )
                ),
                uint256(execId),
                uint256(payHash),
                0,
                abi.encode(uint8(1), uint8(2)),
                32,
                0
            )
        );
        assert(
            coord.getDispatch(execId).status ==
                PactReactiveCoordinator.DispatchStatus.ACKNOWLEDGED
        );
        assert(coord.lineageCompleted(execId));

        // Debt blocks new dispatch until coverDebt() clears it.
        sys.setDebt(address(coord), 0.1 ether);
        assert(!coord.hasSufficientOperationalFunding());
        vm.prank(SYSTEM);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactReactiveCoordinator.OutstandingDebtPresent.selector,
                0.1 ether
            )
        );
        coord.react(
            _log(
                84532,
                TREASURY,
                uint256(keccak256("LiquidityAvailable(bytes32,uint256)")),
                uint256(orgA),
                0,
                0,
                abi.encode(uint256(500)),
                33,
                0
            )
        );

        coord.coverDebt();
        assert(coord.hasSufficientOperationalFunding());
        vm.prank(SYSTEM);
        coord.react(
            _log(
                84532,
                TREASURY,
                uint256(keccak256("LiquidityAvailable(bytes32,uint256)")),
                uint256(orgA),
                0,
                0,
                abi.encode(uint256(500)),
                33,
                0
            )
        );
        assert(coord.dispatchCount() == 2);
        assert(sys.lastCallback().gasLimit == 2_000_000);
        assert(bytes4(sys.lastCallback().payload) == 0x37ce20e8);
    }

    function testRejectUnauthorizedServiceAndUnsupportedOrigin() public {
        vm.expectRevert(
            abi.encodeWithSignature(
                "UnauthorizedService(address)",
                address(this)
            )
        );
        coord.react(
            _log(84532, address(registry), 0, 0, 0, 0, "", 1, 0)
        );

        vm.prank(SYSTEM);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactReactiveCoordinator.UnsupportedOriginChain.selector,
                uint256(421614)
            )
        );
        coord.react(
            _log(421614, address(0x9999), 0, uint256(orgA), 0, 0, "", 1, 0)
        );
    }

    function testFuzzDynamicCoordinatorDispatches(
        bytes32 propRef,
        address recipient,
        uint96 amount
    ) public {
        if (propRef == bytes32(0) || recipient == address(0) || amount == 0) {
            return;
        }
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        vm.prank(SYSTEM);
        coord.react(
            _log(
                11155111,
                address(ethOrigin),
                uint256(
                    keccak256(
                        "OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)"
                    )
                ),
                uint256(orgA),
                uint256(propRef),
                uint256(uint160(ADMIN_A)),
                abi.encode(uint64(1), uint64(1), recipient, uint256(amount), EXEC_A),
                40,
                0
            )
        );
        assert(coord.dispatchCount() == 1);
    }

    function testF02ActualRegistryLifecycleSnapshots() public {
        vm.chainId(84532);

        vm.recordLogs();
        bytes32 org = registry.createOrganization(
            "Lifecycle Test", ADMIN_A
        );
        _relayRecordedSnapshot(org, ADMIN_A, 1, true);

        vm.recordLogs();
        vm.prank(ADMIN_A);
        registry.transferOrgAdmin(org, ADMIN_B);
        _relayRecordedSnapshot(org, ADMIN_B, 2, true);

        vm.recordLogs();
        vm.prank(ADMIN_B);
        registry.setOrganizationActive(org, false);
        _relayRecordedSnapshot(org, ADMIN_B, 3, false);

        vm.recordLogs();
        vm.prank(ADMIN_B);
        registry.setOrganizationActive(org, true);
        _relayRecordedSnapshot(org, ADMIN_B, 4, true);

        _assertLifecycle(orgA, ADMIN_A, 1, true);
        _assertLifecycle(orgB, ADMIN_B, 1, true);
    }

    function testF02StaleDuplicateAndConflictingSnapshots() public {
        _syncLifecycle(orgA, ADMIN_B, 4, false);
        _assertLifecycle(orgA, ADMIN_B, 4, false);

        // Delayed older state cannot reactivate the organization.
        _syncLifecycle(orgA, ADMIN_A, 2, true);
        _assertLifecycle(orgA, ADMIN_B, 4, false);

        // Exact duplicate remains harmless.
        _syncLifecycle(orgA, ADMIN_B, 4, false);
        _assertLifecycle(orgA, ADMIN_B, 4, false);

        // Same epoch with conflicting administrator.
        _syncLifecycle(orgA, ADMIN_A, 4, false);
        _assertLifecycle(orgA, ADMIN_B, 4, false);

        // Same epoch with conflicting activation status.
        _syncLifecycle(orgA, ADMIN_B, 4, true);
        _assertLifecycle(orgA, ADMIN_B, 4, false);

        // A newer authoritative snapshot can reactivate it.
        _syncLifecycle(orgA, ADMIN_B, 5, true);
        _assertLifecycle(orgA, ADMIN_B, 5, true);

        _assertLifecycle(orgB, ADMIN_B, 1, true);
        assert(coord.dispatchCount() == 0);
    }

    function testF02HistoricalSyncCannotOverwriteNewerState() public {
        _syncLifecycle(orgA, ADMIN_B, 5, false);

        string memory signature =
            "ExistingOrgSynced(bytes32,address,uint64,bool)";

        _deliverLifecycle(
            address(baseOrigin),
            signature,
            orgA,
            ADMIN_A,
            3,
            true
        );
        _assertLifecycle(orgA, ADMIN_B, 5, false);

        _deliverLifecycle(
            address(baseOrigin),
            signature,
            orgA,
            ADMIN_A,
            5,
            true
        );
        _assertLifecycle(orgA, ADMIN_B, 5, false);

        _deliverLifecycle(
            address(baseOrigin),
            signature,
            orgA,
            ADMIN_B,
            5,
            false
        );
        _assertLifecycle(orgA, ADMIN_B, 5, false);

        _deliverLifecycle(
            address(baseOrigin),
            signature,
            orgA,
            ADMIN_B,
            6,
            true
        );
        _assertLifecycle(orgA, ADMIN_B, 6, true);
    }

    function testFuzzF02OlderEpochCannotOverwrite(
        uint64 oldEpoch,
        uint64 newEpoch,
        bool active
    ) public {
        // Normalize inputs so every fuzz run exercises
        // a valid strictly ordered pair of lifecycle epochs.
        oldEpoch = uint64(
            1 + uint256(oldEpoch) % (type(uint64).max - 1)
        );

        newEpoch = uint64(
            uint256(oldEpoch) + 1 +
            uint256(newEpoch) %
            (uint256(type(uint64).max) - uint256(oldEpoch))
        );

        assert(oldEpoch > 0);
        assert(newEpoch > oldEpoch);

        _syncLifecycle(orgA, ADMIN_B, newEpoch, active);
        _syncLifecycle(orgA, ADMIN_A, oldEpoch, !active);

        _assertLifecycle(orgA, ADMIN_B, newEpoch, active);
        _assertLifecycle(orgB, ADMIN_B, 1, true);
    }
    function _retryTestDispatch() internal returns (bytes32 executionId) {
        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        bytes32 proposalRef = keccak256("retry-security-proposal");
        vm.prank(SYSTEM);
        coord.react(_log(
            11155111, address(ethOrigin),
            uint256(keccak256("OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)")),
            uint256(orgA), uint256(proposalRef), uint256(uint160(ADMIN_A)),
            abi.encode(uint64(1), uint64(1), RECIPIENT, uint256(100), EXEC_A),
            921, 0
        ));
        bytes32 commitmentId = keccak256(abi.encode(uint256(11155111), address(ethOrigin), orgA, proposalRef));
        executionId = keccak256(abi.encode("PACT_EXEC_V2", uint8(1), uint256(11155111), address(ethOrigin), orgA, uint64(1), uint64(1), commitmentId));
        assert(coord.getDispatch(executionId).status == PactReactiveCoordinator.DispatchStatus.PENDING);
    }

    function testRetryRejectsUnauthorizedCallerAndCooldown() public {
        bytes32 id = _retryTestDispatch();
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryUnauthorized.selector);
        vm.prank(ADMIN_B);
        coord.retryGovernanceCallback(id);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryTooEarly.selector);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() >= 1);
    }

    function testRetryUsesIdenticalPayloadAndStopsAfterThreeAttempts() public {
        bytes32 id = _retryTestDispatch();
        uint256 initialCallbacks = sys.callbackCount();
        bytes32 originalHash = keccak256(sys.lastCallback().payload);
        for (uint256 i; i < 3; ++i) {
            vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
            vm.prank(ADMIN_A);
            coord.retryGovernanceCallback(id);
            assert(keccak256(sys.lastCallback().payload) == originalHash);
        }
        assert(coord.getDispatch(id).retries == 3);
        assert(sys.callbackCount() == initialCallbacks + 3);
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryExhausted.selector);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
    }

    function testGasOverridePreservesPayloadAndExecution() public {
        bytes32 id = _retryTestDispatch();
        bytes32 originalHash = keccak256(sys.lastCallback().payload);
        bytes32 recordedHash = coord.getDispatch(id).payloadHash;
        uint256 beforeCount = sys.callbackCount();
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallbackWithGas(id, 1_200_000);
        assert(sys.callbackCount() == beforeCount + 1);
        assert(sys.lastCallback().gasLimit == 1_200_000);
        assert(keccak256(sys.lastCallback().payload) == originalHash);
        assert(coord.getDispatch(id).payloadHash == recordedHash);
        assert(coord.getDispatch(id).retries == 1);
    }

    function testGasOverrideRejectsUnauthorizedAndOutOfBounds() public {
        bytes32 id = _retryTestDispatch();
        uint256 count = sys.callbackCount();
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.prank(ADMIN_B);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryUnauthorized.selector);
        coord.retryGovernanceCallbackWithGas(id, 1_200_000);
        vm.prank(ADMIN_A);
        vm.expectRevert(abi.encodeWithSelector(PactReactiveCoordinator.InvalidGasLimit.selector, uint64(5_000_001)));
        coord.retryGovernanceCallbackWithGas(id, 5_000_001);
        vm.prank(ADMIN_A);
        vm.expectRevert(abi.encodeWithSelector(PactReactiveCoordinator.InvalidGasLimit.selector, uint64(1_199_999)));
        coord.retryGovernanceCallbackWithGas(id, 1_199_999);
        assert(sys.callbackCount() == count);
        assert(coord.getDispatch(id).retries == 0);
    }

    function testGasOverrideCooldownAckAndRetryExhaustion() public {
        bytes32 id = _retryTestDispatch();
        vm.prank(ADMIN_A);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryTooEarly.selector);
        coord.retryGovernanceCallbackWithGas(id, 1_200_000);
        for (uint256 i; i < 3; ++i) {
            vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
            vm.prank(ADMIN_A);
            coord.retryGovernanceCallbackWithGas(id, 1_200_000);
        }
        assert(coord.getDispatch(id).retries == 3);
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.prank(ADMIN_A);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryExhausted.selector);
        coord.retryGovernanceCallbackWithGas(id, 1_200_000);
    }

    function testGasOverrideStopsAfterAcknowledgment() public {
        bytes32 id = _retryTestDispatch();
        bytes32 hash = coord.getDispatch(id).payloadHash;
        _deliverCallbackAck(id, hash, 1, 2);
        vm.warp(block.timestamp + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.prank(ADMIN_A);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryNotAvailable.selector);
        coord.retryGovernanceCallbackWithGas(id, 1_200_000);
    }

    function testRetryStopsAfterAcknowledgment() public {
        bytes32 id = _retryTestDispatch();
        bytes32 hash = coord.getDispatch(id).payloadHash;
        vm.prank(SYSTEM);
        coord.react(_log(
            84532, DESTINATION,
            uint256(keccak256("CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)")),
            uint256(id), uint256(hash), 0,
            abi.encode(uint8(1), uint8(2)), 922, 0
        ));
        vm.warp(block.timestamp + 15 minutes);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryNotAvailable.selector);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() >= 1);
    }

    function testRetryRejectsStaleOrganizationEpoch() public {
        bytes32 id = _retryTestDispatch();
        uint256 initialCallbacks = sys.callbackCount();
        _syncLifecycle(orgA, ADMIN_A, 2, true);
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryStaleAuthority.selector);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() == initialCallbacks);
        assert(coord.getDispatch(id).retries == 0);
    }

    function testRetryRejectsStaleOriginGeneration() public {
        bytes32 id = _retryTestDispatch();
        uint256 initialCallbacks = sys.callbackCount();
        vm.prank(SYSTEM);
        coord.react(_log(
            84532, address(registry),
            uint256(keccak256("OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)")),
            uint256(orgA), 11155111, uint256(uint160(address(ethOrigin))),
            abi.encode(true, uint64(2)), 923, 0
        ));
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryStaleAuthority.selector);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() == initialCallbacks);
        assert(coord.getDispatch(id).retries == 0);
    }

    function testRetryRejectsDeactivatedOrganization() public {
        bytes32 id = _retryTestDispatch();
        uint256 callbacksBefore = sys.callbackCount();
        _syncLifecycle(orgA, ADMIN_A, 2, false);
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(abi.encodeWithSelector(PactReactiveCoordinator.OrganizationNotActive.selector, orgA));
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() == callbacksBefore);
        assert(coord.getDispatch(id).retries == 0);
    }

    function testRetryRejectsOutstandingDebtWithoutConsumingAttempt() public {
        bytes32 id = _retryTestDispatch();
        uint256 callbacksBefore = sys.callbackCount();
        sys.setDebt(address(coord), 1);
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(abi.encodeWithSelector(PactReactiveCoordinator.OutstandingDebtPresent.selector, uint256(1)));
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() == callbacksBefore);
        assert(coord.getDispatch(id).retries == 0);
    }

    function testRetryRejectsChangedAdministratorEvenAtSameEpoch() public {
        bytes32 id = _retryTestDispatch();
        uint256 callbacksBefore = sys.callbackCount();
        _syncLifecycle(orgA, ADMIN_B, 2, true);
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryStaleAuthority.selector);
        vm.prank(ADMIN_B);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() == callbacksBefore);
        assert(coord.getDispatch(id).retries == 0);
    }

    function testRetryDelayedAcknowledgmentCompletesLineageAndBlocksFurtherRetry() public {
        bytes32 id = _retryTestDispatch();
        bytes32 hash = coord.getDispatch(id).payloadHash;
        uint256 beforeCount = sys.callbackCount();
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() == beforeCount + 1);
        assert(coord.getDispatch(id).retries == 1);

        // The original delivery may succeed while its acknowledgment is delayed.
        _deliverCallbackAck(id, hash, 1, 2);
        assert(coord.lineageCompleted(id));
        assert(coord.getDispatch(id).status == PactReactiveCoordinator.DispatchStatus.ACKNOWLEDGED);
        _deliverCallbackAck(id, hash, 1, 2);
        assert(coord.getDispatch(id).status == PactReactiveCoordinator.DispatchStatus.ACKNOWLEDGED);

        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryNotAvailable.selector);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() == beforeCount + 1);
        assert(coord.getDispatch(id).retries == 1);
    }

    function testRetryInvalidAcknowledgmentDoesNotCompleteLineage() public {
        bytes32 id = _retryTestDispatch();
        bytes32 hash = coord.getDispatch(id).payloadHash;
        _deliverCallbackAck(id, hash, 1, 0);
        assert(!coord.lineageCompleted(id));
        assert(coord.getDispatch(id).status == PactReactiveCoordinator.DispatchStatus.PENDING);
        _deliverCallbackAck(id, bytes32(uint256(hash) ^ 1), 1, 2);
        assert(!coord.lineageCompleted(id));
        assert(coord.getDispatch(id).status == PactReactiveCoordinator.DispatchStatus.PENDING);
    }

    function _retryReconsiderDispatch() internal returns (bytes32 id) {
        uint256 txHash = 991;
        uint256 logIndex = 2;
        vm.prank(SYSTEM);
        coord.react(_log(
            84532, TREASURY,
            uint256(keccak256("LiquidityAvailable(bytes32,uint256)")),
            uint256(orgA), 0, 0,
            abi.encode(uint256(100)), txHash, logIndex
        ));
        id = keccak256(abi.encode(
            "PACT_EXEC_V1", uint8(4), uint256(84532), TREASURY,
            txHash, logIndex, bytes32(0), uint256(0)
        ));
        assert(coord.getDispatch(id).status == PactReactiveCoordinator.DispatchStatus.PENDING);
        assert(coord.getDispatch(id).actionType == 4);
    }

    function testRetryReconsiderPreservesPayloadAndRejectsUnauthorized() public {
        bytes32 id = _retryReconsiderDispatch();
        uint256 count = sys.callbackCount();
        bytes32 hash = keccak256(sys.lastCallback().payload);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryUnauthorized.selector);
        vm.prank(ADMIN_B);
        coord.retryGovernanceCallback(id);
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(sys.callbackCount() == count + 1);
        assert(keccak256(sys.lastCallback().payload) == hash);
        assert(coord.getDispatch(id).retries == 1);
    }

    function testRetryReconsiderAcknowledgmentBlocksFurtherRetry() public {
        bytes32 id = _retryReconsiderDispatch();
        bytes32 hash = coord.getDispatch(id).payloadHash;
        _deliverCallbackAck(id, hash, 4, 2);
        assert(coord.lineageCompleted(id));
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(PactReactiveCoordinator.GovernanceRetryNotAvailable.selector);
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
    }

    function testRetryReconsiderRejectsInactiveOrganization() public {
        bytes32 id = _retryReconsiderDispatch();
        _syncLifecycle(orgA, ADMIN_A, 2, false);
        vm.warp(coord.governanceLastDispatchAt(id) + coord.GOVERNANCE_RETRY_DELAY() + 1);
        vm.expectRevert(abi.encodeWithSelector(PactReactiveCoordinator.OrganizationNotActive.selector, orgA));
        vm.prank(ADMIN_A);
        coord.retryGovernanceCallback(id);
        assert(coord.getDispatch(id).retries == 0);
    }

    /// @notice A replacement coordinator does not inherit the original coordinator's mirror state.
    /// This is a local contract-isolation test, not a live network migration proof.
    function testReplacementCoordinatorStartsWithEmptyMirrorAndIndependentDestination() public {
        bytes32 originalOrg = orgA;
        assert(coord.orgActive(originalOrg));
        vm.chainId(5318007);
        PactReactiveCoordinator replacement = new PactReactiveCoordinator(
            address(registry), TREASURY, address(baseOrigin), COORD_ADMIN
        );
        assert(!replacement.orgActive(originalOrg));
        assert(replacement.orgAdmins(originalOrg) == address(0));
        assert(replacement.orgEpochs(originalOrg) == 0);
        assert(replacement.dispatchCount() == 0);
        assert(replacement.destination() == address(0));
        assert(replacement.governanceGasLimit() == 1_200_000);
        assert(coord.destination() == DESTINATION);
        assert(coord.orgActive(originalOrg));

        vm.expectRevert();
        vm.prank(ADMIN_A);
        replacement.configureDestination(address(0xD002));

        vm.prank(COORD_ADMIN);
        replacement.configureDestination(address(0xD002));
        assert(replacement.destination() == address(0xD002));
        assert(coord.destination() == DESTINATION);

        vm.expectRevert(PactReactiveCoordinator.DestinationAlreadyConfigured.selector);
        vm.prank(COORD_ADMIN);
        replacement.configureDestination(address(0xD003));
    }

    /// @notice Reconfiguring a fresh coordinator cannot modify the original's stored gas policy.
    function testReplacementGasPolicyIsIndependentOfOriginal() public {
        vm.chainId(5318007);
        PactReactiveCoordinator replacement = new PactReactiveCoordinator(
            address(registry), TREASURY, address(baseOrigin), COORD_ADMIN
        );
        uint64 originalGas = coord.governanceGasLimit();
        uint64 reconsiderGas = replacement.reconsiderGasLimit();
        vm.prank(COORD_ADMIN);
        replacement.setCallbackGasLimits(1_500_000, reconsiderGas);
        assert(replacement.governanceGasLimit() == 1_500_000);
        assert(coord.governanceGasLimit() == originalGas);
        assert(replacement.dispatchCount() == 0);
    }

    /// @notice Local end-to-end callback delivery using actual coordinator payload,
    /// destination receiver, treasury and receiver-emitted acknowledgment.
    /// SYSTEM and callback proxy delivery are simulated; not live-chain evidence.
    /// @notice Fresh coordinator bootstrap from newly emitted authoritative events.
    /// @dev SYSTEM delivery is simulated locally; this is not a live subscription proof.
    /// @notice Characterizes first-seen same-epoch bootstrap ordering risk.
    /// @dev Passing means the conflict is demonstrated, NOT that it is mitigated.
    function testFreshCoordinatorRejectsBootstrapBeforeCutoffAndBelowBoundary() public {
        vm.chainId(5318007);
        PactReactiveCoordinator fresh = new PactReactiveCoordinator(
            address(registry), TREASURY, address(baseOrigin), COORD_ADMIN
        );
        IReactiveOmniReceiver.LogRecord memory lifecycle = _log(
            84532, address(baseOrigin),
            uint256(keccak256("ExistingOrgSynced(bytes32,address,uint64,bool)")),
            uint256(orgA), uint256(uint160(ADMIN_A)), 0,
            abi.encode(uint64(1), true), 950, 0);
        lifecycle.blockNumber = 99;

        vm.prank(SYSTEM);
        vm.expectRevert(PactReactiveCoordinator.MigrationCutoffsNotLocked.selector);
        fresh.react(lifecycle);
        assert(fresh.orgEpochs(orgA) == 0);

        vm.prank(COORD_ADMIN);
        fresh.lockMigrationCutoffs(100, 100, 100);
        vm.prank(SYSTEM);
        vm.expectRevert(abi.encodeWithSelector(
            PactReactiveCoordinator.HistoricalGovernanceEvent.selector,
            uint256(84532), uint256(99), uint256(100)));
        fresh.react(lifecycle);
        assert(fresh.orgEpochs(orgA) == 0);

        lifecycle.blockNumber = 100;
        vm.prank(SYSTEM);
        fresh.react(lifecycle);
        assert(fresh.orgEpochs(orgA) == 1);
        assert(fresh.orgAdmins(orgA) == ADMIN_A);
    }

    function testFreshCoordinatorSameEpochBootstrapFirstSeenConflictIsNotReconciled() public {
        vm.chainId(5318007);
        PactReactiveCoordinator fresh = new PactReactiveCoordinator(
            address(registry), TREASURY, address(baseOrigin), COORD_ADMIN
        );
        vm.prank(COORD_ADMIN);
        fresh.lockMigrationCutoffs(1, 1, 1);
        bytes32 lifecycleTopic = keccak256("ExistingOrgSynced(bytes32,address,uint64,bool)");

        // Delayed snapshot arrives first, with an admin that is no longer current.
        vm.prank(SYSTEM);
        fresh.react(_log(84532, address(baseOrigin), uint256(lifecycleTopic),
            uint256(orgA), uint256(uint160(ADMIN_B)), 0,
            abi.encode(uint64(1), true), 910, 0));
        assert(fresh.orgAdmins(orgA) == ADMIN_B);

        // A later authoritative snapshot with the same epoch cannot repair it.
        vm.prank(SYSTEM);
        fresh.react(_log(84532, address(baseOrigin), uint256(lifecycleTopic),
            uint256(orgA), uint256(uint160(ADMIN_A)), 0,
            abi.encode(uint64(1), true), 911, 0));
        assert(fresh.orgEpochs(orgA) == 1);
        assert(fresh.orgAdmins(orgA) == ADMIN_B);
        assert(fresh.orgActive(orgA));
        assert(fresh.lifecycleConflict(orgA));

        // Treasury reconsideration must not bypass the organization quarantine.
        vm.prank(COORD_ADMIN);
        fresh.configureDestination(address(0xD099));
        vm.prank(SYSTEM);
        vm.expectRevert(abi.encodeWithSelector(
            PactReactiveCoordinator.LifecycleAuthorityConflict.selector, orgA));
        fresh.react(_log(84532, TREASURY,
            uint256(keccak256("LiquidityAvailable(bytes32,uint256)")),
            uint256(orgA), 0, 0, abi.encode(uint256(1)), 913, 0));

        // Authenticate the Base origin through the registry configuration
        // before testing scope initialization; do not bypass origin checks.
        vm.prank(SYSTEM);
        fresh.react(_log(84532, address(registry),
            uint256(keccak256("OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)")),
            uint256(orgA), uint256(84532), uint256(uint160(address(baseOrigin))),
            abi.encode(true, uint64(1)), 909, 0));

        // A Base scope initialized during quarantine must remain pending.
        bytes32 scopeKey = fresh.computeScopeInstanceKey(
            84532, address(baseOrigin), orgA, ADMIN_B, 1);
        vm.prank(SYSTEM);
        fresh.react(_log(84532, address(baseOrigin),
            uint256(keccak256("OrgScopeInitialized(bytes32,address,uint64)")),
            uint256(orgA), uint256(uint160(ADMIN_B)), uint256(1),
            "", 914, 0));
        assert(uint8(fresh.scopeStatuses(scopeKey)) == 1);

        // A newer epoch clears quarantine; a repeated same-epoch snapshot cannot.
        vm.prank(SYSTEM);
        fresh.react(_log(84532, address(baseOrigin), uint256(lifecycleTopic),
            uint256(orgA), uint256(uint160(ADMIN_A)), 0,
            abi.encode(uint64(2), true), 912, 0));
        assert(fresh.orgEpochs(orgA) == 2);
        assert(fresh.orgAdmins(orgA) == ADMIN_A);
        assert(!fresh.lifecycleConflict(orgA));
        assert(fresh.migrationCutoffsLocked());
    }

    function testFreshCoordinatorBootstrapsExistingOrgFromNewEvents() public {
        vm.chainId(84532);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, address(ethOrigin), true);

        vm.chainId(5318007);
        PactReactiveCoordinator fresh = new PactReactiveCoordinator(
            address(registry), TREASURY, address(baseOrigin), COORD_ADMIN
        );
        vm.prank(COORD_ADMIN);
        fresh.lockMigrationCutoffs(1, 1, 1);
        assert(fresh.orgEpochs(orgA) == 0);
        assert(!fresh.orgActive(orgA));

        // Public syncExistingOrg emits current lifecycle without mutating registry.
        vm.chainId(84532);
        vm.recordLogs();
        baseOrigin.syncExistingOrg(orgA);
        VmCoord.Log[] memory syncLogs = vm.getRecordedLogs();
        bytes32 syncTopic = keccak256("ExistingOrgSynced(bytes32,address,uint64,bool)");
        uint256 syncCount;
        for (uint256 i; i < syncLogs.length; ++i) {
            if (syncLogs[i].emitter != address(baseOrigin) ||
                syncLogs[i].topics.length != 3 ||
                syncLogs[i].topics[0] != syncTopic) continue;
            vm.prank(SYSTEM);
            fresh.react(_log(
                84532, address(baseOrigin), uint256(syncTopic),
                uint256(syncLogs[i].topics[1]), uint256(syncLogs[i].topics[2]), 0,
                syncLogs[i].data, 700, i
            ));
            ++syncCount;
        }
        assert(syncCount == 1);
        assert(fresh.orgActive(orgA));
        assert(fresh.orgAdmins(orgA) == ADMIN_A);
        assert(fresh.orgEpochs(orgA) == 1);

        // Identical registry configuration emits a fresh versioned snapshot
        // without incrementing the authoritative origin generation.
        uint64 generationBefore = registry.originGeneration(orgA, 11155111);
        vm.recordLogs();
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, address(ethOrigin), true);
        VmCoord.Log[] memory originLogs = vm.getRecordedLogs();
        bytes32 originTopic = keccak256(
            "OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)"
        );
        uint256 originCount;
        for (uint256 i; i < originLogs.length; ++i) {
            if (originLogs[i].emitter != address(registry) ||
                originLogs[i].topics.length != 4 ||
                originLogs[i].topics[0] != originTopic) continue;
            vm.prank(SYSTEM);
            fresh.react(_log(
                84532, address(registry), uint256(originTopic),
                uint256(originLogs[i].topics[1]), uint256(originLogs[i].topics[2]),
                uint256(originLogs[i].topics[3]), originLogs[i].data, 701, i
            ));
            ++originCount;
        }
        assert(originCount == 1);
        assert(registry.originGeneration(orgA, 11155111) == generationBefore);
        (address emitter, bool active, uint64 generation) = fresh.orgOrigins(orgA, 11155111);
        assert(emitter == address(ethOrigin) && active && generation == generationBefore);
        assert(fresh.originSubscribed(orgA, 11155111, address(ethOrigin)));
        // Fresh mirror is bootstrapped; scope authorization and callback
        // delivery remain separate acceptance gates.
    }

    /// @dev Newly emitted registry authorization and remote acknowledgment,
    /// delivered by a local SYSTEM stand-in, activate a fresh coordinator.
    function testFreshCoordinatorRemoteScopeAuthorizationActivation() public {
        vm.chainId(84532);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, address(ethOrigin), true);
        vm.chainId(5318007);
        PactReactiveCoordinator fresh = new PactReactiveCoordinator(
            address(registry), TREASURY, address(baseOrigin), COORD_ADMIN
        );
        vm.prank(COORD_ADMIN);
        fresh.lockMigrationCutoffs(1, 1, 1);

        // New lifecycle and origin snapshots, not replayed historical logs.
        vm.chainId(84532);
        vm.recordLogs();
        baseOrigin.syncExistingOrg(orgA);
        VmCoord.Log[] memory lifecycleLogs = vm.getRecordedLogs();
        bytes32 lifecycleTopic = keccak256("ExistingOrgSynced(bytes32,address,uint64,bool)");
        uint256 lifecycleCount;
        for (uint256 i; i < lifecycleLogs.length; ++i) {
            if (lifecycleLogs[i].emitter != address(baseOrigin) ||
                lifecycleLogs[i].topics.length != 3 ||
                lifecycleLogs[i].topics[0] != lifecycleTopic) continue;
            vm.prank(SYSTEM);
            fresh.react(_log(84532, address(baseOrigin), uint256(lifecycleTopic),
                uint256(lifecycleLogs[i].topics[1]), uint256(lifecycleLogs[i].topics[2]),
                0, lifecycleLogs[i].data, 801, i));
            ++lifecycleCount;
        }
        assert(lifecycleCount == 1);

        vm.recordLogs();
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, address(ethOrigin), true);
        VmCoord.Log[] memory configLogs = vm.getRecordedLogs();
        bytes32 configTopic = keccak256("OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)");
        uint256 configCount;
        for (uint256 i; i < configLogs.length; ++i) {
            if (configLogs[i].emitter != address(registry) ||
                configLogs[i].topics.length != 4 ||
                configLogs[i].topics[0] != configTopic) continue;
            vm.prank(SYSTEM);
            fresh.react(_log(84532, address(registry), uint256(configTopic),
                uint256(configLogs[i].topics[1]), uint256(configLogs[i].topics[2]),
                uint256(configLogs[i].topics[3]), configLogs[i].data, 802, i));
            ++configCount;
        }
        assert(configCount == 1);

        uint64 generation = registry.originGeneration(orgA, 11155111);
        bytes32 key = fresh.computeRemoteScopeInstanceKey(
            11155111, address(ethOrigin), orgA, ADMIN_A, 1, generation
        );

        // Unsolicited activation cannot establish authority.
        vm.prank(SYSTEM);
        fresh.react(_log(11155111, address(ethOrigin),
            uint256(keccak256("RemoteScopeActivated(bytes32,address,uint64,uint64)")),
            uint256(orgA), uint256(uint160(ADMIN_A)), 1,
            abi.encode(generation), 803, 0));
        assert(uint8(fresh.scopeStatuses(key)) == 0);

        vm.chainId(84532);
        vm.recordLogs();
        vm.prank(ADMIN_A);
        registry.authorizeRemoteScope(orgA, 11155111, address(ethOrigin));
        VmCoord.Log[] memory authorizationLogs = vm.getRecordedLogs();
        bytes32 authorizationTopic = keccak256(
            "RemoteScopeAuthorized(bytes32,uint256,address,address,uint64,uint64)"
        );
        uint256 authorizationCount;
        for (uint256 i; i < authorizationLogs.length; ++i) {
            if (authorizationLogs[i].emitter != address(registry) ||
                authorizationLogs[i].topics.length != 4 ||
                authorizationLogs[i].topics[0] != authorizationTopic) continue;
            vm.prank(SYSTEM);
            fresh.react(_log(84532, address(registry), uint256(authorizationTopic),
                uint256(authorizationLogs[i].topics[1]),
                uint256(authorizationLogs[i].topics[2]),
                uint256(authorizationLogs[i].topics[3]),
                authorizationLogs[i].data, 804, i));
            ++authorizationCount;
        }
        assert(authorizationCount == 1);
        (,,,,,,, bool requested, bool acknowledgedBefore) = fresh.remoteAuthorizations(key);
        assert(requested && !acknowledgedBefore);

        vm.prank(SYSTEM);
        fresh.react(_log(11155111, address(ethOrigin),
            uint256(keccak256("RemoteScopeActivated(bytes32,address,uint64,uint64)")),
            uint256(orgA), uint256(uint160(ADMIN_A)), 1,
            abi.encode(generation), 805, 0));
        assert(uint8(fresh.scopeStatuses(key)) == 2);
        (,,,,,,,, bool acknowledgedAfter) = fresh.remoteAuthorizations(key);
        assert(acknowledgedAfter);
    }

    /// @dev Replacement-only local execution with distinct receiver and treasury.
    ///      SYSTEM and proxy delivery are emulated; no live chain claim.
    function testFreshCoordinatorNewApprovalReceiverTreasuryAckRoundTrip() public {
        address proxy = address(0xCA11);
        address usdcAddress = 0x036CbD53842c5426634e7929541eC2318f3dCF7e;
        address newDestination = address(0xD099);
        vm.chainId(84532);
        TestUSDCFixture fixture = new TestUSDCFixture();
        vm.etch(usdcAddress, address(fixture).code);
        PactTreasury replacementTreasury =
            new PactTreasury(usdcAddress, address(registry), COORD_ADMIN);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, address(ethOrigin), true);

        vm.chainId(5318007);
        PactReactiveCoordinator fresh = new PactReactiveCoordinator(
            address(registry), address(replacementTreasury),
            address(baseOrigin), COORD_ADMIN
        );
        vm.prank(COORD_ADMIN);
        fresh.lockMigrationCutoffs(1, 1, 1);
        vm.chainId(84532);
        PactDestinationReceiver replacementReceiver =
            new PactDestinationReceiver(proxy, address(fresh), address(replacementTreasury));
        vm.etch(newDestination, address(replacementReceiver).code);
        vm.prank(COORD_ADMIN);
        replacementTreasury.setReactiveGateway(newDestination);
        vm.chainId(5318007);
        vm.prank(COORD_ADMIN);
        fresh.configureDestination(newDestination);

        // Newly synchronized lifecycle and origin configuration.
        vm.prank(SYSTEM);
        fresh.react(_log(84532, address(baseOrigin),
            uint256(keccak256("ExistingOrgSynced(bytes32,address,uint64,bool)")),
            uint256(orgA), uint256(uint160(ADMIN_A)), 0,
            abi.encode(uint64(1), true), 901, 0));
        vm.prank(SYSTEM);
        fresh.react(_log(84532, address(registry),
            uint256(keccak256("OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)")),
            uint256(orgA), 11155111, uint256(uint160(address(ethOrigin))),
            abi.encode(true, uint64(1)), 902, 0));
        vm.prank(SYSTEM);
        fresh.react(_log(84532, address(registry),
            uint256(keccak256("RemoteScopeAuthorized(bytes32,uint256,address,address,uint64,uint64)")),
            uint256(orgA), 11155111, uint256(uint160(address(ethOrigin))),
            abi.encode(ADMIN_A, uint64(1), uint64(1)), 903, 0));
        vm.prank(SYSTEM);
        fresh.react(_log(11155111, address(ethOrigin),
            uint256(keccak256("RemoteScopeActivated(bytes32,address,uint64,uint64)")),
            uint256(orgA), uint256(uint160(ADMIN_A)), 1,
            abi.encode(uint64(1)), 904, 0));

        // Lock verified source-chain block boundaries before any new approval.
        // Historical block 880 must be rejected, while new block 905 passes.
        assert(fresh.migrationCutoffsLocked());
        assert(fresh.migrationMinimumBlock(11155111) == 1);
        vm.prank(COORD_ADMIN);
        vm.expectRevert(PactReactiveCoordinator.MigrationCutoffsAlreadyLocked.selector);
        fresh.lockMigrationCutoffs(901, 901, 901);

        bytes32 historicProp = keccak256("historical-pre-replacement-proposal");
        uint256 countBeforeHistorical = fresh.dispatchCount();
        IReactiveOmniReceiver.LogRecord memory historicalApproval = _log(
            11155111, address(ethOrigin),
            uint256(keccak256("OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)")),
            uint256(orgA), uint256(historicProp), uint256(uint160(ADMIN_A)),
            abi.encode(uint64(1), uint64(1), RECIPIENT, uint256(7_000_000), EXEC_A),
            880, 0);
        historicalApproval.blockNumber = 0;
        vm.prank(SYSTEM);
        vm.expectRevert(abi.encodeWithSelector(
            PactReactiveCoordinator.HistoricalGovernanceEvent.selector,
            uint256(11155111), uint256(0), uint256(1)));
        fresh.react(historicalApproval);
        assert(fresh.dispatchCount() == countBeforeHistorical);

        bytes32 prop = keccak256("replacement-fresh-unique-proposal");
        uint256 amount = 20_000_000;
        IReactiveOmniReceiver.LogRecord memory freshApproval = _log(
            11155111, address(ethOrigin),
            uint256(keccak256("OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)")),
            uint256(orgA), uint256(prop), uint256(uint160(ADMIN_A)),
            abi.encode(uint64(1), uint64(1), RECIPIENT, amount, EXEC_A), 905, 0);
        freshApproval.blockNumber = 905;
        vm.prank(SYSTEM);
        fresh.react(freshApproval);
        bytes32 cid = replacementTreasury.computeCommitmentId(
            11155111, address(ethOrigin), orgA, prop
        );
        bytes32 executionId = keccak256(abi.encode(
            "PACT_EXEC_V2", uint8(1), uint256(11155111),
            address(ethOrigin), orgA, uint64(1), uint64(1), cid
        ));
        PactReactiveCoordinator.DispatchRecord memory dispatch = fresh.getDispatch(executionId);
        assert(dispatch.status == PactReactiveCoordinator.DispatchStatus.PENDING);
        IReactiveOmniSystem.CallbackConfig memory cb = sys.lastCallback();
        assert(cb.recipient == newDestination && cb.gasLimit == 1_200_000);

        vm.chainId(84532);
        bytes memory delivered = cb.payload;
        address sender = address(fresh);
        assembly { mstore(add(delivered, 36), sender) }
        vm.recordLogs();
        vm.prank(proxy);
        (bool ok,) = newDestination.call(delivered);
        assert(ok);
        VmCoord.Log[] memory logs = vm.getRecordedLogs();
        bytes32 ackTopic = keccak256("CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)");
        bool found;
        for (uint256 i; i < logs.length; ++i) {
            if (logs[i].emitter != newDestination ||
                logs[i].topics.length != 3 ||
                logs[i].topics[0] != ackTopic) continue;
            (uint8 action, uint8 result) = abi.decode(logs[i].data, (uint8, uint8));
            vm.prank(SYSTEM);
            fresh.react(_log(84532, newDestination, uint256(ackTopic),
                uint256(logs[i].topics[1]), uint256(logs[i].topics[2]), 0,
                abi.encode(action, result), 906, i));
            found = true;
        }
        assert(found);
        (address recipient, uint256 approved,,,, uint8 status, bool funded) =
            replacementTreasury.getCommitment(orgA, cid);
        assert(recipient == RECIPIENT && approved == amount);
        assert(status == 1 && !funded);
        assert(fresh.lineageCompleted(executionId));
        assert(fresh.getDispatch(executionId).status ==
            PactReactiveCoordinator.DispatchStatus.ACKNOWLEDGED);
        assert(!coord.lineageCompleted(executionId));

        // The original coordinator cannot authenticate a callback to the
        // replacement receiver, even when the proxy itself is trusted.
        bytes memory oldSenderPayload = abi.encodePacked(delivered);
        address oldSender = address(coord);
        assembly { mstore(add(oldSenderPayload, 36), oldSender) }
        vm.prank(proxy);
        (bool oldSenderAccepted,) = newDestination.call(oldSenderPayload);
        assert(!oldSenderAccepted);

        // Direct caller bypass of the CallbackProxy must fail.
        vm.prank(ADMIN_A);
        (bool directAccepted,) = newDestination.call(delivered);
        assert(!directAccepted);

        // A changed payload with the original execution identity must fail.
        bytes memory tampered = abi.encodePacked(delivered);
        tampered[tampered.length - 1] = bytes1(uint8(tampered[tampered.length - 1]) ^ 1);
        vm.prank(proxy);
        (bool tamperedAccepted,) = newDestination.call(tampered);
        assert(!tamperedAccepted);

        // Exact duplicate callback is idempotent: same payload hash,
        // no second treasury commitment, and no changed approval amount.
        vm.prank(proxy);
        (bool duplicateAccepted,) = newDestination.call(delivered);
        assert(duplicateAccepted);
        assert(PactDestinationReceiver(payable(newDestination)).executedPayload(executionId) ==
            dispatch.payloadHash);
        (address recipientAfter, uint256 approvedAfter,,,, uint8 statusAfter, bool fundedAfter) =
            replacementTreasury.getCommitment(orgA, cid);
        assert(recipientAfter == RECIPIENT && approvedAfter == amount);
        assert(statusAfter == 1 && !fundedAfter);

        // Revoking the origin invalidates even an otherwise exact replay.
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, address(ethOrigin), false);
        vm.prank(proxy);
        (bool revokedAccepted,) = newDestination.call(delivered);
        assert(!revokedAccepted);

        // Re-enabling the same emitter creates a NEW generation; the old
        // generation-1 callback must remain invalid.
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, address(ethOrigin), true);
        assert(registry.originGeneration(orgA, 11155111) == 3);
        vm.prank(proxy);
        (bool staleGenerationAccepted,) = newDestination.call(delivered);
        assert(!staleGenerationAccepted);

        // Org deactivation and reactivation advance the authoritative epoch.
        // The original epoch-1 callback must not be resurrected.
        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgA, false);
        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgA, true);
        assert(registry.orgEpoch(orgA) == 3);
        vm.prank(proxy);
        (bool staleEpochAccepted,) = newDestination.call(delivered);
        assert(!staleEpochAccepted);

        // A rejected stale replay must not mutate the completed record.
        assert(PactDestinationReceiver(payable(newDestination)).executedPayload(executionId) ==
            dispatch.payloadHash);
        (address recipientFinal, uint256 approvedFinal,,,, uint8 statusFinal, bool fundedFinal) =
            replacementTreasury.getCommitment(orgA, cid);
        assert(recipientFinal == RECIPIENT && approvedFinal == amount);
        assert(statusFinal == 1 && !fundedFinal);
    }

    function testLocalDispatchReceiverTreasuryAckRoundTrip() public {
        address proxy = address(0xCA11);
        address usdcAddress = 0x036CbD53842c5426634e7929541eC2318f3dCF7e;
        vm.chainId(84532);
        TestUSDCFixture fixture = new TestUSDCFixture();
        vm.etch(usdcAddress, address(fixture).code);
        PactTreasury freshTreasury = new PactTreasury(usdcAddress, address(registry), COORD_ADMIN);
        PactDestinationReceiver receiverImpl =
            new PactDestinationReceiver(proxy, address(coord), address(freshTreasury));
        vm.etch(DESTINATION, address(receiverImpl).code);
        vm.prank(COORD_ADMIN);
        freshTreasury.setReactiveGateway(DESTINATION);
        vm.prank(ADMIN_A);
        registry.configureOrigin(orgA, 11155111, address(ethOrigin), true);

        _activateRemoteScope(11155111, address(ethOrigin), orgA, ADMIN_A, 1);
        bytes32 prop = keccak256("local-complete-round-trip");
        uint256 amount = 20_000_000;
        vm.prank(SYSTEM);
        coord.react(_log(
            11155111, address(ethOrigin),
            uint256(keccak256("OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)")),
            uint256(orgA), uint256(prop), uint256(uint160(ADMIN_A)),
            abi.encode(uint64(1), uint64(1), RECIPIENT, amount, EXEC_A), 601, 0
        ));

        bytes32 cid = freshTreasury.computeCommitmentId(11155111, address(ethOrigin), orgA, prop);
        bytes32 id = keccak256(abi.encode(
            "PACT_EXEC_V2", uint8(1), uint256(11155111),
            address(ethOrigin), orgA, uint64(1), uint64(1), cid
        ));
        PactReactiveCoordinator.DispatchRecord memory dispatch = coord.getDispatch(id);
        assert(dispatch.status == PactReactiveCoordinator.DispatchStatus.PENDING);
        IReactiveOmniSystem.CallbackConfig memory cb = sys.lastCallback();
        assert(cb.recipient == DESTINATION);
        assert(cb.gasLimit == 1_200_000);

        vm.chainId(84532);
        // Reactive callback proxy replaces the reserved first address argument
        // with the authenticated coordinator sender before invoking the receiver.
        // Direct local calls must reproduce that substitution explicitly.
        bytes memory deliveredPayload = cb.payload;
        assert(deliveredPayload.length >= 36);
        address reactiveSender = address(coord);
        assembly {
            mstore(add(deliveredPayload, 36), reactiveSender)
        }
        vm.recordLogs();
        vm.prank(proxy);
        (bool ok,) = DESTINATION.call(deliveredPayload);
        assert(ok);
        VmCoord.Log[] memory logs = vm.getRecordedLogs();
        bool ackFound;
        bytes32 ackSignature = keccak256("CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)");
        for (uint256 i; i < logs.length; ++i) {
            if (logs[i].emitter != DESTINATION ||
                logs[i].topics.length < 3 ||
                logs[i].topics[0] != ackSignature) continue;
            assert(logs[i].topics[1] == id);
            assert(logs[i].topics[2] == dispatch.payloadHash);
            (uint8 actionType, uint8 resultCode) = abi.decode(logs[i].data, (uint8, uint8));
            vm.prank(SYSTEM);
            coord.react(_log(
                84532, DESTINATION, uint256(ackSignature),
                uint256(id), uint256(dispatch.payloadHash), 0,
                abi.encode(actionType, resultCode), 602, i
            ));
            ackFound = true;
        }
        assert(ackFound);
        (address recipient, uint256 approved,, uint256 outstanding,,
            uint8 status, bool funded) = freshTreasury.getCommitment(orgA, cid);
        assert(recipient == RECIPIENT);
        assert(approved == amount);
        assert(outstanding == 0);
        assert(status == 1 && !funded);
        assert(PactDestinationReceiver(payable(DESTINATION)).executedPayload(id) == dispatch.payloadHash);
        assert(coord.lineageCompleted(id));
        assert(coord.getDispatch(id).status == PactReactiveCoordinator.DispatchStatus.ACKNOWLEDGED);
    }

}
