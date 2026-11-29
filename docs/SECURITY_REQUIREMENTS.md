# Pact - Security and Financial Requirements

Date: 2026-11-29
Milestone: M0.16F
Status: Security requirements defined

## 1. Security Model

AI evaluates.
Governance authorizes.
Reactive coordinates.
Smart contracts enforce.

Neither the AI model nor the frontend is
a trusted financial enforcement boundary.

## 2. Security Requirements

SEC-001: Authoritative treasury accounting.
Use actual Base Sepolia USDC balances.

SEC-002: Atomic solvency enforcement.
New reservations must not exceed available funds.
Total outstanding reservations must not exceed
the authoritative treasury balance.

SEC-003: Governance authorization.
Reject unauthorized financial decisions.

SEC-004: Organization isolation.
Prevent access to another organization's funds.

SEC-005: Origin event authentication.
Validate chain, emitter, event and authority.

SEC-006: Callback proxy authentication.
Reject unauthorized destination callers.

SEC-007: Reactive identity authentication.
Verify the authorized Reactive contract.

SEC-008: Replay protection.
Repeated events must not duplicate payments.

SEC-009: Conflicting event protection.
Reject inconsistent execution identifiers.

SEC-010: Payment amount enforcement.
Payments must not exceed outstanding obligations.

SEC-011: Cancellation protection.
Reject settlement against cancelled commitments.

SEC-012: Withdrawal restrictions.
Never withdraw reserved funds.

SEC-013: Reentrancy protection.
Protect external calls and accounting transitions.

SEC-014: Safe ERC-20 transfers.
Validate transfer success and actual settlement.

SEC-015: Bounded failure recovery.
Prevent unlimited retries and duplicate execution.

SEC-016: AI output validation.
Validate structured outputs against real state.

SEC-017: Credential protection.
Never expose or commit private credentials.

SEC-018: RPC failure handling.
Fail safely when financial state is unavailable.

SEC-019: Execution funding isolation.
Track operational funding separately from USDC.

SEC-020: Transaction evidence integrity.
Verify receipts, canonical blocks and outcomes.

## 3. Financial Invariants

INV-001:
Available = Treasury Balance - Reservations.

INV-002:
0 <= Reservations <= Treasury Balance.

INV-003:
For every funded commitment:
Original Amount = Paid + Outstanding + Released.

Approved but unfunded commitments must not
increase funded reservations.

INV-004:
Successful partial settlement reduces treasury
balance and reservations by the settled amount.

INV-005:
Cancellation releases only unpaid reservations.

INV-006:
Duplicate execution cannot change settled totals.

INV-007:
Failed financial operations must not leave
partially updated accounting state.

INV-008:
Each organization's accounting must remain isolated.

INV-009:
Treasury-wide reservations must equal the sum
of all outstanding funded reservations.

INV-010:
All financial arithmetic uses integer token units.

## 4. Required Security Tests

- Unauthorized governance decisions.
- Unauthorized callback callers.
- Incorrect Reactive contract identities.
- Unsupported origin networks and emitters.
- Duplicate and conflicting events.
- Competing financial reservations.
- Payments exceeding outstanding reservations.
- Settlement after cancellation.
- Unauthorized withdrawals.
- Cross-organization access.
- Reentrancy attempts.
- Failed token transfers.
- Invalid financial amounts.
- Failed callback recovery.
- Malicious AI tool arguments.
- Unsupported AI financial conclusions.
- RPC failures.
- Operational funding exhaustion.

## 5. Testing Standards

Use unit, fuzz and invariant tests.

Test adversarial state transitions.

Test accounting after successful and failed calls.

Test competing approval ordering.

Test settlement and cancellation races.

Use genuine testnet execution for required
integration and financial acceptance evidence.

Local security fixtures are not production data.

## 6. Operational Security

Keep deployment credentials outside the repository.

Never provide private keys to AI models.

Verify raw transaction receipts and contract state
before retrying transactions.

Preserve canonical block verification.

Use bounded event pagination.

Do not expose local Ollama services publicly
without an explicitly approved security design.

## 7. Failure Handling

Distinguish callback dispatch from execution.

Distinguish failed transactions from pending ones.

Record failed operations and recovery attempts.

Do not invent missing transaction information.

Never claim financial settlement without
verified destination state.

## 8. Security Acceptance

No unresolved critical security failures.

No unresolved accounting invariant violations.

No exposed credentials.

No unauthorized financial access.

No duplicate payments.

All mandatory security tests must pass.

Record remaining limitations honestly.

## 9. Current Verification Status

37 Solidity probe security tests previously passed.

30 Python AI and tool security tests previously passed.

These tests do not establish the security of
the unimplemented financial commitment engine.

Full financial security verification is pending.

M1 remains blocked until final M0 approval.

END OF SECURITY REQUIREMENTS
