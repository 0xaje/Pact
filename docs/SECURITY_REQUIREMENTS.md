# Pact - Security and Financial Requirements

Date: 2026-11-29
Milestone: M0.16F
Status: M1.05 approved; stateful invariant verification pending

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

M1.02-M1.05 financial functionality is implemented
and locally tested. Full stateful invariant testing
and genuine financial integration remain pending.

Full financial security verification is pending.

M1 local development is authorized.
M1.04 and M1.05 are approved.
M1.06 is authorized.

## 10. M1.04 Settlement Security Verification

Local regression: 93/93 Foundry tests passed.

Settlement security coverage:
- Authorization and organization isolation.
- Beneficiary and outstanding amount enforcement.
- Duplicate and conflicting milestone handling.
- Exact token transfer accounting.
- Failed transfer rollback.
- Reentrancy protection.
- Custody deficit restrictions.

M104-01 - Open integration requirement:
The actual origin of a remote settlement instruction
must be authenticated independently of the original
commitment approval origin.

This is a mandatory M2 acceptance gate.

At the M1.04 checkpoint, cancellation security was pending M1.05.
See Section 13 for subsequent local verification.
Stateful invariant verification remains pending M1.06.
Live financial settlement remains unverified.

## 11. M1.04 Settlement Acceptance Mapping

PAY-001: Authorized milestone settlement.
PAY-002: Registered beneficiary enforcement.
PAY-003: Partial and complete payments.
PAY-004: Canonical milestone identifiers.
PAY-005: Duplicate payment prevention.
PAY-006: Conflicting milestone rejection.
PAY-007: Outstanding payment limits.
PAY-008: Exact token transfer accounting.
PAY-009: Atomic rollback on transfer failure.
PAY-010: Cross-organization settlement isolation.
PAY-011: Completed commitment protection.
PAY-012: Custody deficit protection.

Verification:
- 16/16 settlement tests passed locally.
- 93/93 combined Foundry regression passed.
- 70,007 reported fuzz executions.
- Zero failed or skipped tests.

Contract size verification:
- Treasury runtime: 11,660 bytes.
- Treasury runtime limit: 24,576 bytes.
- Remaining runtime capacity: 12,916 bytes.
- Treasury initcode: 12,373 bytes.
- Organization registry runtime: 5,327 bytes.

Open acceptance boundaries:
- Actual remote instruction origin authentication.
- Canonical gateway executionId and payloadHash.
- Cancellation and reconsideration.
- Full stateful financial invariants.
- Genuine testnet USDC settlement.

Local test success does not establish live financial
security or complete product acceptance.

## 12. Final Settlement Authorization Verification

Treasury-side settlement authorization:
Implemented and locally verified.

End-to-end remote instruction authentication:
Mandatory M2 integration acceptance gate.

Previously undefined AUTH-001 through AUTH-008 labels
are retired. Existing SEC and PAY requirement identifiers
remain authoritative.

Nine additional authorization tests passed.
Final settlement suite: 25/25.
Final combined regression: 102/102.

Treasury-side source validation is implemented.
Authenticity of forwarded source fields depends on
the future authenticated Reactive gateway.

The M104-01 treasury-side correction is complete.
End-to-end remote instruction authentication remains open.

Live financial security is not established by local tests.

## 13. M1.05 Cancellation and Reconsideration Security

Implemented and locally tested:

- Authorized local and gateway cancellation.
- Canonical commitment identity validation.
- Cancellation-before-approval tombstones.
- Duplicate cancellation idempotency.
- Preservation of previously settled payments.
- Release of unpaid reservations only.
- Prevention of cancelled commitment restoration.
- Cross-organization isolation.
- Persistent bounded reconsideration.
- Revoked origin exclusion.
- Custody deficit protection.
- Active-pass queue mutation safety.
- Liquidity version preservation.
- Dynamic financial journey repeatability.

Local regression before source comment corrections:

- 180/180 Foundry tests passed.
- Eight test suites.
- 78 cancellation and reconsideration tests.
- Zero failed or skipped tests.
- Treasury runtime: 18,692 bytes.
- Runtime capacity remaining: 5,884 bytes.
- Treasury initcode: 19,517 bytes.

Historical regression results in earlier sections
remain unchanged.

## 14. Remaining Mandatory Security Gates

M1.06:

- Stateful financial invariant verification.
- Adversarial sequences across financial operations.
- Aggregate and per-organization conservation checks.

M1.07:

- Final financial engine audit.
- Requirement and evidence reconciliation.
- Project owner approval.

M2:

- Actual remote instruction source authentication.
- Action-specific governance authority.
- Callback proxy and Reactive identity authentication.
- Canonical execution identity and payload binding.
- Instruction-level replay and conflict protection.
- Bounded failure and continuation recovery.
- Recovery of pending liquidity opportunities.
- Actual callback gas measurement.
- Genuine unattended USDC financial execution.

The treasury's liquidity version protection does not
replace gateway instruction-level replay protection.

Local tests do not establish live financial security
or complete product acceptance.

END OF SECURITY REQUIREMENTS
