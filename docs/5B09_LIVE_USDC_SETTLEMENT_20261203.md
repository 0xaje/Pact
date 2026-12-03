# 5B.09 live Base Sepolia USDC settlement

Date: 2026-12-03. Evidence: owner-supplied transaction receipts and read-only Base Sepolia / Reactive Lasna contract calls. This records one successful replacement journey; it does not resolve the historical 5B.08 pending execution or prove repeatability and public frontend journeys.

## Contract and identity

- Organization: `0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3`, epoch 1.
- Base registry: `0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e`; governance origin: `0x0A15E453E588e3948b1435f83CED8F1D80223F50`.
- Replacement treasury: `0x9ba8349dd1Ac3752dB41f6DA291d494F155c7B29`; receiver: `0xBbFc2926886C1563bd9CAF5C8Ac5CBa89E4fc64D`; Lasna coordinator: `0x4793B123b4103980387224FaDC895e1f9eCFEe34`.
- Base USDC: `0x036CbD53842c5426634e7929541eC2318f3dCF7e`; distinct verifier and payment beneficiary: `0xbf6301D7bca9F23A63A2d1Ed513d5120Dbb2288E`.
- Proposal reference: `0x68ef6c7e92f5e03b07c82fbd86506656905ee1849cb95ed5f13cf94af8fbf072`; commitment ID: `0x3b4d61c190bb8c6ecfe1d0b3c71ce2404341c4bfbd1d1ca36893caf5d8fd2566`. Exactly 1,000,000 USDC base units (1 testnet USDC).

## Ordered evidence

1. Base origin sync `0x9d8f73e76191d5719829a09a1222fb5c498f4658d14f4a65f94d349fe4060711` succeeded in block 66,721,688, above the locked Base minimum 66,710,967. Lasna mirror subsequently read admin `0x3c771501BD95e96e8d68d2C2df66F828A120B52e`, epoch 1, active true, lifecycle conflict false, debt 0. Coordinator balance changed from 0.5 to 0.4807083 REACT.
2. Registry origin snapshot `0xe1c5ebee81be19566d9a8d5f50514d8b352ed156091a15470087f0e68c318baf` succeeded in Base block 66,722,819. The coordinator then read the exact Base origin, active true, generation 1, `originSubscribed` true, debt 0, balance 0.4618843 REACT. Identical registry configuration re-emitted generation 1 without incrementing it.
3. Base receiver funding `0x95a2e80fc6a984b49633cf70dcc94f5dfcb95cf17991e975bc6d5dbedce11012` succeeded in block 66,723,310. Receiver balance read 0.0001 ETH; later callback charges reduced it.
4. Registry verifier role grant `0xa6e35b92ca06be558a83c5b19e6f076eb49ffbf74e64acaa593995e87b07704e` succeeded in block 66,723,644; `checkRole(org, verifier, 4)` returned true.
5. USDC approval `0x70d14ac0b103a313754091b35efcd773bc258a8cb500d9738362f1b58882b299` succeeded in block 66,724,267 for exactly 1,000,000 units. Deposit `0x39c946886012d0e9f91c7520a29428f6fbd3e9d2f385491880a0e39483990f28` succeeded in block 66,724,447 with a USDC `Transfer` from admin to treasury and `TreasuryDeposited`. Before approval, treasury accounting was balance 1,000,000, reserved 0, available 1,000,000, paid 0; allowance was consumed to zero.
6. Governance approval `0x0dcf7e0dd3bbca349c64385a157b9c32b9e9c952eef0c814a646fd7ca8ccaf9d` succeeded in Base block 66,725,056. It emitted the proposal for the verifier recipient and 1,000,000 units. The separate approval execution ID `0x8150e04deec4927294dfb546a666634f324369708fc2e3cdfeea32c1c4bdd7df` subsequently read `lineageCompleted=true` on Lasna, nonzero receiver `executedPayload`, `executedAction=1`, and debt 0. Independent RPC log filtering by receiver acknowledgment and execution ID located the Base callback-proxy transaction [`0xf10b7c07eba1c9ce482d61e0222cb45b18a0d598b88843ac32e10a6d5ec88f47`](https://sepolia.basescan.org/tx/0xf10b7c07eba1c9ce482d61e0222cb45b18a0d598b88843ac32e10a6d5ec88f47) in block `0x3fa24c6`: receipt `status=0x1`, proxy `to=0x476f44b11f5c942c58f4c8e3d0300e5710743585`, treasury event and receiver acknowledgment action 1/result 2. Treasury accounting became balance/reserved 1,000,000 and available/paid 0. The commitment showed verifier recipient, original and outstanding 1,000,000, status 2 and funded true. Receiver balance was 0.0000972486514 ETH; coordinator balance was 0.372875 REACT.
7. The separately controlled verifier signed a Base milestone transaction `0xeabe1a98e0412e9a34324e2cded1ee0ae141b40890c2d043e862e77cdfdd26b7` through the wallet; the receipt returned `status=0x1`, block `0x3fa309e`, gasUsed `0x3c9ca`, with a `PactGovernanceOrigin` milestone event containing the intended commitment, sequence 1, beneficiary and 1,000,000 units. Its outer `from`/`to` were the verifier's delegated-account executor addresses; the origin event and calldata contain the verifier. Initial immediate reads still showed reserved 1,000,000 and beneficiary USDC zero, so an outer receipt alone was not called settlement.
8. The separate settlement execution ID `0x7b72c6ed4fb2c7d3716f5cb07a6472c5b8104bcdb68800ff613b97d5f1dd4f26` subsequently read `lineageCompleted=true`, receiver `executedPayload=0xfda9a9fd3507b22fce21adfaac7f5e997bdf070930bbab679772b7e49ea488d9`, `executedAction=2`, debt 0. Independent RPC log filtering by USDC `Transfer` from treasury to verifier located the Base callback-proxy transaction [`0xecbfc375edd76404172ad79490a662e13084e3bf6af7a6c6617c39ba0a60f5f2`](https://sepolia.basescan.org/tx/0xecbfc375edd76404172ad79490a662e13084e3bf6af7a6c6617c39ba0a60f5f2) in block `0x3fa30a3`: receipt `status=0x1`, proxy `to=0x476f44b11f5c942c58f4c8e3d0300e5710743585`, USDC `Transfer` exactly 1,000,000 units from treasury to verifier, treasury settlement event for the commitment, and receiver acknowledgment for the settlement execution ID with action 2/result 2. Receiver balance was 0.0000949470136 ETH and coordinator balance 0.2856104 REACT.
9. Final Base state: `getOrgAccounting` returned balance 0, reserved 0, available 0, totalPaid **1,000,000**, totalReleased 0. `getCommitment` returned the verifier recipient, original 1,000,000, paid 1,000,000, outstanding 0, released 0, status 4, funded true. USDC `balanceOf(verifier)` returned **1,000,000** and `balanceOf(treasury)` returned **0**. Pre-attempt verifier balance was 0. This confirms actual testnet USDC payment, not merely source approval or callback scheduling.

## Full Reactive transaction trail

Read-only Lasna RPC log queries filtered by the coordinator address and the two exact execution IDs returned four coordinator logs. Independent Lasna receipt queries returned `status=0x1` for all four transactions. Lasna routes these system-mediated transactions to `0x8888888888888888888888888888888888888888`, while the logs are emitted by the coordinator address. The linked Base callbacks below each have independent `status=0x1` receipts and receiver acknowledgment events.

| Stage | Origin / Reactive / callback transaction |
| --- | --- |
| Approval source | [Base governance approval](https://sepolia.basescan.org/tx/0x0dcf7e0dd3bbca349c64385a157b9c32b9e9c952eef0c814a646fd7ca8ccaf9d) |
| Approval dispatch | [Lasna coordinator dispatch](https://lasna.reactscan.net/tx/0xd6b6980fcc3182719cad2a9d71b1ad52e0838d1bdb33ba8340eb0cb425f626c7), block `0x95e1e4` |
| Approval callback | [Base reservation and receiver acknowledgment](https://sepolia.basescan.org/tx/0xf10b7c07eba1c9ce482d61e0222cb45b18a0d598b88843ac32e10a6d5ec88f47) |
| Approval acknowledgment | [Lasna coordinator acknowledgment](https://lasna.reactscan.net/tx/0x396d002a4d7c8bb9d9a80df004b4bea4a9f8190e1fd9058a65e230c0c2a392e1), block `0x95e1e5` |
| Milestone source | [Base verifier authorization](https://sepolia.basescan.org/tx/0xeabe1a98e0412e9a34324e2cded1ee0ae141b40890c2d043e862e77cdfdd26b7) |
| Settlement dispatch | [Lasna coordinator dispatch](https://lasna.reactscan.net/tx/0x9767f0598c64d58565919bb2c5edfa417eb02c2582c8f8551cf094e3118f03fa), block `0x95e40e` |
| Settlement callback | [Base USDC transfer, treasury settlement and receiver acknowledgment](https://sepolia.basescan.org/tx/0xecbfc375edd76404172ad79490a662e13084e3bf6af7a6c6617c39ba0a60f5f2) |
| Settlement acknowledgment | [Lasna coordinator acknowledgment](https://lasna.reactscan.net/tx/0xc850e4ce3a32fb6260f339e8b65706fb4dcaae0a1a59ad71523971c73e65562f), block `0x95e40f` |

## Remaining evidence and product work

The complete Base and Lasna loop is linked above. Preserve the old 5B.08 pending failure as a separate issue. Frontend wallet actions are implemented but their independent browser write journey is not yet verified; public judge-accessible AI setup remains open. One live payment does not complete those submission gates. No additional live approval or milestone is implied by this evidence.
