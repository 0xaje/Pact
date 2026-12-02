# Pact read-only treasury workspace

This is the first implemented browser workspace for Pact, **not** a completed submission or proof of live Reactive execution.

## Run locally (no npm or paid API keys)

From the repository root:

```bash
cd apps/web
python3 -m http.server 4173 --bind 127.0.0.1
```

Open `http://127.0.0.1:4173` in your browser. Requires internet access to load ethers from jsDelivr and to query the public Base Sepolia RPC. If the browser blocks RPC CORS or the RPC rate-limits, the interface displays an error and no fabricated financial figures.

## Implemented

- Responsive Pact financial dashboard using documented ivory / burnt-orange / ink palette.
- Live, pinned-block Base Sepolia registry reads: organization name, active state and epoch.
- Live, pinned-block PactTreasury `getOrgAccounting` reads: balance, reserved, available, paid.
- Contract bytecode and treasury registry/USDC-link checks; available = balance - reserved invariant; block hash re-check.
- Explicit fail-closed errors and no cached balances if verification fails.
- Read-only proposed-commitment affordability comparison against actual contract accounting (not AI, not governance approval).
- Optional injected-wallet connection; no transaction methods, no signing, no spending.
- Explorer links to source contracts and verified organization creation receipt.

## Not yet implemented or verified

- Real financial AI agent and safe judge-accessible provider.
- Commitment creation, governance voting, funding or settlement transaction UI.
- Reactive callback delivery and new 5B.09 replacement deployment.
- Independent ERC20 token balance reconciliation or on-chain end-to-end user flow.
- Browser execution, RPC CORS and mobile screenshots have **not yet been verified**.
- Approved visual design reference images have not been recovered; this is a requirements-aligned initial implementation, not claimed pixel-perfect.

## Security

Only public on-chain reads. Never enter a private key or seed phrase. All contract addresses are testnet. No synthetic data is substituted for unavailable chain state.
