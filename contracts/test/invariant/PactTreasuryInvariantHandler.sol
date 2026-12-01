// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";
import {PactTreasury} from "../../src/core/PactTreasury.sol";
import {
    IPactOrganizationRegistry
} from "../../src/interfaces/IPactOrganizationRegistry.sol";
import {SafeERC20Minimal} from "../../src/interfaces/IERC20Minimal.sol";
import {TestUSDCFixture} from "../fixtures/TestUSDCFixture.sol";

interface VmInvariant {
    function prank(address) external;
    function load(address, bytes32) external view returns (bytes32);
}

/// @title GatewayStub
/// @notice Minimal contract address for PactTreasury.setReactiveGateway in local invariant testing.
contract GatewayStub {
    function isGateway() external pure returns (bool) {
        return true;
    }
}

/// @title PactTreasuryInvariantHandler
/// @notice Independent stateful fuzz handler with array-based reconsideration oracle, strict revert classification,
///         conflicting milestone replay, token-failure injection, and complete atomicity snapshots.
contract PactTreasuryInvariantHandler {
    VmInvariant private constant vm =
        VmInvariant(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    uint256 public constant BASE_SEPOLIA = 84532;
    uint256 public constant ETHEREUM_SEPOLIA = 11155111;
    uint256 public constant UNICHAIN_SEPOLIA = 1301;
    uint256 public constant MAX_UNIT = 100_000_000; // 100 USDC
    uint256 public constant MAX_RECONSIDER_SCAN = 25;

    struct GhostOrg {
        uint256 balance;
        uint256 reserved;
        uint256 totalPaid;
        uint256 totalReleased;
        bool active;
        bool managerActive;
        bool executorActive;
        bool verifierActive;
        bool baseOriginActive;
        bool ethOriginActive;
        bool uniOriginActive;
    }

    struct GhostCommitment {
        bool exists;
        bool wasFunded;
        bool cancelled;
        bool tombstone;
        uint256 originChainId;
        address originContract;
        bytes32 proposalRef;
        address recipient;
        uint256 originalAmount;
        uint256 paidAmount;
        uint256 releasedAmount;
        uint256 lastMilestoneSeq;
    }

    struct GhostMilestone {
        bool settled;
        address beneficiary;
        uint256 amount;
    }

    struct RefQueueState {
        bytes32[] queue;
        uint256 cursorIdx;
        uint256 remainingInPass;
        uint256 lastSeq;
        uint256 passEndSeq;
        uint256 liquidityVersion;
        uint256 passLiquidityVersion;
        uint256 completedLiquidityVersion;
    }

    struct OpCounter {
        uint256 succeeded;
        uint256 expectedRejected;
        uint256 unexpectedFailed;
        uint256 idempotentNoOp;
    }

    struct StateSnapshot {
        uint256 orgBalance;
        uint256 orgReserved;
        uint256 orgPaid;
        uint256 orgReleased;
        uint256 otherOrgBalance;
        uint256 otherOrgReserved;
        uint256 otherOrgPaid;
        uint256 otherOrgReleased;
        uint256 globalBalance;
        uint256 globalReserved;
        uint256 treasuryUsdc;
        uint256 beneficiaryUsdc;
        address commitmentRecipient;
        uint256 commitmentOriginal;
        uint256 commitmentOutstanding;
        bool commitmentWasFunded;
        uint8 commitmentStatus;
        uint256 commitmentPaid;
        uint256 commitmentReleased;
        bool milestoneSettled;
        uint256 milestoneAmount;
        address milestoneBeneficiary;
        bytes32 nodePrev;
        bytes32 nodeNext;
        bool nodeQueued;
        uint256 nodeSequence;
        bytes32 queueHead;
        bytes32 queueTail;
        bytes32 scanCursor;
        uint256 queueCount;
        uint256 remainingInPass;
        uint256 lastSequence;
        uint256 passEndSequence;
        uint256 liquidityVersion;
        uint256 passLiquidityVersion;
        uint256 completedLiquidityVersion;
    }

    TestUSDCFixture public immutable usdc;
    PactOrganizationRegistry public immutable registry;
    PactTreasury public immutable treasury;
    GatewayStub public immutable gateway;

    address public constant PROTOCOL_ADMIN = address(0x1111);
    address public constant DEPOSITOR = address(0xD001);
    address public constant ATTACKER = address(0xDEAD);
    address public constant DEFICIT_SINK = address(0xBEEF01);

    bytes32[2] public orgIds;
    address[2] public admins;
    address[2] public managers;
    address[2] public verifiers;
    address[2] public baseOrigins;
    address[2] public ethOrigins;
    address[2] public uniOrigins;
    address[3] public beneficiaries;

    uint256 public ghostGlobalBalance;
    uint256 public ghostGlobalReserved;
    uint256 public ghostUnsolicitedCustody;
    uint256 public ghostExternalDeficit;
    bool public tokenFailTransfer;
    bool public tokenFailTransferFrom;

    mapping(bytes32 => GhostOrg) public ghostOrgs;
    mapping(bytes32 => bytes32[]) public orgCommitmentIds;
    mapping(bytes32 => mapping(bytes32 => GhostCommitment))
        public ghostCommitments;
    mapping(bytes32 => mapping(bytes32 => mapping(uint256 => GhostMilestone)))
        public ghostMilestones;
    mapping(bytes32 => uint256) public orgProposalNonce;

    mapping(bytes32 => RefQueueState) private _refQueues;
    mapping(bytes32 => mapping(bytes32 => uint256)) public refNodeSeq;

    // Operation coverage counters
    OpCounter public opDeposit;
    OpCounter public opWithdraw;
    OpCounter public opApproveFunded;
    OpCounter public opApproveUnfunded;
    OpCounter public opSettlePartial;
    OpCounter public opSettleComplete;
    OpCounter public opCancelFunded;
    OpCounter public opCancelUnfunded;
    OpCounter public opCancelTombstone;
    OpCounter public opReconsiderProductive;
    OpCounter public opReconsiderZeroFundedAdvance;
    OpCounter public opReconsiderCompletedPass;
    OpCounter public opReconsiderNoOp;
    OpCounter public opReconsiderRejected;
    OpCounter public opRoleToggle;
    OpCounter public opOriginToggle;
    OpCounter public opOrgToggle;
    OpCounter public opUnsolicited;
    OpCounter public opDeficitInject;
    OpCounter public opDeficitRecover;
    OpCounter public opTokenFailure;
    OpCounter public opDepositTokenFail;
    OpCounter public opWithdrawTokenFail;
    OpCounter public opSettleLocalTokenFail;
    OpCounter public opSettleRemoteTokenFail;
    OpCounter public opUnauthorized;

    error UnexpectedHandlerFailure(string op, bytes reason);
    error UnexpectedHandlerSuccess(string op);
    error AtomicityViolation(string op);
    error OracleMismatch(string op);

    constructor(
        TestUSDCFixture _usdc,
        PactOrganizationRegistry _registry,
        PactTreasury _treasury,
        GatewayStub _gateway
    ) {
        usdc = _usdc;
        registry = _registry;
        treasury = _treasury;
        gateway = _gateway;

        admins[0] = address(0xA101);
        admins[1] = address(0xB101);
        managers[0] = address(0xA102);
        managers[1] = address(0xB102);
        verifiers[0] = address(0xA103);
        verifiers[1] = address(0xB103);
        baseOrigins[0] = address(0xA201);
        baseOrigins[1] = address(0xB201);
        ethOrigins[0] = address(0xA202);
        ethOrigins[1] = address(0xB202);
        uniOrigins[0] = address(0xA203);
        uniOrigins[1] = address(0xB203);
        beneficiaries[0] = address(0xE001);
        beneficiaries[1] = address(0xE002);
        beneficiaries[2] = address(0xE003);

        for (uint256 i = 0; i < 2; i++) {
            bytes32 orgId = registry.createOrganization(
                i == 0 ? "Org Alpha" : "Org Beta",
                admins[i]
            );
            orgIds[i] = orgId;

            vm.prank(admins[i]);
            registry.grantRole(
                orgId,
                managers[i],
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            );
            vm.prank(admins[i]);
            registry.grantRole(
                orgId,
                baseOrigins[i],
                IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
            );
            vm.prank(admins[i]);
            registry.grantRole(
                orgId,
                verifiers[i],
                IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
            );

            vm.prank(admins[i]);
            registry.configureOrigin(orgId, BASE_SEPOLIA, baseOrigins[i], true);
            vm.prank(admins[i]);
            registry.configureOrigin(orgId, ETHEREUM_SEPOLIA, ethOrigins[i], true);
            vm.prank(admins[i]);
            registry.configureOrigin(orgId, UNICHAIN_SEPOLIA, uniOrigins[i], true);

            ghostOrgs[orgId] = GhostOrg({
                balance: 0,
                reserved: 0,
                totalPaid: 0,
                totalReleased: 0,
                active: true,
                managerActive: true,
                executorActive: true,
                verifierActive: true,
                baseOriginActive: true,
                ethOriginActive: true,
                uniOriginActive: true
            });
        }
    }

    // --- 1. Deposit ---
    function deposit(uint256 orgIdxSeed, uint256 rawAmount) external {
        bytes32 orgId = orgIds[orgIdxSeed % 2];
        uint256 amount = (rawAmount % MAX_UNIT) + 1;
        GhostOrg storage gOrg = ghostOrgs[orgId];

        usdc.mint(DEPOSITOR, amount);
        vm.prank(DEPOSITOR);
        usdc.approve(address(treasury), amount);

        bool shouldSucceed = gOrg.active && !tokenFailTransferFrom;
        StateSnapshot memory snap = _snapshot(orgId, bytes32(0), 0, address(0));

        vm.prank(DEPOSITOR);
        try treasury.deposit(orgId, amount) {
            if (!shouldSucceed) {
                revert UnexpectedHandlerSuccess("deposit");
            }
            gOrg.balance += amount;
            ghostGlobalBalance += amount;
            _notifyRefLiquidity(orgId);
            opDeposit.succeeded += 1;
        } catch (bytes memory reason) {
            if (shouldSucceed) {
                opDeposit.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("deposit", reason);
            }
            bytes4 expectedSel = !gOrg.active
                ? PactTreasury.OrganizationNotActive.selector
                : SafeERC20Minimal.ERC20TransferFromFailed.selector;
            if (_selector(reason) != expectedSel) {
                opDeposit.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("deposit_sel", reason);
            }
            _assertUnchanged(snap, orgId, bytes32(0), 0, address(0), "deposit");
            if (tokenFailTransferFrom && gOrg.active) {
                opTokenFailure.expectedRejected += 1;
                opDepositTokenFail.expectedRejected += 1;
            } else {
                opDeposit.expectedRejected += 1;
            }
        }
    }

    // --- 2. Withdraw Available ---
    function withdraw(
        uint256 orgIdxSeed,
        uint256 benSeed,
        uint256 rawAmount
    ) external {
        uint256 idx = orgIdxSeed % 2;
        bytes32 orgId = orgIds[idx];
        address recipient = beneficiaries[benSeed % 3];
        GhostOrg storage gOrg = ghostOrgs[orgId];
        uint256 avail = gOrg.balance - gOrg.reserved;
        uint256 amount = avail == 0
            ? 1_000_000
            : (rawAmount % (avail + 10_000_000)) + 1;

        bool hasDeficit = _hasCustodyDeficit();
        bool shouldSucceed = gOrg.active &&
            gOrg.managerActive &&
            amount <= avail &&
            !hasDeficit &&
            !tokenFailTransfer;

        StateSnapshot memory snap = _snapshot(orgId, bytes32(0), 0, recipient);

        vm.prank(managers[idx]);
        try treasury.withdrawAvailable(orgId, recipient, amount) {
            if (!shouldSucceed) {
                revert UnexpectedHandlerSuccess("withdraw");
            }
            gOrg.balance -= amount;
            ghostGlobalBalance -= amount;
            if (usdc.balanceOf(recipient) != snap.beneficiaryUsdc + amount) {
                revert AtomicityViolation("withdraw_recipient_delta");
            }
            opWithdraw.succeeded += 1;
        } catch (bytes memory reason) {
            if (shouldSucceed) {
                opWithdraw.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("withdraw", reason);
            }
            bytes4 expectedSel;
            if (!gOrg.active) {
                expectedSel = PactTreasury.OrganizationNotActive.selector;
            } else if (!gOrg.managerActive) {
                expectedSel = PactTreasury.UnauthorizedRole.selector;
            } else if (amount > avail) {
                expectedSel = PactTreasury.InsufficientAvailableFunds.selector;
            } else if (hasDeficit) {
                expectedSel = PactTreasury.CustodyDeficit.selector;
            } else {
                expectedSel = SafeERC20Minimal.ERC20TransferFailed.selector;
            }
            if (_selector(reason) != expectedSel) {
                opWithdraw.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("withdraw_sel", reason);
            }
            _assertUnchanged(snap, orgId, bytes32(0), 0, recipient, "withdraw");
            if (
                gOrg.active &&
                gOrg.managerActive &&
                amount <= avail &&
                !hasDeficit &&
                tokenFailTransfer
            ) {
                opTokenFailure.expectedRejected += 1;
                opWithdrawTokenFail.expectedRejected += 1;
            } else {
                opWithdraw.expectedRejected += 1;
            }
        }
    }

    // --- 3. Approve Commitment ---
    struct ApproveCtx {
        uint256 idx;
        bytes32 orgId;
        uint256 chainId;
        address origin;
        address caller;
        address recipient;
        uint256 amount;
        bytes32 proposalRef;
        bytes32 cid;
        bool willFund;
        bool shouldSucceed;
    }

    function approveCommitment(
        uint256 orgIdxSeed,
        uint256 chainSeed,
        uint256 benSeed,
        uint256 rawAmount,
        bool useExisting
    ) external {
        ApproveCtx memory ctx;
        ctx.idx = orgIdxSeed % 2;
        ctx.orgId = orgIds[ctx.idx];

        if (useExisting && orgCommitmentIds[ctx.orgId].length > 0) {
            _replayOrConflictApproval(ctx.orgId, benSeed, rawAmount);
            return;
        }

        GhostOrg storage gOrg = ghostOrgs[ctx.orgId];
        ctx.chainId = _chainBySeed(chainSeed);
        ctx.origin = _originByChain(ctx.idx, ctx.chainId);
        ctx.caller = ctx.chainId == BASE_SEPOLIA
            ? ctx.origin
            : address(gateway);
        ctx.recipient = beneficiaries[benSeed % 3];
        ctx.amount = (rawAmount % MAX_UNIT) + 1;

        orgProposalNonce[ctx.orgId] += 1;
        ctx.proposalRef = keccak256(
            abi.encode("prop", ctx.orgId, orgProposalNonce[ctx.orgId])
        );
        ctx.cid = treasury.computeCommitmentId(
            ctx.chainId,
            ctx.origin,
            ctx.orgId,
            ctx.proposalRef
        );

        ctx.willFund = (gOrg.balance - gOrg.reserved) >= ctx.amount;
        bool hasDeficit = _hasCustodyDeficit();
        bool execOk = (ctx.chainId != BASE_SEPOLIA || gOrg.executorActive);
        bool originOk = _isOriginActive(gOrg, ctx.chainId);
        ctx.shouldSucceed =
            gOrg.active &&
            execOk &&
            originOk &&
            (!ctx.willFund || !hasDeficit);

        StateSnapshot memory snap = _snapshot(
            ctx.orgId,
            ctx.cid,
            0,
            ctx.recipient
        );

        vm.prank(ctx.caller);
        try
            treasury.approveCommitment(
                ctx.orgId,
                ctx.cid,
                ctx.chainId,
                ctx.origin,
                ctx.proposalRef,
                ctx.recipient,
                ctx.amount
            )
        returns (uint8 status) {
            if (!ctx.shouldSucceed) {
                revert UnexpectedHandlerSuccess("approveCommitment");
            }
            orgCommitmentIds[ctx.orgId].push(ctx.cid);
            ghostCommitments[ctx.orgId][ctx.cid] = GhostCommitment({
                exists: true,
                wasFunded: ctx.willFund,
                cancelled: false,
                tombstone: false,
                originChainId: ctx.chainId,
                originContract: ctx.origin,
                proposalRef: ctx.proposalRef,
                recipient: ctx.recipient,
                originalAmount: ctx.amount,
                paidAmount: 0,
                releasedAmount: 0,
                lastMilestoneSeq: 0
            });
            if (ctx.willFund) {
                if (status != uint8(PactTreasury.CommitmentStatus.FUNDED)) {
                    revert AtomicityViolation("approve_status_funded");
                }
                gOrg.reserved += ctx.amount;
                ghostGlobalReserved += ctx.amount;
                opApproveFunded.succeeded += 1;
            } else {
                if (
                    status !=
                    uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED)
                ) {
                    revert AtomicityViolation("approve_status_unfunded");
                }
                _enqueueRef(ctx.orgId, ctx.cid);
                opApproveUnfunded.succeeded += 1;
            }
        } catch (bytes memory reason) {
            if (ctx.shouldSucceed) {
                opApproveFunded.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("approveCommitment", reason);
            }
            bytes4 expectedSel;
            if (!gOrg.active) {
                expectedSel = PactTreasury.OrganizationNotActive.selector;
            } else if (!execOk) {
                expectedSel = PactTreasury.UnauthorizedRole.selector;
            } else if (!originOk) {
                expectedSel = PactTreasury.UnauthorizedOrigin.selector;
            } else {
                expectedSel = PactTreasury.CustodyDeficit.selector;
            }
            if (_selector(reason) != expectedSel) {
                opApproveFunded.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("approveCommitment_sel", reason);
            }
            _assertUnchanged(
                snap,
                ctx.orgId,
                ctx.cid,
                0,
                ctx.recipient,
                "approve"
            );
            if (ctx.willFund) {
                opApproveFunded.expectedRejected += 1;
            } else {
                opApproveUnfunded.expectedRejected += 1;
            }
        }
    }

    struct ReplayApproveCtx {
        bytes32 orgId;
        bytes32 cid;
        address rec;
        uint256 amt;
        bool duplicate;
        bool tombstone;
        bool execOk;
        bool originOk;
        bool authOk;
    }

    function _replayOrConflictApproval(
        bytes32 orgId,
        uint256 benSeed,
        uint256 rawAmount
    ) internal {
        ReplayApproveCtx memory r;
        r.orgId = orgId;
        r.cid = orgCommitmentIds[orgId][
            benSeed % orgCommitmentIds[orgId].length
        ];
        GhostCommitment storage gc = ghostCommitments[orgId][r.cid];
        GhostOrg storage gOrg = ghostOrgs[orgId];
        r.duplicate = (rawAmount % 2 == 0);
        r.tombstone = gc.tombstone;
        r.amt = r.tombstone
            ? ((rawAmount % MAX_UNIT) + 1)
            : (r.duplicate ? gc.originalAmount : gc.originalAmount + 1);
        r.rec = r.tombstone ? beneficiaries[0] : gc.recipient;

        r.execOk = (gc.originChainId != BASE_SEPOLIA || gOrg.executorActive);
        r.originOk = _isOriginActive(gOrg, gc.originChainId);
        r.authOk = gOrg.active && r.execOk && r.originOk;

        StateSnapshot memory snap = _snapshot(r.orgId, r.cid, 0, r.rec);

        vm.prank(
            gc.originChainId == BASE_SEPOLIA
                ? gc.originContract
                : address(gateway)
        );
        try
            treasury.approveCommitment(
                r.orgId,
                r.cid,
                gc.originChainId,
                gc.originContract,
                gc.proposalRef,
                r.rec,
                r.amt
            )
        returns (uint8) {
            if (!r.authOk || (!r.duplicate && !r.tombstone)) {
                revert UnexpectedHandlerSuccess("replay_conflict_approval");
            }
            _assertUnchanged(snap, r.orgId, r.cid, 0, r.rec, "dup_approve");
            if (gc.wasFunded) {
                opApproveFunded.idempotentNoOp += 1;
            } else {
                opApproveUnfunded.idempotentNoOp += 1;
            }
        } catch (bytes memory reason) {
            if (r.authOk && (r.duplicate || r.tombstone)) {
                opApproveFunded.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("dup_approve", reason);
            }
            bytes4 expectedSel;
            if (!gOrg.active) {
                expectedSel = PactTreasury.OrganizationNotActive.selector;
            } else if (!r.execOk) {
                expectedSel = PactTreasury.UnauthorizedRole.selector;
            } else if (!r.originOk) {
                expectedSel = PactTreasury.UnauthorizedOrigin.selector;
            } else {
                expectedSel = PactTreasury.ConflictingCommitment.selector;
            }
            if (_selector(reason) != expectedSel) {
                opApproveFunded.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("conflict_approve_sel", reason);
            }
            _assertUnchanged(
                snap,
                r.orgId,
                r.cid,
                0,
                r.rec,
                "conflict_approve"
            );
            opApproveFunded.expectedRejected += 1;
        }
    }

    // --- 4. Settle Milestone (Normal, Replay, Conflict Amount, Conflict Beneficiary, Invalid) ---
    struct SettleCtx {
        uint256 idx;
        bytes32 orgId;
        bytes32 cid;
        uint256 seq;
        uint256 outstanding;
        address beneficiary;
        uint256 amount;
        bool isRemote;
        bool willNoOp;
        bool willPay;
        uint8 mode; // 0=normal/replay, 1=conflictAmt, 2=conflictBen, 3=invalidSeq0
    }

    function settleMilestone(
        uint256 orgIdxSeed,
        uint256 cidSeed,
        uint256 rawAmount,
        bool useRemote,
        uint8 modeSeed
    ) external {
        SettleCtx memory ctx;
        ctx.idx = orgIdxSeed % 2;
        ctx.orgId = orgIds[ctx.idx];
        if (orgCommitmentIds[ctx.orgId].length == 0) {
            return;
        }

        ctx.cid = orgCommitmentIds[ctx.orgId][
            cidSeed % orgCommitmentIds[ctx.orgId].length
        ];
        GhostCommitment storage gc = ghostCommitments[ctx.orgId][ctx.cid];
        GhostOrg storage gOrg = ghostOrgs[ctx.orgId];

        ctx.mode = modeSeed % 4;
        if (ctx.mode == 3) {
            ctx.seq = 0;
        } else if (ctx.mode > 0 || (modeSeed % 8 == 4)) {
            ctx.seq = gc.lastMilestoneSeq > 0
                ? gc.lastMilestoneSeq
                : gc.lastMilestoneSeq + 1;
        } else {
            ctx.seq = gc.lastMilestoneSeq + 1;
        }

        GhostMilestone storage gm = ghostMilestones[ctx.orgId][ctx.cid][
            ctx.seq
        ];
        ctx.outstanding = gc.wasFunded && !gc.cancelled
            ? gc.originalAmount - gc.paidAmount - gc.releasedAmount
            : 0;

        if (gm.settled) {
            ctx.amount = (ctx.mode == 1) ? gm.amount + 1 : gm.amount;
            ctx.beneficiary = (ctx.mode == 2)
                ? _otherBeneficiary(gm.beneficiary)
                : gm.beneficiary;
        } else {
            ctx.beneficiary = (ctx.mode == 2 && gc.recipient != address(0))
                ? _otherBeneficiary(gc.recipient)
                : gc.recipient;
            if (ctx.outstanding == 0) {
                ctx.amount = 1_000_000;
            } else {
                ctx.amount = (rawAmount % 3 == 0)
                    ? ctx.outstanding
                    : (rawAmount % ctx.outstanding) + 1;
            }
        }

        ctx.isRemote = useRemote;
        bool authOk = gOrg.active &&
            (
                ctx.isRemote
                    ? _isOriginActive(gOrg, gc.originChainId)
                    : gOrg.verifierActive
            );
        bool hasDeficit = _hasCustodyDeficit();
        bool isReplayMatch = gm.settled &&
            ctx.amount == gm.amount &&
            ctx.beneficiary == gm.beneficiary;
        ctx.willNoOp = authOk && ctx.seq != 0 && isReplayMatch;
        ctx.willPay =
            authOk &&
            ctx.seq != 0 &&
            !gm.settled &&
            gc.wasFunded &&
            !gc.cancelled &&
            ctx.outstanding > 0 &&
            ctx.beneficiary == gc.recipient &&
            ctx.amount <= ctx.outstanding &&
            !hasDeficit &&
            !tokenFailTransfer;

        StateSnapshot memory snap = _snapshot(
            ctx.orgId,
            ctx.cid,
            ctx.seq,
            ctx.beneficiary
        );

        try
            this._callSettle(
                ctx.isRemote,
                ctx.orgId,
                ctx.cid,
                ctx.seq,
                ctx.beneficiary,
                ctx.amount,
                gc.originChainId,
                gc.originContract
            )
        returns (uint8) {
            if (!ctx.willNoOp && !ctx.willPay) {
                revert UnexpectedHandlerSuccess("settleMilestone");
            }
            if (ctx.willNoOp) {
                _assertUnchanged(
                    snap,
                    ctx.orgId,
                    ctx.cid,
                    ctx.seq,
                    ctx.beneficiary,
                    "dup_settle"
                );
                if (gc.paidAmount == gc.originalAmount) {
                    opSettleComplete.idempotentNoOp += 1;
                } else {
                    opSettlePartial.idempotentNoOp += 1;
                }
                return;
            }
            gc.lastMilestoneSeq = ctx.seq;
            gc.paidAmount += ctx.amount;
            gm.settled = true;
            gm.beneficiary = ctx.beneficiary;
            gm.amount = ctx.amount;

            gOrg.balance -= ctx.amount;
            gOrg.reserved -= ctx.amount;
            gOrg.totalPaid += ctx.amount;
            ghostGlobalBalance -= ctx.amount;
            ghostGlobalReserved -= ctx.amount;

            if (
                usdc.balanceOf(ctx.beneficiary) !=
                snap.beneficiaryUsdc + ctx.amount
            ) {
                revert AtomicityViolation("settle_beneficiary_delta");
            }
            if (ctx.amount == ctx.outstanding) {
                opSettleComplete.succeeded += 1;
            } else {
                opSettlePartial.succeeded += 1;
            }
        } catch (bytes memory reason) {
            if (ctx.willNoOp || ctx.willPay) {
                opSettlePartial.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("settleMilestone", reason);
            }
            bytes4 expectedSel = _expectedSettleSelector(
                ctx,
                gOrg,
                gc,
                gm,
                hasDeficit
            );
            if (_selector(reason) != expectedSel) {
                opSettlePartial.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("settle_sel", reason);
            }
            _assertUnchanged(
                snap,
                ctx.orgId,
                ctx.cid,
                ctx.seq,
                ctx.beneficiary,
                "reject_settle"
            );
            if (expectedSel == SafeERC20Minimal.ERC20TransferFailed.selector) {
                opTokenFailure.expectedRejected += 1;
                if (ctx.isRemote) {
                    opSettleRemoteTokenFail.expectedRejected += 1;
                } else {
                    opSettleLocalTokenFail.expectedRejected += 1;
                }
            } else {
                opSettlePartial.expectedRejected += 1;
            }
        }
    }

    function _expectedSettleSelector(
        SettleCtx memory ctx,
        GhostOrg storage gOrg,
        GhostCommitment storage gc,
        GhostMilestone storage gm,
        bool hasDeficit
    ) internal view returns (bytes4) {
        if (!gOrg.active) return PactTreasury.OrganizationNotActive.selector;
        if (ctx.isRemote) {
            if (!_isOriginActive(gOrg, gc.originChainId)) {
                return PactTreasury.UnauthorizedOrigin.selector;
            }
        } else if (!gOrg.verifierActive) {
            return PactTreasury.UnauthorizedRole.selector;
        }
        if (ctx.seq == 0) return PactTreasury.InvalidMilestoneSequence.selector;
        if (gm.settled) return PactTreasury.ConflictingMilestone.selector;
        if (
            gc.cancelled ||
            (gc.wasFunded &&
                gc.originalAmount == gc.paidAmount + gc.releasedAmount)
        ) {
            return PactTreasury.CommitmentAlreadyFinalized.selector;
        }
        if (!gc.wasFunded) return PactTreasury.CommitmentNotFunded.selector;
        if (ctx.beneficiary != gc.recipient) {
            return PactTreasury.InvalidBeneficiary.selector;
        }
        if (hasDeficit) return PactTreasury.CustodyDeficit.selector;
        return SafeERC20Minimal.ERC20TransferFailed.selector;
    }

    function _callSettle(
        bool isRemote,
        bytes32 orgId,
        bytes32 cid,
        uint256 seq,
        address beneficiary,
        uint256 amount,
        uint256 srcChain,
        address srcContract
    ) external returns (uint8) {
        require(msg.sender == address(this), "internal");
        vm.prank(isRemote ? address(gateway) : _findVerifier(orgId));
        if (isRemote) {
            return
                treasury.settleRemoteMilestone(
                    orgId,
                    cid,
                    seq,
                    beneficiary,
                    amount,
                    srcChain,
                    srcContract
                );
        }
        return treasury.settleMilestone(orgId, cid, seq, beneficiary, amount);
    }

    // --- 5. Cancel Commitment ---
    struct CancelCtx {
        uint256 idx;
        bytes32 orgId;
        bytes32 cid;
        uint256 chainId;
        address origin;
        bytes32 propRef;
        bool useRemote;
        bool authOk;
        bool isCompleted;
        bool isDupCancel;
    }

    function cancelCommitment(
        uint256 orgIdxSeed,
        uint256 cidSeed,
        bool useRemote,
        bool createTombstone
    ) external {
        CancelCtx memory ctx;
        ctx.idx = orgIdxSeed % 2;
        ctx.orgId = orgIds[ctx.idx];
        ctx.useRemote = useRemote;
        (
            ctx.cid,
            ctx.chainId,
            ctx.origin,
            ctx.propRef
        ) = _selectCancelTarget(
            ctx.idx,
            ctx.orgId,
            cidSeed,
            useRemote,
            createTombstone
        );

        GhostCommitment storage gc = ghostCommitments[ctx.orgId][ctx.cid];
        GhostOrg storage gOrg = ghostOrgs[ctx.orgId];
        bool originOk = _isOriginActive(gOrg, ctx.chainId);
        ctx.authOk =
            gOrg.active &&
            (useRemote ? originOk : (!gc.exists ? originOk : true));
        ctx.isCompleted =
            gc.exists &&
            gc.wasFunded &&
            !gc.cancelled &&
            (gc.originalAmount == gc.paidAmount);
        ctx.isDupCancel = gc.exists && gc.cancelled;

        StateSnapshot memory snap = _snapshot(
            ctx.orgId,
            ctx.cid,
            0,
            gc.recipient
        );

        try this._callCancel(ctx) returns (uint8) {
            if (!ctx.authOk || ctx.isCompleted) {
                revert UnexpectedHandlerSuccess("cancelCommitment");
            }
            if (ctx.isDupCancel) {
                _assertUnchanged(
                    snap,
                    ctx.orgId,
                    ctx.cid,
                    0,
                    gc.recipient,
                    "dup_cancel"
                );
                opCancelFunded.idempotentNoOp += 1;
                return;
            }
            if (!gc.exists) {
                orgCommitmentIds[ctx.orgId].push(ctx.cid);
                ghostCommitments[ctx.orgId][ctx.cid] = GhostCommitment({
                    exists: true,
                    wasFunded: false,
                    cancelled: true,
                    tombstone: true,
                    originChainId: ctx.chainId,
                    originContract: ctx.origin,
                    proposalRef: ctx.propRef,
                    recipient: address(0),
                    originalAmount: 0,
                    paidAmount: 0,
                    releasedAmount: 0,
                    lastMilestoneSeq: 0
                });
                opCancelTombstone.succeeded += 1;
                return;
            }

            gc.cancelled = true;
            if (gc.wasFunded) {
                uint256 released = gc.originalAmount -
                    gc.paidAmount -
                    gc.releasedAmount;
                gc.releasedAmount += released;
                gOrg.reserved -= released;
                gOrg.totalReleased += released;
                ghostGlobalReserved -= released;
                if (released > 0) {
                    _notifyRefLiquidity(ctx.orgId);
                }
                opCancelFunded.succeeded += 1;
            } else {
                _unlinkRef(ctx.orgId, ctx.cid);
                opCancelUnfunded.succeeded += 1;
            }
        } catch (bytes memory reason) {
            if (ctx.authOk && !ctx.isCompleted) {
                opCancelFunded.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("cancelCommitment", reason);
            }
            bytes4 expectedSel;
            if (!gOrg.active) {
                expectedSel = PactTreasury.OrganizationNotActive.selector;
            } else if (!originOk && (useRemote || !gc.exists)) {
                expectedSel = PactTreasury.UnauthorizedOrigin.selector;
            } else {
                expectedSel = PactTreasury.CommitmentAlreadyFinalized.selector;
            }
            if (_selector(reason) != expectedSel) {
                opCancelFunded.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("cancel_sel", reason);
            }
            _assertUnchanged(
                snap,
                ctx.orgId,
                ctx.cid,
                0,
                gc.recipient,
                "reject_cancel"
            );
            opCancelFunded.expectedRejected += 1;
        }
    }

    function _selectCancelTarget(
        uint256 idx,
        bytes32 orgId,
        uint256 cidSeed,
        bool useRemote,
        bool createTombstone
    )
        internal
        returns (
            bytes32 cid,
            uint256 chainId,
            address origin,
            bytes32 propRef
        )
    {
        if (createTombstone || orgCommitmentIds[orgId].length == 0) {
            orgProposalNonce[orgId] += 1;
            chainId = useRemote ? ETHEREUM_SEPOLIA : BASE_SEPOLIA;
            origin = _originByChain(idx, chainId);
            propRef = keccak256(
                abi.encode("tomb", orgId, orgProposalNonce[orgId])
            );
            cid = treasury.computeCommitmentId(chainId, origin, orgId, propRef);
        } else {
            cid = orgCommitmentIds[orgId][
                cidSeed % orgCommitmentIds[orgId].length
            ];
            GhostCommitment storage gcExisting = ghostCommitments[orgId][cid];
            chainId = gcExisting.originChainId;
            origin = gcExisting.originContract;
            propRef = gcExisting.proposalRef;
        }
    }

    function _callCancel(CancelCtx memory ctx) external returns (uint8) {
        require(msg.sender == address(this), "internal");
        vm.prank(ctx.useRemote ? address(gateway) : admins[ctx.idx]);
        if (ctx.useRemote) {
            return
                treasury.cancelRemoteCommitment(
                    ctx.orgId,
                    ctx.cid,
                    ctx.chainId,
                    ctx.origin,
                    ctx.propRef,
                    ctx.chainId,
                    ctx.origin
                );
        }
        return
            treasury.cancelCommitment(
                ctx.orgId,
                ctx.cid,
                ctx.chainId,
                ctx.origin,
                ctx.propRef
            );
    }

    // --- 6. Bounded Reconsideration with Independent Array Reference Model ---
    struct ReconsiderExp {
        uint256 scanned;
        uint256 funded;
        bool continuationRequired;
    }

    function reconsider(
        uint256 orgIdxSeed,
        uint256 scanSeed,
        bool useRemote
    ) external {
        uint256 idx = orgIdxSeed % 2;
        bytes32 orgId = orgIds[idx];
        GhostOrg storage gOrg = ghostOrgs[orgId];
        uint256 maxScan = (scanSeed % MAX_RECONSIDER_SCAN) + 1;

        bool hasDeficit = _hasCustodyDeficit();
        bool shouldSucceed = gOrg.active && !hasDeficit;

        StateSnapshot memory snap = _snapshot(orgId, bytes32(0), 0, address(0));

        ReconsiderExp memory exp;
        if (shouldSucceed) {
            exp = _predictReconsider(orgId, maxScan, useRemote);
        }

        try this._callReconsider(useRemote, orgId, maxScan, idx) returns (
            uint256 scanned,
            uint256 fundedCount,
            bool contReq
        ) {
            if (!shouldSucceed) {
                revert UnexpectedHandlerSuccess("reconsider");
            }
            if (
                scanned > maxScan ||
                maxScan > MAX_RECONSIDER_SCAN ||
                fundedCount > scanned
            ) {
                revert OracleMismatch("reconsider_bounds");
            }
            if (
                scanned != exp.scanned ||
                fundedCount != exp.funded ||
                contReq != exp.continuationRequired
            ) {
                revert OracleMismatch("reconsider_return_mismatch");
            }

            if (fundedCount > 0) {
                opReconsiderProductive.succeeded += 1;
            } else if (scanned > 0 && contReq) {
                opReconsiderZeroFundedAdvance.succeeded += 1;
            } else if (scanned > 0 && !contReq) {
                opReconsiderCompletedPass.succeeded += 1;
            } else if (_isReconsiderStateUnchanged(snap, orgId)) {
                _assertUnchanged(
                    snap,
                    orgId,
                    bytes32(0),
                    0,
                    address(0),
                    "reconsider_noop"
                );
                opReconsiderNoOp.idempotentNoOp += 1;
            } else {
                // Scanned=0, funded=0, but pass/liquidity metadata legitimately advanced
                opReconsiderCompletedPass.succeeded += 1;
            }
        } catch (bytes memory reason) {
            if (shouldSucceed) {
                opReconsiderRejected.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("reconsider", reason);
            }
            bytes4 expectedSel = !gOrg.active
                ? PactTreasury.OrganizationNotActive.selector
                : PactTreasury.CustodyDeficit.selector;
            if (_selector(reason) != expectedSel) {
                opReconsiderRejected.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("reconsider_sel", reason);
            }
            _assertUnchanged(
                snap,
                orgId,
                bytes32(0),
                0,
                address(0),
                "reconsider"
            );
            opReconsiderRejected.expectedRejected += 1;
        }
    }

    function _predictReconsider(
        bytes32 orgId,
        uint256 maxScan,
        bool useRemote
    ) internal returns (ReconsiderExp memory exp) {
        RefQueueState storage r = _refQueues[orgId];
        GhostOrg storage gOrg = ghostOrgs[orgId];

        if (
            useRemote &&
            r.remainingInPass == 0 &&
            r.liquidityVersion <= r.completedLiquidityVersion
        ) {
            return ReconsiderExp(0, 0, false);
        }

        if (r.queue.length == 0 || gOrg.balance == gOrg.reserved) {
            _finishRefPass(orgId);
        } else if (r.remainingInPass == 0) {
            r.cursorIdx = 0;
            r.remainingInPass = r.queue.length;
            // Match treasury's monotonic pass boundary, including removed tail nodes.
            r.passEndSeq = r.lastSeq;
            r.passLiquidityVersion = r.liquidityVersion;
        }

        while (
            exp.scanned < maxScan &&
            r.remainingInPass > 0 &&
            gOrg.balance > gOrg.reserved
        ) {
            bytes32 cid = r.queue[r.cursorIdx];
            GhostCommitment storage gc = ghostCommitments[orgId][cid];
            exp.scanned += 1;

            uint256 avail = gOrg.balance - gOrg.reserved;
            bool eligible = _isOriginActive(gOrg, gc.originChainId) &&
                gc.originalAmount <= avail;

            if (eligible) {
                gOrg.reserved += gc.originalAmount;
                ghostGlobalReserved += gc.originalAmount;
                gc.wasFunded = true;
                exp.funded += 1;
                _unlinkRef(orgId, cid);
            } else {
                r.cursorIdx += 1;
                r.remainingInPass -= 1;
            }
        }

        if (
            r.remainingInPass == 0 ||
            r.queue.length == 0 ||
            gOrg.balance == gOrg.reserved
        ) {
            _finishRefPass(orgId);
        }

        exp.continuationRequired =
            r.queue.length > 0 &&
            gOrg.balance > gOrg.reserved &&
            (r.remainingInPass > 0 ||
                r.liquidityVersion > r.completedLiquidityVersion);
    }

    function _enqueueRef(bytes32 orgId, bytes32 cid) internal {
        if (refNodeSeq[orgId][cid] != 0) return;
        RefQueueState storage r = _refQueues[orgId];
        r.lastSeq += 1;
        refNodeSeq[orgId][cid] = r.lastSeq;
        r.queue.push(cid);
    }

    function _unlinkRef(bytes32 orgId, bytes32 cid) internal {
        RefQueueState storage r = _refQueues[orgId];
        uint256 len = r.queue.length;
        uint256 found = len;
        for (uint256 i = 0; i < len; i++) {
            if (r.queue[i] == cid) {
                found = i;
                break;
            }
        }
        if (found == len) return;

        bool pendingInPass = r.remainingInPass > 0 &&
            r.cursorIdx < len &&
            refNodeSeq[orgId][cid] >= refNodeSeq[orgId][r.queue[r.cursorIdx]] &&
            refNodeSeq[orgId][cid] <= r.passEndSeq;
        if (pendingInPass) {
            r.remainingInPass -= 1;
        }

        for (uint256 i = found; i + 1 < len; i++) {
            r.queue[i] = r.queue[i + 1];
        }
        r.queue.pop();
        delete refNodeSeq[orgId][cid];

        if (found < r.cursorIdx) {
            r.cursorIdx -= 1;
        }

        if (r.queue.length == 0 || r.remainingInPass == 0) {
            _finishRefPass(orgId);
        }
    }

    function _finishRefPass(bytes32 orgId) internal {
        RefQueueState storage r = _refQueues[orgId];
        GhostOrg storage gOrg = ghostOrgs[orgId];

        if (r.queue.length == 0 || gOrg.balance == gOrg.reserved) {
            r.completedLiquidityVersion = r.liquidityVersion;
        } else if (r.passLiquidityVersion > r.completedLiquidityVersion) {
            r.completedLiquidityVersion = r.passLiquidityVersion;
        }

        r.remainingInPass = 0;
        r.passEndSeq = 0;
        r.passLiquidityVersion = 0;
        r.cursorIdx = 0;
    }

    function _notifyRefLiquidity(bytes32 orgId) internal {
        RefQueueState storage r = _refQueues[orgId];
        GhostOrg storage gOrg = ghostOrgs[orgId];
        if (r.queue.length == 0 || gOrg.balance == gOrg.reserved) {
            return;
        }
        r.liquidityVersion += 1;
    }

    function _callReconsider(
        bool useRemote,
        bytes32 orgId,
        uint256 maxScan,
        uint256 idx
    ) external returns (uint256, uint256, bool) {
        require(msg.sender == address(this), "internal");
        vm.prank(useRemote ? address(gateway) : admins[idx]);
        if (useRemote) {
            return treasury.reconsiderRemoteCommitments(orgId, maxScan);
        }
        return treasury.reconsiderCommitments(orgId, maxScan);
    }

    // --- 7. Permissions, Origins, Org Active, Token Failures, Unsolicited & Deficits ---
    function toggleRole(uint256 orgIdxSeed, uint256 roleSeed) external {
        uint256 idx = orgIdxSeed % 2;
        bytes32 orgId = orgIds[idx];
        GhostOrg storage gOrg = ghostOrgs[orgId];
        uint256 r = roleSeed % 3;

        if (r == 0) {
            gOrg.managerActive = !gOrg.managerActive;
            vm.prank(admins[idx]);
            if (gOrg.managerActive) {
                registry.grantRole(
                    orgId,
                    managers[idx],
                    IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
                );
            } else {
                registry.revokeRole(
                    orgId,
                    managers[idx],
                    IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
                );
            }
        } else if (r == 1) {
            gOrg.executorActive = !gOrg.executorActive;
            vm.prank(admins[idx]);
            if (gOrg.executorActive) {
                registry.grantRole(
                    orgId,
                    baseOrigins[idx],
                    IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
                );
            } else {
                registry.revokeRole(
                    orgId,
                    baseOrigins[idx],
                    IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
                );
            }
        } else {
            gOrg.verifierActive = !gOrg.verifierActive;
            vm.prank(admins[idx]);
            if (gOrg.verifierActive) {
                registry.grantRole(
                    orgId,
                    verifiers[idx],
                    IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
                );
            } else {
                registry.revokeRole(
                    orgId,
                    verifiers[idx],
                    IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
                );
            }
        }
        opRoleToggle.succeeded += 1;
    }

    function toggleOrigin(uint256 orgIdxSeed, uint256 chainSeed) external {
        uint256 idx = orgIdxSeed % 2;
        bytes32 orgId = orgIds[idx];
        GhostOrg storage gOrg = ghostOrgs[orgId];
        uint256 chainId = _chainBySeed(chainSeed);
        address origin = _originByChain(idx, chainId);
        bool nextActive = !_isOriginActive(gOrg, chainId);

        if (chainId == BASE_SEPOLIA) gOrg.baseOriginActive = nextActive;
        else if (chainId == ETHEREUM_SEPOLIA) gOrg.ethOriginActive = nextActive;
        else gOrg.uniOriginActive = nextActive;

        vm.prank(admins[idx]);
        registry.configureOrigin(orgId, chainId, origin, nextActive);
        opOriginToggle.succeeded += 1;
    }

    function toggleOrgActive(uint256 orgIdxSeed) external {
        uint256 idx = orgIdxSeed % 2;
        bytes32 orgId = orgIds[idx];
        GhostOrg storage gOrg = ghostOrgs[orgId];
        gOrg.active = !gOrg.active;
        vm.prank(admins[idx]);
        registry.setOrganizationActive(orgId, gOrg.active);
        opOrgToggle.succeeded += 1;
    }

    function toggleTokenFailure(bool failTransfer, bool failTransferFrom) external {
        tokenFailTransfer = failTransfer;
        tokenFailTransferFrom = failTransferFrom;
        usdc.setForceFailTransfer(failTransfer);
        usdc.setForceFailTransferFrom(failTransferFrom);
        opTokenFailure.succeeded += 1;
    }

    function sendUnsolicitedUsdc(uint256 rawAmount) external {
        if (tokenFailTransfer) return;
        uint256 amount = (rawAmount % 10_000_000) + 1;
        usdc.mint(ATTACKER, amount);
        vm.prank(ATTACKER);
        usdc.transfer(address(treasury), amount);
        ghostUnsolicitedCustody += amount;
        opUnsolicited.succeeded += 1;
    }

    function injectOrRecoverCustodyDeficit(
        bool inject,
        uint256 rawAmount
    ) external {
        if (inject) {
            if (tokenFailTransfer) return;
            uint256 custody = usdc.balanceOf(address(treasury));
            if (custody == 0) return;
            uint256 drain = (rawAmount % custody) + 1;
            vm.prank(address(treasury));
            usdc.transfer(DEFICIT_SINK, drain);
            ghostExternalDeficit += drain;
            opDeficitInject.succeeded += 1;
        } else {
            if (ghostExternalDeficit == 0) return;
            uint256 restore = (rawAmount % ghostExternalDeficit) + 1;
            usdc.mint(address(treasury), restore);
            ghostExternalDeficit -= restore;
            opDeficitRecover.succeeded += 1;
        }
    }

    function attemptUnauthorizedCalls(uint256 orgIdxSeed) external {
        bytes32 orgId = orgIds[orgIdxSeed % 2];
        GhostOrg storage gOrg = ghostOrgs[orgId];
        StateSnapshot memory snap = _snapshot(orgId, bytes32(0), 0, ATTACKER);

        vm.prank(ATTACKER);
        try treasury.withdrawAvailable(orgId, ATTACKER, 1_000_000) {
            revert UnexpectedHandlerSuccess("unauth_withdraw");
        } catch (bytes memory reason) {
            bytes4 expectedSel = !gOrg.active
                ? PactTreasury.OrganizationNotActive.selector
                : PactTreasury.UnauthorizedRole.selector;
            if (_selector(reason) != expectedSel) {
                opUnauthorized.unexpectedFailed += 1;
                revert UnexpectedHandlerFailure("unauth_withdraw_sel", reason);
            }
            _assertUnchanged(snap, orgId, bytes32(0), 0, ATTACKER, "unauth_wd");
            opUnauthorized.expectedRejected += 1;
        }
    }

    // --- Storage Inspection & Snapshot Helpers ---
    function loadUnfundedNode(
        bytes32 orgId,
        bytes32 cid
    )
        public
        view
        returns (bytes32 prev, bytes32 next, bool queued, uint256 sequence)
    {
        uint256 base = uint256(
            keccak256(
                abi.encode(cid, keccak256(abi.encode(orgId, uint256(6))))
            )
        );
        prev = vm.load(address(treasury), bytes32(base));
        next = vm.load(address(treasury), bytes32(base + 1));
        queued = uint256(vm.load(address(treasury), bytes32(base + 2))) != 0;
        sequence = uint256(vm.load(address(treasury), bytes32(base + 3)));
    }

    function getRefQueueLength(bytes32 orgId) external view returns (uint256) {
        return _refQueues[orgId].queue.length;
    }

    function getRefQueueAt(
        bytes32 orgId,
        uint256 idx
    ) external view returns (bytes32) {
        return _refQueues[orgId].queue[idx];
    }

    function getRefQueueMeta(
        bytes32 orgId
    )
        external
        view
        returns (
            uint256 cursorIdx,
            uint256 remainingInPass,
            uint256 lastSeq,
            uint256 passEndSeq,
            uint256 liquidityVersion,
            uint256 passLiquidityVersion,
            uint256 completedLiquidityVersion
        )
    {
        RefQueueState storage r = _refQueues[orgId];
        return (
            r.cursorIdx,
            r.remainingInPass,
            r.lastSeq,
            r.passEndSeq,
            r.liquidityVersion,
            r.passLiquidityVersion,
            r.completedLiquidityVersion
        );
    }

    function _hasCustodyDeficit() internal view returns (bool) {
        return usdc.balanceOf(address(treasury)) < ghostGlobalBalance;
    }

    function _chainBySeed(uint256 s) internal pure returns (uint256) {
        uint256 m = s % 3;
        if (m == 0) return BASE_SEPOLIA;
        if (m == 1) return ETHEREUM_SEPOLIA;
        return UNICHAIN_SEPOLIA;
    }

    function _originByChain(
        uint256 idx,
        uint256 chainId
    ) internal view returns (address) {
        if (chainId == BASE_SEPOLIA) return baseOrigins[idx];
        if (chainId == ETHEREUM_SEPOLIA) return ethOrigins[idx];
        return uniOrigins[idx];
    }

    function _isOriginActive(
        GhostOrg storage gOrg,
        uint256 chainId
    ) internal view returns (bool) {
        if (chainId == BASE_SEPOLIA) return gOrg.baseOriginActive;
        if (chainId == ETHEREUM_SEPOLIA) return gOrg.ethOriginActive;
        return gOrg.uniOriginActive;
    }

    function _findVerifier(bytes32 orgId) internal view returns (address) {
        return orgId == orgIds[0] ? verifiers[0] : verifiers[1];
    }

    function _otherBeneficiary(address b) internal view returns (address) {
        return b == beneficiaries[0] ? beneficiaries[1] : beneficiaries[0];
    }

    function _selector(bytes memory reason) internal pure returns (bytes4 sel) {
        if (reason.length >= 4) {
            assembly {
                sel := mload(add(reason, 32))
            }
        }
    }

    function _snapshot(
        bytes32 orgId,
        bytes32 cid,
        uint256 seq,
        address beneficiary
    ) internal view returns (StateSnapshot memory s) {
        bytes32 otherOrg = orgId == orgIds[0] ? orgIds[1] : orgIds[0];
        (
            s.orgBalance,
            s.orgReserved,
            ,
            s.orgPaid,
            s.orgReleased
        ) = treasury.getOrgAccounting(orgId);
        (
            s.otherOrgBalance,
            s.otherOrgReserved,
            ,
            s.otherOrgPaid,
            s.otherOrgReleased
        ) = treasury.getOrgAccounting(otherOrg);
        s.globalBalance = treasury.globalBalance();
        s.globalReserved = treasury.globalReserved();
        s.treasuryUsdc = treasury.actualUsdcCustody();
        s.beneficiaryUsdc = beneficiary == address(0)
            ? 0
            : usdc.balanceOf(beneficiary);
        if (cid != bytes32(0)) {
            (
                s.commitmentRecipient,
                s.commitmentOriginal,
                s.commitmentPaid,
                s.commitmentOutstanding,
                s.commitmentReleased,
                s.commitmentStatus,
                s.commitmentWasFunded
            ) = treasury.getCommitment(orgId, cid);
            (
                s.nodePrev,
                s.nodeNext,
                s.nodeQueued,
                s.nodeSequence
            ) = loadUnfundedNode(orgId, cid);
            if (seq > 0) {
                bytes32 mid = treasury.computeMilestoneId(cid, seq);
                PactTreasury.MilestoneRecord memory mr = treasury.getMilestone(
                    orgId,
                    cid,
                    mid
                );
                s.milestoneSettled = mr.settled;
                s.milestoneAmount = mr.amount;
                s.milestoneBeneficiary = mr.recipient;
            }
        }
        PactTreasury.ReconsiderationState memory rs = treasury
            .getReconsiderationState(orgId);
        s.queueHead = rs.head;
        s.queueTail = rs.tail;
        s.scanCursor = rs.scanCursor;
        s.queueCount = rs.count;
        s.remainingInPass = rs.remainingInPass;
        s.lastSequence = rs.lastSequence;
        s.passEndSequence = rs.passEndSequence;
        s.liquidityVersion = rs.liquidityVersion;
        s.passLiquidityVersion = rs.passLiquidityVersion;
        s.completedLiquidityVersion = rs.completedLiquidityVersion;
    }

    function _assertUnchanged(
        StateSnapshot memory s,
        bytes32 orgId,
        bytes32 cid,
        uint256 seq,
        address beneficiary,
        string memory op
    ) internal view {
        {
            bytes32 otherOrg = orgId == orgIds[0] ? orgIds[1] : orgIds[0];
            (
                uint256 bal,
                uint256 res,
                ,
                uint256 paid,
                uint256 rel
            ) = treasury.getOrgAccounting(orgId);
            (
                uint256 oBal,
                uint256 oRes,
                ,
                uint256 oPaid,
                uint256 oRel
            ) = treasury.getOrgAccounting(otherOrg);
            if (
                bal != s.orgBalance ||
                res != s.orgReserved ||
                paid != s.orgPaid ||
                rel != s.orgReleased ||
                oBal != s.otherOrgBalance ||
                oRes != s.otherOrgReserved ||
                oPaid != s.otherOrgPaid ||
                oRel != s.otherOrgReleased ||
                treasury.globalBalance() != s.globalBalance ||
                treasury.globalReserved() != s.globalReserved ||
                treasury.actualUsdcCustody() != s.treasuryUsdc
            ) {
                revert AtomicityViolation(op);
            }
        }
        if (
            beneficiary != address(0) &&
            usdc.balanceOf(beneficiary) != s.beneficiaryUsdc
        ) {
            revert AtomicityViolation(op);
        }
        if (cid != bytes32(0)) {
            _assertCommitmentUnchanged(s, orgId, cid, seq, op);
        }
        PactTreasury.ReconsiderationState memory rs = treasury
            .getReconsiderationState(orgId);
        if (
            rs.head != s.queueHead ||
            rs.tail != s.queueTail ||
            rs.scanCursor != s.scanCursor ||
            rs.count != s.queueCount ||
            rs.remainingInPass != s.remainingInPass ||
            rs.lastSequence != s.lastSequence ||
            rs.passEndSequence != s.passEndSequence ||
            rs.liquidityVersion != s.liquidityVersion ||
            rs.passLiquidityVersion != s.passLiquidityVersion ||
            rs.completedLiquidityVersion != s.completedLiquidityVersion
        ) {
            revert AtomicityViolation(op);
        }
    }

    function _isReconsiderStateUnchanged(
        StateSnapshot memory s,
        bytes32 orgId
    ) internal view returns (bool) {
        PactTreasury.ReconsiderationState memory rs = treasury
            .getReconsiderationState(orgId);
        return
            rs.head == s.queueHead &&
            rs.tail == s.queueTail &&
            rs.scanCursor == s.scanCursor &&
            rs.count == s.queueCount &&
            rs.remainingInPass == s.remainingInPass &&
            rs.lastSequence == s.lastSequence &&
            rs.passEndSequence == s.passEndSequence &&
            rs.liquidityVersion == s.liquidityVersion &&
            rs.passLiquidityVersion == s.passLiquidityVersion &&
            rs.completedLiquidityVersion == s.completedLiquidityVersion;
    }

    function _assertCommitmentUnchanged(
        StateSnapshot memory s,
        bytes32 orgId,
        bytes32 cid,
        uint256 seq,
        string memory op
    ) internal view {
        {
            (
                address rec,
                uint256 orig,
                uint256 cp,
                uint256 outst,
                uint256 cr,
                uint8 st,
                bool wf
            ) = treasury.getCommitment(orgId, cid);
            if (
                rec != s.commitmentRecipient ||
                orig != s.commitmentOriginal ||
                cp != s.commitmentPaid ||
                outst != s.commitmentOutstanding ||
                cr != s.commitmentReleased ||
                st != s.commitmentStatus ||
                wf != s.commitmentWasFunded
            ) {
                revert AtomicityViolation(op);
            }
        }
        {
            (bytes32 np, bytes32 nn, bool nq, uint256 ns) = loadUnfundedNode(
                orgId,
                cid
            );
            if (
                np != s.nodePrev ||
                nn != s.nodeNext ||
                nq != s.nodeQueued ||
                ns != s.nodeSequence
            ) {
                revert AtomicityViolation(op);
            }
        }
        if (seq > 0) {
            bytes32 mid = treasury.computeMilestoneId(cid, seq);
            PactTreasury.MilestoneRecord memory mr = treasury.getMilestone(
                orgId,
                cid,
                mid
            );
            if (
                mr.settled != s.milestoneSettled ||
                mr.amount != s.milestoneAmount ||
                mr.recipient != s.milestoneBeneficiary
            ) {
                revert AtomicityViolation(op);
            }
        }
    }

    function getOrgCommitmentCount(
        bytes32 orgId
    ) external view returns (uint256) {
        return orgCommitmentIds[orgId].length;
    }

    function getOrgCommitmentIdAt(
        bytes32 orgId,
        uint256 index
    ) external view returns (bytes32) {
        return orgCommitmentIds[orgId][index];
    }

    function getGhostCommitment(
        bytes32 orgId,
        bytes32 cid
    ) external view returns (GhostCommitment memory) {
        return ghostCommitments[orgId][cid];
    }

    function getGhostMilestone(
        bytes32 orgId,
        bytes32 cid,
        uint256 seq
    ) external view returns (GhostMilestone memory) {
        return ghostMilestones[orgId][cid][seq];
    }
}
