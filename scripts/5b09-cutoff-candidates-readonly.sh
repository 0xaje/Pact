#!/usr/bin/env bash
# Pact replacement cutoff candidates: independent finalized-block agreement.
# No keys, signing, governance calls or transactions. Do not use output blindly.
set -euo pipefail
command -v cast >/dev/null
command -v jq >/dev/null
COORD=0x4793B123b4103980387224FaDC895e1f9eCFEe34
ADMIN=0x3c771501BD95e96e8d68d2C2df66F828A120B52e
LASNA_RPC="${LASNA_RPC:-https://lasna-rpc.rnk.dev}"
check_finalized() {
  local label="$1" chain="$2" primary="$3" secondary="$4" block height hash agreement tip minimum
  [[ "$(cast chain-id --rpc-url "$primary")" == "$chain" ]] || { echo "Wrong primary chain: $label" >&2; return 1; }
  [[ "$(cast chain-id --rpc-url "$secondary")" == "$chain" ]] || { echo "Wrong secondary chain: $label" >&2; return 1; }
  block="$(cast rpc eth_getBlockByNumber finalized false --rpc-url "$primary")" || return 1
  height="$(jq -er '.number' <<< "$block")" || return 1
  hash="$(jq -er '.hash' <<< "$block")" || return 1
  agreement="$(cast rpc eth_getBlockByNumber "$height" false --rpc-url "$secondary" | jq -er '.hash')" || return 1
  [[ "${hash,,}" == "${agreement,,}" ]] || { echo "Hash disagreement: $label $height" >&2; return 1; }
  tip="$(cast block-number --rpc-url "$primary")" || return 1
  minimum="$(( $(cast to-dec "$height") + 1 ))"
  printf '%s finalized=%s latest=%s hash=%s candidateMinimum=%s (NOT LOCKED)\n' "$label" "$(cast to-dec "$height")" "$tip" "$hash" "$minimum" >&2
  printf '%s\n' "$minimum"
}
base_min="$(check_finalized Base 84532 https://base-sepolia-rpc.publicnode.com https://base-sepolia.gateway.tenderly.co)"
eth_min="$(check_finalized Ethereum 11155111 https://ethereum-sepolia-rpc.publicnode.com https://sepolia.gateway.tenderly.co)"
uni_min="$(check_finalized Unichain 1301 https://sepolia.unichain.org https://unichain-sepolia-rpc.publicnode.com)"
[[ "$(cast chain-id --rpc-url "$LASNA_RPC")" == 5318007 ]]
[[ "$(cast call "$COORD" 'migrationCutoffsLocked()(bool)' --rpc-url "$LASNA_RPC")" == false ]]
[[ "$(cast call "$COORD" 'outstandingDebt()(uint256)' --rpc-url "$LASNA_RPC" | cut -d' ' -f1)" == 0 ]]
echo "Candidate lockMigrationCutoffs($base_min,$eth_min,$uni_min); verify no intervening governance approval before signing."
echo 'No-broadcast lock transaction gas estimate:'
cast estimate "$COORD" 'lockMigrationCutoffs(uint256,uint256,uint256)' "$base_min" "$eth_min" "$uni_min" --from "$ADMIN" --rpc-url "$LASNA_RPC"
echo 'READ-ONLY COMPLETE: values are proposed, not approved or locked.'
