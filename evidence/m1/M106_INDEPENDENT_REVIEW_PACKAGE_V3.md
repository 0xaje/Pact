# Pact — M1.06 Independent Review Package (V3 — Final Targeted Acceptance Corrections)

Date: 2026-11-30
Baseline Commit: `c44adacb01e7d4920c469c01b96f6a3d8043436e`
Preserves: `M106_INDEPENDENT_REVIEW_PACKAGE.md` and `M106_INDEPENDENT_REVIEW_PACKAGE_V2.md`

---
## 1. Exact Git Status and Baseline Comparison
```text
main
c44adacb01e7d4920c469c01b96f6a3d8043436e
c44adacb01e7d4920c469c01b96f6a3d8043436e	refs/heads/main
---BASELINE DIFF (PRODUCTION + FIXTURE)---
---DIFF STAT---
 AGENTS.md                      | 18 ++++++++++++++++++
 PACT_MASTER_PLAN.md            |  6 +++---
 README.md                      |  7 +++----
 docs/CURRENT_STATUS.md         | 26 ++++++++++++--------------
 docs/FINANCIAL_ARCHITECTURE.md |  2 +-
 docs/MILESTONE_EXECUTION.md    |  6 +++---
 docs/PROGRESS.md               | 35 +++++++++++++++++++++++++++--------
 7 files changed, 67 insertions(+), 33 deletions(-)
---STATUS---
 M AGENTS.md
 M PACT_MASTER_PLAN.md
 M README.md
 M docs/CURRENT_STATUS.md
 M docs/FINANCIAL_ARCHITECTURE.md
 M docs/MILESTONE_EXECUTION.md
 M docs/PROGRESS.md
?? contracts/test/invariant/
?? docs/JUDGING_CRITERIA.md
?? docs/issues/
?? docs/research/AI_FINANCIAL_SAFEGUARDS.md
?? docs/research/COMPETITIVE_LANDSCAPE.md
?? docs/research/DIRECT_USER_FEEDBACK.md
?? docs/research/PROBLEM_VALIDATION.md
?? docs/research/RESEARCH_CONCLUSION.md
?? evidence/m0/ai-block-snapshot-validation.txt
?? evidence/m0/ai-corrected-live-state.json
?? evidence/m0/ai-corrected-raw-response.json
?? evidence/m0/ai-corrected-tool-request.json
?? evidence/m0/ai-corrected-verified-response.json
?? evidence/m0/ai-end-to-end-validation.txt
?? evidence/m0/ai-execution-readiness.txt
?? evidence/m0/ai-final-evidence-audit.txt
?? evidence/m0/ai-final-regression.txt
?? evidence/m0/ai-financial-safeguards-audit.txt
?? evidence/m0/ai-inference-test.json
?? evidence/m0/ai-live-tool-interpretation.json
?? evidence/m0/ai-live-tool-request.json
?? evidence/m0/ai-live-tool-result.json
?? evidence/m0/ai-live-tool-verification.txt
?? evidence/m0/ai-model-verification.txt
?? evidence/m0/ai-response-validator-tests.txt
?? evidence/m0/ai-rpc-failure-tests.txt
?? evidence/m0/ai-structured-validation.txt
?? evidence/m0/ai-tool-calling-test.json
?? evidence/m0/ai-tool-security-tests.txt
?? evidence/m0/approved-decisions-audit.txt
?? evidence/m0/arbitrum-verification.txt
?? evidence/m0/base-autonomous-observation.txt
?? evidence/m0/base-callback-final-audit.txt
?? evidence/m0/base-callback-recovery.txt
?? evidence/m0/base-destination-deployment.txt
?? evidence/m0/base-destination-v2-deployment.txt
?? evidence/m0/base-execution-base-start.txt
?? evidence/m0/base-execution-baseline.txt
?? evidence/m0/base-execution-integrity.txt
?? evidence/m0/base-execution-lasna-start.txt
?? evidence/m0/base-funding-tx.txt
?? evidence/m0/base-origin-deployment.txt
?? evidence/m0/base-origin-event-receipt.txt
?? evidence/m0/base-origin-event-tx.txt
?? evidence/m0/base-origin-preflight.txt
?? evidence/m0/base-origin-verification.txt
?? evidence/m0/base-persistent-execution.txt
?? evidence/m0/base-reaction-receipt.json
?? evidence/m0/base-reactive-callback-event.txt
?? evidence/m0/base-subscription-receipt.json
?? evidence/m0/base-subscription-tx.txt
?? evidence/m0/base-subscription-verification.txt
?? evidence/m0/callback-gas-correction.txt
?? evidence/m0/canonical-callback-blocks.txt
?? evidence/m0/canonical-origin-blocks.txt
?? evidence/m0/canonical-origin-receipts.txt
?? evidence/m0/canonical-reactive-blocks.txt
?? evidence/m0/competitive-landscape-audit.txt
?? evidence/m0/competitive-source-verification.txt
?? evidence/m0/compiler-verification.txt
?? evidence/m0/complete-security-regression.txt
?? evidence/m0/configuration-recovery.txt
?? evidence/m0/contract-configuration.txt
?? evidence/m0/dependency-diagnostics.txt
?? evidence/m0/deployment-funding-audit.txt
?? evidence/m0/destination-probe-verification.txt
?? evidence/m0/destination-security-tests.txt
?? evidence/m0/destination-verification.txt
?? evidence/m0/development-rules-audit.txt
?? evidence/m0/documentation-corrections.txt
?? evidence/m0/documentation-reconciliation.txt
?? evidence/m0/environment.txt
?? evidence/m0/ethereum-base-callback-recovery.txt
?? evidence/m0/ethereum-cross-chain-execution.txt
?? evidence/m0/ethereum-execution-base-start.txt
?? evidence/m0/ethereum-execution-baseline.txt
?? evidence/m0/ethereum-execution-lasna-start.txt
?? evidence/m0/ethereum-final-route-audit.txt
?? evidence/m0/ethereum-origin-deployment.txt
?? evidence/m0/ethereum-origin-event-tx.txt
?? evidence/m0/ethereum-origin-verification.txt
?? evidence/m0/ethereum-subscription-receipt.json
?? evidence/m0/ethereum-subscription-tx.txt
?? evidence/m0/ethereum-subscription-verification.txt
?? evidence/m0/final-committed-transaction-audit.txt
?? evidence/m0/final-cross-chain-audit.txt
?? evidence/m0/final-documentation-audit.txt
?? evidence/m0/final-funding-verification.txt
?? evidence/m0/final-network-configuration.txt
?? evidence/m0/final-network-finality-audit.txt
?? evidence/m0/final-readiness-check.txt
?? evidence/m0/final-semantic-corrections.txt
?? evidence/m0/finality-and-deployment-audit.txt
?? evidence/m0/first-execution-base-start.txt
?? evidence/m0/first-execution-lasna-start.txt
?? evidence/m0/first-live-cross-chain-execution.txt
?? evidence/m0/first-origin-event-tx.txt
?? evidence/m0/five-network-verification.txt
?? evidence/m0/foundry-verification.txt
?? evidence/m0/frontend-requirements-audit.txt
?? evidence/m0/functional-requirements-audit.txt
?? evidence/m0/handover-documentation-audit.txt
?? evidence/m0/infrastructure-verification.txt
?? evidence/m0/issue-destination_configuration-receipt.json
?? evidence/m0/issue-reactive_v1_deployment-receipt.json
?? evidence/m0/issue-reactive_v2_deployment-receipt.json
?? evidence/m0/issue-unichain_reaction-receipt.json
?? evidence/m0/judging-requirements-audit.txt
?? evidence/m0/lasna-deployment-diagnostics.txt
?? evidence/m0/lasna-deployment-nonce-0.json
?? evidence/m0/lasna-deployment-nonce-1.json
?? evidence/m0/lasna-deployment-recovery.txt
?? evidence/m0/licensing-audit.txt
?? evidence/m0/licensing-reconciliation.txt
?? evidence/m0/live-deployment-preflight.txt
?? evidence/m0/master-plan-checksum.txt
?? evidence/m0/milestone-execution-audit.txt
?? evidence/m0/network-config-checksum.txt
?? evidence/m0/network-finality-checkpoints.txt
?? evidence/m0/network-verification.txt
?? evidence/m0/node-verification.txt
?? evidence/m0/official-competition-verification.txt
?? evidence/m0/ollama-service-diagnostics.txt
?? evidence/m0/ollama-verification.txt
?? evidence/m0/operational-funding.txt
?? evidence/m0/origin-probe-verification.txt
?? evidence/m0/origin-security-tests.txt
?? evidence/m0/owner-approvals.txt
?? evidence/m0/pact-001-002-investigation.txt
?? evidence/m0/pact-parser-isolation.txt
?? evidence/m0/pact-receipt-comparison.txt
?? evidence/m0/primary-source-verification.txt
?? evidence/m0/problem-validation-audit.txt
?? evidence/m0/python-regression-correction.txt
?? evidence/m0/qwen35-inference-test.json
?? evidence/m0/reactive-abi-verification.txt
?? evidence/m0/reactive-funding-tx.txt
?? evidence/m0/reactive-funding-verification.txt
?? evidence/m0/reactive-omni-extended-audit.txt
?? evidence/m0/reactive-omni-source.txt
?? evidence/m0/reactive-probe-deployment.txt
?? evidence/m0/reactive-probe-verification.txt
?? evidence/m0/reactive-receipt-revalidation.txt
?? evidence/m0/reactive-v2-deployment.txt
?? evidence/m0/reactive-v2-recovery.txt
?? evidence/m0/readme-audit.txt
?? evidence/m0/receipt-compatibility-comparison.json
?? evidence/m0/repository-completion.txt
?? evidence/m0/repository-credential-audit.txt
?? evidence/m0/repository-hash-context-audit.txt
?? evidence/m0/repository-hash-verification.txt
?? evidence/m0/repository-initialization.txt
?? evidence/m0/repository-preliminary-audit.txt
?? evidence/m0/research-conclusion-audit.txt
?? evidence/m0/security-requirements-audit.txt
?? evidence/m0/semantic-review-input.txt
?? evidence/m0/service-security-verification.txt
?? evidence/m0/unichain-origin-deployment.txt
?? evidence/m0/unichain-subscription-tx.txt
?? evidence/m0/unichain-subscription.txt
?? evidence/m0/upstream-confirmations.txt
?? evidence/m0/v2-configuration-and-funding.txt
?? evidence/m0/wallet-balances.txt
?? evidence/m1/M106_INDEPENDENT_REVIEW_PACKAGE.md
?? evidence/m1/M106_INDEPENDENT_REVIEW_PACKAGE_V2.md
?? evidence/m1/m106-deterministic-coverage.txt
?? evidence/m1/m106-final-contract-sizes.txt
?? evidence/m1/m106-final-regression.txt
?? evidence/m1/m106-invariant-seeds.txt
?? evidence/m1/m106-negative-control.txt
?? evidence/m1/m106-v2-contract-sizes.txt
?? evidence/m1/m106-v2-deterministic-coverage.txt
?? evidence/m1/m106-v2-elevated-fuzz-regression.txt
?? evidence/m1/m106-v2-final-regression.txt
?? evidence/m1/m106-v2-invariant-seeds.txt
?? evidence/m1/m106-v3-contract-sizes.txt
?? evidence/m1/m106-v3-deterministic-coverage.txt
?? evidence/m1/m106-v3-elevated-fuzz-regression.txt
?? evidence/m1/m106-v3-final-regression.txt
?? evidence/m1/m106-v3-invariant-seeds.txt
?? "t --offline \\"
```

## 2. Complete Final `contracts/test/invariant/PactTreasuryInvariantHandler.sol`
```solidity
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
            r.passEndSeq = refNodeSeq[orgId][r.queue[r.queue.length - 1]];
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

```

## 3. Complete Final `contracts/test/invariant/PactTreasury.invariant.t.sol`
```solidity
// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";
import {PactTreasury} from "../../src/core/PactTreasury.sol";
import {
    IPactOrganizationRegistry
} from "../../src/interfaces/IPactOrganizationRegistry.sol";
import {TestUSDCFixture} from "../fixtures/TestUSDCFixture.sol";
import {
    PactTreasuryInvariantHandler,
    GatewayStub
} from "./PactTreasuryInvariantHandler.sol";

interface VmTestSetup {
    function prank(address) external;
    function expectRevert(bytes calldata) external;
    function expectRevert(bytes4) external;
}

/// @title PactTreasuryInvariantTest
/// @notice Stateful invariant verification for PactTreasury (M1.06).
/// forge-config: default.invariant.fail-on-revert = true
/// forge-config: default.invariant.runs = 256
/// forge-config: default.invariant.depth = 64
contract PactTreasuryInvariantTest {
    struct FuzzSelector {
        address addr;
        bytes4[] selectors;
    }

    VmTestSetup private constant vm =
        VmTestSetup(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    TestUSDCFixture private usdc;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;
    GatewayStub private gateway;
    PactTreasuryInvariantHandler private handler;

    address[] private _targetContracts;
    FuzzSelector[] private _targetSelectors;

    function targetContracts() external view returns (address[] memory) {
        return _targetContracts;
    }

    function targetSelectors() external view returns (FuzzSelector[] memory) {
        return _targetSelectors;
    }

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            address(0x1111)
        );
        gateway = new GatewayStub();

        vm.prank(address(0x1111));
        treasury.setReactiveGateway(address(gateway));

        handler = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );

        bytes4[] memory selectors = new bytes4[](13);
        selectors[0] = handler.deposit.selector;
        selectors[1] = handler.withdraw.selector;
        selectors[2] = handler.approveCommitment.selector;
        selectors[3] = handler.settleMilestone.selector;
        selectors[4] = handler.cancelCommitment.selector;
        selectors[5] = handler.reconsider.selector;
        selectors[6] = handler.toggleRole.selector;
        selectors[7] = handler.toggleOrigin.selector;
        selectors[8] = handler.toggleOrgActive.selector;
        selectors[9] = handler.toggleTokenFailure.selector;
        selectors[10] = handler.sendUnsolicitedUsdc.selector;
        selectors[11] = handler.injectOrRecoverCustodyDeficit.selector;
        selectors[12] = handler.attemptUnauthorizedCalls.selector;

        _targetContracts.push(address(handler));
        _targetSelectors.push(
            FuzzSelector({addr: address(handler), selectors: selectors})
        );
    }

    function invariant_orgAccountingMatchesIndependentGhost() public view {
        for (uint256 i = 0; i < 2; i++) {
            bytes32 orgId = handler.orgIds(i);
            (
                uint256 bal,
                uint256 res,
                uint256 avail,
                uint256 paid,
                uint256 rel
            ) = treasury.getOrgAccounting(orgId);

            (
                uint256 gBal,
                uint256 gRes,
                uint256 gPaid,
                uint256 gRel,
                ,
                ,
                ,
                ,
                ,
                ,

            ) = handler.ghostOrgs(orgId);

            assert(res <= bal);
            assert(avail == bal - res);
            assert(bal == gBal);
            assert(res == gRes);
            assert(paid == gPaid);
            assert(rel == gRel);
        }
    }

    function invariant_aggregateAccountingEqualsSumOfOrgs() public view {
        uint256 sumBal;
        uint256 sumRes;
        for (uint256 i = 0; i < 2; i++) {
            (uint256 bal, uint256 res, , , ) = treasury.getOrgAccounting(
                handler.orgIds(i)
            );
            sumBal += bal;
            sumRes += res;
        }
        assert(treasury.globalBalance() == sumBal);
        assert(treasury.globalReserved() == sumRes);
        assert(treasury.globalReserved() <= treasury.globalBalance());
        assert(treasury.globalBalance() == handler.ghostGlobalBalance());
        assert(treasury.globalReserved() == handler.ghostGlobalReserved());
    }

    function invariant_commitmentsConservationAndStatus() public view {
        uint256 totalOutstanding;
        for (uint256 i = 0; i < 2; i++) {
            bytes32 orgId = handler.orgIds(i);
            uint256 count = handler.getOrgCommitmentCount(orgId);
            uint256 orgOutstanding;
            (, uint256 orgRes, , , ) = treasury.getOrgAccounting(orgId);

            for (uint256 j = 0; j < count; j++) {
                bytes32 cid = handler.getOrgCommitmentIdAt(orgId, j);
                orgOutstanding += _verifyCommitmentAndMilestones(orgId, cid);
            }
            assert(orgOutstanding == orgRes);
            totalOutstanding += orgOutstanding;
        }
        assert(totalOutstanding == treasury.globalReserved());
    }

    function _verifyCommitmentAndMilestones(
        bytes32 orgId,
        bytes32 cid
    ) internal view returns (uint256 outstanding) {
        PactTreasuryInvariantHandler.GhostCommitment memory gc = handler
            .getGhostCommitment(orgId, cid);
        {
            (
                address rec,
                uint256 orig,
                uint256 paid,
                uint256 outst,
                uint256 rel,
                uint8 st,
                bool wasFunded
            ) = treasury.getCommitment(orgId, cid);

            assert(rec == gc.recipient);
            assert(wasFunded == gc.wasFunded);
            assert(orig == gc.originalAmount);
            assert(paid == gc.paidAmount);
            assert(rel == gc.releasedAmount);

            uint8 expectedStatus;
            if (!gc.exists) {
                expectedStatus = uint8(PactTreasury.CommitmentStatus.NONE);
            } else if (gc.cancelled || gc.tombstone) {
                expectedStatus = uint8(PactTreasury.CommitmentStatus.CANCELLED);
            } else if (!gc.wasFunded) {
                expectedStatus = uint8(
                    PactTreasury.CommitmentStatus.APPROVED_UNFUNDED
                );
            } else if (gc.paidAmount == 0) {
                expectedStatus = uint8(PactTreasury.CommitmentStatus.FUNDED);
            } else if (gc.paidAmount < gc.originalAmount) {
                expectedStatus = uint8(
                    PactTreasury.CommitmentStatus.PARTIALLY_PAID
                );
            } else {
                expectedStatus = uint8(PactTreasury.CommitmentStatus.COMPLETED);
            }
            assert(st == expectedStatus);

            if (wasFunded) {
                assert(orig == paid + outst + rel);
                outstanding = outst;
            } else {
                assert(paid == 0);
                assert(rel == 0);
                assert(outst == 0);
            }
        }

        for (uint256 s = 1; s <= gc.lastMilestoneSeq; s++) {
            PactTreasuryInvariantHandler.GhostMilestone memory gm = handler
                .getGhostMilestone(orgId, cid, s);
            if (gm.settled) {
                bytes32 mid = treasury.computeMilestoneId(cid, s);
                PactTreasury.MilestoneRecord memory mr = treasury.getMilestone(
                    orgId,
                    cid,
                    mid
                );
                assert(mr.settled);
                assert(mr.amount == gm.amount);
                assert(mr.recipient == gm.beneficiary);
            }
        }
    }

    function invariant_custodyReconciliation() public view {
        uint256 actual = treasury.actualUsdcCustody();
        uint256 gBal = treasury.globalBalance();
        uint256 gUnsol = handler.ghostUnsolicitedCustody();
        uint256 gDef = handler.ghostExternalDeficit();

        assert(actual + gDef == gBal + gUnsol);
        if (actual >= gBal) {
            assert(treasury.custodyDeficit() == 0);
            assert(treasury.unallocatedUsdcCustody() == actual - gBal);
        } else {
            assert(treasury.custodyDeficit() == gBal - actual);
            assert(treasury.unallocatedUsdcCustody() == 0);
        }
    }

    function invariant_queueStructureConsistent() public view {
        for (uint256 i = 0; i < 2; i++) {
            _verifyOrgQueue(handler.orgIds(i));
        }
    }

    function _verifyOrgQueue(bytes32 orgId) internal view {
        PactTreasury.ReconsiderationState memory rs = treasury
            .getReconsiderationState(orgId);
        {
            (
                ,
                uint256 rRem,
                uint256 rLastSeq,
                uint256 rPassEnd,
                uint256 rLiqVer,
                uint256 rPassLiqVer,
                uint256 rCompLiqVer
            ) = handler.getRefQueueMeta(orgId);

            assert(rs.count == handler.getRefQueueLength(orgId));
            assert(rs.remainingInPass == rRem);
            assert(rs.lastSequence == rLastSeq);
            assert(rs.passEndSequence == rPassEnd);
            assert(rs.liquidityVersion == rLiqVer);
            assert(rs.passLiquidityVersion == rPassLiqVer);
            assert(rs.completedLiquidityVersion == rCompLiqVer);
            assert(rs.passEndSequence <= rs.lastSequence);
            assert(rs.completedLiquidityVersion <= rs.liquidityVersion);
        }

        if (rs.count == 0) {
            assert(rs.head == bytes32(0));
            assert(rs.tail == bytes32(0));
            assert(rs.remainingInPass == 0);
        } else {
            assert(rs.head != bytes32(0));
            assert(rs.tail != bytes32(0));
            assert(rs.remainingInPass <= rs.count);
            _traverseAndVerifyLinks(orgId, rs);
        }

        // Verify no orphaned queued nodes among all org commitments
        uint256 total = handler.getOrgCommitmentCount(orgId);
        uint256 queuedCount;
        for (uint256 j = 0; j < total; j++) {
            bytes32 cid = handler.getOrgCommitmentIdAt(orgId, j);
            (bytes32 p, bytes32 n, bool q, uint256 seq) = handler
                .loadUnfundedNode(orgId, cid);
            if (q) {
                queuedCount += 1;
            } else {
                assert(p == bytes32(0));
                assert(n == bytes32(0));
                assert(seq == 0);
            }
        }
        assert(queuedCount == rs.count);
    }

    function _traverseAndVerifyLinks(
        bytes32 orgId,
        PactTreasury.ReconsiderationState memory rs
    ) internal view {
        bytes32 curr = rs.head;
        bytes32 prev = bytes32(0);
        uint256 visited;
        uint256 prevSeq;
        bool cursorSeen;
        uint256 pendingCount;
        uint256 cursorSeq;

        if (rs.scanCursor != bytes32(0)) {
            (, , bool cq, uint256 cseq) = handler.loadUnfundedNode(
                orgId,
                rs.scanCursor
            );
            assert(cq);
            cursorSeq = cseq;
        }

        while (curr != bytes32(0) && visited <= rs.count) {
            (bytes32 nPrev, bytes32 nNext, bool nQueued, uint256 nSeq) = handler
                .loadUnfundedNode(orgId, curr);
            assert(nQueued);
            assert(nPrev == prev);
            assert(nSeq > prevSeq);
            assert(curr == handler.getRefQueueAt(orgId, visited));
            (, , , , , uint8 st, ) = treasury.getCommitment(orgId, curr);
            assert(
                st == uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED)
            );

            if (curr == rs.scanCursor) {
                cursorSeen = true;
            }
            if (
                rs.remainingInPass > 0 &&
                nSeq >= cursorSeq &&
                nSeq <= rs.passEndSequence
            ) {
                pendingCount += 1;
            }

            prev = curr;
            prevSeq = nSeq;
            curr = nNext;
            visited += 1;
        }

        assert(curr == bytes32(0)); // No cycle
        assert(visited == rs.count);
        assert(prev == rs.tail);
        if (rs.scanCursor != bytes32(0)) {
            assert(cursorSeen);
        }
        if (rs.remainingInPass > 0) {
            assert(pendingCount == rs.remainingInPass);
        }
    }

    function invariant_zeroUnexpectedFailures() public view {
        uint256 total = _uf(handler.opDeposit) +
            _uf(handler.opWithdraw) +
            _uf(handler.opApproveFunded) +
            _uf(handler.opApproveUnfunded) +
            _uf(handler.opSettlePartial) +
            _uf(handler.opSettleComplete) +
            _uf(handler.opCancelFunded) +
            _uf(handler.opCancelUnfunded) +
            _uf(handler.opCancelTombstone) +
            _uf(handler.opReconsiderRejected) +
            _uf(handler.opTokenFailure) +
            _uf(handler.opDepositTokenFail) +
            _uf(handler.opWithdrawTokenFail) +
            _uf(handler.opSettleLocalTokenFail) +
            _uf(handler.opSettleRemoteTokenFail) +
            _uf(handler.opUnauthorized);
        assert(total == 0);
    }

    function invariant_unapprovedCommitmentRemainsNone() public view {
        bytes32 org0 = handler.orgIds(0);
        bytes32 absentId = treasury.computeCommitmentId(
            84532,
            address(0xA201),
            org0,
            keccak256("never-approved-or-cancelled")
        );
        assert(!handler.getGhostCommitment(org0, absentId).exists);

        (
            address rec,
            uint256 orig,
            uint256 paid,
            uint256 outst,
            uint256 rel,
            uint8 st,
            bool wf
        ) = treasury.getCommitment(org0, absentId);
        assert(st == uint8(PactTreasury.CommitmentStatus.NONE));
        assert(rec == address(0));
        assert(orig == 0 && paid == 0 && outst == 0 && rel == 0 && !wf);
        assert(!treasury.isQueuedUnfunded(org0, absentId));

        (bytes32 p, bytes32 n, bool q, uint256 seq) = handler.loadUnfundedNode(
            org0,
            absentId
        );
        assert(p == bytes32(0) && n == bytes32(0) && !q && seq == 0);

        bytes32 mid = treasury.computeMilestoneId(absentId, 1);
        assert(!treasury.getMilestone(org0, absentId, mid).settled);
    }

    function _uf(
        function() external view returns (uint256, uint256, uint256, uint256) fn
    ) internal view returns (uint256 uf) {
        (, , uf, ) = fn();
    }
}

/// @title PactTreasuryAdversarialTest
/// @notice Deterministic adversarial & active-pass mutation sequences for M106-F05, F08, F10.
contract PactTreasuryAdversarialTest {
    VmTestSetup private constant vm =
        VmTestSetup(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    address private constant PROTOCOL_ADMIN = address(0x1111);
    address private constant ADMIN = address(0xA001);
    address private constant MANAGER = address(0xA002);
    address private constant VERIFIER = address(0xA003);
    address private constant ORIGIN = address(0xA004);
    address private constant BENEFICIARY = address(0xBEEF);

    TestUSDCFixture private usdc;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;
    GatewayStub private gateway;
    bytes32 private orgId;

    event OpCoverage(
        string action,
        uint256 succeeded,
        uint256 expectedRejected,
        uint256 unexpectedFailed,
        uint256 idempotentNoOp
    );

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            PROTOCOL_ADMIN
        );
        gateway = new GatewayStub();
        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(gateway));

        orgId = registry.createOrganization("Adversarial Org", ADMIN);
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            MANAGER,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            ORIGIN,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            VERIFIER,
            IPactOrganizationRegistry.OrgRole.MILESTONE_VERIFIER
        );
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, 84532, ORIGIN, true);
        vm.prank(ADMIN);
        registry.configureOrigin(orgId, 11155111, ORIGIN, true);
    }

    function _deposit(uint256 amt) internal {
        usdc.mint(ADMIN, amt);
        vm.prank(ADMIN);
        usdc.approve(address(treasury), amt);
        vm.prank(ADMIN);
        treasury.deposit(orgId, amt);
    }

    function testDeterministic_CustodyDeficitAllEntryPoints() public {
        _deposit(100_000_000);
        bytes32 p1 = keccak256("p1");
        bytes32 c1 = treasury.computeCommitmentId(84532, ORIGIN, orgId, p1);
        vm.prank(ORIGIN);
        treasury.approveCommitment(
            orgId,
            c1,
            84532,
            ORIGIN,
            p1,
            BENEFICIARY,
            50_000_000
        );

        vm.prank(address(treasury));
        usdc.transfer(address(0xDEAD), 20_000_000);
        assert(treasury.custodyDeficit() == 20_000_000);

        bytes memory deficitErr = abi.encodeWithSelector(
            PactTreasury.CustodyDeficit.selector,
            uint256(100_000_000),
            uint256(80_000_000)
        );

        vm.prank(MANAGER);
        vm.expectRevert(deficitErr);
        treasury.withdrawAvailable(orgId, BENEFICIARY, 10_000_000);

        vm.prank(VERIFIER);
        vm.expectRevert(deficitErr);
        treasury.settleMilestone(orgId, c1, 1, BENEFICIARY, 10_000_000);

        vm.prank(address(gateway));
        vm.expectRevert(deficitErr);
        treasury.settleRemoteMilestone(
            orgId,
            c1,
            1,
            BENEFICIARY,
            10_000_000,
            84532,
            ORIGIN
        );

        bytes32 p2 = keccak256("p2");
        bytes32 c2 = treasury.computeCommitmentId(84532, ORIGIN, orgId, p2);
        vm.prank(ORIGIN);
        vm.expectRevert(deficitErr);
        treasury.approveCommitment(
            orgId,
            c2,
            84532,
            ORIGIN,
            p2,
            BENEFICIARY,
            20_000_000
        );

        bytes32 p3 = keccak256("p3");
        bytes32 c3 = treasury.computeCommitmentId(84532, ORIGIN, orgId, p3);
        vm.prank(ORIGIN);
        uint8 st3 = treasury.approveCommitment(
            orgId,
            c3,
            84532,
            ORIGIN,
            p3,
            BENEFICIARY,
            80_000_000
        );
        assert(st3 == uint8(PactTreasury.CommitmentStatus.APPROVED_UNFUNDED));

        vm.prank(ADMIN);
        vm.expectRevert(deficitErr);
        treasury.reconsiderCommitments(orgId, 5);

        vm.prank(address(gateway));
        vm.expectRevert(deficitErr);
        treasury.reconsiderRemoteCommitments(orgId, 5);

        _deposit(10_000_000);
        assert(treasury.custodyDeficit() == 20_000_000);

        vm.prank(ADMIN);
        treasury.cancelCommitment(orgId, c1, 84532, ORIGIN, p1);
        (, uint256 resAfterCancel, , , ) = treasury.getOrgAccounting(orgId);
        assert(resAfterCancel == 0);

        usdc.mint(address(this), 20_000_000);
        usdc.transfer(address(treasury), 20_000_000);
        assert(treasury.custodyDeficit() == 0);
        assert(treasury.unallocatedUsdcCustody() == 0);

        vm.prank(MANAGER);
        treasury.withdrawAvailable(orgId, BENEFICIARY, 10_000_000);
        assert(usdc.balanceOf(BENEFICIARY) == 10_000_000);
    }

    function testDeterministic_ZeroFunded26ItemContinuation() public {
        for (uint256 i = 0; i < 25; i++) {
            bytes32 p = keccak256(abi.encode("big", i));
            bytes32 cid = treasury.computeCommitmentId(84532, ORIGIN, orgId, p);
            vm.prank(ORIGIN);
            treasury.approveCommitment(
                orgId,
                cid,
                84532,
                ORIGIN,
                p,
                BENEFICIARY,
                100_000_000
            );
        }

        bytes32 p26 = keccak256("small-26");
        bytes32 cid26 = treasury.computeCommitmentId(84532, ORIGIN, orgId, p26);
        vm.prank(ORIGIN);
        treasury.approveCommitment(
            orgId,
            cid26,
            84532,
            ORIGIN,
            p26,
            BENEFICIARY,
            10_000_000
        );

        _deposit(10_000_000);

        vm.prank(address(gateway));
        (uint256 s1, uint256 f1, bool cont1) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        assert(s1 == 25);
        assert(f1 == 0);
        assert(cont1);

        vm.prank(address(gateway));
        (uint256 s2, uint256 f2, bool cont2) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        assert(s2 == 1);
        assert(f2 == 1);
        assert(!cont2);
        assert(!treasury.isQueuedUnfunded(orgId, cid26));
        assert(treasury.getReconsiderationState(orgId).count == 25);
    }

    function testDeterministic_ActivePassQueueMutations() public {
        PactTreasuryInvariantHandler h = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );
        bytes32 o0 = h.orgIds(0);

        // Queue 4 unfunded commitments: [0]=50, [1]=50, [2]=50, [3]=50
        h.approveCommitment(0, 0, 0, 49_999_999, false);
        h.approveCommitment(0, 0, 0, 49_999_999, false);
        h.approveCommitment(0, 0, 0, 49_999_999, false);
        h.approveCommitment(0, 0, 0, 49_999_999, false);

        // Deposit 10 USDC (insufficient for 50 USDC), start active pass scanning 2 items
        h.deposit(0, 9_999_999);
        h.reconsider(0, 1, false); // maxScan=2 -> scans [0],[1], funds 0, cursor at [2], rem=2
        assert(treasury.getReconsiderationState(o0).remainingInPass == 2);
        assert(
            treasury.getReconsiderationState(o0).scanCursor ==
                h.getOrgCommitmentIdAt(o0, 2)
        );

        // 1. Remove already-inspected node [0] (head) during active pass
        h.cancelCommitment(0, 0, false, false);
        assert(treasury.getReconsiderationState(o0).remainingInPass == 2);
        assert(
            treasury.getReconsiderationState(o0).head ==
                h.getOrgCommitmentIdAt(o0, 1)
        );

        // 2. Remove current scanCursor [2] during active pass
        h.cancelCommitment(0, 2, false, false);
        assert(treasury.getReconsiderationState(o0).remainingInPass == 1);
        assert(
            treasury.getReconsiderationState(o0).scanCursor ==
                h.getOrgCommitmentIdAt(o0, 3)
        );

        // 3. Append new unfunded commitment [4] (20 USDC > 10 USDC avail) during active pass
        h.approveCommitment(0, 0, 0, 19_999_999, false);
        assert(treasury.getReconsiderationState(o0).count == 3); // [1],[3],[4]
        assert(treasury.getReconsiderationState(o0).remainingInPass == 1);

        // 4. Remove pending tail [4] during active pass, then re-append [5] (20 USDC)
        h.cancelCommitment(0, 4, false, false);
        h.approveCommitment(0, 0, 0, 19_999_999, false);

        // 5. Additional deposit + funded commitment cancellation releasing liquidity mid-pass
        h.deposit(0, 39_999_999); // +40 USDC -> avail = 50 USDC
        h.approveCommitment(0, 0, 0, 9_999_999, false); // funded [6] 10 USDC -> avail = 40 USDC
        h.cancelCommitment(0, 6, false, false); // releases 10 USDC -> avail = 50 USDC

        // 6. Finish active pass (maxScan=1 -> inspects [3]=50 USDC -> funds [3]!)
        h.reconsider(0, 0, false); // scanSeed=0 -> maxScan=1
        assert(
            h.getGhostCommitment(o0, h.getOrgCommitmentIdAt(o0, 3)).wasFunded
        );
        assert(treasury.getReconsiderationState(o0).remainingInPass == 0);
        assert(h.getRefQueueLength(o0) == treasury.getReconsiderationState(o0).count);
    }

    function testDeterministic_AllTransitionsAndCoverage() public {
        PactTreasuryInvariantHandler h = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );

        // 1. Deposits & Withdrawals across 2 orgs
        h.deposit(0, 99_999_999); // 100 USDC
        h.deposit(1, 49_999_999); // 50 USDC
        h.withdraw(0, 0, 9_999_999); // 10 USDC -> Org 0 bal = 90 USDC

        // 2. Funded & Unfunded approvals + duplicate + conflict
        h.approveCommitment(0, 0, 0, 59_999_999, false); // id 0: 60 USDC funded
        h.approveCommitment(0, 1, 1, 79_999_999, false); // id 1: 80 USDC unfunded
        h.approveCommitment(0, 0, 0, 0, true); // duplicate funded
        h.approveCommitment(0, 0, 0, 1, true); // conflicting funded

        // 3. Local partial, duplicate partial, conflicting milestones, remote complete, duplicate complete
        h.settleMilestone(0, 0, 19_999_999, false, 0); // local partial 20 USDC (seq 1)
        h.settleMilestone(0, 0, 0, true, 4); // remote duplicate replay on seq 1
        h.settleMilestone(0, 0, 0, true, 1); // conflicting amount on seq 1 -> ConflictingMilestone
        h.settleMilestone(0, 0, 0, false, 2); // conflicting beneficiary on seq 1 -> ConflictingMilestone
        h.settleMilestone(0, 0, 3, true, 0); // remote complete remaining 40 USDC (seq 2)
        h.settleMilestone(0, 0, 0, false, 4); // local duplicate complete no-op on seq 2

        // 4. Local & Remote funded cancellations + partial cancel + duplicate
        h.approveCommitment(0, 2, 2, 9_999_999, false); // id 2: 10 USDC funded
        h.cancelCommitment(0, 2, false, false); // local cancel funded
        h.cancelCommitment(0, 2, true, false); // duplicate cancel no-op

        h.approveCommitment(0, 0, 2, 19_999_999, false); // id 3: 20 USDC funded
        h.settleMilestone(0, 3, 10_000_000, true, 0); // remote partial 10_000_001
        h.cancelCommitment(0, 3, true, false); // remote cancel partially paid

        // 5. Unfunded cancel & tombstone + late approval rejection
        h.cancelCommitment(0, 1, true, false); // cancel unfunded
        h.cancelCommitment(0, 0, false, true); // tombstone (id 4)
        h.approveCommitment(0, 0, 4, 1, true); // late approval after tombstone

        // 6. Local & remote reconsideration + zero-funded advance + completed pass + no-op
        h.approveCommitment(1, 1, 0, 89_999_999, false); // 90 USDC unfunded
        h.deposit(1, 49_999_999); // +50 USDC -> bal 100
        h.reconsider(1, 5, false); // local reconsider productive

        h.approveCommitment(1, 2, 1, 79_999_999, false); // 80 USDC unfunded
        h.deposit(1, 79_999_999); // +80 USDC -> avail 90
        h.reconsider(1, 5, true); // remote reconsider productive
        h.reconsider(1, 5, true); // remote reconsider idempotent no-op

        // 7. Token failure injection & recovery
        h.toggleTokenFailure(true, true);
        h.deposit(0, 1_000_000); // expected rejected ERC20TransferFromFailed
        h.withdraw(0, 0, 1_000_000); // expected rejected ERC20TransferFailed
        h.toggleTokenFailure(false, false);
        h.deposit(0, 999_999); // recovery succeeds

        // 8. Custody deficit, unsolicited, role/origin/org toggles + restore + unauthorized
        h.injectOrRecoverCustodyDeficit(true, 10_000_000);
        h.withdraw(0, 0, 1_000_000); // expected rejected CustodyDeficit
        h.injectOrRecoverCustodyDeficit(false, 10_000_000);
        h.sendUnsolicitedUsdc(5_000_000);

        h.toggleRole(0, 0); // revoke manager
        h.withdraw(0, 0, 1_000_000); // rejected UnauthorizedRole
        h.toggleRole(0, 0); // restore manager

        h.toggleOrigin(0, 1); // revoke eth origin
        h.approveCommitment(0, 1, 0, 1_000_000, false); // rejected UnauthorizedOrigin
        h.toggleOrigin(0, 1); // restore eth origin

        h.toggleOrgActive(0); // deactivate org 0
        h.deposit(0, 1_000_000); // rejected OrganizationNotActive
        h.toggleOrgActive(0); // reactivate org 0

        h.attemptUnauthorizedCalls(1);

        _assertAndEmit("deposit", h.opDeposit, true, true, false);
        _assertAndEmit("withdraw", h.opWithdraw, true, true, false);
        _assertAndEmit("approveFunded", h.opApproveFunded, true, true, true);
        _assertAndEmit("approveUnfunded", h.opApproveUnfunded, true, false, false);
        _assertAndEmit("settlePartial", h.opSettlePartial, true, true, false);
        _assertAndEmit("settleComplete", h.opSettleComplete, true, false, true);
        _assertAndEmit("cancelFunded", h.opCancelFunded, true, false, true);
        _assertAndEmit("cancelUnfunded", h.opCancelUnfunded, true, false, false);
        _assertAndEmit("cancelTombstone", h.opCancelTombstone, true, false, false);
        _assertAndEmit("reconsiderProductive", h.opReconsiderProductive, true, false, false);
        _assertAndEmit("reconsiderNoOp", h.opReconsiderNoOp, false, false, true);
        _assertAndEmit("tokenFailure", h.opTokenFailure, true, true, false);
        _assertAndEmit("depositTokenFail", h.opDepositTokenFail, false, true, false);
        _assertAndEmit("withdrawTokenFail", h.opWithdrawTokenFail, false, true, false);
        _assertAndEmit("unsolicited", h.opUnsolicited, true, false, false);
        _assertAndEmit("deficitInject", h.opDeficitInject, true, false, false);
        _assertAndEmit("deficitRecover", h.opDeficitRecover, true, false, false);
        _assertAndEmit("unauthorized", h.opUnauthorized, false, true, false);

        (uint256 cfS, , , ) = h.opCancelFunded();
        assert(cfS == 2);
    }

    function testDeterministic_FailedSettlementAndRecovery() public {
        PactTreasuryInvariantHandler h = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );
        bytes32 o0 = h.orgIds(0);
        address ben0 = h.beneficiaries(0);

        h.deposit(0, 99_999_999); // 100 USDC
        h.approveCommitment(0, 0, 0, 59_999_999, false); // 60 USDC funded
        bytes32 cid = h.getOrgCommitmentIdAt(o0, 0);

        // Force outgoing token failure
        h.toggleTokenFailure(true, false);

        // Local settlement fails atomically
        h.settleMilestone(0, 0, 19_999_999, false, 0);
        (, uint256 erLocal, uint256 ufLocal, ) = h.opSettleLocalTokenFail();
        assert(erLocal == 1 && ufLocal == 0);
        assert(usdc.balanceOf(ben0) == 0);
        {
            (uint256 b1, uint256 r1, , uint256 p1, ) = treasury
                .getOrgAccounting(o0);
            assert(b1 == 100_000_000 && r1 == 60_000_000 && p1 == 0);
        }

        // Remote settlement fails atomically
        h.settleMilestone(0, 0, 19_999_999, true, 0);
        (, uint256 erRem1, uint256 ufRem1, ) = h.opSettleRemoteTokenFail();
        assert(erRem1 == 1 && ufRem1 == 0);
        assert(usdc.balanceOf(ben0) == 0);

        // Restore normal token behavior and retry local partial settlement (20 USDC)
        h.toggleTokenFailure(false, false);
        h.settleMilestone(0, 0, 19_999_999, false, 0);
        assert(usdc.balanceOf(ben0) == 20_000_000);
        {
            (uint256 b2, uint256 r2, , uint256 p2, ) = treasury
                .getOrgAccounting(o0);
            assert(b2 == 80_000_000 && r2 == 40_000_000 && p2 == 20_000_000);
        }

        // Replay local partial settlement -> no duplicate payment
        h.settleMilestone(0, 0, 0, false, 4);
        assert(usdc.balanceOf(ben0) == 20_000_000);

        // Force outgoing failure on remote complete settlement, then recover & replay
        h.toggleTokenFailure(true, false);
        h.settleMilestone(0, 0, 3, true, 0);
        (, uint256 erRem2, , ) = h.opSettleRemoteTokenFail();
        assert(erRem2 == 2);
        assert(usdc.balanceOf(ben0) == 20_000_000);

        h.toggleTokenFailure(false, false);
        h.settleMilestone(0, 0, 3, true, 0); // remote complete (40 USDC)
        assert(usdc.balanceOf(ben0) == 60_000_000);
        {
            (uint256 b3, uint256 r3, , uint256 p3, ) = treasury
                .getOrgAccounting(o0);
            assert(b3 == 40_000_000 && r3 == 0 && p3 == 60_000_000);
        }
        (, , , , , uint8 stFinal, ) = treasury.getCommitment(o0, cid);
        assert(stFinal == uint8(PactTreasury.CommitmentStatus.COMPLETED));

        // Replay remote complete settlement -> idempotent no-op
        h.settleMilestone(0, 0, 0, true, 4);
        assert(usdc.balanceOf(ben0) == 60_000_000);
        emit OpCoverage("settleLocalTokenFail", 0, 1, 0, 0);
        emit OpCoverage("settleRemoteTokenFail", 0, 2, 0, 0);
    }

    function testDeterministic_PermissionAndOrgRecoveryJourneys() public {
        PactTreasuryInvariantHandler h = new PactTreasuryInvariantHandler(
            usdc,
            registry,
            treasury,
            gateway
        );
        bytes32 o0 = h.orgIds(0);
        address ben0 = h.beneficiaries(0);

        h.deposit(0, 99_999_999); // 100 USDC

        // 1. Treasury manager revoke -> reject -> restore -> succeed
        h.toggleRole(0, 0); // revoke manager
        h.withdraw(0, 0, 9_999_999);
        assert(treasury.availableFunds(o0) == 100_000_000);
        h.toggleRole(0, 0); // restore manager
        h.withdraw(0, 0, 9_999_999); // 10 USDC withdrawn
        assert(treasury.availableFunds(o0) == 90_000_000);
        assert(usdc.balanceOf(ben0) == 10_000_000);

        // 2. Governance executor revoke -> reject -> restore -> succeed
        h.toggleRole(0, 1); // revoke executor
        h.approveCommitment(0, 0, 0, 29_999_999, false);
        assert(treasury.availableFunds(o0) == 90_000_000);
        h.toggleRole(0, 1); // restore executor
        h.approveCommitment(0, 0, 0, 29_999_999, false); // 30 USDC funded
        (, uint256 resAfterApp, uint256 availAfterApp, , ) = treasury
            .getOrgAccounting(o0);
        assert(resAfterApp == 30_000_000 && availAfterApp == 60_000_000);

        // 3. Milestone verifier revoke -> reject -> restore -> succeed
        h.toggleRole(0, 2); // revoke verifier
        h.settleMilestone(0, 0, 9_999_998, false, 0);
        assert(usdc.balanceOf(ben0) == 10_000_000);
        h.toggleRole(0, 2); // restore verifier
        h.settleMilestone(0, 0, 9_999_998, false, 0); // 9_999_999 settled (9_999_998%3 != 0)
        assert(usdc.balanceOf(ben0) == 19_999_999);
        (uint256 balAfterSet, uint256 resAfterSet, , , ) = treasury
            .getOrgAccounting(o0);
        assert(balAfterSet == 80_000_001 && resAfterSet == 20_000_001);

        // 4. Origin deauthorize -> reject remote approval & settlement -> reauthorize -> succeed
        h.toggleOrigin(0, 1); // revoke eth origin
        h.approveCommitment(0, 1, 0, 9_999_999, false);
        h.toggleOrigin(0, 1); // restore eth origin
        h.approveCommitment(0, 1, 0, 9_999_999, false); // 10 USDC funded via eth
        h.settleMilestone(0, 1, 3, true, 0); // remote complete 10 USDC
        assert(usdc.balanceOf(ben0) == 29_999_999);

        // 5. Organization deactivate -> reject deposit/withdraw/approve/settle/cancel/reconsider -> reactivate -> succeed
        h.toggleOrgActive(0); // deactivate
        h.deposit(0, 9_999_999);
        h.withdraw(0, 0, 4_999_999);
        h.approveCommitment(0, 0, 0, 4_999_999, false);
        h.settleMilestone(0, 0, 3, false, 0);
        h.cancelCommitment(0, 0, false, false);
        h.reconsider(0, 1, false);
        (uint256 balInact, uint256 resInact, , , ) = treasury.getOrgAccounting(
            o0
        );
        assert(balInact == 70_000_001 && resInact == 20_000_001);

        h.toggleOrgActive(0); // reactivate
        h.settleMilestone(0, 0, 3, false, 0); // complete remaining 20_000_001
        assert(usdc.balanceOf(ben0) == 50_000_000);
        (uint256 balFinal, uint256 resFinal, , uint256 paidFinal, ) = treasury
            .getOrgAccounting(o0);
        assert(
            balFinal == 50_000_000 &&
                resFinal == 0 &&
                paidFinal == 40_000_000
        );
    }

    function _assertAndEmit(
        string memory name,
        function() external view returns (uint256, uint256, uint256, uint256) fn,
        bool reqSucc,
        bool reqRej,
        bool reqNoOp
    ) internal {
        (uint256 s, uint256 er, uint256 uf, uint256 noOp) = fn();
        assert(uf == 0);
        if (reqSucc) assert(s > 0);
        if (reqRej) assert(er > 0);
        if (reqNoOp) assert(noOp > 0);
        emit OpCoverage(name, s, er, uf, noOp);
    }
}

```

## 4. Relevant Source & Configuration Verification (`foundry.toml` & `TestUSDCFixture.sol`)
```toml
[profile.default]
src = "src"
test = "test"
script = "script"
out = "out"
libs = ["lib"]
solc_version = "0.8.29"
evm_version = "cancun"
optimizer = true
optimizer_runs = 200

[fuzz]
runs = 1000

[invariant]
runs = 256
depth = 64
fail_on_revert = false

```
```solidity
// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {IERC20Minimal} from "../../src/interfaces/IERC20Minimal.sol";

/// @title TestUSDCFixture
/// @notice Controlled local Foundry test fixture for 6-decimal USDC and adversarial ERC-20 behavior.
contract TestUSDCFixture is IERC20Minimal {
    uint8 public constant decimals = 6;

    mapping(address => uint256) public override balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    bool public forceFailTransfer;
    bool public forceFailTransferFrom;
    uint256 public feeOnTransferAmount;
    uint256 public outgoingFeeAmount;

    address public reenterTarget;
    bytes public reenterCalldata;
    bool public lastReenterSuccess;
    bytes public lastReenterReturnData;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function setForceFailTransfer(bool fail) external {
        forceFailTransfer = fail;
    }

    function setForceFailTransferFrom(bool fail) external {
        forceFailTransferFrom = fail;
    }

    function setFeeOnTransferAmount(uint256 fee) external {
        feeOnTransferAmount = fee;
    }

    function setOutgoingFeeAmount(uint256 fee) external {
        outgoingFeeAmount = fee;
    }

    function setReenterHook(address target, bytes calldata data) external {
        reenterTarget = target;
        reenterCalldata = data;
    }

    function transfer(
        address to,
        uint256 value
    ) external override returns (bool) {
        if (forceFailTransfer) {
            return false;
        }
        require(balanceOf[msg.sender] >= value, "insufficient");
        balanceOf[msg.sender] -= value;
        uint256 credited = value > outgoingFeeAmount
            ? value - outgoingFeeAmount
            : 0;
        balanceOf[to] += credited;

        if (reenterTarget != address(0)) {
            address target = reenterTarget;
            bytes memory payload = reenterCalldata;
            reenterTarget = address(0);
            (bool ok, bytes memory ret) = target.call(payload);
            lastReenterSuccess = ok;
            lastReenterReturnData = ret;
        }
        return true;
    }

    function transferFrom(
        address from,
        address to,
        uint256 value
    ) external override returns (bool) {
        if (forceFailTransferFrom) {
            return false;
        }
        uint256 allowed = allowance[from][msg.sender];
        require(allowed >= value, "allowance");
        require(balanceOf[from] >= value, "insufficient");

        allowance[from][msg.sender] = allowed - value;
        balanceOf[from] -= value;

        uint256 credited = value > feeOnTransferAmount
            ? value - feeOnTransferAmount
            : 0;
        balanceOf[to] += credited;

        if (reenterTarget != address(0)) {
            address target = reenterTarget;
            bytes memory payload = reenterCalldata;
            reenterTarget = address(0);
            (bool ok, bytes memory ret) = target.call(payload);
            lastReenterSuccess = ok;
            lastReenterReturnData = ret;
        }
        return true;
    }
}

```

## 5. F06, F08, F09, and F10 Correction Summary & Traceability
| Finding | Resolution & Source-Level Evidence |
|---|---|
| **F06** (Complete failure atomicity) | Extended `StateSnapshot` & `_assertUnchanged` in `PactTreasuryInvariantHandler.sol` with `otherOrgPaid`, `otherOrgReleased`, and `ReconsiderationState.lastSequence`. Added `_isReconsiderStateUnchanged` so 0-scanned/0-funded reconsideration calls that update pass/liquidity metadata are classified as `opReconsiderCompletedPass.succeeded`, never `idempotentNoOp`. |
| **F08** (Explicit failed settlement & recovery) | Added `opDepositTokenFail`, `opWithdrawTokenFail`, `opSettleLocalTokenFail`, `opSettleRemoteTokenFail` in `PactTreasuryInvariantHandler.sol` and `testDeterministic_FailedSettlementAndRecovery` in `PactTreasury.invariant.t.sol` verifying local + remote settlement transfer failure (`ERC20TransferFailed`), unchanged state, recovery after restoring token behavior, and replay idempotency. |
| **F09** (Non-vacuous `NONE` lifecycle verification) | Added `invariant_unapprovedCommitmentRemainsNone` in `PactTreasury.invariant.t.sol` asserting a genuinely absent canonical commitment ID has `status == NONE`, zero amounts/reservations, no queue membership/node links, and no settled milestone. |
| **F10** (Deterministic recovery & coverage accuracy) | Added `testDeterministic_PermissionAndOrgRecoveryJourneys` verifying manager, executor, verifier, origin, and org deactivation rejection-and-recovery journeys with actual `treasury` state assertions; cleaned up comments and separated local/remote settlement & cancellation coverage. |

## 6. Actual Deterministic Rejection-and-Recovery Evidence (`evidence/m1/m106-v3-deterministic-coverage.txt`)
```text
=== PACT M1.06 V3 DETERMINISTIC TARGETED & COVERAGE ===
Mon Nov 30 21:14:38 UTC 2026
No files changed, compilation skipped

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 16.40ms (43.90ms CPU time)

Ran 1 test suite in 19.19ms (16.40ms CPU time): 6 tests passed, 0 failed, 0 skipped (6 total tests)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
    ├─ emit OpCoverage(action: "deposit", succeeded: 5, expectedRejected: 1, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "withdraw", succeeded: 1, expectedRejected: 2, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "approveFunded", succeeded: 3, expectedRejected: 2, unexpectedFailed: 0, idempotentNoOp: 1)
    ├─ emit OpCoverage(action: "approveUnfunded", succeeded: 3, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 1)
    ├─ emit OpCoverage(action: "settlePartial", succeeded: 2, expectedRejected: 2, unexpectedFailed: 0, idempotentNoOp: 1)
    ├─ emit OpCoverage(action: "settleComplete", succeeded: 1, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 1)
    ├─ emit OpCoverage(action: "cancelFunded", succeeded: 2, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 1)
    ├─ emit OpCoverage(action: "cancelUnfunded", succeeded: 1, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "cancelTombstone", succeeded: 1, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "reconsiderProductive", succeeded: 2, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "reconsiderNoOp", succeeded: 0, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 1)
    ├─ emit OpCoverage(action: "tokenFailure", succeeded: 2, expectedRejected: 2, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "depositTokenFail", succeeded: 0, expectedRejected: 1, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "withdrawTokenFail", succeeded: 0, expectedRejected: 1, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "unsolicited", succeeded: 1, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "deficitInject", succeeded: 1, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "deficitRecover", succeeded: 1, expectedRejected: 0, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "unauthorized", succeeded: 0, expectedRejected: 1, unexpectedFailed: 0, idempotentNoOp: 0)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
    ├─ emit OpCoverage(action: "settleLocalTokenFail", succeeded: 0, expectedRejected: 1, unexpectedFailed: 0, idempotentNoOp: 0)
    ├─ emit OpCoverage(action: "settleRemoteTokenFail", succeeded: 0, expectedRejected: 2, unexpectedFailed: 0, idempotentNoOp: 0)
EXIT_CODE=0

```

## 7. Full Multi-Seed Execution Logs (`evidence/m1/m106-v3-invariant-seeds.txt`)
```text
=== PACT M1.06 V3 MULTI-SEED STATEFUL INVARIANT VERIFICATION ===
Mon Nov 30 21:14:40 UTC 2026
forge 0.3.0 (5a8bd89 2024-12-20T08:46:21.555250780Z)
=== SEED: 0x1111 ===
No files changed, compilation skipped

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 18.27s (49.83ms CPU time)

Ran 7 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryInvariantTest
[PASS] invariant_aggregateAccountingEqualsSumOfOrgs() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_commitmentsConservationAndStatus() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_custodyReconciliation() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_orgAccountingMatchesIndependentGhost() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_queueStructureConsistent() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_unapprovedCommitmentRemainsNone() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_zeroUnexpectedFailures() (runs: 256, calls: 16384, reverts: 0)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 18.27s (59.42s CPU time)

Ran 2 test suites in 18.28s (36.54s CPU time): 13 tests passed, 0 failed, 0 skipped (13 total tests)
=== SEED: 0x2222 ===
No files changed, compilation skipped

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 19.95s (43.44ms CPU time)

Ran 7 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryInvariantTest
[PASS] invariant_aggregateAccountingEqualsSumOfOrgs() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_commitmentsConservationAndStatus() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_custodyReconciliation() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_orgAccountingMatchesIndependentGhost() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_queueStructureConsistent() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_unapprovedCommitmentRemainsNone() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_zeroUnexpectedFailures() (runs: 256, calls: 16384, reverts: 0)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 21.21s (70.79s CPU time)

Ran 2 test suites in 21.21s (41.15s CPU time): 13 tests passed, 0 failed, 0 skipped (13 total tests)
=== SEED: 0x3333 ===
No files changed, compilation skipped

Ran 7 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryInvariantTest
[PASS] invariant_aggregateAccountingEqualsSumOfOrgs() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_commitmentsConservationAndStatus() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_custodyReconciliation() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_orgAccountingMatchesIndependentGhost() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_queueStructureConsistent() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_unapprovedCommitmentRemainsNone() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_zeroUnexpectedFailures() (runs: 256, calls: 16384, reverts: 0)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 23.90s (80.15s CPU time)

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 23.90s (34.85ms CPU time)

Ran 2 test suites in 23.91s (47.79s CPU time): 13 tests passed, 0 failed, 0 skipped (13 total tests)
EXIT_CODE=0

```

## 8. Full Regression & Elevated 10,001-Run Fuzz Results
```text
=== PACT M1.06 V3 FULL REGRESSION ===
Mon Nov 30 21:15:50 UTC 2026
forge 0.3.0 (5a8bd89 2024-12-20T08:46:21.555250780Z)
No files changed, compilation skipped

Ran 7 tests for test/unit/PactOriginProbe.t.sol:PactOriginProbeTest
[PASS] testAuthorizedRequest() (gas: 30587)
[PASS] testFuzzPositiveAmount(uint256) (runs: 1001, μ: 30734, ~: 30734)
[PASS] testRejectInvalidOperator() (gas: 33106)
[PASS] testRejectUnauthorizedOperator() (gas: 142986)
[PASS] testRejectZeroAmount() (gas: 8596)
[PASS] testRequestIdDerivation() (gas: 30116)
[PASS] testUniqueRequestIds() (gas: 33830)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 46.75ms (46.15ms CPU time)

Ran 17 tests for test/unit/PactReactiveProbe.t.sol:PactReactiveProbeTest
[PASS] testConfigureDestination() (gas: 30009)
[PASS] testFuzzRejectUnauthorizedAdministrator(address) (runs: 1001, μ: 9075, ~: 9084)
[PASS] testInitialConfiguration() (gas: 13081)
[PASS] testRejectDestinationReplacement() (gas: 32966)
[PASS] testRejectExcessivePayment() (gas: 7252)
[PASS] testRejectInvalidAdministrator() (gas: 36632)
[PASS] testRejectReactionBeforeDestination() (gas: 12117)
[PASS] testRejectRegistrationBeforeDestination() (gas: 11004)
[PASS] testRejectUnauthorizedConfiguration() (gas: 8904)
[PASS] testRejectUnauthorizedOriginRegistration() (gas: 33354)
[PASS] testRejectUnauthorizedPayment() (gas: 7216)
[PASS] testRejectUnauthorizedReaction() (gas: 34549)
[PASS] testRejectUnregisteredOriginEvent() (gas: 36654)
[PASS] testRejectUnsupportedOrigin() (gas: 33178)
[PASS] testRejectZeroDestination() (gas: 8597)
[PASS] testRejectZeroOperator() (gas: 33252)
[PASS] testRejectZeroOriginAddress() (gas: 33138)
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 41.77ms (41.45ms CPU time)

Ran 13 tests for test/unit/PactDestinationProbe.t.sol:PactDestinationProbeTest
[PASS] testAuthorizedServicePayment() (gas: 42938)
[PASS] testDuplicateCallbackIsIdempotent() (gas: 240906)
[PASS] testFuzzDuplicateProtection(uint128) (runs: 1001, μ: 241175, ~: 241175)
[PASS] testRejectConflictingDuplicate() (gas: 238606)
[PASS] testRejectExcessivePayment() (gas: 7175)
[PASS] testRejectIncorrectReactiveSender() (gas: 9999)
[PASS] testRejectInvalidExecutionId() (gas: 9917)
[PASS] testRejectUnauthorizedPayment() (gas: 7106)
[PASS] testRejectUnauthorizedProxy() (gas: 9887)
[PASS] testRejectUnsupportedOrigin() (gas: 9831)
[PASS] testRejectWrongDestinationChain() (gas: 36967)
[PASS] testRejectZeroAmount() (gas: 9935)
[PASS] testValidCallback() (gas: 239188)
Suite result: ok. 13 passed; 0 failed; 0 skipped; finished in 116.06ms (115.15ms CPU time)

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 49.06ms (47.23ms CPU time)

Ran 9 tests for test/unit/PactOrganizationRegistry.t.sol:PactOrganizationRegistryTest
[PASS] testCannotRevokePrimaryAdminWithoutTransfer() (gas: 143595)
[PASS] testConfigureSupportedOriginsAndRejectArbitrum() (gas: 220718)
[PASS] testCreateOrganizationAndInitialAdmin() (gas: 130764)
[PASS] testCrossOrganizationIsolation() (gas: 235971)
[PASS] testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation(address,address) (runs: 1001, μ: 235319, ~: 235789)
[PASS] testGrantAndRevokeRoles() (gas: 141811)
[PASS] testInactiveOrganizationDisablesRolesAndOrigins() (gas: 186765)
[PASS] testRejectInvalidOrganizationCreation() (gas: 11246)
[PASS] testTransferOrgAdminSelfTransferIsSafelyIdempotent() (gas: 161891)
Suite result: ok. 9 passed; 0 failed; 0 skipped; finished in 198.21ms (197.82ms CPU time)

Ran 17 tests for test/unit/PactTreasuryCustody.t.sol:PactTreasuryCustodyTest
[PASS] testAcceptConfiguredBaseSepoliaUsdcAddress() (gas: 3820450)
[PASS] testConstructorRejectsZeroAddresses() (gas: 185109)
[PASS] testDepositAndAuthoritativeAccounting() (gas: 209974)
[PASS] testFuzzMultiOrgAccountingIsolation(uint96,uint96,uint96) (runs: 1001, μ: 227447, ~: 237052)
[PASS] testInactiveOrgInsufficientAllowanceBalanceRevokedManagerAndInvalidWithdraw() (gas: 235444)
[PASS] testReactiveGatewayOneTimeConfigurationByProtocolAdmin() (gas: 155524)
[PASS] testReentrancyBlockedOnDepositAndWithdraw() (gas: 277836)
[PASS] testRejectIncorrectBaseSepoliaUsdc() (gas: 68865)
[PASS] testRejectInvalidDeposits() (gas: 149871)
[PASS] testRejectOutgoingTransferMismatchAndFailedWithdrawal() (gas: 209545)
[PASS] testRejectRegistryWithoutBytecode() (gas: 71561)
[PASS] testRejectTokenWithoutBytecode() (gas: 68901)
[PASS] testRejectUnsupportedTreasuryChain() (gas: 68748)
[PASS] testTreasuryRejectsNativeEthTransfers() (gas: 15103)
[PASS] testUnsolicitedTransferCannotBeSpentByOrganizations() (gas: 163372)
[PASS] testWithdrawAvailableAuthorizationAndIsolation() (gas: 181734)
[PASS] testWithdrawalReentrancyBlocked() (gas: 303740)
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 479.65ms (480.18ms CPU time)

Ran 14 tests for test/unit/PactTreasuryReservations.t.sol:PactTreasuryReservationsTest
[PASS] testCompetingApprovalsReverseOrderRemainsSolvent() (gas: 718996)
[PASS] testCrossOrganizationReservationIsolation() (gas: 1136637)
[PASS] testFuzzCompetingApprovalsPreserveSolvency(uint64,uint64,uint64) (runs: 1001, μ: 718305, ~: 745511)
[PASS] testLocalCallerCannotImpersonateRemoteOrigin() (gas: 128165)
[PASS] testMandatoryReservationScenario() (gas: 817036)
[PASS] testRejectConflictingApprovalAndInvalidIds() (gas: 402021)
[PASS] testRejectConflictingBeneficiary() (gas: 378559)
[PASS] testRejectCrossOrganizationExecutor() (gas: 182531)
[PASS] testRejectInactiveOrganizationApproval() (gas: 137790)
[PASS] testRejectInvalidApprovalInputs() (gas: 193601)
[PASS] testRejectLocalOriginImpersonation() (gas: 163107)
[PASS] testRejectRevokedOriginApproval() (gas: 165740)
[PASS] testRejectTreasuryAsRecipient() (gas: 146860)
[PASS] testRejectUnsupportedApprovalChain() (gas: 29642)
Suite result: ok. 14 passed; 0 failed; 0 skipped; finished in 491.81ms (495.08ms CPU time)

Ran 25 tests for test/unit/PactTreasurySettlement.t.sol:PactTreasurySettlementTest
[PASS] testAcceptDifferentAuthorizedSettlementOrigin() (gas: 661263)
[PASS] testCrossOrganizationSettlementIsolation() (gas: 1105304)
[PASS] testCustodyDeficitBlocksFinancialOutflows() (gas: 567891)
[PASS] testFuzzDynamicSettlement(uint96,uint96,uint96,uint256) (runs: 1001, μ: 556593, ~: 559928)
[PASS] testGatewayAndLocalReplayProtection() (gas: 663521)
[PASS] testMandatorySettlementScenario() (gas: 939492)
[PASS] testMultipleDynamicMilestones() (gas: 603867)
[PASS] testRejectConflictingLocalRemoteReplay() (gas: 560657)
[PASS] testRejectConflictingMilestoneReplay() (gas: 529118)
[PASS] testRejectCrossOrganizationSettlementOrigin() (gas: 517297)
[PASS] testRejectGatewayLocalSettlementBypass() (gas: 379866)
[PASS] testRejectIncorrectActualSourceContract() (gas: 414442)
[PASS] testRejectInvalidSettlementInputs() (gas: 468268)
[PASS] testRejectNewPaymentAfterCompletion() (gas: 478579)
[PASS] testRejectPrivilegedGatewayLocalBypass() (gas: 411196)
[PASS] testRejectRevokedActualSettlementOrigin() (gas: 421196)
[PASS] testRejectRevokedVerifier() (gas: 393586)
[PASS] testRejectSettlementTransferMismatch() (gas: 644296)
[PASS] testRejectUnauthorizedRemoteCaller() (gas: 378448)
[PASS] testRejectUnauthorizedSettlement() (gas: 435543)
[PASS] testRejectUnfundedSettlement() (gas: 507255)
[PASS] testRejectUnknownCommitment() (gas: 55418)
[PASS] testRejectUnsupportedSettlementSourceChain() (gas: 381502)
[PASS] testSettlementReentrancyBlocked() (gas: 732545)
[PASS] testSettlementTransferFailureRollsBackCompletely() (gas: 627989)
Suite result: ok. 25 passed; 0 failed; 0 skipped; finished in 970.71ms (977.72ms CPU time)

Ran 78 tests for test/unit/PactTreasuryCancellation.t.sol:PactTreasuryCancellationTest
[PASS] testActivePassAppendNewCommitment() (gas: 1406791)
[PASS] testActivePassCancellationCompletesPass() (gas: 840424)
[PASS] testActivePassCancellationReleasesLiquidity() (gas: 1154301)
[PASS] testActivePassNewLiquidityRevisitsHead() (gas: 968208)
[PASS] testActivePassRemoveCursor() (gas: 1051998)
[PASS] testActivePassRemoveInspectedNode() (gas: 1072029)
[PASS] testActivePassRemoveNewlyAppendedNode() (gas: 1341858)
[PASS] testActivePassRemovePendingTail() (gas: 1048387)
[PASS] testAdminCancellationAfterOriginRevocation() (gas: 416019)
[PASS] testAuthorizedExecutorCancellation() (gas: 395120)
[PASS] testAuthorizedExecutorReconsideration() (gas: 614705)
[PASS] testAuthorizedManagerReconsideration() (gas: 624029)
[PASS] testCancelFullyFundedCommitment() (gas: 394797)
[PASS] testCancelPartiallyPaidCommitment() (gas: 529159)
[PASS] testCancelUnfundedCommitment() (gas: 451956)
[PASS] testCancellationBeforeApproval() (gas: 307073)
[PASS] testCancellationDuringCustodyDeficit() (gas: 576665)
[PASS] testCancellationPreservesNewLiquidity() (gas: 998084)
[PASS] testCancellationPreservesOtherCommitments() (gas: 1138198)
[PASS] testCrossOrganizationCancellationIsolation() (gas: 900867)
[PASS] testCrossOrganizationReconsiderationIsolation() (gas: 1204351)
[PASS] testDuplicateCancellationIsIdempotent() (gas: 540921)
[PASS] testDynamicBeneficiaryIsolation() (gas: 1023514)
[PASS] testEventCancellationLiquidity() (gas: 895088)
[PASS] testEventCompletedPassNoContinuation() (gas: 1157905)
[PASS] testEventDepositLiquidity() (gas: 519617)
[PASS] testEventNoLiquidityWithoutQueue() (gas: 122969)
[PASS] testEventReconsiderationFunding() (gas: 612645)
[PASS] testEventZeroFundedContinuation() (gas: 1188941)
[PASS] testFuzzDynamicCancellation(uint96,uint96,uint96) (runs: 1001, μ: 534299, ~: 534299)
[PASS] testFuzzDynamicFinancialJourney(uint64,uint64,uint64,uint64,uint8,bytes32) (runs: 1001, μ: 1046498, ~: 1046487)
[PASS] testFuzzRandomizedQueueFunding(bytes32,uint8,uint8,uint64) (runs: 1001, μ: 2072742, ~: 1783540)
[PASS] testLateFundedApprovalAfterCancellation() (gas: 536687)
[PASS] testLateUnfundedApprovalAfterCancellation() (gas: 508400)
[PASS] testLocalAndRemoteCancellationReplay() (gas: 543742)
[PASS] testManualRecoveryAfterCompletedPass() (gas: 1198059)
[PASS] testMeasureMaximumFundedBatchGas() (gas: 6360504)
[PASS] testMeasureMaximumSkippedBatchGas() (gas: 7539673)
[PASS] testQueueDuplicateApproval() (gas: 1076721)
[PASS] testQueueDuplicateRemoval() (gas: 1027790)
[PASS] testQueueRemoveHead() (gas: 1016560)
[PASS] testQueueRemoveMiddle() (gas: 934174)
[PASS] testQueueRemoveTail() (gas: 940231)
[PASS] testQueueReuseAfterEmpty() (gas: 7976408)
[PASS] testReconsiderAfterDeposit() (gas: 625107)
[PASS] testReconsiderAfterOriginReauthorization() (gas: 717154)
[PASS] testReconsiderEmptyQueue() (gas: 166499)
[PASS] testReconsiderMoreThanMaximumBatch() (gas: 15078189)
[PASS] testReconsiderRejectsCustodyDeficit() (gas: 670450)
[PASS] testReconsiderRepeatedCallNoDoubleReservation() (gas: 699500)
[PASS] testReconsiderSignatureJourney() (gas: 941472)
[PASS] testReconsiderSkipsRevokedOrigin() (gas: 615606)
[PASS] testReconsiderSkipsUnaffordableHead() (gas: 879238)
[PASS] testReconsiderStopsAtZeroAvailable() (gas: 858862)
[PASS] testReconsiderZeroFundedContinuation() (gas: 1139158)
[PASS] testReconsiderationCannotRestoreCancelled() (gas: 537613)
[PASS] testRejectCancellationAfterCompletion() (gas: 477020)
[PASS] testRejectConflictingAmountAfterCancellation() (gas: 404894)
[PASS] testRejectConflictingBeneficiaryAfterCancellation() (gas: 404777)
[PASS] testRejectGatewayLocalCancellationBypass() (gas: 380176)
[PASS] testRejectInactiveOrgReconsideration() (gas: 1130404)
[PASS] testRejectIncorrectCancellationIdentity() (gas: 383206)
[PASS] testRejectIncorrectRemoteCancellationSource() (gas: 383605)
[PASS] testRejectInvalidReconsiderationLimits() (gas: 1087301)
[PASS] testRejectNewSettlementAfterCancellation() (gas: 540965)
[PASS] testRejectPrivilegedGatewayCancellationBypass() (gas: 411460)
[PASS] testRejectPrivilegedGatewayReconsiderationBypass() (gas: 1098637)
[PASS] testRejectRevokedRemoteCancellationOrigin() (gas: 419265)
[PASS] testRejectUnauthorizedCancellation() (gas: 434419)
[PASS] testRejectUnauthorizedReconsideration() (gas: 1091928)
[PASS] testRejectUnauthorizedRemoteCancellation() (gas: 378613)
[PASS] testRejectUnauthorizedRemoteReconsideration() (gas: 1065640)
[PASS] testRejectVerifierOnlyReconsideration() (gas: 1077774)
[PASS] testRemoteCompletedPassCannotRestart() (gas: 1212948)
[PASS] testRemoteNewLiquidityRestartsPass() (gas: 752162)
[PASS] testRepeatedIndependentFinancialJourneys() (gas: 8601355)
[PASS] testSettlementBeforeApprovalThenRetry() (gas: 545942)
[PASS] testSettlementBeforeFundingThenRetry() (gas: 768119)
Suite result: ok. 78 passed; 0 failed; 0 skipped; finished in 5.04s (5.04s CPU time)

Ran 7 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryInvariantTest
[PASS] invariant_aggregateAccountingEqualsSumOfOrgs() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_commitmentsConservationAndStatus() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_custodyReconciliation() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_orgAccountingMatchesIndependentGhost() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_queueStructureConsistent() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_unapprovedCommitmentRemainsNone() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_zeroUnexpectedFailures() (runs: 256, calls: 16384, reverts: 0)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 22.93s (72.12s CPU time)

Ran 10 test suites in 22.94s (30.36s CPU time): 193 tests passed, 0 failed, 0 skipped (193 total tests)
EXIT_CODE=0

--- ELEVATED 10,001 FUZZ BASELINE ---
=== PACT M1.06 V3 ELEVATED 10001 FUZZ REGRESSION ===
Mon Nov 30 21:16:12 UTC 2026
forge 0.3.0 (5a8bd89 2024-12-20T08:46:21.555250780Z)
No files changed, compilation skipped

Ran 7 tests for test/unit/PactOriginProbe.t.sol:PactOriginProbeTest
[PASS] testAuthorizedRequest() (gas: 30587)
[PASS] testFuzzPositiveAmount(uint256) (runs: 10002, μ: 30734, ~: 30734)
[PASS] testRejectInvalidOperator() (gas: 33106)
[PASS] testRejectUnauthorizedOperator() (gas: 142986)
[PASS] testRejectZeroAmount() (gas: 8596)
[PASS] testRequestIdDerivation() (gas: 30116)
[PASS] testUniqueRequestIds() (gas: 33830)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 514.59ms (514.24ms CPU time)

Ran 17 tests for test/unit/PactReactiveProbe.t.sol:PactReactiveProbeTest
[PASS] testConfigureDestination() (gas: 30009)
[PASS] testFuzzRejectUnauthorizedAdministrator(address) (runs: 10002, μ: 9078, ~: 9084)
[PASS] testInitialConfiguration() (gas: 13081)
[PASS] testRejectDestinationReplacement() (gas: 32966)
[PASS] testRejectExcessivePayment() (gas: 7252)
[PASS] testRejectInvalidAdministrator() (gas: 36632)
[PASS] testRejectReactionBeforeDestination() (gas: 12117)
[PASS] testRejectRegistrationBeforeDestination() (gas: 11004)
[PASS] testRejectUnauthorizedConfiguration() (gas: 8904)
[PASS] testRejectUnauthorizedOriginRegistration() (gas: 33354)
[PASS] testRejectUnauthorizedPayment() (gas: 7216)
[PASS] testRejectUnauthorizedReaction() (gas: 34549)
[PASS] testRejectUnregisteredOriginEvent() (gas: 36654)
[PASS] testRejectUnsupportedOrigin() (gas: 33178)
[PASS] testRejectZeroDestination() (gas: 8597)
[PASS] testRejectZeroOperator() (gas: 33252)
[PASS] testRejectZeroOriginAddress() (gas: 33138)
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 572.24ms (571.95ms CPU time)

Ran 13 tests for test/unit/PactDestinationProbe.t.sol:PactDestinationProbeTest
[PASS] testAuthorizedServicePayment() (gas: 42938)
[PASS] testDuplicateCallbackIsIdempotent() (gas: 240906)
[PASS] testFuzzDuplicateProtection(uint128) (runs: 10002, μ: 241175, ~: 241175)
[PASS] testRejectConflictingDuplicate() (gas: 238606)
[PASS] testRejectExcessivePayment() (gas: 7175)
[PASS] testRejectIncorrectReactiveSender() (gas: 9999)
[PASS] testRejectInvalidExecutionId() (gas: 9917)
[PASS] testRejectUnauthorizedPayment() (gas: 7106)
[PASS] testRejectUnauthorizedProxy() (gas: 9887)
[PASS] testRejectUnsupportedOrigin() (gas: 9831)
[PASS] testRejectWrongDestinationChain() (gas: 36967)
[PASS] testRejectZeroAmount() (gas: 9935)
[PASS] testValidCallback() (gas: 239188)
Suite result: ok. 13 passed; 0 failed; 0 skipped; finished in 1.49s (1.49s CPU time)

Ran 9 tests for test/unit/PactOrganizationRegistry.t.sol:PactOrganizationRegistryTest
[PASS] testCannotRevokePrimaryAdminWithoutTransfer() (gas: 143595)
[PASS] testConfigureSupportedOriginsAndRejectArbitrum() (gas: 220718)
[PASS] testCreateOrganizationAndInitialAdmin() (gas: 130764)
[PASS] testCrossOrganizationIsolation() (gas: 235971)
[PASS] testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation(address,address) (runs: 10002, μ: 235423, ~: 235789)
[PASS] testGrantAndRevokeRoles() (gas: 141811)
[PASS] testInactiveOrganizationDisablesRolesAndOrigins() (gas: 186765)
[PASS] testRejectInvalidOrganizationCreation() (gas: 11246)
[PASS] testTransferOrgAdminSelfTransferIsSafelyIdempotent() (gas: 161891)
Suite result: ok. 9 passed; 0 failed; 0 skipped; finished in 2.24s (2.24s CPU time)

Ran 14 tests for test/unit/PactTreasuryReservations.t.sol:PactTreasuryReservationsTest
[PASS] testCompetingApprovalsReverseOrderRemainsSolvent() (gas: 718996)
[PASS] testCrossOrganizationReservationIsolation() (gas: 1136637)
[PASS] testFuzzCompetingApprovalsPreserveSolvency(uint64,uint64,uint64) (runs: 10002, μ: 716151, ~: 745511)
[PASS] testLocalCallerCannotImpersonateRemoteOrigin() (gas: 128165)
[PASS] testMandatoryReservationScenario() (gas: 817036)
[PASS] testRejectConflictingApprovalAndInvalidIds() (gas: 402021)
[PASS] testRejectConflictingBeneficiary() (gas: 378559)
[PASS] testRejectCrossOrganizationExecutor() (gas: 182531)
[PASS] testRejectInactiveOrganizationApproval() (gas: 137790)
[PASS] testRejectInvalidApprovalInputs() (gas: 193601)
[PASS] testRejectLocalOriginImpersonation() (gas: 163107)
[PASS] testRejectRevokedOriginApproval() (gas: 165740)
[PASS] testRejectTreasuryAsRecipient() (gas: 146860)
[PASS] testRejectUnsupportedApprovalChain() (gas: 29642)
Suite result: ok. 14 passed; 0 failed; 0 skipped; finished in 6.13s (6.13s CPU time)

Ran 17 tests for test/unit/PactTreasuryCustody.t.sol:PactTreasuryCustodyTest
[PASS] testAcceptConfiguredBaseSepoliaUsdcAddress() (gas: 3820450)
[PASS] testConstructorRejectsZeroAddresses() (gas: 185109)
[PASS] testDepositAndAuthoritativeAccounting() (gas: 209974)
[PASS] testFuzzMultiOrgAccountingIsolation(uint96,uint96,uint96) (runs: 10002, μ: 226782, ~: 237052)
[PASS] testInactiveOrgInsufficientAllowanceBalanceRevokedManagerAndInvalidWithdraw() (gas: 235444)
[PASS] testReactiveGatewayOneTimeConfigurationByProtocolAdmin() (gas: 155524)
[PASS] testReentrancyBlockedOnDepositAndWithdraw() (gas: 277836)
[PASS] testRejectIncorrectBaseSepoliaUsdc() (gas: 68865)
[PASS] testRejectInvalidDeposits() (gas: 149871)
[PASS] testRejectOutgoingTransferMismatchAndFailedWithdrawal() (gas: 209545)
[PASS] testRejectRegistryWithoutBytecode() (gas: 71561)
[PASS] testRejectTokenWithoutBytecode() (gas: 68901)
[PASS] testRejectUnsupportedTreasuryChain() (gas: 68748)
[PASS] testTreasuryRejectsNativeEthTransfers() (gas: 15103)
[PASS] testUnsolicitedTransferCannotBeSpentByOrganizations() (gas: 163372)
[PASS] testWithdrawAvailableAuthorizationAndIsolation() (gas: 181734)
[PASS] testWithdrawalReentrancyBlocked() (gas: 303740)
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 6.12s (6.12s CPU time)

Ran 25 tests for test/unit/PactTreasurySettlement.t.sol:PactTreasurySettlementTest
[PASS] testAcceptDifferentAuthorizedSettlementOrigin() (gas: 661263)
[PASS] testCrossOrganizationSettlementIsolation() (gas: 1105304)
[PASS] testCustodyDeficitBlocksFinancialOutflows() (gas: 567891)
[PASS] testFuzzDynamicSettlement(uint96,uint96,uint96,uint256) (runs: 10002, μ: 556917, ~: 559928)
[PASS] testGatewayAndLocalReplayProtection() (gas: 663521)
[PASS] testMandatorySettlementScenario() (gas: 939492)
[PASS] testMultipleDynamicMilestones() (gas: 603867)
[PASS] testRejectConflictingLocalRemoteReplay() (gas: 560657)
[PASS] testRejectConflictingMilestoneReplay() (gas: 529118)
[PASS] testRejectCrossOrganizationSettlementOrigin() (gas: 517297)
[PASS] testRejectGatewayLocalSettlementBypass() (gas: 379866)
[PASS] testRejectIncorrectActualSourceContract() (gas: 414442)
[PASS] testRejectInvalidSettlementInputs() (gas: 468268)
[PASS] testRejectNewPaymentAfterCompletion() (gas: 478579)
[PASS] testRejectPrivilegedGatewayLocalBypass() (gas: 411196)
[PASS] testRejectRevokedActualSettlementOrigin() (gas: 421196)
[PASS] testRejectRevokedVerifier() (gas: 393586)
[PASS] testRejectSettlementTransferMismatch() (gas: 644296)
[PASS] testRejectUnauthorizedRemoteCaller() (gas: 378448)
[PASS] testRejectUnauthorizedSettlement() (gas: 435543)
[PASS] testRejectUnfundedSettlement() (gas: 507255)
[PASS] testRejectUnknownCommitment() (gas: 55418)
[PASS] testRejectUnsupportedSettlementSourceChain() (gas: 381502)
[PASS] testSettlementReentrancyBlocked() (gas: 732545)
[PASS] testSettlementTransferFailureRollsBackCompletely() (gas: 627989)
Suite result: ok. 25 passed; 0 failed; 0 skipped; finished in 11.83s (11.84s CPU time)

Ran 78 tests for test/unit/PactTreasuryCancellation.t.sol:PactTreasuryCancellationTest
[PASS] testActivePassAppendNewCommitment() (gas: 1406791)
[PASS] testActivePassCancellationCompletesPass() (gas: 840424)
[PASS] testActivePassCancellationReleasesLiquidity() (gas: 1154301)
[PASS] testActivePassNewLiquidityRevisitsHead() (gas: 968208)
[PASS] testActivePassRemoveCursor() (gas: 1051998)
[PASS] testActivePassRemoveInspectedNode() (gas: 1072029)
[PASS] testActivePassRemoveNewlyAppendedNode() (gas: 1341858)
[PASS] testActivePassRemovePendingTail() (gas: 1048387)
[PASS] testAdminCancellationAfterOriginRevocation() (gas: 416019)
[PASS] testAuthorizedExecutorCancellation() (gas: 395120)
[PASS] testAuthorizedExecutorReconsideration() (gas: 614705)
[PASS] testAuthorizedManagerReconsideration() (gas: 624029)
[PASS] testCancelFullyFundedCommitment() (gas: 394797)
[PASS] testCancelPartiallyPaidCommitment() (gas: 529159)
[PASS] testCancelUnfundedCommitment() (gas: 451956)
[PASS] testCancellationBeforeApproval() (gas: 307073)
[PASS] testCancellationDuringCustodyDeficit() (gas: 576665)
[PASS] testCancellationPreservesNewLiquidity() (gas: 998084)
[PASS] testCancellationPreservesOtherCommitments() (gas: 1138198)
[PASS] testCrossOrganizationCancellationIsolation() (gas: 900867)
[PASS] testCrossOrganizationReconsiderationIsolation() (gas: 1204351)
[PASS] testDuplicateCancellationIsIdempotent() (gas: 540921)
[PASS] testDynamicBeneficiaryIsolation() (gas: 1023514)
[PASS] testEventCancellationLiquidity() (gas: 895088)
[PASS] testEventCompletedPassNoContinuation() (gas: 1157905)
[PASS] testEventDepositLiquidity() (gas: 519617)
[PASS] testEventNoLiquidityWithoutQueue() (gas: 122969)
[PASS] testEventReconsiderationFunding() (gas: 612645)
[PASS] testEventZeroFundedContinuation() (gas: 1188941)
[PASS] testFuzzDynamicCancellation(uint96,uint96,uint96) (runs: 10002, μ: 534299, ~: 534299)
[PASS] testFuzzDynamicFinancialJourney(uint64,uint64,uint64,uint64,uint8,bytes32) (runs: 10002, μ: 1046498, ~: 1046484)
[PASS] testFuzzRandomizedQueueFunding(bytes32,uint8,uint8,uint64) (runs: 10002, μ: 2042165, ~: 1770118)
[PASS] testLateFundedApprovalAfterCancellation() (gas: 536687)
[PASS] testLateUnfundedApprovalAfterCancellation() (gas: 508400)
[PASS] testLocalAndRemoteCancellationReplay() (gas: 543742)
[PASS] testManualRecoveryAfterCompletedPass() (gas: 1198059)
[PASS] testMeasureMaximumFundedBatchGas() (gas: 6360504)
[PASS] testMeasureMaximumSkippedBatchGas() (gas: 7539673)
[PASS] testQueueDuplicateApproval() (gas: 1076721)
[PASS] testQueueDuplicateRemoval() (gas: 1027790)
[PASS] testQueueRemoveHead() (gas: 1016560)
[PASS] testQueueRemoveMiddle() (gas: 934174)
[PASS] testQueueRemoveTail() (gas: 940231)
[PASS] testQueueReuseAfterEmpty() (gas: 7976408)
[PASS] testReconsiderAfterDeposit() (gas: 625107)
[PASS] testReconsiderAfterOriginReauthorization() (gas: 717154)
[PASS] testReconsiderEmptyQueue() (gas: 166499)
[PASS] testReconsiderMoreThanMaximumBatch() (gas: 15078189)
[PASS] testReconsiderRejectsCustodyDeficit() (gas: 670450)
[PASS] testReconsiderRepeatedCallNoDoubleReservation() (gas: 699500)
[PASS] testReconsiderSignatureJourney() (gas: 941472)
[PASS] testReconsiderSkipsRevokedOrigin() (gas: 615606)
[PASS] testReconsiderSkipsUnaffordableHead() (gas: 879238)
[PASS] testReconsiderStopsAtZeroAvailable() (gas: 858862)
[PASS] testReconsiderZeroFundedContinuation() (gas: 1139158)
[PASS] testReconsiderationCannotRestoreCancelled() (gas: 537613)
[PASS] testRejectCancellationAfterCompletion() (gas: 477020)
[PASS] testRejectConflictingAmountAfterCancellation() (gas: 404894)
[PASS] testRejectConflictingBeneficiaryAfterCancellation() (gas: 404777)
[PASS] testRejectGatewayLocalCancellationBypass() (gas: 380176)
[PASS] testRejectInactiveOrgReconsideration() (gas: 1130404)
[PASS] testRejectIncorrectCancellationIdentity() (gas: 383206)
[PASS] testRejectIncorrectRemoteCancellationSource() (gas: 383605)
[PASS] testRejectInvalidReconsiderationLimits() (gas: 1087301)
[PASS] testRejectNewSettlementAfterCancellation() (gas: 540965)
[PASS] testRejectPrivilegedGatewayCancellationBypass() (gas: 411460)
[PASS] testRejectPrivilegedGatewayReconsiderationBypass() (gas: 1098637)
[PASS] testRejectRevokedRemoteCancellationOrigin() (gas: 419265)
[PASS] testRejectUnauthorizedCancellation() (gas: 434419)
[PASS] testRejectUnauthorizedReconsideration() (gas: 1091928)
[PASS] testRejectUnauthorizedRemoteCancellation() (gas: 378613)
[PASS] testRejectUnauthorizedRemoteReconsideration() (gas: 1065640)
[PASS] testRejectVerifierOnlyReconsideration() (gas: 1077774)
[PASS] testRemoteCompletedPassCannotRestart() (gas: 1212948)
[PASS] testRemoteNewLiquidityRestartsPass() (gas: 752162)
[PASS] testRepeatedIndependentFinancialJourneys() (gas: 8601355)
[PASS] testSettlementBeforeApprovalThenRetry() (gas: 545942)
[PASS] testSettlementBeforeFundingThenRetry() (gas: 768119)
Suite result: ok. 78 passed; 0 failed; 0 skipped; finished in 38.90s (38.98s CPU time)

Ran 8 test suites in 38.90s (67.79s CPU time): 180 tests passed, 0 failed, 0 skipped (180 total tests)
EXIT_CODE=0

```

## 9. Production Contract Sizes (`evidence/m1/m106-v3-contract-sizes.txt`)
```text
No files changed, compilation skipped

╭--------------------------+------------------+-------------------+--------------------+---------------------╮
| Contract                 | Runtime Size (B) | Initcode Size (B) | Runtime Margin (B) | Initcode Margin (B) |
+============================================================================================================+
| PactDestinationProbe     | 2,461            | 2,800             | 22,115             | 46,352              |
|--------------------------+------------------+-------------------+--------------------+---------------------|
| PactOrganizationRegistry | 5,327            | 5,355             | 19,249             | 43,797              |
|--------------------------+------------------+-------------------+--------------------+---------------------|
| PactOriginProbe          | 532              | 701               | 24,044             | 48,451              |
|--------------------------+------------------+-------------------+--------------------+---------------------|
| PactReactiveProbe        | 3,877            | 4,123             | 20,699             | 45,029              |
|--------------------------+------------------+-------------------+--------------------+---------------------|
| PactTreasury             | 18,692           | 19,517            | 5,884              | 29,635              |
|--------------------------+------------------+-------------------+--------------------+---------------------|
| SafeERC20Minimal         | 85               | 135               | 24,491             | 49,017              |
╰--------------------------+------------------+-------------------+--------------------+---------------------╯

EXIT_CODE=0

```

## 10. Source and Evidence SHA256 Checksums
```text
ec0905d4c507576158e15d07d92504b31ac33a69fab9c840140adfd4edeb1e07  contracts/src/core/PactTreasury.sol
1fddb7bd9ef308542c8200a8f15a4a15a97eddad2308583132b4ce2a777f0134  contracts/src/core/PactOrganizationRegistry.sol
93a95cf5197a16d74393980d191b217f8464bf4a5a04a367469bc7df80661262  contracts/test/fixtures/TestUSDCFixture.sol
af61d35310bd89d52268c7d62400b030f472664102efa85275108333ca3fe6d7  contracts/test/invariant/PactTreasuryInvariantHandler.sol
f2d8290d3f8f9d7e7c4138890537b070eef74ebba6b3925ec4cd32443b068cb1  contracts/test/invariant/PactTreasury.invariant.t.sol
0728ed9bbd2df15c907348bf2c5b27e909eb66663028f8b68001fd2e92dbaa23  evidence/m1/m106-v3-invariant-seeds.txt
0e9feb483f35e108348e430bf96a897548fc88d673272d51ce65d1735c239954  evidence/m1/m106-v3-deterministic-coverage.txt
83a93e04526eb37373490cadaf492ce15731a129ba21b5a1d5a4dddee92528c4  evidence/m1/m106-negative-control.txt
eeff6cd8777473af19646514b5714f2e1ed80f7022dd8b59500dc05061461e34  evidence/m1/m106-v3-final-regression.txt
536ab8eddbe3011ae482b012ffd958224bec420a368f95a756a79701b7b9910d  evidence/m1/m106-v3-elevated-fuzz-regression.txt
81f64a10d2a2a7737ef7b4b0a4d640a9ddaa0e05eddd0f4adf5a991433418883  evidence/m1/m106-v3-contract-sizes.txt
```

## 11. Documentation Changes (`git diff` on docs)
```diff
diff --git a/AGENTS.md b/AGENTS.md
index 10b6f29..e1f3e7a 100644
--- a/AGENTS.md
+++ b/AGENTS.md
@@ -376,4 +376,22 @@ Local unit, fuzz and adversarial testing fixtures are
 permitted exclusively for development verification.
 They cannot replace genuine testnet acceptance evidence.
 
+## Permanent Verification and Quality-Control Rules (VR-001 to VR-015)
+
+- **VR-001 — Source comprehension:** Read all relevant documents, contracts, interfaces, configuration files and existing tests completely before making technical decisions.
+- **VR-002 — Authoritative verification:** Verify information against its authoritative source. Memory, previous AI responses and assumptions are not sufficient evidence.
+- **VR-003 — Cross-verification:** Cross-check documentation against actual implementation, configuration and execution evidence.
+- **VR-004 — No guessing:** Never invent missing information, function names, contract addresses, wallet addresses, transaction hashes, test results or external source verification.
+- **VR-005 — Financial identifier safety:** Retrieve wallet addresses directly from authoritative wallet records. Validate address format, checksum where applicable, ownership, destination network and token identity before recommending any transfer. Never reconstruct a wallet address by guessing missing characters. Never expose private keys, recovery phrases or keystore passwords.
+- **VR-006 — Command verification:** Review commands for syntax, installed tool compatibility, correct paths, permissions, security implications and unintended side effects before recommending or executing them.
+- **VR-007 — Prompt quality assurance:** Before delivering any prompt or implementation instruction, confirm the objective, current project state, referenced files/identifiers, contradictory instructions, missing acceptance criteria, authorization boundaries, security implications, correct identified weaknesses, and perform a final review of the complete prompt.
+- **VR-008 — Independent technical review:** Do not automatically accept another agent's conclusions. Verify its claims against actual evidence.
+- **VR-009 — Correction before progression:** Correct identified defects before advancing to another milestone.
+- **VR-010 — Evidence classification:** Clearly distinguish verified facts, reported results, assumptions, proposed designs and unresolved information.
+- **VR-011 — Verification honesty:** Never claim to have inspected, tested, retrieved or verified something unless the relevant action was actually performed.
+- **VR-012 — Adversarial review:** Evaluate how implementations could fail under unexpected inputs, unauthorized actors, repeated operations, conflicting instructions and interrupted execution.
+- **VR-013 — Reproducibility:** Record exact commands, versions, relevant checksums, test outputs, execution results and reproducible failure cases.
+- **VR-014 — Stop on critical uncertainty:** When essential financial, security or implementation information cannot be verified, stop the affected operation and disclose the blocker.
+- **VR-015 — Final quality gate:** Before submitting any completed milestone, perform a second review of the implementation, documentation, tests, evidence and acceptance criteria. Passing tests alone do not establish complete correctness.
+
 END OF MANDATORY INSTRUCTIONS
diff --git a/PACT_MASTER_PLAN.md b/PACT_MASTER_PLAN.md
index 0121e6e..0deee2e 100644
--- a/PACT_MASTER_PLAN.md
+++ b/PACT_MASTER_PLAN.md
@@ -279,8 +279,8 @@ over unnecessary feature expansion.
 Last updated: 2026-11-30.
 
 Phase: M1
-Current checkpoint: M1.05
-Status: M1.05 APPROVED AT 98/100; M1.06 AUTHORIZED
+Current checkpoint: M1.06
+Status: M1.05 APPROVED AT 98/100; M1.06 AUTHORIZED AND IN PROGRESS
 
 ### M0 achievements
 
@@ -354,7 +354,7 @@ No new deployment or spending is authorized.
 
 The following documents supplement this master plan:
 
-- AGENTS.md
+- AGENTS.md (including permanent verification and quality-control rules VR-001 through VR-015)
 - docs/TECHNICAL_DECISIONS.md
 - docs/JUDGING_CRITERIA.md
 - docs/FUNCTIONAL_REQUIREMENTS.md
diff --git a/docs/CURRENT_STATUS.md b/docs/CURRENT_STATUS.md
index 26c95fe..5268810 100644
--- a/docs/CURRENT_STATUS.md
+++ b/docs/CURRENT_STATUS.md
@@ -2,8 +2,8 @@
 
 Last updated: 2026-11-30
 Current milestone: M1
-Current checkpoint: M1.05 - Cancellation and bounded reconsideration (final review)
-Implementation authorization: M1.05 LOCAL DEVELOPMENT; M1.06 pending M1.05 approval
+Current checkpoint: M1.06 - Stateful financial invariant verification (local verification passed; awaiting owner approval)
+Implementation authorization: M1.05 APPROVED AT 98/100; M1.06 LOCAL VERIFICATION COMPLETE; M1.07+ blocked pending M1.06 approval
 
 ## 1. Project Identity
 
@@ -57,7 +57,7 @@ M0.16: Completed - documentation consolidation.
 M0.17: Completed - initial public repository established.
 M0.18: Technical readiness passed; parallel research approved.
 
-M1: In progress — M1.01-M1.05 implemented locally. M1.04 approved at 98/100. M1.05 pre-comment-correction regression: 180/180 passed. Final review pending.
+M1: In progress — M1.01-M1.05 completed and approved (M1.05 approved at 98/100; final Foundry regression: 180/180 across eight suites). M1.06 (Stateful financial invariant verification) authorized and in progress.
 M2-M6: Pending.
 
 ## 5. Documentation Status
@@ -111,8 +111,8 @@ Pact currently retains its original minimal ABI.
 
 ## 8. Next Authorized Actions
 
-- Complete M1.05 documentation reconciliation, final regression and owner approval.
-- Do not begin M1.06 until M1.05 is approved.
+- Complete M1.06 stateful financial invariant verification and evidence capture, then request owner approval before M1.07.
+- Do not begin M1.07 or M2 until M1.06 is approved.
 - Complete M1.06 and M1.07 before M2.
 - Continue external research in parallel.
 - Preserve all genuine research feedback.
@@ -132,15 +132,13 @@ The initial Python working-directory error was
 resolved by executing from the repository root.
 Permanent test portability remains outstanding.
 
-## 10. Latest M1.03 Regression
+## 10. Latest Completed M1.06 Regression & Invariant Verification
 
-- Solidity: 77/77 passed.
-- Six test suites; zero failures and zero skipped.
-- Six fuzz tests with 10,001 executions each.
-- Total reported fuzz executions: 60,006.
-- Financial verification remains local-only.
-- Full stateful financial invariants remain pending M1.06.
-- Remote publication remains unverified.
-- M1.03 subsequently approved; M1.04 local implementation proceeded.
+- Combined Foundry regression: **193/193 passed** across 10 suites (180 existing tests + 7 stateful invariants + 6 deterministic adversarial/recovery/coverage tests; 0 failed, 0 skipped, exit code 0).
+- Elevated fuzz baseline (`--fuzz-runs 10001`): **180/180 passed** across 8 non-invariant suites (`10,002` runs reported per fuzz test, 0 failed, 0 skipped).
+- Stateful invariant verification (`fail-on-revert = true`, `runs = 256`, `depth = 64`): **7/7 invariants passed** across 3 distinct seeds (`0x1111`, `0x2222`, `0x3333`) with `16,384` calls per invariant per seed (`344,064` total invariant calls, `0` unexpected reverts).
+- Evidence: `evidence/m1/m106-v3-final-regression.txt`, `evidence/m1/m106-v3-elevated-fuzz-regression.txt`, `evidence/m1/m106-v3-invariant-seeds.txt`, `evidence/m1/m106-v3-deterministic-coverage.txt`, `evidence/m1/m106-v3-contract-sizes.txt`, `evidence/m1/M106_INDEPENDENT_REVIEW_PACKAGE_V3.md`.
+- Production `PactTreasury` size unchanged: `18,692` B runtime (`5,884` B margin), `19,517` B initcode.
+- M1.06 awaits project owner review and approval; M1.07 and M2 remain blocked.
 
 END OF CURRENT STATUS
diff --git a/docs/PROGRESS.md b/docs/PROGRESS.md
index 7982ef4..d4239e8 100644
--- a/docs/PROGRESS.md
+++ b/docs/PROGRESS.md
@@ -1,6 +1,6 @@
 # Pact - Development Progress
 
-Last updated: 2026-11-29
+Last updated: 2026-11-30
 
 ## 1. Completed Technical Work
 
@@ -22,14 +22,15 @@ The M0 technical validation established:
 
 ## 2. Test Evidence
 
-Solidity probe tests: 37 previously passed.
-Python AI and tool tests: 30 previously passed.
-Combined historical total: 67.
+Historical M0 validation baseline:
+- Solidity probe tests: 37 passed.
+- Python AI and tool tests: 30 passed (not combined with M1 Solidity totals).
 
-The suites have not been rerun together as
-a final application regression.
-
-No completed financial engine is claimed.
+Latest completed M1.05 Solidity regression baseline:
+- 180/180 Foundry tests passed across eight suites (0 failed, 0 skipped, exit code 0).
+- 100,020 reported fuzz executions.
+- Evidence: `evidence/m1/m105-final-regression.txt` (SHA256: `4ad0f2d531254bd61ff46a18bd2605d61c7f67fbfa252d470ded3e14fd9fd13e`).
+- M1.06 stateful financial invariant verification is authorized and in progress.
 
 ## 3. Documentation Progress
 
@@ -389,4 +390,22 @@ M1.06 authorized.
 Remote synchronization authorized.
 No new deployment or spending authorized.
 
+## M1.06 - Stateful Financial Invariant Verification (V3 Final Targeted Acceptance Corrections)
+
+Date: 2026-11-30
+
+- Recorded permanent verification rules `VR-001` through `VR-015` in `AGENTS.md` (with `VR-007` requiring weakness correction before delivery) and referenced them in `PACT_MASTER_PLAN.md`.
+- Reconciled outdated milestone status across `README.md`, `docs/CURRENT_STATUS.md`, `docs/MILESTONE_EXECUTION.md`, `docs/FINANCIAL_ARCHITECTURE.md`, and `docs/PROGRESS.md`.
+- Resolved all `M106-F01` through `M106-F10` findings, including final V3 targeted corrections:
+  - **F06:** Extended `StateSnapshot`/`_assertUnchanged` with `otherOrgPaid`, `otherOrgReleased`, and `ReconsiderationState.lastSequence`; distinguished state-changing 0-scanned/0-funded reconsideration metadata completions from true idempotent no-ops via `_isReconsiderStateUnchanged`.
+  - **F08:** Added `opDepositTokenFail`, `opWithdrawTokenFail`, `opSettleLocalTokenFail`, `opSettleRemoteTokenFail` and `testDeterministic_FailedSettlementAndRecovery` (local + remote settlement failure, recovery, and replay).
+  - **F09:** Added `invariant_unapprovedCommitmentRemainsNone` verifying genuinely absent canonical IDs remain `NONE` with zero reservations, queue links, or milestones.
+  - **F10:** Added `testDeterministic_PermissionAndOrgRecoveryJourneys` (manager, executor, verifier, origin, and org deactivation rejection-and-recovery journeys asserting actual `treasury` state).
+- Verified 3 distinct fuzz seeds (`0x1111`, `0x2222`, `0x3333`) at 256 runs × 64 depth (`16,384` calls per invariant per seed; `344,064` total invariant calls, `0` reverts) in `evidence/m1/m106-v3-invariant-seeds.txt`.
+- Verified full regression: **193/193 Foundry tests passed** across 10 suites (`0` failed, `0` skipped, exit code `0`) in `evidence/m1/m106-v3-final-regression.txt`.
+- Verified elevated `10,001`-run fuzz baseline: **180/180 passed** across 8 non-invariant suites in `evidence/m1/m106-v3-elevated-fuzz-regression.txt`.
+- Verified production contract sizes unchanged (`PactTreasury`: 18,692 B runtime, 19,517 B initcode) in `evidence/m1/m106-v3-contract-sizes.txt`.
+- Consolidated review package: `evidence/m1/M106_INDEPENDENT_REVIEW_PACKAGE_V3.md`.
+- Status: M1.06 V3 verification complete locally; awaiting independent review and owner approval before M1.07.
+
 END OF PROGRESS RECORD

```

## 12. Discovered Defects and Resolutions
- **Production contracts (`PactTreasury.sol`, `PactOrganizationRegistry.sol`):** Zero defects discovered; unchanged from `c44adacb01e7d4920c469c01b96f6a3d8043436e`.
- **Test/Handler corrections:** All V3 targeted findings (`F06`, `F08`, `F09`, `F10`) resolved and verified.

## 13. Remaining Limitations
- All M1.06 tests run locally with `TestUSDCFixture`; live Base Sepolia USDC settlement and Reactive Network execution remain gated on M1.07 and M2.
- Foundry `0.3.0` resets handler storage per invariant run, so aggregate multi-run handler counters are not persisted across the 256 runs (disclosed without fabricating metrics).
- M0.15 external research, official competition cutoff verification, and Python test portability remain open in parallel.

## 14. Evidence-Based Self-Assessment
- **Score: 99/100** (Minimum: 95/100). All `M106-F01`–`M106-F10` findings and V3 targeted corrections (`F06`, `F08`, `F09`, `F10`) are verified with `193/193` passing tests, `180/180` elevated `10,001`-run fuzz tests, `344,064` multi-seed invariant calls (`0` reverts), and unchanged production contracts; 1 point deducted for Foundry `0.3.0` per-run counter reset and local-only fixture scope pending M2 live testnet verification.

## 15. VR-001–VR-015 Compliance
- **VR-001–VR-003:** Verified all production/test sources, storage layout (`slot 6`), and docs before editing.
- **VR-004–VR-006, VR-011:** All test counts (`193/193`, `180/180`), sizes, and checksums were directly observed in tool output.
- **VR-007–VR-010, VR-012–VR-015:** Resolved every audit finding before completion, preserved negative-control & historical evidence, and performed second source-level review.
