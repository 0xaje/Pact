# Local Base Sepolia + Ollama assessment evidence

Date: 2026-12-03. The owner ran `PACT_OLLAMA_MODEL=qwen2.5:1.5b python3 apps/agent/financial_service.py` in Ubuntu and sent a same-origin `POST /api/assess` for organization `0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3` and amount `1.00` USDC. The service and model were reachable locally. This is a **real read-only local model run**, not public hosted access or a transaction.

The returned snapshot reported Base Sepolia chain 84532, block **66,829,832**, hash `0x3d47a21516ec62d34f613d5d8d252334ae223ceafe25eef25635327571ffbb1c`, replacement treasury `0x9ba8349dd1Ac3752dB41f6DA291d494F155c7B29` and Base USDC `0x036CbD53842c5426634e7929541eC2318f3dCF7e`. Treasury balance, reservations, available funds and independent USDC custody were all **0**; recorded total paid was **1,000,000** base units. The proposed commitment was **1,000,000** units, `affordable_at_snapshot=false`.

The response named the actually installed model `qwen2.5:1.5b`, with recommendation **hold** and reason: “The proposed financial commitment of 1,000,000 units is unaffordable based on the current available units (0 units).” Authorization was `none; governance and smart contracts decide`. The deterministic solvency check would reject a contradictory model response. This verified run does not demonstrate the planned primary `qwen3.5:4b-q4_K_M` model, an affordable-case response, public judge access, or AI-authorized financial execution.

Reproduce from the repository root after starting an installed Ollama model and freeing port 4173:

```bash
PACT_OLLAMA_MODEL=qwen2.5:1.5b python3 apps/agent/financial_service.py
```

In a second terminal:

```bash
curl -sS -X POST http://127.0.0.1:4173/api/assess \
  -H 'Content-Type: application/json' \
  -d '{"org_id":"0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3","amount":"1.00"}'
```

The exact block and model response will change with chain state and inference; compare the chain, treasury, custody, affordability and policy outcome rather than expecting a fixed JSON reply.
