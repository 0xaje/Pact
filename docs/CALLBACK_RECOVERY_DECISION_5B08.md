# Pact M2 / 5B.08 — Callback Recovery Decision Record

Status: **OPEN — no live recovery authorized**  
Branch: `fix/pact-callback-gas-recovery-20261201`  
Last verified: 2026-12-01

## Verified evidence

- Base Sepolia approval transaction `0xd3ac11ae60b303ae8121c795b6b945651b03d3f8795d41eae9fcfcdb63e02961`, block 66092574, succeeded and emitted the governance approval.
- Base Sepolia CallbackProxy transaction `0x38e928a34b513a5c702bd92e5186442c3106ff6efdaef38b454df4a566416ca1`, block 66092579, succeeded at the outer transaction level but recorded a callback failure. Earlier traced receiver execution ended in out-of-gas; the treasury update was reverted.
- Lasna coordinator `0x416f8658554465c7e043be0a2a477e1b4bed1adf` has dispatch count 1, current default governance gas 600000, debt 0, and pending execution:
  `0x5f714f314a9254b0795b7e3f232dff8919b885edfaf32c8e206fa12cf365beca`.
- Stored dispatch gas 600000, retries 0, status PENDING (1), lineageCompleted false; payload hash `0xe5b3ec3ab86c66e31ceb6ebf58a407526bba51305b8a32ecb92d272c2c057434`.
- Base receiver `0xfCC1FEd127F37397483505bc3eF72d8cc7F87E41` authenticates the original coordinator as immutable authorizedReactive; its executedPayload for this execution ID is zero.
- Base treasury `0x416f8658554465c7E043bE0A2A477E1b4bed1adF` authenticates the original receiver as one-time reactiveGateway; getCommitment for org `0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3` and commitment `0x1ac63b01c2bb86c31e4c0d2cef984ac271b2705cf7b9fd9907a5d0ce9f20a029` returned an empty record.
- Historical Base fork: 600000 gas failed; 750000, 900000 and 1200000 passed in local replay. **Fork success is not live success.**
- Recovery branch includes bounded `retryGovernanceCallbackWithGas` and default 1200000 gas. Targeted 34/34; full suite 276/276, 0 failures, per user's Foundry output. These tests do not modify existing deployed bytecode.

## Contract constraints confirmed from source

1. Deployed coordinator's `retryGovernanceCallback` uses the gas limit stored on the dispatch. `setCallbackGasLimits` changes future defaults, not stored dispatches.
2. Duplicate origin events are ignored when their execution ID already has a dispatch.
3. New source code is not an upgrade to the deployed coordinator. No upgrade mechanism was identified in the reviewed implementation.
4. Receiver's `authorizedReactive` is immutable and must match the Reactive sender passed through authenticated CallbackProxy.
5. Treasury's `reactiveGateway` is set once and rejects reconfiguration.
6. A new coordinator alone cannot inherit the old dispatch or satisfy the old receiver's sender check. A new receiver alone cannot become the old treasury's gateway.

## Recovery options and decisions

### A. Network-supported original callback replay at higher gas — preferred *if independently verified*

**Unverified.** Obtain an official, documented and technically reproducible mechanism for replaying the original callback with more gas while preserving the authenticated original sender and execution payload. Do not assume a generic RPC replay, event replay, or direct receiver call is equivalent to an authenticated Reactive callback.

Acceptance evidence: supported API or network operator procedure; original sender preserved; exact execution/payload identity; fork validation; successful live receiver acknowledgment and treasury state; Lasna lineage closure. Require explicit authorization for any live action.

### B. Controlled new end-to-end deployment — fallback, not original recovery

If A is unavailable, design a fresh, independently authorized coordinator + receiver + treasury stack, with lifecycle/origin/scope setup and testable governance path. Keep old contracts and original execution evidence intact; do not claim migration of the old dispatch or original treasury state.

Acceptance evidence: migration threat model; replay/double-effect guards; complete local fork tests; verified funding estimate; user approval for deployment/spend; new real end-to-end callback, acknowledgment and treasury state.

### C. Direct treasury mutation or unauthorized callback injection — rejected

Do not weaken the treasury gateway, forge CallbackProxy sender, mutate storage, or bypass authority/epoch/generation checks to create a success signal. Do not call the existing retry at 600000 gas merely to spend another attempt.

## Next gate (no spend)

1. Confirm with authoritative Reactive Network documentation/support whether option A exists; capture a source and exact invocation requirements. **No such capability is verified here.**
2. If A is not supported, write a migration threat model for B covering old pending execution, duplicated approvals, source replay, admin/epoch/generation validity, funding, and closure semantics.
3. Implement fork tests that prove no duplicate financial effect and valid callback authentication on the proposed architecture.
4. Only after tests and independent review, request explicit approval for live deployments, funding, and transactions.

## Completion criteria

5B.08 is **not complete** until a real authenticated callback has produced an on-chain receiver acknowledgment, the corresponding treasury commitment has the expected state, and the Reactive execution lineage is confirmed (or the original is explicitly documented as unrecoverable and a separately named replacement milestone is approved). Never equate a passing Foundry suite or successful outer CallbackProxy receipt with a completed callback.
