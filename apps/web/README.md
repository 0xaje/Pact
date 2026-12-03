# Pact treasury workspace

This browser workspace reads the replacement treasury and offers connected-wallet Base Sepolia actions. One manually initiated Reactive settlement is independently recorded in `docs/5B09_LIVE_USDC_SETTLEMENT_20261203.md`. Browser write journeys are not yet independently verified.

## Run locally (no npm or paid API keys)

From the repository root:

```bash
cd apps/web
python3 -m http.server 4173 --bind 127.0.0.1
```

Open `http://127.0.0.1:4173` in your browser. Requires internet access to load ethers from jsDelivr and to query the public Base Sepolia RPC. If the browser blocks RPC CORS or the RPC rate-limits, the interface displays an error and no fabricated financial figures.

For the optional local AI assessment, run `python3 apps/agent/financial_service.py` from the repository root instead. Install Foundry `cast` and run Ollama locally with `qwen3.5:4b-q4_K_M`. This serves the same frontend, `/api/config`, and `/api/assess` at `http://127.0.0.1:4173`, bound to loopback. Configure `PACT_BASE_RPC`, `PACT_REGISTRY_ADDRESS`, `PACT_TREASURY_ADDRESS`, `PACT_OLLAMA_URL`, and `PACT_OLLAMA_MODEL` as needed. The browser checks the same-origin configuration before reading the configured treasury. The static build now defaults to the verified replacement treasury. AI errors fail closed; AI never signs a transaction.

## Implemented

- Responsive Pact financial dashboard using documented ivory / burnt-orange / ink palette.
- Live, pinned-block Base Sepolia registry reads: organization name, active state and epoch.
- Selection of an existing organization ID; invalid or inactive IDs fail closed. Connected wallets can create isolated organizations, and their admins can publish Base origin configuration and grant executor/verifier roles in separate transactions.
- Live, pinned-block PactTreasury `getOrgAccounting` reads: balance, reserved, available, paid.
- Contract bytecode and treasury registry/USDC-link checks; available = balance - reserved invariant; block hash re-check.
- Explicit fail-closed errors and no cached balances if verification fails.
- Read-only proposed-commitment affordability comparison against actual contract accounting (not AI, not governance approval).
- Injected-wallet connection and Base Sepolia role/authority checks for separate USDC allowance, treasury deposit, governance approval, commitment lookup and milestone authorization actions. The wallet asks for each transaction confirmation; the browser does not hold keys.
- Explorer links to source contracts and verified organization creation receipt.

## Not yet implemented or verified

- Public judge-accessible AI provider and the planned primary qwen3.5 model. One real loopback-only Base-plus-Ollama unaffordable-case assessment using `qwen2.5:1.5b` is recorded in `docs/AI_LOCAL_ASSESSMENT_20261203.md`.
- Governance voting UI, independent public write-flow browser verification, and a repeatable settlement status view that correlates both Reactive lineages. A source transaction receipt does not prove callback settlement.
- Repeatable public Reactive callback journeys; one replacement approval and milestone payment are verified onchain in `docs/5B09_LIVE_USDC_SETTLEMENT_20261203.md`.
- On-chain end-to-end flow initiated by an independent user through the product UI. A manually executed live 1 testnet USDC flow is evidenced; the optional local AI endpoint independently checks USDC custody at its pinned block, while the browser-only dashboard does not.
- The dashboard and commitment read journey have been checked in a browser; browser-initiated write transactions and mobile screenshots have **not yet been verified**. RPC access should be checked again from each judge environment.
- The approved visual reference boards are tracked under `design/references/`, but a browser comparison against desktop/mobile renders is still open; this implementation is not claimed pixel-perfect.

## Security

Never enter a private key or seed phrase. All configured contract addresses are testnet. Wallet writes require Base Sepolia, an active organization, correct registry/token/origin links, and appropriate on-chain roles. USDC approval, deposit, governance approval and milestone authorization are separate confirmations. No synthetic data is substituted for unavailable chain state. Users must independently inspect wallet transaction details and callback outcomes.

## Navigation and wallet update (2026-12-02)

- Hash-routed, separate application views: landing, treasury, workshop, commitment details, Reactive activities and AI settings. The last two functional workspaces still have explicit unimplemented states.
- Wallet header shows `Connected` with a menu containing account, network, Switch to Base Sepolia (when necessary), and Disconnect. Disconnect clears only Pact's local session; revoke dapp permission separately in the wallet extension.
- Wallet switching requests chain ID `0x14a34` (84532) and asks the wallet to add Base Sepolia if missing; user approval required.
- Responsive containment fixes applied; real browser tests at 360/390/768/1024/1440 remain open.
- The current landing is an initial implementation. The tracked approved reference boards still need a rendered desktop/mobile comparison and corrections.
- Wallet write actions and organization setup have been added, but still require a real browser test with independent accounts and a funded Reactive coordinator. One separate live replacement execution is evidenced in the repository.
