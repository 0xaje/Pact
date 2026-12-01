# 5B.08 — Local-Origin Recovery Feasibility and Threat Model

Status: **EXISTING ORIGIN LOCAL RECOVERY RULED OUT BY SOURCE — no live transaction authorized**  
Date: 2026-12-01

## Newly identified contract behavior

`PactTreasury.approveCommitment(orgId, commitmentId, originChainId, originContract, proposalRef, recipient, amount)` supports two caller paths:

1. **Reactive callback path:** `msg.sender == reactiveGateway`.
2. **Local origin path:** when not the gateway, `originChainId == 84532`, the caller holds `GOVERNANCE_EXECUTOR` for the organization, **and** `msg.sender == originContract`.

Both paths require the organization to be active, an authorized origin, a valid deterministic commitment ID, nonzero proposal and amount, and a valid recipient. Existing identical commitments are ignored; conflicting commitments revert. A cancellation tombstone prevents late funding.

**Critical limitation:** An externally owned administrator cannot call the treasury directly while claiming to be the origin contract. A legitimate callable function on the already deployed origin contract must exist and must itself enforce the governance authorization/approval state. This entry point has NOT been confirmed. No direct approval is recommended without its source, deployed bytecode and on-chain access control audit.

## Two independent recovery goals

**Goal T (Treasury):** Create the missing 1 USDC APPROVED_UNFUNDED commitment for the original approved proposal through a valid authorized path. This could be feasible through an existing origin-contract method, but is **unverified**.

**Goal L (Lineage):** Close original pending Lasna dispatch and obtain receiver acknowledgment. Treasury-side local approval **does not satisfy Goal L**. Never represent Goal T as successful original callback recovery.

## Threat model

- **Impersonation:** Direct EOA call cannot satisfy `msg.sender == originContract`; never bypass this check.
- **Unauthorized replay:** Any origin-side recovery function must check the original approved proposal, admin, epoch, generation and parameters before calling the treasury.
- **Duplicate financial effect:** The treasury compares original commitment identity/parameters and rejects conflicts. Test repeated calls and post-recovery callbacks; verify no additional reservation, payout, or changed recipient.
- **Late callback:** Original Lasna execution remains PENDING; if network later replays it, the receiver may attempt the same treasury approval. Prove identical approval is idempotent and receiver acknowledgment remains truthful.
- **Cancellation race:** Cancellation tombstones prevent a late approval from funding. Test approval-after-cancel and cancellation-after-local-recovery.
- **State drift:** Org admin, origin authorization, epoch, or generation may change. A recovery must not revive stale authority.
- **False closure:** A treasury approval made locally does not emit the receiver's `CallbackExecutionAcknowledged` event and cannot by itself complete Lasna lineage.
- **Gas and funding:** 600000-gas original retry is still insufficient in historical fork; avoid spending attempts on it.

## Next no-spend inspection gate

1. Identify the **exact deployed Base governance origin contract source** and all externally callable functions that could invoke `PactTreasury.approveCommitment`. Do not infer such a function exists from treasury support.
2. Check its authorization and proposal lifecycle, especially whether it can safely reissue an already-emitted approval without creating a new proposal ID or weakening governance checks.
3. Confirm current `GOVERNANCE_EXECUTOR` role, active org, origin generation and commitment ID on-chain.
4. Build a local fork test for any candidate origin entry point: approved proposal succeeds once, duplicate no-op, conflicting parameters revert, revoked authority fails, cancellation tombstone wins, and later authenticated callback cannot double-reserve.
5. Separately determine whether Reactive Network supports **original callback** replay with higher gas while retaining original Reactive sender identity. No documented method has been established.

## Decision boundary

Do not submit a local-origin transaction unless the origin contract entry point, its authorization, its effect on the pending Lasna dispatch, and the fork tests are all reviewed and the user explicitly approves spending. If the origin has no safe callable recovery entry point, this route is **not feasible without redeployment**. Keep 5B.08 open.

## 2026-12-01 source audit conclusion

Reviewed `contracts/src/origin/PactGovernanceOrigin.sol` on this recovery branch. `approveCommitment()` computes the deterministic commitment ID, checks authorization, and stores `_proposalHashes[scopeKey][proposalRef]`. For a repeated proposal with the same recipient and amount it emits `DuplicateOriginInstructionIgnored` and returns; it does **not** call the treasury or re-emit `OriginCommitmentApproved`. No treasury reference or externally callable treasury-forwarding function was found in this origin implementation. Accordingly, **calling the existing origin approval again cannot restore the missing treasury commitment**. The local-origin path in `PactTreasury` is not accessible by an EOA impersonating `originContract` and is not a viable recovery through this deployed origin as written. Preserve the original evidence and evaluate network-supported replay or a separate, approved deployment; do not send a duplicate approval transaction.
