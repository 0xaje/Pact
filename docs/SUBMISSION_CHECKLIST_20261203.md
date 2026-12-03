# Pact submission checkpoint — December 3, 2026

The [organizer's December 2 final checklist](https://blog.reactive.network/reactive-omni-buildathon-last-push-before-the-finish-line/) sets the submission cutoff at **December 5, 2026, 20:00 UTC (21:00 Nigeria time)**. It asks for a public open-source repository, deployed Reactive mainnet or Lasna contract addresses, origin-to-callback transaction hashes and a demo video **under three minutes**. The four judging areas are execution, integration, usefulness and craft. Submit early enough to inspect the final DoraHacks entry before the cutoff.

## Verified and ready to cite

- Public repository: `https://github.com/0xaje/Pact`.
- Lasna coordinator: `0x4793B123b4103980387224FaDC895e1f9eCFEe34`; Base treasury: `0x9ba8349dd1Ac3752dB41f6DA291d494F155c7B29`; Base receiver: `0xBbFc2926886C1563bd9CAF5C8Ac5CBa89E4fc64D`.
- [Eight transaction full-loop evidence](5B09_LIVE_USDC_SETTLEMENT_20261203.md): approval source, Lasna dispatch, Base reservation callback, Lasna acknowledgment, verifier milestone source, Lasna dispatch, Base USDC settlement callback, Lasna acknowledgment. Actual testnet USDC balance increased by 1 for the verifier, with treasury totalPaid 1,000,000 base units and no reserved balance or Reactive debt.
- Owner desktop browser recordings verify the replacement treasury dashboard's 1 USDC settled metric and the read-only commitment lookup. The first lookup exposed a decoding defect, which was fixed and verified in a subsequent screenshot.
- [Real local financial AI assessment](AI_LOCAL_ASSESSMENT_20261203.md): Base Sepolia block 66,829,832, zero available/custody, proposed 1 USDC, `qwen2.5:1.5b` returned `hold` with no authorization. A subsequent owner browser screenshot showed the workshop's real `HOLD` response and fresh block attribution. The model choice and loopback-only availability are explicit.

## Open before calling the product independently usable

- The new browser transaction forms have not been verified with independent wallet writes. Avoid claiming judges can complete the entire flow through the UI until a fresh user journey succeeds. The historical 5B.08 pending execution remains open and separate from the successful replacement.
- The real local AI assessment passed only the unaffordable case with `qwen2.5:1.5b`. The planned primary `qwen3.5:4b-q4_K_M`, an affordable-case model response and a public judge-accessible endpoint remain unverified. Do not present the loopback-only assessment as publicly available.
- The current Lasna coordinator balance was last observed as 0.2856104 REACT and the Base receiver as 0.0000949470136 ETH after the payment. Those are point-in-time readings, not guarantees for another callback. Check both balances, fee settings and debt before another live journey; never silently repeat or exceed the earlier cap.
- A final demo video and DoraHacks submission URL have not been provided or verified.

## Demo video

Use the [shot-by-shot script](DEMO_VIDEO_SCRIPT_20261203.md) to record a verified journey under three minutes. The sequence below is a condensed outline.

### Suggested sequence (target below 2:45)

1. Explain the financial problem and Pact's division of responsibility: AI evaluates, governance authorizes, Reactive coordinates and the treasury enforces (20–30 seconds).
2. Show the live dashboard and commitment lookup: 1 USDC paid, zero outstanding and the recipient address. Identify these as live Base Sepolia reads (25–35 seconds).
3. Show the linked Base approval source, Lasna approval dispatch and Base reservation callback (30–40 seconds).
4. Show the verifier milestone source, Lasna settlement dispatch and Base callback with the USDC `Transfer` to the verifier, then the Lasna acknowledgment (45–60 seconds).
5. Show the AI assessment only if a genuine model response backed by a fresh Base snapshot is captured; state the local/public availability accurately. Close with repo and deployment addresses (20–30 seconds).

Recording verified historical receipts is acceptable evidence of the completed run. Do not reconstruct simulated transactions, edit balance screenshots or claim the new browser write flow has been tested before it is.
