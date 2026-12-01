# Pact — Financial Contract Architecture (M1.01)

Version: 1.6 (M1.07 Final Financial Engine Audit Reconciliation)
Date: 2026-11-30
Milestone: M1.01–M1.07 — Financial Contract Architecture & Audit
Status: M1.06 approved at 98/100; M1.07 approved at 96/100 and published (M1 closed out locally; M2 pending M2 execution authorization)
Network Scope: Base Sepolia (`84532`), Ethereum Sepolia (`11155111`), Unichain Sepolia (`1301`), Reactive Lasna (`5318007`)

---

## 1. Purpose, Scope, and Verification Boundary

This document defines the smart contract architecture for Pact's financial commitment engine (M1) and its integration boundaries with multi-chain governance, Reactive Omni callbacks (M2), and off-chain AI evaluation (M3).

### Critical Distinction: Architecture vs. Implemented/Tested Functionality
- **This document defines the financial architecture and implementation boundaries.** `PactOrganizationRegistry` and `PactTreasury` (custody, reservations, partial/full milestone settlement, cancellation, cancellation tombstones, and bounded reconsideration) are implemented, locally unit/fuzz-tested, and verified with 3-seed stateful invariants (`INV-001`–`INV-010`). Live multi-chain governance and Reactive integration remain pending M2.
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
| `PactReactiveCoordinator` | Reactive Lasna (`5318007`) | M2 (boundary in M1.01) | Proposed: subscribes to origin governance & Base `LiquidityAvailable` / `ReconsiderationContinuationRequired` events; calls `requestCallbackV_1_0`; manages REACT funding. |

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
- `mapping(bytes32 orgId => uint64 epoch) private _orgEpochs;` (`1` on creation; incremented atomically on state-changing `transferOrgAdmin` and `setOrganizationActive`, exposed via `orgEpoch(bytes32)`).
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
    uint256 sequence;
}

struct ReconsiderationState {
    bytes32 head;
    bytes32 tail;
    bytes32 scanCursor;    // Persistent cursor across bounded batches
    uint256 remainingInPass;
    uint256 count;
    uint256 lastSequence;
    uint256 passEndSequence;
    uint256 liquidityVersion;
    uint256 passLiquidityVersion;
    uint256 completedLiquidityVersion;
}
```

#### Aggregate & Per-Org Storage
- `IERC20Minimal public immutable usdc;` (`0x036CbD53842c5426634e7929541eC2318f3dCF7e` on Base Sepolia)
- `IPactOrganizationRegistry public immutable registry;`
- `address public immutable protocolAdmin;` (set at deployment; distinct from per-org `ORG_ADMIN`s)
- `address public reactiveGateway;` (`PactDestinationReceiver`; **one-time initialization** by `protocolAdmin` when `reactiveGateway == address(0)` — requires `gateway.code.length > 0` and pre-initialization deployment verification on Base Sepolia; cannot be replaced once configured, preventing unauthorized gateway substitution)
- `uint256 public globalBalance;` — sum of `orgAccounting[orgId].balance` across all organizations.
- `uint256 public globalReserved;` — sum of `orgAccounting[orgId].reserved` across all organizations (`INV-009`).
- `mapping(bytes32 => OrgAccounting) private _orgAccounting;`
- `mapping(bytes32 => mapping(bytes32 => Commitment)) private _commitments;`
- `mapping(bytes32 => mapping(bytes32 => mapping(bytes32 => MilestoneRecord))) private _milestones;`
- `mapping(bytes32 => ReconsiderationState) private _reconsiderationState;`
- `mapping(bytes32 => mapping(bytes32 => UnfundedNode)) private _unfundedNodes;`

---

## 4. Aggregate vs. Per-Organization Treasury Accounting

Pact maintains two synchronized accounting tiers in `PactTreasury`:

1. **Per-Organization Tier (`orgAccounting[orgId]`):**
   - `available(orgId) = org.balance - org.reserved` (`INV-001`).
   - `0 <= org.reserved <= org.balance` (`INV-002`).
2. **Aggregate Treasury Tier (`globalBalance`, `globalReserved`, `actualUsdcCustody`):**
   - `actualUsdcCustody = usdc.balanceOf(address(PactTreasury))`.
   - **Normal-Operation Custody Condition & Fail-Closed Deficit Behavior:** Under normal ERC-20 custody, `0 <= globalReserved <= globalBalance <= actualUsdcCustody`. However, external token events (e.g., issuer freeze/seize/burn or external balance reduction) can cause `actualUsdcCustody < globalBalance`. `PactTreasury` does **not** assume unconditional custody solvency: `_requireSolventCustody()` enforces `actualUsdcCustody >= globalBalance` fail-closed before `withdrawAvailable`, `approveCommitment`, `settleMilestone`/`settleRemoteMilestone`, and `reconsiderCommitments`/`reconsiderRemoteCommitments`, reverting with `CustodyDeficit(globalBalance, actualCustody)`. `cancelCommitment`/`cancelRemoteCommitment` remain permitted during a deficit so organizations can still release reservations; recovery requires restoring external USDC custody to at least `globalBalance`.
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
   - `TREASURY_MANAGER` of `orgA` can only withdraw unreserved funds of `orgA` (`deposit(orgId, amount)` is permissionless for any active `orgId` with exact `balanceAfter - balanceBefore == amount` verification).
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
- `executionId` (Proposed M2 Gateway Design):
  - For governance instructions (`APPROVE_COMMITMENT`, `SETTLE_MILESTONE`, `CANCEL_COMMITMENT`): proposed `executionId = keccak256(abi.encode(originChainId, originContract, orgId, actionType, proposalRef, milestoneId))` (exact final M2 derivation to be verified in M2).
  - For `RECONSIDER_BATCH` (proposed M2 design, deferred to M2 for finalization): `LiquidityAvailable(bytes32 indexed orgId, uint256 available)` and `ReconsiderationContinuationRequired(bytes32 indexed orgId, uint256 remainingInPass, uint256 liquidityVersion)` do not emit `proposalRef` or `milestoneId`. M2 must derive reconsideration `executionId` only from available `LogRecord` fields (such as `(sourceChainId, emitter, txHash, logIndex)` or `(orgId, eventTopic, remainingInPass, liquidityVersion)`), distinguishing:
    1. **Legitimate successive batches:** Distinct continuation/liquidity events (`txHash`/`logIndex` or updated `(remainingInPass, liquidityVersion)`) yield distinct `executionId`s.
    2. **Duplicate deliveries:** Redelivery of the same `LogRecord` produces the same `(executionId, payloadHash)` and is ignored idempotently by `PactDestinationReceiver`.
    3. **Stale callbacks:** Delayed callbacks for an already-completed `liquidityVersion` are safely no-op'd by `PactTreasury.reconsiderRemoteCommitments` (`completedLiquidityVersion == liquidityVersion && remainingInPass == 0`).
- `payloadHash = keccak256(abi.encode(orgId, actionType, commitmentId, milestoneId, beneficiary, amount))` (proposed M2 gateway payload binding).

### 6.2 Replay, Cross-Chain Ordering, Revoked Origins, and Conflicting-Payload Protection (`SEC-008`, `SEC-009`)
1. **At `PactDestinationReceiver` (M2 Callback Gateway):**
   - Authenticates `msg.sender == callbackProxy` (`0x476F44b11F5C942c58f4c8E3d0300E5710743585`) and `reactiveSender == authorizedReactive`.
   - Stores `ExecutionRecord { bytes32 payloadHash; bool completed; }` keyed by `executionId`.
   - If `completed && existing.payloadHash == payloadHash`: emit `DuplicateExecutionIgnored(executionId)` and return (idempotent).
   - If `completed && existing.payloadHash != payloadHash`: revert `ConflictingExecution(executionId)`.
2. **Delayed & Revoked-Origin Instructions:**
   - `registry.isAuthorizedOrigin(orgId, originChainId, originContract)` is evaluated at **execution time** on Base Sepolia. If an origin emitter was deactivated (`active == false`) before a delayed cross-chain callback arrives, the callback reverts (`UnauthorizedOrigin`).
   - Existing funded commitments remain settleable by an authorized local `MILESTONE_VERIFIER` while the organization is active. Authorized local administrators can cancel existing commitments after origin revocation. Remote cancellation requires a currently authorized instruction source.
3. **Cross-Chain Ordering & Cancellation-Before-Approval Handling:**
   - If `cancelCommitment(orgId, commitmentId, originChainId, originContract, proposalRef)` arrives *before* `approveCommitment` (cross-chain race where `status == NONE`), `PactTreasury` records a terminal `CANCELLED` tombstone (`wasFunded = false`, `paidAmount = 0`, `releasedAmount = 0`).
   - Creating a cancellation tombstone requires a valid canonical commitment identity and an authorized original origin.
   - A subsequent valid approval against a pre-approval tombstone (`status == CANCELLED && originalAmount == 0`) returns `CANCELLED` and emits `LateApprovalRejected` without reserving funds and without requiring a match on `recipient` or `amount` (since no prior approval fields were recorded).
   - Existing previously approved and cancelled commitments (`status == CANCELLED && originalAmount != 0`) retain their original approval data: exact approval replays emit `DuplicateCommitmentIgnored` and return `CANCELLED`, whereas any differing field reverts `ConflictingCommitment`.
   - Cancellation never reverses previously completed milestone payments.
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
| `APPROVED_UNFUNDED` | Bounded reconsideration | Authorized origin and sufficient available liquidity | `FUNDED` | `wasFunded = true`; `org.reserved += originalAmount`; `globalReserved += originalAmount`; unlinked from queue | Unaffordable or unauthorized-origin commitments remain queued; batch returns scanned count, funded count and continuation status |
| `APPROVED_UNFUNDED` | `cancelCommitment` | Authorized caller | `CANCELLED` | `releasedAmount = 0`; `org.reserved` unchanged; unlinked from queue | Reverts if unauthorized |
| `APPROVED_UNFUNDED` | `settleMilestone` | Any | *Reverts* | None | Reverts `CommitmentNotFunded()` |
| `FUNDED` | `settleMilestone` | `0 < amount < originalAmount`, `recipient == commitment.recipient` | `PARTIALLY_PAID` | `paidAmount += amount`; `org.balance -= amount`; `org.reserved -= amount`; `globalBalance -= amount`; `globalReserved -= amount`; `org.totalPaid += amount`; `safeTransfer(recipient, amount)` | Reverts `ExceedsOutstanding()` if `amount > originalAmount`; reverts on transfer fail (`INV-007`) |
| `FUNDED` | `settleMilestone` | `amount == originalAmount`, `recipient == commitment.recipient` | `COMPLETED` | Same as above; `outstanding == 0` | Same as above |
| `FUNDED` | `cancelCommitment` | Authorized caller | `CANCELLED` | `releasedAmount = originalAmount`; `org.reserved -= originalAmount`; `globalReserved -= originalAmount`; `org.totalReleased += originalAmount`; emits `LiquidityAvailable` when queued work and available liquidity exist | Reverts if unauthorized |
| `PARTIALLY_PAID` | `settleMilestone` | `0 < amount < remaining` (`remaining = original - paid`) | `PARTIALLY_PAID` | `paidAmount += amount`; `org.balance -= amount`; `org.reserved -= amount`; `globalBalance -= amount`; `globalReserved -= amount`; `org.totalPaid += amount`; `safeTransfer` | Reverts `ExceedsOutstanding()` if `amount > remaining` |
| `PARTIALLY_PAID` | `settleMilestone` | `amount == remaining` | `COMPLETED` | Same as above; `outstanding == 0` | Same as above |
| `PARTIALLY_PAID` | `cancelCommitment` | Authorized caller | `CANCELLED` | `releasedAmount = remaining`; `org.reserved -= remaining`; `globalReserved -= remaining`; `org.totalReleased += remaining`; emits `LiquidityAvailable` when queued work and available liquidity exist | Reverts if unauthorized |
| `FUNDED` / `PARTIALLY_PAID` / `COMPLETED` | `approveCommitment` (same `commitmentId`) | Identical tuple | *Unchanged* | None; emits `DuplicateCommitmentIgnored` | Reverts `ConflictingCommitment()` if any field differs |
| Any | `settleMilestone` (same `milestoneId`) | `settled == true` and identical `(recipient, amount)` | *Unchanged* | None; emits `DuplicateMilestoneIgnored` | Reverts `ConflictingMilestone()` if `(recipient, amount)` differs |
| `CANCELLED` | Duplicate cancellation | Valid authorization and identity | Unchanged | No additional release | Idempotent return |
| `COMPLETED` | Cancellation | Valid authorization | Reverts | None | Terminal protection |
| `COMPLETED` / `CANCELLED` | New settlement | Not an existing exact milestone replay | Reverts | None | Terminal protection |
| `CANCELLED` | Reconsideration | Terminal commitment | Unchanged | Not eligible for funding | Cannot restore cancelled commitment |

---

## 8. Persistent, Bounded Unfunded Reconsideration Queue

Requirements: FR-016, AT-007.

### 8.1 Implemented treasury entry points

- reconsiderCommitments(bytes32 orgId, uint256 maxScan)
- reconsiderRemoteCommitments(bytes32 orgId, uint256 maxScan)

Both use the same bounded financial engine.

MAX_RECONSIDER_SCAN is 25.
Valid batch limits are 1 through 25.
This is a per-call limit, not a lifetime capacity limit.

The local path requires an active organization and an authorized administrator, treasury manager or governance executor. A governance executor must also satisfy the registered local origin requirement.
The remote path requires the configured gateway and an active organization.
The gateway cannot bypass remote restrictions by using the local path.

Actual remote instruction authentication remains an M2 requirement.

### 8.2 Persistent queue and pass tracking

The ordered doubly linked queue maintains:

- Head and tail.
- Persistent scan cursor.
- Queue count.
- Monotonically increasing node sequences.
- Remaining nodes in the active pass.
- Active pass sequence boundary.
- Current, active-pass and completed liquidity versions.

Funding and cancellation remove nodes in constant time.
Removal preserves active-pass progress and pending liquidity versions.

Newly appended commitments do not extend an existing pass indefinitely.

### 8.3 Funding policy

Commitments are inspected in insertion order.

An unaffordable commitment does not block later affordable commitments.

Funding requires:

- Active organization.
- Authorized original commitment origin.
- Sufficient available liquidity.
- Valid custody accounting.
- Approved-unfunded commitment status.

Successful funding reserves the full original commitment amount.
No partial reservation is created.

### 8.4 Continuation and termination

A batch processes no more than maxScan nodes.

A batch may require continuation even when it funds zero commitments.

A pass ends when its remaining work is exhausted,
the queue becomes empty, or available liquidity becomes zero.

New liquidity received during an active pass remains
eligible for a subsequent pass.

The remote entry point prevents unnecessary restarts
after the relevant liquidity version has been processed.

This does not replace instruction-level replay protection.

### 8.5 Implemented treasury event signatures

- LiquidityAvailable(bytes32,uint256)
- CommitmentReconsideredAndFunded(bytes32,bytes32,uint256,uint256,uint256)
- ReconsiderationBatchProcessed(bytes32,uint256,uint256,uint256,bool)
- ReconsiderationContinuationRequired(bytes32,uint256,uint256)

The batch event reports scanned count, funded count,
remaining pass work and whether continuation is required.

The continuation event carries organization identity,
remaining pass work and liquidity version.

Liquidity notifications are conditional on available
liquidity and outstanding queued commitments.

### 8.6 Mandatory M2 integration boundaries

- Authenticate the actual event source and action authority.
- Verify callback proxy and Reactive contract identity.
- Bind canonical instruction identity and payload.
- Distinguish dispatch, execution, temporary failure and permanent rejection.
- Recover interrupted or failed continuation callbacks.
- Preserve newer liquidity opportunities during queue mutations.
- Support safe recovery following origin reauthorization.
- Measure actual callback gas consumption.
- Prove unattended execution through genuine Reactive transactions.

Treasury-side reconsideration is locally verified.
Autonomous Reactive reconsideration is not yet verified.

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
| `FR-005`, `FR-006` | Multi-chain governance | `PactGovernanceOrigin` + `orgOrigins` allowlist (`84532`,`11155111`,`1301`) | Local Base origin & treasury checks verified (M1.03–M1.06); remote M2 origin contracts pending |
| `FR-007`, `FR-008` | Atomic reservations & overcommitment | `available >= amount` -> `FUNDED`, else `APPROVED_UNFUNDED` (`0` reserved) | Implemented and locally verified (M1.03, M1.06 invariants) |
| `FR-009`, `FR-014` | Reactive coordination & offline | `PactReactiveCoordinator` (`requestCallbackV_1_0`) -> `PactDestinationReceiver` | Boundary defined (M2 pending) |
| `FR-010`, `FR-011` | Milestone & partial settlement | `settleMilestone` / `settleRemoteMilestone` reduce `balance` & `reserved` by `amount` | Implemented and locally verified (M1.04, M1.06 invariants) |
| `FR-012` | Cancellation | `cancelCommitment` / `cancelRemoteCommitment` release only unpaid reservations | Implemented and locally verified (M1.05, M1.06 invariants); live integration pending |
| `FR-013` | Replay protection | `executionId`/`payloadHash` + `milestones[...].settled` + `commitments` + tombstones | Treasury replay protection locally verified (M1.03–M1.06); M2 gateway verification pending |
| `FR-015`, `FR-017` | Monitoring & bounded recovery | Lifecycle events + bounded `executionId` retry (`PACT-001`/`002`/`010` safe) | Treasury events implemented; M2/M4 monitoring & recovery pending |
| `FR-016` | Autonomous reconsideration | Persistent ordered linked-list + cursor + sequence boundaries + liquidity versions + `MAX_RECONSIDER_SCAN = 25` | Bounded reconsideration implemented and locally verified (M1.05–M1.06); autonomous execution pending M2 |
| `FR-019` | Repeatable judge testing | Permissionless isolated `createOrganization` | Local onboarding & isolation verified (M1.02–M1.06); end-to-end judge testing pending |
| `FR-020` | Public responsive app | Read-only view functions + traditional wallet flows | Boundary defined (M4 pending) |
| `SEC-001`–`SEC-002` | Custody & atomic solvency | `globalReserved <= globalBalance <= usdc.balanceOf(this)`; unsolicited ignored; `_requireSolventCustody` | Locally verified (M1.02–M1.06); live USDC custody pending M2 |
| `SEC-003`–`SEC-007` | Auth, isolation, origin, proxy, Reactive | `PactOrganizationRegistry` + `PactCallbackSecurity` | Treasury auth/isolation/origin checks locally verified (M1.02–M1.06); M2 proxy/Reactive identity pending |
| `SEC-008`–`SEC-011` | Replay, conflict, cap, cancel guard | Canonical IDs, `amount <= remaining`, terminal & tombstone checks | Locally verified (M1.03–M1.06); M2 gateway binding pending |
| `SEC-012`–`SEC-015` | Withdraw cap, CEI, SafeERC20, recovery | `withdrawAvailable <= available`, `nonReentrant`, `_transferExact`, `MAX_RECONSIDER_SCAN = 25` | `SEC-012`–`014` locally verified (M1.02–M1.06); `SEC-015` M2 retry pending |
| `SEC-016`–`SEC-020` | AI, keys, RPC, gas isolation, receipts | Read-only AI, no keys, `PactServiceSecurity` separate from `PactTreasury` | Boundary defined (M2/M3/M5) |
| `INV-001`–`INV-010` | All 10 financial invariants | Single-lock `PactTreasury` state machine + integer 6-decimal USDC | **Locally verified** via Foundry stateful invariant suite (M1.06, `344,064` calls, `0` reverts) |

---

## 11. Next Milestone Gate

M1.01–M1.06 are completed and approved locally (`M1.06` approved at `98/100`). **M1.07 (Final Financial Engine Audit)** is in progress; **M2 (Multi-chain Reactive Integration)** remains blocked until M1.07 approval.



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

- M1.07: Final financial engine audit acceptance.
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

Section 8 defines the implemented M1.05 queue,
entry points, event signatures and M2 recovery boundaries.

### Verification status

- Historical M1.04 final regression: `102/102` Foundry tests passed.
- Approved M1.05 final regression: `180/180` Foundry tests passed (`8` suites).
- Approved M1.06 closeout regression: `193/193` Foundry tests passed (`10` suites), `180/180` elevated `10,001`-run fuzz tests, `344,064` multi-seed stateful invariant calls (`0` reverts).
- **M1.07 scenario gas profiling & manual security audit:** Approved at **96/100** (`201/201` Foundry tests across `16` suites, `188/188` elevated `10,001`-run fuzz tests across `14` suites, `344,064` multi-seed invariant calls, `0` reverts); M1 closed out locally, M2 pending M2 execution authorization. (Cold-storage `reconsiderRemoteCommitments(orgId, 25)` observed locally at `1,356,173` gas — carried forward as a mandatory M2 integration consideration, not a proven upper bound or final `CALLBACK_GAS_LIMIT`.)

No genuine application USDC settlement or live Reactive execution is claimed.

END OF FINANCIAL CONTRACT ARCHITECTURE
