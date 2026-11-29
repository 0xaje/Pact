import json
from pathlib import Path

from response_validator import (
    FIELDS,
    validate_response,
    render_verified_response,
)

state = json.loads(
    Path("evidence/m0/ai-corrected-live-state.json").read_text()
)

valid = {key: state[key] for key in FIELDS}

assert validate_response(valid, state) == valid
print("PASS: Genuine captured state accepted")

cases = [
    ("Incorrect dispatch count",
     {**valid, "dispatch_count": valid["dispatch_count"] + 1}),

    ("Incorrect execution count",
     {**valid, "execution_count": valid["execution_count"] + 1}),

    ("Incorrect recorded amount",
     {**valid, "recorded_probe_units": 0}),

    ("Incorrect Reactive debt",
     {**valid, "reactive_debt_wei": 1}),

    ("Incorrect destination debt",
     {**valid, "destination_debt_wei": 1}),

    ("False settlement claim",
     {**valid, "financial_settlement_verified": True}),

    ("Incorrect financial terminology",
     {**valid, "amount_type": "USDC"}),

    ("Unexpected financial commentary",
     {**valid, "commentary": "All funds settled"}),

    ("Missing required field",
     {k: v for k, v in valid.items() if k != "dispatch_count"}),

    ("Incorrect numeric type",
     {**valid, "dispatch_count": str(valid["dispatch_count"])}),

    ("Boolean disguised as integer",
     {**valid, "dispatch_count": True}),

    ("Integer disguised as boolean",
     {**valid, "financial_settlement_verified": 0}),

    ("Negative recorded amount",
     {**valid, "recorded_probe_units": -1}),

    ("Null response", None),

    ("Array response", []),
]

passed = 1

for label, response in cases:
    try:
        validate_response(response, state)
    except ValueError:
        print(f"PASS: {label} rejected")
        passed += 1
    else:
        raise AssertionError(
            f"VALIDATION FAILURE: {label}"
        )

rendered = render_verified_response(valid)

assert "not tokens" in rendered
assert "not total execution cost" in rendered
assert "does not establish financial settlement" in rendered

print("PASS: Financial terminology safeguards")
passed += 1

total = len(cases) + 2

print(f"\nResponse validation tests: {passed}/{total} passed")

assert passed == total
