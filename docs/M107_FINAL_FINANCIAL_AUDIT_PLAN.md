# Pact — M1.07 Final Financial Engine Audit & Execution Plan

Date: 2026-11-30  
Checkpoint: `1eb42148da096222f124c8fca36488fcfc02dc37` (`main` == `origin/main`)  
Status: M1.07 Authorized & In Progress (Plan Awaiting Independent Review)  
Scope: Local Financial Engine Final Acceptance Gate (No M2 implementation, no deployments, no spending)

---

## 1. Verified Repository Checkpoint
- **Branch / Commit:** `main` at `1eb42148da096222f124c8fca36488fcfc02dc37` (`origin/main` synchronized).
- **Production Baseline (unchanged since `c44adacb`):**
  - `contracts/src/core/PactTreasury.sol`: SHA256 `ec0905d4c507576158e15d07d92504b31ac33a69fab9c840140adfd4edeb1e07`, `18,692` B runtime (`5,884` B margin), `19,517` B initcode.
  - `contracts/src/core/PactOrganizationRegistry.sol`: SHA256 `1fddb7bd9ef308542c8200a8f15a4a15a97eddad2308583132b4ce2a777f0134`, `5,327` B runtime (`19,249` B margin).
  - `contracts/test/fixtures/TestUSDCFixture.sol`: SHA256 `93a95cf5197a16d74393980d191b217f8464bf4a5a04a367469bc7df80661262`.
- **M1.06 Closeout Evidence:** `193/193` tests passed (`10` suites, `0` failed, `0` skipped, exit code `0`), `180/180` elevated `10,001`-run fuzz tests, `344,064` multi-seed invariant calls (`0` reverts).

---

## 2. Applicable Approved Requirements
- **Functional:** `FR-001`–`FR-003`, `FR-005`–`FR-008`, `FR-010`–`FR-013`, `FR-016`, `FR-019` (M1 local scope); `FR-009`, `FR-014`, `FR-015`, `FR-017` (M2 Reactive boundary).
- **Security:** `SEC-001`–`SEC-015`, `SEC-019` (M1/M2 boundary).
- **Invariants:** `INV-001`–`INV-010`.
- **Product Generalization:** `PG-001`–`PG-014` (dynamic inputs, isolated orgs, repeatable journeys, no hardcoded limits).
- **Acceptance Tests (Local M1 Scope):** `AT-001`–`AT-015`, `AT-020`.

---

## 3. Requirement-to-Source Traceability

| Domain | Requirement / Invariant | Production Source (`PactOrganizationRegistry.sol` / `PactTreasury.sol`) |
|---|---|---|
| **A. Financial Correctness** | Org & aggregate accounting (`FR-002`, `FR-003`, `INV-001`, `INV-002`, `INV-009`, `SEC-001`) | `deposit`, `withdrawAvailable`, `availableFunds`, `getOrgAccounting`, `globalBalance`, `globalReserved`, `actualUsdcCustody`, `unallocatedUsdcCustody` |
| | Atomic reservations & unfunded queue (`FR-007`, `FR-008`, `SEC-002`) | `approveCommitment`, `computeCommitmentId`, `_enqueueUnfunded` |
| | Partial/complete settlement & exact deltas (`FR-010`, `FR-011`, `INV-004`, `SEC-010`, `SEC-014`) | `settleMilestone`, `settleRemoteMilestone`, `_settleMilestone`, `_transferExact`, `computeMilestoneId` |
| | Cancellation & unpaid release (`FR-012`, `INV-003`, `INV-005`) | `cancelCommitment`, `cancelRemoteCommitment`, `_cancelCommitment` (tombstones + `_unlinkUnfunded`) |
| | Bounded reconsideration (`FR-016`, `MAX_RECONSIDER_SCAN = 25`) | `reconsiderCommitments`, `reconsiderRemoteCommitments`, `_reconsiderCommitments`, `_notifyLiquidityAvailable` |
| **B. Security & Authorization** | Org RBAC & isolation (`FR-001`, `FR-019`, `SEC-004`, `INV-008`) | `PactOrganizationRegistry`: `createOrganization`, `grantRole`, `revokeRole`, `transferOrgAdmin`, `setOrganizationActive`, `configureOrigin` |
| | Governance & gateway auth (`FR-005`, `SEC-003`, `SEC-005`) | `setReactiveGateway` (one-time, contract-only, `protocolAdmin`), `LocalCallerCannotImpersonateRemoteOrigin`, `LocalOriginCallerMismatch`, `GatewayMustUseRemote*` |
| | Replay, conflict & terminal guards (`FR-013`, `SEC-008`, `SEC-009`, `SEC-011`) | `DuplicateCommitmentIgnored`/`ConflictingCommitment`, `DuplicateMilestoneIgnored`/`ConflictingMilestone`, `DuplicateCancellationIgnored`, `LateApprovalRejected`, `CommitmentAlreadyFinalized` |
| | Reentrancy, custody deficit & non-payable (`SEC-013`, `SEC-019`, `INV-007`) | `nonReentrant`, `_requireSolventCustody`, `custodyDeficit`, no `receive()`/`fallback()` |
| **C. Dynamic Behavior** | `PG-001`–`PG-014` | Parameterized `orgId`, `recipient`, `amount`, `proposalRef`, `milestoneSequence`; permissionless `createOrganization` |
| **D. M2 Reactive Boundary** | `TD-003`, `TD-004`, `TD-006`, `M104-01` | `PactTreasury` exposes `approveCommitment`, `settleRemoteMilestone`, `cancelRemoteCommitment`, `reconsiderRemoteCommitments`; **M2 gateway (`PactDestinationReceiver`) & coordinator (`PactReactiveCoordinator`) remain unimplemented** |

---

## 4. Requirement-to-Test Traceability
- **M0 Probes (`37` tests):** `PactOriginProbeTest` (`7`), `PactReactiveProbeTest` (`17`), `PactDestinationProbeTest` (`13`).
- **M1.02–M1.05 Unit & Fuzz (`143` tests):** `PactOrganizationRegistryTest` (`9`), `PactTreasuryCustodyTest` (`17`), `PactTreasuryReservationsTest` (`14`), `PactTreasurySettlementTest` (`25`), `PactTreasuryCancellationTest` (`78`).
- **M1.06 Stateful Invariants & Deterministic Adversarial (`13` tests):** `PactTreasuryInvariantTest` (`7` invariants × `256` runs × `64` depth across 3 seeds = `344,064` calls) + `PactTreasuryAdversarialTest` (`6` deterministic tests).

---

## 5. Existing Verification Coverage
- **Confirmed Facts:** `193/193` local Foundry tests pass (`180/180` elevated `10,001`-run fuzz); `PactTreasury` runtime `18,692` B (< `24,576` B EIP-170 limit).
- **Assumptions / Test Boundaries:** All financial tests use `TestUSDCFixture` on local EVM (`chainid 31337`), not live Base Sepolia USDC (`0x036CbD53842c5426634e7929541eC2318f3dCF7e`) or live Reactive Lasna callbacks.

---

## 6. Genuine Remaining Gaps (M1.07 Audit Targets)
1. **Static & Manual Security Audit of `PactTreasury.sol` and `PactOrganizationRegistry.sol`:** Line-by-line review of integer arithmetic, storage packing, event completeness, custom error consistency, `BASE_SEPOLIA` vs `31337` constructor guards, and `PactDestinationReceiver` M2 interface compatibility.
2. **M2 Interface & Gas Budget Readiness Check:** Measure exact local gas of `approveCommitment`, `settleRemoteMilestone`, `cancelRemoteCommitment`, and `reconsiderRemoteCommitments` (25-item max batch) to document baseline gas bounds for M2 `CALLBACK_GAS_LIMIT` sizing (without claiming M2 live gas).
3. **Documentation & Architecture Sync Check:** Verify `docs/FINANCIAL_ARCHITECTURE.md` matches the actual implemented `PactTreasury.sol` signatures (`MAX_RECONSIDER_SCAN = 25`, `settleRemoteMilestone`, `cancelRemoteCommitment`, `reconsiderRemoteCommitments`, `custodyDeficit`). *(Observed: `FINANCIAL_ARCHITECTURE.md` still references `MAX_RECONSIDER_SCAN = 20` and earlier draft function names `settleMilestone`/`reconsiderEligibleCommitments` — must be reconciled in M1.07!)*
4. **Pending M2–M6 Gates (Out of M1.07 implementation scope):** Live Reactive integration (`PactDestinationReceiver`, `PactReactiveCoordinator`, `PactGovernanceOrigin`), AI integration (M3), Frontend (M4), and live testnet demonstration (M5/M6).

---

## 7. Security and Financial Risks
- **R-M107-01 (Gas limit on max-batch remote reconsideration):** `reconsiderRemoteCommitments` scanning 25 items or funding multiple commitments in one callback could exceed a naive `1,000,000` callback gas limit on Base Sepolia; M1.07 must record local gas bounds and flag `CALLBACK_GAS_LIMIT` calibration as a mandatory M2 gate.
- **R-M107-02 (Gateway provenance trust boundary):** `PactTreasury` trusts `reactiveGateway` to supply authentic `sourceChainId` and `sourceContract` on `settleRemoteMilestone` and `cancelRemoteCommitment`; M2 `PactDestinationReceiver` must enforce `PactCallbackSecurity` + `executionId`/`payloadHash` binding (`M104-01`).
- **R-M107-03 (Documentation drift):** `FINANCIAL_ARCHITECTURE.md` function names/constants (`20` vs `25`) must match `PactTreasury.sol` before M2 developers consume them.

---

## 8. M2 Integration Readiness Assessment
- **Ready on Treasury Side:** `approveCommitment`, `settleRemoteMilestone`, `cancelRemoteCommitment`, `reconsiderRemoteCommitments`, canonical `computeCommitmentId` / `computeMilestoneId`, and `LiquidityAvailable` / `ReconsiderationContinuationRequired` events are implemented and locally verified.
- **Blocked Until M2:** Actual `PactGovernanceOrigin`, `PactReactiveCoordinator` (`requestCallbackV_1_0`, selector `0x6407b0c1`), `PactDestinationReceiver` (`PactCallbackSecurity`), live Base Sepolia USDC settlement, and live callback gas measurement.

---

## 9. Proposed Targeted M1.07 Verification
1. **Source-Level Audit:** Complete manual audit of `PactOrganizationRegistry.sol` (`250` lines), `PactTreasury.sol` (`1,668` lines), `IERC20Minimal.sol`, and `IPactOrganizationRegistry.sol` against `SEC-001`–`SEC-020` and `INV-001`–`INV-010`.
2. **Documentation Reconciliation:** Update `docs/FINANCIAL_ARCHITECTURE.md` to reflect exact implemented `PactTreasury.sol` interfaces, `MAX_RECONSIDER_SCAN = 25`, `custodyDeficit()`, and M1.04/M1.05 remote entry points.
3. **Gas & Size Audit:** Extract and record local gas profile for all M2-facing `PactTreasury` entry points from Foundry test output (`--gas-report`) without inventing new tests unless a genuine gap is found.
4. **Final M1 Audit Report & Evidence:** Produce `evidence/m1/m107-final-audit.md` (with SHA256 checksums, `193/193` regression confirmation, and `180/180` elevated fuzz confirmation).

---

## 10. Explicit M1.07 Acceptance Criteria
- Zero unresolved critical or high-severity defects in `PactTreasury.sol` and `PactOrganizationRegistry.sol`.
- All documentation (`FINANCIAL_ARCHITECTURE.md`, `CURRENT_STATUS.md`, `PROGRESS.md`, `PACT_MASTER_PLAN.md`) 100% consistent with implemented source and test evidence.
- Complete gas profile recorded for M2-facing entry points.
- `193/193` Foundry regression and contract sizes re-verified with zero failures/skips.
- Minimum internal acceptance score ≥ `95/100` (target `100/100`).

---

## 11. Evidence Requirements
- `evidence/m1/m107-final-audit.md` (audit findings, traceability, M2 readiness, gas report)
- `evidence/m1/m107-gas-report.txt` (observed `forge test --gas-report` output)
- `evidence/m1/m107-checksums.txt` (SHA256 of all production contracts and M1 evidence)

---

## 12. Remaining Limitations and Dependencies
- Local Foundry verification only; no live Base Sepolia USDC settlement or Reactive Lasna execution until M2.
- M0.15 external research, official competition cutoff verification, and Python test portability remain open in parallel.

---

## 13. Evidence-Based Preliminary Assessment
- **Preliminary M1.07 Readiness Assessment: 96/100** (reflecting strong verified `193/193` local test & `344,064`-call invariant coverage, with 4 points held pending the M1.07 manual source audit, `FINANCIAL_ARCHITECTURE.md` interface/constant reconciliation, and `--gas-report` capture).
