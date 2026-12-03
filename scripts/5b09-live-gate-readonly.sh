#!/usr/bin/env bash
# One-shot Pact 5B.09 observation. No signing, approval, funding or broadcast.
set -euo pipefail
command -v cast >/dev/null || { echo 'Foundry cast required' >&2; exit 2; }
BASE_RPC="${BASE_RPC:-https://base-sepolia-rpc.publicnode.com}"
LASNA_RPC="${LASNA_RPC:-https://lasna-rpc.rnk.dev}"
ORG=0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3
ADMIN=0x3c771501BD95e96e8d68d2C2df66F828A120B52e
VERIFIER=0xbf6301D7bca9F23A63A2d1Ed513d5120Dbb2288E
REGISTRY=0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e
ORIGIN=0x0A15E453E588e3948b1435f83CED8F1D80223F50
USDC=0x036CbD53842c5426634e7929541eC2318f3dCF7e
check_chain() { local got; got="$(cast chain-id --rpc-url "$1")"; [[ "$got" == "$2" ]] || { echo "Wrong chain: expected $2 got $got" >&2; exit 1; }; }
check_chain "$BASE_RPC" 84532
check_chain "$LASNA_RPC" 5318007
printf 'Base finality observation (not approved cutoff):\n'
cast rpc eth_getBlockByNumber finalized false --rpc-url "$BASE_RPC"
printf 'Lasna finality observation (not approved cutoff):\n'
cast rpc eth_getBlockByNumber finalized false --rpc-url "$LASNA_RPC"
for entry in 'Ethereum Sepolia|ETHEREUM_RPC|11155111' 'Unichain Sepolia|UNICHAIN_RPC|1301'; do
  IFS='|' read -r label variable chain <<< "$entry"
  rpc="${!variable:-}"
  if [[ -z "$rpc" ]]; then echo "UNVERIFIED $label: set $variable"; continue; fi
  check_chain "$rpc" "$chain"
  printf '%s finality observation (not approved cutoff):\n' "$label"
  cast rpc eth_getBlockByNumber finalized false --rpc-url "$rpc"
done
printf 'Base and Lasna gas price (wei):\n'
cast gas-price --rpc-url "$BASE_RPC"
cast gas-price --rpc-url "$LASNA_RPC"
printf 'Admin Base ETH, Lasna REACT, Base USDC raw balance and allowance to old treasury (observation):\n'
cast balance "$ADMIN" --rpc-url "$BASE_RPC" --ether
cast balance "$ADMIN" --rpc-url "$LASNA_RPC" --ether
cast call "$USDC" 'balanceOf(address)(uint256)' "$ADMIN" --rpc-url "$BASE_RPC"
printf 'Admin and verifier Base nonce; verifier code, balance:\n'
cast nonce "$ADMIN" --rpc-url "$BASE_RPC"
cast nonce "$VERIFIER" --rpc-url "$BASE_RPC"
cast code "$VERIFIER" --rpc-url "$BASE_RPC"
cast balance "$VERIFIER" --rpc-url "$BASE_RPC" --ether
printf 'Organization, epoch, Base origin authority:\n'
cast call "$REGISTRY" 'getOrganization(bytes32)((bytes32,string,address,bool,uint64))' "$ORG" --rpc-url "$BASE_RPC"
cast call "$REGISTRY" 'orgEpoch(bytes32)(uint64)' "$ORG" --rpc-url "$BASE_RPC"
cast call "$REGISTRY" 'isAuthorizedOrigin(bytes32,uint256,address)(bool)' "$ORG" 84532 "$ORIGIN" --rpc-url "$BASE_RPC"
for entry in "admin|$ADMIN|1" "executor|$ADMIN|3" "verifier|$VERIFIER|4"; do
  IFS='|' read -r label account role <<< "$entry"
  printf '%s role: ' "$label"
  cast call "$REGISTRY" 'checkRole(bytes32,address,uint8)(bool)' "$ORG" "$account" "$role" --rpc-url "$BASE_RPC"
done
printf 'Verifier role grant estimate from admin (gas, no transaction):\n'
cast estimate "$REGISTRY" 'grantRole(bytes32,address,uint8)' "$ORG" "$VERIFIER" 4 --from "$ADMIN" --rpc-url "$BASE_RPC"
if [[ -n "${PACT_BENEFICIARY_ADDRESS:-}" ]]; then
  printf 'Beneficiary USDC raw balance before test payment:\n'
  cast call "$USDC" 'balanceOf(address)(uint256)' "$PACT_BENEFICIARY_ADDRESS" --rpc-url "$BASE_RPC"
else
  echo 'UNVERIFIED beneficiary: set PACT_BENEFICIARY_ADDRESS after owner chooses recipient'
fi
echo 'OBSERVATION ONLY: no signer control, cutoff freeze, subscription delivery, deployment or USDC settlement proved.'
