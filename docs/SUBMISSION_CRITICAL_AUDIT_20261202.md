# Pact submission-critical audit — 2026-12-02

Status: **BLOCKED — not submission-ready**. This is an evidence-based inventory, not a claim that the app is implemented or live callback recovered.

## Verified in repository and user output
- User-executed latest full Foundry regression: 286/286, 21 suites, zero failures. No new regression was run for this audit.
- Historical Base Sepolia organization creation receipt: successful transaction `0xf49aa2492c86ab2af2e81c62940495d321dd8702b8e79844ad37fa0957d96833`, block 66084384, registry creation/role/epoch/lifecycle events. This is not Reactive delivery proof.
- `apps/agent/` contains the legacy probe tools and an optional loopback-only financial AI service. `apps/web/` is a read-only frontend with Base contract-accounting reads, selection of an existing organization ID, deterministic affordability comparison and optional local AI request. The browser and service share treasury configuration when served together. It has no write journey, public AI service, or verified browser screenshots. Four approved web artwork files and three reference boards are tracked.
- `apps/agent/tools/execution_state.py` reads older probe addresses (`0x1979b3CEaC973E007a2cf532D28e608a92F59415`, `0x4c4bF60f9B7d3b2b9fAE6fc3c9F73C9EAaFff137`) and explicitly labels values `probe_units_not_USDC` and `financial_settlement_verified=false`. `validate_ai_tools.py` and `validate_structured_ai.py` are read-only validation/inference scripts, not a complete financial-decision API.
- `deployments/networks.json` lists chain IDs, RPCs, Base USDC and callback proxy, but is not proof of replacement deployment.
- Existing Lasna coordinator uses 600,000 callback gas; old pending execution is not recovered. Fresh 5B.09 replacement has local test coverage but has not been deployed or demonstrated live.

## Submission-critical work, in priority order
1. **Match the approved visual references**; verify the responsive read-only dashboard with actual Base treasury/registry reads, network labels, wallet connection and explicit unavailable/error states in a real browser. Do not invent balances or pretend an unverified flow works.
2. **Integrate a real financial assessment path**: deterministic on-chain treasury state first; optional Ollama recommendation with strict response validation; no AI decision may override on-chain solvency or authorization.
3. **Resolve 5B.09 live execution**: verify source authorization and event subscription/replay semantics, finalize a safe migration boundary, then prepare deployment/funding estimates and ask owner for separate explicit approval. Prove fresh governance event -> Reactive callback -> receiver -> treasury -> acknowledgement with receipts before claiming success.
4. **Submission package**: README updated to observed state, public app or reproducible local setup, deployment addresses and explorer evidence, demo video and precise limitations, official deadline and submission cutoff confirmation.

## Immediate gates
- No blockchain writes, wallet signing, funding, or deployment without separate owner approval.
- No synthetic fixtures or local SYSTEM simulations presented as live chain proof.
- Incomplete financial frontend and outdated AI probe addresses are critical blockers.
- Approved artwork and reference boards are present; browser screenshots and design comparison remain open.
- Official competition submission cutoff remains unverified. Preserve time for video and submission rather than treating Dec 5 as an exact known time.
