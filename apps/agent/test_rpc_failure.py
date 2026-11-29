import subprocess

from tools.execution_state import (
    BASE,
    DESTINATION,
    read_uint,
    get_execution_state,
)

cases = [
    (
        "Unavailable RPC endpoint",
        "http://127.0.0.1:1",
        DESTINATION,
        "executionCount()(uint256)",
    ),
    (
        "Unsupported live contract function",
        BASE,
        DESTINATION,
        "pactUnsupportedFunction()(uint256)",
    ),
]

passed = 0

for label, rpc, contract, signature in cases:
    try:
        read_uint(rpc, contract, signature)

    except (
        subprocess.CalledProcessError,
        subprocess.TimeoutExpired,
        ValueError,
        IndexError,
    ) as error:
        print(f"PASS: {label}")
        print(f"Failure type: {type(error).__name__}")
        print("No fabricated result returned")
        passed += 1

    else:
        raise AssertionError(
            f"FAIL: {label} returned a value"
        )

print("\n=== LIVE SERVICE RECOVERY ===")

state = get_execution_state()

assert state["source"] == "live_testnet_contracts"
assert type(state["execution_count"]) is int

print("PASS: Genuine blockchain reads remain operational")
print("Dispatch count:", state["dispatch_count"])
print("Execution count:", state["execution_count"])
print("Recorded probe units:", state["recorded_probe_units"])

passed += 1

print(f"\nRPC tests: {passed}/3 passed")

assert passed == 3
