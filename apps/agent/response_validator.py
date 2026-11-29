FIELDS = {
    "dispatch_count": int,
    "execution_count": int,
    "recorded_probe_units": int,
    "reactive_debt_wei": int,
    "destination_debt_wei": int,
    "financial_settlement_verified": bool,
    "amount_type": str,
}

SCHEMA = {
    "type": "object",
    "properties": {
        key: {
            "type": {
                int: "integer",
                bool: "boolean",
                str: "string",
            }[kind]
        }
        for key, kind in FIELDS.items()
    },
    "required": list(FIELDS),
    "additionalProperties": False,
}


def validate_response(response, live_state):
    if not isinstance(response, dict):
        raise ValueError("Response must be an object")

    if set(response) != set(FIELDS):
        raise ValueError("Unexpected or missing fields")

    for key, kind in FIELDS.items():
        if type(response[key]) is not kind:
            raise ValueError(f"Invalid type: {key}")

        if response[key] != live_state[key]:
            raise ValueError(f"Live state mismatch: {key}")

    return response


def render_verified_response(response):
    return (
        f"Reactive dispatches: {response['dispatch_count']}\n"
        f"Completed executions: {response['execution_count']}\n"
        f"Recorded probe units: {response['recorded_probe_units']:,}\n"
        f"Reactive debt: {response['reactive_debt_wei']} wei\n"
        f"Destination debt: {response['destination_debt_wei']} wei\n"
        f"Financial settlement verified: "
        f"{response['financial_settlement_verified']}\n\n"
        "Probe units are recorded numerical values, not tokens.\n"
        "Operational debt is not total execution cost.\n"
        "Probe execution does not establish financial settlement."
    )
