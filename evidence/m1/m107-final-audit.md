# Pact — M1.07 Final Financial Engine Audit Report (V2)

Date: 2026-11-30  
Milestone: M1.07 — Final Financial Engine Audit  
Base Checkpoint: `1eb42148da096222f124c8fca36488fcfc02dc37` (`main` == `origin/main`)  
Production Contract Baseline: `c44adacb01e7d4920c469c01b96f6a3d8043436e` (unchanged)  
Toolchain: `forge 0.3.0 (5a8bd89 2024-12-20T08:46:21.555250780Z)`, `solc 0.8.29` (`evm_version = "cancun"`, `optimizer_runs = 200`), `Python 3.12.3`  
Production Contracts Audited:
- `contracts/src/core/PactOrganizationRegistry.sol` (250 lines, SHA256 `1fddb7bd9ef308542c8200a8f15a4a15a97eddad2308583132b4ce2a777f0134`, `5,327` B runtime)
- `contracts/src/core/PactTreasury.sol` (1,668 lines, SHA256 `ec0905d4c507576158e15d07d92504b31ac33a69fab9c840140adfd4edeb1e07`, `18,692` B runtime)
- `contracts/src/interfaces/IERC20Minimal.sol`, `contracts/src/interfaces/IPactOrganizationRegistry.sol`, `contracts/test/fixtures/TestUSDCFixture.sol`

---

## 0. M107-F01 — Package Integrity & Independent Acceptance Record
- **Original V1 Package (Preserved):** `evidence/m1/M107_INDEPENDENT_REVIEW_PACKAGE.md` (`132,816` bytes, SHA256 `7bba94e2fa57cba9654843da6eae77d15775a546161290f2b9cea2b800169755`).
- **V2 Package (Preserved):** `evidence/m1/M107_INDEPENDENT_REVIEW_PACKAGE_V2.md` (`295,068` bytes, SHA256 `1de205a171fee2045bab53079e09a447cb8c7bade697172106745dec6a50efb7`).
- **Resolved Integrity Discrepancy:** Independent checksum verification established that both prior attachment size/hash discrepancies resulted from CRLF line-ending conversion during copy/paste. After CRLF-to-LF normalization, both V1 (`132,816` B / `7bba94e2...`) and V2 (`295,068` B / `1de205a171fee2045bab53079e09a447cb8c7bade697172106745dec6a50efb7`) match their original reported checksums byte-for-byte.
- **Independent Assessment:** **96/100** (passed minimum acceptance threshold `>= 95/100`; closeout documentation corrections applied).

---

## 1. M107-P02 — Requirement Identifier Reconciliation
- **`FR-016` Reconciliation:** Authoritative `docs/FUNCTIONAL_REQUIREMENTS.md` (lines 75–81, 197) defines **`FR-016 [P0]: Autonomous reconsideration`** (`docs/CURRENT_STATUS.md:94`, `docs/PROGRESS.md:59`). Open-source MIT licensing is **`SUB-002`** (`docs/MILESTONE_EXECUTION.md:201`, `PACT_MASTER_PLAN.md:245`, `docs/PROGRESS.md:60`). No requirement was redefined.
- **M0 Probe Exclusion:** The 37 M0 integration probe tests (`PactOriginProbeTest`: 7, `PactReactiveProbeTest`: 17, `PactDestinationProbeTest`: 13) verify only M0 probe mechanics and are **not** counted as proof of M1 financial correctness.

---

## 2. M107-P01 / M107-F04 — Individual Requirement Traceability

### 2.1 Functional Requirements (`FR-001`–`FR-020`)
| ID | Authoritative Requirement | Milestone | Production Source & Function(s) | Exact Test File & Function(s) | Evidence | Status | Remaining Limitation / Dependency |
|---|---|---|---|---|---|---|---|
| `FR-001` | Organization and permissions | M1.02 | `PactOrganizationRegistry`: `createOrganization`, `grantRole`, `revokeRole`, `transferOrgAdmin`, `setOrganizationActive` | `PactOrganizationRegistry.t.sol`: `testCreateOrganizationAndInitialAdmin`, `testGrantAndRevokeRoles`, `testCannotRevokePrimaryAdminWithoutTransfer`, `testTransferOrgAdminSelfTransferIsSafelyIdempotent`, `testCrossOrganizationIsolation`, `testInactiveOrganizationDisablesRolesAndOrigins` | `m107-final-regression.txt` | **Locally verified** | Live Base Sepolia deployment pending M2 |
| `FR-002` | Treasury funding (Base Sepolia USDC) | M1.02 | `PactTreasury`: `deposit(bytes32,uint256)` | `PactTreasuryCustody.t.sol`: `testDepositAndAuthoritativeAccounting`, `testRejectInvalidDeposits`, `testAcceptConfiguredBaseSepoliaUsdcAddress` | `m107-final-regression.txt` | **Locally verified** | Uses `TestUSDCFixture`; live Base Sepolia USDC pending M2 |
| `FR-003` | Treasury accounting | M1.02 | `PactTreasury`: `getOrgAccounting`, `availableFunds`, `globalBalance`, `globalReserved`, `actualUsdcCustody`, `unallocatedUsdcCustody` | `PactTreasuryCustody.t.sol`: `testFuzzMultiOrgAccountingIsolation`; `PactTreasury.invariant.t.sol`: `invariant_orgAccountingMatchesIndependentGhost`, `invariant_aggregateAccountingEqualsSumOfOrgs` | `m107-invariant-seeds.txt` | **Locally verified** | Live on-chain verification pending M2 |
| `FR-004` | AI evaluation | M3 | Off-chain Ollama (`apps/agent/`) | Out of M1 scope | N/A | **Not applicable to M1** | M3 scope |
| `FR-005` | Governance authorization | M1.03–M1.05 | `PactTreasury`: `approveCommitment`, `cancelCommitment`, `settleMilestone`, `PactOrganizationRegistry.configureOrigin` | `PactTreasuryReservations.t.sol`: `testLocalCallerCannotImpersonateRemoteOrigin`, `testRejectCrossOrganizationExecutor`, `testRejectLocalOriginImpersonation`; `PactTreasury.invariant.t.sol`: `testDeterministic_PermissionAndOrgRecoveryJourneys` | `m107-final-regression.txt` | **Locally verified** | Live `PactGovernanceOrigin` contracts pending M2 |
| `FR-006` | Multi-chain governance (`84532`, `11155111`, `1301`) | M1/M2 | `PactOrganizationRegistry.configureOrigin`; `PactTreasury`: `approveCommitment`, `settleRemoteMilestone`, `cancelRemoteCommitment` | `PactOrganizationRegistry.t.sol`: `testConfigureSupportedOriginsAndRejectArbitrum`; `PactTreasuryReservations.t.sol`: `testRejectUnsupportedApprovalChain`; `PactTreasurySettlement.t.sol`: `testRejectUnsupportedSettlementSourceChain` | `m107-final-regression.txt` | **Partially verified** | Treasury multi-chain validation verified locally; live origin contracts & Reactive delivery pending M2 |
| `FR-007` | Atomic reservations | M1.03 | `PactTreasury.approveCommitment` | `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario`, `testFuzzCompetingApprovalsPreserveSolvency` | `m107-final-regression.txt` | **Locally verified** | Live USDC execution pending M2 |
| `FR-008` | Overcommitment prevention | M1.03 | `PactTreasury.approveCommitment` (`APPROVED_UNFUNDED` branch) | `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario`, `testCompetingApprovalsReverseOrderRemainsSolvent`; `PactTreasury.invariant.t.sol`: `invariant_commitmentsConservationAndStatus` | `m107-invariant-seeds.txt` | **Locally verified** | Live execution pending M2 |
| `FR-009` | Reactive coordination | M2 | `PactReactiveCoordinator` (not yet implemented) | M0 probes excluded from financial proof | N/A | **Pending implementation** | M2 scope |
| `FR-010` | Milestone settlement | M1.04 | `PactTreasury`: `settleMilestone`, `settleRemoteMilestone`, `_settleMilestone` | `PactTreasurySettlement.t.sol`: `testMandatorySettlementScenario`, `testFuzzDynamicSettlement`, `testAcceptDifferentAuthorizedSettlementOrigin` | `m107-final-regression.txt` | **Locally verified** | Live USDC settlement & M2 gateway provenance pending M2 |
| `FR-011` | Partial payments | M1.04 | `PactTreasury._settleMilestone` | `PactTreasurySettlement.t.sol`: `testMultipleDynamicMilestones`, `testMandatorySettlementScenario` | `m107-final-regression.txt` | **Locally verified** | Live USDC settlement pending M2 |
| `FR-012` | Cancellation | M1.05 | `PactTreasury`: `cancelCommitment`, `cancelRemoteCommitment`, `_cancelCommitment` | `PactTreasuryCancellation.t.sol`: `testCancelFullyFundedCommitment`, `testCancelPartiallyPaidCommitment`, `testCancelUnfundedCommitment`, `testFuzzDynamicCancellation` | `m107-final-regression.txt` | **Locally verified** | Live Reactive cancellation pending M2 |
| `FR-013` | Replay protection | M1.03–M1.05 | `PactTreasury`: `approveCommitment`, `_settleMilestone`, `_cancelCommitment` | `PactTreasuryReservations.t.sol`: `testRejectConflictingApprovalAndInvalidIds`; `PactTreasurySettlement.t.sol`: `testGatewayAndLocalReplayProtection`; `PactTreasuryCancellation.t.sol`: `testDuplicateCancellationIsIdempotent` | `m107-final-regression.txt` | **Partially verified** | Treasury-level replay/conflict verified; M2 `executionId`/`payloadHash` gateway replay pending M2 |
| `FR-014` | Offline execution | M2 | `PactReactiveCoordinator` + `PactDestinationReceiver` (not yet implemented) | Out of M1 scope | N/A | **Pending implementation** | M2 scope |
| `FR-015` | Execution monitoring | M2/M4 | `PactTreasury` events + M2/M4 indexers | `PactTreasuryCancellation.t.sol`: `testEventDepositLiquidity`, `testEventNoLiquidityWithoutQueue`, `testEventCancellationLiquidity`, `testEventReconsiderationFunding`, `testEventZeroFundedContinuation`, `testEventCompletedPassNoContinuation` | `m107-final-regression.txt` | **Partially verified** | Treasury events verified locally; M2/M4 monitoring pending |
| `FR-016` | Autonomous reconsideration | M1.05 / M2 | `PactTreasury`: `reconsiderCommitments`, `reconsiderRemoteCommitments`, `_reconsiderCommitments` | `PactTreasuryCancellation.t.sol`: `testReconsiderSignatureJourney`, `testReconsiderZeroFundedContinuation`; `PactTreasury.invariant.t.sol`: `testDeterministic_ActivePassQueueMutations`, `testDeterministic_ZeroFunded26ItemContinuation` | `m107-final-regression.txt` | **Partially verified** | Bounded queue & treasury logic verified locally; autonomous Reactive triggering pending M2 |
| `FR-017` | Failure recovery | M2 | `PactTreasury` fail-closed reverts + M2 bounded callback retry | `PactTreasury.invariant.t.sol`: `testDeterministic_FailedSettlementAndRecovery`, `testDeterministic_PermissionAndOrgRecoveryJourneys` | `m107-final-regression.txt` | **Partially verified** | Local token/permission recovery verified; M2 callback retry pending M2 |
| `FR-018` | Alternative AI provider | M3 | Off-chain AI settings | Out of M1 scope | N/A | **Not applicable to M1** | M3 scope |
| `FR-019` | Repeatable judge testing | M1.02–M1.06 | `PactOrganizationRegistry.createOrganization` + isolated `orgId` | `PactOrganizationRegistry.t.sol`: `testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation`; `PactTreasuryCancellation.t.sol`: `testRepeatedIndependentFinancialJourneys` | `m107-final-regression.txt` | **Locally verified** | Public UI & live judge walkthrough pending M4–M6 |
| `FR-020` | Public responsive app | M4 | Frontend (`apps/web/`) | Out of M1 scope | N/A | **Not applicable to M1** | M4 scope |

### 2.2 Security Requirements (`SEC-001`–`SEC-020`)
| ID | Authoritative Requirement | Milestone | Production Source & Function(s) | Exact Test File & Function(s) | Evidence | Status | Remaining Limitation / Dependency |
|---|---|---|---|---|---|---|---|
| `SEC-001` | Authoritative USDC custody | M1.02 | `PactTreasury`: `deposit`, `actualUsdcCustody`, `unallocatedUsdcCustody` | `PactTreasuryCustody.t.sol`: `testUnsolicitedTransferCannotBeSpentByOrganizations`, `testAcceptConfiguredBaseSepoliaUsdcAddress`; `PactTreasury.invariant.t.sol`: `invariant_custodyReconciliation` | `m107-invariant-seeds.txt` | **Locally verified** | Live Base Sepolia USDC custody pending M2 |
| `SEC-002` | Atomic solvency enforcement | M1.03 | `PactTreasury`: `approveCommitment`, `_reconsiderCommitments` | `PactTreasuryReservations.t.sol`: `testFuzzCompetingApprovalsPreserveSolvency`; `PactTreasury.invariant.t.sol`: `invariant_orgAccountingMatchesIndependentGhost` | `m107-invariant-seeds.txt` | **Locally verified** | Live execution pending M2 |
| `SEC-003` | Governance authorization | M1.03–M1.05 | `PactTreasury`: `approveCommitment`, `cancelCommitment`, `settleMilestone` | `PactTreasuryReservations.t.sol`: `testRejectCrossOrganizationExecutor`, `testRejectLocalOriginImpersonation`; `PactTreasurySettlement.t.sol`: `testRejectUnauthorizedSettlement` | `m107-final-regression.txt` | **Locally verified** | Live `PactGovernanceOrigin` pending M2 |
| `SEC-004` | Organization isolation | M1.02–M1.05 | `PactOrganizationRegistry` + `PactTreasury` (`orgId` keying) | `PactOrganizationRegistry.t.sol`: `testCrossOrganizationIsolation`; `PactTreasurySettlement.t.sol`: `testCrossOrganizationSettlementIsolation`; `PactTreasuryCancellation.t.sol`: `testCrossOrganizationCancellationIsolation` | `m107-final-regression.txt` | **Locally verified** | Live multi-org testing pending M2/M5 |
| `SEC-005` | Origin event authentication | M1.03–M1.05 / M2 | `PactOrganizationRegistry.isAuthorizedOrigin` + `PactTreasury` origin checks | `PactTreasuryReservations.t.sol`: `testRejectRevokedOriginApproval`; `PactTreasurySettlement.t.sol`: `testRejectRevokedActualSettlementOrigin` | `m107-final-regression.txt` | **Partially verified** | M2 `LogRecord` emitter auth pending M2 |
| `SEC-006` | Callback proxy authentication | M2 | `PactCallbackSecurity` (M2 `PactDestinationReceiver`) | `PactTreasuryCustody.t.sol`: `testReactiveGatewayOneTimeConfigurationByProtocolAdmin` (treasury gateway binding only) | `m107-final-regression.txt` | **Pending implementation** | M2 `PactDestinationReceiver` scope |
| `SEC-007` | Reactive identity authentication | M2 | `PactCallbackSecurity` (M2 `PactDestinationReceiver`) | `PactTreasuryCustody.t.sol`: `testReactiveGatewayOneTimeConfigurationByProtocolAdmin` | `m107-final-regression.txt` | **Pending implementation** | M2 `PactDestinationReceiver` scope |
| `SEC-008` | Replay protection | M1.03–M1.05 / M2 | `PactTreasury`: `approveCommitment`, `_settleMilestone`, `_cancelCommitment` | `PactTreasurySettlement.t.sol`: `testGatewayAndLocalReplayProtection`; `PactTreasuryCancellation.t.sol`: `testLocalAndRemoteCancellationReplay` | `m107-final-regression.txt` | **Partially verified** | Treasury-level replay verified; M2 `executionId` replay pending M2 |
| `SEC-009` | Conflicting event protection | M1.03–M1.05 | `PactTreasury`: `ConflictingCommitment`, `ConflictingMilestone` | `PactTreasuryReservations.t.sol`: `testRejectConflictingBeneficiary`; `PactTreasurySettlement.t.sol`: `testRejectConflictingMilestoneReplay`; `PactTreasuryCancellation.t.sol`: `testRejectConflictingAmountAfterCancellation` | `m107-final-regression.txt` | **Locally verified** | M2 gateway `payloadHash` conflict protection pending M2 |
| `SEC-010` | Payment amount enforcement | M1.04 | `PactTreasury._settleMilestone` (`ExceedsOutstanding`) | `PactTreasurySettlement.t.sol`: `testRejectNewPaymentAfterCompletion`, `testRejectInvalidSettlementInputs` | `m107-final-regression.txt` | **Locally verified** | Live execution pending M2 |
| `SEC-011` | Cancellation protection | M1.05 | `PactTreasury`: `_settleMilestone`, `approveCommitment` (tombstone) | `PactTreasuryCancellation.t.sol`: `testRejectNewSettlementAfterCancellation`, `testLateFundedApprovalAfterCancellation`, `testLateUnfundedApprovalAfterCancellation` | `m107-final-regression.txt` | **Locally verified** | Live execution pending M2 |
| `SEC-012` | Withdrawal restrictions | M1.02–M1.03 | `PactTreasury.withdrawAvailable` (`available = balance - reserved`) | `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario`; `PactTreasuryCustody.t.sol`: `testWithdrawAvailableAuthorizationAndIsolation` | `m107-final-regression.txt` | **Locally verified** | Live execution pending M2 |
| `SEC-013` | Reentrancy protection | M1.02–M1.04 | `PactTreasury.nonReentrant` + CEI | `PactTreasuryCustody.t.sol`: `testReentrancyBlockedOnDepositAndWithdraw`, `testWithdrawalReentrancyBlocked`; `PactTreasurySettlement.t.sol`: `testSettlementReentrancyBlocked` | `m107-final-regression.txt` | **Locally verified** | Live token behavior pending M2 |
| `SEC-014` | Safe ERC-20 transfers | M1.02–M1.04 | `SafeERC20Minimal` + `deposit` delta + `_transferExact` | `PactTreasuryCustody.t.sol`: `testRejectInvalidDeposits`, `testRejectOutgoingTransferMismatchAndFailedWithdrawal`; `PactTreasury.invariant.t.sol`: `testDeterministic_FailedSettlementAndRecovery` | `m107-final-regression.txt` | **Locally verified** | Live Base Sepolia USDC pending M2 |
| `SEC-015` | Bounded failure recovery | M1.05 / M2 | `PactTreasury.MAX_RECONSIDER_SCAN = 25` + M2 bounded retries | `PactTreasuryCancellation.t.sol`: `testRejectInvalidReconsiderationLimits`, `testReconsiderMoreThanMaximumBatch` | `m107-final-regression.txt` | **Partially verified** | M2 callback retry pending M2 |
| `SEC-016` | AI validation | M3 | Off-chain AI schema/bounds validator | Out of M1 scope | N/A | **Not applicable to M1** | M3 scope |
| `SEC-017` | Credential hygiene | M0–M6 | Environment/secrets discipline (`VR-005`) | Out of Solidity M1 scope | N/A | **Not applicable to M1** | Operational governance |
| `SEC-018` | RPC failure handling | M3/M4 | Off-chain RPC error handling | Out of M1 scope | N/A | **Not applicable to M1** | M3/M4 scope |
| `SEC-019` | Execution funding isolation | M1.02 / M2 | `PactTreasury` has no `receive()`/`fallback()`; `PactServiceSecurity` isolated in M2 | `PactTreasuryCustody.t.sol`: `testTreasuryRejectsNativeEthTransfers` | `m107-final-regression.txt` | **Partially verified** | M2 `PactServiceSecurity` integration pending M2 |
| `SEC-020` | Transaction evidence integrity | M2/M5 | Live testnet verification (`VR-004`) | Out of local M1 scope | N/A | **Pending live verification** | M2/M5 scope |

### 2.3 Financial Invariants (`INV-001`–`INV-010`)
| ID | Authoritative Invariant | Milestone | Production Source & Function(s) | Exact Test File & Function(s) | Evidence | Status | Remaining Limitation / Dependency |
|---|---|---|---|---|---|---|---|
| `INV-001` | `Available = Treasury Balance - Reservations` | M1.02–M1.06 | `PactTreasury`: `availableFunds`, `getOrgAccounting`, `_orgAccounting` | `PactTreasury.invariant.t.sol`: `invariant_orgAccountingMatchesIndependentGhost`; `PactTreasuryCustody.t.sol`: `testDepositAndAuthoritativeAccounting` | `m107-invariant-seeds.txt` | **Locally verified** | Live testnet verification pending M2/M5 |
| `INV-002` | `0 <= Reservations <= Treasury Balance` | M1.02–M1.06 | `PactTreasury`: `approveCommitment`, `_reconsiderCommitments`, `withdrawAvailable` | `PactTreasury.invariant.t.sol`: `invariant_orgAccountingMatchesIndependentGhost`; `PactTreasuryReservations.t.sol`: `testFuzzCompetingApprovalsPreserveSolvency` | `m107-invariant-seeds.txt` | **Locally verified** | Live testnet verification pending M2/M5 |
| `INV-003` | Funded: `Original = Paid + Outstanding + Released`; Unfunded adds 0 reservations | M1.03–M1.06 | `PactTreasury`: `approveCommitment`, `_settleMilestone`, `_cancelCommitment`, `_reconsiderCommitments` | `PactTreasury.invariant.t.sol`: `invariant_commitmentsConservationAndStatus`, `testDeterministic_AllTransitionsAndCoverage` | `m107-invariant-seeds.txt` | **Locally verified** | Live testnet verification pending M2/M5 |
| `INV-004` | Partial settlement reduces balance and reservations by settled amount | M1.04–M1.06 | `PactTreasury._settleMilestone` | `PactTreasurySettlement.t.sol`: `testMandatorySettlementScenario`, `testFuzzDynamicSettlement`; `PactTreasury.invariant.t.sol`: `invariant_orgAccountingMatchesIndependentGhost` | `m107-invariant-seeds.txt` | **Locally verified** | Live testnet verification pending M2/M5 |
| `INV-005` | Cancellation releases only unpaid reservations | M1.05–M1.06 | `PactTreasury._cancelCommitment` | `PactTreasuryCancellation.t.sol`: `testCancelPartiallyPaidCommitment`, `testCancelFullyFundedCommitment`, `testFuzzDynamicCancellation`; `PactTreasury.invariant.t.sol`: `testDeterministic_AllTransitionsAndCoverage` | `m107-invariant-seeds.txt` | **Locally verified** | Live testnet verification pending M2/M5 |
| `INV-006` | Duplicate execution cannot change settled totals | M1.03–M1.06 | `PactTreasury`: `approveCommitment`, `_settleMilestone`, `_cancelCommitment` | `PactTreasurySettlement.t.sol`: `testGatewayAndLocalReplayProtection`; `PactTreasuryCancellation.t.sol`: `testDuplicateCancellationIsIdempotent`; `PactTreasury.invariant.t.sol`: `testDeterministic_AllTransitionsAndCoverage` | `m107-final-regression.txt` | **Locally verified** | M2 gateway `executionId` replay pending M2 |
| `INV-007` | Failed financial operations leave no partially updated accounting state | M1.02–M1.06 | `PactTreasury`: `_transferExact`, `nonReentrant`, `_requireSolventCustody` | `PactTreasurySettlement.t.sol`: `testSettlementTransferFailureRollsBackCompletely`, `testCustodyDeficitBlocksFinancialOutflows`; `PactTreasury.invariant.t.sol`: `testDeterministic_CustodyDeficitAllEntryPoints`, `testDeterministic_FailedSettlementAndRecovery` | `m107-final-regression.txt` | **Locally verified** | Live token failure behavior pending M2 |
| `INV-008` | Each organization's accounting remains isolated | M1.02–M1.06 | `PactTreasury` (`_orgAccounting[orgId]`, `_commitments[orgId]`, `_reconsiderationState[orgId]`) | `PactTreasuryCustody.t.sol`: `testFuzzMultiOrgAccountingIsolation`; `PactTreasuryReservations.t.sol`: `testCrossOrganizationReservationIsolation`; `PactTreasury.invariant.t.sol`: `invariant_orgAccountingMatchesIndependentGhost` | `m107-invariant-seeds.txt` | **Locally verified** | Live multi-org execution pending M2/M5 |
| `INV-009` | Treasury-wide reservations equal sum of all outstanding funded reservations | M1.02–M1.06 | `PactTreasury`: `globalReserved`, `globalBalance` | `PactTreasury.invariant.t.sol`: `invariant_aggregateAccountingEqualsSumOfOrgs`, `invariant_custodyReconciliation` | `m107-invariant-seeds.txt` | **Locally verified** | External custody deficit edge case documented in §7 of `FINANCIAL_ARCHITECTURE.md` |
| `INV-010` | All financial arithmetic uses integer token units | M1.02–M1.06 | `PactTreasury` (`uint256`, 6-decimal USDC base units) | `PactTreasuryCustody.t.sol`: `testDepositAndAuthoritativeAccounting`; `PactTreasurySettlement.t.sol`: `testFuzzDynamicSettlement` | `m107-final-regression.txt` | **Locally verified** | Live Base Sepolia USDC pending M2 |

### 2.4 Acceptance Tests (`AT-001`–`AT-024`)
| ID | Authoritative Acceptance Test | Milestone | Production Source & Function(s) | Exact Test File & Function(s) | Evidence | Status | Remaining Limitation / Dependency |
|---|---|---|---|---|---|---|---|
| `AT-001` | Fund treasury with 100 testnet USDC (balance 100, reserved 0, available 100) | M1.02 / M2 | `PactTreasury.deposit` | `PactTreasuryCustody.t.sol`: `testDepositAndAuthoritativeAccounting`; `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario` | `m107-final-regression.txt` | **Locally verified** | Live Base Sepolia USDC execution pending M2/M5 |
| `AT-002` | Approve commitment A for 70 USDC (reserved 70, available 30) | M1.03 / M2 | `PactTreasury.approveCommitment` | `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario` | `m107-final-regression.txt` | **Locally verified** | Live Reactive callback pending M2/M5 |
| `AT-003` | Approve commitment B for 50 USDC (B unfunded, reserved 70, available 30) | M1.03 / M2 | `PactTreasury.approveCommitment` | `PactTreasuryReservations.t.sol`: `testMandatoryReservationScenario` | `m107-final-regression.txt` | **Locally verified** | Live Reactive callback pending M2/M5 |
| `AT-004` | Stop AI/browser; settle 20 USDC milestone for A (balance 80, reserved 50, available 30) | M1.04 / M2 | `PactTreasury.settleRemoteMilestone` | `PactTreasurySettlement.t.sol`: `testMandatorySettlementScenario` | `m107-final-regression.txt` | **Partially verified** | Treasury settlement verified locally; offline Reactive coordination pending M2 |
| `AT-005` | Repeat same milestone authorization (no additional payment) | M1.04 / M2 | `PactTreasury._settleMilestone` | `PactTreasurySettlement.t.sol`: `testMandatorySettlementScenario`, `testGatewayAndLocalReplayProtection` | `m107-final-regression.txt` | **Locally verified** | M2 gateway `executionId` replay pending M2 |
| `AT-006` | Cancel commitment A (release unpaid 50 USDC reservation) | M1.05 / M2 | `PactTreasury.cancelRemoteCommitment` | `PactTreasuryCancellation.t.sol`: `testReconsiderSignatureJourney` | `m107-final-regression.txt` | **Locally verified** | Live Reactive callback pending M2/M5 |
| `AT-007` | Automatically reconsider commitment B (reserve 50 USDC; balance 80, reserved 50, available 30) | M1.05 / M2 | `PactTreasury.reconsiderRemoteCommitments` | `PactTreasuryCancellation.t.sol`: `testReconsiderSignatureJourney` | `m107-final-regression.txt` | **Partially verified** | Treasury reconsideration verified locally; autonomous Reactive loop pending M2 |
| `AT-008` | Reject unauthorized governance events | M1.03–M1.05 | `PactTreasury`: `approveCommitment`, `settleRemoteMilestone`, `cancelRemoteCommitment` | `PactTreasuryReservations.t.sol`: `testRejectCrossOrganizationExecutor`; `PactTreasurySettlement.t.sol`: `testRejectUnauthorizedSettlement`; `PactTreasuryCancellation.t.sol`: `testRejectUnauthorizedCancellation` | `m107-final-regression.txt` | **Locally verified** | Live origin emitter auth pending M2 |
| `AT-009` | Reject unauthorized callback callers | M2 | `PactTreasury` gateway checks + M2 `PactCallbackSecurity` | `PactTreasurySettlement.t.sol`: `testRejectUnauthorizedRemoteCaller`; `PactTreasuryCancellation.t.sol`: `testRejectUnauthorizedRemoteCancellation` | `m107-final-regression.txt` | **Partially verified** | Treasury rejects non-gateway; M2 `CallbackProxy` auth pending M2 |
| `AT-010` | Reject incorrect Reactive identities | M2 | M2 `PactCallbackSecurity` (`PactDestinationReceiver`) | Out of M1 treasury scope (M0 probe `testRejectIncorrectReactiveSender` excluded from financial proof) | N/A | **Pending implementation** | M2 scope |
| `AT-011` | Reject conflicting duplicate events | M1.03–M1.05 | `PactTreasury`: `ConflictingCommitment`, `ConflictingMilestone` | `PactTreasuryReservations.t.sol`: `testRejectConflictingApprovalAndInvalidIds`; `PactTreasurySettlement.t.sol`: `testRejectConflictingMilestoneReplay` | `m107-final-regression.txt` | **Locally verified** | M2 gateway `payloadHash` conflict pending M2 |
| `AT-012` | Reject payments exceeding reservations | M1.04 | `PactTreasury._settleMilestone` (`ExceedsOutstanding`) | `PactTreasurySettlement.t.sol`: `testRejectNewPaymentAfterCompletion`, `testRejectInvalidSettlementInputs` | `m107-final-regression.txt` | **Locally verified** | Live execution pending M2 |
| `AT-013` | Reject settlement after cancellation | M1.05 | `PactTreasury._settleMilestone` (`CommitmentAlreadyFinalized`) | `PactTreasuryCancellation.t.sol`: `testRejectNewSettlementAfterCancellation` | `m107-final-regression.txt` | **Locally verified** | Live execution pending M2 |
| `AT-014` | Reject unauthorized treasury withdrawals | M1.02 | `PactTreasury.withdrawAvailable` | `PactTreasuryCustody.t.sol`: `testWithdrawAvailableAuthorizationAndIsolation`, `testInactiveOrgInsufficientAllowanceBalanceRevokedManagerAndInvalidWithdraw` | `m107-final-regression.txt` | **Locally verified** | Live execution pending M2 |
| `AT-015` | Preserve accounting under competing approvals | M1.03–M1.06 | `PactTreasury.approveCommitment` | `PactTreasuryReservations.t.sol`: `testCompetingApprovalsReverseOrderRemainsSolvent`, `testFuzzCompetingApprovalsPreserveSolvency` | `m107-final-regression.txt` | **Locally verified** | Live execution pending M2 |
| `AT-016` | Verify failed callback recovery | M2 | M2 `PactReactiveCoordinator` + `PactTreasury` state recovery | `PactTreasury.invariant.t.sol`: `testDeterministic_FailedSettlementAndRecovery` (treasury recovery only) | `m107-final-regression.txt` | **Partially verified** | M2 callback failure/retry pending M2 |
| `AT-017` | Reject unsupported AI tool arguments | M3 | Off-chain AI tool validator | Out of M1 scope | N/A | **Not applicable to M1** | M3 scope |
| `AT-018` | Reject invalid AI financial conclusions | M3 | Off-chain AI validator | Out of M1 scope | N/A | **Not applicable to M1** | M3 scope |
| `AT-019` | Verify all three governance origin routes | M2/M5 | `PactOrganizationRegistry.configureOrigin` + M2 origins | `PactOrganizationRegistry.t.sol`: `testConfigureSupportedOriginsAndRejectArbitrum` | `m107-final-regression.txt` | **Partially verified** | Registry multi-chain config verified; live 3-chain routing pending M2/M5 |
| `AT-020` | Verify repeatable authorized judge journeys | M1.02–M1.06 | `PactOrganizationRegistry.createOrganization` + `PactTreasury` | `PactTreasuryCancellation.t.sol`: `testRepeatedIndependentFinancialJourneys` | `m107-final-regression.txt` | **Locally verified** | Live UI judge walkthrough pending M4–M6 |
| `AT-021` | Verify desktop and mobile usability | M4/M6 | Frontend (`apps/web/`) | Out of M1 scope | N/A | **Not applicable to M1** | M4/M6 scope |
| `AT-022` | Verify genuine live AI financial evaluation | M3/M5 | Off-chain AI agent | Out of M1 scope | N/A | **Not applicable to M1** | M3/M5 scope |
| `AT-023` | Verify RPC failures are handled safely | M3/M4 | Off-chain RPC client | Out of M1 scope | N/A | **Not applicable to M1** | M3/M4 scope |
| `AT-024` | Verify service funding and debt visibility | M2/M4 | `PactServiceSecurity` + M2/M4 UI | Out of M1 treasury scope | N/A | **Pending implementation** | M2/M4 scope |

### 2.5 Product-Grade Requirements (`PG-001`–`PG-014`, `AGENTS.md`)
| ID | Authoritative Requirement | Milestone | Production Source & Function(s) | Exact Test File & Function(s) | Evidence | Status | Remaining Limitation / Dependency |
|---|---|---|---|---|---|---|---|
| `PG-001` | No hardcoded demonstration workflows | M1–M6 | `PactOrganizationRegistry`, `PactTreasury` (parameterized `orgId`, amounts, recipients) | `PactTreasuryCancellation.t.sol`: `testRepeatedIndependentFinancialJourneys` | `m107-final-regression.txt` | **Locally verified** (M1) | Full-stack verification spans M2–M6 |
| `PG-002` | Dynamic valid inputs for amounts, beneficiaries, orgs, milestones | M1–M6 | `PactTreasury`: `deposit`, `approveCommitment`, `settleMilestone`, `settleRemoteMilestone` | `PactTreasurySettlement.t.sol`: `testFuzzDynamicSettlement`; `PactTreasuryCancellation.t.sol`: `testFuzzDynamicCancellation`, `testFuzzDynamicFinancialJourney` | `m107-elevated-fuzz-regression.txt` | **Locally verified** (M1) | M2–M6 inputs pending |
| `PG-003` | Independent users can create and manage isolated organizations | M1.02 | `PactOrganizationRegistry.createOrganization` (permissionless) | `PactOrganizationRegistry.t.sol`: `testCreateOrganizationAndInitialAdmin`, `testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation` | `m107-elevated-fuzz-regression.txt` | **Locally verified** (M1) | Live UI onboarding pending M4 |
| `PG-004` | No artificial lifetime usage limits or single-use accounts | M1–M6 | `PactTreasury` unbounded org/commitment/milestone lifecycle (`MAX_RECONSIDER_SCAN = 25` bounds per-tx gas, not lifetime usage) | `PactTreasuryCancellation.t.sol`: `testQueueReuseAfterEmpty`, `testRepeatedIndependentFinancialJourneys` | `m107-final-regression.txt` | **Locally verified** (M1) | M2–M6 pending |
| `PG-005` | No prerecorded AI responses, fabricated balances, or simulated tx | M1–M6 | `PactTreasury` real `SafeERC20Minimal` balance deltas & `actualUsdcCustody` | `PactTreasuryCustody.t.sol`: `testDepositAndAuthoritativeAccounting`, `testUnsolicitedTransferCannotBeSpentByOrganizations` | `m107-final-regression.txt` | **Locally verified** (M1) | Live AI/RPC/UI compliance spans M3–M6 |
| `PG-006` | Normal usage must not require source edits or terminal commands | M4–M6 | Frontend + wallet UX | Out of M1 contract scope | N/A | **Not applicable to M1** | M4–M6 scope |
| `PG-007` | Core financial operations repeatable with different valid inputs | M1.02–M1.06 | `PactTreasury` per-`commitmentId`/`milestoneId` keying | `PactTreasuryCancellation.t.sol`: `testRepeatedIndependentFinancialJourneys`; `PactTreasury.invariant.t.sol`: `invariant_orgAccountingMatchesIndependentGhost` | `m107-invariant-seeds.txt` | **Locally verified** (M1) | Live testnet repeatability pending M5 |
| `PG-008` | Judges independently execute workflows with supported wallets & testnet funds | M5–M6 | `PactOrganizationRegistry` + `PactTreasury` + M4 UI | `PactOrganizationRegistry.t.sol`: `testFuzzIsolatedOnboardingAndUnauthorizedRoleMutation` | `m107-final-regression.txt` | **Partially verified** | Contract isolation ready; UI & testnet walkthrough pending M4–M6 |
| `PG-009` | Reactive automation executes genuine workflows without dev intervention | M2/M5 | M2 `PactReactiveCoordinator` + `PactDestinationReceiver` | Out of M1 contract scope | N/A | **Pending implementation** | M2/M5 scope |
| `PG-010` | Demo amounts and local fixtures never become production restrictions | M1–M6 | `PactTreasury` checks `block.chainid == BASE_SEPOLIA ? BASE_SEPOLIA_USDC : any contract` | `PactTreasuryCustody.t.sol`: `testAcceptConfiguredBaseSepoliaUsdcAddress`, `testRejectIncorrectBaseSepoliaUsdc` | `m107-final-regression.txt` | **Locally verified** (M1) | Live deployment checks pending M2 |
| `PG-011` | Frontend reads authoritative blockchain state & submits genuine tx | M4 | Frontend (`apps/web/`) | Out of M1 contract scope | N/A | **Not applicable to M1** | M4 scope |
| `PG-012` | Test multiple independent user journeys (orgs, amounts, beneficiaries) | M1.05–M1.06 | `PactTreasury` multi-org state | `PactTreasuryCancellation.t.sol`: `testRepeatedIndependentFinancialJourneys`; `PactTreasury.invariant.t.sol`: 3-seed multi-org stateful handler | `m107-invariant-seeds.txt` | **Locally verified** (M1) | Live multi-user E2E pending M5–M6 |
| `PG-013` | Repeated legitimate usage remains possible | M1.02–M1.06 | `PactTreasury` queue reuse & completed pass restart on new liquidity | `PactTreasuryCancellation.t.sol`: `testQueueReuseAfterEmpty`, `testRemoteNewLiquidityRestartsPass` | `m107-final-regression.txt` | **Locally verified** (M1) | Live E2E pending M5–M6 |
| `PG-014` | Failure recovery without source edits or manual record edits | M1.05–M1.06 / M2 | `PactTreasury`: `reconsiderCommitments` / `reconsiderRemoteCommitments` after origin reauthorization or deposit | `PactTreasuryCancellation.t.sol`: `testReconsiderAfterOriginReauthorization`, `testManualRecoveryAfterCompletedPass`; `PactTreasury.invariant.t.sol`: `testDeterministic_FailedSettlementAndRecovery` | `m107-final-regression.txt` | **Partially verified** | Contract recovery verified locally; M2 callback retry pending M2 |

---

## 3. M107-P03 / M107-F02 — Scenario-Specific Gas Verification (`evidence/m1/m107-gas-report.txt`)

Measured locally on `forge 0.3.0` (`solc 0.8.29`, `evm_version = "cancun"`, `optimizer_runs = 200`) using `gasleft()` deltas in `contracts/test/unit/PactTreasuryGasProfile.t.sol` (direct calls to `PactTreasury` from `GasGatewayStub`, excluding M2 `PactDestinationReceiver` / `CallbackProxy` overhead).

### 3.1 Fresh-Transaction Cold-Storage Scenarios (M107-F02)
**Methodology:** Each test contract in `PactTreasuryGasProfile.t.sol` performs all setup (`_initTreasury`, `_enqueueCommitments`, `_deposit`, and any pre-mutation) inside `setUp()`. Foundry executes each `testGas_FreshTx_*` function in a **fresh EVM transaction** on top of the post-`setUp()` snapshot, clearing EIP-2929 warm access sets so storage slots start **cold**.

| Scenario | Inputs & Pre-State | Storage Condition | Reverted? | Measured Gas | Verified Outcome & Assertions |
|---|---|---|---|---:|---|
| `freshTx_reconsiderRemote_25_affordable` | 25 queued commitments (`1_000_000` each), `25_000_000` deposited | **Cold** (fresh tx) | No | `1,356,173` | `scanned=25, funded=25, cont=false, reserved=25_000_000, available=0, count=0` |
| `freshTx_reconsiderRemote_25_unaffordable_cont` | 25 queued (`100_000_000` each) + 26th (`5_000_000`), `5_000_000` deposited | **Cold** (fresh tx) | No | `583,063` | `scanned=25, funded=0, cont=true, reserved=0, available=5_000_000, count=26, remainingInPass=1` |
| `freshTx_reconsiderRemote_25_mixed` | 25 queued (`i % 5 == 0 ? 1_000_000 : 100_000_000`), `6_000_000` deposited | **Cold** (fresh tx) | No | `824,215` | `scanned=25, funded=5, cont=false, reserved=5_000_000, available=1_000_000, count=20` |
| `freshTx_activePass_cursorRemoval` | Active pass (`remainingInPass=2, scanCursor=cursorCid`); cancel `cursorCid` | **Fresh tx (with preliminary `getReconsiderationState` read)** | No | `72,900` | `status=CANCELLED(5), scanCursor=tailCid, count=2, remainingInPass=1` |
| `freshTx_activePass_cancelReleasesLiquidity` | Active pass + funded `50_000_000` commitment; cancel `fundedCid` | **Fresh tx (with preliminary `getReconsiderationState` read)** | No | `97,976` | `status=CANCELLED(5), reserved=0, available=51_000_000, totalReleased=50_000_000, liquidityVersion` incremented |
| `freshTx_activePass_continuationAfterMutation` | Active pass mutated in `setUp` (cursor removed + `50_000_000` released); call `reconsiderRemoteCommitments(orgId, 25)` | **Cold** (fresh tx) | No | `190,804` | `scanned=1, funded=1, cont=true` (`tailCid` `FUNDED`; `cont=true` because `liquidityVersion` changed mid-pass) |

### 3.2 Historical Same-Transaction Scenarios (Preserved from V1, Accurately Labeled)
All 13 scenarios below run inside `PactTreasuryGasProfileTest` within the same transaction as setup/prior calls; shared contract storage (`_orgAccounting`, `_reconsiderationState`, `registry`, `usdc`) is **warm** unless noted as a newly written commitment/milestone key.

| Scenario | Storage Condition (Corrected) | Reverted? | Measured Gas | Verified Outcome & Assertions |
|---|---|---|---:|---|
| `approveRemote_funded_cold` | Same-tx after `deposit` (cold commitment key, warm org) | No | `245,138` | `status=FUNDED(2)` |
| `approveRemote_unfunded_cold` | Same-tx (cold commitment key, warm org & queue) | No | `353,108` | `status=APPROVED_UNFUNDED(1)`, `isQueuedUnfunded==true` |
| `settleRemote_partial_cold` | Same-tx (cold milestone & beneficiary balance) | No | `135,740` | `status=PARTIALLY_PAID(3)`, beneficiary `+20_000_000` |
| `settleRemote_duplicate_noop` | Warm settled milestone | No | `11,830` | `status=PARTIALLY_PAID(3)`, balance unchanged |
| `settleRemote_conflicting_revert` | Warm settled milestone (amount mismatch) | **Yes** | `9,558` | Exact selector `0x05b912da` (`ConflictingMilestone(bytes32)`) |
| `settleRemote_complete_warm` | Warm beneficiary, second milestone | No | `70,180` | `status=COMPLETED(4)`, beneficiary `60_000_000` |
| `cancelRemote_funded_unpaid` | Same-tx (warm org, cold commitment `c3`) | No | `79,990` | `status=CANCELLED(5)` |
| `cancelRemote_partially_paid` | Warm partially paid commitment `c4` | No | `36,190` | `status=CANCELLED(5)`, `reserved=0, totalPaid=70M, totalReleased=50M` |
| `cancelRemote_unfunded` | Warm queued commitment `c2` | No | `44,083` | `status=CANCELLED(5)`, `isQueuedUnfunded==false` |
| `cancelRemote_tombstone` | Same-tx (cold `NONE` commitment `c5`) | No | `144,594` | `status=CANCELLED(5)` tombstone |
| `reconsiderRemote_25_affordable` | **Warm same-tx** after `_enqueueCommitments` | No | `458,499` | `scanned=25, funded=25, cont=false` |
| `reconsiderRemote_25_unaffordable_cont` | **Warm same-tx** after `_enqueueCommitments` | No | `184,489` | `scanned=25, funded=0, cont=true` |
| `reconsiderRemote_1_affordable_cont` | **Warm same-tx** continuation batch | No | `48,003` | `scanned=1, funded=1, cont=false` |

**Gas Methodology Disclaimer:** These measurements are local Foundry observations only. They are **not** mathematically proven upper bounds and **cannot** be used alone to select the M2 `CALLBACK_GAS_LIMIT`. Notice that cold-storage reconsideration (`1,356,173` gas for 25 affordable items) is nearly 3x higher than warm same-tx reconsideration (`458,499` gas). M2 must measure full end-to-end callback gas including `CallbackProxy` (`0x476F44b11F5C942c58f4c8E3d0300E5710743585`), `PactDestinationReceiver` authentication/replay storage, and live Base Sepolia execution (`PACT-008`). `MAX_RECONSIDER_SCAN = 25` is preserved.

---

## 4. M107-P04 / M107-F03 — Authoritative ABI-Verified M2 Integration Specification

Generated directly from `forge inspect PactTreasury abi`, `methodIdentifiers`, `events`, and `errors` (`solc 0.8.29`).

### 4.1 Complete M2-Facing & Key `PactTreasury` Function Signatures
| Function Signature (Exact Parameter Names, Types & Order) | Return Signature | 4-Byte Selector | Authorization |
|---|---|---:|---|
| `approveCommitment(bytes32 orgId, bytes32 commitmentId, uint256 originChainId, address originContract, bytes32 proposalRef, address recipient, uint256 amount)` | `(uint8 resultingStatus)` | `0x5945fde6` | `reactiveGateway` (for remote `11155111`/`1301`, or `84532` remote) or local `GOVERNANCE_EXECUTOR` + `isActiveOrg` + `isAuthorizedOrigin(orgId, originChainId, originContract)` |
| `settleRemoteMilestone(bytes32 orgId, bytes32 commitmentId, uint256 milestoneSequence, address beneficiary, uint256 amount, uint256 sourceChainId, address sourceContract)` | `(uint8 resultingStatus)` | `0xb3da6fe9` | `reactiveGateway != 0 && msg.sender == reactiveGateway` + `isActiveOrg` + `isAuthorizedOrigin(orgId, sourceChainId, sourceContract)` |
| `cancelRemoteCommitment(bytes32 orgId, bytes32 commitmentId, uint256 originChainId, address originContract, bytes32 proposalRef, uint256 sourceChainId, address sourceContract)` | `(uint8)` | `0x1fd73ed0` | `reactiveGateway != 0 && msg.sender == reactiveGateway` + `isActiveOrg` + `isAuthorizedOrigin(orgId, sourceChainId, sourceContract)` |
| `reconsiderRemoteCommitments(bytes32 orgId, uint256 maxScan)` | `(uint256 scanned, uint256 funded, bool continuationRequired)` | `0xe0c232fb` | `reactiveGateway != 0 && msg.sender == reactiveGateway` + `isActiveOrg` + `1 <= maxScan <= 25` |
| `computeCommitmentId(uint256 originChainId, address originContract, bytes32 orgId, bytes32 proposalRef)` | `(bytes32)` | `0x8571ee03` | `pure` |
| `deposit(bytes32 orgId, uint256 amount)` | `()` | `0x1de26e16` | Permissionless (`isActiveOrg`) |
| `withdrawAvailable(bytes32 orgId, address recipient, uint256 amount)` | `()` | `0xe1711e90` | `TREASURY_MANAGER` (`registry.checkRole(orgId, msg.sender, OrgRole.TREASURY_MANAGER)`, `isActiveOrg`) |
| `setReactiveGateway(address gateway)` | `()` | `0x9a3710cc` | `protocolAdmin`, one-time, `gateway.code.length > 0` |
| `getOrgAccounting(bytes32 orgId)` | `(uint256 balance, uint256 reserved, uint256 available, uint256 totalPaid, uint256 totalReleased)` | `0x9c996700` | `view` |
| `getCommitment(bytes32 orgId, bytes32 commitmentId)` | `(address recipient, uint256 originalAmount, uint256 paidAmount, uint256 outstandingAmount, uint256 releasedAmount, uint8 status, bool wasFunded)` | `0xc19cc87a` | `view` |
| `getReconsiderationState(bytes32 orgId)` | `((bytes32 head,bytes32 tail,bytes32 scanCursor,uint256 remainingInPass,uint256 count,uint256 lastSequence,uint256 passEndSequence,uint256 liquidityVersion,uint256 passLiquidityVersion,uint256 completedLiquidityVersion))` | `0xe1de8354` | `view` |
| `getMilestone(bytes32 orgId, bytes32 commitmentId, bytes32 milestoneId)` | `((uint256 amount,address recipient,bool settled,uint64 settledAt))` | `0x650c0fa9` | `view` |

### 4.2 Legitimate Return Statuses, Duplicate Execution & Terminal-State Replay Behavior
`CommitmentStatus` enum values: `0 = NONE`, `1 = APPROVED_UNFUNDED`, `2 = FUNDED`, `3 = PARTIALLY_PAID`, `4 = COMPLETED`, `5 = CANCELLED`.
- **`approveCommitment`:**
  - New commitment: returns `2` (`FUNDED`) if `available >= amount`, else `1` (`APPROVED_UNFUNDED`, queued).
  - Duplicate identical `(recipient, amount)` on existing commitment in `{1, 2, 3, 4}`: emits `DuplicateCommitmentIgnored` and returns current status (`1`, `2`, `3`, or `4`).
  - Late approval matching a **cancellation-before-approval tombstone** (`status == CANCELLED && originalAmount == 0`): emits `LateApprovalRejected` and returns `5` (`CANCELLED`) without reverting and without requiring a match on `recipient` or `amount` (since no prior approval fields were recorded).
  - Subsequent approval on a **previously approved and cancelled commitment** (`status == CANCELLED && originalAmount != 0`): enters the non-`NONE` replay/conflict branch — identical `(originChainId, originContract, proposalRef, recipient, amount)` emits `DuplicateCommitmentIgnored` and returns `5` (`CANCELLED`), whereas any differing field reverts `ConflictingCommitment(orgId, commitmentId)`.
  - Conflicting `(recipient, amount)` on any non-`NONE` commitment with `originalAmount != 0`: reverts `ConflictingCommitment(orgId, commitmentId)`.
- **`settleRemoteMilestone`:**
  - Valid payment: returns `3` (`PARTIALLY_PAID`) if `outstanding > 0`, or `4` (`COMPLETED`) if `outstanding == 0`.
  - Duplicate identical `(beneficiary, amount)` on already-settled `milestoneId` (even if commitment is now `COMPLETED` (`4`) or `CANCELLED` (`5`)): emits `DuplicateMilestoneIgnored` and returns the commitment's current `resultingStatus` (`3`, `4`, or `5`).
  - Conflicting `(beneficiary, amount)` on already-settled `milestoneId`: reverts `ConflictingMilestone(milestoneId)`.
  - Unsettled `milestoneId` on `COMPLETED` or `CANCELLED` commitment: reverts `CommitmentAlreadyFinalized()`.
- **`cancelRemoteCommitment`:**
  - Unapproved (`NONE`) commitment: records `CANCELLED` tombstone, emits `CancellationTombstoneRecorded` + `CommitmentCancelled`, returns `5`.
  - `APPROVED_UNFUNDED`, `FUNDED`, or `PARTIALLY_PAID` commitment: unlinks queue or releases unpaid reservation, emits `CommitmentCancelled` (and `LiquidityAvailable` if `wasFunded && released > 0`), returns `5`.
  - Duplicate cancellation on already-`CANCELLED` (`5`) commitment: emits `DuplicateCancellationIgnored` and returns `5`.
  - Already-`COMPLETED` (`4`) commitment: reverts `CommitmentAlreadyFinalized()`.
- **Treasury Idempotency vs. M2 Execution Replay:** `PactTreasury` enforces **financial state idempotency** keyed by `(orgId, commitmentId)` and `milestoneId = keccak256(abi.encode(commitmentId, milestoneSequence))`. M2 `PactDestinationReceiver` must separately enforce **cross-chain execution replay & conflict protection** keyed by `executionId` and `payloadHash` so replayed or altered Reactive callbacks are rejected at the gateway layer before reaching `PactTreasury`.

### 4.3 Complete `PactTreasury` Events & `topic0` Hashes (No Ellipses)
| Complete Event Signature (with `indexed` markers) | `topic0` Hash |
|---|---|
| `event CancellationTombstoneRecorded(bytes32 indexed orgId, bytes32 indexed commitmentId)` | `0xd97c8d0f7c78cd3c598277d347bfb05f289505e9ec03d1543caa72cd6f3ee026` |
| `event CommitmentApprovedAndFunded(bytes32 indexed orgId, bytes32 indexed commitmentId, uint256 indexed originChainId, address originContract, bytes32 proposalRef, address recipient, uint256 amount, uint256 newOrgReserved, uint256 newOrgAvailable)` | `0x9cc538767aa1260592a0018993429cea43ad32c9fdee5ec279952b67bf2977fa` |
| `event CommitmentApprovedUnfunded(bytes32 indexed orgId, bytes32 indexed commitmentId, uint256 indexed originChainId, address originContract, bytes32 proposalRef, address recipient, uint256 amount, uint256 currentAvailable)` | `0xde231cb4b0e3dc671b4a9d8939b42b977f5c602600ce39f5bc66816cbfde8b44` |
| `event CommitmentCancelled(bytes32 indexed orgId, bytes32 indexed commitmentId, uint256 paidAmount, uint256 releasedAmount, bool wasFunded)` | `0xffc6dc7d61f7ae1fced5d38c7a41b54bc2e50a35f6a1722cd1a741ed8f82494a` |
| `event CommitmentReconsideredAndFunded(bytes32 indexed orgId, bytes32 indexed commitmentId, uint256 amount, uint256 newOrgReserved, uint256 newOrgAvailable)` | `0x779f1f8d4f799bdd1704f2a862a60b7b8ba62c92e7934831a04b4ff44445e1b8` |
| `event DuplicateCancellationIgnored(bytes32 indexed orgId, bytes32 indexed commitmentId)` | `0x789e2699c335f43d57e2769ff55405dab6d7a3daceea494ceee82a92bf2fbfdd` |
| `event DuplicateCommitmentIgnored(bytes32 indexed orgId, bytes32 indexed commitmentId)` | `0x3893a94696823bbabc7da50ccd0c02f370f568184e0be5a2d5a62611d158b4b3` |
| `event DuplicateMilestoneIgnored(bytes32 indexed orgId, bytes32 indexed commitmentId, bytes32 indexed milestoneId)` | `0x0ee8ec1dea6c29b2f7b57c5dd78c69b0ad123575147962216d36ae55952fe418` |
| `event LateApprovalRejected(bytes32 indexed orgId, bytes32 indexed commitmentId)` | `0x72693bb9e65281548426563637598ae8ab524addb40e8861d0baa07420ef08fd` |
| `event LiquidityAvailable(bytes32 indexed orgId, uint256 available)` | `0x54ffea487adf9a07e9f9da873f5109d16c2f196f66dc671e21018b1e8e07ca64` |
| `event MilestoneSettled(bytes32 indexed orgId, bytes32 indexed commitmentId, bytes32 indexed milestoneId, address beneficiary, uint256 amount, uint256 outstanding, uint8 resultingStatus)` | `0x9d76dd6d3c40d8f6aaea24758f6dfacc12d417673ed6766010e33b71eeac6c40` |
| `event ReactiveGatewayConfigured(address indexed gateway)` | `0xb77b95283fcfaa5dac5566c4b7bd3b6a8796de2d60f7c787adcd4ce95a663bd5` |
| `event ReconsiderationBatchProcessed(bytes32 indexed orgId, uint256 scanned, uint256 funded, uint256 remainingInPass, bool continuationRequired)` | `0x848b60f76897b14eb1ae8e4c3e332e731764d8ba0cb9966439fba42821b012d6` |
| `event ReconsiderationContinuationRequired(bytes32 indexed orgId, uint256 remainingInPass, uint256 liquidityVersion)` | `0xcc345bf1c5cc58df5b0f1218ec50f8ea8229cc0e3a259ab4dc97036a91bb3563` |
| `event TreasuryDeposited(bytes32 indexed orgId, address indexed sender, uint256 amount, uint256 newOrgBalance, uint256 newGlobalBalance)` | `0x386475d692b7a73b6876021f16b027257dbc83cffafcf469c8b9de812e058338` |
| `event TreasuryWithdrawn(bytes32 indexed orgId, address indexed manager, address indexed recipient, uint256 amount, uint256 newOrgBalance, uint256 newGlobalBalance)` | `0x72303cc554ab51d8f98112ced9ee702c4b0952696a8fa1cd47a5589a46a4fa7d` |

### 4.4 Complete `PactTreasury` Custom Errors & 4-Byte Selectors
| Custom Error Signature | Selector |
|---|---:|
| `error CommitmentAlreadyFinalized()` | `0x59ebe746` |
| `error CommitmentNotFound()` | `0xb6682ad2` |
| `error CommitmentNotFunded()` | `0x6683fdce` |
| `error ConflictingCommitment(bytes32 orgId, bytes32 commitmentId)` | `0x201df9c3` |
| `error ConflictingMilestone(bytes32 milestoneId)` | `0x05b912da` |
| `error CustodyDeficit(uint256 recorded, uint256 actual)` | `0x600e983b` |
| `error DependencyMustBeContract(address dependency)` | `0xdcea83c6` |
| `error DepositAmountMismatch(uint256 expected, uint256 actual)` | `0x231a88ba` |
| `error ERC20TransferFailed()` | `0xf27f64e4` |
| `error ERC20TransferFromFailed()` | `0xa512d51e` |
| `error ExceedsOutstanding(uint256 requested, uint256 outstanding)` | `0x32719616` |
| `error GatewayAlreadyConfigured()` | `0xf8cca481` |
| `error GatewayMustBeContract(address gateway)` | `0xe10058ff` |
| `error GatewayMustUseRemoteCancellation()` | `0xca973425` |
| `error GatewayMustUseRemoteReconsideration()` | `0x6dc3b616` |
| `error GatewayMustUseRemoteSettlement()` | `0x398d791a` |
| `error IncorrectUsdcAddress(address supplied)` | `0xa4a5fa1f` |
| `error InsufficientAvailableFunds(uint256 requested, uint256 available)` | `0x290a8bff` |
| `error InvalidAddress()` | `0xe6c4247b` |
| `error InvalidAmount()` | `0x2c5211c6` |
| `error InvalidBeneficiary()` | `0x5566df5c` |
| `error InvalidCommitmentId()` | `0xa15f6d8f` |
| `error InvalidMilestoneSequence()` | `0x015b5723` |
| `error InvalidProposalRef()` | `0xcff509fd` |
| `error InvalidReconsiderationScanLimit(uint256 requested, uint256 maximum)` | `0x141566f8` |
| `error LocalCallerCannotImpersonateRemoteOrigin(uint256 chainId, address caller)` | `0x7856d038` |
| `error LocalOriginCallerMismatch(address caller, address originContract)` | `0xf4584d46` |
| `error OrganizationNotActive(bytes32 orgId)` | `0x0bf0bd32` |
| `error ReentrancyGuardReentrantCall()` | `0x3ee5aeb5` |
| `error TransferAmountMismatch(uint256 expected, uint256 treasuryDelta, uint256 recipientDelta)` | `0xf7fcd8a2` |
| `error UnauthorizedCancellationCaller(bytes32 orgId, address caller)` | `0x195ce487` |
| `error UnauthorizedCancellationGateway(address caller)` | `0xba3b592f` |
| `error UnauthorizedOrigin(bytes32 orgId, uint256 chainId, address originContract)` | `0x457383b2` |
| `error UnauthorizedProtocolAdmin(address caller)` | `0xdb7bb6ca` |
| `error UnauthorizedReconsiderationCaller(bytes32 orgId, address caller)` | `0xd1317d6a` |
| `error UnauthorizedReconsiderationGateway(address caller)` | `0x552a6174` |
| `error UnauthorizedRole(bytes32 orgId, address caller, uint8 requiredRole)` | `0x9703a7c4` |
| `error UnauthorizedSettlementGateway(address caller)` | `0x9f2b74f9` |
| `error UnsupportedOriginChain(uint256 chainId)` | `0xf951e216` |
| `error UnsupportedTreasuryChain(uint256 chainId)` | `0xa9f6638e` |

---

## 5. M107-P05 / M107-F05 — 25-Area Adversarial Manual Security Audit Checklist

Audited `contracts/src/core/PactOrganizationRegistry.sol` (lines 1–250) and `contracts/src/core/PactTreasury.sol` (lines 1–1668). **Critical/High Defects: 0.** Two informational M2 acceptance gates are preserved (`M107-OBS-01`, `M107-OBS-02`).

| # | Area / Security Property | Source File & Function / Lines | Threat / Failure Condition | Existing Mitigation | Supporting Test | Residual Risk | Conclusion |
|---|---|---|---|---|---|---|---|
| 1 | Constructor & chain validation | `PactTreasury.constructor` (L272–300) | Wrong chain, wrong USDC, or EOA dependencies | Enforces `84532`/`31337`, `BASE_SEPOLIA_USDC`, `code.length > 0`, non-zero admin | `testRejectUnsupportedTreasuryChain`, `testRejectIncorrectBaseSepoliaUsdc`, `testRejectTokenWithoutBytecode` | None in M1 | Pass |
| 2 | One-time gateway binding | `PactTreasury.setReactiveGateway` (L313–326) | Unauthorized or repeated gateway replacement | `protocolAdmin`-only, `reactiveGateway == address(0)`, `code.length > 0` | `testReactiveGatewayOneTimeConfigurationByProtocolAdmin` | Wrong gateway set before M2 | Pass (M2 deploy gate) |
| 3 | Native ETH rejection | `PactTreasury` (no `receive`/`fallback`) | Trapped ETH or unintended payable calls | No `receive()`/`fallback()` | `testTreasuryRejectsNativeEthTransfers` | None | Pass |
| 4 | Deposit integrity & fee-on-transfer | `PactTreasury.deposit` (L333–369) | Fee-on-transfer or zero/mismatched deposit | `SafeERC20Minimal.safeTransferFrom` + pre/post `balanceOf` delta check | `testRejectInvalidDeposits`, `testDepositAndAuthoritativeAccounting` | None | Pass |
| 5 | Unsolicited token transfer isolation | `PactTreasury.unallocatedUsdcCustody` (L1664–1667) | Spending directly-transferred USDC | Orgs can only spend `_orgAccounting[orgId].balance` | `testUnsolicitedTransferCannotBeSpentByOrganizations` | Excess tokens remain unallocated | Pass |
| 6 | Withdrawal bounds & auth | `PactTreasury.withdrawAvailable` (L375–408) | Withdrawing reserved funds or unauthorized org access | `TREASURY_MANAGER` via `registry.checkRole` (`ORG_ADMIN` is not implicitly authorized), `amount <= balance - reserved`, `_transferExact` | `testWithdrawAvailableAuthorizationAndIsolation`, `testMandatoryReservationScenario` | None | Pass |
| 7 | Custody deficit fail-closed guard | `PactTreasury._requireSolventCustody` (L1529–1536) | Over-accounting if external custody drops below `globalBalance` | Reverts `CustodyDeficit` on outflows, approvals, and reconsideration | `testDeterministic_CustodyDeficitAllEntryPoints`, `testCustodyDeficitBlocksFinancialOutflows` | External token drain freezes outflows until topped up | Pass |
| 8 | Reentrancy protection | `PactTreasury.nonReentrant` (L261–268) + CEI | ERC-20 hook reentering deposit/withdraw/settle | `_reentrancyStatus` lock + CEI state updates before external transfers | `testReentrancyBlockedOnDepositAndWithdraw`, `testSettlementReentrancyBlocked` | None | Pass |
| 9 | Safe ERC-20 transfer wrapper | `SafeERC20Minimal` + `_transferExact` (L1501–1527) | Silent false return or partial transfer | Checks `success && (data.length == 0 || abi.decode(data, (bool)))` + treasury & recipient deltas | `testRejectOutgoingTransferMismatchAndFailedWithdrawal` | None | Pass |
| 10 | Org creation & primary admin | `PactOrganizationRegistry.createOrganization` (L100–131) | Admin lockout or orgId collision | Unique nonce `keccak256`, cannot revoke primary admin without `transferOrgAdmin` | `testCreateOrganizationAndInitialAdmin`, `testCannotRevokePrimaryAdminWithoutTransfer` | None | Pass |
| 11 | Role & origin isolation | `PactOrganizationRegistry` (L133–249) | Cross-org privilege escalation or Arbitrum origin | `orgId`-scoped mappings, `SUPPORTED_ORIGIN_CHAINS` (`84532`, `11155111`, `1301`) | `testCrossOrganizationIsolation`, `testConfigureSupportedOriginsAndRejectArbitrum` | Inactive org disables roles/origins until reactivated | Pass |
| 12 | Commitment ID canonical binding | `PactTreasury.computeCommitmentId` (L1567–1588) | Spoofed `commitmentId` mismatching `(originChainId, originContract, orgId, proposalRef)` | Recomputes and requires exact equality | `testRejectConflictingApprovalAndInvalidIds`, `testRejectIncorrectCancellationIdentity` | None | Pass |
| 13 | Approval gateway vs local auth | `PactTreasury.approveCommitment` (L439–475) | Local caller impersonating remote chain or gateway spoofing | Remote chains require `msg.sender == reactiveGateway`; local `84532` enforces `GOVERNANCE_EXECUTOR` & `caller == originContract` if non-gateway | `testLocalCallerCannotImpersonateRemoteOrigin`, `testRejectLocalOriginImpersonation` | **`M107-OBS-01`:** Gateway provenance trusted in M2 | Pass (M2 gate) |
| 14 | Approval reservation & queue | `PactTreasury.approveCommitment` (L477–556) | Over-reserving or double-queuing | Reserves only if `available >= amount`, else `_enqueueUnfunded` once | `testMandatoryReservationScenario`, `testQueueDuplicateApproval` | None | Pass |
| 15 | Approval duplicate & conflict | `PactTreasury.approveCommitment` (L480–507) | Duplicate/conflicting approval mutating state | Identical `(recipient, amount)` no-ops; mismatch reverts `ConflictingCommitment`; `CANCELLED` returns `5` | `testRejectConflictingBeneficiary`, `testLateFundedApprovalAfterCancellation` | None | Pass |
| 16 | Settlement auth & gateway split | `PactTreasury.settleMilestone` / `settleRemoteMilestone` (L589–676) | Gateway calling local entry or local caller calling remote entry | `GatewayMustUseRemoteSettlement` / `UnauthorizedSettlementGateway` | `testRejectGatewayLocalSettlementBypass`, `testRejectPrivilegedGatewayLocalBypass` | **`M107-OBS-01`:** M2 gateway provenance | Pass (M2 gate) |
| 17 | Settlement accounting & caps | `PactTreasury._settleMilestone` (L687–768) | Paying `> outstanding`, paying `UNFUNDED`/`CANCELLED`, or beneficiary `address(this)` | `ExceedsOutstanding`, `CommitmentNotFunded`, `CommitmentAlreadyFinalized`, `InvalidBeneficiary` | `testRejectNewPaymentAfterCompletion`, `testRejectTreasuryAsRecipient` | None | Pass |
| 18 | Milestone duplicate & conflict | `PactTreasury._settleMilestone` (L708–727) | Double payment or altered amount/beneficiary on replay | `milestoneId` stores `(amount, recipient, settled)`; identical no-ops, mismatch reverts `ConflictingMilestone` | `testGatewayAndLocalReplayProtection`, `testRejectConflictingMilestoneReplay` | None | Pass |
| 19 | Cancellation auth & gateway split | `PactTreasury.cancelCommitment` / `cancelRemoteCommitment` (L786–880) | Unauthorized cancellation or gateway bypass | `ORG_ADMIN` / `GOVERNANCE_EXECUTOR` local; `reactiveGateway` + `isAuthorizedOrigin` remote | `testRejectGatewayLocalCancellationBypass`, `testRejectPrivilegedGatewayCancellationBypass` | **`M107-OBS-01`:** M2 gateway provenance | Pass (M2 gate) |
| 20 | Cancellation release & tombstone | `PactTreasury._cancelCommitment` (L882–978) | Releasing paid funds, cancelling `COMPLETED`, or late approval after cancel | Releases `original - paid - released`; `COMPLETED` reverts; `NONE` writes `CANCELLED` tombstone | `testCancelPartiallyPaidCommitment`, `testCancellationBeforeApproval`, `testRejectCancellationAfterCompletion` | None | Pass |
| 21 | Doubly-linked unfunded queue | `PactTreasury._enqueueUnfunded` / `_unlinkUnfunded` (L1432–1499) | Corrupt `head`/`tail`/`next`/`prev` or active-pass `scanCursor` | O(1) unlink advances `scanCursor` and decrements `remainingInPass` if node was pending | `testQueueRemoveHead`, `testQueueRemoveMiddle`, `testActivePassRemoveCursor` | None | Pass |
| 22 | Bounded reconsideration & DoS | `PactTreasury._reconsiderCommitments` (L1110–1262) | Unbounded gas loop on large queue | Hard-capped `MAX_RECONSIDER_SCAN = 25` (`InvalidReconsiderationScanLimit`) | `testRejectInvalidReconsiderationLimits`, `testReconsiderMoreThanMaximumBatch` | **`M107-OBS-02`:** Cold 25-item batch uses `1,356,173` gas locally | Pass (M2 gas gate) |
| 23 | Pass boundary & liquidity version | `PactTreasury._reconsiderCommitments` (L1140–1255) | Infinite continuation loop or skipping newly deposited liquidity | `passEndSequence` bounds active pass; `liquidityVersion` triggers restart or `completedLiquidityVersion` prevents spin | `testRemoteCompletedPassCannotRestart`, `testRemoteNewLiquidityRestartsPass`, `testReconsiderZeroFundedContinuation` | None | Pass |
| 24 | Cross-org isolation in queue/settle | `PactTreasury` mappings keyed by `orgId` | Org A affecting Org B's queue, liquidity, or settlements | Separate `_orgAccounting[orgId]`, `_commitments[orgId]`, `_reconsiderationState[orgId]` | `testCrossOrganizationSettlementIsolation`, `testCrossOrganizationReconsiderationIsolation` | None | Pass |
| 25 | Arithmetic overflow & unit precision | `PactTreasury` (`solc 0.8.29`, `uint256`) | Silent wraparound or rounding drift | Checked Solidity 0.8.29 arithmetic on integer base units (`INV-010`) | `testFuzzDynamicFinancialJourney`, `invariant_aggregateAccountingEqualsSumOfOrgs` | None | Pass |

**Mandatory M2 Acceptance Gates (Not Implemented in M1):**
1. **`M107-OBS-01` (Gateway Provenance Authentication):** `PactTreasury` trusts `reactiveGateway` to supply authentic `sourceChainId`/`sourceContract` and action-specific remote governance authorization. M2 `PactDestinationReceiver` (`PactCallbackSecurity`) + `PactReactiveCoordinator` must enforce `CallbackProxy`, `reactiveSender`, `LogRecord` emitter authentication, and `executionId`/`payloadHash` replay protection before live M2 acceptance.
2. **`M107-OBS-02` (Live Callback Gas Calibration):** Cold-storage `reconsiderRemoteCommitments(orgId, 25)` consumed `1,356,173` gas locally (excluding M2 gateway overhead). M2 must benchmark full end-to-end callback gas on Base Sepolia before finalizing `CALLBACK_GAS_LIMIT`.
