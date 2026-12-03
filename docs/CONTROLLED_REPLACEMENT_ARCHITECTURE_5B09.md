# Pact — Controlled Replacement Architecture (5B.09 proposal)

Status: **DESIGN ONLY — not approved for deployment**  
Date: 2026-12-01  
Predecessor: 5B.08 original callback failure, still unresolved.

## Scope and non-goals

Build a **new, separately identified** end-to-end validation deployment, without changing the existing Lasna coordinator, Base receiver, Base treasury, or the original pending execution. This is **not** a migration of existing treasury state, not a recovery of the old dispatch, and not permission to replay the original governance approval.

Original execution `0x5f714f314a9254b0795b7e3f232dff8919b885edfaf32c8e206fa12cf365beca` remains PENDING at 600000 stored gas. Original Base receiver authenticates old coordinator, and old treasury has a one-time gateway.

## Proposed topology

- **Lasna:** fresh `PactReactiveCoordinator` built from recovery branch, with 1200000 default governance callback gas and bounded retry gas override. A new coordinator has empty mirror state and must receive verified lifecycle/origin/scope synchronization.
- **Base Sepolia:** fresh `PactTreasury` and `PactDestinationReceiver` with the receiver constructed using the new coordinator address as immutable `authorizedReactive`. The new treasury must be configured exactly once with the new receiver as `reactiveGateway`.
- **Registry and governance origin:** reuse existing deployed registry/origin **only after** confirming compatibility of their current role, epoch, generation, event subscriptions, and replay protections. A new registry/origin is an alternative if reuse cannot safely establish a distinct approved test proposal; document cost and trust differences before choosing.
- **CallbackProxy:** use the supported deployed Reactive CallbackProxy, after verifying its chain-specific address and callback ABI from authoritative network documentation and existing on-chain receipts.
- **USDC:** use actual Base Sepolia USDC `0x036CbD53842c5426634e7929541eC2318f3dCF7e`; no simulated token activity can count as live acceptance.

## Initialization order — each step gated by independent evidence

1. Verify deployed chain IDs, contract code, owner/admin, registry, origin, proxy and token addresses; inspect balances and debt read-only.
2. Deploy new Base treasury with explicit admin and registry dependencies, then verify bytecode and initial empty accounting.
3. Determine fresh coordinator address and deploy it with correct immutable registry, treasury, origin and admin values; verify code and subscriptions. **Never assume CREATE nonce/address across chains.**
4. Deploy new Base receiver with the exact new coordinator address, supported CallbackProxy and new treasury address.
5. Configure new treasury's one-time gateway and new coordinator's one-time destination, after independently reading their current state.
6. Sync active organization, admin, epoch, origins and generation through supported authoritative events; verify mirror state and scope activation. Historical events may not be replayable; test fresh authorized events or explicit existing-org sync and avoid relying on old history.
7. Use a **new, distinct governance proposal reference** and validate its commitment ID and derived execution ID before sending it.
8. Ensure sufficient callback operational balance, reserve and zero debt. Estimate cost before requesting any funding authorization.
9. Submit one real approved governance event; verify new Lasna dispatch, CallbackProxy delivery, receiver acknowledgment, new treasury commitment state and completed Lasna lineage.
10. Run one safe duplicate/replay check without a second financial effect. Do not intentionally trigger fee-bearing duplicates without user approval.

## Invariants

- New receiver only accepts CallbackProxy as `msg.sender` and the new coordinator as `reactiveSender`.
- New treasury only accepts its configured gateway or legitimate local origin with role and origin identity checks; never use `vm.prank` or state overrides as live evidence.
- Organization must be active and admin/epoch/origin generation current at execution.
- Execution ID and payload hash must be stable across retries; conflicting payloads rejected.
- Repeated identical approval must not increase reserved balance or change recipient, amount or commitment ID.
- Cancellation tombstone must block late funding.
- New proposal reference must differ from original `0xfec10eb1d6a60d732d8282349abf3c6b687f87116150a0716abeaaafc9909a40`.
- The old pending execution must never be presented as acknowledged by success in the new deployment.
- Successful CallbackProxy **outer** receipt alone does not prove success; require receiver ack event, treasury state and coordinator lineage closure.

## Test plan — before live authorization

**Unit and integration tests**: deploy all fresh contracts in deterministic local environments; verify constructor dependencies, one-time gateway/destination, wrong sender, wrong proxy, stale epoch/generation, wrong origin, duplicate/conflicting approvals, cancellation races, retry gas bounds, retry cooldown and exhaustion.

**Historical Base fork**: reproduce original OOG at 600000 and successful receiver + treasury state at 1200000 for an otherwise equivalent authenticated payload. Demonstrate receiver's idempotency and no double reservation. Record fork block, RPC, commands, logs, gas and state.

**Lasna fork / network simulation**: verify actual network-compatible subscription, callback request and acknowledgment flow as far as available. Local mock SYSTEM tests are useful for logic but **do not prove live Reactive integration**. If a Lasna fork cannot reproduce SYSTEM behavior, document the gap; do not mark the live gate passed.

**Deployment rehearsal**: scripted dry-run with no broadcast, chain assertions, address/role/epoch checks, explicit funding caps, revert-on-mismatch, and evidence artifacts. No `--broadcast` until explicit user approval.

## Open engineering questions

1. Can the existing registry and origin be safely reused by the new coordinator while producing a distinct, current-scope event? Confirm role and epoch synchronization on chain.
2. Is the deployed Base CallbackProxy address and ABI compatible with the fresh receiver? Confirm from source and authoritative network documentation.
3. Is 1200000 gas adequate under current Base state, not merely at the historical fork block?
4. What are the minimum testnet balances, expected fee exposure and operational reserve? Estimate without spending.
5. What is the safe documented lifecycle of the old coordinator and its remaining REACT balance? Do not attempt withdrawals or abandonment without review.

## Acceptance gate

- Full suite green, targeted negative cases green, fork evidence captured.
- Architecture reviewed for sender identity, gateway, replay and solvency invariants.
- Read-only preflight shows correct chain and all required authority.
- Cost and deployment list disclosed, with explicit approval for each live spend.
- New real governance event produces new Lasna dispatch, actual CallbackProxy execution, Base receiver ack, treasury commitment and Lasna completed lineage.
- Old 5B.08 remains OPEN and its pending execution is documented independently. New success must be labeled 5B.09 (or another separately approved milestone), never retroactively closing 5B.08.


## 2026-12-01 — Local integration regression checkpoint

- User-executed Foundry full regression: **281 passed, 0 failed, 0 skipped, 21 suites** (reported run 24.32 seconds).
- New `testLocalDispatchReceiverTreasuryAckRoundTrip` passed separately and in the full suite. It exercises coordinator dispatch, proxy-sender substitution, receiver authentication, treasury approval of a 20 USDC **unfunded** commitment, emitted acknowledgment, and coordinator lineage completion.
- This is **local simulation of Reactive SYSTEM and callback proxy delivery**, with fixture token code; it does not establish live Lasna-to-Base delivery, actual callback gas sufficiency, live USDC movement, or recovery of the original pending 5B.08 dispatch.
- **Local integration gate: PASS. Deployment gate: NOT APPROVED. Overall 5B.09: OPEN.** Existing design-only/no-spending constraints remain in force.
- Next action: review deployment architecture, current chain state, and independent authorization before any live deployment or transaction. No funding or deployment was performed in this checkpoint.

## 2026-12-01 — User-run expanded read-only preflight

- Script: `bash scripts/preflight-5b09-readonly.sh` on recovery branch; user supplied successful complete output.
- Chain identities: Base Sepolia 84532, Lasna 5318007; code present at existing Base treasury, origin, receiver, proxy, registry, USDC and Lasna coordinator.
- Existing immutable/configured links verified: coordinator destination and origin; receiver authorizedReactive, registry, serviceProvider (callback proxy), treasury; treasury registry and reactiveGateway.
- Organization `0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3`: active, admin `0x3c771501BD95e96e8d68d2C2df66F828A120B52e`, epoch 1, Base origin generation 1 and authorization true.
- Old Lasna coordinator still uses 600000 default callback gas, lineageCompleted false, outstandingDebt 0. Old Base treasury commitment remains absent (zero record). Old dispatch still PENDING (status 1, zero retries).
- **Existing-deployment read-only baseline: PASS. Fresh replacement reuse/synchronization: NOT PROVEN. Live execution: NOT PROVEN.** No transactions or funds spent.
- Next engineering gate: verify event subscriptions and fresh-scope synchronization for a new coordinator, verify current governance-origin authorization and proposal uniqueness, then prepare a no-broadcast deployment rehearsal and cost estimate; obtain explicit approval before any live write.

## 2026-12-01 — Source-level synchronization review (no transactions)

- Fresh coordinator constructor subscribes to Base registry lifecycle, origin configuration and remote scope authorization events, Base origin ExistingOrgSynced, and treasury reconsideration events; it does **not** import existing registry state.
- Registry `configureOrigin` emits `OriginConfigurationSnapshot` even for identical configuration, while retaining generation if unchanged. This is a potential authorized event-based replay path for current origin configuration, **not yet tested against a fresh coordinator**.
- Coordinator handles `ExistingOrgSynced` from its configured Base origin to populate lifecycle state; this depends on a valid, newly emitted event and correct origin authorization. Historical log replay is not assumed.
- Coordinator only subscribes to origin-specific governance events after it processes current `OriginConfigurationSnapshot`. Ordering matters: lifecycle -> origin configuration -> scope authorization/activation -> new governance approval.
- The existing Base org is active at epoch 1 and Base origin generation 1 per user-run preflight, but these values have **not** been observed in a fresh coordinator mirror.
- **Blocking risk:** a fresh coordinator cannot safely process approval solely from constructor subscriptions; test and document an authorized fresh-event bootstrap sequence, including whether the Base origin's existing-org sync method is callable under current roles. Never invoke a write without approval.
- **Next gate:** local fork/test of authorized event-based bootstrap and read-only inspection of deployed Base origin access controls; then prepare no-broadcast rehearsal and fee estimate. Deployment and spending remain unapproved.

## 2026-12-01 — Fresh coordinator bootstrap regression checkpoint

- User-executed Foundry full suite: **282 passed, 0 failed, 0 skipped across 21 suites** (reported 26.39 seconds).
- Added `testFreshCoordinatorBootstrapsExistingOrgFromNewEvents` in commit `67445f2`; local test simulates Reactive SYSTEM delivery of actual newly emitted `ExistingOrgSynced` and identical `OriginConfigurationSnapshot` events, checking active/admin/epoch mirror, unchanged origin generation and subscription.
- **Local lifecycle/origin bootstrap gate: PASS.** This does not establish live subscription/event delivery, new scope authorization/activation, fresh governance approval, or deployed gas sufficiency.
- **Next gate:** test fresh-coordinator scope authorization and activation from newly emitted authoritative events, including negative ordering cases. No deployment or spending approved.

## 2026-12-01 — Fresh coordinator remote authorization regression checkpoint

- User-executed Foundry full regression: **283 passed, 0 failed, 0 skipped, 21 suites** (reported 20.52 seconds).
- New `testFreshCoordinatorRemoteScopeAuthorizationActivation` verifies locally simulated new lifecycle and origin events, rejects unsolicited activation, consumes newly emitted registry remote authorization, and acknowledges remote activation for the fresh coordinator.
- **Local remote authorization and activation gate: PASS.** Simulated SYSTEM log delivery is not evidence of live Reactive event delivery or callback execution. The new test does not itself establish stale-generation rejection, replacement receiver compatibility, or live USDC movement.
- **Next gate:** fresh-coordinator new-proposal approval -> callback proxy -> fresh receiver -> fresh treasury -> acknowledgment, with explicit rejection of old coordinator/receiver lineage and proof of non-replay. No deployment, funding or other live write authorized.

## 2026-12-01 — Fresh replacement callback round-trip checkpoint

- User-executed Foundry full regression: **284 passed, 0 failed, 0 skipped across 21 suites** (reported 20.15 seconds).
- `testFreshCoordinatorNewApprovalReceiverTreasuryAckRoundTrip` (commit `b551ec8`) passes in the full regression. Local test exercises fresh coordinator, separate receiver/treasury, newly constructed approval event, simulated callback proxy substitution, treasury approval and acknowledgment; asserts original coordinator does not mark new execution completed.
- **Local replacement callback integration gate: PASS.** Test uses local SYSTEM simulation and USDC fixture, not a live Reactive callback or live token transfer. The test does not independently prove historic execution replay protection or live subscriptions.
- **Remaining gates:** adversarial replay and authority-boundary tests; fresh-coordinator live subscription and event delivery evidence; live callback gas sufficiency; explicit deployment/funding approval before any writes. Original pending 5B.08 execution remains unresolved.

## 2026-12-01 — Replacement callback adversarial regression checkpoint

- User-executed full Foundry regression after test payload memory isolation fix `a48c8c4`: **284 passed, 0 failed, 0 skipped across 21 suites** (17.84 seconds reported).
- Extended `testFreshCoordinatorNewApprovalReceiverTreasuryAckRoundTrip` now passes with local assertions that old coordinator sender and direct proxy bypass are rejected, altered callback fails, and exact duplicate is idempotent without changing treasury approval.
- Previous targeted test failed due to aliasing the mutable callback byte array in the test harness; corrected by `abi.encodePacked(delivered)` independent copy. No production contract change was needed for that fix.
- **Local callback-authentication and duplicate-idempotence gate: PASS.** Historical execution replay, stale authority across epoch/generation changes, and real network callback delivery remain separate gates. No deployment or funding authorized.

## 2026-12-01 — Stale authority regression checkpoint

- User-executed full Foundry regression after commit `c0d0a03`: **284 passed, 0 failed, 0 skipped across 21 suites** (19.05 seconds reported).
- Extended fresh replacement integration test locally verifies rejection of callbacks after origin revocation, after origin reactivation with generation advanced to 3, and after organization deactivation/reactivation with epoch advanced to 3. Previously approved treasury record remains unchanged.
- **Local stale-authority callback gate: PASS.** This does not prove rejection of old governance logs delivered to a newly deployed coordinator or live Reactive subscription correctness. Historical governance event replay and live network evidence remain open. No deployment/funding authorized.

## 2026-12-01 — Historical governance approval replay characterization

- User-executed targeted Foundry test after commit `aee35e1`: **1 passed, 0 failed, 0 skipped** (`testFreshCoordinatorNewApprovalReceiverTreasuryAckRoundTrip`). Full 284-test regression has **not** been rerun against this commit.
- The test intentionally supplies a synthetic historical-style `OriginCommitmentApproved` log with an otherwise valid epoch/generation/activated scope to a newly initialized coordinator. The coordinator creates a pending dispatch. **This is a reproduced local migration replay gap, not a successful security defense or evidence of live network replay.**
- Deployment gate **BLOCKED** until a verified pre-migration event exclusion boundary or equivalent on-chain replay protection exists, with regression tests demonstrating rejection of historical approvals and acceptance of genuinely new approvals. No deployment/funding authorized.

## 2026-12-01 — Migration cutoff regression checkpoint

- User-executed full Foundry regression after test fixture block-number correction `34e98ff`: **284 passed, 0 failed, 0 skipped across 21 suites** (20.13 seconds reported). The excerpt also reports one suite with 78 passing tests.
- `lockMigrationCutoffs` locally rejects synthetic governance approval with `LogRecord.blockNumber=880` when Ethereum Sepolia minimum is 900, while new approval at block 905 proceeds through replacement coordinator/receiver/treasury acknowledgment. One-way lock reconfiguration is rejected.
- **Configured migration-cutoff gate: PASS locally.** **Unconfigured coordinator fail-closed behavior: NOT YET ENFORCED**; `migrationCutoffsLocked` is false immediately after deployment and `_handleOriginEvent` currently skips the cutoff guard in that state. This is a deployment-critical follow-up. Actual chain cutoff heights, network subscription semantics, and real delivery remain unverified. No deployment/funding authorized.

## 2026-12-01 — Fail-closed migration regression checkpoint

- User-executed full Foundry regression after commits `f29f484` and `87485f1`: **284 passed, 0 failed, 0 skipped across 21 suites** (27.55 seconds reported).
- Governance event processing locally rejects pre-lock approvals (`MigrationCutoffsNotLocked`), rejects historical approval logs below configured chain block minimum, and allows new approval logs above minimum. Existing lifecycle and scope bootstrap tests remain passing.
- **Fail-closed local migration boundary gate: PASS.** Actual verified finalized source-chain cutoff selection, Reactive subscription event-delivery semantics, live callback gas and end-to-end execution, and a safe authorized deployment sequence remain OPEN. No live deployment, transaction or funding authorized.

## 2026-12-01 — Read-only migration readiness audit (pending execution)

- Updated `scripts/preflight-5b09-readonly.sh` to observe current Base Sepolia and Lasna tip heights and optionally Ethereum Sepolia (`ETHEREUM_RPC`) and Unichain Sepolia (`UNICHAIN_RPC`). Each optional RPC must match its expected chain ID. These are observations, **not approved migration cutoffs**.
- **Required safe sequence:** select and independently verify per-source-chain finalized migration boundaries; confirm that no new governance approvals can fall below those boundaries; deploy/configure a fresh coordinator in a fail-closed state; synchronize lifecycle/origin/remote authorization while governance is blocked; lock all three cutoffs; then permit only new authorized governance actions. Every transition needs separate evidence and authorization.
- **Risk requiring further analysis:** event ordering and delayed delivery can cause a governance event emitted after a selected boundary to arrive before the coordinator is ready; a cutoff alone cannot guarantee delivery or prevent missed events. Investigate subscription start semantics, source-chain finality, and explicit migration freeze/unfreeze operational controls before deployment.
- **Risk requiring further analysis:** the existing coordinator accepts scope bootstrap events before cutoff lock; stale bootstrap event ordering and mirror rollback need adversarial verification. No live deployment/funding authorized.
- Preflight update is committed but **has not been run against RPCs in this checkpoint**. Do not infer fresh live network status from the script alone.

## 2026-12-01 — Four-chain read-only RPC verification

User-executed `bash scripts/preflight-5b09-readonly.sh` with `ETHEREUM_RPC=https://ethereum-sepolia-rpc.publicnode.com` and `UNICHAIN_RPC=https://sepolia.unichain.org` completed with `PASS: read-only baseline complete`.

| Chain | Expected chain ID | Observed RPC tip (not finalized cutoff) |
|---|---:|---:|
| Base Sepolia | 84532 | 66177202 |
| Ethereum Sepolia | 11155111 | 12252492 |
| Unichain Sepolia | 1301 | 69304887 |
| Reactive Lasna | 5318007 | 9721813 |

Original Base and Lasna bytecode and immutable/one-time cross-contract links passed. Base origin `syncExistingOrg` `eth_call` returned `0x` (read-only, no emitted on-chain event). Original Lasna governance gas remains 600000, `lineageCompleted` false, `outstandingDebt` zero; original treasury commitment returned empty/default fields. This verifies existing state only, **not** a replacement coordinator or successful callback. Outstanding: finalized source-chain boundaries, Reactive subscription start/backfill ordering, stale bootstrap protection, and authorized deployment/real callback evidence. No signing or spending authorized.

## 2026-12-01 — Bootstrap ordering threat: first-seen same-epoch snapshot

Code inspection found that `_applyLifecycleSnapshot` accepts the first nonzero epoch for a fresh coordinator. If an older valid lifecycle snapshot arrives first, a later contradictory snapshot at the **same epoch** is ignored as a conflict. The later snapshot does not repair the first-seen administrator/active state. The origin configuration handler similarly treats conflicting same-generation snapshots as ignored. These are **ordering/initialization risks**, not proof of malicious forgery or of Reactive backfill behavior.

Characterization test `testFreshCoordinatorSameEpochBootstrapFirstSeenConflictIsNotReconciled` added in commit `5e69ee7` to show the first-seen risk; it has **not yet been executed**. A passing characterization test is evidence of the hazard, not a security fix.

**Gate remains blocked:** determine actual subscription replay/start ordering and whether fresh authoritative lifecycle snapshots can be distinguished from historical snapshots. Do not approve live replacement on the basis of the governance cutoff alone. Consider verified source-block boundaries applied to lifecycle/bootstrap events and a coordinated, auditable snapshot activation protocol; preserve out-of-order reconciliation for genuinely new higher epochs. No deployment or spending authorized.

## 2026-12-01 — User-verified full regression after bootstrap cutoff change

User executed `forge test` in `/tmp/pact-recovery-test/contracts` after commits `7955d2b`, `4f95226`, and `d2b405e`. Reported Foundry summary: **21 suites; 286 passed, 0 failed, 0 skipped** (27.90 seconds wall time). Targeted bootstrap boundary and fresh-coordinator approval/receiver/treasury/ack tests also passed separately. This confirms local regression only. The characterization test for conflicting same-epoch snapshots still demonstrates an ordering hazard above cutoff. Source-chain finality/cutoff selection, subscription delivery semantics, and real live callback evidence remain unverified; milestone 5B.09 stays OPEN and deployment/spending remain blocked.

## 2026-12-01 — Lifecycle-conflict quarantine regression

User reports `forge test` following commits `fea96ab` and `dde2bbd`: **21 suites, 286 passed, 0 failed, 0 skipped** (26.73 seconds wall time). This supports a clean local regression after adding lifecycle-conflict quarantine and the higher-epoch recovery assertion. The same-epoch first-seen characterization remains a known ordering hazard, and this test count does not establish that all dispatch and authorization paths are blocked during quarantine. Review every path before approving security closure. Live replacement, finality boundary, and Reactive delivery evidence remain unverified. **5B.09 OPEN; no deployment or spending authorized.**

## 2026-12-01 — Quarantine path regression and fixture inspection

User executed `forge test` after commits `c499a30` and `85830e7`: **21 suites, 286 passed, 0 failed, 0 skipped**, 27.11 seconds wall time. Source inspection confirms the adversarial treasury test uses the coordinator's exact `LiquidityAvailable(bytes32,uint256)` topic and the treasury address, and expects `LifecycleAuthorityConflict(orgId)` after a same-epoch conflict. The guard precedes dispatch in `_handleTreasuryEvent`. This is local synthetic-event evidence only, not real Reactive delivery. Additional review remains for callback acknowledgment and pending remote scope activation semantics, as well as whether same-epoch contradictory lifecycle logs are reachable from the authoritative source. 5B.09 remains OPEN; no spending/deployment authorized.

## 2026-12-01 — Scope quarantine fixture correction verified

After commit `bd6996f` corrected the fresh-coordinator test to authenticate its Base origin via `OriginConfigurationSnapshot`, the user ran the full Foundry suite: **21 suites, 286 passed, 0 failed, 0 skipped**, 27.96 seconds wall time. The preceding `UnauthorizedOrigin` failure in `testFreshCoordinatorSameEpochBootstrapFirstSeenConflictIsNotReconciled` is no longer reported. This validates the local regression after the scope-quarantine changes, not real source-log ordering or live delivery. Remaining: verify source-reachable same-epoch conflicts, migration cutoffs and finality, real Reactive subscription/callback behavior. **5B.09 OPEN; no deployment, signing, or spending authorized.**

## 2026-12-01 — Source-reachability review of same-epoch lifecycle conflict

Inspected `contracts/src/core/PactOrganizationRegistry.sol` and `contracts/src/origin/PactGovernanceOrigin.sol` on this branch. The registry's `createOrganization` initializes epoch 1 and emits a snapshot. `transferOrgAdmin` increments the epoch before emitting its lifecycle snapshot; `setOrganizationActive` also increments the epoch on state change. `PactGovernanceOrigin.syncExistingOrg(orgId)` reads `getOrganization(orgId)` and `orgEpoch(orgId)` from the registry and emits `ExistingOrgSynced` from those values. Thus two honest source snapshots for the same organization and epoch should not disagree on admin/active under ordinary sequential finalized chain execution. The existing contradictory same-epoch synthetic test is **defense-in-depth characterization**, not proof of a source-reachable live exploit. Reorganizations, authenticated-log ordering, and cross-source finality remain outside that test's coverage. Preserve the quarantine protections but do not misstate exploitability. Next acceptance gate: establish finalized migration cutoffs and real Reactive delivery/subscription behavior, including how bootstrap events above cutoff are emitted and consumed. **5B.09 OPEN; no deployment, signing, or spending authorized.**

### Historical Base Sepolia organization-creation receipt (read-only, 2026-12-02)

User-executed `cast receipt` for Base Sepolia transaction `0xf49aa2492c86ab2af2e81c62940495d321dd8702b8e79844ad37fa0957d96833` returned `status=1`, block `66084384`, block hash `0x7887f93718b0437980dc3a808bb5f1a36eefd2ab632e97bb26fc9b01daaf8755`, registry `0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e`, and four logs for organization `0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3`. Compared receipt topics with the registry source declarations and the user's `cast sig-event` outputs: log 0 `OrganizationCreated` (`0x3e593b27...`); log 1 `RoleGranted(bytes32,address,uint8,address)` (source `emit RoleGranted(orgId, initialAdmin, OrgRole.ORG_ADMIN, msg.sender)`; topic `0xb3010ba2...`); log 2 `OrgEpochUpdated` (`0xe1b3f07c...`, epoch 1); log 3 `OrgLifecycleSnapshot` (`0x9363bb7d...`, epoch 1, active true, initial admin `0x3c771501BD95e96e8d68d2C2df66F828A120B52e`). The checked `OriginConfigurationSnapshot` signature `0xf974d0ca...` was not among these four logs; this does not establish whether a separate origin configuration occurred later. Recent 500- and 5000-block searches yielded zero matching organization logs and were not exhaustive historical replay. This receipt is source-chain emission evidence only: **no proof of Reactive ingestion, subscription replay, callback success, migration cutoff approval, or replacement deployment**. 5B.09 remains OPEN; no spending or deployment authorized.

### 2026-12-02 — Network readiness and capped execution gate

`python3 scripts/replacement-readiness.py` is a read-only observer. It requires Foundry `cast`, queries Base and Lasna chain identities, latest and finalized block hashes, system and callback-proxy fee settings, and optionally the new coordinator's active filter entries through `rnk_getFilters`. Set `PACT_COORDINATOR_ADDRESS` and `PACT_TREASURY_ADDRESS` after deployment to check all six startup event subscriptions by emitter and topic; set `PACT_RECEIVER_ADDRESS` after destination configuration to check the acknowledgment event subscription. Organization-specific governance subscriptions are added only after an authoritative scope sync and must be checked separately before approval. Filter presence alone does not establish historical backfill, delivery order, or callback success. An unsupported finalized tag fails the check rather than silently using a tip height.

**Before an authorization request**, record a dated preflight output, verified source-chain migration freeze and finalized boundaries for Base, Ethereum and Unichain, the intended first new proposal reference, expected subscription topics, deployer balances, dry-run gas for each deployment/configuration/funding action, current gas prices and fee coefficients, a single-attempt callback ceiling, and a maximum total amount in Base ETH, Lasna REACT and Base testnet USDC. The source-chain cutoffs must exclude old approvals and admit only a newly emitted approved event. No amounts or cutoff heights are approved in this document. Stop if any estimate, fee, debt, filter, authority or chain identity differs from the reviewed record. A failed attempt is charged; any retry needs a separate decision within the cap.

### 2026-12-02 — User-run network and balance observations

The user ran the read-only readiness script against `https://base-sepolia-rpc.publicnode.com` and `https://lasna-rpc.rnk.dev`. It returned Base chain 84532, tip 66,614,468, finalized block 66,608,744 (`0xc89abc4ffa9c6352bfdca3cf7572a6382e16e7d264be87b9dc3fd568510bf5f2`); Lasna chain 5318007, tip 9,802,334, finalized block 9,802,332 (`0x3e687c52f0c73588f4dcdb93fcbb7659c624fe20cc6c794f057288eaca7bc49b`). The script checked each finalized hash by height. Earlier Lasna output had a finalized height above the observed tip and was discarded. These observations are not migration cutoff approval.

Current reported fee settings: Lasna system coefficient 1000/1000, extra gas 100,000, max charge gas 50,000; Base callback proxy coefficient 1100/1000, extra gas 80,000, max charge gas 50,000. User-run `cast gas-price` returned 6,000,000 wei on Base and 112,000,000,000 wei on Lasna. The public deployer `0x3c771501BD95e96e8d68d2C2df66F828A120B52e` held 1.298872408366736841 Base ETH and 7.784223999997864316 Lasna REACT at that check. At those transient prices and fee settings, a 1,200,000-gas callback would cost approximately `6,000,000 * 1.1 * (1,200,000 + 80,000) = 8,448,000,000,000 wei` (0.000008448 ETH); a 900,000-gas Lasna reaction would cost `112,000,000,000 * (900,000 + 100,000) = 112,000,000,000,000,000 wei` (0.112 REACT). These are illustrative single-transaction charges, not deploy gas, reserves, funding targets or approved caps. Re-estimate at execution time. Seven local uncommitted `evidence/recovery/*.txt` files contain the deployment and safety estimates and have not yet been inspected here.
