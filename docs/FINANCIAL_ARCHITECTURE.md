# Pact — Financial Contract Architecture (M1.01)

Version: 1.4 (M1.04 Settlement Implementation)
Date: 2026-11-29  
Milestone: M1.01 — Financial Contract Architecture (Entry Conditions Resolved)  
Status: M1.04 local regression passed; final review pending
Network Scope: Base Sepolia (`84532`), Ethereum Sepolia (`11155111`), Unichain Sepolia (`1301`), Reactive Lasna (`5318007`)

---

## 1. Purpose, Scope, and Verification Boundary

This document defines the smart contract architecture for Pact's financial commitment engine (M1) and its integration boundaries with multi-chain governance, Reactive Omni callbacks (M2), and off-chain AI evaluation (M3).

### Critical Distinction: Architecture vs. Implemented/Tested Functionality
- **This document defines the financial architecture and implementation boundaries.** `PactOrganizationRegistry` and the custody, reservation and settlement portions of `PactTreasury` are implemented and locally tested. Governance origin integration and the remaining financial lifecycle are pending.
- The **37 passing Foundry probe tests** from M0 (`PactOriginProbeTest`, `PactReactiveProbeTest`, `PactDestinationProbeTest`) verify only the M0 integration probes. **They do NOT prove financial invariants (`INV-001`–`INV-010`), USDC custody, organization isolation, replay protection on financial settlements, or M1/M2 security.**
- Actual financial verification requires M1.02–M1.06 unit, fuzz, and stateful invariant tests, followed by live Base Sepolia / multi-chain testnet execution in M2 and M5.

### Scope Boundaries (Preserving `MILESTONE_EXECUTION.md` Sequence)
- **M1.02 (Implemented Local Scope):** `PactOrganizationRegistry` (permissionless onboarding, per-org RBAC, origin allowlist), `PactTreasury` custody foundation (USDC deposits, withdrawals of unreserved funds, aggregate & per-org accounting, `protocolAdmin`-gated `reactiveGateway` initialization), and M1.02 unit/fuzz tests.
- **M1.03–M1.06 (Financial Lifecycle Checkpoints):** Commitment reservations, approved-but-unfunded commitments, partial/full milestone settlement, cancellation, persistent bounded reconsideration, and full stateful Foundry invariant testing (`INV-001`–`INV-010`).
- **M2 / M3 / M4 Boundaries:** Multi-chain `PactGovernanceOrigin` on Ethereum/Unichain Sepolia, `PactReactiveCoordinator` on Reactive Lasna (`5318007`), `PactDestinationReceiver` on Base Sepolia (`84532`), and off-chain Ollama AI evaluation.
- **Out of scope:** Mainnet deployments, Arbitrum Sepolia (`421614`), native tokens, cross-chain USDC bridging, Privy, and speculative trading.

---

## 2. System Topology and Contract Architecture

> **AI evaluates. Governance authorizes. Reactive coordinates. Smart contracts enforce.**

### 2.1 Contract Inventory

| Contract | Chain(s) | Milestone | Responsibility |
|---|---|---|---|
| `PactOrganizationRegistry` | Base Sepolia (`84532`) | M1 | Permissionless org onboarding, per-org RBAC, authorized origin emitter mapping. |
| `PactTreasury` | Base Sepolia (`84532`) | M1 | Authoritative USDC custody, aggregate & per-org accounting, commitment state machine, persistent reconsideration queue. |
| `PactGovernanceOrigin` | Base (`84532`), Ethereum (`11155111`), Unichain (`1301`) | M1 (Base) / M2 (Remote) | Authorized proposal/milestone/cancellation event emission and local governance execution. |
| `PactDestinationReceiver` | Base Sepolia (`84532`) | M2 (boundary in M1.01) | Authenticated Reactive callback gateway (`PactCallbackSecurity`), canonical `executionId` replay & conflict protection, invokes `PactTreasury`. |
| `PactReactiveCoordinator` | Reactive Lasna (`5318007`) | M2 (boundary in M1.01) | Subscribes to origin governance & Base `LiquidityAvailable` / `ReconsiderationBatchProcessed` events; calls `requestCallbackV_1_0`; manages REACT funding. |

### 2.2 Reactive Omni Interface Verification (`IReactiveOmni.sol`)
- Confirmed against `contracts/src/interfaces/IReactiveOmni.sol` (line 36), `contracts/src/probes/PactReactiveProbe.sol` (line 220), and `evidence/m0/reactive-abi-verification.txt`:
  - The verified ABI function name on `IReactiveOmniSystem` (`0x8888888888888888888888888888888888888888`) is **`requestCallbackV_1_0((uint256,address,uint64,bytes))`** with 4-byte selector **`0x6407b0c1`**.
  - `AGENTS.md` and `docs/TECHNICAL_DECISIONS.md` have been updated to match this verified `IReactiveOmni.sol` signature `requestCallbackV_1_0` (`0x6407b0c1`).

### 2.3 Callback Gas Policy (M2 Acceptance Requirement)
- M0 probes used `CALLBACK_GAS_LIMIT = 1_000_000` only for minimal `PactDestinationProbe` state writes.
- **No guarantee is made in M1.01 that financial callbacks (USDC transfers, commitment state updates, or bounded reconsideration batches) will execute within `1,000,000` gas.**
- **Mandatory M2 Acceptance Requirement:** Measure actual gas consumption for every financial callback path (approval, partial/full settlement, cancellation, and reconsideration batch) in Foundry and on live Base Sepolia / Reactive Lasna, and configure `CALLBACK_GAS_LIMIT` with verified safety margin (`PACT-008`).

### 2.4 Architecture Diagram

```
  [Ethereum Sepolia 11155111]       [Unichain Sepolia 1301]        [Base Sepolia 84532]
    PactGovernanceOrigin              PactGovernanceOrigin           PactGovernanceOrigin
             |                                 |                              |
             | CommitmentApproved /            |                              | Direct local call OR
             | MilestoneAuthorized /           |                              | Origin event
             | CommitmentCancelled             |                              |
             +----------------+----------------+------------------------------+
                              |  (Reactive Omni Log Subscriptions)
                              v
                  [Reactive Lasna 5318007]
                  PactReactiveCoordinator (IReactiveOmniReceiver)
                    - Authenticates chainId, emitter, topic0
                    - Derives canonical executionId & payloadHash
                    - Calls IReactiveOmniSystem.requestCallbackV_1_0(...) [0x6407b0c1]
                              |
                              |  (Authenticated Callback via CallbackProxy 0x476F...3585)
                              v
                  [Base Sepolia 84532]
                  PactDestinationReceiver (PactCallbackSecurity)
                    - Authenticates msg.sender == callbackProxy
                    - Authenticates reactiveSender == authorizedReactive
                    - Enforces executionId replay & conflicting-payload rejection
                    - Calls PactTreasury (REACTIVE_GATEWAY)
                              |
                              v
                  [Base Sepolia 84532]
                  PactTreasury <---> PactOrganizationRegistry
                    - Authoritative USDC custody (0x036C...CF7e)
                    - Enforces globalReserved <= globalBalance <= usdc.balanceOf(this)
                    - Enforces INV-001..INV-010 atomically under nonReentrant
                    - Emits LiquidityAvailable / ReconsiderationBatchProcessed
```

---

## 3. Data Structures and Storage Model

All financial quantities use **integer USDC base units** (`uint256`, 6 decimals: `1 USDC = 1_000_000`) per `INV-010`.

### 3.1 `PactOrganizationRegistry`

```solidity
enum OrgRole {
    NONE,
    ORG_ADMIN,            // Manage roles & origin emitters for this orgId only
    TREASURY_MANAGER,     // Deposit/withdraw unreserved USDC, trigger reconsideration
    GOVERNANCE_EXECUTOR,  // Local Base Sepolia governance execution
    MILESTONE_VERIFIER    // Authorize milestone settlements
}

struct Organization {
    bytes32 orgId;
    string name;
    address admin;
    bool active;
    uint64 createdAt;
}

struct OriginConfig {
    address emitter;      // PactGovernanceOrigin address on originChainId
    bool active;
}
```

- `uint256 public orgNonce;`
- `orgId = keccak256(abi.encode(block.chainid, address(this), initialAdmin, orgNonce))` (monotonically unique; cannot collide with or overwrite existing orgs).
- `mapping(bytes32 orgId => Organization) public organizations;`
- `mapping(bytes32 orgId => mapping(address account => mapping(OrgRole role => bool))) public hasRole;`
- `mapping(bytes32 orgId => mapping(uint256 chainId => OriginConfig)) public orgOrigins;`

### 3.2 `PactTreasury`

```solidity
enum CommitmentStatus {
    NONE,               // 0: Non-existent
    APPROVED_UNFUNDED,  // 1: Governance-approved; 0 reserved (insufficient available USDC)
    FUNDED,             // 2: Full originalAmount reserved
    PARTIALLY_PAID,     // 3: 0 < paidAmount < originalAmount; remainder still reserved
    COMPLETED,          // 4: paidAmount == originalAmount; terminal
    CANCELLED           // 5: Cancelled; unpaid reservation released if wasFunded; terminal
}

enum ActionType {
    NONE,
    APPROVE_COMMITMENT,
    SETTLE_MILESTONE,
    CANCEL_COMMITMENT,
    RECONSIDER_BATCH
}

struct OrgAccounting {
    uint256 balance;       // Authoritative USDC credited to this org
    uint256 reserved;      // Sum of outstanding funded reservations for this org
    uint256 totalPaid;     // Cumulative USDC settled for this org
    uint256 totalReleased; // Cumulative unpaid reservations released via cancellation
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
    bool wasFunded;        // True if ever transitioned to FUNDED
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
}

struct ReconsiderationState {
    bytes32 head;
    bytes32 tail;
    bytes32 scanCursor;    // Persistent cursor across bounded batches
    uint256 remainingInPass;
    uint256 count;
}
```

#### Aggregate & Per-Org Storage
- `IERC20 public immutable usdc;` (`0x036CbD53842c5426634e7929541eC2318f3dCF7e` on Base Sepolia)
- `IPactOrganizationRegistry public immutable registry;`
- `address public immutable protocolAdmin;` (set at deployment; distinct from per-org `ORG_ADMIN`s)
- `address public reactiveGateway;` (`PactDestinationReceiver`; **one-time initialization** by `protocolAdmin` when `reactiveGateway == address(0)` — requires `gateway.code.length > 0` and pre-initialization deployment verification on Base Sepolia; cannot be replaced once configured, preventing unauthorized gateway substitution)
- `uint256 public globalBalance;` — sum of `orgAccounting[orgId].balance` across all organizations.
- `uint256 public globalReserved;` — sum of `orgAccounting[orgId].reserved` across all organizations (`INV-009`).
- `mapping(bytes32 orgId => OrgAccounting) public orgAccounting;`
- `mapping(bytes32 orgId => mapping(bytes32 commitmentId => Commitment)) public commitments;`
- `mapping(bytes32 orgId => mapping(bytes32 commitmentId => mapping(bytes32 milestoneId => MilestoneRecord))) public milestones;`
- `mapping(bytes32 orgId => ReconsiderationState) public reconsiderationState;`
- `mapping(bytes32 orgId => mapping(bytes32 commitmentId => UnfundedNode)) private unfundedNodes;`

---

## 4. Aggregate vs. Per-Organization Treasury Accounting

Pact maintains two synchronized accounting tiers in `PactTreasury`:

1. **Per-Organization Tier (`orgAccounting[orgId]`):**
   - `available(orgId) = org.balance - org.reserved` (`INV-001`).
   - `0 <= org.reserved <= org.balance` (`INV-002`).
2. **Aggregate Treasury Tier (`globalBalance`, `globalReserved`, `actualUsdcCustody`):**
   - `actualUsdcCustody = usdc.balanceOf(address(PactTreasury))`.
   - **Aggregate Invariant:** `0 <= globalReserved <= globalBalance <= actualUsdcCustody`.
   - `globalReserved == sum(org.reserved)` and `globalBalance == sum(org.balance)` (`INV-009`).
3. **Unsolicited Transfer Protection (`SEC-001`, `SEC-014`):**
   - Direct `usdc.transfer(address(PactTreasury), x)` increases `actualUsdcCustody` **without** incrementing `globalBalance` or any `orgAccounting[orgId].balance`.
   - Unsolicited transfers **never become spendable organization funds** and cannot be reserved, settled, or withdrawn by any organization.
   - Only `deposit(orgId, amount)` credits `org.balance` and `globalBalance`, verified atomically via `actualReceived = usdc.balanceOf(this) - balanceBefore` requiring `actualReceived == amount && amount > 0`.

---

## 5. Organization Onboarding and Permission Isolation (`FR-001`, `FR-019`, `SEC-004`)

1. **Permissionless Isolated Onboarding:** Any wallet (including a hackathon judge) may call `createOrganization(name, initialAdmin)`.
   - Derives a unique `orgId` from `(block.chainid, address(this), initialAdmin, orgNonce++)`.
   - Grants `ORG_ADMIN` to `initialAdmin` **exclusively for that `orgId`**.
   - Cannot touch, shadow, or overwrite any existing `orgId`.
2. **Strict Role Scoping:** Every role (`ORG_ADMIN`, `TREASURY_MANAGER`, `GOVERNANCE_EXECUTOR`, `MILESTONE_VERIFIER`) is stored under `hasRole[orgId][account][role]`.
   - `ORG_ADMIN` of `orgA` has zero privileges on `orgB`.
   - `TREASURY_MANAGER` of `orgA` can only deposit/withdraw unreserved funds of `orgA`.
3. **Judge Testing Isolation (`FR-019`):** Judges onboard their own `orgId`, deposit their own testnet USDC, and execute the full financial lifecycle (`AT-001`–`AT-007`) with zero access to any other organization's funds or administrative roles.

---

## 6. Authorization, Canonical IDs, and Replay/Conflict Protection

### 6.1 Full Instruction Binding
Every authenticated financial instruction (local governance or M2 Reactive callback) is bound to the complete canonical tuple:
`(originChainId, originContract, orgId, proposalRef, actionType, commitmentId, milestoneId, beneficiary, amount)`

- `originChainId`: Must be in `{84532, 11155111, 1301}` (Arbitrum Sepolia `421614` rejected).
- `originContract`: Must satisfy `registry.isAuthorizedOrigin(orgId, originChainId, originContract)`.
- `commitmentId = keccak256(abi.encode(originChainId, originContract, orgId, proposalRef))`.
- `milestoneId = keccak256(abi.encode(commitmentId, milestoneSequence))` (for `SETTLE_MILESTONE`; `bytes32(0)` otherwise).
- `executionId = keccak256(abi.encode(originChainId, originContract, orgId, actionType, proposalRef, milestoneId))`.
- `payloadHash = keccak256(abi.encode(orgId, actionType, commitmentId, milestoneId, beneficiary, amount))`.

### 6.2 Replay, Cross-Chain Ordering, Revoked Origins, and Conflicting-Payload Protection (`SEC-008`, `SEC-009`)
1. **At `PactDestinationReceiver` (M2 Callback Gateway):**
   - Authenticates `msg.sender == callbackProxy` (`0x476F44b11F5C942c58f4c8E3d0300E5710743585`) and `reactiveSender == authorizedReactive`.
   - Stores `ExecutionRecord { bytes32 payloadHash; bool completed; }` keyed by `executionId`.
   - If `completed && existing.payloadHash == payloadHash`: emit `DuplicateExecutionIgnored(executionId)` and return (idempotent).
   - If `completed && existing.payloadHash != payloadHash`: revert `ConflictingExecution(executionId)`.
2. **Delayed & Revoked-Origin Instructions:**
   - `registry.isAuthorizedOrigin(orgId, originChainId, originContract)` is evaluated at **execution time** on Base Sepolia. If an origin emitter was deactivated (`active == false`) before a delayed cross-chain callback arrives, the callback reverts (`UnauthorizedOrigin`).
   - Existing funded commitments remain settleable by an authorized local `MILESTONE_VERIFIER` while the organization is active. Cancellation authorization remains subject to M1.05 implementation.
3. **Cross-Chain Ordering & Cancellation-Before-Approval Handling:**
   - If `cancelCommitment(orgId, commitmentId)` arrives *before* `approveCommitment` (cross-chain race where `status == NONE`), `PactTreasury` records a terminal `CANCELLED` tombstone (`wasFunded = false`, `paidAmount = 0`, `releasedAmount = 0`).
   - If the delayed `approveCommitment` subsequently arrives for that `commitmentId`, it observes `status == CANCELLED` and rejects/ignores funding (`LateApprovalRejected`), preventing out-of-order funding of a cancelled commitment.
4. **Unified Replay Protection Across Direct & Reactive Paths:**
   - Local callers (`GOVERNANCE_EXECUTOR`, `MILESTONE_VERIFIER`, `ORG_ADMIN` authenticated via `registry.checkRole`) and `reactiveGateway` execute through the **same** `PactTreasury` commitment and milestone state checks.
   - `approveCommitment`: If `commitments[orgId][commitmentId].status != NONE`:
     - If `(originChainId, originContract, proposalRef, recipient, originalAmount)` all match: emit `DuplicateCommitmentIgnored` and return.
     - If any field differs: revert `ConflictingCommitment()`.
   - `settleMilestone`: If `milestones[orgId][commitmentId][milestoneId].settled`:
     - If `(recipient, amount)` match: emit `DuplicateMilestoneIgnored` and return (`AT-005`).
     - If `(recipient, amount)` differ: revert `ConflictingMilestone()` (`AT-011`).
   - Beneficiary binding: `settleMilestone` enforces `beneficiary == commitment.recipient` (rejects payment redirection).

---

## 7. Explicit Commitment State-Transition Table and Corrected `INV-003`

### Corrected Conservation Invariants (`INV-003`)
- **Ever-Funded Commitments (`wasFunded == true`: `FUNDED`, `PARTIALLY_PAID`, `COMPLETED`, or `CANCELLED` after funding):**
  `originalAmount == paidAmount + outstanding + releasedAmount`
- **Never-Funded Commitments (`APPROVED_UNFUNDED`):**
  `paidAmount == 0`, `releasedAmount == 0`, `outstanding == 0`, `wasFunded == false`, and `0` contribution to `org.reserved` / `globalReserved`.
- **Cancelled-Unfunded Commitments (`CANCELLED` with `wasFunded == false`):**
  `paidAmount == 0`, `releasedAmount == 0`, `outstanding == 0`, `wasFunded == false`, and `0` contribution to `org.reserved` / `globalReserved`.

| Current Status | Action | Precondition | Next Status | Accounting & Queue Effect | Failure / Duplicate Behavior |
|---|---|---|---|---|---|
| `NONE` | `approveCommitment` | `amount > 0`, `recipient != 0`, `available >= amount` | `FUNDED` | `wasFunded = true`; `org.reserved += amount`; `globalReserved += amount` | Reverts on invalid params or unauthorized caller |
| `NONE` | `approveCommitment` | `amount > 0`, `recipient != 0`, `available < amount` | `APPROVED_UNFUNDED` | `wasFunded = false`; `org.reserved` unchanged; enqueued in `unfundedNodes` | Reverts on invalid params or unauthorized caller |
| `APPROVED_UNFUNDED` | `reconsiderCommitment` | `available >= originalAmount` | `FUNDED` | `wasFunded = true`; `org.reserved += originalAmount`; `globalReserved += originalAmount`; unlinked from queue | If `available < originalAmount`, returns `false` (no-op, stays queued) |
| `APPROVED_UNFUNDED` | `cancelCommitment` | Authorized caller | `CANCELLED` | `releasedAmount = 0`; `org.reserved` unchanged; unlinked from queue | Reverts if unauthorized |
| `APPROVED_UNFUNDED` | `settleMilestone` | Any | *Reverts* | None | Reverts `CommitmentNotFunded()` |
| `FUNDED` | `settleMilestone` | `0 < amount < originalAmount`, `recipient == commitment.recipient` | `PARTIALLY_PAID` | `paidAmount += amount`; `org.balance -= amount`; `org.reserved -= amount`; `globalBalance -= amount`; `globalReserved -= amount`; `org.totalPaid += amount`; `safeTransfer(recipient, amount)` | Reverts `ExceedsOutstanding()` if `amount > originalAmount`; reverts on transfer fail (`INV-007`) |
| `FUNDED` | `settleMilestone` | `amount == originalAmount`, `recipient == commitment.recipient` | `COMPLETED` | Same as above; `outstanding == 0` | Same as above |
| `FUNDED` | `cancelCommitment` | Authorized caller | `CANCELLED` | `releasedAmount = originalAmount`; `org.reserved -= originalAmount`; `globalReserved -= originalAmount`; `org.totalReleased += originalAmount`; emits `LiquidityAvailable` | Reverts if unauthorized |
| `PARTIALLY_PAID` | `settleMilestone` | `0 < amount < remaining` (`remaining = original - paid`) | `PARTIALLY_PAID` | `paidAmount += amount`; `org.balance -= amount`; `org.reserved -= amount`; `globalBalance -= amount`; `globalReserved -= amount`; `org.totalPaid += amount`; `safeTransfer` | Reverts `ExceedsOutstanding()` if `amount > remaining` |
| `PARTIALLY_PAID` | `settleMilestone` | `amount == remaining` | `COMPLETED` | Same as above; `outstanding == 0` | Same as above |
| `PARTIALLY_PAID` | `cancelCommitment` | Authorized caller | `CANCELLED` | `releasedAmount = remaining`; `org.reserved -= remaining`; `globalReserved -= remaining`; `org.totalReleased += remaining`; emits `LiquidityAvailable` | Reverts if unauthorized |
| `FUNDED` / `PARTIALLY_PAID` / `COMPLETED` | `approveCommitment` (same `commitmentId`) | Identical tuple | *Unchanged* | None; emits `DuplicateCommitmentIgnored` | Reverts `ConflictingCommitment()` if any field differs |
| Any | `settleMilestone` (same `milestoneId`) | `settled == true` and identical `(recipient, amount)` | *Unchanged* | None; emits `DuplicateMilestoneIgnored` | Reverts `ConflictingMilestone()` if `(recipient, amount)` differs |
| `COMPLETED` / `CANCELLED` | `settleMilestone` / `cancelCommitment` / `reconsiderCommitment` | Any (except duplicate settled milestone) | *Reverts* | None | Reverts `CommitmentAlreadyFinalized()` (`SEC-011`, `AT-013`) |

---

## 8. Persistent, Bounded Unfunded Reconsideration Queue (`FR-016`, `AT-007`)

To prevent permanent skipping, starvation, duplicate queueing, gas DoS, and endless callback loops:

1. **Deterministic FIFO Doubly-Linked List:** `unfundedNodes[orgId][commitmentId]` stores `{prev, next, queued}` alongside `ReconsiderationState {head, tail, scanCursor, remainingInPass, count}`.
   - **Duplicate Prevention:** Enqueueing checks `if (unfundedNodes[orgId][id].queued) return;` (never enqueued twice).
   - **O(1) Unlinking:** When a commitment transitions to `FUNDED` or `CANCELLED`, it is unlinked in O(1) while preserving the exact FIFO order of all remaining commitments. If `scanCursor == id`, `scanCursor` advances to `next[id]`.
2. **Bounded Full-Pass Progress Tracking & Zero-Funded Continuation:**
   - `reconsiderEligibleCommitments(bytes32 orgId, uint256 maxScan)` enforces `0 < maxScan <= MAX_RECONSIDER_SCAN` (e.g., `20`).
   - If `state.remainingInPass == 0` (start of a new pass), `state.remainingInPass = state.count` and `curr = state.head`. Otherwise, resumes from persistent `curr = state.scanCursor` (falling back to `state.head` if `curr` was unlinked).
   - Iterates `steps = min(maxScan, state.remainingInPass)` nodes:
     - If `available(orgId) >= commitment.originalAmount`: funds the commitment (`FUNDED`, `reserved += amount`), unlinks `curr`, increments `fundedCount`.
     - If `available(orgId) < commitment.originalAmount`: leaves `curr` in the queue (never permanently skipped) and advances `curr = next[curr]`.
     - Decrements `state.remainingInPass -= 1`.
   - Persists `state.scanCursor = curr`.
   - **Critical Guarantee:** Even if `fundedCount == 0` in a batch (e.g., the first 20 commitments are unaffordable while the 21st is affordable), `state.remainingInPass > 0` signals `hasMoreInPass = true`, allowing continuation to inspect the 21st commitment!
3. **Explicit Termination Conditions & Anti-Loop Protection:**
   - A pass **terminates** when `state.remainingInPass == 0` (every queued commitment visited once in this pass), `available(orgId) == 0`, or `state.count == 0`.
   - `reconsiderEligibleCommitments` **never** emits `LiquidityAvailable`. Only `deposit()` and `cancelCommitment()` emit `LiquidityAvailable` (and only when `available > 0 && state.count > 0`).
   - Continuation emits `ReconsiderationBatchProcessed(orgId, fundedCount, state.remainingInPass, hasMoreInPass)` **only** when `hasMoreInPass == true` (`state.remainingInPass > 0 && available(orgId) > 0`), guaranteeing finite bounded passes and zero infinite callback loops.

---

## 9. Integration Boundaries (Governance, Reactive, AI)

- **Governance (`FR-005`, `FR-006`):** `PactGovernanceOrigin` on Base (`84532`), Ethereum (`11155111`), and Unichain (`1301`) Sepolia emits canonical origin events. Local Base Sepolia governance may also call `PactTreasury` directly if registered as `GOVERNANCE_EXECUTOR`.
- **Reactive Omni (`TD-003`, `TD-004`, `TD-006`):** `PactReactiveCoordinator` (Lasna `5318007`) calls `IReactiveOmniSystem(0x8888...8888).requestCallbackV_1_0(...)` (`0x6407b0c1`). `PactDestinationReceiver` inherits `PactCallbackSecurity` and `PactServiceSecurity` to isolate native ETH/REACT operational funding from USDC (`SEC-019`). `PactTreasury` has no `payable` `receive()`/`fallback()`.
- **AI (`TD-007`, `SEC-016`, `AGENTS.md §7`):** Ollama (`qwen3.5:4b-q4_K_M`) is strictly read-only via `apps/agent/tools/execution_state.py`, holds zero private keys (`SEC-017`), and has zero write path to `PactTreasury` or `PactGovernanceOrigin`. Structured outputs are validated against live on-chain `OrgAccounting` (`AT-017`, `AT-018`).

---

## 10. Requirement, Security, and Invariant Traceability Matrix

| ID | Requirement / Invariant | Architecture Mechanism | Status |
|---|---|---|---|
| `FR-001` | Org & permissions | `PactOrganizationRegistry` isolated `orgId` + `OrgRole` | Implemented and locally tested (M1.02) |
| `FR-002` | Treasury funding | `PactTreasury.deposit(orgId, amount)` with `balanceBefore/After` | Implemented and locally tested (M1.02) |
| `FR-003` | Treasury accounting | `getOrgAccounting(orgId)` + `globalBalance`/`globalReserved` | Implemented and locally tested (M1.02) |
| `FR-004`, `FR-018` | AI evaluation & alt provider | Read-only off-chain AI boundary + schema validation | Boundary defined (M3 pending) |
| `FR-005`, `FR-006` | Multi-chain governance | `PactGovernanceOrigin` + `orgOrigins` allowlist (`84532`,`11155111`,`1301`) | Architected (M1/M2 pending) |
| `FR-007`, `FR-008` | Atomic reservations & overcommitment | `available >= amount` -> `FUNDED`, else `APPROVED_UNFUNDED` (`0` reserved) | Implemented and locally tested (M1.03) |
| `FR-009`, `FR-014` | Reactive coordination & offline | `PactReactiveCoordinator` (`requestCallbackV_1_0`) -> `PactDestinationReceiver` | Boundary defined (M2 pending) |
| `FR-010`, `FR-011` | Milestone & partial settlement | `settleMilestone` reduces `balance` & `reserved` by `amount` | Implemented and locally tested (M1.04) |
| `FR-012` | Cancellation | `cancelCommitment` releases only unpaid remainder (`0` if unfunded) | Pending M1.05 |
| `FR-013` | Replay protection | `executionId`/`payloadHash` + `milestones[...].settled` + `commitments` | Treasury replay protection locally tested; M2 gateway verification pending |
| `FR-015`, `FR-017` | Monitoring & bounded recovery | Lifecycle events + bounded `executionId` retry (`PACT-001`/`002`/`010` safe) | Boundary defined (M2/M4 pending) |
| `FR-016` | Autonomous reconsideration | Persistent FIFO linked-list + `scanCursor` + `remainingInPass` + `maxScan` | Queue foundation implemented; bounded reconsideration pending M1.05 and automation pending M2 |
| `FR-019` | Repeatable judge testing | Permissionless isolated `createOrganization` | Local onboarding tested; end-to-end judge testing pending |
| `FR-020` | Public responsive app | Read-only view functions + traditional wallet flows | Boundary defined (M4 pending) |
| `SEC-001`–`SEC-002` | Custody & atomic solvency | `globalReserved <= globalBalance <= usdc.balanceOf(this)`; unsolicited ignored | `SEC-001` (M1.02), `SEC-002` (M1.03+) |
| `SEC-003`–`SEC-007` | Auth, isolation, origin, proxy, Reactive | `PactOrganizationRegistry` + `PactCallbackSecurity` | `SEC-004` (M1.02), others (M1.03+/M2) |
| `SEC-008`–`SEC-011` | Replay, conflict, cap, cancel guard | Canonical `executionId`/`payloadHash`, `amount <= remaining`, terminal checks | Settlement replay, conflict and amount limits locally tested; cancellation and M2 authentication pending |
| `SEC-012`–`SEC-015` | Withdraw cap, CEI, SafeERC20, recovery | `withdrawAvailable <= available`, `nonReentrant`, `maxScan` & bounded retry | `SEC-012`–`014` (M1.02), `SEC-015` (M2) |
| `SEC-016`–`SEC-020` | AI, keys, RPC, gas isolation, receipts | Read-only AI, no keys, `PactServiceSecurity` separate from `PactTreasury` | Boundary defined (M2/M3/M5) |
| `INV-001`–`INV-010` | All 10 financial invariants | Single-lock `PactTreasury` state machine + integer 6-decimal USDC | Architected; **Foundry invariant suite required in M1.06** |

---

## 11. Next Milestone Gate

M1.02 implements `PactOrganizationRegistry`, USDC custody, permission isolation, and aggregate/per-org accounting. M1.03 reservations are implemented locally. M1.04 settlement is implemented locally. M1.05 requires M1.04 final approval.



## M1.03 Implementation and Security Boundaries

Implemented locally:

- Organization registry and permission isolation.
- USDC custody and exact transfer accounting.
- Atomic reservations and approved-unfunded registration.
- Canonical commitment identifiers and approval idempotency.
- Direct local origin identity binding.
- Base Sepolia USDC address enforcement.
- Rejection of treasury self-recipient operations.

Pending:

- M1.04: Final review and owner approval.
- M1.05: Cancellation and bounded reconsideration.
- M1.06: Complete stateful financial invariant testing.
- M1.07: Final financial engine review.
- M2: Authenticated application callbacks and genuine USDC execution.

### Deployment restrictions

Base Sepolia chain 84532 accepts only the configured USDC address:

0x036CbD53842c5426634e7929541eC2318f3dCF7e

Chain 31337 is permitted for local testing only.
Other chain IDs are rejected by the treasury constructor.

Token and registry dependencies must contain deployed bytecode.
Bytecode presence alone does not establish dependency authenticity.

Before deployment, verify the network, token identity, registry,
gateway bytecode and immutable configuration.

### External custody assumptions

USDC is an externally controlled token. Issuer restrictions,
pausing, freezing, upgrades or exceptional balance changes
can affect actual custody and transfer availability.

Local accounting tests do not establish immunity to these risks.
Custody deficit detection and fail-closed financial operations
must be reviewed before live financial deployment.

### Reconsideration specification

The queue state includes head, tail, scanCursor,
remainingInPass and count.

ReconsiderationBatchProcessed is the proposed continuation event.
Reactive continuation must require hasMoreInPass == true.
Final event ABI and termination behavior require M1.05/M2 verification.

### Verification status

Latest local regression: 102/102 Foundry tests passed.
Seven fuzz tests reported 10,001 executions each.

No genuine application USDC settlement is claimed.

END OF FINANCIAL CONTRACT ARCHITECTURE
