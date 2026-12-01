#!/usr/bin/env bash
# Pact 5B.09 read-only source evidence collection. No transactions, keys, or spending.
set -euo pipefail
command -v cast >/dev/null || { echo "cast required" >&2; exit 2; }
command -v jq >/dev/null || { echo "jq required" >&2; exit 2; }
BASE_RPC="${BASE_RPC:-https://sepolia.base.org}"
LASNA_RPC="${LASNA_RPC:-https://lasna-rpc.rnk.dev}"
REGISTRY="0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e"
ORIGIN="0x0A15E453E588e3948b1435f83CED8F1D80223F50"
ORG="0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3"
window="${BLOCK_WINDOW:-5000}"
[[ "$window" =~ ^[0-9]+$ ]] && (( window > 0 && window <= 50000 )) || { echo "BLOCK_WINDOW must be 1..50000" >&2; exit 2; }
check_chain(){ local actual; actual="$(cast chain-id --rpc-url "$1")"; [[ "$actual" == "$2" ]] || { echo "Chain mismatch: expected $2, got $actual" >&2; exit 1; }; }
check_chain "$BASE_RPC" 84532
check_chain "$LASNA_RPC" 5318007
echo "=== Read-only chain identity and block evidence ==="
for pair in "Base|$BASE_RPC" "Lasna|$LASNA_RPC"; do
  IFS='|' read -r label rpc <<< "$pair"
  echo "$label latest block:"
  cast rpc eth_getBlockByNumber latest false --rpc-url "$rpc" | jq '{number,hash,parentHash,timestamp}'
  echo "$label finalized block (RPC may not support finalized tag):"
  if ! cast rpc eth_getBlockByNumber finalized false --rpc-url "$rpc" | jq '{number,hash,parentHash,timestamp}'; then
    echo "UNVERIFIED: finalized tag unsupported on $label"
  fi
done
echo "=== Current authoritative Base organization state ==="
cast call "$REGISTRY" 'getOrganization(bytes32)((bytes32,string,address,bool,uint64))' "$ORG" --rpc-url "$BASE_RPC"
cast call "$REGISTRY" 'orgEpoch(bytes32)(uint64)' "$ORG" --rpc-url "$BASE_RPC"
echo "=== Recent source event evidence (not an exhaustive migration replay) ==="
latest_hex="$(cast rpc eth_blockNumber --rpc-url "$BASE_RPC" | tr -d '"')"
latest=$((latest_hex))
start=$((latest > window ? latest - window : 0))
printf 'Base search range: %d..%d (latest, NOT approved cutoffs)\n' "$start" "$latest"
start_hex="$(printf '0x%x' "$start")"
for entry in "Registry|$REGISTRY" "BaseOrigin|$ORIGIN"; do
  IFS='|' read -r label addr <<< "$entry"
  echo "$label logs for organization $ORG:"
  # orgId is indexed topic1 in the relevant lifecycle and origin events.
  cast rpc eth_getLogs "$(jq -nc --arg from "$start_hex" --arg to "$latest_hex" --arg addr "$addr" --arg org "$ORG" '{fromBlock:$from,toBlock:$to,address:$addr,topics:[null,$org]}')" --rpc-url "$BASE_RPC" |
    jq '[.[] | {blockNumber,blockHash,transactionHash,logIndex,address,topics,data}]'
done
echo "READ-ONLY COMPLETE: logs and hashes are observations, not finality proof, migration cutoff approval, or Reactive delivery proof."
