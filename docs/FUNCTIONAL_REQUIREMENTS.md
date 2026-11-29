# Pact - Functional Requirements

Date: 2026-11-29
Milestone: M0.16D
Status: Requirements defined; implementation pending

## 1. Priority Definitions

P0: Mandatory product functionality.
P1: Important secondary functionality.
P2: Outside current hackathon scope.

No planned signature demonstration feature may
be removed without project owner approval.

## 2. Functional Requirements

FR-001 [P0]: Organization and permissions.
Authorized users can create organizations and
manage explicitly assigned operational roles.

FR-002 [P0]: Treasury funding.
Accept genuine Base Sepolia USDC deposits.

FR-003 [P0]: Treasury accounting.
Expose actual balance, outstanding reservations
and available funds.

FR-004 [P0]: AI evaluation.
Evaluate proposed commitments using real
onchain financial information and a genuine model.

FR-005 [P0]: Governance authorization.
Only authorized governance decisions may
create financial commitments.

FR-006 [P0]: Multi-chain governance.
Support genuine governance events from Base,
Ethereum and Unichain Sepolia.

FR-007 [P0]: Atomic reservations.
Reserve funds only when sufficient unreserved
treasury liquidity exists.

FR-008 [P0]: Overcommitment prevention.
Record approved but unfunded commitments
without creating unsupported reservations.

FR-009 [P0]: Reactive coordination.
Process authorized origin events through
Reactive Lasna without application-owned relayers.

FR-010 [P0]: Milestone settlement.
Authenticate milestone authorization before
executing actual USDC payments.

FR-011 [P0]: Partial payments.
Reduce treasury balance and outstanding
reservations by the actual settled amount.

FR-012 [P0]: Cancellation.
Release only the unpaid reservation amount.

FR-013 [P0]: Replay protection.
Prevent duplicate and conflicting payments.

FR-014 [P0]: Offline execution.
Authorized Reactive automation must continue
while the AI agent and browser are offline.

FR-015 [P0]: Execution monitoring.
Expose origin events, reactions, callbacks
and verified destination outcomes.

FR-016 [P0]: Autonomous reconsideration.
Reconsider eligible unfunded commitments
when sufficient liquidity becomes available.

This remains a planned signature demonstration
requirement unless explicitly changed.

FR-017 [P0]: Failure recovery.
Provide bounded recovery and distinguish
dispatch, failure and confirmed execution.

FR-018 [P1]: Alternative AI provider.
Support compatible user-provided AI credentials
without exposing secrets.

FR-019 [P0]: Repeatable judge testing.
Provide renewable or isolated authorized
testing capacity without unrestricted access
to shared treasury funds.

FR-020 [P0]: Public responsive application.
Support desktop and mobile layouts, public
read-only access and traditional wallet connection.

## 3. Financial Acceptance Scenario

AT-001: Fund treasury with 100 testnet USDC.
Expected: balance 100, reserved 0, available 100.

AT-002: Approve commitment A for 70 USDC.
Expected: balance 100, reserved 70, available 30.

AT-003: Approve commitment B for 50 USDC.
Expected: B remains approved but unfunded.
Balance 100, reserved 70, available 30.

AT-004: Stop AI agent and close browser.
Trigger an authorized milestone for A.
Reactive must coordinate payment of 20 USDC.
Expected: balance 80, reserved 50, available 30.

AT-005: Repeat the same milestone authorization.
Expected: no additional payment.
Balance 80, reserved 50, available 30.

AT-006: Cancel commitment A.
Expected: release its unpaid 50 USDC reservation.

AT-007: Automatically reconsider commitment B.
Expected: reserve 50 USDC for B.
Final balance 80, reserved 50, available 30.

Cancellation and reconsideration may occur
within one atomic operation or separate verified
operations, subject to the approved design.

All amounts must use integer USDC base units.

## 4. Additional Acceptance Tests

AT-008: Reject unauthorized governance events.
AT-009: Reject unauthorized callback callers.
AT-010: Reject incorrect Reactive identities.
AT-011: Reject conflicting duplicate events.
AT-012: Reject payments exceeding reservations.
AT-013: Reject settlement after cancellation.
AT-014: Reject unauthorized treasury withdrawals.
AT-015: Preserve accounting under competing approvals.
AT-016: Verify failed callback recovery.
AT-017: Reject unsupported AI tool arguments.
AT-018: Reject invalid AI financial conclusions.
AT-019: Verify all three governance origin routes.
AT-020: Verify repeatable authorized judge journeys.
AT-021: Verify desktop and mobile usability.
AT-022: Verify genuine live AI financial evaluation.
AT-023: Verify RPC failures are handled safely.
AT-024: Verify service funding and debt visibility.

## 5. Required Evidence

For every implemented requirement record:

- Requirement and acceptance test identifiers.
- Relevant implementation files.
- Automated test results.
- Live transaction hashes where applicable.
- Verified contract state.
- Expected and actual outcomes.
- Known limitations.
- Pass or fail decision.

## 6. Scope Exclusions

No mainnet deployment.
No native token.
No cross-chain USDC bridging.
No additional blockchain networks.
No speculative trading features.
No full DAO framework replacement.

## 7. Implementation Status

All requirements are currently specifications.

Existing integration probes establish technical
feasibility, not completed financial functionality.

No financial requirement may be marked passed
solely because a related probe succeeded.

M1 remains blocked until final M0 approval.

## Mandatory Product Generalization and Repeatability

The project owner approved these requirements on 2026-11-29.
They apply to all remaining milestones and final acceptance.

- PG-001: No hardcoded demonstration workflows.
- PG-002: Financial amounts, beneficiaries, organizations
  and milestone payments must accept dynamic valid inputs.
- PG-003: Independent users must be able to create and
  manage their own isolated organizations.
- PG-004: No artificial lifetime usage limits or single-use
  demonstration accounts.
- PG-005: No prerecorded AI responses, fabricated balances,
  simulated production transactions or fabricated results.
- PG-006: Normal product usage must not require source code
  modifications or developer terminal commands.
- PG-007: Core financial operations must be repeatable
  with different valid inputs.
- PG-008: Judges must independently execute their own
  financial workflows using supported wallets and testnet funds.
- PG-009: Reactive automation must execute genuine financial
  workflows without developer intervention after authorization.
- PG-010: Demonstration amounts and local test fixtures
  must never become production restrictions.
- PG-011: The frontend must read authoritative blockchain
  state and submit genuine authorized transactions.
- PG-012: Test multiple independent user journeys with
  different organizations, amounts and beneficiaries.
- PG-013: Repeated legitimate usage must remain possible
  subject to financial, network and security constraints.
- PG-014: Failure recovery must not require modifying
  source code or manually editing financial records.

These are mandatory P0 acceptance requirements.

A successful predefined demonstration alone does not
establish product readiness. Any violation blocks final
acceptance regardless of the numerical self-assessment score.

Local unit, fuzz and adversarial testing fixtures are
permitted exclusively for development verification.
They cannot replace genuine testnet acceptance evidence.

END OF FUNCTIONAL REQUIREMENTS
