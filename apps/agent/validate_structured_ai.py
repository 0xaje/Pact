import json
import subprocess

from validate_ai_tools import (
    MODEL, API, TOOLS, chat, execute_tool, save
)

from response_validator import (
    SCHEMA, validate_response, render_verified_response
)

messages = [
    {
        "role": "system",
        "content": (
            "You are Pact's read-only execution analyst. "
            "Retrieve live execution state using the tool. "
            "Never invent values. Probe units are not tokens. "
            "Outstanding debt is not total execution cost."
        )
    },
    {
        "role": "user",
        "content": "Retrieve Pact's current execution state."
    }
]

print("=== AI TOOL REQUEST ===", flush=True)

first = chat(messages, TOOLS)
save("ai-corrected-tool-request.json", first)

assistant = first["message"]
calls = assistant.get("tool_calls", [])

if len(calls) != 1:
    raise RuntimeError("Expected exactly one tool call")

function = calls[0]["function"]
name = function["name"]

print("Requested tool:", name, flush=True)

state = execute_tool(name, function["arguments"])
save("ai-corrected-live-state.json", state)

messages.append(assistant)
messages.append({
    "role": "tool",
    "tool_name": name,
    "content": json.dumps(state)
})

messages.append({
    "role": "user",
    "content": (
        "Return the requested fields exactly as retrieved. "
        "Do not add commentary or unsupported claims."
    )
})

payload = {
    "model": MODEL,
    "messages": messages,
    "stream": False,
    "think": False,
    "format": SCHEMA,
    "options": {"temperature": 0}
}

print("=== STRUCTURED AI RESPONSE ===", flush=True)

result = subprocess.run(
    [
        "curl.exe", "-fsS", "--max-time", "240",
        API, "-H", "Content-Type: application/json",
        "--data-binary", "@-"
    ],
    input=json.dumps(payload),
    capture_output=True,
    text=True,
    check=True,
    timeout=250
)

raw = json.loads(result.stdout)
save("ai-corrected-raw-response.json", raw)

response = json.loads(raw["message"]["content"])

verified = validate_response(response, state)

save("ai-corrected-verified-response.json", verified)

print(json.dumps(verified, indent=2))

print("\n=== DETERMINISTIC VALIDATION PASSED ===")
print(render_verified_response(verified))
