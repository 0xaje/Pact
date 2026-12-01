# Pact - AI Financial Safeguards

Date: 2026-11-29
Milestone: M0.15C
Status: Documentary research completed

## 1. Circle Agent Wallets

Documented capabilities:
- Programmable USDC wallets for AI agents.
- Spending limits and destination restrictions.
- Cross-chain transfers.
- Time-bounded permissions.

Sources:
https://www.circle.com/agent-stack
https://www.circle.com/blog/how-ai-agents-hold-and-spend-money

Important evidence:
Circle's November 19, 2026 article identifies
aggregate budgets for agents sharing funds,
future spending authority and duplicate-payment
prevention as important financial safeguards.

Relevance:
Independent industry guidance supports the
financial risk class that Pact addresses.

Limitation:
This does not establish direct demand for Pact
or prove that shared budget enforcement is novel.

## 2. Coinbase AgentKit

The AgentKit repository identifies limitations
regarding SDK-level spending caps, destination
allowlists and human approval for transfers.

Source:
https://github.com/coinbase/AgentKit

Relevance:
AI reasoning must be separated from deterministic
financial authorization and enforcement.

Limitation:
The finding concerns AgentKit itself, not all
Coinbase agentic wallet products.

## 3. Safe AI treasury controls

Documented capabilities:
- Token-specific agent spending allowances.
- One-time allowances.
- Periodically renewable allowances.

Source:
https://docs.safe.global/home/ai-agent-quickstarts/agent-with-spending-limit

Relevance:
Controlled treasury access for autonomous agents
is an established use case.

Pact differentiation hypothesis:
Manage outstanding funded commitments and
their complete settlement lifecycle.

## 4. ERC-8196

Documented policy concepts:
- Authorized actions and contracts.
- Transaction and daily value limits.
- Time-bounded authority.
- Agent delegation.

Source:
https://eips.ethereum.org/EIPS/eip-8196

Relevance:
Agent authorization is an active area of
Ethereum infrastructure development.

Limitation:
Pact does not claim ERC-8196 compliance.

## Product requirements reinforced

- AI evaluates but cannot bypass enforcement.
- Governance authorizes financial commitments.
- Approval and funding are separate states.
- Shared treasury accounting is authoritative.
- Outstanding reservations reduce available funds.
- Reactive coordinates authenticated events.
- Duplicate settlement is prevented.
- Authorized automation can continue without AI.
- Execution outcomes remain independently verifiable.

## Positioning hypothesis

Pact coordinates funded financial commitments
across multiple governance origins using one
authoritative treasury.

Its proposed specialization is the combination
of AI evaluation, deterministic solvency,
cross-chain event coordination, milestone
settlement and commitment lifecycle accounting.

## Research limitations

Documentation-level analysis only.
No competing products were independently tested.
Absolute uniqueness has not been established.
Direct user feedback remains pending.
Coinbase Agentic Wallet policies require a
separate comparison from AgentKit.
Financial enforcement is not yet implemented.

M0.15 remains open.
