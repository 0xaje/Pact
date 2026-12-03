# Next live gate: independent browser journey and remote origins

Date: 2026-12-03. Status: read-only preparation; no additional transaction authorized or sent by this gate.

## Confirmed baseline

- The replacement Base → Lasna → Base approval and verifier settlement paid 1 testnet USDC; see `5B09_LIVE_USDC_SETTLEMENT_20261203.md` for all eight receipts.
- The browser dashboard and commitment lookup passed read checks. None of the new product wallet write forms has a verified receipt.
- The treasury contract accepts approvals above available funds as `APPROVED_UNFUNDED` and queues them. The browser had incorrectly blocked those approvals; its form now asks for explicit confirmation and explains that approval itself reserves and pays nothing.
- The Ethereum and Unichain deployment records in `evidence/m0/` are for `PactOriginProbe`, **not** the financial `PactGovernanceOrigin`. Do not use their addresses as financial origins or claim a remote financial flow from those records.

## Gate A: independent browser write

1. In the owner's Ubuntu browser, load the current app and connect the intended Base Sepolia wallet. Verify chain ID, account, registry, treasury, USDC, origin, organization epoch, and roles before any wallet confirmation.
2. Choose a new organization and proposal reference. Inspect current admin and verifier control, USDC supply, allowance, Base ETH, coordinator REACT balance and debt, receiver ETH, fee settings, and active event filters. Confirm the intended deployment has capacity for another loop; the earlier balance observations are stale.
3. Prepare a transaction-by-transaction maximum gas and token budget, including failed-callback exposure and a stop condition. Separate approval is required for new deployment, funding, and live proposals beyond the completed 1 USDC run.
4. After authorization, execute wallet actions through `apps/web` only. For each source transaction, retain receipt status and user-visible confirmation; wait for Lasna dispatch and Base receiver acknowledgment before proceeding. For settlement, verify the actual USDC `Transfer` and accounting. A source receipt alone is insufficient.
5. Repeat a safe read journey with an independent organization. Check that its funds and roles cannot be substituted for the first organization's.

## Gate B: remote financial origins

1. Verify full `PactGovernanceOrigin` bytecode and constructor configuration on Ethereum Sepolia (11155111) and Unichain Sepolia (1301). Probe contracts do not satisfy this gate. If absent, prepare reproducible deployment scripts and bounded cost estimates first.
2. Verify Base registry remote origin configuration, organization epoch, `authorizeRemoteScope` emission, remote scope initialization/activation and role assignments, and the Lasna coordinator's exact subscribed emitter/topic filters after migration cutoffs.
3. For each chain, send a fresh authorized financial proposal after the scope is active. Prove source event → Lasna dispatch → Base receiver acknowledgment → treasury state and debt resolution. Use a separate proposal reference on each chain.
4. Demonstrate an insufficient-funds approval and subsequent reconsideration with verified accounting; show a funded partial milestone and cancellation only where contract state permits. Verify duplicate protection without repeating an expensive live transaction unnecessarily.

## Stop conditions

Stop new writes if chain identity, canonical source hash, code/constructor links, scope generation, wallet account, token units, fee cap, callback funding, active filters, outstanding debt, or estimated cost differs from the reviewed values. Diagnose missing callbacks before another financial approval. Never ask for or expose keystore passwords, recovery phrases, or private keys.
