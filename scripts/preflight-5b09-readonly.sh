#!/usr/bin/env bash
# Pact 5B.09: read-only existing-deployment baseline. No keys, transactions, or funding.
set -euo pipefail
command -v cast >/dev/null || { echo "Foundry cast is required" >&2; exit 2; }
BASE_RPC="${BASE_RPC:-https://sepolia.base.org}"
LASNA_RPC="${LASNA_RPC:-https://lasna-rpc.rnk.dev}"
COORD="0x416f8658554465c7e043be0a2a477e1b4bed1adf"
TREASURY="0x416f8658554465c7E043bE0A2A477E1b4bed1adF"
ORIGIN="0x0A15E453E588e3948b1435f83CED8F1D80223F50"
RECEIVER="0xfCC1FEd127F37397483505bc3eF72d8cc7F87E41"
PROXY="0x476F44b11F5C942c58f4c8E3d0300E5710743585"
REGISTRY="0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e"
USDC="0x036CbD53842c5426634e7929541eC2318f3dCF7e"
EXEC="0x5f714f314a9254b0795b7e3f232dff8919b885edfaf32c8e206fa12cf365beca"
ORG="0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3"
COMMITMENT="0x1ac63b01c2bb86c31e4c0d2cef984ac271b2705cf7b9fd9907a5d0ce9f20a029"
die(){ echo "FAIL: $*" >&2; exit 1; }
check_eq(){ local actual="$1" expected="$2" name="$3"; actual="${actual%% *}"; [[ "${actual,,}" == "${expected,,}" ]] || die "$name: expected $expected, got $actual"; echo "PASS $name: $actual"; }
call(){ local rpc="$1" addr="$2" sig="$3"; shift 3; cast call "$addr" "$sig" "$@" --rpc-url "$rpc"; }
echo "=== Source-chain block observations (NOT migration cutoff approval) ==="
echo "INFO: RPC tip heights are not finalized migration boundaries."
echo "INFO: Record block hashes, finality evidence, event ordering, and an authorized migration freeze before selecting any cutoff."
echo "INFO: A cutoff must exclude ALL pre-migration governance logs while retaining the first authorized new governance event."
echo "INFO: Never copy these observed heights directly into lockMigrationCutoffs without independent verification."
for entry in "Base_Sepolia|$BASE_RPC|84532" "Lasna|$LASNA_RPC|5318007"; do
  IFS='|' read -r label rpc expected <<< "$entry"
  observed_id="$(cast chain-id --rpc-url "$rpc")" || die "$label RPC chain-id unavailable"
  [[ "$observed_id" == "$expected" ]] || die "$label chain-id mismatch"
  tip="$(cast block-number --rpc-url "$rpc")" || die "$label block-number unavailable"
  echo "OBSERVED $label chain=$observed_id tip=$tip (not a cutoff)"
done
for entry in "Ethereum_Sepolia|ETHEREUM_RPC|11155111" "Unichain_Sepolia|UNICHAIN_RPC|1301"; do
  IFS='|' read -r label envvar expected <<< "$entry"
  rpc="${!envvar:-}"
  if [[ -z "$rpc" ]]; then
    echo "UNVERIFIED $label: set $envvar to read chain identity and current tip"
    continue
  fi
  observed_id="$(cast chain-id --rpc-url "$rpc")" || die "$label RPC chain-id unavailable"
  [[ "$observed_id" == "$expected" ]] || die "$label chain-id mismatch: expected $expected, got $observed_id"
  tip="$(cast block-number --rpc-url "$rpc")" || die "$label block-number unavailable"
  echo "OBSERVED $label chain=$observed_id tip=$tip (not a cutoff)"
done
echo "=== Chain identity ==="
check_eq "$(cast chain-id --rpc-url "$BASE_RPC")" "84532" "Base Sepolia"
check_eq "$(cast chain-id --rpc-url "$LASNA_RPC")" "5318007" "Lasna"
echo "=== Existing contract bytecode ==="
for addr in "$TREASURY" "$ORIGIN" "$RECEIVER" "$PROXY" "$REGISTRY" "$USDC"; do
  code="$(cast code "$addr" --rpc-url "$BASE_RPC")"
  [[ "$code" != "0x" && -n "$code" ]] || die "Missing Base bytecode at $addr"
  echo "PASS Base bytecode: $addr"
done
code="$(cast code "$COORD" --rpc-url "$LASNA_RPC")"
[[ "$code" != "0x" && -n "$code" ]] || die "Missing Lasna coordinator bytecode"
echo "PASS Lasna coordinator bytecode"
echo "=== Immutable / one-time links ==="
check_eq "$(call "$LASNA_RPC" "$COORD" 'destination()(address)')" "$RECEIVER" "coordinator destination"
check_eq "$(call "$LASNA_RPC" "$COORD" 'baseOrigin()(address)')" "$ORIGIN" "coordinator origin"
check_eq "$(call "$BASE_RPC" "$RECEIVER" 'authorizedReactive()(address)')" "$COORD" "receiver authorizedReactive"
check_eq "$(call "$BASE_RPC" "$TREASURY" 'reactiveGateway()(address)')" "$RECEIVER" "treasury reactiveGateway"
echo "=== Registry and receiver compatibility (read-only) ==="
check_eq "$(call "$BASE_RPC" "$TREASURY" 'registry()(address)')" "$REGISTRY" "treasury registry"
check_eq "$(call "$BASE_RPC" "$RECEIVER" 'registry()(address)')" "$REGISTRY" "receiver registry"
check_eq "$(call "$BASE_RPC" "$RECEIVER" 'serviceProvider()(address)')" "$PROXY" "receiver callback proxy"
check_eq "$(call "$BASE_RPC" "$RECEIVER" 'treasury()(address)')" "$TREASURY" "receiver treasury"
call "$BASE_RPC" "$REGISTRY" 'getOrganization(bytes32)((bytes32,string,address,bool,uint64))' "$ORG"
call "$BASE_RPC" "$REGISTRY" 'orgEpoch(bytes32)(uint64)' "$ORG"
call "$BASE_RPC" "$REGISTRY" 'originGeneration(bytes32,uint256)(uint64)' "$ORG" 84532
call "$BASE_RPC" "$REGISTRY" 'isAuthorizedOrigin(bytes32,uint256,address)(bool)' "$ORG" 84532 "$ORIGIN"
echo "NOTE: these reads do not prove the proposed new coordinator can replay historical scope events."
echo "=== Existing Base origin sync capability (eth_call only) ==="
check_eq "$(call "$BASE_RPC" "$ORIGIN" 'registry()(address)')" "$REGISTRY" "Base origin registry"
echo "INFO: syncExistingOrg is permissionless in the reviewed source; eth_call tests current execution but emits no persistent event."
sync_result="$(call "$BASE_RPC" "$ORIGIN" 'syncExistingOrg(bytes32)' "$ORG")" || die "syncExistingOrg eth_call reverted"
echo "PASS syncExistingOrg eth_call (no transaction): $sync_result"
echo "NOTE: eth_call cannot synchronize a new coordinator. A live emitted event would require a separately approved transaction."
echo "=== Original pending execution ==="
check_eq "$(call "$LASNA_RPC" "$COORD" 'governanceGasLimit()(uint64)')" "600000" "deployed default gas"
check_eq "$(call "$LASNA_RPC" "$COORD" 'lineageCompleted(bytes32)(bool)' "$EXEC")" "false" "original lineage"
check_eq "$(call "$LASNA_RPC" "$COORD" 'outstandingDebt()(uint256)')" "0" "coordinator debt"
echo "=== Original treasury commitment (raw read) ==="
call "$BASE_RPC" "$TREASURY" 'getCommitment(bytes32,bytes32)(address,uint256,uint256,uint256,uint256,uint8,bool)' "$ORG" "$COMMITMENT"
echo "=== Original dispatch (raw read) ==="
call "$LASNA_RPC" "$COORD" 'getDispatch(bytes32)((bytes32,bytes32,bytes32,bytes,bytes32,uint8,uint64,uint256,uint8))' "$EXEC"
echo "PASS: read-only baseline complete. This is NOT replacement deployment verification."
