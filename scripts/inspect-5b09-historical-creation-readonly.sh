#!/usr/bin/env bash
# Read-only historical organization creation search. No keys or transactions.
set -euo pipefail
command -v cast >/dev/null || { echo "cast required" >&2; exit 2; }
command -v jq >/dev/null || { echo "jq required" >&2; exit 2; }
BASE_RPC="${BASE_RPC:-https://sepolia.base.org}"
REGISTRY="0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e"
ORG="0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3"
[[ "$(cast chain-id --rpc-url "$BASE_RPC")" == "84532" ]] || { echo "Wrong chain" >&2; exit 1; }
# getOrganization.createdAt is authoritative creation time; locate its block via timestamp bisection.
created_at="$(cast call "$REGISTRY" 'getOrganization(bytes32)((bytes32,string,address,bool,uint64))' "$ORG" --rpc-url "$BASE_RPC" | sed -n 's/.*true, \([0-9][0-9]*\) \[.*/\1/p')"
[[ "$created_at" =~ ^[0-9]+$ ]] || { echo "Could not parse organization createdAt; stopping" >&2; exit 1; }
latest_hex="$(cast rpc eth_blockNumber --rpc-url "$BASE_RPC" | tr -d '"')"
hi=$((latest_hex)); lo="${HISTORY_FLOOR:-52500000}"
[[ "$lo" =~ ^[0-9]+$ ]] && (( lo >= 0 && lo <= hi )) || { echo "Invalid HISTORY_FLOOR" >&2; exit 2; }
echo "Configured historical floor: $lo (RPC-reported; not verified as a universal archive boundary)"
floor_block="$(cast rpc eth_getBlockByNumber "$(printf '0x%x' "$lo")" false --rpc-url "$BASE_RPC")" || { echo "RPC cannot read configured HISTORY_FLOOR=$lo; set a newer available block" >&2; exit 1; }
floor_stamp_hex="$(jq -er '.timestamp' <<< "$floor_block")"
floor_stamp=$((floor_stamp_hex))
if (( created_at < floor_stamp )); then
  echo "UNAVAILABLE: organization creation timestamp predates RPC historical floor $lo; use an archive RPC or verified explorer receipt" >&2
  exit 3
fi
echo "Org creation timestamp: $created_at; binary-searching Base blocks 0..$hi"
while (( lo < hi )); do
  mid=$(( (lo + hi) / 2 ))
  block="$(cast rpc eth_getBlockByNumber "$(printf '0x%x' "$mid")" false --rpc-url "$BASE_RPC")"
  stamp_hex="$(jq -er '.timestamp' <<< "$block")"
  stamp=$((stamp_hex))
  if (( stamp < created_at )); then lo=$((mid+1)); else hi=$mid; fi
done
echo "First block with timestamp >= createdAt: $lo"
from=$((lo > 200 ? lo - 200 : 0)); (( from < ${HISTORY_FLOOR:-52500000} )) && from="${HISTORY_FLOOR:-52500000}"
to=$((lo + 200))
echo "Scanning registry logs for org $ORG in $from..$to"
topic="$(cast keccak 'OrganizationCreated(bytes32,address,string,uint256)')"
# Scan all registry logs indexed by orgId (topic1), not just one event signature.
count=0
for (( n=from; n<=to; n+=100 )); do
  end=$((n+99)); ((end>to)) && end=$to
  filter="$(jq -nc --arg from "$(printf '0x%x' "$n")" --arg to "$(printf '0x%x' "$end")" --arg addr "$REGISTRY" --arg org "$ORG" '{fromBlock:$from,toBlock:$to,address:$addr,topics:[null,$org]}')"
  logs="$(cast rpc eth_getLogs "$filter" --rpc-url "$BASE_RPC")" || { echo "RPC error scanning $n..$end" >&2; exit 1; }
  rows="$(jq 'length' <<< "$logs")"
  count=$((count+rows))
  jq -c '.[] | {blockNumber,blockHash,transactionHash,logIndex,topics,data}' <<< "$logs"
done
echo "Found $count registry logs near creation. These are observations, not Reactive delivery or migration-cutoff approval."
