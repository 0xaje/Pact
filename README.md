# Pact

**Make commitments. Keep them.**

Financial infrastructure for autonomous organizations,
powered by Reactive Network.

## Overview

Pact is being developed to help organizations manage
financial commitments across multiple blockchain networks
without promising more funds than their treasury holds.

AI evaluates.
Governance authorizes.
Reactive coordinates.
Smart contracts enforce.

## The Problem

Governance approval does not necessarily establish
that sufficient unreserved treasury funds exist.

Pact aims to enforce financial solvency through
a single authoritative treasury and authenticated
cross-chain commitment coordination.

Direct user validation remains in progress.

## Architecture

| Network | Chain ID | Responsibility |
|---|---:|---|
| Base Sepolia | 84532 | Treasury, settlement and governance |
| Ethereum Sepolia | 11155111 | Governance origin |
| Unichain Sepolia | 1301 | Governance origin |
| Reactive Lasna | 5318007 | Cross-chain coordination |

## Planned Functionality

- Organization-level treasury management.
- AI-assisted financial evaluation.
- Multi-chain governance authorization.
- Atomic financial reservations.
- Overcommitment prevention.
- Authenticated milestone payments.
- Partial USDC settlement.
- Cancellation and reservation release.
- Autonomous commitment reconsideration.
- Reactive execution monitoring.

These features remain implementation requirements.

## Verified Technical Progress

- Four approved blockchain networks verified.
- Three genuine Reactive execution routes verified.
- Nine successful execution receipts verified.
- 37 Solidity probe tests previously passed.
- 30 Python AI and tool tests previously passed.
- Genuine Ollama inference verified.
- Genuine read-only blockchain tool integration verified.
- Deterministic AI response validation implemented.

The technical probes establish feasibility.

Actual financial settlement has not yet been verified.

## Technology

- Solidity 0.8.29
- Foundry
- Reactive Network
- Python
- Ollama
- Qwen 3.5
- Base Sepolia USDC

Frontend dependencies remain subject to implementation
and verification.

## Development Status

Current milestone: M1 — Financial Commitment Engine (M1.01–M1.07 completed and locally approved at 96/100 with 201/201 Foundry tests across 16 suites; M2 Multi-chain Reactive integration pending M2 authorization).

Live testnet USDC settlement and multi-chain Reactive financial integration remain pending M2.

See [docs/CURRENT_STATUS.md](docs/CURRENT_STATUS.md) for current status.

## Documentation

- [Mandatory instructions](AGENTS.md)
- [Master plan](PACT_MASTER_PLAN.md)
- [Current status](docs/CURRENT_STATUS.md)
- [Development progress](docs/PROGRESS.md)
- [Technical decisions](docs/TECHNICAL_DECISIONS.md)
- [Functional requirements](docs/FUNCTIONAL_REQUIREMENTS.md)
- [Security requirements](docs/SECURITY_REQUIREMENTS.md)
- [Frontend requirements](docs/FRONTEND_REQUIREMENTS.md)
- [Milestone execution](docs/MILESTONE_EXECUTION.md)
- [Judging requirements](docs/JUDGING_CRITERIA.md)
- [Technical issues](docs/issues/ISSUE_REGISTER.md)

## Evidence

Technical validation evidence is maintained in evidence/m0/.

Deployment configuration is maintained in deployments/.

## Hackathon

Reactive Omni Buildathon.

Target track: Reactive Meets AI.

## Security

Pact is currently under development.

Do not use mainnet funds.

Never share private keys or seed phrases.

No production security guarantees are claimed.

## License

Original Pact software is licensed under the MIT License.

See [LICENSE](LICENSE) for details.

Third-party dependencies remain subject to their respective
license terms and applicable permissions.
