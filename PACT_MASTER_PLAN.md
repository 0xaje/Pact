# PACT — MASTER DEVELOPMENT PLAN

## 1. Product Identity

Name: Pact
Tagline: Make commitments. Keep them.
Hackathon: Reactive Omni Buildathon
Target track: Reactive Meets AI
Deadline: December 5, 2026

Pact is a financial commitment and enforcement layer
for autonomous organizations operating across chains.

## 2. Problem Statement

Independent governance systems and autonomous agents
can approve financial commitments against the same
treasury without accounting for existing obligations.

Governance approval does not guarantee financial
availability.

Pact prevents organizations from promising more
money than their treasury can actually support.

## 3. Product Architecture

- Base Sepolia: Governance, USDC treasury and settlement.
- Unichain Sepolia: Governance and commitment events.
- Ethereum Sepolia: Governance and commitment events.
- Reactive Lasna: Persistent cross-chain coordination.

All four target network RPC connections have been verified.

Live Reactive event delivery and callback execution
have been verified at the integration-probe level
across Ethereum, Unichain and Base Sepolia origins.
Financial settlement remains unimplemented.

Arbitrum Sepolia is excluded following Garcia's clarification.
Arbitrum One is reserved for future mainnet expansion.

The initial implementation uses one authoritative
USDC treasury on Base Sepolia.

## 4. Signature Innovations

1. Commitment-aware treasury accounting.
2. Cross-chain financial arbitration.
3. Deterministic guardrails for autonomous AI agents.
4. Persistent execution when the AI agent is offline.
5. Autonomous reconsideration of unfunded commitments
   when previously reserved capital becomes available.

## 5. Financial Invariants

Available = Treasury Balance - Outstanding Reservations

Outstanding Reservations must never exceed Treasury Balance.

Original Commitment =
Amount Paid + Outstanding Obligation + Released Amount

Governance approval must not bypass solvency checks.

Partial payments reduce both the treasury balance
and outstanding reservations.

Cancellation releases only unpaid reservations.

Duplicate events must never produce duplicate payments.

All financial calculations use integer token units.

## 6. Reactive Integration

Reactive must be essential to the product.

Reactive observes authenticated governance and
milestone events across supported origin chains.

Reactive coordinates treasury actions through
authenticated destination callbacks.

Callback dispatch is not proof of successful execution.

Destination execution must be independently verified.

Failed callbacks require bounded recovery mechanisms.

No application-owned keeper or relayer may replace
Reactive's core autonomous execution responsibilities.

## 7. AI Integration

Primary model: qwen3.5:4b-q4_K_M
Primary provider: Ollama
Alternative: User-provided compatible AI API credentials.

AI must read actual onchain treasury information
through controlled application tools.

AI evaluates and explains proposed commitments.

AI may prepare proposals but cannot bypass
governance authorization or financial guardrails.

Smart contracts independently enforce financial rules.

The AI agent must never receive private keys.

No fake AI responses or silent simulated fallback.

The product must demonstrate Reactive execution
while the AI agent and browser are offline.

## 8. Development Rules

- Build from scratch.
- Do not reuse the old Veyntro implementation.
- Work exclusively on the main branch.
- Complete and audit each milestone before advancing.
- No mocks or dummy data in the delivered product.
- No simulated transactions presented as real evidence.
- Local tests supplement but never replace live evidence.
- No paid APIs, subscriptions or unauthorized spending.
- No mainnet deployment during the hackathon.
- Preserve reproducible evidence.
- Never claim unverified features are complete.
- Do not modify Settlio or other existing projects.
- Target 100 percent internal quality.
- Minimum internal review score: 95 percent.
- Critical security or functionality failures block approval.

## 9. Frontend Requirements

Brand: Pact
Tagline: Make commitments. Keep them.

Approved visual direction:
Warm neutral backgrounds, burnt orange and dark ink.
Linear-inspired interface discipline.
Modern Treasury-inspired financial information structure.

Primary colors:
Ivory: #F5F2EC
Burnt Orange: #C44724
Ink: #20201E
Clay: #E7D8CA
White: #FFFFFF

Typography:
Instrument Serif for editorial headings.
Inter for application interfaces.
IBM Plex Mono for financial and technical information.

Traditional wallet connection.
No Privy integration.

Public read-only access without mandatory wallet connection.

Independent desktop and mobile layouts.

Every financial balance and transaction displayed
in the live product must come from verified sources.

Reactive execution must be visible and understandable.

## 10. Core Product Workspaces

- Landing page
- Organization onboarding
- Treasury dashboard
- Treasury funding
- AI commitment workspace
- AI evaluation
- Governance workspace
- Proposal creation and voting
- Commitment management
- Milestone verification
- Reactive execution center
- Transaction evidence
- AI provider settings
- Organization permissions
- Documentation and quickstart

## 11. Judging Alignment

Execution:
Demonstrate genuine working transactions and callbacks.

Integration:
Reactive must perform indispensable product functions.

Usefulness:
Address a meaningful financial coordination problem.

Craft:
Deliver secure, readable, reproducible and usable software.

These are working judging categories.
Official submission requirements must be reverified.

## 12. Milestones

M0: Research, planning and technical validation.
M1: Financial commitment engine.
M2: Multi-chain Reactive integration.
M3: AI provider and agent integration.
M4: Frontend implementation.
M5: Security and end-to-end verification.
M6: Documentation, demonstration and submission.

## 13. Required Live Demonstration

Fund the Base treasury with genuine testnet USDC.

Approve commitments from multiple origin chains.

Demonstrate successful reservations and prevention
of financial overcommitment.

Demonstrate genuine AI evaluation using onchain data.

Stop the AI agent and close the browser.

Trigger an authorized milestone onchain.

Demonstrate Reactive-driven partial payment.

Verify updated treasury accounting.

Demonstrate duplicate payment protection.

Cancel an eligible commitment and release unpaid funds.

Demonstrate autonomous reconsideration of an
eligible previously unfunded commitment.

Provide verifiable transaction evidence.

## 14. Submission Requirements

- Public open-source GitHub repository.
- Appropriate open-source license.
- Public application URL.
- Verified deployment addresses.
- Genuine transaction hashes.
- Reactive execution evidence.
- Reproducible installation instructions.
- Ollama setup instructions.
- Judge walkthrough.
- Security documentation.
- Demonstration video within the official time limit.

Judges must have a repeatable verification journey.

## 15. Scope Control

Do not introduce additional chains during this hackathon.

Do not introduce cross-chain USDC bridging.

Do not introduce a native token.

Do not introduce speculative trading features.

Prioritize complete, reliable product journeys
over unnecessary feature expansion.

## 16. Current Status

Phase: M0
Status: IN PROGRESS

Verified:
- Independent Ubuntu workspace.
- Native Linux Node.js installation.
- Four-network target RPC connectivity.
- Selected Reactive infrastructure bytecode.
- Base Sepolia USDC contract metadata.
- Dedicated encrypted deployment wallet creation.
- Initial Qwen3.5 structured inference.
- Initial Qwen3.5 tool-call generation.
- Git repository initialization on main.
- Solidity 0.8.29 compiler compatibility.

Additional verified achievements:
- Testnet deployment and operational funding.
- Reactive Omni ABI and callback interface validation.
- Three genuine cross-chain execution routes.
- Nine successful canonical execution receipts.
- Network-reported finality and commitment verification.
- 37 passing Solidity security tests.
- 30 passing Python AI and tool security tests.
- Genuine Ollama read-only blockchain tool integration.
- Structured deterministic AI response validation.
- Upstream technical issue reporting.
- Reported library permission received.
- Documentary problem and competitor research recorded.

Pending:
- Direct user feedback and poll results.
- Final research source verification.
- Master plan consolidation.
- Repository security and secret-exposure audit.
- Initial Git commit.
- Final M0 acceptance.

The integration probes record numerical values.
They do not reserve or settle actual USDC.
M1 financial engine implementation remains blocked.


## Authoritative Requirements Documents

The following documents supplement this master plan:

- AGENTS.md
- docs/TECHNICAL_DECISIONS.md
- docs/JUDGING_CRITERIA.md
- docs/FUNCTIONAL_REQUIREMENTS.md
- docs/FRONTEND_REQUIREMENTS.md
- docs/SECURITY_REQUIREMENTS.md
- docs/MILESTONE_EXECUTION.md
- docs/issues/ISSUE_REGISTER.md
- docs/research/PROBLEM_VALIDATION.md
- docs/research/COMPETITIVE_LANDSCAPE.md
- docs/research/AI_FINANCIAL_SAFEGUARDS.md
- docs/research/RESEARCH_CONCLUSION.md

All documents must remain consistent.

Conflicts must be resolved explicitly before
implementing affected functionality.

Unverified claims must remain identified as such.

No implementation milestone may advance
without the required approval.
