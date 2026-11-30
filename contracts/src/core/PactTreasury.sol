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
/// @notice Authoritative Base Sepolia USDC custody, isolated accounting, atomic reservations, settlement, cancellation and bounded reconsideration (M1.02-M1.05).
contract PactTreasury {
    using SafeERC20Minimal for IERC20Minimal;

    uint256 public constant MAX_RECONSIDER_SCAN = 25;

    uint256 public constant BASE_SEPOLIA = 84532;
    uint256 public constant ETHEREUM_SEPOLIA = 11155111;
    uint256 public constant UNICHAIN_SEPOLIA = 1301;
    address public constant BASE_SEPOLIA_USDC =
        0x036CbD53842c5426634e7929541eC2318f3dCF7e;

    enum CommitmentStatus {
        NONE,
        APPROVED_UNFUNDED,
        FUNDED,
        PARTIALLY_PAID,
        COMPLETED,
        CANCELLED
    }

    struct OrgAccounting {
        uint256 balance;
        uint256 reserved;
        uint256 totalPaid;
        uint256 totalReleased;
    }

    struct Commitment {
        bytes32 commitmentId;
        bytes32 orgId;
        uint256 originChainId;
        address originContract;
        bytes32 proposalRef;
        address recipient;
        uint256 originalAmount;
        uint256 paidAmount;
        uint256 releasedAmount;
        CommitmentStatus status;
        bool wasFunded;
        uint64 createdAt;
        uint64 updatedAt;
    }

    struct MilestoneRecord {
        uint256 amount;
        address recipient;
        bool settled;
        uint64 settledAt;
    }

    struct UnfundedNode {
        bytes32 prev;
        bytes32 next;
        bool queued;
        uint256 sequence;
    }

    struct ReconsiderationState {
        bytes32 head;
        bytes32 tail;
        bytes32 scanCursor;
        uint256 remainingInPass;
        uint256 count;
        uint256 lastSequence;
        uint256 passEndSequence;
        uint256 liquidityVersion;
        uint256 passLiquidityVersion;
        uint256 completedLiquidityVersion;
    }

    IERC20Minimal public immutable usdc;
    IPactOrganizationRegistry public immutable registry;
    address public immutable protocolAdmin;

    address public reactiveGateway;

    uint256 public globalBalance;
    uint256 public globalReserved;

    mapping(bytes32 => OrgAccounting) private _orgAccounting;
    mapping(bytes32 => mapping(bytes32 => Commitment)) private _commitments;
    mapping(bytes32 => ReconsiderationState) private _reconsiderationState;
    mapping(bytes32 => mapping(bytes32 => UnfundedNode)) private _unfundedNodes;

    mapping(bytes32 => mapping(bytes32 => mapping(bytes32 => MilestoneRecord)))
        private _milestones;

    uint256 private _lockStatus = 1;

    error InvalidAddress();
    error InvalidAmount();
    error InvalidProposalRef();
    error InvalidCommitmentId();
    error OrganizationNotActive(bytes32 orgId);
    error UnauthorizedRole(
        bytes32 orgId,
        address caller,
        IPactOrganizationRegistry.OrgRole requiredRole
    );
    error UnauthorizedProtocolAdmin(address caller);
    error GatewayAlreadyConfigured();
    error GatewayMustBeContract(address gateway);
    error UnsupportedOriginChain(uint256 chainId);
    error UnauthorizedOrigin(
        bytes32 orgId,
        uint256 chainId,
        address originContract
    );
    error LocalCallerCannotImpersonateRemoteOrigin(
        uint256 chainId,
        address caller
    );
    error LocalOriginCallerMismatch(address caller, address originContract);
    error ConflictingCommitment(bytes32 orgId, bytes32 commitmentId);
    error InsufficientAvailableFunds(uint256 requested, uint256 available);
    error DepositAmountMismatch(uint256 expected, uint256 actual);
    error TransferAmountMismatch(
        uint256 expected,
        uint256 treasuryDelta,
        uint256 recipientDelta
    );
    error ReentrancyGuardReentrantCall();
    error CustodyDeficit(uint256 recorded, uint256 actual);
    error UnauthorizedCancellationCaller(
        bytes32 orgId,
        address caller
    );
    error UnauthorizedReconsiderationCaller(
        bytes32 orgId,
        address caller
    );

    error UnauthorizedReconsiderationGateway(address caller);
    error GatewayMustUseRemoteReconsideration();

    error InvalidReconsiderationScanLimit(
        uint256 requested,
        uint256 maximum
    );

    error UnauthorizedCancellationGateway(address caller);
    error GatewayMustUseRemoteCancellation();
    error UnauthorizedSettlementGateway(address caller);
    error GatewayMustUseRemoteSettlement();
    error CommitmentNotFound();
    error CommitmentNotFunded();
    error CommitmentAlreadyFinalized();
    error InvalidMilestoneSequence();
    error InvalidBeneficiary();
    error ConflictingMilestone(bytes32 milestoneId);
    error ExceedsOutstanding(uint256 requested, uint256 outstanding);

    event CommitmentCancelled(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId,
        uint256 paidAmount,
        uint256 releasedAmount,
        bool wasFunded
    );

    event CancellationTombstoneRecorded(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId
    );

    event DuplicateCancellationIgnored(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId
    );

    event LateApprovalRejected(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId
    );

    event LiquidityAvailable(
        bytes32 indexed orgId,
        uint256 available
    );

    event CommitmentReconsideredAndFunded(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId,
        uint256 amount,
        uint256 newOrgReserved,
        uint256 newOrgAvailable
    );

    event ReconsiderationBatchProcessed(
        bytes32 indexed orgId,
        uint256 scanned,
        uint256 funded,
        uint256 remainingInPass,
        bool continuationRequired
    );

    event ReconsiderationContinuationRequired(
        bytes32 indexed orgId,
        uint256 remainingInPass,
        uint256 liquidityVersion
    );

    event MilestoneSettled(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId,
        bytes32 indexed milestoneId,
        address beneficiary,
        uint256 amount,
        uint256 outstanding,
        uint8 resultingStatus
    );

    event DuplicateMilestoneIgnored(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId,
        bytes32 indexed milestoneId
    );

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

    event CommitmentApprovedAndFunded(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId,
        uint256 indexed originChainId,
        address originContract,
        bytes32 proposalRef,
        address recipient,
        uint256 amount,
        uint256 newOrgReserved,
        uint256 newOrgAvailable
    );

    event CommitmentApprovedUnfunded(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId,
        uint256 indexed originChainId,
        address originContract,
        bytes32 proposalRef,
        address recipient,
        uint256 amount,
        uint256 currentAvailable
    );

    event DuplicateCommitmentIgnored(
        bytes32 indexed orgId,
        bytes32 indexed commitmentId
    );

    modifier nonReentrant() {
        if (_lockStatus != 1) {
            revert ReentrancyGuardReentrantCall();
        }
        _lockStatus = 2;
        _;
        _lockStatus = 1;
    }

    error UnsupportedTreasuryChain(uint256 chainId);
    error IncorrectUsdcAddress(address supplied);
    error DependencyMustBeContract(address dependency);

    constructor(address usdcAddress, address registryAddress, address admin) {
        if (
            usdcAddress == address(0) ||
            registryAddress == address(0) ||
            admin == address(0)
        ) {
            revert InvalidAddress();
        }

        // Base Sepolia is the authoritative settlement network.
        // Chain 31337 is reserved for local development and testing.
        if (block.chainid == 84532) {
            if (usdcAddress != BASE_SEPOLIA_USDC) {
                revert IncorrectUsdcAddress(usdcAddress);
            }
        } else if (block.chainid != 31337) {
            revert UnsupportedTreasuryChain(block.chainid);
        }

        if (usdcAddress.code.length == 0) {
            revert DependencyMustBeContract(usdcAddress);
        }

        if (registryAddress.code.length == 0) {
            revert DependencyMustBeContract(registryAddress);
        }

        usdc = IERC20Minimal(usdcAddress);
        registry = IPactOrganizationRegistry(registryAddress);
        protocolAdmin = admin;
    }

    /// @notice One-time initialization of the authenticated Reactive destination gateway contract.
    function setReactiveGateway(address gateway) external {
        if (msg.sender != protocolAdmin) {
            revert UnauthorizedProtocolAdmin(msg.sender);
        }
        if (gateway == address(0)) {
            revert InvalidAddress();
        }
        if (gateway.code.length == 0) {
            revert GatewayMustBeContract(gateway);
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

        _notifyLiquidityAvailable(orgId);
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
        if (recipient == address(0) || recipient == address(this)) {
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

        _requireSolventCustody();

        acct.balance -= amount;
        globalBalance -= amount;

        uint256 treasuryBefore = usdc.balanceOf(address(this));
        uint256 recipientBefore = usdc.balanceOf(recipient);

        usdc.safeTransfer(recipient, amount);

        uint256 treasuryAfter = usdc.balanceOf(address(this));
        uint256 recipientAfter = usdc.balanceOf(recipient);

        uint256 treasuryDelta = treasuryBefore - treasuryAfter;
        uint256 recipientDelta = recipientAfter - recipientBefore;
        if (treasuryDelta != amount || recipientDelta != amount) {
            revert TransferAmountMismatch(
                amount,
                treasuryDelta,
                recipientDelta
            );
        }

        _requireSolventCustody();

        emit TreasuryWithdrawn(
            orgId,
            msg.sender,
            recipient,
            amount,
            acct.balance,
            globalBalance
        );
    }

    /// @notice Approves a governance commitment and atomically reserves USDC if available, or queues it as APPROVED_UNFUNDED.
    function approveCommitment(
        bytes32 orgId,
        bytes32 commitmentId,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef,
        address recipient,
        uint256 amount
    ) external nonReentrant returns (uint8 resultingStatus) {
        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }
        if (
            originChainId != BASE_SEPOLIA &&
            originChainId != ETHEREUM_SEPOLIA &&
            originChainId != UNICHAIN_SEPOLIA
        ) {
            revert UnsupportedOriginChain(originChainId);
        }

        if (msg.sender != reactiveGateway || reactiveGateway == address(0)) {
            if (originChainId != BASE_SEPOLIA) {
                revert LocalCallerCannotImpersonateRemoteOrigin(
                    originChainId,
                    msg.sender
                );
            }
            if (
                !registry.checkRole(
                    orgId,
                    msg.sender,
                    IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
                )
            ) {
                revert UnauthorizedRole(
                    orgId,
                    msg.sender,
                    IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
                );
            }
        }

        if (
            msg.sender != reactiveGateway &&
            msg.sender != originContract
        ) {
            revert LocalOriginCallerMismatch(msg.sender, originContract);
        }

        if (!registry.isAuthorizedOrigin(orgId, originChainId, originContract)) {
            revert UnauthorizedOrigin(orgId, originChainId, originContract);
        }
        if (recipient == address(0) || recipient == address(this)) {
            revert InvalidAddress();
        }
        if (amount == 0) {
            revert InvalidAmount();
        }
        if (proposalRef == bytes32(0)) {
            revert InvalidProposalRef();
        }
        if (
            commitmentId !=
            computeCommitmentId(
                originChainId,
                originContract,
                orgId,
                proposalRef
            )
        ) {
            revert InvalidCommitmentId();
        }

        Commitment storage existing = _commitments[orgId][commitmentId];

        // A cancellation-before-approval tombstone has no
        // original amount or beneficiary. It must never fund.
        if (
            existing.status == CommitmentStatus.CANCELLED &&
            existing.originalAmount == 0
        ) {
            emit LateApprovalRejected(orgId, commitmentId);
            return uint8(CommitmentStatus.CANCELLED);
        }

        if (existing.status != CommitmentStatus.NONE) {
            if (
                existing.originChainId == originChainId &&
                existing.originContract == originContract &&
                existing.proposalRef == proposalRef &&
                existing.recipient == recipient &&
                existing.originalAmount == amount
            ) {
                emit DuplicateCommitmentIgnored(orgId, commitmentId);
                return uint8(existing.status);
            }
            revert ConflictingCommitment(orgId, commitmentId);
        }

        OrgAccounting storage acct = _orgAccounting[orgId];
        uint256 available = acct.balance - acct.reserved;
        uint64 nowTs = uint64(block.timestamp);

        if (available >= amount) {
            _requireSolventCustody();
            acct.reserved += amount;
            globalReserved += amount;

            _commitments[orgId][commitmentId] = Commitment({
                commitmentId: commitmentId,
                orgId: orgId,
                originChainId: originChainId,
                originContract: originContract,
                proposalRef: proposalRef,
                recipient: recipient,
                originalAmount: amount,
                paidAmount: 0,
                releasedAmount: 0,
                status: CommitmentStatus.FUNDED,
                wasFunded: true,
                createdAt: nowTs,
                updatedAt: nowTs
            });

            emit CommitmentApprovedAndFunded(
                orgId,
                commitmentId,
                originChainId,
                originContract,
                proposalRef,
                recipient,
                amount,
                acct.reserved,
                acct.balance - acct.reserved
            );
            return uint8(CommitmentStatus.FUNDED);
        } else {
            _commitments[orgId][commitmentId] = Commitment({
                commitmentId: commitmentId,
                orgId: orgId,
                originChainId: originChainId,
                originContract: originContract,
                proposalRef: proposalRef,
                recipient: recipient,
                originalAmount: amount,
                paidAmount: 0,
                releasedAmount: 0,
                status: CommitmentStatus.APPROVED_UNFUNDED,
                wasFunded: false,
                createdAt: nowTs,
                updatedAt: nowTs
            });

            _enqueueUnfunded(orgId, commitmentId);

            emit CommitmentApprovedUnfunded(
                orgId,
                commitmentId,
                originChainId,
                originContract,
                proposalRef,
                recipient,
                amount,
                available
            );
            return uint8(CommitmentStatus.APPROVED_UNFUNDED);
        }
    }


    /// @notice Settles a milestone through an authorized local verifier.
    /// @dev Local and remote settlement share the same financial engine and replay protection.
    function settleMilestone(
        bytes32 orgId,
        bytes32 commitmentId,
        uint256 milestoneSequence,
        address beneficiary,
        uint256 amount
    ) external nonReentrant returns (uint8 resultingStatus) {
        if (msg.sender == reactiveGateway) {
            revert GatewayMustUseRemoteSettlement();
        }

        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }

        if (
            !registry.checkRole(
                orgId,
                msg.sender,
                IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
            )
        ) {
            revert UnauthorizedRole(
                orgId,
                msg.sender,
                IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
            );
        }

        return _settleMilestone(
            orgId,
            commitmentId,
            milestoneSequence,
            beneficiary,
            amount
        );
    }

    /// @notice Settle through the configured Reactive gateway.
    /// @dev M2 gateway must authenticate the actual source instruction
    /// before forwarding these origin fields.
    function settleRemoteMilestone(
        bytes32 orgId,
        bytes32 commitmentId,
        uint256 milestoneSequence,
        address beneficiary,
        uint256 amount,
        uint256 sourceChainId,
        address sourceContract
    ) external nonReentrant returns (uint8 resultingStatus) {
        if (
            reactiveGateway == address(0) ||
            msg.sender != reactiveGateway
        ) {
            revert UnauthorizedSettlementGateway(msg.sender);
        }

        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }

        if (
            sourceChainId != BASE_SEPOLIA &&
            sourceChainId != ETHEREUM_SEPOLIA &&
            sourceChainId != UNICHAIN_SEPOLIA
        ) {
            revert UnsupportedOriginChain(sourceChainId);
        }

        if (
            !registry.isAuthorizedOrigin(
                orgId,
                sourceChainId,
                sourceContract
            )
        ) {
            revert UnauthorizedOrigin(
                orgId,
                sourceChainId,
                sourceContract
            );
        }

        return _settleMilestone(
            orgId,
            commitmentId,
            milestoneSequence,
            beneficiary,
            amount
        );
    }

    function _settleMilestone(
        bytes32 orgId,
        bytes32 commitmentId,
        uint256 milestoneSequence,
        address beneficiary,
        uint256 amount
    ) internal returns (uint8 resultingStatus) {
        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }

        Commitment storage c = _commitments[orgId][commitmentId];

        if (c.status == CommitmentStatus.NONE) {
            revert CommitmentNotFound();
        }

        if (milestoneSequence == 0) {
            revert InvalidMilestoneSequence();
        }

        bytes32 milestoneId = computeMilestoneId(
            commitmentId,
            milestoneSequence
        );

        MilestoneRecord storage m =
            _milestones[orgId][commitmentId][milestoneId];

        // Replay checks precede terminal-state checks.
        if (m.settled) {
            if (m.recipient != beneficiary || m.amount != amount) {
                revert ConflictingMilestone(milestoneId);
            }

            emit DuplicateMilestoneIgnored(
                orgId,
                commitmentId,
                milestoneId
            );

            return uint8(c.status);
        }

        if (
            c.status == CommitmentStatus.COMPLETED ||
            c.status == CommitmentStatus.CANCELLED
        ) {
            revert CommitmentAlreadyFinalized();
        }

        if (
            c.status != CommitmentStatus.FUNDED &&
            c.status != CommitmentStatus.PARTIALLY_PAID
        ) {
            revert CommitmentNotFunded();
        }

        if (
            beneficiary == address(0) ||
            beneficiary == address(this) ||
            beneficiary != c.recipient
        ) {
            revert InvalidBeneficiary();
        }

        if (amount == 0) {
            revert InvalidAmount();
        }

        uint256 outstanding =
            c.originalAmount - c.paidAmount - c.releasedAmount;

        if (amount > outstanding) {
            revert ExceedsOutstanding(amount, outstanding);
        }

        _requireSolventCustody();

        OrgAccounting storage acct = _orgAccounting[orgId];

        // Effects before external token interaction.
        acct.balance -= amount;
        acct.reserved -= amount;
        acct.totalPaid += amount;

        globalBalance -= amount;
        globalReserved -= amount;

        c.paidAmount += amount;
        c.updatedAt = uint64(block.timestamp);

        uint256 remaining = outstanding - amount;

        c.status = remaining == 0
            ? CommitmentStatus.COMPLETED
            : CommitmentStatus.PARTIALLY_PAID;

        m.amount = amount;
        m.recipient = beneficiary;
        m.settled = true;
        m.settledAt = uint64(block.timestamp);

        _transferExact(beneficiary, amount);
        _requireSolventCustody();

        emit MilestoneSettled(
            orgId,
            commitmentId,
            milestoneId,
            beneficiary,
            amount,
            remaining,
            uint8(c.status)
        );

        return uint8(c.status);
    }

    /// @dev Local cancellation authority is isolated per organization.
    /// The Reactive gateway cannot use this local authorization path.
    /// @notice Cancel a commitment using local organization authority.
    function cancelCommitment(
        bytes32 orgId,
        bytes32 commitmentId,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef
    ) external nonReentrant returns (uint8) {
        _authorizeLocalCancellation(orgId);

        return _cancelCommitment(
            orgId,
            commitmentId,
            originChainId,
            originContract,
            proposalRef
        );
    }

    /// @notice Cancel through the authenticated Reactive gateway.
    /// @dev M2 must authenticate the actual instruction and authority.
    function cancelRemoteCommitment(
        bytes32 orgId,
        bytes32 commitmentId,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef,
        uint256 sourceChainId,
        address sourceContract
    ) external nonReentrant returns (uint8) {
        _authorizeRemoteCancellation(
            orgId,
            sourceChainId,
            sourceContract
        );

        return _cancelCommitment(
            orgId,
            commitmentId,
            originChainId,
            originContract,
            proposalRef
        );
    }

    function _cancelCommitment(
        bytes32 orgId,
        bytes32 commitmentId,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef
    ) internal returns (uint8) {
        _validateCancellationIdentity(
            orgId,
            commitmentId,
            originChainId,
            originContract,
            proposalRef
        );

        Commitment storage c =
            _commitments[orgId][commitmentId];

        if (c.status == CommitmentStatus.NONE) {
            if (
                !registry.isAuthorizedOrigin(
                    orgId,
                    originChainId,
                    originContract
                )
            ) {
                revert UnauthorizedOrigin(
                    orgId,
                    originChainId,
                    originContract
                );
            }

            c.commitmentId = commitmentId;
            c.orgId = orgId;
            c.originChainId = originChainId;
            c.originContract = originContract;
            c.proposalRef = proposalRef;
            c.status = CommitmentStatus.CANCELLED;
            c.createdAt = uint64(block.timestamp);
            c.updatedAt = uint64(block.timestamp);

            emit CancellationTombstoneRecorded(
                orgId,
                commitmentId
            );

            return uint8(CommitmentStatus.CANCELLED);
        }

        if (c.status == CommitmentStatus.CANCELLED) {
            emit DuplicateCancellationIgnored(
                orgId,
                commitmentId
            );

            return uint8(c.status);
        }

        if (c.status == CommitmentStatus.COMPLETED) {
            revert CommitmentAlreadyFinalized();
        }

        OrgAccounting storage acct =
            _orgAccounting[orgId];

        uint256 released;

        if (c.status == CommitmentStatus.APPROVED_UNFUNDED) {
            _unlinkUnfunded(orgId, commitmentId);
        } else {
            released =
                c.originalAmount -
                c.paidAmount -
                c.releasedAmount;

            acct.reserved -= released;
            globalReserved -= released;

            acct.totalReleased += released;
            c.releasedAmount += released;
        }

        c.status = CommitmentStatus.CANCELLED;
        c.updatedAt = uint64(block.timestamp);

        emit CommitmentCancelled(
            orgId,
            commitmentId,
            c.paidAmount,
            released,
            c.wasFunded
        );

        if (
            released > 0 &&
            _reconsiderationState[orgId].count > 0
        ) {
            _notifyLiquidityAvailable(orgId);
        }

        return uint8(c.status);
    }

    function _authorizeLocalCancellation(
        bytes32 orgId
    ) internal view {
        if (msg.sender == reactiveGateway) {
            revert GatewayMustUseRemoteCancellation();
        }

        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }

        bool isAdmin = registry.checkRole(
            orgId,
            msg.sender,
            IPactOrganizationRegistry.OrgRole.ORG_ADMIN
        );

        if (isAdmin) {
            return;
        }

        bool isExecutor = registry.checkRole(
            orgId,
            msg.sender,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );

        if (
            !isExecutor ||
            !registry.isAuthorizedOrigin(
                orgId,
                BASE_SEPOLIA,
                msg.sender
            )
        ) {
            revert UnauthorizedCancellationCaller(
                orgId,
                msg.sender
            );
        }
    }

    /// @dev M2 must authenticate the actual cancellation instruction
    /// and its action-specific authority before forwarding it.
    function _authorizeRemoteCancellation(
        bytes32 orgId,
        uint256 sourceChainId,
        address sourceContract
    ) internal view {
        if (
            reactiveGateway == address(0) ||
            msg.sender != reactiveGateway
        ) {
            revert UnauthorizedCancellationGateway(msg.sender);
        }

        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }

        if (
            sourceChainId != BASE_SEPOLIA &&
            sourceChainId != ETHEREUM_SEPOLIA &&
            sourceChainId != UNICHAIN_SEPOLIA
        ) {
            revert UnsupportedOriginChain(sourceChainId);
        }

        if (
            !registry.isAuthorizedOrigin(
                orgId,
                sourceChainId,
                sourceContract
            )
        ) {
            revert UnauthorizedOrigin(
                orgId,
                sourceChainId,
                sourceContract
            );
        }
    }

    /// @dev Validate the original proposal identity independently
    /// of the source issuing the cancellation instruction.
    function _validateCancellationIdentity(
        bytes32 orgId,
        bytes32 commitmentId,
        uint256 originChainId,
        address originContract,
        bytes32 proposalRef
    ) internal pure {
        if (
            originChainId != BASE_SEPOLIA &&
            originChainId != ETHEREUM_SEPOLIA &&
            originChainId != UNICHAIN_SEPOLIA
        ) {
            revert UnsupportedOriginChain(originChainId);
        }

        if (originContract == address(0)) {
            revert InvalidAddress();
        }

        if (proposalRef == bytes32(0)) {
            revert InvalidProposalRef();
        }

        if (
            commitmentId != computeCommitmentId(
                originChainId,
                originContract,
                orgId,
                proposalRef
            )
        ) {
            revert InvalidCommitmentId();
        }
    }

    /// @notice Authorized local reconsideration and recovery.
    function reconsiderCommitments(
        bytes32 orgId,
        uint256 maxScan
    ) external nonReentrant returns (
        uint256 scanned,
        uint256 funded,
        bool continuationRequired
    ) {
        _authorizeLocalReconsideration(orgId);
        _validateReconsiderationScanLimit(maxScan);

        return _reconsiderCommitments(orgId, maxScan);
    }

    /// @notice Reconsideration through the configured Reactive gateway.
    /// @dev M2 must authenticate the originating instruction.
    function reconsiderRemoteCommitments(
        bytes32 orgId,
        uint256 maxScan
    ) external nonReentrant returns (
        uint256 scanned,
        uint256 funded,
        bool continuationRequired
    ) {
        _authorizeRemoteReconsideration(orgId);
        _validateReconsiderationScanLimit(maxScan);

        _requireSolventCustody();

        ReconsiderationState storage state =
            _reconsiderationState[orgId];

        if (
            state.remainingInPass == 0 &&
            state.liquidityVersion <=
                state.completedLiquidityVersion
        ) {
            return (0, 0, false);
        }

        return _reconsiderCommitments(orgId, maxScan);
    }

    function _reconsiderCommitments(
        bytes32 orgId,
        uint256 maxScan
    ) internal returns (
        uint256 scanned,
        uint256 funded,
        bool continuationRequired
    ) {
        _requireSolventCustody();

        ReconsiderationState storage state =
            _reconsiderationState[orgId];

        OrgAccounting storage acct =
            _orgAccounting[orgId];

        if (
            state.count == 0 ||
            acct.balance == acct.reserved
        ) {
            _finishReconsiderationPass(orgId);
        } else if (state.remainingInPass == 0) {
            state.scanCursor = state.head;
            state.remainingInPass = state.count;
            state.passEndSequence = state.lastSequence;
            state.passLiquidityVersion =
                state.liquidityVersion;
        }

        while (
            scanned < maxScan &&
            state.remainingInPass > 0 &&
            acct.balance > acct.reserved
        ) {
            bytes32 id = state.scanCursor;

            UnfundedNode storage node =
                _unfundedNodes[orgId][id];

            Commitment storage c =
                _commitments[orgId][id];

            assert(id != bytes32(0));
            assert(node.queued);
            assert(node.sequence <= state.passEndSequence);
            assert(
                c.status ==
                CommitmentStatus.APPROVED_UNFUNDED
            );

            scanned += 1;

            bool eligible =
                registry.isAuthorizedOrigin(
                    orgId,
                    c.originChainId,
                    c.originContract
                ) &&
                c.originalAmount <=
                    acct.balance - acct.reserved;

            if (eligible) {
                _fundReconsideredCommitment(orgId, id);

                funded += 1;

                // Unlink owns the cursor advancement
                // and remaining-count decrement.
            } else {
                state.scanCursor = node.next;
                state.remainingInPass -= 1;
            }
        }

        if (
            state.remainingInPass == 0 ||
            state.count == 0 ||
            acct.balance == acct.reserved
        ) {
            _finishReconsiderationPass(orgId);
        }

        continuationRequired =
            state.count > 0 &&
            acct.balance > acct.reserved &&
            (
                state.remainingInPass > 0 ||
                state.liquidityVersion >
                    state.completedLiquidityVersion
            );

        _requireSolventCustody();

        emit ReconsiderationBatchProcessed(
            orgId,
            scanned,
            funded,
            state.remainingInPass,
            continuationRequired
        );

        if (continuationRequired) {
            emit ReconsiderationContinuationRequired(
                orgId,
                state.remainingInPass,
                state.liquidityVersion
            );
        }
    }

    function _fundReconsideredCommitment(
        bytes32 orgId,
        bytes32 commitmentId
    ) internal {
        Commitment storage c =
            _commitments[orgId][commitmentId];

        OrgAccounting storage acct =
            _orgAccounting[orgId];

        uint256 amount = c.originalAmount;

        assert(
            c.status ==
            CommitmentStatus.APPROVED_UNFUNDED
        );

        assert(!c.wasFunded);
        assert(c.paidAmount == 0);
        assert(c.releasedAmount == 0);
        assert(amount > 0);
        assert(amount <= acct.balance - acct.reserved);

        acct.reserved += amount;
        globalReserved += amount;

        c.wasFunded = true;
        c.status = CommitmentStatus.FUNDED;
        c.updatedAt = uint64(block.timestamp);

        _unlinkUnfunded(orgId, commitmentId);

        emit CommitmentReconsideredAndFunded(
            orgId,
            commitmentId,
            amount,
            acct.reserved,
            acct.balance - acct.reserved
        );
    }

    function _finishReconsiderationPass(
        bytes32 orgId
    ) internal {
        ReconsiderationState storage state =
            _reconsiderationState[orgId];

        OrgAccounting storage acct =
            _orgAccounting[orgId];

        if (
            state.count == 0 ||
            acct.balance == acct.reserved
        ) {
            state.completedLiquidityVersion =
                state.liquidityVersion;
        } else if (
            state.passLiquidityVersion >
            state.completedLiquidityVersion
        ) {
            state.completedLiquidityVersion =
                state.passLiquidityVersion;
        }

        state.remainingInPass = 0;
        state.passEndSequence = 0;
        state.passLiquidityVersion = 0;
        state.scanCursor = state.head;
    }

    function _authorizeLocalReconsideration(
        bytes32 orgId
    ) internal view {
        if (msg.sender == reactiveGateway) {
            revert GatewayMustUseRemoteReconsideration();
        }

        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }

        bool isAdmin = registry.checkRole(
            orgId,
            msg.sender,
            IPactOrganizationRegistry.OrgRole.ORG_ADMIN
        );

        bool isManager = registry.checkRole(
            orgId,
            msg.sender,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );

        bool isExecutor =
            registry.checkRole(
                orgId,
                msg.sender,
                IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
            ) &&
            registry.isAuthorizedOrigin(
                orgId,
                BASE_SEPOLIA,
                msg.sender
            );

        if (!isAdmin && !isManager && !isExecutor) {
            revert UnauthorizedReconsiderationCaller(
                orgId,
                msg.sender
            );
        }
    }

    function _authorizeRemoteReconsideration(
        bytes32 orgId
    ) internal view {
        if (
            reactiveGateway == address(0) ||
            msg.sender != reactiveGateway
        ) {
            revert UnauthorizedReconsiderationGateway(
                msg.sender
            );
        }

        if (!registry.isActiveOrg(orgId)) {
            revert OrganizationNotActive(orgId);
        }
    }

    function _validateReconsiderationScanLimit(
        uint256 maxScan
    ) internal pure {
        if (
            maxScan == 0 ||
            maxScan > MAX_RECONSIDER_SCAN
        ) {
            revert InvalidReconsiderationScanLimit(
                maxScan,
                MAX_RECONSIDER_SCAN
            );
        }
    }

    /// @dev Records a new liquidity opportunity for queued commitments.
    /// Does not reserve funds or execute reconsideration itself.
    function _notifyLiquidityAvailable(bytes32 orgId) internal {
        ReconsiderationState storage state =
            _reconsiderationState[orgId];

        if (state.count == 0) {
            return;
        }

        OrgAccounting storage acct = _orgAccounting[orgId];
        uint256 available = acct.balance - acct.reserved;

        if (available == 0) {
            return;
        }

        state.liquidityVersion += 1;

        emit LiquidityAvailable(orgId, available);
    }

    /// @dev Constant-time removal preserving queue order,
    /// active-pass progress and unprocessed liquidity versions.
    function _unlinkUnfunded(
        bytes32 orgId,
        bytes32 commitmentId
    ) internal {
        UnfundedNode storage node =
            _unfundedNodes[orgId][commitmentId];

        if (!node.queued) {
            return;
        }

        ReconsiderationState storage state =
            _reconsiderationState[orgId];

        bytes32 prev = node.prev;
        bytes32 next = node.next;

        if (prev == bytes32(0)) {
            state.head = next;
        } else {
            _unfundedNodes[orgId][prev].next = next;
        }

        if (next == bytes32(0)) {
            state.tail = prev;
        } else {
            _unfundedNodes[orgId][next].prev = prev;
        }

        // Determine whether this node belongs to the
        // unprocessed portion of the active pass.
        bool pendingInPass =
            state.remainingInPass > 0 &&
            state.scanCursor != bytes32(0) &&
            node.sequence >=
                _unfundedNodes[orgId][state.scanCursor].sequence &&
            node.sequence <= state.passEndSequence;

        if (pendingInPass) {
            state.remainingInPass -= 1;
        }

        if (state.scanCursor == commitmentId) {
            state.scanCursor = next;
        }

        delete _unfundedNodes[orgId][commitmentId];

        state.count -= 1;

        if (state.count == 0) {
            state.head = bytes32(0);
            state.tail = bytes32(0);

            _finishReconsiderationPass(orgId);
        } else if (state.remainingInPass == 0) {
            // Finalize cursor and liquidity metadata together.
            // Preserve any newer, unprocessed liquidity version.
            _finishReconsiderationPass(orgId);
        }
    }

    function _transferExact(
        address recipient,
        uint256 amount
    ) internal {
        uint256 treasuryBefore = usdc.balanceOf(address(this));
        uint256 recipientBefore = usdc.balanceOf(recipient);

        usdc.safeTransfer(recipient, amount);

        uint256 treasuryAfter = usdc.balanceOf(address(this));
        uint256 recipientAfter = usdc.balanceOf(recipient);

        uint256 treasuryDelta = treasuryBefore >= treasuryAfter
            ? treasuryBefore - treasuryAfter
            : 0;

        uint256 recipientDelta = recipientAfter >= recipientBefore
            ? recipientAfter - recipientBefore
            : 0;

        if (treasuryDelta != amount || recipientDelta != amount) {
            revert TransferAmountMismatch(
                amount,
                treasuryDelta,
                recipientDelta
            );
        }
    }

    function _requireSolventCustody() internal view {
        uint256 actual = usdc.balanceOf(address(this));

        if (actual < globalBalance) {
            revert CustodyDeficit(globalBalance, actual);
        }
    }

    function custodyDeficit() external view returns (uint256) {
        uint256 actual = usdc.balanceOf(address(this));

        return globalBalance > actual
            ? globalBalance - actual
            : 0;
    }

    function computeMilestoneId(
        bytes32 commitmentId,
        uint256 milestoneSequence
    ) public pure returns (bytes32) {
        return keccak256(
            abi.encode(commitmentId, milestoneSequence)
        );
    }

    function getMilestone(
        bytes32 orgId,
        bytes32 commitmentId,
        bytes32 milestoneId
    ) external view returns (MilestoneRecord memory) {
        return _milestones[orgId][commitmentId][milestoneId];
    }

    function _enqueueUnfunded(bytes32 orgId, bytes32 commitmentId) internal {
        UnfundedNode storage node = _unfundedNodes[orgId][commitmentId];
        if (node.queued) {
            return;
        }

        ReconsiderationState storage state = _reconsiderationState[orgId];
        node.queued = true;
        node.prev = state.tail;
        node.next = bytes32(0);

        state.lastSequence += 1;
        node.sequence = state.lastSequence;

        if (state.tail != bytes32(0)) {
            _unfundedNodes[orgId][state.tail].next = commitmentId;
        } else {
            state.head = commitmentId;
            state.scanCursor = commitmentId;
        }

        state.tail = commitmentId;
        state.count += 1;
    }

    /// @notice Computes the canonical commitment ID for an origin governance instruction.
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

    /// @notice Returns stored commitment details for `orgId` and `commitmentId`.
    function getCommitment(
        bytes32 orgId,
        bytes32 commitmentId
    )
        external
        view
        returns (
            address recipient,
            uint256 originalAmount,
            uint256 paidAmount,
            uint256 outstandingAmount,
            uint256 releasedAmount,
            uint8 status,
            bool wasFunded
        )
    {
        Commitment storage c = _commitments[orgId][commitmentId];
        recipient = c.recipient;
        originalAmount = c.originalAmount;
        paidAmount = c.paidAmount;
        releasedAmount = c.releasedAmount;
        status = uint8(c.status);
        wasFunded = c.wasFunded;
        outstandingAmount = c.wasFunded
            ? c.originalAmount - c.paidAmount - c.releasedAmount
            : 0;
    }

    /// @notice Returns the ordered reconsideration queue state for `orgId`.
    /// @dev Scans in insertion order but may skip ineligible or unaffordable commitments.
    function getReconsiderationState(
        bytes32 orgId
    ) external view returns (ReconsiderationState memory) {
        return _reconsiderationState[orgId];
    }

    /// @notice Returns true if `commitmentId` is currently queued in `orgId`'s unfunded queue.
    function isQueuedUnfunded(
        bytes32 orgId,
        bytes32 commitmentId
    ) external view returns (bool) {
        return _unfundedNodes[orgId][commitmentId].queued;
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
