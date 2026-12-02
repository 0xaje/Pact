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

The read-only browser workspace in `apps/web` uses a hosted ethers module.
Its browser and network behavior still require release verification.

## Development Status

Current milestone: M2 / 5B.09 controlled replacement, with M3 AI financial integration and M4 frontend still incomplete. The latest owner-reported local regression is 286/286 Foundry tests; this is not live financial execution evidence.

The original 600,000-gas callback failed at the destination. A replacement stack has not been deployed; live USDC settlement and a working financial AI journey remain pending. `apps/web` provides read-only accounting for the original treasury, with no write transactions.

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
