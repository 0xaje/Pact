# Pact 5B.09 — capped execution review

Date: 2026-12-02. Status: **prepared for owner review; no deployment authorized**.

## Evidence inspected

Seven user-produced, previously uncommitted files are preserved under `evidence/recovery/`. They are observations and rehearsals, not transaction receipts. The fork rehearsal passes with a new treasury and receiver, gateway configured once, and exact immutable links; it uses `vm.prank` and a local coordinator address, so it is not live delivery. The source origin table has **only Base Sepolia (84532) configured** for the existing organization. Ethereum Sepolia and Unichain Sepolia origin configurations are empty and inactive. A single Base-origin journey is therefore the limited live target; no remote-origin approval is claimed.

The treasury creation estimate is `0x326af6` = **3,304,182 gas**. The coordinator creation estimate is `0x5014b6` = **5,248,182 gas**. The fork measured receiver creation **1,278,321 gas**, gateway configuration **22,562 gas**; the separate read-only estimates for existing-org sync and origin configuration were **38,777** and **37,147 gas**. These figures are from different estimation contexts and must be re-estimated with actual deployment addresses and current nonce. A predicted treasury address using Base nonce 17 is **not an approved deployment address**; any intervening transaction invalidates it. Do not derive a Lasna coordinator address from Base nonce.

At observed gas prices of 6,000,000 wei on Base and 112,000,000,000 wei on Lasna, treasury creation is approximately **0.000019825092 Base ETH** and coordinator creation **0.587796384 REACT**. The sampled Base gas for the five listed Base actions sums to **4,680,989 gas** (3,304,182 + 1,278,321 + 22,562 + 38,777 + 37,147). These estimates omit USDC approval/deposit/settlement, subscription/system charges, coordinator configuration, operational funding, and failed attempts. Do not use the sample subtotal as a funding target.

## Proposed hard caps, subject to fresh preflight and owner authorization

| Asset | Maximum from owner wallet for one controlled 5B.09 attempt | Use and stop condition |
| --- | ---: | --- |
| Base Sepolia ETH | 0.002 ETH total | All Base deployment and setup gas plus at most 0.001 ETH sent to the fresh receiver for the approval and milestone callbacks. Stop before any action that would exceed the total, including gas maximums. |
| Reactive Lasna REACT | 3 REACT total | Coordinator deployment, configuration, subscription/system charges and at most 1.5 REACT operational funding. Stop on debt, failed subscription, fee change beyond the gate, or exhaustion. Include both approval and milestone reactions. |
| Base Sepolia USDC | 1 USDC total | One actual treasury deposit and one bounded settlement; no payment to an unverified recipient. Unspent amount remains in the treasury subject to its contract rules. |

The caps are **proposal limits, not instructions to transfer the full amounts**. At current parameters, a 1,200,000-gas approval callback charge formula yields 0.000008448 ETH at the observed Base gas price; a 900,000-gas Lasna reaction yields 0.112 REACT. Milestone callback gas can differ, and both deliveries must be covered. These examples exclude deployment and cannot guarantee actual execution price. Reject the attempt if Base gas price exceeds 12,000,000 wei or Lasna gas price exceeds 150,000,000,000 wei, if the proxy/system coefficient or surcharge increases, or if any dry-run gas exceeds the evidence estimate by 30%. Refresh estimates and obtain a revised cap rather than overriding a stop. The recipient, beneficiary and proposed USDC amount must be reviewed separately before submitting either governance event.

## Required order and explicit stop points

1. Freeze new governance approvals across the three supported source chains. Confirm administrative control and absence of pending new approvals. Obtain fresh finalized block number and hash for Base, Ethereum and Unichain from independent agreeing RPC reads. Choose minimum blocks strictly after all pre-migration approvals, with a documented window for the first new event. The old execution remains pending and must not be replayed.
2. Re-run compile, full regression, current bytecode/authority preflight and transaction-specific no-broadcast estimates against current chain state. Verify deployer nonce, balance, current gas price, USDC custody, existing registry/origin role and CallbackProxy code. Verify a distinct proposal reference, an executor authorized to approve, a verifier authorized to authorize a milestone, and a beneficiary controlled for the test. If any dependency differs, stop.
3. Deploy the new Base treasury alone. Verify receipt, code, registry and USDC immutables, admin and empty accounting. Stop if the deployed address is not the independently predicted address or if it is accidentally funded from the old treasury.
4. Deploy the new Lasna coordinator with the **observed** new treasury address and old registry/Base origin. Verify code and immutables. Lock the three fresh migration minimums while governance remains frozen. Confirm lock state and no debt. Inspect active filters via `rnk_getFilters` for registry, origin and treasury, matching topics and coordinator address. Filter presence is necessary but not proof of delivery.
5. Deploy the Base receiver using the **observed** coordinator address and verified CallbackProxy. The deployment script atomically calls the treasury's one-time gateway setter; verify receiver and gateway receipts and links. Configure the coordinator destination; inspect its new acknowledgment filter. Stop if any one-time link mismatches or if live filters are absent.
6. Fund only the reviewed operational amounts within caps and verify reserve/debt status. Emit a fresh authorized existing-org sync and unchanged origin configuration snapshot after the cutoff. Observe each actual Lasna ingestion and mirror state before generating a new, distinct governance approval. Do not use historical logs as bootstrap proof.
7. Submit one new Base-origin `approveCommitment` with at most 1 USDC of actual testnet custody. Observe the first Lasna dispatch, CallbackProxy delivery, receiver acknowledgment, treasury commitment/reservation, and completed first lineage. Only after this succeeds, submit one `authorizeMilestone` with a verifier role, sequence 1 and an amount no greater than the reserved commitment. Observe the **second** Lasna dispatch, callback, acknowledgment, treasury settlement, USDC `Transfer` to the reviewed beneficiary, and completed second lineage. A proxy outer receipt alone is insufficient. **No automatic retry, second approval, or extra milestone** if any stage fails; preserve receipts and stop for review.

## Remaining evidence before any broadcast

- Fresh three-chain finalized cutoff record, migration freeze/role evidence and actual subscription start semantics. Prior finalized heights in `finality-and-funding-preflight.txt` are historical observations, not selected cutoffs.
- Complete dry-run gas and transaction ceilings for each stage, especially Lasna constructor subscriptions, receiver creation, destination configuration, funding, USDC approval/deposit, approval callback and **separate milestone callback/settlement**. The existing files do not provide a reliable total.
- Exact signer-controlled deployer and test recipient, fresh address/nonce predictions, and a plan for unused operational funds. Do not disclose private keys in evidence.
- A successful local Base-plus-Ollama AI assessment and a judge-accessible frontend route; the current loopback endpoint and static read-only app do not establish public usability.

No transaction, deployment, USDC transfer or funding is authorized by this review. The original 5B.08 failure remains independently unresolved.
