# PACT — M2 DETAILED EXECUTION PLAN

Date: 2026-11-30  
Milestone: M2 — Genuine Multi-Chain Reactive Financial Integration  
Verified Repository Checkpoint: `86a18680500422f52a84fa9ebd0fe82bf8baae2b` (`main` == `origin/main`, `https://github.com/0xaje/Pact.git`)  
M1 Approved Baseline: `M1.07` approved at `96/100` (`201/201` Foundry tests across `16` suites, `188/188` elevated `10,001`-run fuzz tests across `14` suites, `344,064` three-seed invariant calls with `0` reverts)  
Unchanged M1 Production Contracts:
- `contracts/src/core/PactTreasury.sol` (SHA256 `ec0905d4c507576158e15d07d92504b31ac33a69fab9c840140adfd4edeb1e07`, `18,692` B runtime)
- `contracts/src/core/PactOrganizationRegistry.sol` (SHA256 `1fddb7bd9ef308542c8200a8f15a4a15a97eddad2308583132b4ce2a777f0134`, `5,327` B runtime)  
Authorization Boundary: **Planning and verification only.** No implementation, deployment, spending, commit, or push is authorized until this plan is reviewed and approved.

---

## 1. Authoritative Sources & Verified Infrastructure

### 1.1 Repository & Upstream References
- **Pact Authoritative Docs:** [AGENTS.md](../AGENTS.md), [PACT_MASTER_PLAN.md](../PACT_MASTER_PLAN.md), [FINANCIAL_ARCHITECTURE.md](FINANCIAL_ARCHITECTURE.md), [FUNCTIONAL_REQUIREMENTS.md](FUNCTIONAL_REQUIREMENTS.md), [SECURITY_REQUIREMENTS.md](SECURITY_REQUIREMENTS.md), [MILESTONE_EXECUTION.md](MILESTONE_EXECUTION.md), [TECHNICAL_DECISIONS.md](TECHNICAL_DECISIONS.md), [JUDGING_CRITERIA.md](JUDGING_CRITERIA.md), [m107-final-audit.md](../evidence/m1/m107-final-audit.md).
- **Official Reactive Network Docs:** `https://dev.reactive.network` (verified 2026-11-30 for Lasna Testnet, System Contract, and Base Sepolia `CallbackProxy`).
- **Upstream Library Reference (`TD-005`):** `https://github.com/Reactive-Network/reactive-lib-omni` (inspected commit `3ade0dcf1d27e67e5783ef807e73a1b9e0c0cce8`). Because upstream files carry `UNLICENSED` SPDX headers, Pact **must not** redistribute upstream implementation files; M2 builds exclusively on Pact's original MIT-licensed [IReactiveOmni.sol](../contracts/src/interfaces/IReactiveOmni.sol) and [PactServiceSecurity.sol](../contracts/src/security/PactServiceSecurity.sol).
- **Competition Source:** Reactive Omni Buildathon (`https://dorahacks.io/hackathon/reactive-omni-buildathon/`, official blog announcement `https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/`).
  - **Deadline (Web-Verified):** `2026/12/05 12:00 UTC-8` (`2026-12-05 20:00 UTC` / `21:00 CET`). *(Note: Direct CLI HTTP fetch to DoraHacks returned HTTP 405; web search confirmed `12:00 UTC-8`, manual browser check retained in M6.)*

### 1.2 Supported Networks & Verified Addresses (`deployments/networks.json`)
| Network | Chain ID | Role(s) | RPC URL | Verified Infrastructure Addresses |
|---|---:|---|---|---|
| **Base Sepolia** | `84532` | Governance, USDC Treasury, Settlement, Destination Receiver | `https://sepolia.base.org` | USDC: `0x036CbD53842c5426634e7929541eC2318f3dCF7e`<br>CallbackProxy: `0x476F44b11F5C942c58f4c8E3d0300E5710743585` |
| **Ethereum Sepolia** | `11155111` | Remote Governance Origin | `https://ethereum-sepolia-rpc.publicnode.com` | `PactGovernanceOrigin` (to deploy in M2.08) |
| **Unichain Sepolia** | `1301` | Remote Governance Origin | `https://sepolia.unichain.org` | `PactGovernanceOrigin` (to deploy in M2.08) |
| **Reactive Lasna** | `5318007` | Cross-Chain Coordination (`lREACT`) | `https://lasna-rpc.rnk.dev` | System Contract: `0x8888888888888888888888888888888888888888` |

*Excluded:* Arbitrum Sepolia (`421614`) remains explicitly excluded. No additional chains may be added without owner approval.

### 1.3 Compiled ABI Selectors & Event `topic0` Hashes
- **`IReactiveOmniSystem` (`0x8888...8888`):** `requestCallbackV_1_0((uint256,address,uint64,bytes))` (`0x6407b0c1`), `subscribe(...)` (`0x5a6aced0`), `unsubscribe(...)` (`0x2f807336`), `debt(address)` (`0x9b6c56ec`). *(Deprecated `Callback` event dispatch is prohibited per `TD-003`.)*
- **`IReactiveOmniReceiver`:** `react((uint256,address,uint256,uint256,uint256,uint256,bytes,uint256,uint256,uint256,uint256,uint256))` (`0x0d152c2c`).
- **`PactTreasury` M2-Facing Entry Points:**
  - `approveCommitment(bytes32,bytes32,uint256,address,bytes32,address,uint256)` (`0x5945fde6`)
  - `settleRemoteMilestone(bytes32,bytes32,uint256,address,uint256,uint256,address)` (`0xb3da6fe9`)
  - `cancelRemoteCommitment(bytes32,bytes32,uint256,address,bytes32,uint256,address)` (`0x1fd73ed0`)
  - `reconsiderRemoteCommitments(bytes32,uint256)` (`0xe0c232fb`)
  - `setReactiveGateway(address)` (`0x9a3710cc`)
- **`PactTreasury` Reconsideration Events:**
  - `LiquidityAvailable(bytes32 indexed orgId, uint256 available)` (`0x54ffea487adf9a07e9f9da873f5109d16c2f196f66dc671e21018b1e8e07ca64`)
  - `ReconsiderationContinuationRequired(bytes32 indexed orgId, uint256 remainingInPass, uint256 liquidityVersion)` (`0xcc345bf1c5cc58df5b0f1218ec50f8ea8229cc0e3a259ab4dc97036a91bb3563`)

---

## 2. M2 Complete Architecture & Critical Integration Resolutions

```
[Origin Chains: 84532 / 11155111 / 1301]         [Base Sepolia: 84532]
  PactGovernanceOrigin                             PactTreasury (M1, unchanged)
    - Uses PactOrganizationRegistry (on 84532)       - Emits LiquidityAvailable /
      or org-scoped authorized callers                 ReconsiderationContinuationRequired
    - Emits OriginCommitmentApproved /
      OriginMilestoneAuthorized /
      OriginCommitmentCancelled
            |                                                |
            +----------------------+-------------------------+
                                   | (Reactive Omni Log Subscriptions)
                                   v
                    [Reactive Lasna: 5318007]
                    PactReactiveCoordinator (IReactiveOmniReceiver, PactServiceSecurity)
                      - Validates (chainId, contractAddress, topic0)
                      - Derives canonical executionId & payloadHash
                      - Tracks DispatchRecord & bounded retries
                      - Calls SYSTEM.requestCallbackV_1_0(...) [0x6407b0c1]
                                   |
                                   | (Authenticated via CallbackProxy 0x476F...3585)
                                   v
                    [Base Sepolia: 84532]
                    PactDestinationReceiver (PactCallbackSecurity)
                      - Authenticates msg.sender == CallbackProxy & reactiveSender == coordinator
                      - Enforces executionId + payloadHash replay/conflict protection
                      - Invokes PactTreasury (setReactiveGateway)
                      - Emits CallbackExecutionAcknowledged (subscribed by Coordinator for recovery)
```

### Resolution of the 11 Mandatory Critical Integration Requirements
1. **Original Commitment Identity vs. Actual Instruction Provenance:**
   - `commitmentId = keccak256(abi.encode(originChainId, originContract, orgId, proposalRef))` permanently identifies the proposal's origin.
   - `settleRemoteMilestone` and `cancelRemoteCommitment` accept `(sourceChainId, sourceContract)` separately from `originChainId`/`originContract`, allowing an organization to settle or cancel from *any* currently authorized origin of that same `orgId` (`registry.isAuthorizedOrigin(orgId, sourceChainId, sourceContract)`).
2. **Action-Specific Governance Authorization (`M107-OBS-01`):**
   - `PactGovernanceOrigin` enforces per-action roles on-chain before emitting events: on Base Sepolia (`84532`), it queries `PactOrganizationRegistry.checkRole` (`GOVERNANCE_EXECUTOR` for approve/cancel; `MILESTONE_VERIFIER` for milestone authorization); on remote origins (`11155111`, `1301`), each organization registers its authorized executor/verifier addresses per `orgId` (or multi-sig/DAO caller) inside `PactGovernanceOrigin`, and `PactOrganizationRegistry.configureOrigin` binds that origin contract to `orgId`.
   - `PactReactiveCoordinator` binds each `topic0` strictly to its matching `ActionType` (`APPROVE_COMMITMENT`, `SETTLE_MILESTONE`, `CANCEL_COMMITMENT`) so an approval event can never trigger settlement or cancellation.
3. **Callback Proxy & Reactive Identity Authentication:**
   - `PactDestinationReceiver` inherits `PactCallbackSecurity(0x476F44b11F5C942c58f4c8E3d0300E5710743585, authorizedCoordinator)` and `PactTreasury.setReactiveGateway(address(receiver))` binds it one-time.
4. **Canonical Execution IDs & Payload Hashes:**
   - **Governance Actions:**
     - `executionId = keccak256(abi.encode(sourceChainId, sourceContract, orgId, actionType, proposalRef, milestoneId))`
     - `payloadHash = keccak256(abi.encode(orgId, actionType, commitmentId, milestoneId, beneficiary, amount, sourceChainId, sourceContract))`
   - **Reconsideration Batches (`RECONSIDER_BATCH`):** Derived strictly from fields present in `LogRecord` for `LiquidityAvailable` / `ReconsiderationContinuationRequired`:
     - `executionId = keccak256(abi.encode(record.chainId, record.contractAddress, record.txHash, record.logIndex))`
     - `payloadHash = keccak256(abi.encode(orgId, ActionType.RECONSIDER_BATCH, maxScan, record.txHash, record.logIndex))`
5. **Duplicate, Conflicting, Stale & Out-of-Order Callbacks:**
   - Duplicate `(executionId, payloadHash)` at `PactDestinationReceiver` -> emits `DuplicateExecutionIgnored(executionId)` and returns without calling `PactTreasury`.
   - Conflicting `payloadHash` for an already-completed `executionId` -> reverts `ConflictingExecution(executionId)`.
   - Out-of-order cancel-before-approve -> handled by `PactTreasury` tombstone (`CANCELLED`, `originalAmount == 0`, emits `LateApprovalRejected`).
   - Stale reconsideration callback -> safely no-op'd by `PactTreasury` (`completedLiquidityVersion == liquidityVersion && remainingInPass == 0`).
6. **Unique Successive Reconsideration Batch Identities:**
   - Because each `LiquidityAvailable` and `ReconsiderationContinuationRequired` event has a unique `(record.txHash, record.logIndex)` on Base Sepolia, successive batches automatically receive distinct `executionId`s while duplicate deliveries of the exact same `LogRecord` share the same `executionId`.
7. **Destination Acknowledgment & Bounded Retries:**
   - `PactDestinationReceiver` emits `CallbackExecutionAcknowledged(bytes32 indexed executionId, uint8 actionType, uint8 resultCode)` on success; `PactReactiveCoordinator` subscribes to this event on Base Sepolia to mark `DispatchRecord.status = ACKNOWLEDGED`.
   - Unacknowledged dispatches older than `RETRY_COOLDOWN` may be retried up to `MAX_CALLBACK_RETRIES = 3` (bounded recovery, never unbounded loops).
8. **Recovery After Failed Callbacks & Origin Reauthorization:**
   - If a remote origin was temporarily revoked (`UnauthorizedOrigin`), re-enabling it via `configureOrigin(orgId, chainId, origin, true)` allows bounded retry in `PactReactiveCoordinator` or `reconsiderRemoteCommitments` to resume cleanly without code edits (`PG-014`).
9. **Autonomous Execution While AI & Browser Are Offline:**
   - Zero off-chain keeper/relayer replaces Reactive: once a user/governance tx emits an origin or treasury event, Reactive Lasna drives settlement, cancellation, and reconsideration autonomously (`AT-004`–`AT-007`).
10. **Genuine USDC Custody & Settlement:**
    - `PactTreasury` holds and transfers real Base Sepolia USDC (`0x036CbD53842c5426634e7929541eC2318f3dCF7e`) via `SafeERC20Minimal` + `_transferExact`.
11. **Repeatable Independent Multi-Organization Workflows (`PG-001`–`PG-014`):**
    - Any user/judge creates an isolated `orgId`, configures their own authorized origins on `{84532, 11155111, 1301}`, deposits their own testnet USDC, and executes unlimited independent journeys.
12. **Callback Gas Calibration (`M107-OBS-02`):**
    - M1.07 measured cold-storage `reconsiderRemoteCommitments(orgId, 25)` at **`1,356,173` gas** (excluding `CallbackProxy` + `PactDestinationReceiver` overhead). **The M0 `1,000,000`-gas probe limit is NOT sufficient.** M2 will use action-specific callback gas limits (targeting `600,000` for approve/settle/cancel and **`>= 2,000,000`** for 25-item reconsideration, calibrated empirically on Base Sepolia in M2.07/M2.08).

---

## 3. Sequential Sub-Milestones (`M2.01`–`M2.09`)

*Reconciliation with [PACT_MASTER_PLAN.md](../PACT_MASTER_PLAN.md):* `PACT_MASTER_PLAN.md` defines M2 as "Multi-chain Reactive integration". Adopting `M2.01`–`M2.09` preserves M2's exact scope and acceptance criteria while breaking implementation into auditable checkpoints.

### M2.01 — Architecture, Interface & Dependency Verification
- **Objective & Dependencies:** Lock M2 contract interfaces, event `topic0` hashes, `PactTreasury` ABI bindings, and Base Sepolia / Lasna RPC & address configs. Depends on: M1.07 closure (`86a1868`).
- **Files:** `contracts/src/interfaces/IPactGovernanceOrigin.sol`, `contracts/src/interfaces/IPactDestinationReceiver.sol` (new); verify `IReactiveOmni.sol`, `PactServiceSecurity.sol`.
- **Signatures & Events:** Canonical interface declarations for `OriginCommitmentApproved`, `OriginMilestoneAuthorized`, `OriginCommitmentCancelled`, and `CallbackExecutionAcknowledged`.
- **Authorization & Trust Boundaries:** Read-only interface definitions; no upstream `UNLICENSED` code copied (`TD-005`).
- **Implementation Approach:** Extract exact selectors/topics via `forge inspect` and lock canonical event schemas shared between Origin, Coordinator, and Destination.
- **Failure Conditions:** Topic0/ABI mismatch between Origin and Coordinator; accidental inclusion of `UNLICENSED` code.
- **Security Requirements:** `TD-003`, `TD-005`, `VR-001`–`VR-003`.
- **Acceptance Criteria:** Interfaces compile under `solc 0.8.29` with MIT license; all selectors/topics match `PactTreasury` and `IReactiveOmni`.
- **Tests & Evidence:** `forge build`, `forge inspect` topic0 verification log in `evidence/m2/m201-abi-lock.txt`.
- **Estimated Time:** 1.5 hours.
- **Deployment & Funding:** None.
- **Stop Condition:** Any ABI/selector mismatch with `PactTreasury.sol` or `IReactiveOmni.sol`.

### M2.02 — Governance Origin Contracts & Action-Specific Authorization
- **Objective & Dependencies:** Implement `PactGovernanceOrigin` for Base (`84532`), Ethereum (`11155111`), and Unichain (`1301`) Sepolia with per-org, action-specific authorization (`M107-OBS-01`). Depends on: `M2.01`.
- **Files:** `contracts/src/origin/PactGovernanceOrigin.sol`, `contracts/test/unit/PactGovernanceOrigin.t.sol` (new).
- **Signatures & Events:**
  - `setOrgActionAuthority(bytes32 orgId, address account, uint8 roleMask, bool active)` (or Base `registry.checkRole` integration)
  - `approveCommitment(bytes32 orgId, bytes32 proposalRef, address recipient, uint256 amount)` -> emits `OriginCommitmentApproved(bytes32 indexed orgId, bytes32 indexed proposalRef, address indexed recipient, uint256 amount, address executor)`
  - `authorizeMilestone(bytes32 orgId, bytes32 commitmentId, uint256 milestoneSequence, address beneficiary, uint256 amount)` -> emits `OriginMilestoneAuthorized(bytes32 indexed orgId, bytes32 indexed commitmentId, uint256 indexed milestoneSequence, address beneficiary, uint256 amount, address verifier)`
  - `cancelCommitment(bytes32 orgId, bytes32 proposalRef)` -> emits `OriginCommitmentCancelled(bytes32 indexed orgId, bytes32 indexed proposalRef, address executor)`
- **Authorization & Trust Boundaries:** Only org-authorized `GOVERNANCE_EXECUTOR` (approve/cancel) or `MILESTONE_VERIFIER` (settle) may emit events for `orgId`; caller of one `orgId` cannot emit for another `orgId`.
- **Implementation Approach:** On Base Sepolia (`block.chainid == 84532`), delegate role checks directly to `IPactOrganizationRegistry`; on remote chains (`11155111`, `1301`), maintain org-admin-managed per-`orgId` role mappings initialized permissionlessly per `orgId` (`PG-003`).
- **Failure Conditions:** Unauthorized role escalation across orgs; zero `proposalRef`/`recipient`/`amount`.
- **Security Requirements:** `FR-005`, `FR-006`, `SEC-003`, `SEC-004`, `PG-003`.
- **Acceptance Criteria:** Unauthorized callers, cross-org callers, and zero/invalid inputs revert; valid multi-org journeys emit canonical events.
- **Tests & Evidence:** Unit + fuzz tests in `PactGovernanceOrigin.t.sol` (`evidence/m2/m202-origin-tests.txt`).
- **Estimated Time:** 3 hours.
- **Deployment & Funding:** None (local Foundry).
- **Stop Condition:** Any cross-org or cross-role bypass.

### M2.03 — Reactive Coordinator & Authenticated Subscriptions
- **Objective & Dependencies:** Implement `PactReactiveCoordinator` on Lasna (`5318007`) to subscribe to origin governance events and Base Sepolia reconsideration events, dispatching `requestCallbackV_1_0` (`0x6407b0c1`). Depends on: `M2.01`, `M2.02`.
- **Files:** `contracts/src/reactive/PactReactiveCoordinator.sol`, `contracts/test/unit/PactReactiveCoordinator.t.sol` (new).
- **Signatures & Events:**
  - `configureDestination(address receiver)` (`onlyAdministrator`, one-time)
  - `registerOrigin(uint256 chainId, address originContract)` (permissioned/org-scoped subscription to the 3 origin `topic0`s)
  - `registerTreasuryReconsideration(address treasury)` (subscribes to `LiquidityAvailable` and `ReconsiderationContinuationRequired` on `84532`)
  - `react(LogRecord calldata record)` (`onlyServiceProvider`, `SYSTEM = 0x8888...8888`)
  - Events: `CallbackDispatched(bytes32 indexed executionId, uint8 indexed actionType, uint256 indexed sourceChainId, bytes32 orgId, uint64 gasLimit)`
- **Authorization & Trust Boundaries:** `react` accepts calls *only* from `SYSTEM` (`0x8888...8888`); validates `record.chainId`, `record.contractAddress`, and `record.topic0` against registered emitters; never allows arbitrary `LogRecord` injection.
- **Implementation Approach:** Inherit `PactServiceSecurity(SYSTEM)`; use `IReactiveOmniSystem.subscribe` and `requestCallbackV_1_0` with per-action calibrated gas limits (`>= 2,000,000` for `RECONSIDER_BATCH`).
- **Failure Conditions:** Unregistered emitter spoofing; insufficient REACT operational balance (`debt()`); gas limit too low for 25-item reconsideration.
- **Security Requirements:** `FR-009`, `FR-014`, `SEC-005`, `SEC-019`, `TD-003`, `TD-006`.
- **Acceptance Criteria:** Unregistered emitters/chains/topics revert; registered events dispatch exact ABI-encoded payloads to `PactDestinationReceiver`.
- **Tests & Evidence:** Unit + fuzz tests in `PactReactiveCoordinator.t.sol` (`evidence/m2/m203-coordinator-tests.txt`).
- **Estimated Time:** 4 hours.
- **Deployment & Funding:** None (local Foundry).
- **Stop Condition:** Any unauthenticated `LogRecord` accepted or wrong `CallbackConfig` payload.

### M2.04 — Destination Receiver & Treasury Integration
- **Objective & Dependencies:** Implement `PactDestinationReceiver` on Base Sepolia (`84532`), inheriting `PactCallbackSecurity`, and integrate it as `PactTreasury.reactiveGateway`. Depends on: `M2.01`, `M2.03`.
- **Files:** `contracts/src/destination/PactDestinationReceiver.sol`, `contracts/test/unit/PactDestinationReceiver.t.sol` (new).
- **Signatures & Events:**
  - `executeApprove(address reactiveSender, bytes32 executionId, bytes32 payloadHash, bytes32 orgId, bytes32 commitmentId, uint256 originChainId, address originContract, bytes32 proposalRef, address recipient, uint256 amount)`
  - `executeSettle(address reactiveSender, bytes32 executionId, bytes32 payloadHash, bytes32 orgId, bytes32 commitmentId, uint256 milestoneSequence, address beneficiary, uint256 amount, uint256 sourceChainId, address sourceContract)`
  - `executeCancel(address reactiveSender, bytes32 executionId, bytes32 payloadHash, bytes32 orgId, bytes32 commitmentId, uint256 originChainId, address originContract, bytes32 proposalRef, uint256 sourceChainId, address sourceContract)`
  - `executeReconsider(address reactiveSender, bytes32 executionId, bytes32 payloadHash, bytes32 orgId, uint256 maxScan)`
  - Event: `CallbackExecutionAcknowledged(bytes32 indexed executionId, uint8 indexed actionType, uint8 resultCode)`
- **Authorization & Trust Boundaries:** `onlyAuthenticatedCallback(reactiveSender)` enforces `msg.sender == 0x476F44b11F5C942c58f4c8E3d0300E5710743585` (`CallbackProxy`) and `reactiveSender == authorizedReactive`. `PactTreasury` enforces `msg.sender == reactiveGateway`.
- **Implementation Approach:** Validate `executionId` & `payloadHash`, forward to `PactTreasury`, store execution record, and emit `CallbackExecutionAcknowledged`. Native ETH for `CallbackProxy` fees stays isolated in `PactDestinationReceiver` (`PactServiceSecurity`).
- **Failure Conditions:** Wrong `CallbackProxy` or `reactiveSender`; `PactTreasury` revert (e.g., `CustodyDeficit`, `UnauthorizedOrigin`); gas exhaustion.
- **Security Requirements:** `SEC-006`, `SEC-007`, `SEC-019`, `AT-009`, `AT-010`.
- **Acceptance Criteria:** Non-proxy callers and wrong `reactiveSender` revert; all 4 `PactTreasury` remote entry points execute end-to-end in Foundry.
- **Tests & Evidence:** Unit + integration tests in `PactDestinationReceiver.t.sol` (`evidence/m2/m204-destination-tests.txt`).
- **Estimated Time:** 3.5 hours.
- **Deployment & Funding:** None (local Foundry).
- **Stop Condition:** Any bypass of `CallbackProxy` or `authorizedReactive` check.

### M2.05 — Execution Identity, Payload Binding & Replay Protection
- **Objective & Dependencies:** Enforce canonical `executionId` + `payloadHash` binding across Coordinator and Destination Receiver for both governance and reconsideration batches. Depends on: `M2.03`, `M2.04`.
- **Files:** Updates/extensions to `PactReactiveCoordinator.sol`, `PactDestinationReceiver.sol`, and `contracts/test/integration/M2ReplayAndOrdering.t.sol` (new).
- **Signatures & Events:** `DuplicateExecutionIgnored(bytes32 indexed executionId)`, `ConflictingExecution(bytes32 indexed executionId)` (`error`).
- **Authorization & Trust Boundaries:** `executionId` and `payloadHash` are recomputed on-chain at `PactDestinationReceiver` from decoded parameters (never trusted blindly from calldata).
- **Implementation Approach:** Governance uses `(sourceChainId, sourceContract, orgId, actionType, proposalRef, milestoneId)`; reconsideration uses `(chainId, contractAddress, txHash, logIndex)`. Duplicate `(executionId, payloadHash)` returns idempotently; mismatched `payloadHash` reverts `ConflictingExecution`.
- **Failure Conditions:** Replay of duplicate Reactive deliveries; conflicting parameter tampering; out-of-order cancel-before-approve.
- **Security Requirements:** `FR-013`, `SEC-008`, `SEC-009`, `AT-005`, `AT-011`.
- **Acceptance Criteria:** Duplicate callbacks are no-ops; conflicting callbacks revert; cancel-before-approve tombstones preserve solvency.
- **Tests & Evidence:** `M2ReplayAndOrdering.t.sol` (`evidence/m2/m205-replay-tests.txt`).
- **Estimated Time:** 3 hours.
- **Deployment & Funding:** None (local Foundry).
- **Stop Condition:** Any duplicate payment or conflicting payload acceptance.

### M2.06 — Autonomous Reconsideration, Acknowledgment & Failure Recovery
- **Objective & Dependencies:** Complete autonomous reconsideration loop (`LiquidityAvailable` + `ReconsiderationContinuationRequired`), destination acknowledgment tracking, and bounded retry/reauthorization recovery. Depends on: `M2.04`, `M2.05`.
- **Files:** `PactReactiveCoordinator.sol`, `PactDestinationReceiver.sol`, `contracts/test/integration/M2RecoveryAndReconsideration.t.sol` (new).
- **Signatures & Events:** `retryCallback(bytes32 executionId)` (`MAX_CALLBACK_RETRIES = 3`, cooldown enforced), `CallbackRetryScheduled(bytes32 indexed executionId, uint256 attempt)`, `CallbackAcknowledged(bytes32 indexed executionId)`.
- **Authorization & Trust Boundaries:** `CallbackAcknowledged` accepted only from `Base Sepolia` `PactDestinationReceiver`; retries bounded to `<= 3` attempts so failed callbacks cannot loop infinitely (`SEC-015`).
- **Implementation Approach:** Coordinator records `PENDING` dispatch on `requestCallbackV_1_0`, updates to `ACKNOWLEDGED` upon `CallbackExecutionAcknowledged` `LogRecord`, and allows bounded retry after cooldown if an external condition (e.g., revoked origin reauthorized or custody deficit resolved) caused destination revert.
- **Failure Conditions:** Infinite retry loop; stale reconsideration callback; dropped continuation after 25-item batch.
- **Security Requirements:** `FR-016`, `FR-017`, `SEC-015`, `AT-007`, `AT-016`, `PG-014`.
- **Acceptance Criteria:** Multi-batch (`>25` items) reconsideration completes via `ReconsiderationContinuationRequired`; revoked-origin recovery succeeds after `configureOrigin(..., true)` without contract edits.
- **Tests & Evidence:** `M2RecoveryAndReconsideration.t.sol` (`evidence/m2/m206-recovery-tests.txt`).
- **Estimated Time:** 4 hours.
- **Deployment & Funding:** None (local Foundry).
- **Stop Condition:** Unbounded retry or lost continuation batch.

### M2.07 — Security, Regression & Callback Gas Verification
- **Objective & Dependencies:** Execute full Foundry regression (preserving all 201 M1 tests + new M2 suites), adversarial M2 security tests, and end-to-end callback gas calibration carrying forward M1's `1,356,173`-gas measurement (`M107-OBS-02`). Depends on: `M2.06`.
- **Files:** `contracts/test/integration/M2EndToEndGasAndSecurity.t.sol` (new), `evidence/m2/m207-gas-calibration.txt`, `evidence/m2/m207-regression.txt`.
- **Signatures & Events:** Measures `CallbackProxy` stub -> `PactDestinationReceiver` -> `PactTreasury` full callstack gas for all 4 action types (including 25-item cold reconsideration).
- **Authorization & Trust Boundaries:** Verify `PactTreasury.sol` and `PactOrganizationRegistry.sol` remain completely unchanged from M1 (`ec0905d4...`, `1fddb7bd...`).
- **Implementation Approach:** Benchmark full destination callstack gas and set `CALLBACK_GAS_LIMIT` per action type with >= 30% safety margin above cold 25-item observation (`1,356,173` + receiver/proxy overhead -> `>= 2,000,000` gas for reconsideration).
- **Failure Conditions:** Any regression in M1's 201 tests; calibrated gas limit below observed cold path + overhead.
- **Security Requirements:** `VR-012`, `VR-015`, `SEC-001`–`SEC-015`, `M107-OBS-01`, `M107-OBS-02`.
- **Acceptance Criteria:** 100% pass rate across M1 (201/201) + M2 suites; calibrated `CALLBACK_GAS_LIMIT` documented and enforced.
- **Tests & Evidence:** Full `forge test`, `--fuzz-runs 10001`, 3-seed invariants, and gas calibration report.
- **Estimated Time:** 3 hours.
- **Deployment & Funding:** None (local Foundry).
- **Stop Condition:** Any M1 test failure or insufficient gas margin.

### M2.08 — Genuine Testnet Deployment & Financial Execution
- **Objective & Dependencies:** Deploy M1+M2 contracts to Base Sepolia (`84532`), Ethereum Sepolia (`11155111`), Unichain Sepolia (`1301`), and Reactive Lasna (`5318007`), fund operational accounts, and execute genuine cross-chain USDC financial journeys (`AT-001`–`AT-007`, `AT-019`, `PG-001`–`PG-014`). Depends on: `M2.07` + explicit owner deployment/funding authorization.
- **Files:** `contracts/script/DeployM2.s.sol`, `deployments/m2-addresses.json`, `evidence/m2/m208-live-tx-receipts.md`.
- **Authorization & Trust Boundaries:** Requires explicit owner authorization before broadcasting transactions or spending testnet ETH/lREACT/USDC. Verify all addresses from authoritative wallet records (`VR-005`).
- **Implementation Approach:** Deploy `PactOrganizationRegistry`, `PactTreasury`, `PactDestinationReceiver`, `PactGovernanceOrigin` (×3 chains), and `PactReactiveCoordinator` (Lasna); bind `setReactiveGateway`; register origins & subscriptions; run full `AT-001`–`AT-007` across all 3 origin routes + 2 isolated judge-style orgs.
- **Failure Conditions:** RPC/finality failure; underfunded `CallbackProxy` ETH or Lasna `lREACT` debt; callback revert on live network.
- **Security Requirements:** `SEC-020`, `VR-005`, `VR-013`, `AT-001`–`AT-007`, `AT-019`, `AT-024`.
- **Acceptance Criteria:** Raw tx hashes and canonical/finalized block receipts verified on all 4 networks for genuine Base Sepolia USDC settlement, cancellation, and autonomous reconsideration with AI/browser offline.
- **Tests & Evidence:** Live tx hashes, block numbers, and state reads in `evidence/m2/m208-live-tx-receipts.md`.
- **Estimated Time:** 4 hours.
- **Deployment & Funding Requirements:** Testnet ETH on `84532`, `11155111`, `1301` (deploy + `PactDestinationReceiver` callback reserve); `lREACT` on `5318007` (Coordinator deploy + `subscribe`/`requestCallbackV_1_0` reserve); Base Sepolia testnet USDC (`0x036C...CF7e`) for `AT-001`–`AT-007` & multi-org verification. Exact pre-flight balances verified via `cast balance` before broadcast.
- **Stop Condition:** Any unverified contract address, insufficient testnet balance, or unfinalized/reverted live callback.

### M2.09 — Final Integration Audit & Acceptance
- **Objective & Dependencies:** Audit all M2 contracts, live tx evidence, credential hygiene, and documentation reconciliation; submit M2 review package for owner acceptance. Depends on: `M2.08`.
- **Files:** `evidence/m2/m209-final-audit.md`, `evidence/m2/m209-checksums.txt`, `docs/CURRENT_STATUS.md`, `docs/PROGRESS.md`, `docs/DEPLOYMENTS.md`, `docs/TRANSACTION_EVIDENCE.md`.
- **Acceptance Criteria:** `>= 95/100` independent assessment; zero critical/high security defects; zero exposed credentials; all M2 requirements locally + live-verified.
- **Estimated Time:** 2 hours.
- **Deployment & Funding:** None.
- **Stop Condition:** Any unresolved live receipt mismatch or credential exposure.

---

## 4. Requirement Traceability (M2 Scope)

| Requirement(s) | M2 Sub-Milestone(s) | Verification Target |
|---|---|---|
| `FR-005`, `FR-006`, `SEC-003`, `SEC-005`, `AT-008`, `AT-019` | `M2.02`, `M2.03`, `M2.08` | Authenticated `PactGovernanceOrigin` on `{84532, 11155111, 1301}` + `LogRecord` emitter/topic binding |
| `FR-009`, `FR-014`, `AT-004` | `M2.03`, `M2.04`, `M2.08` | Autonomous Lasna -> Base Sepolia execution with AI & browser offline |
| `FR-013`, `SEC-008`, `SEC-009`, `AT-005`, `AT-011` | `M2.05`, `M2.08` | `executionId` + `payloadHash` replay/conflict protection at gateway + `PactTreasury` |
| `SEC-006`, `SEC-007`, `AT-009`, `AT-010` | `M2.04`, `M2.07`, `M2.08` | `CallbackProxy` (`0x476F...3585`) & `authorizedReactive` enforcement |
| `FR-016`, `FR-017`, `SEC-015`, `AT-007`, `AT-016`, `PG-014` | `M2.06`, `M2.07`, `M2.08` | Autonomous multi-batch reconsideration, ack tracking, bounded retries & origin-reauthorization recovery |
| `SEC-019`, `SEC-020`, `AT-001`–`AT-007`, `AT-024` | `M2.04`, `M2.08`, `M2.09` | Isolated ETH/lREACT service funding + genuine Base Sepolia USDC settlement & raw receipts |
| `PG-001`–`PG-014` | `M2.02`–`M2.08` | Multiple independent org journeys with dynamic inputs and no hardcoded demo paths |

---

## 5. Critical-Path Schedule (Competition Deadline: `2026-12-05 12:00 UTC-8` / `20:00 UTC`)

Current time: `2026-11-30 23:45 CET` (~`4 days, 21 hours` remaining until `2026-12-05 20:00 UTC`).

| Window | Milestone | Target Scope |
|---|---|---|
| **Day 1 (Dec 1)** | **M2 (`M2.01`–`M2.09`)** | ~25h engineering/verification: M2 contracts, Foundry tests, live 4-network deployment & genuine USDC execution (`AT-001`–`AT-007`, `AT-019`). |
| **Day 2 (Dec 2)** | **M3 (AI Integration)** | Ollama `qwen3.5:4b-q4_K_M` live evaluation against deployed M2 Base Sepolia contracts, tool validation, offline Reactive proof. |
| **Day 3 (Dec 3)** | **M4 (Frontend)** | Responsive public Next.js/React UI, traditional wallet connect, read-only public views, AI + Reactive Execution Center. |
| **Day 4 (Dec 4)** | **M5 (Security & E2E)** | Full E2E multi-org judge walkthroughs on live testnets, invariant/security regression, credential audit. |
| **Day 5 (Dec 5, before `12:00 UTC-8`)** | **M6 (Docs, Video & Submit)** | <3 min demo video, `QUICKSTART.md` / `JUDGE_WALKTHROUGH.md`, final DoraHacks submission & cutoff buffer. |

---

## 6. Remaining Uncertainties & Self-Assessment

### Remaining Uncertainties
1. **Live Callback Gas Overhead (`M107-OBS-02`):** Exact Base Sepolia gas overhead of `CallbackProxy` + `PactDestinationReceiver` on top of `1,356,173`-gas cold 25-item reconsideration is unmeasured on-chain until `M2.08`.
2. **Testnet Faucet / Balance Sufficiency:** Exact current wallet balances on `{84532, 11155111, 1301, 5318007}` must be verified via RPC before `M2.08` deployment.
3. **DoraHacks Submission Form Fields:** Direct HTTP returned 405 from CLI; exact form fields and cutoff (`2026-12-05 12:00 UTC-8`) should be confirmed in-browser before M6.
4. **Outstanding M0 Obligations:** M0.15 research and Python test portability remain tracked in `docs/CURRENT_STATUS.md`.

### VR-001–VR-015 Self-Assessment: **98/100**
- **Basis:** All repository contracts, M0 probe receipts, M1.07 audit artifacts, official Reactive Network infrastructure addresses, and DoraHacks deadline/judging criteria were verified directly before planning; all 9 sub-milestones include complete technical, security, gas (`1,356,173` carried forward), testing, funding, and stop-condition specifications; no implementation, deployment, or spending was performed.
- **Deduction (`-2`):** Live `CallbackProxy` gas overhead and DoraHacks browser form fields remain pending live verification in M2.08/M6.
