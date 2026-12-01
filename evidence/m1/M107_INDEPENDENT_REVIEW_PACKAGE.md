# PACT — M1.07 INDEPENDENT REVIEW PACKAGE

- **Milestone:** M1.07 — Final Financial Engine Audit
- **Branch:** `main`
- **Base Commit (M1.06 Approved):** `1eb42148da096222f124c8fca36488fcfc02dc37`
- **Production Contract Baseline:** `c44adacb01e7d4920c469c01b96f6a3d8043436e` (unchanged)
- **Verification Rules:** VR-001 through VR-015 applied throughout
- **Status:** Local M1.07 audit execution complete; submitted for independent acceptance review. No commit, push, deployment, spending, or M2 implementation has been performed.

## 1. Repository State & Baseline Verification

### `git status --short`
```text
 M docs/CURRENT_STATUS.md
 M docs/FINANCIAL_ARCHITECTURE.md
 M docs/PROGRESS.md
?? contracts/test/unit/PactTreasuryGasProfile.t.sol
?? docs/JUDGING_CRITERIA.md
?? docs/M107_FINAL_FINANCIAL_AUDIT_PLAN.md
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
?? evidence/m1/m106-deterministic-coverage.txt
?? evidence/m1/m106-final-contract-sizes.txt
?? evidence/m1/m106-final-regression.txt
?? evidence/m1/m106-invariant-seeds.txt
?? evidence/m1/m106-v2-contract-sizes.txt
?? evidence/m1/m106-v2-deterministic-coverage.txt
?? evidence/m1/m106-v2-elevated-fuzz-regression.txt
?? evidence/m1/m106-v2-final-regression.txt
?? evidence/m1/m106-v2-invariant-seeds.txt
?? evidence/m1/m106-v3-final-regression.txt
?? evidence/m1/m107-checksums.txt
?? evidence/m1/m107-contract-sizes.txt
?? evidence/m1/m107-elevated-fuzz-regression.txt
?? evidence/m1/m107-final-audit.md
?? evidence/m1/m107-final-regression.txt
?? evidence/m1/m107-gas-report.txt
?? evidence/m1/m107-invariant-seeds.txt
?? "t --offline \\"
```

### Production Contract Baseline Diff vs `1eb42148da096222f124c8fca36488fcfc02dc37`
```text
(empty diff — production contracts and TestUSDCFixture.sol unchanged)
```

## 2. M1.07 Final Audit Report (`evidence/m1/m107-final-audit.md`)

````markdown
# Pact — M1.07 Final Financial Engine Audit Report

Date: 2026-11-30  
Milestone: M1.07 — Final Financial Engine Audit  
Base Checkpoint: `1eb42148da096222f124c8fca36488fcfc02dc37` (`main` == `origin/main`)  
Production Contracts Audited:
- `contracts/src/core/PactOrganizationRegistry.sol` (250 lines, SHA256 `1fddb7bd9ef308542c8200a8f15a4a15a97eddad2308583132b4ce2a777f0134`, `5,327` B runtime)
- `contracts/src/core/PactTreasury.sol` (1,668 lines, SHA256 `ec0905d4c507576158e15d07d92504b31ac33a69fab9c840140adfd4edeb1e07`, `18,692` B runtime)
- `contracts/src/interfaces/IERC20Minimal.sol` & `contracts/src/interfaces/IPactOrganizationRegistry.sol`

---

## 1. M107-P02 — Requirement Identifier Reconciliation
- **`FR-016` Reconciliation:** Authoritative `docs/FUNCTIONAL_REQUIREMENTS.md` (lines 75–81, 197) defines **`FR-016 [P0]: Autonomous reconsideration`** (`docs/CURRENT_STATUS.md:94`, `docs/PROGRESS.md:59` confirm `FR-016` promoted to P0). Open-source MIT licensing is a separate submission requirement (`SUB-002` in `docs/MILESTONE_EXECUTION.md:201`, `PACT_MASTER_PLAN.md:245`, `docs/PROGRESS.md:60`). No requirement was silently redefined.
- **Excluded / Out-of-M1-Scope Requirements:** `FR-004`/`FR-018` (M3 AI), `FR-009`/`FR-014`/`FR-015`/`FR-017` (M2 Reactive), `FR-020` (M4 Frontend), `SEC-016`–`SEC-018`/`SEC-020` (M3/M5/M2), and `AT-016`–`AT-019`, `AT-021`–`AT-024` are intentionally outside M1 scope and remain tracked for M2–M5.
- **Probe Exclusion:** The 37 M0 integration probe tests (`PactOriginProbeTest`, `PactReactiveProbeTest`, `PactDestinationProbeTest`) are **not** counted as proof of financial correctness.

---

## 2. M107-P01 — Complete Requirement-to-Source & Requirement-to-Test Traceability Matrix

### 2.1 Functional Requirements (`FR-001`–`FR-020`)
| ID | Authoritative Requirement | Milestone | Production Source & Function(s) | Relevant Test File & Function(s) | Evidence | Status | Remaining Limitation / Dependency |
|---|---|---|---|---|---|---|---|
| `FR-001` | Organization and permissions | M1.02 | `PactOrganizationRegistry`: `createOrganization`, `grantRole`, `revokeRole`, `transferOrgAdmin`, `setOrganizationActive` | `PactOrganizationRegistry.t.sol`: `testCreateOrganizationAndInitialAdmin`, `testGrantAndRevokeRoles`, `testTransferOrgAdminSelfTransferIsSafelyIdempotent`, `testCrossOrganizationIsolation` | `m106-final-closeout-regression.txt` | **Locally verified** | Live Base Sepolia deployment pending M2 |
| `FR-002` | Treasury funding (Base Sepolia USDC) | M1.02 | `PactTreasury`: `deposit(bytes32,uint256)` | `PactTreasuryCustody.t.sol`: `testDepositAndAuthoritativeAccounting`, `testRejectInvalidDeposits` | `m106-final-closeout-regression.txt` | **Locally verified** | Uses `TestUSDCFixture`; live Base Sepolia USDC pending M2 |
| `FR-003` | Treasury accounting | M1.02 | `PactTreasury`: `getOrgAccounting`, `availableFunds`, `globalBalance`, `globalReserved`, `actualUsdcCustody`, `unallocatedUsdcCustody` | `PactTreasuryCustody.t.sol`: `testFuzzMultiOrgAccountingIsolation`; `PactTreasury.invariant.t.sol`: `invariant_orgAccountingMatchesIndependentGhost`, `invariant_aggregateAccountingEqualsSumOfOrgs` | `m106-v3-invariant-seeds.txt` | **Locally verified** | Live on-chain verification pending M2 |
| `FR-004` | AI evaluation | M3 | Off-chain Ollama (`apps/agent/`) | N/A in M1 | N/A | **Not applicable to M1** | M3 scope |
| `FR-005` | Governance authorization | M1.03–M1.05 | `PactTreasury`: `approveCommitment`, `cancelCommitment`, `settleMilestone`, `PactOrganizationRegistry.configureOrigin` | `PactTreasuryReservations.t.sol`: `testLocalCallerCannotImpersonateRemoteOrigin`, `testRejectCrossOrganizationExecutor`; `PactTreasury.invariant.t.sol`: `testDeterministic_PermissionAndOrgRecoveryJourneys` | `m106-final-closeout-regression.txt` | **Locally verified** | Live `PactGovernanceOrigin` contracts pending M2 |
| `FR-006` | Multi-chain governance (`84532`, `11155111`, `1301`) | M1/M2 | `PactOrganizationRegistry.configureOrigin`; `PactTreasury`: `approveCommitment`, `settleRemoteMilestone`, `cancelRemoteCommitment` | `PactOrganizationRegistry.t.sol`: `testConfigureSupportedOriginsAndRejectArbitrum`; `PactTreasuryReservations.t.sol`: `testRejectUnsupportedApprovalChain` | `m106-final-closeout-regression.txt` | **Partially verified** | Treasury multi-chain validation verified locally; live origin contracts & Reactive delivery pending M2 |
| `FR-007` | Atomic reservations | M1.03 | `PactTreasury.approveCommitment` | `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario`, `testFuzzCompetingApprovalsPreserveSolvency` | `m106-final-closeout-regression.txt` | **Locally verified** | Live USDC execution pending M2 |
| `FR-008` | Overcommitment prevention | M1.03 | `PactTreasury.approveCommitment` (`APPROVED_UNFUNDED` branch) | `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario`, `testCompetingApprovalsReverseOrderRemainsSolvent`; `invariant_commitmentsConservationAndStatus` | `m106-v3-invariant-seeds.txt` | **Locally verified** | Live execution pending M2 |
| `FR-009` | Reactive coordination | M2 | `PactReactiveCoordinator` (not yet implemented) | M0 probes only (excluded from financial proof) | N/A | **Pending implementation** | M2 scope |
| `FR-010` | Milestone settlement | M1.04 | `PactTreasury`: `settleMilestone`, `settleRemoteMilestone`, `_settleMilestone` | `PactTreasurySettlement.t.sol`: `testMandatorySettlementScenario`, `testFuzzDynamicSettlement`, `testAcceptDifferentAuthorizedSettlementOrigin` | `m106-final-closeout-regression.txt` | **Locally verified** | Live USDC settlement & M2 gateway provenance pending M2 |
| `FR-011` | Partial payments | M1.04 | `PactTreasury._settleMilestone` | `PactTreasurySettlement.t.sol`: `testMultipleDynamicMilestones`, `testMandatorySettlementScenario` | `m106-final-closeout-regression.txt` | **Locally verified** | Live USDC settlement pending M2 |
| `FR-012` | Cancellation | M1.05 | `PactTreasury`: `cancelCommitment`, `cancelRemoteCommitment`, `_cancelCommitment` | `PactTreasuryCancellation.t.sol`: `testCancelFullyFundedCommitment`, `testCancelPartiallyPaidCommitment`, `testCancelUnfundedCommitment`, `testFuzzDynamicCancellation` | `m106-final-closeout-regression.txt` | **Locally verified** | Live Reactive cancellation pending M2 |
| `FR-013` | Replay protection | M1.03–M1.05 | `PactTreasury`: `approveCommitment`, `_settleMilestone`, `_cancelCommitment` | `PactTreasuryReservations.t.sol`: `testRejectConflictingApprovalAndInvalidIds`; `PactTreasurySettlement.t.sol`: `testGatewayAndLocalReplayProtection`; `PactTreasuryCancellation.t.sol`: `testDuplicateCancellationIsIdempotent` | `m106-final-closeout-regression.txt` | **Partially verified** | Treasury-level replay/conflict verified; M2 `executionId`/`payloadHash` gateway replay pending M2 |
| `FR-014` | Offline execution | M2 | `PactReactiveCoordinator` + `PactDestinationReceiver` | N/A in M1 | N/A | **Pending implementation** | M2 scope |
| `FR-015` | Execution monitoring | M2/M4 | `PactTreasury` events + M2/M4 indexers | `PactTreasuryCancellation.t.sol`: `testEvent*` | `m106-final-closeout-regression.txt` | **Partially verified** | Treasury events verified locally; M2/M4 monitoring pending |
| `FR-016` | Autonomous reconsideration | M1.05 / M2 | `PactTreasury`: `reconsiderCommitments`, `reconsiderRemoteCommitments`, `_reconsiderCommitments` | `PactTreasuryCancellation.t.sol`: `testReconsiderSignatureJourney`, `testReconsiderZeroFundedContinuation`; `PactTreasury.invariant.t.sol`: `testDeterministic_ActivePassQueueMutations` | `m106-v3-deterministic-coverage.txt` | **Partially verified** | Bounded queue & treasury logic verified locally; autonomous Reactive triggering pending M2 |
| `FR-017` | Failure recovery | M2 | `PactTreasury` fail-closed reverts + M2 bounded callback retry | `PactTreasury.invariant.t.sol`: `testDeterministic_FailedSettlementAndRecovery` | `m106-v3-deterministic-coverage.txt` | **Partially verified** | Local token/permission recovery verified; M2 callback retry pending M2 |
| `FR-018` | Alternative AI provider | M3 | Off-chain AI settings | N/A in M1 | N/A | **Not applicable to M1** | M3 scope |
| `FR-019` | Repeatable judge testing | M1.02–M1.06 | `PactOrganizationRegistry.createOrganization` + isolated `orgId` | `PactOrganizationRegistry.t.sol`: `testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation`; `PactTreasuryCancellation.t.sol`: `testRepeatedIndependentFinancialJourneys` | `m106-final-closeout-regression.txt` | **Locally verified** | Public UI & live judge walkthrough pending M4–M6 |
| `FR-020` | Public responsive app | M4 | Frontend (`apps/web/`) | N/A in M1 | N/A | **Not applicable to M1** | M4 scope |

### 2.2 Security Requirements (`SEC-001`–`SEC-020`)
| ID | Requirement | Source & Function(s) | Test File & Function(s) | Status |
|---|---|---|---|---|
| `SEC-001` | Authoritative USDC custody | `PactTreasury`: `deposit`, `actualUsdcCustody`, `unallocatedUsdcCustody` | `PactTreasuryCustody.t.sol`: `testUnsolicitedTransferCannotBeSpentByOrganizations`, `testAcceptConfiguredBaseSepoliaUsdcAddress`; `invariant_custodyReconciliation` | **Locally verified** |
| `SEC-002` | Atomic solvency enforcement | `PactTreasury`: `approveCommitment`, `_reconsiderCommitments` | `PactTreasuryReservations.t.sol`: `testFuzzCompetingApprovalsPreserveSolvency`; `invariant_orgAccountingMatchesIndependentGhost` | **Locally verified** |
| `SEC-003` | Governance authorization | `PactTreasury`: `approveCommitment`, `cancelCommitment` | `PactTreasuryReservations.t.sol`: `testRejectCrossOrganizationExecutor`, `testRejectLocalOriginImpersonation` | **Locally verified** |
| `SEC-004` | Organization isolation | `PactOrganizationRegistry` + `PactTreasury` (`orgId` keying) | `PactOrganizationRegistry.t.sol`: `testCrossOrganizationIsolation`; `PactTreasurySettlement.t.sol`: `testCrossOrganizationSettlementIsolation`; `PactTreasuryCancellation.t.sol`: `testCrossOrganizationCancellationIsolation` | **Locally verified** |
| `SEC-005` | Origin event authentication | `PactOrganizationRegistry.isAuthorizedOrigin` + `PactTreasury` origin checks | `PactTreasuryReservations.t.sol`: `testRejectRevokedOriginApproval`; `PactTreasurySettlement.t.sol`: `testRejectRevokedActualSettlementOrigin` | **Partially verified** (M2 `LogRecord` emitter auth pending M2) |
| `SEC-006` | Callback proxy authentication | `PactCallbackSecurity` (M2 `PactDestinationReceiver`) | `PactTreasury.setReactiveGateway` tested locally; M2 proxy auth pending | **Pending implementation** (M2) |
| `SEC-007` | Reactive identity authentication | `PactCallbackSecurity` (M2 `PactDestinationReceiver`) | `PactTreasury.setReactiveGateway` tested locally; M2 Reactive ID auth pending | **Pending implementation** (M2) |
| `SEC-008` | Replay protection | `PactTreasury`: `approveCommitment`, `_settleMilestone`, `_cancelCommitment` | `PactTreasurySettlement.t.sol`: `testGatewayAndLocalReplayProtection`; `PactTreasuryCancellation.t.sol`: `testLocalAndRemoteCancellationReplay` | **Locally verified** (M2 `executionId` replay pending M2) |
| `SEC-009` | Conflicting event protection | `PactTreasury`: `ConflictingCommitment`, `ConflictingMilestone` | `PactTreasuryReservations.t.sol`: `testRejectConflictingBeneficiary`; `PactTreasurySettlement.t.sol`: `testRejectConflictingMilestoneReplay`; `PactTreasury.invariant.t.sol` | **Locally verified** |
| `SEC-010` | Payment amount enforcement | `PactTreasury._settleMilestone` (`ExceedsOutstanding`) | `PactTreasurySettlement.t.sol`: `testRejectNewPaymentAfterCompletion`, `testRejectInvalidSettlementInputs` | **Locally verified** |
| `SEC-011` | Cancellation protection | `PactTreasury`: `_settleMilestone`, `approveCommitment` (tombstone) | `PactTreasuryCancellation.t.sol`: `testRejectNewSettlementAfterCancellation`, `testLateFundedApprovalAfterCancellation` | **Locally verified** |
| `SEC-012` | Withdrawal restrictions | `PactTreasury.withdrawAvailable` (`available = balance - reserved`) | `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario`; `PactTreasuryCustody.t.sol`: `testWithdrawAvailableAuthorizationAndIsolation` | **Locally verified** |
| `SEC-013` | Reentrancy protection | `PactTreasury.nonReentrant` + CEI | `PactTreasuryCustody.t.sol`: `testReentrancyBlockedOnDepositAndWithdraw`, `testWithdrawalReentrancyBlocked`; `PactTreasurySettlement.t.sol`: `testSettlementReentrancyBlocked` | **Locally verified** |
| `SEC-014` | Safe ERC-20 transfers | `SafeERC20Minimal` + `deposit` delta + `_transferExact` | `PactTreasuryCustody.t.sol`: `testRejectInvalidDeposits`, `testRejectOutgoingTransferMismatchAndFailedWithdrawal`; `PactTreasury.invariant.t.sol`: `testDeterministic_FailedSettlementAndRecovery` | **Locally verified** |
| `SEC-015` | Bounded failure recovery | `PactTreasury.MAX_RECONSIDER_SCAN = 25` + M2 bounded retries | `PactTreasuryCancellation.t.sol`: `testReconsiderInvalidLimits`/`testReconsiderMoreThanMaximumBatch` | **Partially verified** (M2 callback retry pending M2) |
| `SEC-016`–`SEC-018` | AI validation, credentials, RPC failures | Off-chain AI & RPC layer (M3) | N/A in M1 | **Not applicable to M1** |
| `SEC-019` | Execution funding isolation | `PactTreasury` has no `receive()`/`fallback()`; `PactServiceSecurity` isolated in M2 | `PactTreasuryCustody.t.sol`: `testTreasuryRejectsNativeEthTransfers` | **Locally verified** (M2 `PactServiceSecurity` integration pending) |
| `SEC-020` | Transaction evidence integrity | Live testnet verification (M2/M5) | N/A in M1 | **Pending live verification** |

### 2.3 Financial Invariants (`INV-001`–`INV-010`) & Acceptance Tests (`AT-001`–`AT-015`, `AT-020`)
- **`INV-001`–`INV-010`:** All 10 invariants are **Locally verified** via `PactTreasuryInvariantTest` (`7` invariants × `256` runs × `64` depth across 3 seeds = `344,064` calls, `0` reverts) and `PactTreasuryAdversarialTest` (`6` deterministic tests). Live testnet verification remains pending M2/M5.
- **`AT-001`–`AT-007` (Signature financial scenario):** Locally verified across `PactTreasuryReservations.t.sol`, `PactTreasurySettlement.t.sol`, and `PactTreasuryCancellation.t.sol` (`testReconsiderSignatureJourney`). Live Base Sepolia / offline Reactive execution pending M2/M5.
- **`AT-008`, `AT-011`–`AT-015`, `AT-020`:** Locally verified in M1 unit, fuzz, and invariant suites.
- **`AT-009`, `AT-010`, `AT-016`–`AT-019`, `AT-021`–`AT-024`:** Pending M2–M5.

---

## 3. M107-P03 — Scenario-Specific Gas Verification (`evidence/m1/m107-gas-report.txt`)

Measured locally on Foundry `0.3.0` (`solc 0.8.29`, `evm_version = "cancun"`, `optimizer_runs = 200`) using `gasleft()` deltas in `PactTreasuryGasProfileTest` (direct calls to `PactTreasury` from `GasGatewayStub`, excluding M2 `PactDestinationReceiver` / `CallbackProxy` overhead):

| Scenario | Storage Condition | Reverted? | Measured Gas | Notes |
|---|---|---|---:|---|
| `approveRemote_funded_cold` | Cold commitment & org reservation | No | `245,135` | `approveCommitment` via gateway |
| `approveRemote_unfunded_cold` | Cold commitment & FIFO queue head | No | `353,105` | Enqueues `_unfundedNodes` + updates `ReconsiderationState` |
| `settleRemote_partial_cold` | Cold milestone & first beneficiary transfer | No | `135,734` | Updates `balance`, `reserved`, `paidAmount`, `_transferExact` |
| `settleRemote_duplicate_noop` | Warm settled milestone | No | `11,824` | Idempotent return (`DuplicateMilestoneIgnored`) |
| `settleRemote_conflicting_revert` | Warm settled milestone (amount mismatch) | **Yes** | `9,447` | Reverts `ConflictingMilestone` |
| `settleRemote_complete_warm` | Warm beneficiary, second milestone | No | `70,167` | Transitions `PARTIALLY_PAID -> COMPLETED` |
| `cancelRemote_funded_unpaid` | Cold funded commitment | No | `79,987` | Releases full reservation + emits `LiquidityAvailable` |
| `cancelRemote_partially_paid` | Warm partially paid commitment | No | `36,187` | Releases unpaid remainder |
| `cancelRemote_unfunded` | Warm queued commitment | No | `44,030` | O(1) `_unlinkUnfunded` |
| `cancelRemote_tombstone` | Cold `NONE` commitment | No | `144,587` | Records `CANCELLED` tombstone |
| `reconsiderRemote_25_affordable` | 25 queued commitments funded in 1 batch | No | `458,484` | `scanned=25, funded=25` |
| `reconsiderRemote_25_unaffordable_cont` | 25 skipped + 26th remaining (zero-funded cont) | No | `184,489` | `scanned=25, funded=0, continuationRequired=true` |
| `reconsiderRemote_1_affordable_cont` | Warm continuation batch funding 26th | No | `48,003` | `scanned=1, funded=1, continuationRequired=false` |

**Gas Methodology Disclaimer:** These measurements are local Foundry observations only. They are **not** mathematically proven upper bounds and **cannot** be used alone to select the M2 `CALLBACK_GAS_LIMIT`. M2 must measure full end-to-end callback gas including `CallbackProxy` (`0x476F44b11F5C942c58f4c8E3d0300E5710743585`), `PactDestinationReceiver` authentication/replay storage, and live Base Sepolia execution (`PACT-008`). `MAX_RECONSIDER_SCAN = 25` is preserved.

---

## 4. M107-P04 — Source-Verified M2 Integration Interface Specification

### 4.1 `PactTreasury` M2-Facing Entry Points
| Function Signature | 4-Byte Selector | Authorization | Return Values | Key Custom Errors |
|---|---|---|---|---|
| `approveCommitment(bytes32,bytes32,uint256,address,bytes32,address,uint256)` | `0x5945fde6` | `msg.sender == reactiveGateway` (for remote `11155111`/`1301` or `84532`) + `isActiveOrg` + `isAuthorizedOrigin(orgId, originChainId, originContract)` | `uint8 resultingStatus` (`1` or `2`, or `5` on tombstone) | `OrganizationNotActive`, `UnsupportedOriginChain`, `UnauthorizedOrigin`, `InvalidCommitmentId`, `ConflictingCommitment`, `CustodyDeficit` |
| `settleRemoteMilestone(bytes32,bytes32,uint256,address,uint256,uint256,address)` | `0xb3da6fe9` | `reactiveGateway != 0 && msg.sender == reactiveGateway` + `isActiveOrg` + `isAuthorizedOrigin(orgId, sourceChainId, sourceContract)` | `uint8 resultingStatus` (`3` or `4`) | `UnauthorizedSettlementGateway`, `UnsupportedOriginChain`, `UnauthorizedOrigin`, `CommitmentNotFound`, `CommitmentNotFunded`, `CommitmentAlreadyFinalized`, `ConflictingMilestone`, `ExceedsOutstanding`, `CustodyDeficit`, `TransferAmountMismatch` |
| `cancelRemoteCommitment(bytes32,bytes32,uint256,address,bytes32,uint256,address)` | `0x1fd73ed0` | `reactiveGateway != 0 && msg.sender == reactiveGateway` + `isActiveOrg` + `isAuthorizedOrigin(orgId, sourceChainId, sourceContract)` | `uint8 resultingStatus` (`5`) | `UnauthorizedCancellationGateway`, `UnsupportedOriginChain`, `UnauthorizedOrigin`, `InvalidCommitmentId`, `CommitmentAlreadyFinalized` |
| `reconsiderRemoteCommitments(bytes32,uint256)` | `0xe0c232fb` | `reactiveGateway != 0 && msg.sender == reactiveGateway` + `isActiveOrg` + `1 <= maxScan <= 25` | `(uint256 scanned, uint256 funded, bool continuationRequired)` | `UnauthorizedReconsiderationGateway`, `OrganizationNotActive`, `InvalidReconsiderationScanLimit`, `CustodyDeficit` |

### 4.2 Key `PactTreasury` Events & `topic0` Hashes (Verified via `forge inspect PactTreasury events`)
- `LiquidityAvailable(bytes32,uint256)`: `0x54ffea487adf9a07e9f9da873f5109d16c2f196f66dc671e21018b1e8e07ca64`
- `ReconsiderationContinuationRequired(bytes32,uint256,uint256)`: `0xcc345bf1c5cc58df5b0f1218ec50f8ea8229cc0e3a259ab4dc97036a91bb3563`
- `ReconsiderationBatchProcessed(bytes32,uint256,uint256,uint256,bool)`: `0x848b60f76897b14eb1ae8e4c3e332e731764d8ba0cb9966439fba42821b012d6`
- `CommitmentApprovedAndFunded(...)`: `0x9cc538767aa1260592a0018993429cea43ad32c9fdee5ec279952b67bf2977fa`
- `CommitmentApprovedUnfunded(...)`: `0xde231cb4b0e3dc671b4a9d8939b42b977f5c602600ce39f5bc66816cbfde8b44`
- `MilestoneSettled(...)`: `0x9d76dd6d3c40d8f6aaea24758f6dfacc12d417673ed6766010e33b71eeac6c40`
- `CommitmentCancelled(...)`: `0xffc6dc7d61f7ae1fced5d38c7a41b54bc2e50a35f6a1722cd1a741ed8f82494a`
- `CancellationTombstoneRecorded(...)`: `0xd97c8d0f7c78cd3c598277d347bfb05f289505e9ec03d1543caa72cd6f3ee026`
- `LateApprovalRejected(...)`: `0x72693bb9e65281548426563637598ae8ab524addb40e8861d0baa07420ef08fd`

### 4.3 Commitment Identity vs. Instruction Provenance & M2 Responsibilities
- **Canonical Commitment Identity:** `commitmentId = keccak256(abi.encode(originChainId, originContract, orgId, proposalRef))` (immutable identity of the original governance proposal).
- **Instruction Provenance:** `(sourceChainId, sourceContract)` passed to `settleRemoteMilestone` and `cancelRemoteCommitment` — allows an organization to settle or cancel a commitment from *any* currently authorized origin of that same `orgId` (`testAcceptDifferentAuthorizedSettlementOrigin`), distinct from the original `originChainId`/`originContract`!
- **M2 Responsibilities (Not Yet Implemented):**
  1. `PactReactiveCoordinator` (Lasna `5318007`) must subscribe to authenticated `PactGovernanceOrigin` events on `{84532, 11155111, 1301}` and `LiquidityAvailable` / `ReconsiderationContinuationRequired` on `PactTreasury` (`84532`), dispatching callbacks via `requestCallbackV_1_0` (`0x6407b0c1`).
  2. `PactDestinationReceiver` (Base `84532`) must inherit `PactCallbackSecurity` (`msg.sender == callbackProxy` + `reactiveSender == authorizedReactive`), enforce `executionId` + `payloadHash` replay/conflict protection, and bind action-specific authority before calling `PactTreasury`.
  3. **Unique Reconsideration Batch Identities:** M2 must derive reconsideration `executionId` from `(orgId, liquidityVersion, passLiquidityVersion, remainingInPass, scanCursor)` (or `(originChainId, originContract, orgId, txHash, logIndex)`) so successive legitimate batches (`LiquidityAvailable` or `ReconsiderationContinuationRequired`) have distinct `executionId`s while duplicate deliveries of the same batch remain idempotent.
  4. **Recovery & Offline Execution:** Bounded retries on failed callbacks, recovery following origin reauthorization (`configureOrigin(..., true)`), destination outcome acknowledgment, and autonomous execution while AI/browser are offline.

---

## 5. M107-P05 — Adversarial Manual Security Audit Summary
Inspected all 25 areas in `PactOrganizationRegistry.sol` (250 lines) and `PactTreasury.sol` (1,668 lines):
- **Critical / High Findings:** **0**
- **Observations / M2 Trust Boundaries (Informational):**
  - **`M107-OBS-01` (M2 Gateway Provenance Trust):** `PactTreasury` lines 660–709 & 853–875 trust `reactiveGateway` to supply authentic `sourceChainId`/`sourceContract` and action-specific remote governance authorization. *Mitigation:* Enforced in M2 `PactDestinationReceiver` + `PactReactiveCoordinator` (`M104-01`).
  - **`M107-OBS-02` (Callback Gas Calibration):** `reconsiderRemoteCommitments(orgId, 25)` consumed `458,484` gas locally when funding 25 items; M2 must measure full end-to-end callback gas with gateway overhead before setting `CALLBACK_GAS_LIMIT`.
- **Constructor & Dependency Integrity:** `PactTreasury` rejects non-Base-Sepolia/non-31337 chains, non-`BASE_SEPOLIA_USDC` on Base Sepolia, and zero/EOA dependencies. `setReactiveGateway` is one-time, `protocolAdmin`-only, and requires `code.length > 0`.
- **Accounting, Reentrancy & DoS:** `nonReentrant` + CEI + `_transferExact` + `_requireSolventCustody` + `MAX_RECONSIDER_SCAN = 25` protect against reentrancy, fee-on-transfer mismatches, custody deficits, and unbounded gas loops.
````

## 3. Scenario Gas Profile Test (`contracts/test/unit/PactTreasuryGasProfile.t.sol`)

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

interface VmGas {
    function prank(address) external;
}

contract GasGatewayStub {
    function ping() external pure returns (bool) {
        return true;
    }
}

/// @title PactTreasuryGasProfileTest
/// @notice Narrowly scoped M107-P03 scenario-specific local gas measurements for M2-facing PactTreasury entry points.
contract PactTreasuryGasProfileTest {
    VmGas private constant vm =
        VmGas(address(uint160(uint256(keccak256("hevm cheat code")))));

    address private constant PROTOCOL_ADMIN = address(0x1111);
    address private constant ADMIN = address(0xA001);
    address private constant ORIGIN = address(0xA004);
    address private constant BENEFICIARY = address(0xBEEF);

    TestUSDCFixture private usdc;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;
    GasGatewayStub private gateway;
    bytes32 private orgId;

    event ScenarioGas(string scenario, bool reverted, uint256 gasUsed);

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            PROTOCOL_ADMIN
        );
        gateway = new GasGatewayStub();
        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(gateway));

        orgId = registry.createOrganization("Gas Profile Org", ADMIN);
        vm.prank(ADMIN);
        registry.grantRole(
            orgId,
            ORIGIN,
            IPactOrganizationRegistry.OrgRole.GOVERNANCE_EXECUTOR
        );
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

    function testGasProfile_RemoteApprovalSettlementAndCancellation() public {
        _deposit(200_000_000);

        // 1. Funded remote approval (cold commitment slot)
        bytes32 p1 = keccak256("gas-p1");
        bytes32 c1 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p1);
        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        treasury.approveCommitment(
            orgId,
            c1,
            11155111,
            ORIGIN,
            p1,
            BENEFICIARY,
            60_000_000
        );
        emit ScenarioGas("approveRemote_funded_cold", false, g0 - gasleft());

        // 2. Unfunded remote approval (cold queue + commitment)
        bytes32 p2 = keccak256("gas-p2");
        bytes32 c2 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p2);
        vm.prank(address(gateway));
        g0 = gasleft();
        treasury.approveCommitment(
            orgId,
            c2,
            11155111,
            ORIGIN,
            p2,
            BENEFICIARY,
            500_000_000
        );
        emit ScenarioGas("approveRemote_unfunded_cold", false, g0 - gasleft());

        // 3. Partial remote settlement (first transfer to beneficiary)
        vm.prank(address(gateway));
        g0 = gasleft();
        treasury.settleRemoteMilestone(
            orgId,
            c1,
            1,
            BENEFICIARY,
            20_000_000,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("settleRemote_partial_cold", false, g0 - gasleft());

        // 4. Duplicate remote settlement (idempotent no-op)
        vm.prank(address(gateway));
        g0 = gasleft();
        treasury.settleRemoteMilestone(
            orgId,
            c1,
            1,
            BENEFICIARY,
            20_000_000,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("settleRemote_duplicate_noop", false, g0 - gasleft());

        // 5. Conflicting remote settlement (reverted)
        vm.prank(address(gateway));
        g0 = gasleft();
        try
            treasury.settleRemoteMilestone(
                orgId,
                c1,
                1,
                BENEFICIARY,
                25_000_000,
                11155111,
                ORIGIN
            )
        {
            assert(false);
        } catch {
            emit ScenarioGas("settleRemote_conflicting_revert", true, g0 - gasleft());
        }

        // 6. Complete remote settlement (warm beneficiary)
        vm.prank(address(gateway));
        g0 = gasleft();
        treasury.settleRemoteMilestone(
            orgId,
            c1,
            2,
            BENEFICIARY,
            40_000_000,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("settleRemote_complete_warm", false, g0 - gasleft());

        // 7. Funded unpaid cancellation
        bytes32 p3 = keccak256("gas-p3");
        bytes32 c3 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p3);
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            c3,
            11155111,
            ORIGIN,
            p3,
            BENEFICIARY,
            30_000_000
        );
        vm.prank(address(gateway));
        g0 = gasleft();
        treasury.cancelRemoteCommitment(
            orgId,
            c3,
            11155111,
            ORIGIN,
            p3,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("cancelRemote_funded_unpaid", false, g0 - gasleft());

        // 8. Partially paid cancellation
        bytes32 p4 = keccak256("gas-p4");
        bytes32 c4 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p4);
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            c4,
            11155111,
            ORIGIN,
            p4,
            BENEFICIARY,
            30_000_000
        );
        vm.prank(address(gateway));
        treasury.settleRemoteMilestone(
            orgId,
            c4,
            1,
            BENEFICIARY,
            10_000_000,
            11155111,
            ORIGIN
        );
        vm.prank(address(gateway));
        g0 = gasleft();
        treasury.cancelRemoteCommitment(
            orgId,
            c4,
            11155111,
            ORIGIN,
            p4,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("cancelRemote_partially_paid", false, g0 - gasleft());

        // 9. Unfunded cancellation
        vm.prank(address(gateway));
        g0 = gasleft();
        treasury.cancelRemoteCommitment(
            orgId,
            c2,
            11155111,
            ORIGIN,
            p2,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("cancelRemote_unfunded", false, g0 - gasleft());

        // 10. Cancellation tombstone creation
        bytes32 p5 = keccak256("gas-p5");
        bytes32 c5 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p5);
        vm.prank(address(gateway));
        g0 = gasleft();
        treasury.cancelRemoteCommitment(
            orgId,
            c5,
            11155111,
            ORIGIN,
            p5,
            11155111,
            ORIGIN
        );
        emit ScenarioGas("cancelRemote_tombstone", false, g0 - gasleft());
    }

    function testGasProfile_Reconsideration25AffordableAndSkippedAndMixed()
        public
    {
        // A. 25 affordable commitments
        for (uint256 i = 0; i < 25; i++) {
            bytes32 p = keccak256(abi.encode("aff", i));
            bytes32 cid = treasury.computeCommitmentId(
                11155111,
                ORIGIN,
                orgId,
                p
            );
            vm.prank(address(gateway));
            treasury.approveCommitment(
                orgId,
                cid,
                11155111,
                ORIGIN,
                p,
                BENEFICIARY,
                1_000_000
            );
        }
        _deposit(25_000_000);
        vm.prank(address(gateway));
        uint256 g0 = gasleft();
        (uint256 sA, uint256 fA, ) = treasury.reconsiderRemoteCommitments(
            orgId,
            25
        );
        emit ScenarioGas("reconsiderRemote_25_affordable", false, g0 - gasleft());
        assert(sA == 25 && fA == 25);

        // B. 25 unaffordable commitments + 1 small 26th -> 25 skipped (zero-funded continuation)
        for (uint256 i = 0; i < 25; i++) {
            bytes32 p = keccak256(abi.encode("skip", i));
            bytes32 cid = treasury.computeCommitmentId(
                11155111,
                ORIGIN,
                orgId,
                p
            );
            vm.prank(address(gateway));
            treasury.approveCommitment(
                orgId,
                cid,
                11155111,
                ORIGIN,
                p,
                BENEFICIARY,
                100_000_000
            );
        }
        bytes32 p26 = keccak256("mixed-26");
        bytes32 c26 = treasury.computeCommitmentId(11155111, ORIGIN, orgId, p26);
        vm.prank(address(gateway));
        treasury.approveCommitment(
            orgId,
            c26,
            11155111,
            ORIGIN,
            p26,
            BENEFICIARY,
            5_000_000
        );
        _deposit(5_000_000);

        vm.prank(address(gateway));
        g0 = gasleft();
        (uint256 sB, uint256 fB, bool contB) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas(
            "reconsiderRemote_25_unaffordable_cont",
            false,
            g0 - gasleft()
        );
        assert(sB == 25 && fB == 0 && contB);

        // C. Mixed (26th affordable)
        vm.prank(address(gateway));
        g0 = gasleft();
        (uint256 sC, uint256 fC, bool contC) = treasury
            .reconsiderRemoteCommitments(orgId, 25);
        emit ScenarioGas("reconsiderRemote_1_affordable_cont", false, g0 - gasleft());
        assert(sC == 1 && fC == 1 && !contC);
    }
}
```

## 4. Gas Report (`evidence/m1/m107-gas-report.txt`)

```text
=== PACT M1.07 FOUNDRY GAS REPORT (UNIT & FUZZ SUITES) ===
Mon Nov 30 21:30:18 UTC 2026
forge 0.3.0 (5a8bd89 2024-12-20T08:46:21.555250780Z)
Compiling 1 files with Solc 0.8.29
Solc 0.8.29 finished in 807.34ms
Compiler run successful!

Ran 2 tests for test/unit/PactTreasuryGasProfile.t.sol:PactTreasuryGasProfileTest
[PASS] testGasProfile_Reconsideration25AffordableAndSkippedAndMixed() (gas: 19135822)
[PASS] testGasProfile_RemoteApprovalSettlementAndCancellation() (gas: 2512912)
Suite result: ok. 2 passed; 0 failed; 0 skipped; finished in 18.65ms (17.29ms CPU time)

Ran 7 tests for test/unit/PactOriginProbe.t.sol:PactOriginProbeTest
[PASS] testAuthorizedRequest() (gas: 51827)
[PASS] testFuzzPositiveAmount(uint256) (runs: 1001, μ: 52068, ~: 52034)
[PASS] testRejectInvalidOperator() (gas: 96560)
[PASS] testRejectUnauthorizedOperator() (gas: 227704)
[PASS] testRejectZeroAmount() (gas: 29788)
[PASS] testRequestIdDerivation() (gas: 51356)
[PASS] testUniqueRequestIds() (gas: 81110)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 65.10ms (64.84ms CPU time)

Ran 17 tests for test/unit/PactReactiveProbe.t.sol:PactReactiveProbeTest
[PASS] testConfigureDestination() (gas: 51225)
[PASS] testFuzzRejectUnauthorizedAdministrator(address) (runs: 1001, μ: 30300, ~: 30300)
[PASS] testInitialConfiguration() (gas: 13081)
[PASS] testRejectDestinationReplacement() (gas: 77398)
[PASS] testRejectExcessivePayment() (gas: 28516)
[PASS] testRejectInvalidAdministrator() (gas: 152724)
[PASS] testRejectReactionBeforeDestination() (gas: 35257)
[PASS] testRejectRegistrationBeforeDestination() (gas: 32536)
[PASS] testRejectUnauthorizedConfiguration() (gas: 30120)
[PASS] testRejectUnauthorizedOriginRegistration() (gas: 76102)
[PASS] testRejectUnauthorizedPayment() (gas: 28480)
[PASS] testRejectUnauthorizedReaction() (gas: 78905)
[PASS] testRejectUnregisteredOriginEvent() (gas: 83010)
[PASS] testRejectUnsupportedOrigin() (gas: 75926)
[PASS] testRejectZeroDestination() (gas: 29789)
[PASS] testRejectZeroOperator() (gas: 75976)
[PASS] testRejectZeroOriginAddress() (gas: 75862)
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 75.53ms (75.29ms CPU time)

Ran 13 tests for test/unit/PactDestinationProbe.t.sol:PactDestinationProbeTest
[PASS] testAuthorizedServicePayment() (gas: 39202)
[PASS] testDuplicateCallbackIsIdempotent() (gas: 298674)
[PASS] testFuzzDuplicateProtection(uint128) (runs: 1001, μ: 298994, ~: 298943)
[PASS] testRejectConflictingDuplicate() (gas: 296374)
[PASS] testRejectExcessivePayment() (gas: 28439)
[PASS] testRejectIncorrectReactiveSender() (gas: 32883)
[PASS] testRejectInvalidExecutionId() (gas: 32429)
[PASS] testRejectUnauthorizedPayment() (gas: 28370)
[PASS] testRejectUnauthorizedProxy() (gas: 32771)
[PASS] testRejectUnsupportedOrigin() (gas: 32715)
[PASS] testRejectWrongDestinationChain() (gas: 131747)
[PASS] testRejectZeroAmount() (gas: 32771)
[PASS] testValidCallback() (gas: 262072)
Suite result: ok. 13 passed; 0 failed; 0 skipped; finished in 169.54ms (168.74ms CPU time)

Ran 9 tests for test/unit/PactOrganizationRegistry.t.sol:PactOrganizationRegistryTest
[PASS] testCannotRevokePrimaryAdminWithoutTransfer() (gas: 232823)
[PASS] testConfigureSupportedOriginsAndRejectArbitrum() (gas: 377386)
[PASS] testCreateOrganizationAndInitialAdmin() (gas: 152496)
[PASS] testCrossOrganizationIsolation() (gas: 355827)
[PASS] testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation(address,address) (runs: 1001, μ: 332199, ~: 332425)
[PASS] testGrantAndRevokeRoles() (gas: 230379)
[PASS] testInactiveOrganizationDisablesRolesAndOrigins() (gas: 288901)
[PASS] testRejectInvalidOrganizationCreation() (gas: 54438)
[PASS] testTransferOrgAdminSelfTransferIsSafelyIdempotent() (gas: 235219)
Suite result: ok. 9 passed; 0 failed; 0 skipped; finished in 306.99ms (306.66ms CPU time)

Ran 14 tests for test/unit/PactTreasuryReservations.t.sol:PactTreasuryReservationsTest
[PASS] testCompetingApprovalsReverseOrderRemainsSolvent() (gas: 883988)
[PASS] testCrossOrganizationReservationIsolation() (gas: 1518417)
[PASS] testFuzzCompetingApprovalsPreserveSolvency(uint64,uint64,uint64) (runs: 1001, μ: 885450, ~: 910443)
[PASS] testLocalCallerCannotImpersonateRemoteOrigin() (gas: 247208)
[PASS] testMandatoryReservationScenario() (gas: 1150836)
[PASS] testRejectConflictingApprovalAndInvalidIds() (gas: 641277)
[PASS] testRejectConflictingBeneficiary() (gas: 554315)
[PASS] testRejectCrossOrganizationExecutor() (gas: 258015)
[PASS] testRejectInactiveOrganizationApproval() (gas: 282955)
[PASS] testRejectInvalidApprovalInputs() (gas: 376969)
[PASS] testRejectLocalOriginImpersonation() (gas: 313335)
[PASS] testRejectRevokedOriginApproval() (gas: 316108)
[PASS] testRejectTreasuryAsRecipient() (gas: 299412)
[PASS] testRejectUnsupportedApprovalChain() (gas: 52874)
Suite result: ok. 14 passed; 0 failed; 0 skipped; finished in 652.67ms (650.85ms CPU time)

Ran 17 tests for test/unit/PactTreasuryCustody.t.sol:PactTreasuryCustodyTest
[PASS] testAcceptConfiguredBaseSepoliaUsdcAddress() (gas: 4171808)
[PASS] testConstructorRejectsZeroAddresses() (gas: 1231179)
[PASS] testDepositAndAuthoritativeAccounting() (gas: 391901)
[PASS] testFuzzMultiOrgAccountingIsolation(uint96,uint96,uint96) (runs: 1001, μ: 453087, ~: 469557)
[PASS] testInactiveOrgInsufficientAllowanceBalanceRevokedManagerAndInvalidWithdraw() (gas: 609064)
[PASS] testReactiveGatewayOneTimeConfigurationByProtocolAdmin() (gas: 379732)
[PASS] testReentrancyBlockedOnDepositAndWithdraw() (gas: 397528)
[PASS] testRejectIncorrectBaseSepoliaUsdc() (gas: 417723)
[PASS] testRejectInvalidDeposits() (gas: 400004)
[PASS] testRejectOutgoingTransferMismatchAndFailedWithdrawal() (gas: 494301)
[PASS] testRejectRegistryWithoutBytecode() (gas: 420203)
[PASS] testRejectTokenWithoutBytecode() (gas: 417543)
[PASS] testRejectUnsupportedTreasuryChain() (gas: 417606)
[PASS] testTreasuryRejectsNativeEthTransfers() (gas: 36103)
[PASS] testUnsolicitedTransferCannotBeSpentByOrganizations() (gas: 340877)
[PASS] testWithdrawAvailableAuthorizationAndIsolation() (gas: 379626)
[PASS] testWithdrawalReentrancyBlocked() (gas: 492676)
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 629.93ms (634.76ms CPU time)

Ran 25 tests for test/unit/PactTreasurySettlement.t.sol:PactTreasurySettlementTest
[PASS] testAcceptDifferentAuthorizedSettlementOrigin() (gas: 1107239)
[PASS] testCrossOrganizationSettlementIsolation() (gas: 1713316)
[PASS] testCustodyDeficitBlocksFinancialOutflows() (gas: 983839)
[PASS] testFuzzDynamicSettlement(uint96,uint96,uint96,uint256) (runs: 1001, μ: 901071, ~: 906728)
[PASS] testGatewayAndLocalReplayProtection() (gas: 1222145)
[PASS] testMandatorySettlementScenario() (gas: 1363096)
[PASS] testMultipleDynamicMilestones() (gas: 999267)
[PASS] testRejectConflictingLocalRemoteReplay() (gas: 862225)
[PASS] testRejectConflictingMilestoneReplay() (gas: 806822)
[PASS] testRejectCrossOrganizationSettlementOrigin() (gas: 726661)
[PASS] testRejectGatewayLocalSettlementBypass() (gas: 536470)
[PASS] testRejectIncorrectActualSourceContract() (gas: 601894)
[PASS] testRejectInvalidSettlementInputs() (gas: 808748)
[PASS] testRejectNewPaymentAfterCompletion() (gas: 735815)
[PASS] testRejectPrivilegedGatewayLocalBypass() (gas: 591884)
[PASS] testRejectRevokedActualSettlementOrigin() (gas: 639468)
[PASS] testRejectRevokedVerifier() (gas: 575758)
[PASS] testRejectSettlementTransferMismatch() (gas: 989964)
[PASS] testRejectUnauthorizedRemoteCaller() (gas: 535368)
[PASS] testRejectUnauthorizedSettlement() (gas: 720751)
[PASS] testRejectUnfundedSettlement() (gas: 665895)
[PASS] testRejectUnknownCommitment() (gas: 77938)
[PASS] testRejectUnsupportedSettlementSourceChain() (gas: 542922)
[PASS] testSettlementReentrancyBlocked() (gas: 1010701)
[PASS] testSettlementTransferFailureRollsBackCompletely() (gas: 966733)
Suite result: ok. 25 passed; 0 failed; 0 skipped; finished in 1.12s (1.13s CPU time)

Ran 78 tests for test/unit/PactTreasuryCancellation.t.sol:PactTreasuryCancellationTest
[PASS] testActivePassAppendNewCommitment() (gas: 1884543)
[PASS] testActivePassCancellationCompletesPass() (gas: 1362293)
[PASS] testActivePassCancellationReleasesLiquidity() (gas: 1753630)
[PASS] testActivePassNewLiquidityRevisitsHead() (gas: 1532429)
[PASS] testActivePassRemoveCursor() (gas: 1590158)
[PASS] testActivePassRemoveInspectedNode() (gas: 1680977)
[PASS] testActivePassRemoveNewlyAppendedNode() (gas: 1943834)
[PASS] testActivePassRemovePendingTail() (gas: 1584481)
[PASS] testAdminCancellationAfterOriginRevocation() (gas: 681131)
[PASS] testAuthorizedExecutorCancellation() (gas: 600796)
[PASS] testAuthorizedExecutorReconsideration() (gas: 932101)
[PASS] testAuthorizedManagerReconsideration() (gas: 942430)
[PASS] testCancelFullyFundedCommitment() (gas: 596473)
[PASS] testCancelPartiallyPaidCommitment() (gas: 802379)
[PASS] testCancelUnfundedCommitment() (gas: 682394)
[PASS] testCancellationBeforeApproval() (gas: 463249)
[PASS] testCancellationDuringCustodyDeficit() (gas: 960913)
[PASS] testCancellationPreservesNewLiquidity() (gas: 1660832)
[PASS] testCancellationPreservesOtherCommitments() (gas: 1482794)
[PASS] testCrossOrganizationCancellationIsolation() (gas: 1398267)
[PASS] testCrossOrganizationReconsiderationIsolation() (gas: 1820826)
[PASS] testDuplicateCancellationIsIdempotent() (gas: 879373)
[PASS] testDynamicBeneficiaryIsolation() (gas: 1596752)
[PASS] testEventCancellationLiquidity() (gas: 1209252)
[PASS] testEventCompletedPassNoContinuation() (gas: 1644721)
[PASS] testEventDepositLiquidity() (gas: 774829)
[PASS] testEventNoLiquidityWithoutQueue() (gas: 210993)
[PASS] testEventReconsiderationFunding() (gas: 932062)
[PASS] testEventZeroFundedContinuation() (gas: 1627973)
[PASS] testFuzzDynamicCancellation(uint96,uint96,uint96) (runs: 1001, μ: 840274, ~: 840243)
[PASS] testFuzzDynamicFinancialJourney(uint64,uint64,uint64,uint64,uint8,bytes32) (runs: 1001, μ: 1695672, ~: 1697554)
[PASS] testFuzzRandomizedQueueFunding(bytes32,uint8,uint8,uint64) (runs: 1001, μ: 2715919, ~: 2392689)
[PASS] testLateFundedApprovalAfterCancellation() (gas: 854851)
[PASS] testLateUnfundedApprovalAfterCancellation() (gas: 880094)
[PASS] testLocalAndRemoteCancellationReplay() (gas: 882718)
[PASS] testManualRecoveryAfterCompletedPass() (gas: 1732071)
[PASS] testMeasureMaximumFundedBatchGas() (gas: 9617766)
[PASS] testMeasureMaximumSkippedBatchGas() (gas: 9286973)
[PASS] testQueueDuplicateApproval() (gas: 1354041)
[PASS] testQueueDuplicateRemoval() (gas: 1453952)
[PASS] testQueueRemoveHead() (gas: 1376322)
[PASS] testQueueRemoveMiddle() (gas: 1491799)
[PASS] testQueueRemoveTail() (gas: 1428475)
[PASS] testQueueReuseAfterEmpty() (gas: 12579498)
[PASS] testReconsiderAfterDeposit() (gas: 943743)
[PASS] testReconsiderAfterOriginReauthorization() (gas: 1111922)
[PASS] testReconsiderEmptyQueue() (gas: 295031)
[PASS] testReconsiderMoreThanMaximumBatch() (gas: 22949872)
[PASS] testReconsiderRejectsCustodyDeficit() (gas: 1136326)
[PASS] testReconsiderRepeatedCallNoDoubleReservation() (gas: 1304803)
[PASS] testReconsiderSignatureJourney() (gas: 1398587)
[PASS] testReconsiderSkipsRevokedOrigin() (gas: 980169)
[PASS] testReconsiderSkipsUnaffordableHead() (gas: 1300013)
[PASS] testReconsiderStopsAtZeroAvailable() (gas: 1288289)
[PASS] testReconsiderZeroFundedContinuation() (gas: 1625006)
[PASS] testReconsiderationCannotRestoreCancelled() (gas: 1014814)
[PASS] testRejectCancellationAfterCompletion() (gas: 732628)
[PASS] testRejectConflictingAmountAfterCancellation() (gas: 654302)
[PASS] testRejectConflictingBeneficiaryAfterCancellation() (gas: 654197)
[PASS] testRejectGatewayLocalCancellationBypass() (gas: 537152)
[PASS] testRejectInactiveOrgReconsideration() (gas: 1578556)
[PASS] testRejectIncorrectCancellationIdentity() (gas: 544634)
[PASS] testRejectIncorrectRemoteCancellationSource() (gas: 547397)
[PASS] testRejectInvalidReconsiderationLimits() (gas: 1380121)
[PASS] testRejectNewSettlementAfterCancellation() (gas: 885425)
[PASS] testRejectPrivilegedGatewayCancellationBypass() (gas: 592496)
[PASS] testRejectPrivilegedGatewayReconsiderationBypass() (gas: 1380837)
[PASS] testRejectRevokedRemoteCancellationOrigin() (gas: 637909)
[PASS] testRejectUnauthorizedCancellation() (gas: 690143)
[PASS] testRejectUnauthorizedReconsideration() (gas: 1354544)
[PASS] testRejectUnauthorizedRemoteCancellation() (gas: 535905)
[PASS] testRejectUnauthorizedRemoteReconsideration() (gas: 1323756)
[PASS] testRejectVerifierOnlyReconsideration() (gas: 1340390)
[PASS] testRemoteCompletedPassCannotRestart() (gas: 2059008)
[PASS] testRemoteNewLiquidityRestartsPass() (gas: 1232184)
[PASS] testRepeatedIndependentFinancialJourneys() (gas: 14061130)
[PASS] testSettlementBeforeApprovalThenRetry() (gas: 818834)
[PASS] testSettlementBeforeFundingThenRetry() (gas: 1261764)
Suite result: ok. 78 passed; 0 failed; 0 skipped; finished in 4.20s (4.28s CPU time)

╭-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------╮
| src/core/PactOrganizationRegistry.sol:PactOrganizationRegistry Contract |                 |        |        |        |         |
+================================================================================================================================+
| Deployment Cost                                                         | Deployment Size |        |        |        |         |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| 1205377                                                                 | 5355            |        |        |        |         |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
|                                                                         |                 |        |        |        |         |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| Function Name                                                           | Min             | Avg    | Median | Max    | # Calls |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| checkRole                                                               | 752             | 3175   | 3178   | 3178   | 6755    |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| configureOrigin                                                         | 27170           | 50648  | 51806  | 51822  | 175     |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| createOrganization                                                      | 22114           | 132349 | 139517 | 167568 | 681     |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| getOrganization                                                         | 2022            | 2022   | 2022   | 2022   | 1       |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| grantRole                                                               | 26890           | 37749  | 27118  | 52215  | 899     |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| isActiveOrg                                                             | 483             | 2169   | 2483   | 2483   | 11937   |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| isAuthorizedOrigin                                                      | 745             | 2778   | 3184   | 3184   | 5448    |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| orgNonce                                                                | 382             | 382    | 382    | 382    | 1       |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| revokeRole                                                              | 27238           | 29454  | 30193  | 30193  | 4       |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| setOrganizationActive                                                   | 26678           | 30283  | 31185  | 31185  | 5       |
|-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| transferOrgAdmin                                                        | 26962           | 42039  | 42039  | 57116  | 2       |
╰-------------------------------------------------------------------------+-----------------+--------+--------+--------+---------╯

╭-------------------------------------------------+-----------------+--------+--------+---------+---------╮
| src/core/PactTreasury.sol:PactTreasury Contract |                 |        |        |         |         |
+=========================================================================================================+
| Deployment Cost                                 | Deployment Size |        |        |         |         |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| 4120208                                         | 19613           |        |        |         |         |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
|                                                 |                 |        |        |         |         |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| Function Name                                   | Min             | Avg    | Median | Max     | # Calls |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| BASE_SEPOLIA_USDC                               | 260             | 260    | 260    | 260     | 1       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| actualUsdcCustody                               | 1228            | 1541   | 1228   | 5728    | 3693    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| approveCommitment                               | 34343           | 330861 | 339573 | 392886  | 3432    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| availableFunds                                  | 742             | 1780   | 2742   | 4742    | 514     |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| cancelCommitment                                | 30608           | 76754  | 78619  | 176027  | 1112    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| cancelRemoteCommitment                          | 31223           | 82024  | 90669  | 174666  | 9       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| computeCommitmentId                             | 743             | 743    | 743    | 743     | 3424    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| computeMilestoneId                              | 503             | 503    | 503    | 503     | 7       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| custodyDeficit                                  | 1331            | 1331   | 1331   | 1499    | 3186    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| deposit                                         | 32478           | 113566 | 115144 | 157794  | 1943    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| fallback                                        | 21043           | 21043  | 21043  | 21043   | 1       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| getCommitment                                   | 1539            | 2007   | 2003   | 9539    | 1221    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| getMilestone                                    | 1268            | 3668   | 5268   | 5268    | 5       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| getOrgAccounting                                | 1036            | 2155   | 1036   | 9036    | 3443    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| getReconsiderationState                         | 2176            | 8804   | 12176  | 22176   | 901     |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| globalBalance                                   | 350             | 480    | 350    | 2350    | 3950    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| globalReserved                                  | 352             | 562    | 352    | 2352    | 3455    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| isQueuedUnfunded                                | 658             | 964    | 658    | 2658    | 5024    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| reactiveGateway                                 | 423             | 423    | 423    | 423     | 1       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| reconsiderCommitments                           | 29281           | 122547 | 106746 | 227049  | 50      |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| reconsiderRemoteCommitments                     | 29478           | 129502 | 105013 | 1096512 | 1387    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| registry                                        | 304             | 304    | 304    | 304     | 1       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| setReactiveGateway                              | 21720           | 47216  | 48000  | 48000   | 124     |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| settleMilestone                                 | 30209           | 146227 | 164282 | 247788  | 1869    |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| settleRemoteMilestone                           | 30826           | 92320  | 47534  | 208744  | 17      |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| unallocatedUsdcCustody                          | 1311            | 1393   | 1393   | 1476    | 2       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| usdc                                            | 305             | 305    | 305    | 305     | 1       |
|-------------------------------------------------+-----------------+--------+--------+---------+---------|
| withdrawAvailable                               | 32782           | 91373  | 93527  | 128865  | 253     |
╰-------------------------------------------------+-----------------+--------+--------+---------+---------╯

╭-------------------------------------------------------------------+-----------------+--------+--------+--------+---------╮
| src/probes/PactDestinationProbe.sol:PactDestinationProbe Contract |                 |        |        |        |         |
+==========================================================================================================================+
| Deployment Cost                                                   | Deployment Size |        |        |        |         |
|-------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| 588090                                                            | 2864            |        |        |        |         |
|-------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
|                                                                   |                 |        |        |        |         |
|-------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| Function Name                                                     | Min             | Avg    | Median | Max    | # Calls |
|-------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| executeCommitment                                                 | 23583           | 142605 | 38290  | 249062 | 522     |
|-------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| executionCount                                                    | 349             | 349    | 349    | 349    | 258     |
|-------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| executions                                                        | 1491            | 1491   | 1491   | 1491   | 1       |
|-------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| pay                                                               | 21681           | 24495  | 21737  | 30067  | 3       |
|-------------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| totalRecordedAmount                                               | 350             | 350    | 350    | 350    | 258     |
╰-------------------------------------------------------------------+-----------------+--------+--------+--------+---------╯

╭---------------------------------------------------------+-----------------+-------+--------+-------+---------╮
| src/probes/PactOriginProbe.sol:PactOriginProbe Contract |                 |       |        |       |         |
+==============================================================================================================+
| Deployment Cost                                         | Deployment Size |       |        |       |         |
|---------------------------------------------------------+-----------------+-------+--------+-------+---------|
| 170515                                                  | 733             |       |        |       |         |
|---------------------------------------------------------+-----------------+-------+--------+-------+---------|
|                                                         |                 |       |        |       |         |
|---------------------------------------------------------+-----------------+-------+--------+-------+---------|
| Function Name                                           | Min             | Avg   | Median | Max   | # Calls |
|---------------------------------------------------------+-----------------+-------+--------+-------+---------|
| requestCommitment                                       | 21526           | 45719 | 45891  | 46227 | 262     |
|---------------------------------------------------------+-----------------+-------+--------+-------+---------|
| sequence                                                | 260             | 275   | 260    | 2260  | 260     |
╰---------------------------------------------------------+-----------------+-------+--------+-------+---------╯

╭-------------------------------------------------------------+-----------------+-------+--------+-------+---------╮
| src/probes/PactReactiveProbe.sol:PactReactiveProbe Contract |                 |       |        |       |         |
+==================================================================================================================+
| Deployment Cost                                             | Deployment Size |       |        |       |         |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| 892913                                                      | 4155            |       |        |       |         |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
|                                                             |                 |       |        |       |         |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| Function Name                                               | Min             | Avg   | Median | Max   | # Calls |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| DESTINATION_CHAIN                                           | 251             | 251   | 251    | 251   | 1       |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| administrator                                               | 325             | 325   | 325    | 325   | 1       |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| configureDestination                                        | 21620           | 22330 | 21620  | 45055 | 267     |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| destination                                                 | 379             | 1379  | 1379   | 2379  | 2       |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| dispatchCount                                               | 2328            | 2328  | 2328   | 2328  | 1       |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| pay                                                         | 21681           | 21709 | 21709  | 21737 | 2       |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| react                                                       | 23617           | 25787 | 25733  | 28013 | 3       |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| registerOrigin                                              | 22100           | 22631 | 22217  | 24401 | 5       |
|-------------------------------------------------------------+-----------------+-------+--------+-------+---------|
| serviceProvider                                             | 304             | 304   | 304    | 304   | 1       |
╰-------------------------------------------------------------+-----------------+-------+--------+-------+---------╯

╭------------------------------------------------------------+-----------------+--------+--------+--------+---------╮
| test/fixtures/TestUSDCFixture.sol:TestUSDCFixture Contract |                 |        |        |        |         |
+===================================================================================================================+
| Deployment Cost                                            | Deployment Size |        |        |        |         |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| 792029                                                     | 3444            |        |        |        |         |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
|                                                            |                 |        |        |        |         |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| Function Name                                              | Min             | Avg    | Median | Max    | # Calls |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| approve                                                    | 44281           | 44323  | 44305  | 44425  | 1937    |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| balanceOf                                                  | 553             | 1169   | 553    | 2553   | 25523   |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| lastReenterReturnData                                      | 1145            | 1145   | 1145   | 1145   | 3       |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| lastReenterSuccess                                         | 375             | 375    | 375    | 375    | 3       |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| mint                                                       | 27157           | 44051  | 44041  | 44161  | 1939    |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| setFeeOnTransferAmount                                     | 21669           | 32625  | 32625  | 43581  | 2       |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| setForceFailTransfer                                       | 21783           | 32739  | 32739  | 43695  | 4       |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| setForceFailTransferFrom                                   | 43688           | 43688  | 43688  | 43688  | 1       |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| setOutgoingFeeAmount                                       | 21669           | 32634  | 32631  | 43605  | 4       |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| setReenterHook                                             | 134338          | 164236 | 156675 | 201697 | 3       |
|------------------------------------------------------------+-----------------+--------+--------+--------+---------|
| transfer                                                   | 34377           | 47387  | 56061  | 56061  | 5       |
╰------------------------------------------------------------+-----------------+--------+--------+--------+---------╯


Ran 9 test suites in 4.55s (7.23s CPU time): 182 tests passed, 0 failed, 0 skipped (182 total tests)
=== PACT M1.07 SCENARIO-SPECIFIC M2 ENTRYPOINT GAS MEASUREMENTS ===
[PASS] testGasProfile_Reconsideration25AffordableAndSkippedAndMixed() (gas: 13232140)
    ├─ emit ScenarioGas(scenario: "reconsiderRemote_25_affordable", reverted: false, gasUsed: 458484 [4.584e5])
    ├─ emit ScenarioGas(scenario: "reconsiderRemote_25_unaffordable_cont", reverted: false, gasUsed: 184489 [1.844e5])
    ├─ emit ScenarioGas(scenario: "reconsiderRemote_1_affordable_cont", reverted: false, gasUsed: 48003 [4.8e4])
[PASS] testGasProfile_RemoteApprovalSettlementAndCancellation() (gas: 1572312)
    ├─ emit ScenarioGas(scenario: "approveRemote_funded_cold", reverted: false, gasUsed: 245135 [2.451e5])
    ├─ emit ScenarioGas(scenario: "approveRemote_unfunded_cold", reverted: false, gasUsed: 353105 [3.531e5])
    ├─ emit ScenarioGas(scenario: "settleRemote_partial_cold", reverted: false, gasUsed: 135734 [1.357e5])
    ├─ emit ScenarioGas(scenario: "settleRemote_duplicate_noop", reverted: false, gasUsed: 11824 [1.182e4])
    ├─ emit ScenarioGas(scenario: "settleRemote_conflicting_revert", reverted: true, gasUsed: 9447)
    ├─ emit ScenarioGas(scenario: "settleRemote_complete_warm", reverted: false, gasUsed: 70167 [7.016e4])
    ├─ emit ScenarioGas(scenario: "cancelRemote_funded_unpaid", reverted: false, gasUsed: 79987 [7.998e4])
    ├─ emit ScenarioGas(scenario: "cancelRemote_partially_paid", reverted: false, gasUsed: 36187 [3.618e4])
    ├─ emit ScenarioGas(scenario: "cancelRemote_unfunded", reverted: false, gasUsed: 44030 [4.403e4])
    ├─ emit ScenarioGas(scenario: "cancelRemote_tombstone", reverted: false, gasUsed: 144587 [1.445e5])
EXIT_CODE=0
```

## 5. Three-Seed Invariant Log (`evidence/m1/m107-invariant-seeds.txt`)

```text
=== SEED 0x1111 ===
No files changed, compilation skipped

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 30.03s (86.17ms CPU time)

Ran 7 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryInvariantTest
[PASS] invariant_aggregateAccountingEqualsSumOfOrgs() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_commitmentsConservationAndStatus() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_custodyReconciliation() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_orgAccountingMatchesIndependentGhost() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_queueStructureConsistent() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_unapprovedCommitmentRemainsNone() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_zeroUnexpectedFailures() (runs: 256, calls: 16384, reverts: 0)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 30.02s (95.16s CPU time)

Ran 2 test suites in 30.03s (60.05s CPU time): 13 tests passed, 0 failed, 0 skipped (13 total tests)
=== SEED 0x2222 ===
No files changed, compilation skipped

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 28.40s (58.07ms CPU time)

Ran 7 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryInvariantTest
[PASS] invariant_aggregateAccountingEqualsSumOfOrgs() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_commitmentsConservationAndStatus() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_custodyReconciliation() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_orgAccountingMatchesIndependentGhost() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_queueStructureConsistent() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_unapprovedCommitmentRemainsNone() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_zeroUnexpectedFailures() (runs: 256, calls: 16384, reverts: 0)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 28.40s (94.34s CPU time)

Ran 2 test suites in 28.41s (56.80s CPU time): 13 tests passed, 0 failed, 0 skipped (13 total tests)
=== SEED 0x3333 ===
No files changed, compilation skipped

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 22.48s (55.80ms CPU time)

Ran 7 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryInvariantTest
[PASS] invariant_aggregateAccountingEqualsSumOfOrgs() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_commitmentsConservationAndStatus() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_custodyReconciliation() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_orgAccountingMatchesIndependentGhost() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_queueStructureConsistent() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_unapprovedCommitmentRemainsNone() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_zeroUnexpectedFailures() (runs: 256, calls: 16384, reverts: 0)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 25.92s (83.43s CPU time)

Ran 2 test suites in 25.92s (48.40s CPU time): 13 tests passed, 0 failed, 0 skipped (13 total tests)
```

## 6. Final Regression Log (`evidence/m1/m107-final-regression.txt`)

```text
No files changed, compilation skipped

Ran 2 tests for test/unit/PactTreasuryGasProfile.t.sol:PactTreasuryGasProfileTest
[PASS] testGasProfile_Reconsideration25AffordableAndSkippedAndMixed() (gas: 13232140)
[PASS] testGasProfile_RemoteApprovalSettlementAndCancellation() (gas: 1572312)
Suite result: ok. 2 passed; 0 failed; 0 skipped; finished in 28.48ms (26.05ms CPU time)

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
Suite result: ok. 13 passed; 0 failed; 0 skipped; finished in 211.02ms (209.66ms CPU time)

Ran 9 tests for test/unit/PactOrganizationRegistry.t.sol:PactOrganizationRegistryTest
[PASS] testCannotRevokePrimaryAdminWithoutTransfer() (gas: 143595)
[PASS] testConfigureSupportedOriginsAndRejectArbitrum() (gas: 220718)
[PASS] testCreateOrganizationAndInitialAdmin() (gas: 130764)
[PASS] testCrossOrganizationIsolation() (gas: 235971)
[PASS] testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation(address,address) (runs: 1001, μ: 235582, ~: 235789)
[PASS] testGrantAndRevokeRoles() (gas: 141811)
[PASS] testInactiveOrganizationDisablesRolesAndOrigins() (gas: 186765)
[PASS] testRejectInvalidOrganizationCreation() (gas: 11246)
[PASS] testTransferOrgAdminSelfTransferIsSafelyIdempotent() (gas: 161891)
Suite result: ok. 9 passed; 0 failed; 0 skipped; finished in 350.15ms (349.64ms CPU time)

Ran 7 tests for test/unit/PactOriginProbe.t.sol:PactOriginProbeTest
[PASS] testAuthorizedRequest() (gas: 30587)
[PASS] testFuzzPositiveAmount(uint256) (runs: 1001, μ: 30734, ~: 30734)
[PASS] testRejectInvalidOperator() (gas: 33106)
[PASS] testRejectUnauthorizedOperator() (gas: 142986)
[PASS] testRejectZeroAmount() (gas: 8596)
[PASS] testRequestIdDerivation() (gas: 30116)
[PASS] testUniqueRequestIds() (gas: 33830)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 79.94ms (79.64ms CPU time)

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
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 66.20ms (65.74ms CPU time)

Ran 6 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryAdversarialTest
[PASS] testDeterministic_ActivePassQueueMutations() (gas: 11988371)
[PASS] testDeterministic_AllTransitionsAndCoverage() (gas: 14112056)
[PASS] testDeterministic_CustodyDeficitAllEntryPoints() (gas: 951046)
[PASS] testDeterministic_FailedSettlementAndRecovery() (gas: 9776946)
[PASS] testDeterministic_PermissionAndOrgRecoveryJourneys() (gas: 10492647)
[PASS] testDeterministic_ZeroFunded26ItemContinuation() (gas: 7800101)
Suite result: ok. 6 passed; 0 failed; 0 skipped; finished in 83.02ms (79.13ms CPU time)

Ran 14 tests for test/unit/PactTreasuryReservations.t.sol:PactTreasuryReservationsTest
[PASS] testCompetingApprovalsReverseOrderRemainsSolvent() (gas: 718996)
[PASS] testCrossOrganizationReservationIsolation() (gas: 1136637)
[PASS] testFuzzCompetingApprovalsPreserveSolvency(uint64,uint64,uint64) (runs: 1001, μ: 713352, ~: 745431)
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
Suite result: ok. 14 passed; 0 failed; 0 skipped; finished in 891.57ms (888.19ms CPU time)

Ran 25 tests for test/unit/PactTreasurySettlement.t.sol:PactTreasurySettlementTest
[PASS] testAcceptDifferentAuthorizedSettlementOrigin() (gas: 661263)
[PASS] testCrossOrganizationSettlementIsolation() (gas: 1105304)
[PASS] testCustodyDeficitBlocksFinancialOutflows() (gas: 567891)
[PASS] testFuzzDynamicSettlement(uint96,uint96,uint96,uint256) (runs: 1001, μ: 556601, ~: 559928)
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
Suite result: ok. 25 passed; 0 failed; 0 skipped; finished in 1.57s (1.57s CPU time)

Ran 17 tests for test/unit/PactTreasuryCustody.t.sol:PactTreasuryCustodyTest
[PASS] testAcceptConfiguredBaseSepoliaUsdcAddress() (gas: 3820450)
[PASS] testConstructorRejectsZeroAddresses() (gas: 185109)
[PASS] testDepositAndAuthoritativeAccounting() (gas: 209974)
[PASS] testFuzzMultiOrgAccountingIsolation(uint96,uint96,uint96) (runs: 1001, μ: 226747, ~: 237052)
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
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 746.23ms (729.65ms CPU time)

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
[PASS] testFuzzDynamicFinancialJourney(uint64,uint64,uint64,uint64,uint8,bytes32) (runs: 1001, μ: 1046497, ~: 1046487)
[PASS] testFuzzRandomizedQueueFunding(bytes32,uint8,uint8,uint64) (runs: 1001, μ: 2055126, ~: 1783540)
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
Suite result: ok. 78 passed; 0 failed; 0 skipped; finished in 7.47s (7.46s CPU time)

Ran 7 tests for test/invariant/PactTreasury.invariant.t.sol:PactTreasuryInvariantTest
[PASS] invariant_aggregateAccountingEqualsSumOfOrgs() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_commitmentsConservationAndStatus() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_custodyReconciliation() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_orgAccountingMatchesIndependentGhost() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_queueStructureConsistent() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_unapprovedCommitmentRemainsNone() (runs: 256, calls: 16384, reverts: 0)
[PASS] invariant_zeroUnexpectedFailures() (runs: 256, calls: 16384, reverts: 0)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 33.69s (99.25s CPU time)

Ran 11 test suites in 33.70s (45.18s CPU time): 195 tests passed, 0 failed, 0 skipped (195 total tests)
```

## 7. Elevated Fuzz Regression Log (`evidence/m1/m107-elevated-fuzz-regression.txt`)

```text
No files changed, compilation skipped

Ran 7 tests for test/unit/PactOriginProbe.t.sol:PactOriginProbeTest
[PASS] testAuthorizedRequest() (gas: 30587)
[PASS] testFuzzPositiveAmount(uint256) (runs: 10002, μ: 30734, ~: 30734)
[PASS] testRejectInvalidOperator() (gas: 33106)
[PASS] testRejectUnauthorizedOperator() (gas: 142986)
[PASS] testRejectZeroAmount() (gas: 8596)
[PASS] testRequestIdDerivation() (gas: 30116)
[PASS] testUniqueRequestIds() (gas: 33830)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 716.73ms (715.55ms CPU time)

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
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 536.07ms (535.60ms CPU time)

Ran 2 tests for test/unit/PactTreasuryGasProfile.t.sol:PactTreasuryGasProfileTest
[PASS] testGasProfile_Reconsideration25AffordableAndSkippedAndMixed() (gas: 13232140)
[PASS] testGasProfile_RemoteApprovalSettlementAndCancellation() (gas: 1572312)
Suite result: ok. 2 passed; 0 failed; 0 skipped; finished in 13.10ms (11.97ms CPU time)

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
Suite result: ok. 13 passed; 0 failed; 0 skipped; finished in 1.76s (1.76s CPU time)

Ran 9 tests for test/unit/PactOrganizationRegistry.t.sol:PactOrganizationRegistryTest
[PASS] testCannotRevokePrimaryAdminWithoutTransfer() (gas: 143595)
[PASS] testConfigureSupportedOriginsAndRejectArbitrum() (gas: 220718)
[PASS] testCreateOrganizationAndInitialAdmin() (gas: 130764)
[PASS] testCrossOrganizationIsolation() (gas: 235971)
[PASS] testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation(address,address) (runs: 10002, μ: 235415, ~: 235789)
[PASS] testGrantAndRevokeRoles() (gas: 141811)
[PASS] testInactiveOrganizationDisablesRolesAndOrigins() (gas: 186765)
[PASS] testRejectInvalidOrganizationCreation() (gas: 11246)
[PASS] testTransferOrgAdminSelfTransferIsSafelyIdempotent() (gas: 161891)
Suite result: ok. 9 passed; 0 failed; 0 skipped; finished in 2.71s (2.70s CPU time)

Ran 17 tests for test/unit/PactTreasuryCustody.t.sol:PactTreasuryCustodyTest
[PASS] testAcceptConfiguredBaseSepoliaUsdcAddress() (gas: 3820450)
[PASS] testConstructorRejectsZeroAddresses() (gas: 185109)
[PASS] testDepositAndAuthoritativeAccounting() (gas: 209974)
[PASS] testFuzzMultiOrgAccountingIsolation(uint96,uint96,uint96) (runs: 10002, μ: 226531, ~: 237052)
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
Suite result: ok. 17 passed; 0 failed; 0 skipped; finished in 6.25s (6.25s CPU time)

Ran 14 tests for test/unit/PactTreasuryReservations.t.sol:PactTreasuryReservationsTest
[PASS] testCompetingApprovalsReverseOrderRemainsSolvent() (gas: 718996)
[PASS] testCrossOrganizationReservationIsolation() (gas: 1136637)
[PASS] testFuzzCompetingApprovalsPreserveSolvency(uint64,uint64,uint64) (runs: 10002, μ: 716422, ~: 745511)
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
Suite result: ok. 14 passed; 0 failed; 0 skipped; finished in 7.44s (7.44s CPU time)

Ran 25 tests for test/unit/PactTreasurySettlement.t.sol:PactTreasurySettlementTest
[PASS] testAcceptDifferentAuthorizedSettlementOrigin() (gas: 661263)
[PASS] testCrossOrganizationSettlementIsolation() (gas: 1105304)
[PASS] testCustodyDeficitBlocksFinancialOutflows() (gas: 567891)
[PASS] testFuzzDynamicSettlement(uint96,uint96,uint96,uint256) (runs: 10002, μ: 556741, ~: 559928)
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
Suite result: ok. 25 passed; 0 failed; 0 skipped; finished in 13.15s (13.17s CPU time)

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
[PASS] testFuzzDynamicFinancialJourney(uint64,uint64,uint64,uint64,uint8,bytes32) (runs: 10002, μ: 1046497, ~: 1046484)
[PASS] testFuzzRandomizedQueueFunding(bytes32,uint8,uint8,uint64) (runs: 10002, μ: 2039809, ~: 1770118)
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
Suite result: ok. 78 passed; 0 failed; 0 skipped; finished in 53.59s (53.67s CPU time)

Ran 9 test suites in 53.60s (86.16s CPU time): 182 tests passed, 0 failed, 0 skipped (182 total tests)
```

## 8. Contract Sizes (`evidence/m1/m107-contract-sizes.txt`)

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
```

## 9. Artifact & Source SHA256 Checksums (`evidence/m1/m107-checksums.txt`)

```text
ec0905d4c507576158e15d07d92504b31ac33a69fab9c840140adfd4edeb1e07  contracts/src/core/PactTreasury.sol
1fddb7bd9ef308542c8200a8f15a4a15a97eddad2308583132b4ce2a777f0134  contracts/src/core/PactOrganizationRegistry.sol
fd6cf8f82fdb9dcd3a9415f578e4d7ffebe38d38279180774c687d5b685bb548  contracts/src/interfaces/IERC20Minimal.sol
767235c7d1e3a9bd556f30089cc08aab3b52d3a422bb837d43b413a17671d4ec  contracts/src/interfaces/IPactOrganizationRegistry.sol
5a3a53ba4fa912f5e3d0d2cfcc8a8c30be6bcc2bc0875191a70d43f119c0d997  contracts/src/interfaces/IReactiveOmni.sol
c61fda1c35fb5d526cba94be0b653197635edd922bfd6098c3b0d459220a253e  contracts/src/security/PactServiceSecurity.sol
93a95cf5197a16d74393980d191b217f8464bf4a5a04a367469bc7df80661262  contracts/test/fixtures/TestUSDCFixture.sol
23af9aacb1e5f6e7e324655b0377ff26efeefa95e22aefeac3c6fc56178d306a  contracts/test/unit/PactTreasuryGasProfile.t.sol
be8e814006aa9b6730777aee96322f012db786b9cee6bfcb7a467cdf1326a1c4  evidence/m1/m107-final-audit.md
2bcafbf7dbff6d60f7898e52bf608afb41bc169d7543e4230290516195cba6e9  evidence/m1/m107-gas-report.txt
1b5be19471bcc3d723716fab360b987b9b69ddafe7d01ec6342425945319671e  evidence/m1/m107-final-regression.txt
0580989ca3e72dec79556221d0b4f043cda453ec909a1e84967f3242f5451790  evidence/m1/m107-invariant-seeds.txt
0d953def8f5fe06ee87d58a4dd2dca3edb5409845253bfaa39b8d20b11571366  evidence/m1/m107-elevated-fuzz-regression.txt
5365172d1b08dc832efb6b533f90d5bc00037013e9f02e002b879307812682c5  evidence/m1/m107-contract-sizes.txt
73ac8cbf17c60e7aacbb62a990d310eee0e6e65087c93e64556cc7db100764ee  docs/FINANCIAL_ARCHITECTURE.md
a456b06f64061b7db3db4de22982882e37cf861b8a0c9e7811f01c4c71220c55  docs/CURRENT_STATUS.md
f1956936dd46e2f742e3d0cc6b112942478a1f7df5d8a6a3275c9663f7827bd6  docs/PROGRESS.md
```

## 10. Documentation Reconciliation Diff (`git diff docs/`)

```diff
diff --git a/docs/CURRENT_STATUS.md b/docs/CURRENT_STATUS.md
index 4dc362e..22991af 100644
--- a/docs/CURRENT_STATUS.md
+++ b/docs/CURRENT_STATUS.md
@@ -132,13 +132,14 @@ The initial Python working-directory error was
 resolved by executing from the repository root.
 Permanent test portability remains outstanding.
 
-## 10. Latest Completed M1.06 Regression & Invariant Verification
-
-- Combined Foundry regression: **193/193 passed** across 10 suites (180 existing tests + 7 stateful invariants + 6 deterministic adversarial/recovery/coverage tests; 0 failed, 0 skipped, exit code 0).
-- Elevated fuzz baseline (`--fuzz-runs 10001`): **180/180 passed** across 8 non-invariant suites (`10,002` runs reported per fuzz test, 0 failed, 0 skipped).
-- Stateful invariant verification (`fail-on-revert = true`, `runs = 256`, `depth = 64`): **7/7 invariants passed** across 3 distinct seeds (`0x1111`, `0x2222`, `0x3333`) with `16,384` calls per invariant per seed (`344,064` total invariant calls, `0` unexpected reverts).
-- Evidence: `evidence/m1/m106-final-closeout-regression.txt`, `evidence/m1/m106-v3-elevated-fuzz-regression.txt`, `evidence/m1/m106-v3-invariant-seeds.txt`, `evidence/m1/m106-v3-deterministic-coverage.txt`, `evidence/m1/m106-v3-contract-sizes.txt`, `evidence/m1/M106_INDEPENDENT_REVIEW_PACKAGE_V3.md`, `evidence/m1/m106-owner-approval.txt`.
-- Production `PactTreasury` size unchanged: `18,692` B runtime (`5,884` B margin), `19,517` B initcode.
-- M1.06 approved at 98/100; M1.07 final financial engine audit is authorized and in progress; M2 remains blocked.
+## 10. Latest Completed M1.06 & M1.07 Verification Status
+
+- Approved M1.06 baseline (`1eb42148da096222f124c8fca36488fcfc02dc37`, 98/100): 193/193 passed across 10 suites, 3-seed invariants passed, production contracts unchanged from `c44adacb`.
+- M1.07 Combined Foundry regression (`evidence/m1/m107-final-regression.txt`): **195/195 passed** across 11 suites (180 existing tests + 7 stateful invariants + 6 deterministic adversarial/recovery/coverage tests + 2 scenario gas profile tests; 0 failed, 0 skipped, exit code 0).
+- M1.07 Elevated fuzz regression (`--fuzz-runs 10001 --no-match-path "test/invariant/*"`, `evidence/m1/m107-elevated-fuzz-regression.txt`): **182/182 passed** across 9 non-invariant suites (`10,002` runs reported per fuzz test, 0 failed, 0 skipped).
+- M1.07 Stateful invariant verification (`fail-on-revert = true`, `runs = 256`, `depth = 64`, `evidence/m1/m107-invariant-seeds.txt`): **7/7 invariants passed** across 3 distinct seeds (`0x1111`, `0x2222`, `0x3333`) with `16,384` calls per invariant per seed (`344,064` total invariant calls, `0` unexpected reverts).
+- Production `PactTreasury` size unchanged (`evidence/m1/m107-contract-sizes.txt`): `18,692` B runtime (`5,884` B margin), `19,517` B initcode; `PactOrganizationRegistry`: `5,327` B runtime (`19,249` B margin), `5,355` B initcode.
+- M1.07 audit deliverables: `evidence/m1/m107-final-audit.md`, `contracts/test/unit/PactTreasuryGasProfile.t.sol`, `evidence/m1/m107-gas-report.txt`, `evidence/m1/m107-checksums.txt`, `evidence/m1/M107_INDEPENDENT_REVIEW_PACKAGE.md`.
+- M1.07 local audit execution is complete and pending independent acceptance review; M2 remains blocked until M1.07 owner approval.
 
 END OF CURRENT STATUS
diff --git a/docs/FINANCIAL_ARCHITECTURE.md b/docs/FINANCIAL_ARCHITECTURE.md
index 2fa7682..8350421 100644
--- a/docs/FINANCIAL_ARCHITECTURE.md
+++ b/docs/FINANCIAL_ARCHITECTURE.md
@@ -1,9 +1,9 @@
 # Pact — Financial Contract Architecture (M1.01)
 
-Version: 1.5 (M1.05 Cancellation and Reconsideration)
+Version: 1.6 (M1.07 Final Financial Engine Audit Reconciliation)
 Date: 2026-11-30
-Milestone: M1.01 — Financial Contract Architecture (Entry Conditions Resolved)  
-Status: M1.06 approved at 98/100 (193/193 Foundry tests across 10 suites); M1.07 final financial engine audit in progress
+Milestone: M1.01–M1.07 — Financial Contract Architecture & Audit
+Status: M1.06 approved at 98/100; M1.07 final financial engine audit executed locally (pending M1.07 acceptance review)
 Network Scope: Base Sepolia (`84532`), Ethereum Sepolia (`11155111`), Unichain Sepolia (`1301`), Reactive Lasna (`5318007`)
 
 ---
@@ -234,7 +234,7 @@ Pact maintains two synchronized accounting tiers in `PactTreasury`:
    - Cannot touch, shadow, or overwrite any existing `orgId`.
 2. **Strict Role Scoping:** Every role (`ORG_ADMIN`, `TREASURY_MANAGER`, `GOVERNANCE_EXECUTOR`, `MILESTONE_VERIFIER`) is stored under `hasRole[orgId][account][role]`.
    - `ORG_ADMIN` of `orgA` has zero privileges on `orgB`.
-   - `TREASURY_MANAGER` of `orgA` can only deposit/withdraw unreserved funds of `orgA`.
+   - `TREASURY_MANAGER` of `orgA` can only withdraw unreserved funds of `orgA` (`deposit(orgId, amount)` is permissionless for any active `orgId` with exact `balanceAfter - balanceBefore == amount` verification).
 3. **Judge Testing Isolation (`FR-019`):** Judges onboard their own `orgId`, deposit their own testnet USDC, and execute the full financial lifecycle (`AT-001`–`AT-007`) with zero access to any other organization's funds or administrative roles.
 
 ---
@@ -432,28 +432,28 @@ Autonomous Reactive reconsideration is not yet verified.
 | `FR-002` | Treasury funding | `PactTreasury.deposit(orgId, amount)` with `balanceBefore/After` | Implemented and locally tested (M1.02) |
 | `FR-003` | Treasury accounting | `getOrgAccounting(orgId)` + `globalBalance`/`globalReserved` | Implemented and locally tested (M1.02) |
 | `FR-004`, `FR-018` | AI evaluation & alt provider | Read-only off-chain AI boundary + schema validation | Boundary defined (M3 pending) |
-| `FR-005`, `FR-006` | Multi-chain governance | `PactGovernanceOrigin` + `orgOrigins` allowlist (`84532`,`11155111`,`1301`) | Architected (M1/M2 pending) |
-| `FR-007`, `FR-008` | Atomic reservations & overcommitment | `available >= amount` -> `FUNDED`, else `APPROVED_UNFUNDED` (`0` reserved) | Implemented and locally tested (M1.03) |
+| `FR-005`, `FR-006` | Multi-chain governance | `PactGovernanceOrigin` + `orgOrigins` allowlist (`84532`,`11155111`,`1301`) | Local Base origin & treasury checks verified (M1.03–M1.06); remote M2 origin contracts pending |
+| `FR-007`, `FR-008` | Atomic reservations & overcommitment | `available >= amount` -> `FUNDED`, else `APPROVED_UNFUNDED` (`0` reserved) | Implemented and locally verified (M1.03, M1.06 invariants) |
 | `FR-009`, `FR-014` | Reactive coordination & offline | `PactReactiveCoordinator` (`requestCallbackV_1_0`) -> `PactDestinationReceiver` | Boundary defined (M2 pending) |
-| `FR-010`, `FR-011` | Milestone & partial settlement | `settleMilestone` reduces `balance` & `reserved` by `amount` | Implemented and locally tested (M1.04) |
-| `FR-012` | Cancellation | Local and remote cancellation release only unpaid reservations | Implemented and locally tested (M1.05); live integration pending |
-| `FR-013` | Replay protection | `executionId`/`payloadHash` + `milestones[...].settled` + `commitments` | Treasury replay protection locally tested; M2 gateway verification pending |
-| `FR-015`, `FR-017` | Monitoring & bounded recovery | Lifecycle events + bounded `executionId` retry (`PACT-001`/`002`/`010` safe) | Boundary defined (M2/M4 pending) |
-| `FR-016` | Autonomous reconsideration | Persistent ordered linked-list + cursor + sequence boundaries + liquidity versions + bounded scan | Bounded reconsideration implemented and locally tested (M1.05); autonomous execution pending M2 |
-| `FR-019` | Repeatable judge testing | Permissionless isolated `createOrganization` | Local onboarding tested; end-to-end judge testing pending |
+| `FR-010`, `FR-011` | Milestone & partial settlement | `settleMilestone` / `settleRemoteMilestone` reduce `balance` & `reserved` by `amount` | Implemented and locally verified (M1.04, M1.06 invariants) |
+| `FR-012` | Cancellation | `cancelCommitment` / `cancelRemoteCommitment` release only unpaid reservations | Implemented and locally verified (M1.05, M1.06 invariants); live integration pending |
+| `FR-013` | Replay protection | `executionId`/`payloadHash` + `milestones[...].settled` + `commitments` + tombstones | Treasury replay protection locally verified (M1.03–M1.06); M2 gateway verification pending |
+| `FR-015`, `FR-017` | Monitoring & bounded recovery | Lifecycle events + bounded `executionId` retry (`PACT-001`/`002`/`010` safe) | Treasury events implemented; M2/M4 monitoring & recovery pending |
+| `FR-016` | Autonomous reconsideration | Persistent ordered linked-list + cursor + sequence boundaries + liquidity versions + `MAX_RECONSIDER_SCAN = 25` | Bounded reconsideration implemented and locally verified (M1.05–M1.06); autonomous execution pending M2 |
+| `FR-019` | Repeatable judge testing | Permissionless isolated `createOrganization` | Local onboarding & isolation verified (M1.02–M1.06); end-to-end judge testing pending |
 | `FR-020` | Public responsive app | Read-only view functions + traditional wallet flows | Boundary defined (M4 pending) |
-| `SEC-001`–`SEC-002` | Custody & atomic solvency | `globalReserved <= globalBalance <= usdc.balanceOf(this)`; unsolicited ignored | `SEC-001` (M1.02), `SEC-002` (M1.03+) |
-| `SEC-003`–`SEC-007` | Auth, isolation, origin, proxy, Reactive | `PactOrganizationRegistry` + `PactCallbackSecurity` | `SEC-004` (M1.02), others (M1.03+/M2) |
-| `SEC-008`–`SEC-011` | Replay, conflict, cap, cancel guard | Canonical `executionId`/`payloadHash`, `amount <= remaining`, terminal checks | Settlement and cancellation protection locally tested; M2 authentication pending |
-| `SEC-012`–`SEC-015` | Withdraw cap, CEI, SafeERC20, recovery | `withdrawAvailable <= available`, `nonReentrant`, `maxScan` & bounded retry | `SEC-012`–`014` (M1.02), `SEC-015` (M2) |
+| `SEC-001`–`SEC-002` | Custody & atomic solvency | `globalReserved <= globalBalance <= usdc.balanceOf(this)`; unsolicited ignored; `_requireSolventCustody` | Locally verified (M1.02–M1.06); live USDC custody pending M2 |
+| `SEC-003`–`SEC-007` | Auth, isolation, origin, proxy, Reactive | `PactOrganizationRegistry` + `PactCallbackSecurity` | Treasury auth/isolation/origin checks locally verified (M1.02–M1.06); M2 proxy/Reactive identity pending |
+| `SEC-008`–`SEC-011` | Replay, conflict, cap, cancel guard | Canonical IDs, `amount <= remaining`, terminal & tombstone checks | Locally verified (M1.03–M1.06); M2 gateway binding pending |
+| `SEC-012`–`SEC-015` | Withdraw cap, CEI, SafeERC20, recovery | `withdrawAvailable <= available`, `nonReentrant`, `_transferExact`, `MAX_RECONSIDER_SCAN = 25` | `SEC-012`–`014` locally verified (M1.02–M1.06); `SEC-015` M2 retry pending |
 | `SEC-016`–`SEC-020` | AI, keys, RPC, gas isolation, receipts | Read-only AI, no keys, `PactServiceSecurity` separate from `PactTreasury` | Boundary defined (M2/M3/M5) |
-| `INV-001`–`INV-010` | All 10 financial invariants | Single-lock `PactTreasury` state machine + integer 6-decimal USDC | Architected; **Foundry invariant suite required in M1.06** |
+| `INV-001`–`INV-010` | All 10 financial invariants | Single-lock `PactTreasury` state machine + integer 6-decimal USDC | **Locally verified** via Foundry stateful invariant suite (M1.06, `344,064` calls, `0` reverts) |
 
 ---
 
 ## 11. Next Milestone Gate
 
-M1.02 implements `PactOrganizationRegistry`, USDC custody, permission isolation, and aggregate/per-org accounting. M1.03 reservations are implemented locally. M1.04 settlement is implemented locally. M1.05 is implemented and locally tested. M1.06 requires M1.05 final approval. M2 requires M1.07 approval.
+M1.01–M1.06 are completed and approved locally (`M1.06` approved at `98/100`). **M1.07 (Final Financial Engine Audit)** is in progress; **M2 (Multi-chain Reactive Integration)** remains blocked until M1.07 approval.
 
 
 
@@ -471,9 +471,7 @@ Implemented locally:
 
 Pending:
 
-- M1.05: Final documentation review and owner approval.
-- M1.06: Complete stateful financial invariant testing.
-- M1.07: Final financial engine review.
+- M1.07: Final financial engine audit acceptance.
 - M2: Authenticated application callbacks and genuine USDC execution.
 
 ### Deployment restrictions
@@ -508,10 +506,11 @@ entry points, event signatures and M2 recovery boundaries.
 
 ### Verification status
 
-Historical M1.04 final regression: 102/102 Foundry tests passed.
+- Historical M1.04 final regression: `102/102` Foundry tests passed.
+- Approved M1.05 final regression: `180/180` Foundry tests passed (`8` suites).
+- Approved M1.06 closeout regression: `193/193` Foundry tests passed (`10` suites), `180/180` elevated `10,001`-run fuzz tests, `344,064` multi-seed stateful invariant calls (`0` reverts).
+- M1.07 scenario gas profiling & manual security audit executed locally.
 
-M1.05 regression before source comment corrections: 180/180 Foundry tests passed, with zero failures or skips. Final source-bound regression pending.
-
-No genuine application USDC settlement is claimed.
+No genuine application USDC settlement or live Reactive execution is claimed.
 
 END OF FINANCIAL CONTRACT ARCHITECTURE
diff --git a/docs/PROGRESS.md b/docs/PROGRESS.md
index 16c6286..538b0e1 100644
--- a/docs/PROGRESS.md
+++ b/docs/PROGRESS.md
@@ -410,4 +410,19 @@ Date: 2026-11-30
 - Owner approval recorded in `evidence/m1/m106-owner-approval.txt` (98/100; M1.07 authorized).
 - Status: M1.06 approved and closed out; M1.07 (Final financial engine audit) authorized and in progress.
 
+## M1.07 - Final Financial Engine Audit
+
+- Executed final M1.07 financial engine audit across `PactTreasury.sol`, `PactOrganizationRegistry.sol`, `IPactOrganizationRegistry.sol`, `SafeERC20Minimal.sol`, and `TestUSDCFixture.sol` with zero material changes to production contracts from approved M1.06 commit `1eb42148da096222f124c8fca36488fcfc02dc37` (and `c44adacb`).
+- Reconciled requirement IDs (`FR-016` = Autonomous reconsideration; MIT licensing = `SUB-002`) and produced full requirement-to-source and requirement-to-test traceability matrix (`FR-001`–`FR-020`, `SEC-001`–`SEC-020`, `INV-001`–`INV-010`, `AT-001`–`AT-024`) in `evidence/m1/m107-final-audit.md`.
+- Added `contracts/test/unit/PactTreasuryGasProfile.t.sol` (`2` scenario gas profiling tests) and recorded scenario-specific gas measurements and `--gas-report` output in `evidence/m1/m107-gas-report.txt`.
+- Extracted exact `PactTreasury` 4-byte selectors, event `topic0` hashes, custom errors, and M2 integration contract specification in `evidence/m1/m107-final-audit.md`.
+- Completed adversarial manual security audit across 25 security areas (`0` critical/high defects; `2` informational observations `M107-OBS-01`, `M107-OBS-02`).
+- Reconciled `docs/FINANCIAL_ARCHITECTURE.md` (v1.6), `docs/CURRENT_STATUS.md`, and `docs/PROGRESS.md`.
+- Verified final Foundry regression (`evidence/m1/m107-final-regression.txt`): **195/195 passed** across 11 suites (`0` failed, `0` skipped).
+- Verified elevated fuzz regression (`evidence/m1/m107-elevated-fuzz-regression.txt`): **182/182 passed** across 9 non-invariant suites (`10,002` runs per fuzz test).
+- Verified 3-seed stateful invariants (`evidence/m1/m107-invariant-seeds.txt`): **7/7 invariants passed** across `0x1111`, `0x2222`, `0x3333` (`344,064` total calls, `0` unexpected reverts).
+- Verified contract sizes (`evidence/m1/m107-contract-sizes.txt`): `PactTreasury` `18,692` B runtime (`5,884` B margin), `19,517` B initcode.
+- Consolidated review package: `evidence/m1/M107_INDEPENDENT_REVIEW_PACKAGE.md`.
+- Status: M1.07 local execution complete; pending independent acceptance review (M2 remains blocked).
+
 END OF PROGRESS RECORD
```

## 11. Remaining Limitations & Open Obligations

1. **M2 Cross-Chain Integration (Out of M1 Scope):** Genuine Reactive Network Lasna / Base Sepolia cross-chain callbacks, M2 gateway/coordinator deployment, and real testnet `CALLBACK_GAS_LIMIT` tuning remain open for Milestone 2.
2. **External Security Audit:** Internal manual adversarial audit is complete (`0` critical/high defects); independent external audit / mainnet launch authorization remains outside M1.
3. **M0 Open Governance Obligations:** M0.15 research, official competition cutoff verification, and Python test portability (`tests/unit/` execution from arbitrary cwd) remain open and visible per `docs/CURRENT_STATUS.md`.
