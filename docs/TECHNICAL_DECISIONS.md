# Pact Technical Decisions

## TD-001: Network Architecture

Status: Accepted

Base Sepolia: Governance, treasury and settlement.
Ethereum Sepolia: Governance and milestone events.
Unichain Sepolia: Governance and milestone events.
Reactive Lasna: Autonomous execution.

Arbitrum Sepolia is excluded.

## TD-002: Authoritative Treasury

Status: Accepted

One USDC treasury on Base Sepolia.

All financial reservations and payments must be
enforced atomically by the authoritative treasury.

## TD-003: Reactive Omni Integration

Status: Accepted for implementation
Live verification: Completed at integration-probe level

Reference repository:
https://github.com/Reactive-Network/reactive-lib-omni

Inspected commit:
3ade0dcf1d27e67e5783ef807e73a1b9e0c0cce8

Use the current Omni architecture.

System contract:
0x8888888888888888888888888888888888888888

Use requestCallbackV_1_0 for callback requests.

Do not use deprecated Callback event dispatch.

## TD-004: Callback Authentication

Status: Accepted

Every destination callback must authenticate:

1. The authorized callback proxy.
2. The authorized Reactive contract identity.

Every incoming origin event must be validated
against its registered chain, contract and event type.

Duplicate execution must be prevented.

## TD-005: Library Licensing

Status: Permission reported; formal license absent

The inspected Reactive library has UNLICENSED
SPDX identifiers and no visible license file.

Do not redistribute the upstream implementation.

Use original Pact implementations and minimal
ABI-compatible interfaces.

Permission was reported through Telegram on 2026-11-29.
See evidence/m0/upstream-confirmations.txt.
Respondent authority and correspondence are not
independently authenticated.

## TD-006: Execution Funding

Status: Accepted

Reactive execution funding and Base callback
funding must be tracked separately from USDC.

Outstanding service debts must be inspectable.

Failed execution must not be reported as success.

## TD-007: AI Provider

Status: Probe-level AI tooling verified; financial product integration pending live verification

Primary provider: Ollama.
Primary model: qwen3.5:4b-q4_K_M.

The new loopback-only endpoint reads pinned Base treasury state and checks token custody before calling Ollama; isolated validation tests pass. A real Base-plus-Ollama assessment, judge access, and approval workflow integration are not yet verified. Older probe tooling reads separate probe contracts and does not establish financial product integration.

Deterministic smart contracts enforce all
financial restrictions independently of AI.

## TD-008: Integration Validation

Status: Integration probes verified

Before building the complete financial engine,
prove genuine event delivery and callback execution.

Verified routes:

- Unichain Sepolia -> Reactive Lasna -> Base Sepolia.
- Ethereum Sepolia -> Reactive Lasna -> Base Sepolia.
- Base Sepolia -> Reactive Lasna -> Base Sepolia.

All nine execution receipts passed canonical and
network-reported finality verification.

See evidence/m0/final-committed-transaction-audit.txt.

These probes establish integration feasibility,
not actual USDC settlement.

Local tests cannot replace live transaction evidence.
