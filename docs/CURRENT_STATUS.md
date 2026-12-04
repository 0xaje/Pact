# Pact - Current Project Status

Last updated: 2026-12-03
Current milestone: M2 / 5B.09 controlled replacement (open)
Current checkpoint: one live 5B.09 Base governance approval → Lasna dispatch → Base receiver reservation → verifier milestone → actual 1 testnet USDC payment is evidenced; all eight Base/Lasna loop receipts are linked. Frontend wallet write actions are implemented but have not passed an independent browser write journey. A real local Base-plus-Ollama unaffordable-case assessment passed; public judge AI access remains open

**2026-12-04 AI safety gate:** After the owner deposited a second 1 testnet USDC (receipt `0xd35fd9500210d04ce9bc062ddcc591771f5883ba668b7c327b7e5b658c09fd7a`), a local assessment at Base block 66,845,422 correctly read 1,000,000 available units and `affordable_at_snapshot=true`, but `qwen2.5:1.5b` falsely claimed 100,000,000 units and recommended hold because it was supposedly unaffordable. That result is invalid. The service now accepts only constrained reason codes, rejects a code inconsistent with verified affordability, and constructs any displayed amounts from the pinned on-chain snapshot. Six focused safety tests pass; a real Ollama rerun with the new service remains mandatory before treating the affordable case as verified. The deposited 1 USDC is not yet reserved or paid.
Implementation authorization: owner executed the bounded replacement deployment, setup and single 1 USDC settlement; no further live proposal or spending is implied

## Current checkpoint override

**2026-12-03 live outcome:** The distinct verifier wallet `0xbf6301D7bca9F23A63A2d1Ed513d5120Dbb2288E` signed a milestone for proposal `0x68ef6c7e92f5e03b07c82fbd86506656905ee1849cb95ed5f13cf94af8fbf072`. Approval and settlement execution lineages are both complete on Lasna, the Base receiver recorded actions 1 and 2, and coordinator debt is zero. Final treasury accounting has balance/reserved/available 0 and totalPaid 1,000,000 USDC base units; the verifier's USDC balance increased from 0 to 1,000,000. See [5B.09 live settlement evidence](5B09_LIVE_USDC_SETTLEMENT_20261203.md). The historical narrative below predates this transaction and must not be read as current payment status. The old 5B.08 pending failure remains separate.

**Frontend implementation, browser verification partially complete:** `apps/web` now defaults to the replacement treasury, links the two verified Base callback transactions, and provides separate wallet confirmations for organization creation, origin configuration, executor/verifier role grants, USDC allowance and deposit, commitment approval, lookup and milestone authorization. The app checks Base Sepolia chain ID, active organization, registry/token links and appropriate roles before writes. In the owner's 2026-12-03 desktop recording, the replacement dashboard performed a successful Base Sepolia read and displayed 0 balance, 0 reserved, and 1.000000 USDC total settled for the verified organization; no browser error was visible. The financial summary has since been moved above onboarding controls for clarity. JavaScript syntax, HTML control/nesting checks and four local financial service tests passed; no independent wallet browser transaction was run from these new forms, nor was mobile layout tested. The local service still requires Ollama and is not publicly judge accessible. The coordinator's last observed operational balance was 0.2856104 REACT, a point-in-time reading rather than a guarantee of further delivery.

**Browser lookup defect and correction:** The owner's next screenshot showed that `getCommitment` returned the expected commitment ID but displayed `undefined` for all fields. The UI ABI had unnamed tuple outputs while the renderer accessed named properties; this also affected the milestone funding precheck. `apps/web/actions.js` now declares named output fields and uses the ABI return positions for display and funding checks. A repeat owner screenshot verified the correct commitment ID, verifier recipient, original 1,000,000, paid 1,000,000, outstanding 0, released 0, status 4 and funded true. The browser read gate passes; no wallet write was made while diagnosing this defect.

**Local financial AI run:** The owner served `apps/agent/financial_service.py` with an installed `qwen2.5:1.5b` Ollama model. An actual `POST /api/assess` returned a Base Sepolia pinned snapshot at block 66,829,832 with zero available funds and zero USDC custody, 1,000,000 units already paid, and a deterministic unaffordable decision for a proposed 1 USDC. The model returned `hold`, with authorization `none`. See [AI local assessment evidence](AI_LOCAL_ASSESSMENT_20261203.md). This is not the planned primary qwen3.5 model, a public endpoint, or an affordable-case AI assessment. The app settings now distinguish a configured local service from a verified model result.

**Browser AI gate:** After updating the local service, the owner's browser screenshot showed the workshop returning `HOLD` for a 1 USDC proposal, naming `qwen2.5:1.5b`, citing a fresh Base Sepolia block, and explicitly stating no reservation or authorization. The browser-to-service-to-Ollama path passes for this unaffordable case. The workshop badge now says “Assessment only” to distinguish the read-only assessment from the separate wallet write forms below it. This remains localhost-only.

The historical milestone narrative below records earlier states and is not a current deployment claim. The user-supplied recovery archive reports 287/287 post-cleanup Foundry tests; GitHub CI has passed the recent Solidity/Python workflow. The original 600,000-gas callback failed at the destination, and the original dispatch remains pending. The replacement Base Sepolia treasury deployed in transaction `0xefa8a5bdf1fe6d055847f450dab2262f53259d0bdd3f1f1cfaa1abe37a3e5aab`; read-only receipt, code, immutable links, empty gateway and zero accounting checks passed. The owner reported a successful Lasna coordinator deployment in transaction `0xa58a902c403c959691edd62b71a3a6a5d69359cb0a6cdd417d3cea627ab3c1d9`; receipt, immutable links, zero debt and zero balance checked; all six startup filters verified active after correcting the RPC response casing; actual event delivery remains unverified. The owner reported successful one-time migration cutoff lock in Lasna transaction `0x860b5edba1cb88aa657bbe6142f4463d48563460adf1ff46093a0b8b47b72c78`; storage reads remain pending. The owner reported successful Base receiver and treasury gateway transactions `0xcaa1f68d537b934c0e58caa195cc531d9653f38cd57390163316ce9b45568598` and `0x6024731d9cc6d843224e8bf91ceac0d8f4c0d0956683d2e45f3ee509a08773fe`; receiver-to-treasury/coordinator links checked. The owner reported Lasna destination configuration transaction `0xe47f69943a1042b6416891216875c011925d084e4bdbd6c1553769865959b850`; acknowledgment filter verified active in the live filter index. `apps/web` has read-only Base accounting for a selectable existing organization, approved artwork, and an optional loopback-only financial AI endpoint that shares treasury configuration with the browser. Four isolated AI safety tests and a local configuration HTTP smoke check pass; a real Base-plus-Ollama run and public judge access remain unverified. The earlier Python agent tools still read probe contracts. Remaining blockers are genuine callback/USDC execution, a verified running financial AI assessment, authorized repeatable public app journeys, and release evidence. Do not treat older M1/M2.03 status below as the present checkpoint.

## 1. Project Identity

Project: Pact
Hackathon: Reactive Omni Buildathon
Target track: Reactive Meets AI
Deadline: December 5, 2026
Exact submission cutoff: Unverified

## 2. Verified Technical Achievements

- Development environment configured.
- Four approved blockchain networks verified.
- Dedicated encrypted deployment wallet created.
- Reactive infrastructure verified.
- Three genuine cross-chain execution routes verified.
- Nine successful execution receipts verified.
- Canonical transaction and finality checks completed.
- 37 Solidity probe tests previously passed.
- 30 Python AI and tool tests previously passed.
- Genuine Ollama model inference verified.
- Genuine read-only blockchain tool integration verified.
- Structured AI response validation implemented.
- Technical issues investigated and documented.

These achievements establish technical feasibility.

They do not establish completed financial functionality.

## 3. Approved Architecture

Base Sepolia: 84532
Authoritative USDC treasury and settlement.

Ethereum Sepolia: 11155111
Governance origin.

Unichain Sepolia: 1301
Governance origin.

Reactive Lasna: 5318007
Cross-chain coordination.

Arbitrum Sepolia is excluded.

## 4. Milestone Status

M0.01-M0.14: Completed within defined scope.
M0.15: Open - parallel research and direct validation.
M0.16: Completed - documentation consolidation.
M0.17: Completed - initial public repository established.
M0.18: Technical readiness passed; parallel research approved.

M1: In progress — M1.01-M1.06 completed and approved (M1.06 approved at 98/100; final closeout regression: 193/193 across 10 suites). M1.07 (Final financial engine audit) authorized and in progress.
M2-M6: Pending.

## 5. Documentation Status

Mandatory development instructions recorded.
Functional requirements recorded.
Frontend requirements recorded.
Security requirements recorded.
Financial invariants recorded.
Milestone execution plan recorded.
Judging requirements recorded.

Structural documentation audit passed.

M0 documentation consistency review completed.
M1.03 core documentation corrections verified.
Official competition source verification remains outstanding.
Research source verification remains outstanding.

## 6. Known Limitations

- Registry, custody and atomic reservations implemented locally.
- Milestone settlement implemented and locally tested.
- Cancellation and bounded reconsideration implemented and locally tested; autonomous Reactive execution pending M2.
- Full stateful financial invariant verification pending M1.06.
- No verified USDC settlement.
- No production application Reactive contracts.
- No completed application frontend.
- No public application deployment.
- Direct potential-user validation remains pending.
- Research source verification remains pending.
- Exact submission cutoff remains unverified.
- Approved design assets are not yet in the repository.
- FR-016 is approved as P0.
- Remaining unpublished evidence requires release review.

## 7. Upstream Issues

See docs/issues/ISSUE_REGISTER.md.

The project owner reports submitting the combined
PACT-001, PACT-002 and PACT-010 technical report.

Upstream acknowledgment remains unverified.

Permission to use the Reactive library was reported
by the project owner. Formal license status and
permission authority remain independently unverified.

Pact currently retains its original minimal ABI.

## 8. Next Authorized Actions

- Complete M1.07 final financial engine audit plan and obtain independent review/approval before M2.
- Do not begin M2 until M1.07 is approved.
- Complete M1.06 and M1.07 before M2.
- Continue external research in parallel.
- Preserve all genuine research feedback.
- Correct Python test portability.
- Review evidence before public release.
- No new deployments or spending without authorization.

## 9. Historical M0 Readiness Regression

Solidity: 37/37 passed.
AI response validation: 17/17 passed.
RPC failure handling: 3/3 passed.
AI tool security: 10/10 passed.
Total: 67/67 passed.

The initial Python working-directory error was
resolved by executing from the repository root.
Permanent test portability remains outstanding.

## 10. Latest Completed M1.06 & M1.07 Verification Status

- Approved M1.06 baseline (`1eb42148da096222f124c8fca36488fcfc02dc37`, 98/100): 193/193 passed across 10 suites, 3-seed invariants passed, production contracts unchanged from `c44adacb`.
- M1.07 Combined Foundry regression (`evidence/m1/m107-final-regression.txt`): **201/201 passed** across 16 suites (180 existing tests + 7 stateful invariants + 6 deterministic adversarial/recovery/coverage tests + 8 scenario gas profile tests; 0 failed, 0 skipped, exit code 0).
- M1.07 Elevated fuzz regression (`--fuzz-runs 10001 --no-match-path "test/invariant/*"`, `evidence/m1/m107-elevated-fuzz-regression.txt`): **188/188 passed** across 14 non-invariant suites (`10,002` runs reported per fuzz test, 0 failed, 0 skipped).
- M1.07 Stateful invariant verification (`fail-on-revert = true`, `runs = 256`, `depth = 64`, `evidence/m1/m107-invariant-seeds.txt`): **7/7 invariants passed** across 3 distinct seeds (`0x1111`, `0x2222`, `0x3333`) with `16,384` calls per invariant per seed (`344,064` total invariant calls, `0` unexpected reverts).
- Production `PactTreasury` size unchanged (`evidence/m1/m107-contract-sizes.txt`): `18,692` B runtime (`5,884` B margin), `19,517` B initcode; `PactOrganizationRegistry`: `5,327` B runtime (`19,249` B margin), `5,355` B initcode.
- M1.07 audit deliverables: `evidence/m1/m107-final-audit.md`, `contracts/test/unit/PactTreasuryGasProfile.t.sol`, `evidence/m1/m107-gas-report.txt`, `evidence/m1/m107-checksums.txt`, `evidence/m1/m107-owner-approval.txt`, `evidence/m1/M107_INDEPENDENT_REVIEW_PACKAGE.md`, `evidence/m1/M107_INDEPENDENT_REVIEW_PACKAGE_V2.md`.
- M1.07 approved at **96/100** (`>= 95/100`) and published (`1,356,173`-gas cold 25-item reconsideration carried forward as mandatory M2 integration consideration). M1 is closed out locally; M2 remains blocked until M2 execution authorization. (Unresolved M0 obligations — M0.15 research, competition cutoff verification, and Python test portability — remain open above.)
- Post-M1.07 Registry Epoch Correction (M2.01): Approved at **96/100** (`orgEpoch(bytes32)` + `OrgEpochUpdated` added to `PactOrganizationRegistry.sol` & `IPactOrganizationRegistry.sol`; `PactTreasury.sol` byte-for-byte unchanged: `ec0905d4...`); verified **208/208** Foundry tests across `17` suites, **195/195** elevated `10,001`-run fuzz tests across `15` suites, and **7/7** three-seed invariants (`344,064` calls, `0` reverts) in `evidence/m1/m1-registry-epoch-*.txt`.
- M2.03 Implementation (`PactReactiveCoordinator.sol`): Implemented Reactive Lasna (`5318007`) coordinator inheriting `PactServiceSecurity(0x8888...8888)` and `IReactiveOmniReceiver` with authenticated Base Sepolia `registry` lifecycle subscriptions, `ExistingOrgSynced` onboarding, dynamic per-`orgId` origin `subscribe`/`unsubscribe`, delayed/reordered `PENDING_REGISTRY_SYNC` scope promotion & `A -> B -> A` premature scope rejection, canonical `executionId`/`payloadHash` dispatch (`requestCallbackV_1_0` `0x6407b0c1`), Ack compatibility, and renewable `lREACT` debt/reserve guards (`1,356,173`-gas cold reconsideration carried forward with `2,000,000` default gas limit). Verified **6/6** Coordinator tests (`10,002` fuzz runs in `evidence/m2/m203-coordinator-tests.txt`) and **228/228** full Foundry regression across `19` suites (`evidence/m2/m203-full-regression.txt`). Pending M2.03 independent review before M2.04 (no deployment, spending, or live Reactive execution yet).

END OF CURRENT STATUS
