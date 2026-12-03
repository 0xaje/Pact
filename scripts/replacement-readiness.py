#!/usr/bin/env python3
"""Read-only network observations for a proposed Pact replacement.

No wallet, key, signing, simulation, or transaction is used. Run before and
after deployment; a pre-deployment run cannot certify future subscriptions.
"""

import json
import os
import subprocess
import sys
import time
from urllib.error import URLError
from urllib.request import Request, urlopen
from urllib.error import HTTPError

BASE = os.environ.get("BASE_RPC", "https://sepolia.base.org")
LASNA = os.environ.get("LASNA_RPC", "https://lasna-rpc.rnk.dev")
ETHEREUM = os.environ.get("ETHEREUM_RPC")
UNICHAIN = os.environ.get("UNICHAIN_RPC")
PROXY = "0x476F44b11F5C942c58f4c8E3d0300E5710743585"
SYSTEM = "0x8888888888888888888888888888888888888888"
REGISTRY = "0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e"
ORIGIN = "0x0A15E453E588e3948b1435f83CED8F1D80223F50"
TREASURY = os.environ.get("PACT_TREASURY_ADDRESS")
COORDINATOR = os.environ.get("PACT_COORDINATOR_ADDRESS")
RECEIVER = os.environ.get("PACT_RECEIVER_ADDRESS")

STARTUP_FILTERS = {
    REGISTRY: (
        "OrgLifecycleSnapshot(bytes32,address,uint64,bool)",
        "OriginConfigurationSnapshot(bytes32,uint256,address,bool,uint64)",
        "RemoteScopeAuthorized(bytes32,uint256,address,address,uint64,uint64)",
    ),
    ORIGIN: ("ExistingOrgSynced(bytes32,address,uint64,bool)",),
}
TREASURY_FILTERS = (
    "LiquidityAvailable(bytes32,uint256)",
    "ReconsiderationContinuationRequired(bytes32,uint256,uint256)",
)
ACK_FILTER = "CallbackExecutionAcknowledged(bytes32,bytes32,uint8,uint8)"


def rpc(url, method, params=None):
    body = json.dumps({"jsonrpc": "2.0", "id": 1, "method": method,
                       "params": [] if params is None else params}).encode()
    req = Request(url, body, {"Content-Type": "application/json",
                              "User-Agent": "Pact-readonly-preflight/1.0"})
    network = "Base Sepolia" if url == BASE else "Reactive Lasna" if url == LASNA else "configured RPC"
    for attempt in range(2):
        try:
            with urlopen(req, timeout=20) as response:
                result = json.load(response)
            break
        except HTTPError as exc:
            raise RuntimeError(f"{network} {method}: HTTP {exc.code} from RPC; "
                               "try an accessible RPC via BASE_RPC or LASNA_RPC") from exc
        except (TimeoutError, URLError) as exc:
            if attempt:
                raise RuntimeError(f"{network} {method}: RPC timed out twice; "
                                   "try another endpoint via BASE_RPC or LASNA_RPC") from exc
            time.sleep(1)
    if "error" in result or "result" not in result:
        raise RuntimeError(f"{method}: {result.get('error', 'missing result')}")
    return result["result"]


def address(value):
    if not isinstance(value, str) or len(value) != 42 or not value.startswith("0x"):
        raise ValueError("Expected 20-byte address")
    int(value[2:], 16)
    return value.lower()


def check_chain(label, url, expected):
    print(f"Checking {label} identity and finality...", flush=True)
    chain = int(rpc(url, "eth_chainId"), 16)
    if chain != expected:
        raise RuntimeError(f"{label} chain mismatch: {chain}")
    latest = rpc(url, "eth_getBlockByNumber", ["latest", False])
    finalized = rpc(url, "eth_getBlockByNumber", ["finalized", False])
    if not latest or not finalized:
        raise RuntimeError(f"{label} block response missing")
    if int(finalized["number"], 16) > int(latest["number"], 16):
        # Public RPC load balancers can serve consecutive requests from nodes
        # at different sync points. Re-read once; never accept an impossible pair.
        latest = rpc(url, "eth_getBlockByNumber", ["latest", False])
        if not latest or int(finalized["number"], 16) > int(latest["number"], 16):
            raise RuntimeError(f"{label}: finalized height exceeds latest tip; "
                               "RPC responses are inconsistent; do not select a cutoff")
    same_height = rpc(url, "eth_getBlockByNumber", [finalized["number"], False])
    if not same_height or same_height.get("hash", "").lower() != finalized.get("hash", "").lower():
        raise RuntimeError(f"{label}: finalized block hash disagrees with height lookup")
    print(f"{label}: chain={chain} tip={int(latest['number'], 16)} "
          f"finalized={int(finalized['number'], 16)} "
          f"finalized_hash={finalized['hash']}")
    print("  OBSERVATION ONLY: these heights are not approved migration cutoffs")


def fee_settings(label, url, contract):
    print(f"Checking {label} fee settings...", flush=True)
    for name in ("_gasPriceCoeffPer1000", "_extraGas", "_maxChargeGas"):
        selector = subprocess.run(["cast", "sig", name + "()"], check=True,
                                  capture_output=True, text=True, timeout=10).stdout.strip()
        value = rpc(url, "eth_call", [{"to": contract, "data": selector}, "latest"])
        print(f"{label} {name}: {int(value, 16)}")


def subscriptions():
    if not COORDINATOR:
        print("UNVERIFIED: set PACT_COORDINATOR_ADDRESS after deployment to inspect live filters")
        return
    coordinator = address(COORDINATOR)
    if not TREASURY:
        raise RuntimeError("Set PACT_TREASURY_ADDRESS to check all startup subscriptions")
    result = rpc(LASNA, "rnk_getFilters")
    filters = (result.get("TopicFilters", result.get("topicFilters"))
               if isinstance(result, dict) else None)
    if not isinstance(filters, list):
        raise RuntimeError("Unexpected rnk_getFilters structure")
    active = [f for f in filters if any(
        isinstance(c, dict) and c.get("Active") is True and
        str(c.get("Contract", "")).lower() == coordinator
        for c in f.get("Configs", []))]
    print(f"Coordinator {coordinator}: {len(active)} active filters "
          f"(index version {result.get('Version', result.get('version'))})")
    expected = {address(emitter): signatures for emitter, signatures in STARTUP_FILTERS.items()}
    expected[address(TREASURY)] = TREASURY_FILTERS
    if RECEIVER:
        expected[address(RECEIVER)] = (ACK_FILTER,)
    else:
        print("UNVERIFIED: set PACT_RECEIVER_ADDRESS after destination configuration to check acknowledgment filter")
    for emitter, signatures in expected.items():
        for signature in signatures:
            topic = subprocess.run(["cast", "keccak", signature], check=True,
                                   capture_output=True, text=True, timeout=10).stdout.strip().lower()
            matches = [f for f in active if int(f.get("ChainId", -1)) == 84532 and
                       str(f.get("Contract", "")).lower() == emitter and
                       isinstance(f.get("Topics"), list) and f["Topics"] and
                       str(f["Topics"][0]).lower() == topic]
            if not matches:
                raise RuntimeError(f"Missing active Base Sepolia filter for {emitter}, event {signature}")
            print(f"  PASS Base emitter {emitter}, event {signature}")
    print("Filter presence does not prove delivery, log ordering, or callback success")


if __name__ == "__main__":
    try:
        check_chain("Base Sepolia", BASE, 84532)
        check_chain("Reactive Lasna", LASNA, 5318007)
        for label, url, chain_id in (("Ethereum Sepolia", ETHEREUM, 11155111),
                                     ("Unichain Sepolia", UNICHAIN, 1301)):
            if url:
                check_chain(label, url, chain_id)
            else:
                print(f"UNVERIFIED {label}: set {'ETHEREUM_RPC' if chain_id == 11155111 else 'UNICHAIN_RPC'}")
        fee_settings("Lasna system", LASNA, SYSTEM)
        fee_settings("Base callback proxy", BASE, PROXY)
        subscriptions()
    except Exception as exc:
        print(f"READINESS INCOMPLETE: {exc}", file=sys.stderr)
        sys.exit(1)
