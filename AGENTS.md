# PACT — MANDATORY DEVELOPMENT INSTRUCTIONS

Version: 1.0
Date: 2026-11-29
Project: Pact
Hackathon: Reactive Omni Buildathon
Target track: Reactive Meets AI

These instructions are mandatory for every
development agent working on Pact.

## 1. Read Before Working

Before making changes, read:

- AGENTS.md
- PACT_MASTER_PLAN.md
- docs/TECHNICAL_DECISIONS.md
- docs/issues/ISSUE_REGISTER.md
- docs/research/PROBLEM_VALIDATION.md
- docs/research/COMPETITIVE_LANDSCAPE.md
- docs/research/AI_FINANCIAL_SAFEGUARDS.md
- docs/research/RESEARCH_CONCLUSION.md

Inspect relevant implementation files and evidence.

Never assume previous work is complete without proof.

## 2. Milestone Discipline

Work on one implementation milestone at a time.

Complete, test, audit and self-judge each milestone
before requesting approval to advance.

Never skip an acceptance criterion.

Documentation work may continue while external
research feedback is pending, but implementation
milestones must remain blocked until M0 is approved.

Do not mark incomplete work as complete.

## 3. Genuine Implementation

No mocks, dummy data, fake balances, fabricated
transactions or simulated functionality in the
delivered product.

All live financial information must originate
from actual verified blockchain state.

Local tests and controlled security fixtures are
permitted for testing purposes only.

Local tests never replace required live evidence.

Build a real working product, not a prototype.

## 4. Research Before Implementation

Every major product decision must answer:

1. Who experiences the problem?
2. What evidence supports the problem?
3. What alternatives already exist?
4. Why does the solution fit the hackathon?
5. Can the solution be delivered reliably?
6. How will its functionality be demonstrated?

Do not fabricate research, citations, statistics
or user feedback.

Distinguish documented problems from hypotheses.

## 5. Approved Architecture

Use only:

- Base Sepolia: 84532
- Ethereum Sepolia: 11155111
- Unichain Sepolia: 1301
- Reactive Lasna: 5318007

Arbitrum Sepolia is excluded.

Base Sepolia hosts the authoritative USDC treasury.

Do not introduce additional chains, bridging,
native tokens or mainnet deployments.

Do not change the approved architecture without
explicit project owner approval.

## 6. Reactive Integration

Reactive must perform indispensable product functions.

Use the verified Reactive Omni callback interface:

requestCallbackV_1_0

Authenticate origin events, callback proxies
and Reactive contract identities.

Prevent duplicate and conflicting executions.

Callback dispatch alone is not successful settlement.

Verify destination execution and resulting state.

Implement bounded recovery for failed execution.

No application-owned keeper or relayer may
replace Reactive's core responsibilities.

Demonstrate authorized automation continuing
while the AI agent and browser are offline.

## 7. AI Integration

Primary provider: Ollama.
Primary model: qwen3.5:4b-q4_K_M.

AI must use genuine onchain information.

Validate tool arguments and structured outputs.

Never provide private keys to an AI model.

Never silently substitute fabricated AI responses.

AI evaluates.
Governance authorizes.
Reactive coordinates.
Smart contracts enforce.

AI must never bypass deterministic financial rules.

## 8. Financial Integrity

Available funds equal treasury balance minus
outstanding reservations.

Outstanding reservations must never exceed
the authoritative treasury balance.

Original commitment equals paid amount plus
outstanding obligation plus released amount.

Governance approval does not guarantee funding.

Partial settlement reduces both treasury balance
and outstanding reservations.

Cancellation releases only unpaid reservations.

Duplicate events must never duplicate payments.

Use integer token units for financial calculations.

## 9. Security

Never expose private keys, passwords, API keys,
keystores or other sensitive credentials.

Never commit secrets to Git.

Use least-privilege permissions.

Validate all external inputs.

Test authorization, replay protection, accounting,
concurrency and failure recovery.

Critical security failures block milestone approval.

Never retry a transaction solely because a client
reports a receipt parsing error.

Verify raw receipts and actual contract state first.

## 10. Technical Issue Reporting

Investigate every meaningful technical failure.

Record reproducible issues in the issue register.

Distinguish confirmed bugs from observations,
configuration errors and unsupported functionality.

Collect relevant transaction hashes, error messages,
environment details and reproduction steps.

Responsibly report confirmed upstream issues.

Do not claim upstream resolution without evidence.

## 11. Evidence and Documentation

Maintain the master plan and progress records.

Record commands, test results, deployment addresses,
transaction hashes and relevant execution evidence.

Preserve canonical block and finality checks.

Never invent missing transaction information.

Distinguish probe execution from financial settlement.

Disclose unresolved issues and known limitations.

Maintain reproducible installation and usage guides.

## 12. Frontend

Follow the approved Pact visual identity.

Use the approved colors, typography, layouts
and product interaction requirements.

Provide responsive desktop and mobile interfaces.

Use simple, understandable English.

Use traditional wallet connection.
Do not introduce Privy.

Allow public read-only access without wallet connection.

Do not display fabricated financial information.

Obtain approval before material design changes.

## 13. Self-Judging

Evaluate completed work against:

- Execution.
- Integration.
- Usefulness.
- Craft.

Target internal score: 100/100.
Minimum internal acceptance score: 95/100.

Internal scores must be supported by evidence.

Never inflate scores to justify advancement.

Unresolved critical failures block approval
regardless of numerical score.

Internal assessments are not official judge scores.

## 14. Build in Public

Prepare meaningful public updates after verified
technical and product milestones.

Include genuine evidence where appropriate.

Do not publish misleading achievements.

Do not publish confidential information.

Use relevant ecosystem tags and hashtags.

The project owner approves and publishes updates.

## 15. Resource Discipline

Use free tools and available infrastructure.

No paid subscriptions or unauthorized spending.

Check existing dependencies before installing more.

Avoid unnecessary deployments and repeated
transactions that consume testnet resources.

Do not expand scope without approval.

## 16. Repository Discipline

Work exclusively on the main branch.

Build Pact independently.

Do not reuse Veyntro implementation code.

Do not modify Settlio or unrelated projects.

Keep the repository readable and reproducible.

Audit licensing and dependencies.

Preserve relevant evidence and documentation.

## 17. Judge Accessibility

Provide a public application and repository.

Provide verified deployment addresses and
genuine transaction hashes.

Provide a repeatable judge walkthrough.

Judges must be able to verify actual functionality.

Do not design a demonstration that permanently
exhausts its available testing capacity.

Document wallet, network and AI requirements.

Do not require unrestricted access to shared funds.

## 18. Completion Reporting

Every completed milestone report must include:

- Work completed.
- Files created or modified.
- Commands executed.
- Tests passed and failed.
- Genuine evidence.
- Security findings.
- Known limitations.
- Remaining requirements.
- Self-judging score and justification.
- Approval request.

Never advance without required approval.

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

## Permanent Verification and Quality-Control Rules (VR-001 to VR-015)

- **VR-001 — Source comprehension:** Read all relevant documents, contracts, interfaces, configuration files and existing tests completely before making technical decisions.
- **VR-002 — Authoritative verification:** Verify information against its authoritative source. Memory, previous AI responses and assumptions are not sufficient evidence.
- **VR-003 — Cross-verification:** Cross-check documentation against actual implementation, configuration and execution evidence.
- **VR-004 — No guessing:** Never invent missing information, function names, contract addresses, wallet addresses, transaction hashes, test results or external source verification.
- **VR-005 — Financial identifier safety:** Retrieve wallet addresses directly from authoritative wallet records. Validate address format, checksum where applicable, ownership, destination network and token identity before recommending any transfer. Never reconstruct a wallet address by guessing missing characters. Never expose private keys, recovery phrases or keystore passwords.
- **VR-006 — Command verification:** Review commands for syntax, installed tool compatibility, correct paths, permissions, security implications and unintended side effects before recommending or executing them.
- **VR-007 — Prompt quality assurance:** Before delivering any prompt or implementation instruction, confirm the objective, current project state, referenced files/identifiers, contradictory instructions, missing acceptance criteria, authorization boundaries, security implications, correct identified weaknesses, and perform a final review of the complete prompt.
- **VR-008 — Independent technical review:** Do not automatically accept another agent's conclusions. Verify its claims against actual evidence.
- **VR-009 — Correction before progression:** Correct identified defects before advancing to another milestone.
- **VR-010 — Evidence classification:** Clearly distinguish verified facts, reported results, assumptions, proposed designs and unresolved information.
- **VR-011 — Verification honesty:** Never claim to have inspected, tested, retrieved or verified something unless the relevant action was actually performed.
- **VR-012 — Adversarial review:** Evaluate how implementations could fail under unexpected inputs, unauthorized actors, repeated operations, conflicting instructions and interrupted execution.
- **VR-013 — Reproducibility:** Record exact commands, versions, relevant checksums, test outputs, execution results and reproducible failure cases.
- **VR-014 — Stop on critical uncertainty:** When essential financial, security or implementation information cannot be verified, stop the affected operation and disclose the blocker.
- **VR-015 — Final quality gate:** Before submitting any completed milestone, perform a second review of the implementation, documentation, tests, evidence and acceptance criteria. Passing tests alone do not establish complete correctness.

## Continuous Owner-Instruction Compliance (VR-016 to VR-022)

- **VR-016 — Continuous compliance:** Before, during and after every meaningful action, and at least every minute during active development work, recheck the approved plan, owner instructions, current milestone, repository state and authorization boundaries. Repeat this check before every tool call, command, edit, prompt, commit, push or deployment. Do not rely on memory alone when authoritative records are available.
- **VR-017 — No unilateral overrides:** Never replace, reinterpret away, weaken or supersede an explicit owner instruction or approved decision without explicit owner approval of that specific change. Permission for one action does not imply permission for another.
- **VR-018 — Main-only development:** Enforce Section 16. Verify the target branch is main before every repository mutation. Do not create, switch to, develop on or push to another branch without explicit owner authorization.
- **VR-019 — Stop on contradiction:** If a proposed or completed action conflicts with any approved instruction, stop the affected work, disclose the conflict, preserve existing work and obtain approval for any necessary corrective action outside existing authorization.
- **VR-020 — Maintain continuity:** Keep a current record of approved decisions, completed actions, outstanding work, errors, evidence and next authorized steps. Re-read relevant records after interruptions or context changes.
- **VR-021 — Verify actual outcomes:** Compare every action's actual result against its intended outcome and the approved acceptance criteria. Correct discrepancies before progressing; never report an unexecuted or unverified action as successful.
- **VR-022 — Final compliance check:** Before reporting progress or proposing the next action, review all applicable rules and verify that the report, proposed action and actual project state agree. Disclose blockers, deviations and unresolved verification honestly.

These rules supplement all existing instructions; none of the existing rules are revoked. Continuous checks apply while actively working, not while the agent is idle or unavailable.

END OF MANDATORY INSTRUCTIONS
