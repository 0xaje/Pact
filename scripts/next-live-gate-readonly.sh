#!/usr/bin/env bash
# Read-only snapshot for the next Pact browser journey. Never signs or broadcasts.
set -euo pipefail
command -v cast >/dev/null || { echo 'Foundry cast is required' >&2; exit 1; }
BASE_RPC=${BASE_RPC:-https://base-sepolia-rpc.publicnode.com}
LASNA_RPC=${LASNA_RPC:-https://lasna-rpc.rnk.dev}
ORG=${PACT_ORG_ID:-0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3}
ADMIN=0x3c771501BD95e96e8d68d2C2df66F828A120B52e
VERIFIER=0xbf6301D7bca9F23A63A2d1Ed513d5120Dbb2288E
REGISTRY=0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e
ORIGIN=0x0A15E453E588e3948b1435f83CED8F1D80223F50
TREASURY=0x9ba8349dd1Ac3752dB41f6DA291d494F155c7B29
RECEIVER=0xBbFc2926886C1563bd9CAF5C8Ac5CBa89E4fc64D
COORD=0x4793B123b4103980387224FaDC895e1f9eCFEe34
USDC=0x036CbD53842c5426634e7929541eC2318f3dCF7e

test "$(cast chain-id --rpc-url "$BASE_RPC")" = 84532
test "$(cast chain-id --rpc-url "$LASNA_RPC")" = 5318007
echo 'Base latest/finalized:'
cast block-number --rpc-url "$BASE_RPC"
cast rpc eth_getBlockByNumber finalized false --rpc-url "$BASE_RPC" | python3 -c 'import json,sys; b=json.load(sys.stdin); print(b["number"],b["hash"])'
echo 'Lasna latest/finalized:'
cast block-number --rpc-url "$LASNA_RPC"
cast rpc eth_getBlockByNumber finalized false --rpc-url "$LASNA_RPC" | python3 -c 'import json,sys; b=json.load(sys.stdin); print(b["number"],b["hash"])'
for address in "$REGISTRY" "$ORIGIN" "$TREASURY" "$RECEIVER"; do
  test "$(cast code "$address" --rpc-url "$BASE_RPC")" != 0x || { echo "Missing Base code: $address" >&2; exit 1; }
done
test "$(cast code "$COORD" --rpc-url "$LASNA_RPC")" != 0x
echo 'Base/Lasna gas price (wei):'
cast gas-price --rpc-url "$BASE_RPC"
cast gas-price --rpc-url "$LASNA_RPC"
echo 'Base admin pending nonce, ETH, USDC and treasury allowance:'
cast rpc eth_getTransactionCount "$ADMIN" pending --rpc-url "$BASE_RPC"
cast balance "$ADMIN" --ether --rpc-url "$BASE_RPC"
cast call "$USDC" 'balanceOf(address)(uint256)' "$ADMIN" --rpc-url "$BASE_RPC"
cast call "$USDC" 'allowance(address,address)(uint256)' "$ADMIN" "$TREASURY" --rpc-url "$BASE_RPC"
echo 'Verifier Base ETH, USDC and role:'
cast balance "$VERIFIER" --ether --rpc-url "$BASE_RPC"
cast call "$USDC" 'balanceOf(address)(uint256)' "$VERIFIER" --rpc-url "$BASE_RPC"
cast call "$REGISTRY" 'checkRole(bytes32,address,uint8)(bool)' "$ORG" "$VERIFIER" 4 --rpc-url "$BASE_RPC"
echo 'Organization, treasury accounting and token custody:'
cast call "$REGISTRY" 'getOrganization(bytes32)((bytes32,string,address,bool,uint64))' "$ORG" --rpc-url "$BASE_RPC"
cast call "$REGISTRY" 'orgEpoch(bytes32)(uint64)' "$ORG" --rpc-url "$BASE_RPC"
cast call "$TREASURY" 'getOrgAccounting(bytes32)(uint256,uint256,uint256,uint256,uint256)' "$ORG" --rpc-url "$BASE_RPC"
cast call "$USDC" 'balanceOf(address)(uint256)' "$TREASURY" --rpc-url "$BASE_RPC"
echo 'Callback funding, coordinator debt and destination:'
cast balance "$RECEIVER" --ether --rpc-url "$BASE_RPC"
cast balance "$COORD" --ether --rpc-url "$LASNA_RPC"
cast call "$COORD" 'outstandingDebt()(uint256)' --rpc-url "$LASNA_RPC"
cast call "$COORD" 'destination()(address)' --rpc-url "$LASNA_RPC"
echo 'Admin executor role and 1 USDC source-only gas estimates (no broadcast):'
cast call "$REGISTRY" 'checkRole(bytes32,address,uint8)(bool)' "$ORG" "$ADMIN" 3 --rpc-url "$BASE_RPC"
cast estimate "$USDC" 'approve(address,uint256)' "$TREASURY" 1000000 --from "$ADMIN" --rpc-url "$BASE_RPC"
PROPOSAL=$(cast keccak 'PACT-NEXT-GATE-READONLY-ESTIMATE-DO-NOT-REUSE')
cast estimate "$ORIGIN" 'approveCommitment(bytes32,address,uint64,bytes32,address,uint256)' \
  "$ORG" "$ADMIN" 1 "$PROPOSAL" "$VERIFIER" 1000000 --from "$ADMIN" --rpc-url "$BASE_RPC"
echo 'Deposit cannot be gas-estimated until a new allowance exists; milestone cannot be estimated until a new funded commitment exists.'
echo 'READ-ONLY COMPLETE. No fee budget, remote deployment, signer control or new transaction approved.'
