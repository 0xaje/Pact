import json
import subprocess
from datetime import datetime, timezone

BASE = "https://sepolia.base.org"
LASNA = "https://lasna-rpc.rnk.dev"

REACTIVE = "0x1979b3CEaC973E007a2cf532D28e608a92F59415"
DESTINATION = "0x4c4bF60f9B7d3b2b9fAE6fc3c9F73C9EAaFff137"


def cast_read(args):
    result = subprocess.run(
        ["cast", *args],
        capture_output=True,
        text=True,
        check=True,
        timeout=30,
    )
    return result.stdout.strip()


def block_hash(rpc, block):
    return cast_read([
        "block", str(block),
        "--field", "hash",
        "--rpc-url", rpc
    ])


def get_snapshot(rpc, expected_chain):
    chain_id = int(cast_read([
        "chain-id", "--rpc-url", rpc
    ]))

    if chain_id != expected_chain:
        raise RuntimeError("Unexpected network chain ID")

    block = int(cast_read([
        "block-number", "--rpc-url", rpc
    ]))

    return {
        "chain_id": chain_id,
        "block_number": block,
        "block_hash": block_hash(rpc, block),
    }


def read_uint(rpc, contract, signature, block=None):
    args = [
        "call", contract, signature,
        "--rpc-url", rpc
    ]

    if block is not None:
        args.extend(["--block", str(block)])

    value = int(cast_read(args).split()[0])

    if value < 0:
        raise ValueError("Unexpected negative value")

    return value


def verify_snapshot(rpc, snapshot):
    current = block_hash(rpc, snapshot["block_number"])

    if current.lower() != snapshot["block_hash"].lower():
        raise RuntimeError("Snapshot block hash changed")


def get_execution_state():
    started = datetime.now(timezone.utc).isoformat()

    reactive = get_snapshot(LASNA, 5318007)
    destination = get_snapshot(BASE, 84532)

    rb = reactive["block_number"]
    db = destination["block_number"]

    state = {
        "source": "live_testnet_contracts",
        "read_started_at": started,
        "reactive_chain_id": 5318007,
        "destination_chain_id": 84532,
        "reactive_contract": REACTIVE,
        "destination_contract": DESTINATION,
        "reactive_snapshot": reactive,
        "destination_snapshot": destination,
        "dispatch_count": read_uint(
            LASNA, REACTIVE, "dispatchCount()(uint256)", rb
        ),
        "execution_count": read_uint(
            BASE, DESTINATION, "executionCount()(uint256)", db
        ),
        "recorded_probe_units": read_uint(
            BASE, DESTINATION,
            "totalRecordedAmount()(uint256)", db
        ),
        "reactive_debt_wei": read_uint(
            LASNA, REACTIVE,
            "outstandingDebt()(uint256)", rb
        ),
        "destination_debt_wei": read_uint(
            BASE, DESTINATION,
            "outstandingDebt()(uint256)", db
        ),
        "financial_settlement_verified": False,
        "amount_type": "probe_units_not_USDC",
    }

    verify_snapshot(LASNA, reactive)
    verify_snapshot(BASE, destination)

    state["observed_at"] = (
        datetime.now(timezone.utc).isoformat()
    )
    state["snapshot_hashes_verified"] = True

    return state


if __name__ == "__main__":
    print(json.dumps(get_execution_state(), indent=2))
