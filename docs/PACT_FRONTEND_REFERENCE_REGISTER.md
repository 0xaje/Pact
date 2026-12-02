# Pact — Recovered Frontend Design Reference Register

Date: 2026-12-01
Status: Original approved web artwork is tracked under `apps/web/assets/`. The three original reference boards remain in the approved asset archive and are not tracked in GitHub; browser comparison remains open.
Milestone: M4 preparation only. M2 remains open.

## Recovered image references

1. **Pact UI Mockup Suite.png** — six-panel reference showing landing page, treasury dashboard, AI commitment workspace, commitment detail, Reactive activity, and AI & Agent settings.
2. **Pact Fintech Dashboard UI Collage.png** — expanded desktop landing design, mobile landing design, dashboard, AI workspace, governance, commitment detail, Reactive activity, settings, and mobile treasury layout.

These references were visually inspected from conversation file search on 2026-12-01. The four web artwork files were installed from the approved asset archive on 2026-12-02. The reference boards remain available in that archive but are not in this repository. The reference images contain illustrative balances and events, not blockchain evidence.

## Verified design constraints

- Background ivory #F5F2EC; burnt orange #C44724; ink #20201E; clay #E7D8CA.
- Instrument Serif headings, Inter interface, IBM Plex Mono financial/technical text.
- Dark sidebar, warm financial cards, readable financial lifecycle status.
- Traditional wallet connection; public read-only access without wallet.
- Never render fake financial balances, AI responses, or transaction records.
- Mobile layouts must be independently checked.

## Implementation gate

AGENTS.md and PACT_MASTER_PLAN.md require milestone-by-milestone approval. Frontend implementation belongs to M4. M2 financial callback integration remains open. Do not advance M4 implementation solely because design references were found.

## Next actions

1. Render and compare the implementation against the original reference boards from the approved archive at desktop and mobile widths.
2. Complete and approve the current M2 gate, then M3 as applicable.
3. Implement the approved frontend in apps/web with real chain reads and authorized wallet writes.
4. Verify desktop/mobile UI against the references, with no simulated product data.
