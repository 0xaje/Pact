// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    IReactiveOmniSystem,
    IReactiveOmniReceiver
} from "../interfaces/IReactiveOmni.sol";
import {PactServiceSecurity} from "../security/PactServiceSecurity.sol";

/// @title PactReactiveCoordinator
/// @notice Coordinates authenticated multi-chain Pact governance and treasury reconsideration callbacks on Reactive Lasna.
contract PactReactiveCoordinator is PactServiceSecurity, IReactiveOmniReceiver {
    address public constant SYSTEM =
        0x8888888888888888888888888888888888888888;
    uint256 public constant IGNORE =
        0xa65f96fc951c35ead38878e0f0b7a3c744a6f5ccc1476b313353ce31712313ad;

    uint256 public constant BASE_SEPOLIA = 84532;
    uint256 public constant ETHEREUM_SEPOLIA = 11155111;
    uint256 public constant UNICHAIN_SEPOLIA = 1301;

    uint64 public constant MIN_CALLBACK_GAS_LIMIT = 100_000;
    uint64 public constant DEFAULT_GOVERNANCE_GAS_LIMIT = 1_200_000;
    uint64 public constant MAX_CALLBACK_GAS_LIMIT = 5_000_000;
    uint64 public constant DEFAULT_RECONSIDER_GAS_LIMIT = 2_000_000;
    uint256 public constant MAX_RECONSIDER_SCAN = 25;

    uint8 public constant ACTION_APPROVE = 1;
    uint8 public constant ACTION_SETTLE = 2;
    uint8 public constant ACTION_CANCEL = 3;
    uint8 public constant ACTION_RECONSIDER = 4;

    // Authoritative PactOrganizationRegistry event topic0 hashes.
    uint256 private constant TOPIC_LIFECYCLE_SNAPSHOT =
        uint256(
            keccak256(
                "OrgLifecycleSnapshot(bytes32,address,uint64,bool)"
            )
        );

    uint256 private constant TOPIC_ORIGIN_CONFIGURED =
        uint256(
            keccak256(
                "OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)"
            )
        );

    uint256 private constant TOPIC_REMOTE_SCOPE_AUTHORIZED =
        uint256(
            keccak256(
                "RemoteScopeAuthorized(bytes32,uint256,address,address,uint64,uint64)"
            )
        );

    // PactGovernanceOrigin event topic0 hashes.
    uint256 private constant TOPIC_EXISTING_ORG_SYNCED =
        uint256(keccak256("ExistingOrgSynced(bytes32,address,uint64,bool)"));
    uint256 private constant TOPIC_SCOPE_INITIALIZED =
        uint256(keccak256("OrgScopeInitialized(bytes32,address,uint64)"));
    uint256 private constant TOPIC_REMOTE_SCOPE_ACTIVATED =
        uint256(
            keccak256(
                "RemoteScopeActivated(bytes32,address,uint64,uint64)"
            )
        );

    uint256 private constant TOPIC_COMMITMENT_APPROVED =
        uint256(
            keccak256(
                "OriginCommitmentApproved(bytes32,bytes32,address,uint64,uint64,address,uint256,address)"
            )
        );
    uint256 private constant TOPIC_MILESTONE_AUTHORIZED =
        uint256(
            keccak256(
                "OriginMilestoneAuthorized(bytes32,bytes32,address,uint64,uint64,uint256,address,uint256,address)"
            )
        );
    uint256 private constant TOPIC_COMMITMENT_CANCELLED =
        uint256(
            keccak256(
                "OriginCommitmentCancelled(bytes32,bytes32,address,uint64,uint64,uint256,address,bytes32,address)"
            )
        );

    // PactTreasury reconsideration event topic0 hashes.
    uint256 private constant TOPIC_LIQUIDITY_AVAILABLE =
        uint256(keccak256("LiquidityAvailable(bytes32,uint256)"));
    uint256 private constant TOPIC_RECONSIDER_CONTINUATION =
        uint256(
            keccak256("ReconsiderationContinuationRequired(bytes32,uint256,uint256)")
        );

    // PactDestinationReceiver acknowledgment event topic0 hash.
    uint256 private constant TOPIC_CALLBACK_ACK =
        uint256(
            keccak256(
                "CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)"
            )
        );

    enum ScopeStatus {
        UNSEEN,
        PENDING_REGISTRY_SYNC,
        ACTIVATED,
        REJECTED_STALE
    }

    enum DispatchStatus {
        NONE,
        PENDING,
        ACKNOWLEDGED,
        RETRY_EXHAUSTED
    }

    struct OriginConfig {
        address emitter;
        bool active;
        uint64 generation;
    }

    struct RemoteAuthorization {
        bytes32 orgId;
        uint256 chainId;
        address originContract;
        address scopeAdmin;
        uint64 scopeEpoch;
        uint64 generation;
        bool exists;
        bool requested;
        bool acknowledged;
    }

    struct PendingScope {
        uint256 chainId;
        address originContract;
        address scopeAdmin;
        uint64 scopeEpoch;
        bool exists;
    }

    struct DispatchRecord {
        bytes32 rootExecutionId;
        bytes32 parentExecutionId;
        bytes32 payloadHash;
        bytes payload;
        bytes32 orgId;
        uint8 actionType;
        uint64 gasLimit;
        uint256 retries;
        DispatchStatus status;
    }

    address public immutable administrator;
    address public immutable registry;
    address public immutable treasury;
    address public immutable baseOrigin;

    address public destination;
    uint256 public reconsiderBatchSize = MAX_RECONSIDER_SCAN;
    uint64 public governanceGasLimit = DEFAULT_GOVERNANCE_GAS_LIMIT;
    uint64 public reconsiderGasLimit = DEFAULT_RECONSIDER_GAS_LIMIT;
    uint256 public minOperationalReserve;
    uint256 public dispatchCount;

    // Authoritative Base Sepolia registry mirror.
    mapping(bytes32 => address) public orgAdmins;
    mapping(bytes32 => bool) public orgActive;
    mapping(bytes32 => uint64) public orgEpochs;
    // Quarantine an organization if same-epoch lifecycle sources disagree.
    // Only a strictly newer authoritative epoch can clear the quarantine.
    mapping(bytes32 => bool) public lifecycleConflict;
    error LifecycleAuthorityConflict(bytes32 orgId);
    event LifecycleAuthorityQuarantined(bytes32 indexed orgId, uint64 epoch);
    event LifecycleAuthorityQuarantineCleared(bytes32 indexed orgId, uint64 epoch);
    mapping(bytes32 => mapping(uint256 => OriginConfig)) public orgOrigins;
    mapping(bytes32 => mapping(uint256 => mapping(address => bool)))
        public originSubscribed;

    // Remote scope activation state.
    mapping(bytes32 => ScopeStatus) public scopeStatuses;
    mapping(bytes32 => PendingScope) public pendingScopes;

    mapping(bytes32 => RemoteAuthorization)
        public remoteAuthorizations;

    uint256 public remoteAuthorizationDispatchCount;

    uint256 public constant MAX_AUTHORIZATION_ATTEMPTS = 4;
    uint256 public constant AUTHORIZATION_RETRY_DELAY = 300;

    mapping(bytes32 => uint256)
        public remoteAuthorizationAttempts;

    mapping(bytes32 => uint256)
        public remoteAuthorizationLastAttempt;

    mapping(bytes32 => uint256)
        public remoteAuthorizationRecoveryCount;

    error AuthorizationBudgetNotExhausted();

    event RemoteAuthorizationBudgetRenewed(
        bytes32 indexed key,
        uint256 recoveryCount
    );

    error AuthorizationRetryUnauthorized();
    error AuthorizationRetryTooEarly();
    error AuthorizationAttemptsExhausted();
    error AuthorizationNotRecoverable();

    event RemoteAuthorizationRetryRequested(
        bytes32 indexed key,
        address indexed caller
    );

    // Persistent dispatch & lineage state.
    // One-way migration guard. A replacement coordinator must set verified
    // source-chain block boundaries before accepting governance approvals.
    bool public migrationCutoffsLocked;
    mapping(uint256 => uint256) public migrationMinimumBlock;
    error MigrationCutoffsAlreadyLocked();
    error MigrationCutoffsNotLocked();
    error InvalidMigrationCutoff();
    error HistoricalGovernanceEvent(uint256 chainId, uint256 blockNumber, uint256 minimumBlock);
    event MigrationCutoffsLocked(uint256 baseMinimum, uint256 ethereumMinimum, uint256 unichainMinimum);

    mapping(bytes32 => DispatchRecord) private _dispatches;
    mapping(bytes32 => bool) public lineageCompleted;
    uint256 public constant MAX_GOVERNANCE_RETRIES = 3;
    uint256 public constant GOVERNANCE_RETRY_DELAY = 15 minutes;
    mapping(bytes32 => uint256) public governanceLastDispatchAt;
    struct GovernanceDispatchAuthority {
        uint256 chainId;
        address emitter;
        address scopeAdmin;
        uint64 epoch;
        uint64 generation;
        bool recorded;
    }
    mapping(bytes32 => GovernanceDispatchAuthority) public governanceDispatchAuthority;

    error GovernanceRetryUnauthorized();
    error GovernanceRetryNotAvailable();
    error GovernanceRetryTooEarly();
    error GovernanceRetryExhausted();
    error GovernanceRetryStaleAuthority();
    event GovernanceCallbackRetried(bytes32 indexed executionId, uint256 attempt);


    event StaleOriginConfigurationIgnored(
        bytes32 indexed orgId,
        uint256 indexed chainId,
        uint64 receivedGeneration,
        uint64 currentGeneration
    );

    event ConflictingOriginConfigurationIgnored(
        bytes32 indexed orgId,
        uint256 indexed chainId,
        uint64 generation
    );

    error UnauthorizedAdministrator();
    error DestinationAlreadyConfigured();
    error DestinationNotConfigured();
    error InvalidBatchSize(uint256 requested);
    error InvalidGasLimit(uint64 requested);
    error UnsupportedOriginChain(uint256 chainId);
    error OrganizationNotActive(bytes32 orgId);
    error UnauthorizedOrigin(bytes32 orgId, uint256 chainId, address emitter);
    error ScopeAdminMismatch(address expected, address actual);
    error ScopeEpochMismatch(uint64 expected, uint64 actual);
    error ScopeNotActivated(bytes32 scopeInstanceKey);
    error InvalidEventData();
    error InsufficientOperationalReserve(uint256 available, uint256 required);
    error OutstandingDebtPresent(uint256 debt);

    event DestinationConfigured(address indexed destination);
    event ReconsiderBatchSizeUpdated(uint256 batchSize);
    event CallbackGasLimitsUpdated(
        uint64 governanceGasLimit,
        uint64 reconsiderGasLimit
    );
    event MinOperationalReserveUpdated(uint256 minReserve);
    event RegistryOrgSynced(
        bytes32 indexed orgId,
        address indexed admin,
        uint64 epoch,
        bool active
    );
    event StaleLifecycleSnapshotIgnored(
        bytes32 indexed orgId,
        uint64 receivedEpoch,
        uint64 currentEpoch
    );

    event DuplicateLifecycleSnapshotIgnored(
        bytes32 indexed orgId,
        uint64 epoch
    );

    event ConflictingLifecycleSnapshotIgnored(
        bytes32 indexed orgId,
        uint64 epoch
    );

    event OriginSubscriptionUpdated(
        bytes32 indexed orgId,
        uint256 indexed chainId,
        address indexed emitter,
        bool active
    );
    event RemoteScopeActivated(
        bytes32 indexed scopeInstanceKey,
        bytes32 indexed orgId,
        address indexed scopeAdmin,
        uint64 scopeEpoch
    );
    event RemoteScopePending(
        bytes32 indexed scopeInstanceKey,
        bytes32 indexed orgId,
        address indexed scopeAdmin,
        uint64 scopeEpoch
    );
    event RemoteScopeRejected(
        bytes32 indexed scopeInstanceKey,
        bytes32 indexed orgId,
        uint64 scopeEpoch,
        uint64 currentEpoch
    );
    event CallbackDispatched(
        bytes32 indexed executionId,
        bytes32 indexed payloadHash,
        uint8 actionType,
        uint256 indexed sourceChainId,
        bytes32 orgId,
        uint64 gasLimit
    );
    event CallbackAcknowledged(
        bytes32 indexed executionId,
        bytes32 indexed payloadHash,
        uint8 actionType,
        uint8 resultCode
    );
    event DuplicateEventIgnored(bytes32 indexed executionId);
    event UnknownExecutionAckIgnored(bytes32 indexed executionId);
    event DuplicateAckIgnored(bytes32 indexed executionId);
    event UnrecognizedAckResultIgnored(bytes32 indexed executionId, uint8 resultCode);
    event ConflictingAckIgnored(
        bytes32 indexed executionId,
        bytes32 expectedPayloadHash,
        bytes32 actualPayloadHash
    );
    event DebtCovered(uint256 amount);

    event RemoteAuthorizationRecorded(
        bytes32 indexed key,
        bytes32 indexed orgId,
        uint256 indexed chainId
    );

    event RemoteAuthorizationDeferred(
        bytes32 indexed key
    );

    event RemoteAuthorizationDispatched(
        bytes32 indexed key,
        uint256 indexed chainId,
        address indexed originContract
    );

    event RemoteAuthorizationAcknowledged(
        bytes32 indexed key
    );

    event UnrequestedScopeIgnored(
        bytes32 indexed key
    );

    constructor(
        address initialRegistry,
        address initialTreasury,
        address initialBaseOrigin,
        address initialAdmin
    ) payable PactServiceSecurity(SYSTEM) {
        if (
            initialRegistry == address(0) ||
            initialTreasury == address(0) ||
            initialBaseOrigin == address(0) ||
            initialAdmin == address(0)
        ) {
            revert InvalidAddress();
        }
        registry = initialRegistry;
        treasury = initialTreasury;
        baseOrigin = initialBaseOrigin;
        administrator = initialAdmin;

        // Subscribe to authoritative Base Sepolia registry lifecycle & existing-org sync events.
        IReactiveOmniSystem sys = IReactiveOmniSystem(SYSTEM);
        sys.subscribe(BASE_SEPOLIA, initialRegistry, TOPIC_LIFECYCLE_SNAPSHOT, IGNORE, IGNORE, IGNORE);
        sys.subscribe(BASE_SEPOLIA, initialRegistry, TOPIC_ORIGIN_CONFIGURED, IGNORE, IGNORE, IGNORE);
        sys.subscribe(BASE_SEPOLIA, initialRegistry, TOPIC_REMOTE_SCOPE_AUTHORIZED, IGNORE, IGNORE, IGNORE);
        sys.subscribe(BASE_SEPOLIA, initialBaseOrigin, TOPIC_EXISTING_ORG_SYNCED, IGNORE, IGNORE, IGNORE);

        // Subscribe to Base Sepolia treasury reconsideration triggers.
        sys.subscribe(BASE_SEPOLIA, initialTreasury, TOPIC_LIQUIDITY_AVAILABLE, IGNORE, IGNORE, IGNORE);
        sys.subscribe(BASE_SEPOLIA, initialTreasury, TOPIC_RECONSIDER_CONTINUATION, IGNORE, IGNORE, IGNORE);
    }

    modifier onlyAdministrator() {
        if (msg.sender != administrator) {
            revert UnauthorizedAdministrator();
        }
        _;
    }

    /// @notice Permanently reject governance events below the verified
    /// post-migration source-chain block on every supported origin chain.
    /// @dev The caller must supply externally verified finalized block heights.
    /// This does not prove event finality or prevent fabricated SYSTEM logs.
    function lockMigrationCutoffs(
        uint256 baseMinimum,
        uint256 ethereumMinimum,
        uint256 unichainMinimum
    ) external onlyAdministrator {
        if (migrationCutoffsLocked) revert MigrationCutoffsAlreadyLocked();
        if (baseMinimum == 0 || ethereumMinimum == 0 || unichainMinimum == 0)
            revert InvalidMigrationCutoff();
        migrationMinimumBlock[BASE_SEPOLIA] = baseMinimum;
        migrationMinimumBlock[ETHEREUM_SEPOLIA] = ethereumMinimum;
        migrationMinimumBlock[UNICHAIN_SEPOLIA] = unichainMinimum;
        migrationCutoffsLocked = true;
        emit MigrationCutoffsLocked(baseMinimum, ethereumMinimum, unichainMinimum);
    }

    function configureDestination(address target) external onlyAdministrator {
        if (target == address(0)) {
            revert InvalidAddress();
        }
        if (destination != address(0)) {
            revert DestinationAlreadyConfigured();
        }
        destination = target;
        IReactiveOmniSystem(SYSTEM).subscribe(
            BASE_SEPOLIA,
            target,
            TOPIC_CALLBACK_ACK,
            IGNORE,
            IGNORE,
            IGNORE
        );
        emit DestinationConfigured(target);
    }

    function setReconsiderBatchSize(uint256 newBatchSize)
        external
        onlyAdministrator
    {
        if (newBatchSize == 0 || newBatchSize > MAX_RECONSIDER_SCAN) {
            revert InvalidBatchSize(newBatchSize);
        }
        reconsiderBatchSize = newBatchSize;
        emit ReconsiderBatchSizeUpdated(newBatchSize);
    }

    function setCallbackGasLimits(
        uint64 newGovernanceGasLimit,
        uint64 newReconsiderGasLimit
    ) external onlyAdministrator {
        if (newGovernanceGasLimit < MIN_CALLBACK_GAS_LIMIT) {
            revert InvalidGasLimit(newGovernanceGasLimit);
        }
        if (newReconsiderGasLimit < MIN_CALLBACK_GAS_LIMIT) {
            revert InvalidGasLimit(newReconsiderGasLimit);
        }
        governanceGasLimit = newGovernanceGasLimit;
        reconsiderGasLimit = newReconsiderGasLimit;
        emit CallbackGasLimitsUpdated(
            newGovernanceGasLimit,
            newReconsiderGasLimit
        );
    }

    function setMinOperationalReserve(uint256 newMinReserve)
        external
        onlyAdministrator
    {
        minOperationalReserve = newMinReserve;
        emit MinOperationalReserveUpdated(newMinReserve);
    }

    function coverDebt() external {
        uint256 currentDebt = IReactiveOmniSystem(SYSTEM).debt(address(this));
        if (currentDebt == 0) {
            return;
        }
        uint256 available = address(this).balance;
        uint256 payment = currentDebt <= available ? currentDebt : available;
        if (payment == 0) {
            revert InsufficientOperationalReserve(0, currentDebt);
        }
        (bool success, ) = payable(SYSTEM).call{value: payment}("");
        if (!success) {
            revert ServicePaymentFailed();
        }
        emit DebtCovered(payment);
    }

    function outstandingDebt() external view returns (uint256) {
        return IReactiveOmniSystem(SYSTEM).debt(address(this));
    }

    function operationalBalance() external view returns (uint256) {
        return address(this).balance;
    }

    function hasSufficientOperationalFunding() public view returns (bool) {
        return
            address(this).balance >= minOperationalReserve &&
            IReactiveOmniSystem(SYSTEM).debt(address(this)) == 0;
    }

    function getDispatch(bytes32 executionId)
        external
        view
        returns (DispatchRecord memory)
    {
        return _dispatches[executionId];
    }

    function computeRemoteScopeInstanceKey(
        uint256 chainId,
        address originContract,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation
    ) public pure returns (bytes32) {
        return keccak256(
            abi.encode(
                chainId,
                originContract,
                orgId,
                scopeAdmin,
                scopeEpoch,
                generation
            )
        );
    }

    function computeScopeInstanceKey(
        uint256 chainId,
        address originContract,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) public pure returns (bytes32) {
        return
            keccak256(
                abi.encode(
                    chainId,
                    originContract,
                    orgId,
                    scopeAdmin,
                    scopeEpoch
                )
            );
    }

    /// @notice Permissionlessly promotes a pending scope once Base Sepolia registry state matches.
    function activatePendingScope(bytes32 orgId) external {
        PendingScope memory p = pendingScopes[orgId];
        if (!p.exists) {
            return;
        }
        _tryPromotePendingScope(orgId, p);
    }

    function react(LogRecord calldata record)
        external
        override
        onlyServiceProvider
    {
        if (
            record.chainId == BASE_SEPOLIA && record.contractAddress == registry
        ) {
            _requireMigrationBoundary(record);
            _handleRegistryEvent(record);
            return;
        }

        if (
            record.chainId == BASE_SEPOLIA &&
            record.contractAddress == baseOrigin &&
            record.topic0 == TOPIC_EXISTING_ORG_SYNCED
        ) {
            _requireMigrationBoundary(record);
            _handleExistingOrgSynced(record);
            return;
        }

        if (
            record.chainId == BASE_SEPOLIA &&
            record.contractAddress == destination &&
            destination != address(0) &&
            record.topic0 == TOPIC_CALLBACK_ACK
        ) {
            _handleAckEvent(record);
            return;
        }

        if (
            record.chainId == BASE_SEPOLIA && record.contractAddress == treasury
        ) {
            _handleTreasuryEvent(record);
            return;
        }

        _handleOriginEvent(record);
    }

    /// @dev Fail closed for source events until verified migration boundaries
    /// are locked. Bootstrap and governance must share the same source cutoff.
    function _requireMigrationBoundary(LogRecord calldata record) internal view {
        if (!migrationCutoffsLocked) revert MigrationCutoffsNotLocked();
        uint256 minimum = migrationMinimumBlock[record.chainId];
        if (record.blockNumber < minimum) {
            revert HistoricalGovernanceEvent(record.chainId, record.blockNumber, minimum);
        }
    }

    function _handleRegistryEvent(LogRecord calldata record) internal {
        if (record.topic0 == TOPIC_LIFECYCLE_SNAPSHOT) {
            _applyLifecycleSnapshot(record);
        } else if (record.topic0 == TOPIC_REMOTE_SCOPE_AUTHORIZED) {
            _recordRemoteAuthorization(record);
        } else if (record.topic0 == TOPIC_ORIGIN_CONFIGURED) {
            _applyOriginConfiguration(record);
        } else {
            revert InvalidEventData();
        }
    }

    function _applyOriginConfiguration(
        LogRecord calldata record
    ) internal {
        bytes32 orgId = bytes32(record.topic1);
        uint256 chainId = record.topic2;
        address emitter = address(uint160(record.topic3));

        (bool active, uint64 generation) =
            abi.decode(record.data, (bool, uint64));

        _requireSupportedOriginChain(chainId);

        if (
            orgId == bytes32(0) ||
            emitter == address(0) ||
            generation == 0 ||
            record.topic3 != uint256(uint160(emitter))
        ) {
            revert InvalidEventData();
        }

        OriginConfig storage previous =
            orgOrigins[orgId][chainId];

        if (generation < previous.generation) {
            emit StaleOriginConfigurationIgnored(
                orgId,
                chainId,
                generation,
                previous.generation
            );
            return;
        }

        if (generation == previous.generation) {
            if (
                previous.emitter != emitter ||
                previous.active != active
            ) {
                emit ConflictingOriginConfigurationIgnored(
                    orgId,
                    chainId,
                    generation
                );
            }
            return;
        }

        address oldEmitter = previous.emitter;

        if (
            oldEmitter != address(0) &&
            (oldEmitter != emitter || !active)
        ) {
            _updateOriginSubscriptions(
                orgId,
                chainId,
                oldEmitter,
                false
            );
        }

        orgOrigins[orgId][chainId] = OriginConfig({
            emitter: emitter,
            active: active,
            generation: generation
        });

        _updateOriginSubscriptions(
            orgId,
            chainId,
            emitter,
            active
        );

        emit OriginSubscriptionUpdated(
            orgId,
            chainId,
            emitter,
            active
        );
    }

    function _updateOriginSubscriptions(
        bytes32 orgId,
        uint256 chainId,
        address emitter,
        bool active
    ) internal {
        if (
            originSubscribed[orgId][chainId][emitter] ==
            active
        ) {
            return;
        }

        uint256 scopeTopic = chainId == BASE_SEPOLIA
            ? TOPIC_SCOPE_INITIALIZED
            : TOPIC_REMOTE_SCOPE_ACTIVATED;

        uint256[4] memory topics = [
            scopeTopic,
            TOPIC_COMMITMENT_APPROVED,
            TOPIC_MILESTONE_AUTHORIZED,
            TOPIC_COMMITMENT_CANCELLED
        ];

        IReactiveOmniSystem sys =
            IReactiveOmniSystem(SYSTEM);

        for (uint256 i = 0; i < topics.length; i++) {
            if (active) {
                sys.subscribe(
                    chainId,
                    emitter,
                    topics[i],
                    uint256(orgId),
                    IGNORE,
                    IGNORE
                );
            } else {
                sys.unsubscribe(
                    chainId,
                    emitter,
                    topics[i],
                    uint256(orgId),
                    IGNORE,
                    IGNORE
                );
            }
        }

        originSubscribed[orgId][chainId][emitter] =
            active;
    }

    function _recordRemoteAuthorization(
        LogRecord calldata record
    ) internal {
        bytes32 orgId = bytes32(record.topic1);
        uint256 chainId = record.topic2;
        address originContract =
            address(uint160(record.topic3));

        (address scopeAdmin, uint64 scopeEpoch, uint64 generation) =
            abi.decode(record.data, (address, uint64, uint64));

        if (
            orgId == bytes32(0) ||
            originContract == address(0) ||
            scopeAdmin == address(0) ||
            scopeEpoch == 0 ||
            generation == 0 ||
            record.topic3 != uint256(uint160(originContract))
        ) {
            revert InvalidEventData();
        }

        if (
            chainId != ETHEREUM_SEPOLIA &&
            chainId != UNICHAIN_SEPOLIA
        ) {
            revert UnsupportedOriginChain(chainId);
        }

        // A future epoch is not authoritative while an earlier registry
        // epoch is known. Never cache it for later delivery: doing so would
        // permit an A -> B -> A administrator transfer to resurrect an
        // authorization issued before the final transfer.
        // Unknown organizations (epoch 0) may still defer onboarding.
        uint64 knownEpoch = orgEpochs[orgId];
        if (knownEpoch != 0 && scopeEpoch > knownEpoch) {
            emit RemoteAuthorizationDeferred(
                computeRemoteScopeInstanceKey(
                    chainId,
                    originContract,
                    orgId,
                    scopeAdmin,
                    scopeEpoch,
                    generation
                )
            );
            return;
        }

        bytes32 key = computeRemoteScopeInstanceKey(
            chainId,
            originContract,
            orgId,
            scopeAdmin,
            scopeEpoch,
            generation
        );

        if (!remoteAuthorizations[key].exists) {
            remoteAuthorizations[key] = RemoteAuthorization({
                orgId: orgId,
                chainId: chainId,
                originContract: originContract,
                scopeAdmin: scopeAdmin,
                scopeEpoch: scopeEpoch,
                generation: generation,
                exists: true,
                requested: false,
                acknowledged: false
            });

            emit RemoteAuthorizationRecorded(
                key, orgId, chainId
            );
        }

        _tryDispatchRemoteAuthorization(key);
    }

    /// @notice Attempts delivery of a previously recorded authorization.
    /// @dev Initial deferred delivery only. Bounded retry after
    ///      successful dispatch is handled separately.
    function deliverRemoteAuthorization(
        bytes32 key
    ) external {
        _tryDispatchRemoteAuthorization(key);
    }

    /// @notice Retries an unacknowledged remote authorization.
    function retryRemoteAuthorization(
        bytes32 key
    ) external {
        RemoteAuthorization storage a =
            remoteAuthorizations[key];

        if (
            !a.exists ||
            !a.requested ||
            a.acknowledged
        ) {
            revert AuthorizationNotRecoverable();
        }

        if (
            msg.sender != administrator &&
            msg.sender != orgAdmins[a.orgId]
        ) {
            revert AuthorizationRetryUnauthorized();
        }

        if (
            remoteAuthorizationAttempts[key] >=
            MAX_AUTHORIZATION_ATTEMPTS
        ) {
            revert AuthorizationAttemptsExhausted();
        }

        if (
            block.timestamp <
            remoteAuthorizationLastAttempt[key] +
                AUTHORIZATION_RETRY_DELAY
        ) {
            revert AuthorizationRetryTooEarly();
        }

        if (!_isCurrentRemoteAuthorization(a)) {
            revert AuthorizationNotRecoverable();
        }

        if (!hasSufficientOperationalFunding()) {
            emit RemoteAuthorizationDeferred(key);
            return;
        }

        a.requested = false;

        emit RemoteAuthorizationRetryRequested(
            key, msg.sender
        );

        _tryDispatchRemoteAuthorization(key);

        // Preserve eligibility for acknowledgement of an
        // earlier successfully submitted callback.
        a.requested = true;
    }

    /// @notice Renews an exhausted authorization attempt budget.
    /// @dev Does not dispatch a callback or clear prior acknowledgement eligibility.
    function renewRemoteAuthorizationBudget(
        bytes32 key
    ) external {
        if (msg.sender != administrator) {
            revert AuthorizationRetryUnauthorized();
        }

        RemoteAuthorization storage a =
            remoteAuthorizations[key];

        if (!a.exists || a.acknowledged) {
            revert AuthorizationNotRecoverable();
        }

        if (
            remoteAuthorizationAttempts[key] <
            MAX_AUTHORIZATION_ATTEMPTS
        ) {
            revert AuthorizationBudgetNotExhausted();
        }

        if (
            block.timestamp <
            remoteAuthorizationLastAttempt[key] +
                AUTHORIZATION_RETRY_DELAY
        ) {
            revert AuthorizationRetryTooEarly();
        }

        if (!_isCurrentRemoteAuthorization(a)) {
            revert AuthorizationNotRecoverable();
        }

        if (!hasSufficientOperationalFunding()) {
            emit RemoteAuthorizationDeferred(key);
            return;
        }

        remoteAuthorizationAttempts[key] = 0;
        remoteAuthorizationRecoveryCount[key] += 1;

        emit RemoteAuthorizationBudgetRenewed(
            key,
            remoteAuthorizationRecoveryCount[key]
        );
    }

    /// @dev Shared authority validation for remote authorization delivery.
    function _isCurrentRemoteAuthorization(
        RemoteAuthorization storage a
    ) internal view returns (bool) {
        OriginConfig storage cfg =
            orgOrigins[a.orgId][a.chainId];

        return
            a.exists &&
            !lifecycleConflict[a.orgId] &&
            orgActive[a.orgId] &&
            orgAdmins[a.orgId] == a.scopeAdmin &&
            orgEpochs[a.orgId] == a.scopeEpoch &&
            cfg.active &&
            cfg.emitter == a.originContract &&
            cfg.generation == a.generation;
    }

    function _tryDispatchRemoteAuthorization(
        bytes32 key
    ) internal {
        RemoteAuthorization storage a =
            remoteAuthorizations[key];

        if (
            !a.exists ||
            a.acknowledged ||
            a.requested
        ) {
            return;
        }

        if (!_isCurrentRemoteAuthorization(a)) {
            emit RemoteAuthorizationDeferred(key);
            return;
        }

        if (!hasSufficientOperationalFunding()) {
            emit RemoteAuthorizationDeferred(key);
            return;
        }

        bytes memory payload = abi.encodeWithSignature(
            "activateAuthorizedScope(address,bytes32,address,uint64,uint64)",
            address(0),
            a.orgId,
            a.scopeAdmin,
            a.scopeEpoch,
            a.generation
        );

        if (
            remoteAuthorizationAttempts[key] >=
            MAX_AUTHORIZATION_ATTEMPTS
        ) {
            emit RemoteAuthorizationDeferred(key);
            return;
        }

        if (
            remoteAuthorizationAttempts[key] != 0 &&
            block.timestamp <
                remoteAuthorizationLastAttempt[key] +
                    AUTHORIZATION_RETRY_DELAY
        ) {
            emit RemoteAuthorizationDeferred(key);
            return;
        }

        // Count every actual callback request attempt,
        // including requests rejected by the system.
        remoteAuthorizationAttempts[key] += 1;
        remoteAuthorizationLastAttempt[key] =
            block.timestamp;

        a.requested = true;

        try IReactiveOmniSystem(SYSTEM).requestCallbackV_1_0(
            IReactiveOmniSystem.CallbackConfig({
                chainId: a.chainId,
                recipient: a.originContract,
                gasLimit: governanceGasLimit,
                payload: payload
            })
        ) {
            remoteAuthorizationDispatchCount += 1;

            emit RemoteAuthorizationDispatched(
                key,
                a.chainId,
                a.originContract
            );
        } catch {
            a.requested = false;
            emit RemoteAuthorizationDeferred(key);
        }
    }

    function _handleExistingOrgSynced(
        LogRecord calldata record
    ) internal {
        _applyLifecycleSnapshot(record);
    }

    /// @dev Called only through authenticated registry or Base Origin logs.
    function _applyLifecycleSnapshot(
        LogRecord calldata record
    ) internal {
        bytes32 orgId = bytes32(record.topic1);
        address admin = address(uint160(record.topic2));

        (uint64 epoch, bool active) = abi.decode(
            record.data,
            (uint64, bool)
        );

        if (
            orgId == bytes32(0) ||
            admin == address(0) ||
            epoch == 0
        ) {
            revert InvalidEventData();
        }

        uint64 currentEpoch = orgEpochs[orgId];

        if (epoch < currentEpoch) {
            emit StaleLifecycleSnapshotIgnored(
                orgId, epoch, currentEpoch
            );
            return;
        }

        if (epoch == currentEpoch) {
            if (
                orgAdmins[orgId] == admin &&
                orgActive[orgId] == active
            ) {
                emit DuplicateLifecycleSnapshotIgnored(
                    orgId, epoch
                );
            } else {
                lifecycleConflict[orgId] = true;
                emit LifecycleAuthorityQuarantined(orgId, epoch);
                emit ConflictingLifecycleSnapshotIgnored(
                    orgId, epoch
                );
            }
            return;
        }

        if (lifecycleConflict[orgId]) {
            lifecycleConflict[orgId] = false;
            emit LifecycleAuthorityQuarantineCleared(orgId, epoch);
        }
        orgAdmins[orgId] = admin;
        orgEpochs[orgId] = epoch;
        orgActive[orgId] = active;

        emit RegistryOrgSynced(
            orgId, admin, epoch, active
        );

        _reconcilePendingScope(orgId);
    }

    function _handleOriginEvent(LogRecord calldata record) internal {
        _requireSupportedOriginChain(record.chainId);
        bytes32 orgId = bytes32(record.topic1);
        OriginConfig storage cfg = orgOrigins[orgId][record.chainId];
        if (!cfg.active || cfg.emitter != record.contractAddress) {
            revert UnauthorizedOrigin(
                orgId,
                record.chainId,
                record.contractAddress
            );
        }

        if (record.topic0 == TOPIC_REMOTE_SCOPE_ACTIVATED) {
            _requireMigrationBoundary(record);
            _processRemoteScopeActivated(record);
            return;
        }

        if (record.topic0 == TOPIC_SCOPE_INITIALIZED) {
            _requireMigrationBoundary(record);
            if (record.chainId != BASE_SEPOLIA) {
                revert InvalidEventData();
            }
            address scopeAdmin = address(uint160(record.topic2));
            uint64 scopeEpoch = uint64(record.topic3);
            _processScopeInitialized(
                record.chainId,
                record.contractAddress,
                orgId,
                scopeAdmin,
                scopeEpoch
            );
            return;
        }

        if (destination == address(0)) {
            revert DestinationNotConfigured();
        }
        if (lifecycleConflict[orgId]) revert LifecycleAuthorityConflict(orgId);
        if (!orgActive[orgId]) {
            revert OrganizationNotActive(orgId);
        }

        if (record.topic3 != uint256(uint160(record.topic3))) revert InvalidEventData();
        // Migration cutoffs apply to governance actions, not lifecycle and
        // scope bootstrap events. The boundary is inclusive.
        _requireMigrationBoundary(record);

        if (record.topic0 == TOPIC_COMMITMENT_APPROVED) {
            _processApproval(record, orgId);
        } else if (record.topic0 == TOPIC_MILESTONE_AUTHORIZED) {
            _processMilestone(record, orgId);
        } else if (record.topic0 == TOPIC_COMMITMENT_CANCELLED) {
            _processCancellation(record, orgId);
        } else {
            revert InvalidEventData();
        }
    }

    function _processRemoteScopeActivated(
        LogRecord calldata record
    ) internal {
        if (record.chainId == BASE_SEPOLIA) {
            revert InvalidEventData();
        }

        bytes32 orgId = bytes32(record.topic1);
        address scopeAdmin =
            address(uint160(record.topic2));

        uint64 scopeEpoch = uint64(record.topic3);

        uint64 generation =
            abi.decode(record.data, (uint64));

        if (
            scopeAdmin == address(0) ||
            scopeEpoch == 0 ||
            generation == 0 ||
            record.topic2 != uint256(uint160(scopeAdmin)) ||
            record.topic3 != uint256(scopeEpoch)
        ) {
            revert InvalidEventData();
        }

        bytes32 key = computeRemoteScopeInstanceKey(
            record.chainId,
            record.contractAddress,
            orgId,
            scopeAdmin,
            scopeEpoch,
            generation
        );

        RemoteAuthorization storage a =
            remoteAuthorizations[key];

        if (!a.exists || !a.requested) {
            emit UnrequestedScopeIgnored(key);
            return;
        }

        if (!_isCurrentRemoteAuthorization(a)) {
            emit RemoteScopeRejected(
                key,
                orgId,
                scopeEpoch,
                orgEpochs[orgId]
            );
            return;
        }

        if (!a.acknowledged) {
            a.acknowledged = true;
            emit RemoteAuthorizationAcknowledged(key);
        }

        if (scopeStatuses[key] != ScopeStatus.ACTIVATED) {
            scopeStatuses[key] = ScopeStatus.ACTIVATED;

            emit RemoteScopeActivated(
                key,
                orgId,
                scopeAdmin,
                scopeEpoch
            );
        }
    }

    function _processScopeInitialized(
        uint256 chainId,
        address originContract,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch
    ) internal {
        bytes32 key = computeScopeInstanceKey(
            chainId,
            originContract,
            orgId,
            scopeAdmin,
            scopeEpoch
        );
        if (chainId != BASE_SEPOLIA) {
            revert InvalidEventData();
        }

        if (scopeStatuses[key] == ScopeStatus.ACTIVATED) {
            return;
        }

        // Do not activate a Base scope using disputed lifecycle authority.
        // Keep the snapshot pending for a strictly newer registry epoch.
        if (lifecycleConflict[orgId]) {
            scopeStatuses[key] = ScopeStatus.PENDING_REGISTRY_SYNC;
            pendingScopes[orgId] = PendingScope({
                chainId: chainId,
                originContract: originContract,
                scopeAdmin: scopeAdmin,
                scopeEpoch: scopeEpoch,
                exists: true
            });
            emit RemoteScopePending(key, orgId, scopeAdmin, scopeEpoch);
            return;
        }

        uint64 currentEpoch = orgEpochs[orgId];
        if (currentEpoch != 0 && scopeEpoch < currentEpoch) {
            scopeStatuses[key] = ScopeStatus.REJECTED_STALE;
            emit RemoteScopeRejected(key, orgId, scopeEpoch, currentEpoch);
            return;
        }

        if (
            currentEpoch != 0 &&
            orgActive[orgId] &&
            scopeAdmin == orgAdmins[orgId] &&
            scopeEpoch == currentEpoch
        ) {
            scopeStatuses[key] = ScopeStatus.ACTIVATED;
            delete pendingScopes[orgId];
            emit RemoteScopeActivated(key, orgId, scopeAdmin, scopeEpoch);
            return;
        }

        // Registry update delayed or ahead: buffer as PENDING_REGISTRY_SYNC.
        scopeStatuses[key] = ScopeStatus.PENDING_REGISTRY_SYNC;
        pendingScopes[orgId] = PendingScope({
            chainId: chainId,
            originContract: originContract,
            scopeAdmin: scopeAdmin,
            scopeEpoch: scopeEpoch,
            exists: true
        });
        emit RemoteScopePending(key, orgId, scopeAdmin, scopeEpoch);
    }

    function _reconcilePendingScope(bytes32 orgId) internal {
        PendingScope memory p = pendingScopes[orgId];
        if (!p.exists) {
            return;
        }
        _tryPromotePendingScope(orgId, p);
    }

    function _tryPromotePendingScope(bytes32 orgId, PendingScope memory p)
        internal
    {
        if (lifecycleConflict[orgId]) return;
        uint64 currentEpoch = orgEpochs[orgId];
        if (currentEpoch == 0) {
            return;
        }
        bytes32 key = computeScopeInstanceKey(
            p.chainId,
            p.originContract,
            orgId,
            p.scopeAdmin,
            p.scopeEpoch
        );
        if (p.scopeEpoch < currentEpoch || p.scopeAdmin != orgAdmins[orgId]) {
            scopeStatuses[key] = ScopeStatus.REJECTED_STALE;
            delete pendingScopes[orgId];
            emit RemoteScopeRejected(key, orgId, p.scopeEpoch, currentEpoch);
            return;
        }
        if (orgActive[orgId] && p.scopeEpoch == currentEpoch) {
            scopeStatuses[key] = ScopeStatus.ACTIVATED;
            delete pendingScopes[orgId];
            emit RemoteScopeActivated(key, orgId, p.scopeAdmin, p.scopeEpoch);
        }
    }

    function _requireActiveAuthority(
        uint256 chainId,
        address originContract,
        bytes32 orgId,
        address scopeAdmin,
        uint64 scopeEpoch,
        uint64 generation
    ) internal view {
        if (lifecycleConflict[orgId]) revert LifecycleAuthorityConflict(orgId);
        OriginConfig storage cfg = orgOrigins[orgId][chainId];
        if (!cfg.active || cfg.emitter != originContract || generation == 0 || cfg.generation != generation) {
            revert InvalidEventData();
        }
        address authAdmin = orgAdmins[orgId];
        if (scopeAdmin != authAdmin) {
            revert ScopeAdminMismatch(authAdmin, scopeAdmin);
        }
        uint64 authEpoch = orgEpochs[orgId];
        if (scopeEpoch != authEpoch) {
            revert ScopeEpochMismatch(authEpoch, scopeEpoch);
        }
        if (chainId != BASE_SEPOLIA) {
            bytes32 key = computeRemoteScopeInstanceKey(
                chainId,
                originContract,
                orgId,
                scopeAdmin,
                scopeEpoch,
                generation
            );
            if (
                scopeStatuses[key] != ScopeStatus.ACTIVATED ||
                !remoteAuthorizations[key].acknowledged
            ) {
                revert ScopeNotActivated(key);
            }
        }
    }

    struct GovPayloadArgs {
        bytes4 selector;
        uint8 actionType;
        bytes32 orgId;
        address scopeAdmin;
        uint64 scopeEpoch;
        uint64 generation;
        bytes32 commitmentId;
        uint256 chainOrSeq;
        address addrA;
        bytes32 propOrZero;
        address addrB;
        uint256 amount;
        uint256 srcChainId;
        address srcContract;
    }

    function _dispatchGov(GovPayloadArgs memory a) internal {
        bytes32 executionId;
        bytes32 payloadHash;
        bytes memory payload;
        if (a.actionType == ACTION_SETTLE) {
            executionId = keccak256(
                abi.encode(
                    "PACT_EXEC_V2",
                    ACTION_SETTLE,
                    a.srcChainId,
                    a.srcContract,
                    a.orgId,
                    a.scopeEpoch,
                    a.generation,
                    a.commitmentId,
                    a.chainOrSeq
                )
            );
            payloadHash = keccak256(
                abi.encode(
                    "PACT_PAY_V2",
                    ACTION_SETTLE,
                    a.orgId,
                    a.scopeAdmin,
                    a.scopeEpoch,
                    a.generation,
                    a.commitmentId,
                    a.chainOrSeq,
                    a.addrB,
                    a.amount,
                    a.srcChainId,
                    a.srcContract
                )
            );
            // All callback arguments are static ABI words; concatenation preserves their encoding.
            payload = bytes.concat(
                abi.encodeWithSelector(a.selector, address(0), executionId, payloadHash, a.orgId, a.scopeAdmin, a.scopeEpoch, a.generation),
                abi.encode(a.commitmentId,
                a.chainOrSeq,
                a.addrB,
                a.amount,
                a.srcChainId,
                a.srcContract)
            );
        } else if (a.actionType == ACTION_CANCEL) {
            executionId = keccak256(
                abi.encode(
                    "PACT_EXEC_V2",
                    ACTION_CANCEL,
                    a.srcChainId,
                    a.srcContract,
                    a.orgId,
                    a.scopeEpoch,
                    a.generation,
                    a.commitmentId
                )
            );
            payloadHash = keccak256(
                abi.encode(
                    "PACT_PAY_V2",
                    ACTION_CANCEL,
                    a.orgId,
                    a.scopeAdmin,
                    a.scopeEpoch,
                    a.generation,
                    a.commitmentId,
                    a.chainOrSeq,
                    a.addrA,
                    a.propOrZero,
                    a.srcChainId,
                    a.srcContract
                )
            );
            // All callback arguments are static ABI words; concatenation preserves their encoding.
            payload = bytes.concat(
                abi.encodeWithSelector(a.selector, address(0), executionId, payloadHash, a.orgId, a.scopeAdmin, a.scopeEpoch, a.generation),
                abi.encode(a.commitmentId,
                a.chainOrSeq,
                a.addrA,
                a.propOrZero,
                a.srcChainId,
                a.srcContract)
            );
        } else {
            executionId = keccak256(
                abi.encode(
                    "PACT_EXEC_V2",
                    ACTION_APPROVE,
                    a.srcChainId,
                    a.srcContract,
                    a.orgId,
                    a.scopeEpoch,
                    a.generation,
                    a.commitmentId
                )
            );
            payloadHash = keccak256(
                abi.encode(
                    "PACT_PAY_V2",
                    ACTION_APPROVE,
                    a.orgId,
                    a.scopeAdmin,
                    a.scopeEpoch,
                    a.generation,
                    a.commitmentId,
                    a.srcChainId,
                    a.srcContract,
                    a.propOrZero,
                    a.addrB,
                    a.amount
                )
            );
            // All callback arguments are static ABI words; concatenation preserves their encoding.
            payload = bytes.concat(
                abi.encodeWithSelector(a.selector, address(0), executionId, payloadHash, a.orgId, a.scopeAdmin, a.scopeEpoch, a.generation),
                abi.encode(a.commitmentId,
                a.srcChainId,
                a.srcContract,
                a.propOrZero,
                a.addrB,
                a.amount)
            );
        }
        _dispatchCallback(
            executionId,
            payloadHash,
            payload,
            a.orgId,
            a.actionType,
            a.srcChainId,
            governanceGasLimit
        );
        // Immutable snapshot of the authority used to produce the original payload.
        // Do not overwrite it on duplicate source-event delivery.
        if (!governanceDispatchAuthority[executionId].recorded) {
            governanceDispatchAuthority[executionId] = GovernanceDispatchAuthority({
                chainId: a.srcChainId,
                emitter: a.srcContract,
                scopeAdmin: a.scopeAdmin,
                epoch: a.scopeEpoch,
                generation: a.generation,
                recorded: true
            });
        }
    }

    function _processApproval(LogRecord calldata record, bytes32 orgId)
        internal
    {
        bytes32 proposalRef = bytes32(record.topic2);
        address scopeAdmin = address(uint160(record.topic3));
        (uint64 scopeEpoch, uint64 generation, address recipient, uint256 amount, ) = abi.decode(
            record.data,
            (uint64, uint64, address, uint256, address)
        );
        _requireActiveAuthority(
            record.chainId,
            record.contractAddress,
            orgId,
            scopeAdmin,
            scopeEpoch,
            generation
        );

        GovPayloadArgs memory a;
        a.selector = bytes4(keccak256("executeApprove(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,bytes32,address,uint256)"));
        a.actionType = ACTION_APPROVE;
        a.orgId = orgId;
        a.scopeAdmin = scopeAdmin;
        a.scopeEpoch = scopeEpoch;
        a.generation = generation;
        a.commitmentId = keccak256(
            abi.encode(record.chainId, record.contractAddress, orgId, proposalRef)
        );
        a.propOrZero = proposalRef;
        a.addrB = recipient;
        a.amount = amount;
        a.srcChainId = record.chainId;
        a.srcContract = record.contractAddress;
        _dispatchGov(a);
    }

    function _processMilestone(LogRecord calldata record, bytes32 orgId)
        internal
    {
        GovPayloadArgs memory a;
        a.selector = bytes4(keccak256("executeSettle(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,uint256,uint256,address)"));
        a.actionType = ACTION_SETTLE;
        a.orgId = orgId;
        a.commitmentId = bytes32(record.topic2);
        a.scopeAdmin = address(uint160(record.topic3));
        (
            a.scopeEpoch,
            a.generation,
            a.chainOrSeq,
            a.addrB,
            a.amount,
        ) = abi.decode(
                record.data,
                (uint64, uint64, uint256, address, uint256, address)
            );
        _requireActiveAuthority(
            record.chainId,
            record.contractAddress,
            orgId,
            a.scopeAdmin,
            a.scopeEpoch,
            a.generation
        );
        a.srcChainId = record.chainId;
        a.srcContract = record.contractAddress;
        _dispatchGov(a);
    }

    function _processCancellation(LogRecord calldata record, bytes32 orgId)
        internal
    {
        GovPayloadArgs memory a;
        a.selector = bytes4(keccak256("executeCancel(address,bytes32,bytes32,bytes32,address,uint64,uint64,bytes32,uint256,address,bytes32,uint256,address)"));
        a.actionType = ACTION_CANCEL;
        a.orgId = orgId;
        a.commitmentId = bytes32(record.topic2);
        a.scopeAdmin = address(uint160(record.topic3));
        (
            a.scopeEpoch,
            a.generation,
            a.chainOrSeq,
            a.addrA,
            a.propOrZero,
        ) = abi.decode(
                record.data,
                (uint64, uint64, uint256, address, bytes32, address)
            );
        _requireActiveAuthority(
            record.chainId,
            record.contractAddress,
            orgId,
            a.scopeAdmin,
            a.scopeEpoch,
            a.generation
        );
        a.srcChainId = record.chainId;
        a.srcContract = record.contractAddress;
        _dispatchGov(a);
    }

    function _handleTreasuryEvent(LogRecord calldata record) internal {
        if (
            record.topic0 != TOPIC_LIQUIDITY_AVAILABLE &&
            record.topic0 != TOPIC_RECONSIDER_CONTINUATION
        ) {
            revert InvalidEventData();
        }
        if (destination == address(0)) {
            revert DestinationNotConfigured();
        }
        bytes32 orgId = bytes32(record.topic1);
        if (lifecycleConflict[orgId]) revert LifecycleAuthorityConflict(orgId);
        if (!orgActive[orgId]) {
            revert OrganizationNotActive(orgId);
        }

        uint256 batchSize = reconsiderBatchSize;
        bytes32 executionId = keccak256(
            abi.encode(
                "PACT_EXEC_V1",
                ACTION_RECONSIDER,
                BASE_SEPOLIA,
                treasury,
                record.txHash,
                record.logIndex,
                bytes32(0),
                uint256(0)
            )
        );
        bytes32 payloadHash = keccak256(
            abi.encode(
                "PACT_PAY_V1",
                ACTION_RECONSIDER,
                orgId,
                batchSize,
                record.txHash,
                record.logIndex,
                bytes32(0),
                uint256(0)
            )
        );
        bytes memory payload = abi.encodeWithSelector(
            0x37ce20e8,
            address(0),
            executionId,
            payloadHash,
            orgId,
            batchSize,
            record.txHash,
            record.logIndex,
            bytes32(0),
            uint256(0)
        );
        _dispatchCallback(
            executionId,
            payloadHash,
            payload,
            orgId,
            ACTION_RECONSIDER,
            BASE_SEPOLIA,
            reconsiderGasLimit
        );
    }

    function _handleAckEvent(LogRecord calldata record) internal {
        bytes32 executionId = bytes32(record.topic1);
        bytes32 ackPayloadHash = bytes32(record.topic2);
        (uint8 actionType, uint8 resultCode) = abi.decode(
            record.data,
            (uint8, uint8)
        );
        DispatchRecord storage d = _dispatches[executionId];
        if (d.status == DispatchStatus.NONE) {
            emit UnknownExecutionAckIgnored(executionId);
            return;
        }
        if (d.status == DispatchStatus.ACKNOWLEDGED) {
            emit DuplicateAckIgnored(executionId);
            return;
        }
        if (d.payloadHash != ackPayloadHash || d.actionType != actionType) {
            emit ConflictingAckIgnored(
                executionId,
                d.payloadHash,
                ackPayloadHash
            );
            return;
        }
        // Fail closed until M2.04 defines and verifies the receiver result ABI.
        // Existing coordinator tests use 2 as their successful outcome.
        // This provisional allowlist must be reconciled with the actual receiver.
        if (resultCode != 2) {
            emit UnrecognizedAckResultIgnored(executionId, resultCode);
            return;
        }
        d.status = DispatchStatus.ACKNOWLEDGED;
        lineageCompleted[d.rootExecutionId] = true;
        emit CallbackAcknowledged(
            executionId,
            ackPayloadHash,
            actionType,
            resultCode
        );
    }

    /// @notice Resubmit the identical callback after a delivery/acknowledgment timeout.
    /// @dev The execution identity and payload remain unchanged, allowing destination
    /// idempotency to suppress duplicate financial effects if the first call succeeded.
    function retryGovernanceCallback(bytes32 executionId) external {
        _retryGovernanceCallback(executionId, _dispatches[executionId].gasLimit);
    }

    /// @notice Authorized retry with higher callback gas; never alters payload identity.
    function retryGovernanceCallbackWithGas(bytes32 executionId, uint64 gasLimit) external {
        DispatchRecord storage d = _dispatches[executionId];
        if (gasLimit < d.gasLimit || gasLimit > MAX_CALLBACK_GAS_LIMIT)
            revert InvalidGasLimit(gasLimit);
        _retryGovernanceCallback(executionId, gasLimit);
    }

    function _retryGovernanceCallback(bytes32 executionId, uint64 gasLimit) internal {
        DispatchRecord storage d = _dispatches[executionId];
        if (msg.sender != administrator && msg.sender != orgAdmins[d.orgId])
            revert GovernanceRetryUnauthorized();
        if (d.status != DispatchStatus.PENDING || lineageCompleted[d.rootExecutionId])
            revert GovernanceRetryNotAvailable();
        if (d.retries >= MAX_GOVERNANCE_RETRIES)
            revert GovernanceRetryExhausted();
        if (block.timestamp < governanceLastDispatchAt[executionId] + GOVERNANCE_RETRY_DELAY)
            revert GovernanceRetryTooEarly();
        if (lifecycleConflict[d.orgId]) revert LifecycleAuthorityConflict(d.orgId);
        if (!orgActive[d.orgId]) revert OrganizationNotActive(d.orgId);
        if (d.actionType != ACTION_RECONSIDER) {
            GovernanceDispatchAuthority storage authority = governanceDispatchAuthority[executionId];
            OriginConfig storage origin = orgOrigins[d.orgId][authority.chainId];
            if (
                !authority.recorded ||
                orgAdmins[d.orgId] != authority.scopeAdmin ||
                orgEpochs[d.orgId] != authority.epoch ||
                !origin.active ||
                origin.emitter != authority.emitter ||
                origin.generation != authority.generation
            ) revert GovernanceRetryStaleAuthority();
        }
        if (!hasSufficientOperationalFunding()) {
            uint256 debt = IReactiveOmniSystem(SYSTEM).debt(address(this));
            if (debt != 0) revert OutstandingDebtPresent(debt);
            revert InsufficientOperationalReserve(address(this).balance, minOperationalReserve);
        }

        d.retries += 1;
        governanceLastDispatchAt[executionId] = block.timestamp;
        IReactiveOmniSystem(SYSTEM).requestCallbackV_1_0(
            IReactiveOmniSystem.CallbackConfig({
                chainId: BASE_SEPOLIA,
                recipient: destination,
                gasLimit: gasLimit,
                payload: d.payload
            })
        );
        emit GovernanceCallbackRetried(executionId, d.retries);
    }

    function _dispatchCallback(
        bytes32 executionId,
        bytes32 payloadHash,
        bytes memory payload,
        bytes32 orgId,
        uint8 actionType,
        uint256 sourceChainId,
        uint64 gasLimit
    ) internal {
        DispatchRecord storage existing = _dispatches[executionId];
        if (existing.status != DispatchStatus.NONE) {
            emit DuplicateEventIgnored(executionId);
            return;
        }

        uint256 currentDebt = IReactiveOmniSystem(SYSTEM).debt(address(this));
        if (currentDebt != 0) {
            revert OutstandingDebtPresent(currentDebt);
        }
        if (address(this).balance < minOperationalReserve) {
            revert InsufficientOperationalReserve(
                address(this).balance,
                minOperationalReserve
            );
        }

        _dispatches[executionId] = DispatchRecord({
            rootExecutionId: executionId,
            parentExecutionId: bytes32(0),
            payloadHash: payloadHash,
            payload: payload,
            orgId: orgId,
            actionType: actionType,
            gasLimit: gasLimit,
            retries: 0,
            status: DispatchStatus.PENDING
        });
        dispatchCount += 1;
        governanceLastDispatchAt[executionId] = block.timestamp;

        IReactiveOmniSystem(SYSTEM).requestCallbackV_1_0(
            IReactiveOmniSystem.CallbackConfig({
                chainId: BASE_SEPOLIA,
                recipient: destination,
                gasLimit: gasLimit,
                payload: payload
            })
        );

        emit CallbackDispatched(
            executionId,
            payloadHash,
            actionType,
            sourceChainId,
            orgId,
            gasLimit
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
}
