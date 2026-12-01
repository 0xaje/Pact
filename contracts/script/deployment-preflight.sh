#!/usr/bin/env bash
# Pact testnet deployment preflight. Read-only: never signs or broadcasts transactions.
set -euo pipefail
cd "$(dirname "$0")/../.."
command -v cast >/dev/null || { echo "ERROR: cast not installed"; exit 1; }
command -v forge >/dev/null || { echo "ERROR: forge not installed"; exit 1; }
BASE_RPC="${BASE_SEPOLIA_RPC_URL:-https://sepolia.base.org}"
REACTIVE_RPC="${REACTIVE_RPC_URL:-https://lasna-rpc.rnk.dev}"
DEPLOYER="${PACT_DEPLOYER_ADDRESS:-0x3c771501BD95e96e8d68d2C2df66F828A120B52e}"
case "$DEPLOYER" in 0x????????????????????????????????????????) ;; *) echo "ERROR: invalid deployer address"; exit 1;; esac
check_chain() {
  local label="$1" rpc="$2" expected="$3" actual
  actual="$(cast chain-id --rpc-url "$rpc")"
  [ "$actual" = "$expected" ] || { echo "ERROR: $label chain ID $actual, expected $expected"; exit 1; }
  echo "PASS $label chain=$actual"
}
check_chain "Base Sepolia" "$BASE_RPC" 84532
check_chain "Reactive Lasna" "$REACTIVE_RPC" 5318007
echo "Deployer: $DEPLOYER"
echo "Base Sepolia ETH: $(cast balance "$DEPLOYER" --rpc-url "$BASE_RPC" --ether)"
echo "Reactive Lasna REACT: $(cast balance "$DEPLOYER" --rpc-url "$REACTIVE_RPC" --ether)"
echo "Base Sepolia USDC bytecode length: $(cast code 0x036CbD53842c5426634e7929541eC2318f3dCF7e --rpc-url "$BASE_RPC" | wc -c)"
echo "Reactive system bytecode length: $(cast code 0x8888888888888888888888888888888888888888 --rpc-url "$REACTIVE_RPC" | wc -c)"
echo "Compiling Pact contracts..."
(cd contracts && forge build)
echo "PREFLIGHT COMPLETE. No transactions broadcast."
