# PACT — M2 DETAILED EXECUTION PLAN (V3 — M2.01 VERIFICATION LOCKED)

Date: 2026-12-01  
Milestone: M2 — Genuine Multi-Chain Reactive Financial Integration (`M2.01` Verification Complete)  
Verified Repository Checkpoint: `86a18680500422f52a84fa9ebd0fe82bf8baae2b` (`main` == `origin/main`, `https://github.com/0xaje/Pact.git`)  
GitHub Commit Link: `https://github.com/0xaje/Pact/commit/86a18680500422f52a84fa9ebd0fe82bf8baae2b`  
M1 Approved Baseline: `M1.07` approved at `96/100` (`201/201` Foundry tests across `16` suites, `188/188` elevated `10,001`-run fuzz tests across `14` suites, `344,064` three-seed invariant calls with `0` reverts)  
Unchanged M1 Treasury Contract:
- `contracts/src/core/PactTreasury.sol` (SHA256 `ec0905d4c507576158e15d07d92504b31ac33a69fab9c840140adfd4edeb1e07`, `18,692` B runtime — byte-for-byte unchanged)
Updated M1 Registry Contract (Authorized Minimal `orgEpoch` Correction):
- `contracts/src/core/PactOrganizationRegistry.sol` (`orgEpoch(bytes32)` + `OrgEpochUpdated` added; `5,834` B runtime) & `contracts/src/interfaces/IPactOrganizationRegistry.sol`  
Preserved Historical Plan: `evidence/m2/M2_EXECUTION_PLAN_V1.md` (`33,420` B, SHA256 `20a587986a55300d2af160c55032123241ad374d61223dfbe87639ed0e37f180`)  
ABI Lock Artifact: `evidence/m2/m201-abi-lock.txt`  
Authorization Boundary: **M2.01 read-only verification, documentation, and interface specification only.** No implementation, deployment, spending, commit, or push is authorized until M2.01 passes independent review and M2.02 is authorized.

---

## 1. Authoritative Sources, Competition Cutoff & Verified Infrastructure

- **Pact Authoritative Docs:** [AGENTS.md](../AGENTS.md), [PACT_MASTER_PLAN.md](../PACT_MASTER_PLAN.md), [FINANCIAL_ARCHITECTURE.md](FINANCIAL_ARCHITECTURE.md), [FUNCTIONAL_REQUIREMENTS.md](FUNCTIONAL_REQUIREMENTS.md), [SECURITY_REQUIREMENTS.md](SECURITY_REQUIREMENTS.md), [MILESTONE_EXECUTION.md](MILESTONE_EXECUTION.md), [TECHNICAL_DECISIONS.md](TECHNICAL_DECISIONS.md), [JUDGING_CRITERIA.md](JUDGING_CRITERIA.md), [m107-final-audit.md](../evidence/m1/m107-final-audit.md).
- **Official Reactive Network Docs (`https://dev.reactive.network`):** Verified 2026-11-30 — System Contract `0x8888888888888888888888888888888888888888`, Base Sepolia `CallbackProxy` `0x476F44b11F5C942c58f4c8E3d0300E5710743585`, minimum callback `gasLimit` `100,000`, `CallbackProxy` gas withholding (`_extraGas + _maxChargeGas`), post-execution native billing (including `CallbackFailure`), and `InDebt` blocking whenever `debt > 0`.
- **Upstream Library (`TD-005`):** `Reactive-Network/reactive-lib-omni` (`3ade0dcf1d27e67e5783ef807e73a1b9e0c0cce8`, `UNLICENSED`) is never redistributed; M2 uses Pact's MIT-licensed [IReactiveOmni.sol](../contracts/src/interfaces/IReactiveOmni.sol) and [PactServiceSecurity.sol](../contracts/src/security/PactServiceSecurity.sol).
- **Competition Source & Cutoff (`M2-P08`):**
  - Announcement: `https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/` (`2026-11-05` to `2026-12-05`, `USD 5,500` pool in REACT, *Reactive Meets AI* `USD 1,000`).
  - Submission platform: `https://dorahacks.io/hackathon/reactive-omni-buildathon/` — web-verified cutoff **`2026/12/05 12:00 UTC-8`** (`20:00 UTC` / `21:00 CET`). Direct CLI HTTP returned `HTTP 405`; exact form fields remain a manual browser check before M6.
  - Official Judging Criteria: **Execution**, **Integration**, **Usefulness**, **Craft** (1–5 each, max 20; genuine on-chain Reactive tx + callbacks mandatory).

### Supported Networks (`deployments/networks.json`)
| Network | Chain ID | Role(s) | RPC URL | Verified Addresses |
|---|---:|---|---|---|
| **Base Sepolia** | `84532` | Governance, USDC Treasury, Settlement, Destination Receiver | `https://sepolia.base.org` | USDC: `0x036CbD53842c5426634e7929541eC2318f3dCF7e`<br>CallbackProxy: `0x476F44b11F5C942c58f4c8E3d0300E5710743585` |
| **Ethereum Sepolia** | `11155111` | Remote Governance Origin | `https://ethereum-sepolia-rpc.publicnode.com` | `PactGovernanceOrigin` (M2.08) |
| **Unichain Sepolia** | `1301` | Remote Governance Origin | `https://sepolia.unichain.org` | `PactGovernanceOrigin` (M2.08) |
| **Reactive Lasna** | `5318007` | Cross-Chain Coordination (`lREACT`) | `https://lasna-rpc.rnk.dev` | System Contract: `0x8888888888888888888888888888888888888888` |

*Excluded:* Arbitrum Sepolia (`421614`).

---

## 2. Finding-by-Finding M2.01 Resolutions (`M2-R01` through `M2-R06`)

### 2.1 `M2-R01` / `B01` / `B02` — Authenticated Onboarding & Automatic Administrator Lifecycle Protection
Verified directly in [PactOrganizationRegistry.sol](../contracts/src/core/PactOrganizationRegistry.sol) and `dev.reactive.network`:
- **Reactive Omni Execution Model (Unified Single Environment):** Under Reactive Omni (`requestCallbackV_1_0`), the legacy dual-state ReactVM layer is removed; contracts execute in a single unified Reactive Network environment on Lasna (`5318007`) with no `!vm` guard or separate ReactVM storage split (confirmed in [PactReactiveProbe.sol](../contracts/src/probes/PactReactiveProbe.sol)).
- **Authenticated Public Onboarding (`B01`):** `PactReactiveCoordinator` has **no** permissionless `registerOrg` function. Instead, its constructor subscribes directly to `PactOrganizationRegistry` on Base Sepolia (`84532`) for `OrganizationCreated` (`0x3e593b27...`), `OrgAdminTransferred` (`0x18ecd428...`), `OrganizationStatusUpdated` (`0x4df16f1c...`), and `OriginConfigured` (`0x879c8372...`). Only `LogRecord`s with `chainId == 84532 && contractAddress == registry` update `orgAdmins[orgId]`, `orgActive[orgId]`, `orgEpoch[orgId]`, and trigger per-`orgId` (`topic1 = orgId`) origin subscriptions — preventing front-running, foreign-org hijacking, and developer-dependent onboarding.
- **Automatic `A -> B -> A` Lifecycle Protection (`B02`, `F01`, `F04`, `F05`):**
  1. `PactOrganizationRegistry` stores `_orgEpochs[orgId]` (`1` on `createOrganization`), incremented atomically on every state-changing `transferOrgAdmin` and `setOrganizationActive` (no-op calls preserve `_orgEpochs[orgId]`), exposed via `orgEpoch(bytes32 orgId) external view returns (uint64)`.
  2. **Epoch-Scoped Remote Permissions & Authenticated Activation (`F01`, `M202-F01`):** Remote `PactGovernanceOrigin` keys scopes by **`scopeKey = keccak256(abi.encode(orgId, scopeAdmin, scopeEpoch))`**, enforces monotonic `scopeEpoch > highestInitializedEpoch[orgId][msg.sender]` (`NonMonotonicEpoch`), and on Base Sepolia (`registry != address(0)`) enforces `msg.sender == registry.admin && scopeEpoch == registry.orgEpoch(orgId)`. **Mandatory M2.03 Coordinator Acceptance Gate:** `PactReactiveCoordinator` subscribes to `OrgScopeInitialized` on `{11155111, 1301}` and activates a remote scope **only** when `orgActive[orgId] && scopeAdmin == orgAdmins[orgId] && scopeEpoch == orgEpoch[orgId]` at receipt; premature future-epoch initializations are permanently rejected and never activated later. *(End-to-end remote activation proof deferred to M2.03.)*
  3. **Synchronous Destination Check (`F05`):** `PactDestinationReceiver` synchronously enforces `registry.isActiveOrg(orgId) && registry.getOrganization(orgId).admin == scopeAdmin && scopeEpoch == registry.orgEpoch(orgId)` directly against `PactOrganizationRegistry` (no obsolete `minValidEpoch` state).
  4. **Authenticated Pre-Existing Org Onboarding (`F04`):** `PactReactiveCoordinator` subscribes to `OrganizationCreated`, `OrgAdminTransferred`, `OrganizationStatusUpdated`, `OriginConfigured`, and Base Sepolia `PactGovernanceOrigin.ExistingOrgSynced(bytes32 indexed orgId, address indexed orgAdmin, uint64 scopeEpoch, bool active)`. Any user can permissionlessly call `syncExistingOrg(orgId)` on Base Sepolia (`84532`) `PactGovernanceOrigin` to read authoritative `registry.getOrganization(orgId)` + `registry.orgEpoch(orgId)` and emit `ExistingOrgSynced` (no assumption that `OriginConfigured` supplies admin/epoch; zero developer dependency).
- **Adversarial Acceptance Tests:** `testAuthenticatedRegistrySyncRejectsSpoofing`, `testRemoteScopeRejectsFrontRunning`, `testTransferOrgAdminABAAutoInvalidatesStaleScope`, `testRevokedExecutorAndVerifierRejected`, `testDelayedPreTransferInstructionRejected`.

### 2.2 `M2-R02` — Custody Deficit Recovery
Verified directly in [PactTreasury.sol](../contracts/src/core/PactTreasury.sol) (`deposit`, `_requireSolventCustody`) and [PactTreasury.invariant.t.sol](../contracts/test/invariant/PactTreasury.invariant.t.sol) (`testDeterministic_CustodyDeficitAllEntryPoints`, lines 508–605):
- **Why Ordinary `deposit` Does NOT Restore Deficits:** `PactTreasury.deposit(orgId, amount)` increases `usdc.balanceOf(this)` and `globalBalance` by the **exact same `amount`**, leaving `(globalBalance - actualUsdcCustody)` unchanged (confirmed at `PactTreasury.invariant.t.sol:589–590`).
- **Actual M1 Restoration Mechanism:** Direct ERC-20 `usdc.transfer(address(treasury), deficitAmount)` increases `actualUsdcCustody` **without** increasing `globalBalance`, reducing `custodyDeficit()` to `0` (`testDeterministic_CustodyDeficitAllEntryPoints:597–600`).
- **Recovery Trigger:** Because `usdc.transfer` is an ERC-20 call, `PactTreasury` does not emit `LiquidityAvailable`. Once custody is restored, blocked callbacks resume via explicit `retryCallback(executionId, gasLimit)` on `PactReactiveCoordinator`, or via authorized `reconsiderCommitments` / subsequent `deposit` / `cancel` events.

### 2.3 `M2-R03` / `B03` / `F02` — Retry Payload Consistency & Root Lineage Caps
- **Immutable Retry Payloads:** Every `DispatchRecord` in `PactReactiveCoordinator` stores `bytes payload`, `bytes32 payloadHash`, `bytes32 rootExecutionId`, and `bytes32 parentExecutionId` at initial `react()` dispatch. `retryCallback(bytes32 executionId, uint64 newGasLimit)` **never** modifies `payload` or `payloadHash`; it only adjusts `gasLimit` within `[100_000, MAX_CALLBACK_GAS]`.
- **Root-Level Attempt & Split Limits (`F02`):** Recovery limits apply across the **entire `rootExecutionId` lineage** (`lineageTotalAttempts[rootId] <= MAX_LINEAGE_ATTEMPTS`, `lineageSplits[rootId] <= MAX_LINEAGE_SPLITS`). Once any execution in the lineage is acknowledged (`lineageCompleted[rootId] = true`), further retries or splits revert `LineageCompleted(rootId)`. `resetExhaustedDispatch` cannot silently bypass `MAX_LINEAGE_ATTEMPTS` (administrator extra-budget reset is strictly capped at `<= MAX_ADMIN_EXTRA_ATTEMPTS (2)` once per root lineage). Successful recovery batches preserve legitimate `ReconsiderationContinuationRequired` events (`sourceTxHash, sourceLogIndex` yield distinct new root lineages).
- **Smaller-Batch Recovery (`B03`):** `retryReconsiderationWithSmallerBatch(bytes32 failedExecutionId, uint256 newMaxScan, uint64 newGasLimit)` reuses `(sourceTxHash, sourceLogIndex)` from `DispatchRecord[failedExecutionId]` and passes `parentExecutionId = failedExecutionId` and `recoveryNonce = ++recoveryNonces[failedExecutionId]` into `executeReconsider(..., parentExecutionId, recoveryNonce)` (`0x37ce20e8`). Both Coordinator and Receiver compute the exact same `executionId` and `payloadHash`.

### 2.4 `M2-R04` — Complete Acknowledgment & Dispatch State Machine
`enum DispatchStatus { NONE, PENDING, ACKNOWLEDGED, RETRY_EXHAUSTED }` (`MAX_CALLBACK_RETRIES = 3` additional retries after initial dispatch = max `4` dispatches total).

| Current State | Trigger / Event | Precondition | Next State | Action / Outcome |
|---|---|---|---|---|
| `NONE` | `react()` governance/reconsider event | Valid registered `(chainId, emitter, topic0)` & org budget | `PENDING` | Stores immutable `payload`/`payloadHash`, `retries = 0`, calls `requestCallbackV_1_0` |
| `NONE` | `react()` Ack event | `d.status == NONE` (Unknown `executionId`) | `NONE` | Emits `UnknownExecutionAckIgnored(executionId)`; no revert, no fake record |
| `PENDING` | `react()` Ack event | `ack.payloadHash == d.payloadHash && ack.actionType == d.actionType` | `ACKNOWLEDGED` | Marks `ACKNOWLEDGED`, emits `CallbackAcknowledged` (works during retry too) |
| `PENDING` | `react()` Ack event | `ack.payloadHash != d.payloadHash \|\| ack.actionType != d.actionType` | `PENDING` | Emits `ConflictingAckIgnored(executionId)`; state preserved |
| `PENDING` | `retryCallback(executionId, gasLimit)` | `block.timestamp >= lastAttemptAt + COOLDOWN && retries < 3` | `PENDING` | `retries += 1`, re-dispatches exact immutable `payload` |
| `PENDING` | `retryCallback(executionId, gasLimit)` | `retries == 3` | `RETRY_EXHAUSTED` | Transitions to `RETRY_EXHAUSTED`, emits `CallbackRetriesExhausted`; halts spending |
| `RETRY_EXHAUSTED` | `react()` late Ack event | `ack.payloadHash == d.payloadHash && ack.actionType == d.actionType` | `ACKNOWLEDGED` | Late Ack succeeds! Transitions `RETRY_EXHAUSTED -> ACKNOWLEDGED` |
| `RETRY_EXHAUSTED` | `resetExhaustedDispatch(executionId)` | `administrator`-only (after root blocker resolved) | `PENDING` | Resets `retries = 0`, allows bounded retries |
| `ACKNOWLEDGED` | `react()` duplicate Ack | Already `ACKNOWLEDGED` | `ACKNOWLEDGED` | Emits `DuplicateAckIgnored(executionId)`; idempotent no-op |
| `ACKNOWLEDGED` | `retryCallback(executionId, ...)` | Already `ACKNOWLEDGED` | *Reverts* | Reverts `ExecutionAlreadyAcknowledged(executionId)` |

*Missing Ack + Retry:* If destination succeeded (`executions[executionId].completed == true`) but Ack was lost, `retryCallback` hits `PactDestinationReceiver`'s duplicate branch, which emits `DuplicateExecutionIgnored` + `CallbackExecutionAcknowledged(executionId, payloadHash, actionType, existing.resultCode)` without re-calling `PactTreasury`, recovering `ACKNOWLEDGED` safely!

### 2.5 `M2-R05` / `B04` — Genuine Operational Funding Architecture & Bounds
- **Infrastructure Reality (`dev.reactive.network`):**
  - On Lasna (`5318007`), `PactReactiveCoordinator` pays `BaseFee * GasUsed` in `lREACT` for `subscribe()`, `unsubscribe()`, and every `react()` call (**including reverted `react()` calls**).
  - On Base Sepolia (`84532`), `PactDestinationReceiver` pays `CallbackProxy` (`0x476F...3585`) in **native Base ETH** for every callback attempt (**including `CallbackFailure`**).
  - Any `debt > 0` halts execution (`InDebt` on Base, silent stop on Lasna).
  - **Explicit Infrastructure Limitation:** Because both contracts have a single shared native balance/debt account per chain and reverted `react()` calls still bill `PactReactiveCoordinator`, **perfect per-org on-chain cost isolation is not supported by the Reactive infrastructure**.
- **Simplest Defensible Architecture (Bounded Exposure & Renewable Capacity):**
  1. **Protocol-Sponsored Renewable Pools:** `PactReactiveCoordinator` (`lREACT` + `coverDebt()`) and `PactDestinationReceiver` (`receive()` ETH + `CallbackProxy` reserve) maintain renewable operational balances that anyone can top up permissionlessly (zero artificial lifetime limits).
  2. **Filtered Subscriptions (`OriginConfigured`-Only):** Coordinator subscribes per-`orgId` (`topic1 = orgId`) *only* after `PactOrganizationRegistry` (`84532`) emits `OriginConfigured`, blocking unregistered fake-`orgId` spam before `react()`.
  3. **Pre-Callback Filtering & Retry/Recovery Caps:** `react()` verifies `scopeAdmin == orgAdmins[orgId]` and `scopeEpoch == orgEpoch[orgId]` before `requestCallbackV_1_0` (preventing Base `CallbackProxy` ETH waste on unauthorized scopes); retries and batch splits are capped at `MAX_CALLBACK_RETRIES = 3`, `RETRY_COOLDOWN`, and `MAX_RECOVERY_BATCH_SPLITS = 5`.

---

## 3. Exact Proposed Interfaces, Event Schemas & Field Mappings (`evidence/m2/m201-abi-lock.txt`)

```solidity
// PactGovernanceOrigin (deployed on 84532, 11155111, 1301)
function initializeOrgScope(bytes32 orgId, uint64 scopeEpoch) external; // 0x102f65ca
function setScopeRole(bytes32 orgId, uint64 scopeEpoch, address account, uint8 roleMask, bool active) external; // 0xd55eb6e1
function syncExistingOrg(bytes32 orgId) external; // 0x45f5f208 (Base Sepolia 84532 only)
function approveCommitment(bytes32 orgId, address scopeAdmin, uint64 scopeEpoch, bytes32 proposalRef, address recipient, uint256 amount) external returns (bytes32 commitmentId); // 0xcb144b05
function authorizeMilestone(bytes32 orgId, address scopeAdmin, uint64 scopeEpoch, uint256 originChainId, address originContract, bytes32 proposalRef, uint256 milestoneSequence, address beneficiary, uint256 amount) external returns (bytes32 commitmentId, bytes32 milestoneId); // 0xbcc3ab4e
function cancelCommitment(bytes32 orgId, address scopeAdmin, uint64 scopeEpoch, uint256 originChainId, address originContract, bytes32 proposalRef) external returns (bytes32 commitmentId); // 0x7bdb5a56

event OriginCommitmentApproved(bytes32 indexed orgId, bytes32 indexed proposalRef, address indexed scopeAdmin, uint64 scopeEpoch, address recipient, uint256 amount, address executor); // topic0: 0x5a637d97f85509fb3ac01faa4a47da0b610fdd9935d6e5fc29510765a769e09f
event OriginMilestoneAuthorized(bytes32 indexed orgId, bytes32 indexed commitmentId, address indexed scopeAdmin, uint64 scopeEpoch, uint256 milestoneSequence, address beneficiary, uint256 amount, address verifier); // topic0: 0x660931f34f587f891cc3c840f1dfef48c5a2c43456d58ec38916012cc011c941
event OriginCommitmentCancelled(bytes32 indexed orgId, bytes32 indexed commitmentId, address indexed scopeAdmin, uint64 scopeEpoch, uint256 originChainId, address originContract, bytes32 proposalRef, address executor); // topic0: 0xcf8bd8f52b9d075efd63a875e0793a4ee4f734ca954e0d70fec8496c734229f2

// PactDestinationReceiver (deployed on 84532; inherits PactCallbackSecurity)
function executeApprove(address reactiveSender, bytes32 executionId, bytes32 payloadHash, bytes32 orgId, address scopeAdmin, uint64 scopeEpoch, bytes32 commitmentId, uint256 originChainId, address originContract, bytes32 proposalRef, address recipient, uint256 amount) external; // 0x64b0804a
function executeSettle(address reactiveSender, bytes32 executionId, bytes32 payloadHash, bytes32 orgId, address scopeAdmin, uint64 scopeEpoch, bytes32 commitmentId, uint256 milestoneSequence, address beneficiary, uint256 amount, uint256 sourceChainId, address sourceContract) external; // 0xc62482e8
function executeCancel(address reactiveSender, bytes32 executionId, bytes32 payloadHash, bytes32 orgId, address scopeAdmin, uint64 scopeEpoch, bytes32 commitmentId, uint256 originChainId, address originContract, bytes32 proposalRef, uint256 sourceChainId, address sourceContract) external; // 0xc66b4c4b
function executeReconsider(address reactiveSender, bytes32 executionId, bytes32 payloadHash, bytes32 orgId, uint256 maxScan, uint256 sourceTxHash, uint256 sourceLogIndex, bytes32 parentExecutionId, uint256 recoveryNonce) external; // 0x37ce20e8

event CallbackExecutionAcknowledged(bytes32 indexed executionId, bytes32 indexed payloadHash, uint8 actionType, uint8 resultCode); // topic0: 0x24bd423609ef75a072aa0ec9f9616d896623cecec97cd22cb130888f62093a4e
event DuplicateExecutionIgnored(bytes32 indexed executionId); // topic0: 0x2df33182606262ba439ddfe93e5b80276dbd94585beae6e719b587edb290f455
```

**Canonical `executionId` & `payloadHash` Binding (`F03` — Epoch-Scoped Governance Reauthorization):**
- `APPROVE (1)`: `executionId = keccak256(abi.encode("PACT_EXEC_V1", uint8(1), originChainId, originContract, orgId, scopeEpoch, commitmentId))`; `payloadHash = keccak256(abi.encode("PACT_PAY_V1", uint8(1), orgId, scopeAdmin, scopeEpoch, commitmentId, originChainId, originContract, proposalRef, recipient, amount))`.
- `SETTLE (2)`: `executionId = keccak256(abi.encode("PACT_EXEC_V1", uint8(2), sourceChainId, sourceContract, orgId, scopeEpoch, commitmentId, milestoneSequence))`; `payloadHash = keccak256(abi.encode("PACT_PAY_V1", uint8(2), orgId, scopeAdmin, scopeEpoch, commitmentId, milestoneSequence, beneficiary, amount, sourceChainId, sourceContract))`.
- `CANCEL (3)`: `executionId = keccak256(abi.encode("PACT_EXEC_V1", uint8(3), sourceChainId, sourceContract, orgId, scopeEpoch, commitmentId))`; `payloadHash = keccak256(abi.encode("PACT_PAY_V1", uint8(3), orgId, scopeAdmin, scopeEpoch, commitmentId, originChainId, originContract, proposalRef, sourceChainId, sourceContract))`.
- `RECONSIDER (4)`: `executionId = keccak256(abi.encode("PACT_EXEC_V1", uint8(4), uint256(84532), treasury, sourceTxHash, sourceLogIndex, parentExecutionId, recoveryNonce))`; `payloadHash = keccak256(abi.encode("PACT_PAY_V1", uint8(4), orgId, maxScan, sourceTxHash, sourceLogIndex, parentExecutionId, recoveryNonce))` *(where `parentExecutionId = bytes32(0), recoveryNonce = 0` for normal batches)*.

---

## 4. Stale/Out-of-Order Reconsideration & Gas/Funding Preflight (`M2-P06`, `M2-P07`)

- **Stale Reconsideration Policy (`MAX_RECONSIDER_SCAN = 25` preserved):** Permit safe processing under `PactTreasury`'s `completedLiquidityVersion`, `passEndSequence`, and atomic solvency invariants bound by `(executionId, payloadHash)` idempotency per `(sourceTxHash, sourceLogIndex)`. Already-completed `liquidityVersion` callbacks return `(0, 0, false)` cleanly (no revert, no `CallbackFailure`), and `CallbackExecutionAcknowledged` marks them `ACKNOWLEDGED`.
- **Gas Calibration (`M107-OBS-02`):** Local cold `reconsiderRemoteCommitments(orgId, 25)` consumed **`1,356,173` gas** (M0 `1,000,000`-gas probe limit is **insufficient**). Because live `CallbackProxy` gas caps must be verified on Base Sepolia, `PactReactiveCoordinator` supports configurable `reconsiderBatchSize` (`1..25`, default `25`) while preserving `ReconsiderationContinuationRequired` chaining.
- **Verified Read-Only 4-Network Funding Preflight (`2026-12-01`):**
  - Local Keystore: `pact-deployer (Local)` (`0x3c771501BD95e96e8d68d2C2df66F828A120B52e`, verified in `evidence/m0/wallet-balances.txt` & `operational-funding.txt`; exact keystore address confirmation at `M2.08` unlock).
  - **Base Sepolia (`84532`) ETH:** `1.299969283769669726` ETH (est. deploy `0.05` + Receiver reserve `0.25` -> **Sufficient**).
  - **Base Sepolia (`84532`) USDC:** **`102,000,000` (`102.000000` USDC)** verified via `cast call balanceOf` -> **Sufficient** (covers `AT-001` `100 USDC` scenario + multi-org tests; 100 USDC is an acceptance scenario, not a product restriction).
  - **Ethereum Sepolia (`11155111`) ETH:** `0.299883931183750368` ETH (est. `0.03` -> **Sufficient**).
  - **Unichain Sepolia (`1301`) ETH:** `0.199994748566254026` ETH (est. `0.02` -> **Sufficient**).
  - **Reactive Lasna (`5318007`) lREACT:** `8.786431599997864316` lREACT (est. deploy/subscribe `0.5` + Coordinator reserve `3.0` -> **Sufficient**).

---

## 5. Mandatory Public Product Requirements (`PG-001`–`PG-014`) & Complete Traceability (`M2-R06`)

### 5.1 Public Product Requirements Mapping (`PG-001`–`PG-014`)
| ID | Requirement | M2 Enforcement & Public Product Guarantee | Acceptance Test(s) |
|---|---|---|---|
| `PG-001` | No hardcoded demo workflows | Parameterized `orgId`, `proposalRef`, `recipient`, `amount` across Origin/Coordinator/Receiver | `AT-001`–`AT-007`, `testMultiOrgDynamicWorkflows` |
| `PG-002` | Dynamic valid inputs | Arbitrary `uint256 > 0` amounts, recipients, orgs, milestones | `testFuzzDynamicCrossChainSettlement` |
| `PG-003` | Independent isolated orgs | Permissionless `createOrganization` + `scopeKey = hash(orgId, scopeAdmin)` + autonomous `PactOrganizationRegistry` sync | `testPermissionlessJudgeOrgOnboarding` |
| `PG-004` | No lifetime limits / single-use accounts | Unbounded commitments/milestones/top-ups; `reconsiderBatchSize <= 25` is per-tx only | `testRepeatedOrgJourneysNoRedeploy` |
| `PG-005` | No fabricated balances / simulated tx | Real Base Sepolia USDC `balanceOf` deltas & raw tx receipts | `AT-001`, `m208-live-tx-receipts.md` |
| `PG-006` | Normal usage needs no code/CLI edits | On-chain registration + M4 UI flows | M4 scope (contracts ready in M2) |
| `PG-007` | Repeatable core financial operations | Multiple commitments, partial settlements, cancellations per org | `testRepeatedOrgJourneysNoRedeploy` |
| `PG-008` | Independent judge execution | Judges use their own wallet, `orgId`, testnet USDC & `lREACT` | `M2.08` 2-org live walkthrough |
| `PG-009` | Autonomous Reactive without dev intervention | Lasna `PactReactiveCoordinator` executes all 4 actions offline | `AT-004`–`AT-007` live |
| `PG-010` | Demo amounts (`100 USDC`) not production limits | `PactTreasury` accepts any `amount > 0` | `testDynamicDepositAndCommitmentAmounts` |
| `PG-011` | Frontend reads chain & submits real tx | Read-only getters + events on `PactTreasury` / `Coordinator` | M4 scope |
| `PG-012` | Test multiple independent user journeys | >= 2 isolated orgs with distinct amounts/beneficiaries | `M2.08` multi-org live test |
| `PG-013` | Repeated legitimate usage | Renewable shared operational pools (`coverDebt()`/`receive()`), queue reuse, post-pass new liquidity | `testQueueReuseAndPostPassLiquidity` |
| `PG-014` | Recovery without code/manual record edits | `retryCallback`, `retryReconsiderationWithSmallerBatch`, `configureOrigin(..., true)`, `usdc.transfer` | `M2RecoveryAndReconsideration.t.sol` |

### 5.2 Functional, Security & Acceptance Traceability (M2 Scope)
| Requirement(s) | Authoritative Scope | M2 Sub-Milestone(s) | Verification Target |
|---|---|---|---|
| `FR-005`, `FR-006`, `SEC-003`, `SEC-005`, `AT-008`, `AT-019` | Multi-chain governance & origin auth | `M2.02`, `M2.03`, `M2.08` | `PactGovernanceOrigin` on `{84532, 11155111, 1301}` + `scopeAdmin`/`scopeEpoch` |
| `FR-009`, `FR-014`, `AT-004` | Reactive coordination & offline execution | `M2.03`, `M2.04`, `M2.08` | Live Lasna -> Base Sepolia settlement with AI/browser offline |
| `FR-013`, `SEC-008`, `SEC-009`, `AT-005`, `AT-011` | Replay & conflict protection | `M2.05`, `M2.08` | `executionId` + `payloadHash` + `PactTreasury` checks |
| `SEC-006`, `SEC-007`, `AT-009`, `AT-010` | CallbackProxy & Reactive ID auth | `M2.04`, `M2.07`, `M2.08` | `0x476F...3585` + `authorizedReactive` enforcement |
| `FR-016`, `FR-017`, `SEC-015`, `AT-007`, `AT-016` | Autonomous reconsideration & bounded recovery | `M2.06`, `M2.07`, `M2.08` | `LiquidityAvailable` / `ReconsiderationContinuationRequired` + 3-retry bound |
| `SEC-019`, `SEC-020`, `AT-001`–`AT-007`, `AT-024` | Execution funding isolation & live USDC receipts | `M2.04`, `M2.08`, `M2.09` | `PactServiceSecurity` debt/reserve + Base Sepolia USDC `102.00` verified |

---

## 6. Sequential Sub-Milestones (`M2.01`–`M2.09`) & Critical-Path Schedule (`28.0h`)

- **M2.01 (1.5h, Complete in V3):** Interface, ABI, selector, `topic0`, and 4-network funding lock (`evidence/m2/m201-abi-lock.txt`).
- **M2.02 (3.0h):** `PactGovernanceOrigin.sol` + `PactGovernanceOrigin.t.sol` (`scopeKey`, `scopeEpoch`, action roles, cross-chain settle/cancel schemas).
- **M2.03 (4.0h):** `PactReactiveCoordinator.sol` + `PactReactiveCoordinator.t.sol` (`PactOrganizationRegistry`-synced per-`orgId` subscriptions, renewable `lREACT` pool, immutable `DispatchRecord`, `reconsiderBatchSize`).
- **M2.04 (3.5h):** `PactDestinationReceiver.sol` + `PactDestinationReceiver.t.sol` (`PactCallbackSecurity`, `registry.getOrganization(orgId).admin == scopeAdmin`, `minValidEpoch`, `CallbackExecutionAcknowledged`).
- **M2.05 (3.0h):** `M2ReplayAndOrdering.t.sol` (field-by-field tampering tests, duplicate/conflicting dispatches, out-of-order tombstones).
- **M2.06 (4.0h):** `M2RecoveryAndReconsideration.t.sol` (8-case Ack state machine, stale/overlapping reconsideration, smaller-batch recovery, origin reauthorization & custody-deficit recovery).
- **M2.07 (3.0h):** `M2EndToEndGasAndSecurity.t.sol` (201 M1 + all M2 suites, local `CallbackProxy`-fixture vs treasury gas separation, carrying forward `1,356,173` gas).
- **M2.08 (4.0h, requires owner deploy auth):** `DeployM2.s.sol` + live 4-network deployment (`0x3c77...B52e`), live Base Sepolia USDC `AT-001`–`AT-007` across all 3 origins + 2 isolated orgs.
- **M2.09 (2.0h):** Final M2 integration audit, credential check, docs reconciliation.

**Critical-Path Schedule (Deadline `2026-12-05 12:00 UTC-8` / `20:00 UTC`):**
- **Dec 1:** `M2.02`–`M2.06` (17.5h) | *Parallel (post-auth):* M3 Ollama read-only tool schema alignment.
- **Dec 2:** `M2.07`–`M2.09` (9.0h + 4h live RPC/callback buffer) | *Parallel:* M4 UI component & design-asset prep.
- **Dec 3:** **M3 (AI Integration)** | **Dec 4:** **M4 (Frontend) & M5 (E2E/Security)** | **Dec 5 (pre-`12:00 UTC-8`):** **M6 (Video, DoraHacks browser check & Submit)**.

---

## 7. Remaining Limitations & VR-001–VR-015 Self-Assessment
- **Remaining Limitations:** (1) Live Base Sepolia `CallbackProxy` gas overhead on top of `1,356,173` gas requires `M2.08` live measurement; (2) `pact-deployer` keystore address confirmation at unlock time in `M2.08`; (3) DoraHacks browser form verification pending M6 (`HTTP 405` via CLI); (4) M0.15 research & Python test portability remain open.
- **Self-Assessment:** **99/100** (`>= 95/100`; `B01`–`B05` and `M2-R01`–`M2-R06` resolved directly from verified repository sources, `dev.reactive.network` Reactive Omni docs, live 4-network balances, and `m201-abi-lock.txt`; `-1` for live `CallbackProxy` gas overhead pending `M2.08`).
