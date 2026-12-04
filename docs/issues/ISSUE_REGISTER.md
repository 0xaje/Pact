# Pact Technical Issue Register

Updated: 2026-12-04

| ID | Issue | Status | Required action |
|---|---|---|---|
| PACT-001 | Foundry deployment reporting discrepancy | Reported | Verify raw receipts before retrying |
| PACT-002 | Null effectiveGasPrice | Reported | Await upstream clarification |
| PACT-003 | Upstream library licensing | Permission received | Retain original implementation and minimal ABI |
| PACT-004 | Unichain block hash changed | Canonical and finality checks passed | Preserve evidence; original cause unconfirmed |
| PACT-005 | Base RPC HTTP 403 with urllib | Workaround verified | Use supported RPC client |
| PACT-006 | Terminal paste corruption | Local environment issue | Validate commands and generated files |
| PACT-007 | Base RPC 200-block log query limit | Workaround verified | Use bounded pagination |
| PACT-008 | Callback gas consumption differences | Observation | Measure production execution costs |
| PACT-009 | Unsupported AI financial interpretation | Mitigated and tested | Enforce structured deterministic validation |
| PACT-010 | Zero cumulativeGasUsed | Reported | Await upstream clarification |
| PACT-011 | Original 600,000-gas financial callback failed; dispatch pending | Confirmed live failure | Preserve original lineage; verify separate 5B.09 replacement without claiming recovery |
| PACT-012 | Fresh replacement subscription, migration cutoff, and source-log ordering unverified live | Open deployment blocker | Freeze approvals, verify finalized boundaries and filters, then prove fresh event ingestion before governance action |
| PACT-013 | Public frontend and financial AI workflow incomplete | Open product blocker | Verify real Base-plus-Ollama assessment and implement repeatable authorized browser journeys |
| PACT-014 | Local AI hallucinated 100,000,000 units and called an affordable 1 USDC proposal unaffordable | Corrected locally; live rerun pending | Model now selects a bounded reason code; server validates it against deterministic affordability and constructs financial figures from verified chain state. Restart service and rerun funded and unfunded cases before trusting AI display. |

## Responsible disclosure

PACT-001, PACT-002 and PACT-010 were reported
together on 2026-11-29, as confirmed by the builder.

Upstream acknowledgment and resolution remain pending.

## Development requirements

- Never retry a transaction solely because a client
  reports a receipt parsing error.
- Verify transaction status and relevant contract state.
- Use bounded event pagination.
- Maintain canonical block and finality verification.
- Never invent missing gas accounting values.
- Never allow AI to override deterministic financial rules.
- Preserve genuine transaction evidence.
- Record new issues throughout all milestones.

## Limitations

- Exact Foundry parser root cause remains unconfirmed.
- Newer Foundry versions have not been tested.
- Callback gas differences are not classified as bugs.
- Library permission was reported through Telegram.
- Formal upstream license remains absent.
- Correspondence has not been independently authenticated.
- Reported issues are not claimed as resolved.
