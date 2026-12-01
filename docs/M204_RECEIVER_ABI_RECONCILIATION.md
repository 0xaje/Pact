# M2.04 Receiver ABI Reconciliation Gate — 2026-12-01

Status: **BLOCKED pending ABI reconciliation and receiver implementation**. Last locally verified test report supplied by owner: 239/239 passing at commit `7ec3531`. No receiver deployed, no live USDC proof.

## Source comparison

- `docs/M2_EXECUTION_PLAN.md` section 3 contains proposed `PACT_EXEC_V1`/`PACT_PAY_V1` formulas and proposed `executeApprove`, `executeSettle`, `executeCancel` signatures without a generation parameter.
- Current `contracts/src/reactive/PactReactiveCoordinator.sol::_dispatchGov` constructs `PACT_EXEC_V2`/`PACT_PAY_V2` hashes, binds `generation` into each governance payload, and dispatches selectors whose signatures include `uint64 generation`.
- Coordinator callback payload starts with `address(0)` reactive sender placeholder, which requires explicit verified CallbackProxy substitution behavior; do not assume that a zero address is a valid authenticated Reactive sender.
- Current coordinator acknowledges result code `2` and ignores other codes. This is a provisional fail-closed regression guard, **not** a verified receiver result-code contract.
- `PactCallbackSecurity` requires both trusted `msg.sender == serviceProvider` and `reactiveSender == authorizedReactive`.

## Required before M2.04 approval

1. Lock receiver function selectors against current V2 coordinator payloads, including `generation` for approve, settle and cancel.
2. Verify callback sender substitution against the actual Reactive Omni CallbackProxy implementation, with tests. If substitution is absent, correct payload sender construction safely.
3. Lock canonical `executionId` and `payloadHash` calculations and validate every argument on destination, including organization scope, epoch, generation, source chain and contract.
4. Define receiver result code enum and explicit idempotent-success semantics; align coordinator's temporary code-2 guard.
5. Implement actual `PactDestinationReceiver` calling `PactTreasury` for approval, settlement, cancellation, and bounded reconsideration; guard duplicate/conflicting executions and prevent duplicate USDC transfers.
6. Add adversarial unit/integration tests and execute complete Foundry suite. Verify genuine cross-chain financial receipts separately; unit tests are not live evidence.

## Safety

No deployment, spend, branch merge, or financial milestone approval is authorized by this document. Approved Pact UI and original logo are unchanged.
