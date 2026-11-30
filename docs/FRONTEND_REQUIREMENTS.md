# Pact - Frontend Requirements

Date: 2026-11-29
Milestone: M0.16E
Status: Design requirements defined

## 1. Brand Identity

Name: Pact
Tagline: Make commitments. Keep them.

Use the approved Pact logo and visual identity.

Do not independently redesign the logo.

Visual direction:
- Warm neutral financial interface.
- Burnt orange primary accents.
- Dark ink typography.
- Linear-inspired interface discipline.
- Modern Treasury-inspired financial structure.

## 2. Design Tokens

Ivory: #F5F2EC
Burnt Orange: #C44724
Ink: #20201E
Clay: #E7D8CA
White: #FFFFFF

Success: #18794E
Pending: #946200
Failure: #B42318
Information: #315BB5
Border: #DDD8D0

Typography:
- Instrument Serif: editorial headings.
- Inter: application interfaces.
- IBM Plex Mono: financial and technical values.

## 3. Required Screens

UI-001: Landing page.
UI-002: Wallet connection.
UI-003: Organization onboarding.
UI-004: Treasury dashboard.
UI-005: Treasury funding.
UI-006: AI commitment workspace.
UI-007: AI evaluation results.
UI-008: Governance overview.
UI-009: Proposal creation.
UI-010: Proposal details and voting.
UI-011: Commitments overview.
UI-012: Commitment details.
UI-013: Milestone verification.
UI-014: Reactive execution center.
UI-015: Execution details and transaction evidence.
UI-016: AI provider settings.
UI-017: Organization permissions.
UI-018: Documentation and quickstart.

The logo is a separate brand deliverable.

Reusable components and integrated workspaces
are permitted where appropriate.

## 4. Wallet Experience

Use traditional wallet connection.

Do not integrate Privy.

Public read-only access must not require a wallet.

Request wallet connection only when necessary
for an authorized transaction.

Provide supported network switching.

Display the active wallet and network clearly.

Never request private keys or seed phrases.

## 5. Treasury Experience

Display actual USDC balance.
Display outstanding reservations.
Display available funds.
Display total settled payments.

Distinguish approved, funded and unfunded
commitments.

Use precise financial formatting.

Never display fabricated balances.

## 6. AI Experience

Display the active AI provider and model.

Explain the financial evaluation in simple English.

Distinguish AI recommendations from actual
governance authorization.

Show the verified financial information used.

Handle unavailable AI providers transparently.

Never fabricate AI responses.

Never expose AI provider credentials.

## 7. Reactive Execution Center

Display the complete execution lifecycle:

- Origin event.
- Reactive processing.
- Callback dispatch.
- Destination execution.
- Verified outcome.

Display actual chain identifiers, contract
addresses and transaction hashes.

Provide appropriate explorer links.

Distinguish pending, dispatched, failed
and confirmed execution.

Callback dispatch is not financial settlement.

## 8. Responsive Requirements

Provide independently reviewed desktop
and mobile layouts.

Proposed verification widths:
- 360 pixels.
- 390 pixels.
- 768 pixels.
- 1024 pixels.
- 1440 pixels.

No unintended horizontal overflow.

Navigation must remain accessible.

Financial tables must remain usable on mobile.

Dialogs must fit smaller viewports.

Wallet interactions must remain accessible.

## 9. Application States

Every relevant workspace must handle:

- Loading.
- Empty data.
- Successful operations.
- Pending transactions.
- Rejected transactions.
- Network failures.
- Unauthorized actions.
- Unavailable AI providers.

Do not substitute dummy data for missing data.

## 10. Accessibility

Use readable text and sufficient contrast.

Provide meaningful keyboard navigation.

Provide visible focus indicators.

Do not communicate financial status using
color alone.

Use understandable labels and error messages.

## 11. Design Approval

Review each major screen separately.

Review desktop and mobile behavior.

Target internal design score: 100/100.
Minimum internal design acceptance: 95/100.

Obtain project owner approval before advancing
to the next major screen design.

Do not materially change approved designs
without explicit approval.

## 12. Design Evidence

Preserve approved design reference assets.

Maintain screenshots of implemented screens.

Record desktop and mobile verification results.

Compare implementation against approved designs.

Actual approved visual assets must be recovered
and verified before frontend implementation.

This document does not replace those assets.

## 13. Implementation Status

Frontend implementation remains pending.

The approved visual direction is documented.

Individual screen approvals and reference
asset availability require verification.

M1.05 approved. M1.06 local development is authorized.
Frontend implementation remains scheduled for M4.

END OF FRONTEND REQUIREMENTS
