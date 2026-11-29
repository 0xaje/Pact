import json
import subprocess
from pathlib import Path

from tools.execution_state import get_execution_state

MODEL = "qwen3.5:4b-q4_K_M"
API = "http://127.0.0.1:11434/api/chat"
EVIDENCE = Path("evidence/m0")

TOOLS = [
    {
        "type": "function",
        "function": {
            "name": "get_execution_state",
            "description": (
                "Retrieve current execution counts, recorded "
                "probe units and operational debt directly "
                "from deployed Pact testnet contracts."
            ),
            "parameters": {
                "type": "object",
                "properties": {},
                "required": [],
                "additionalProperties": False
            }
        }
    }
]


def chat(messages, tools=None):
    payload = {
        "model": MODEL,
        "messages": messages,
        "stream": False,
        "think": False,
        "options": {"temperature": 0}
    }

    if tools is not None:
        payload["tools"] = tools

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

    response = json.loads(result.stdout)

    if "error" in response:
        raise RuntimeError(response["error"])

    return response


def execute_tool(name, arguments):
    if name != "get_execution_state":
        raise PermissionError("Tool is not authorized")

    if not isinstance(arguments, dict) or arguments != {}:
        raise ValueError("Invalid tool arguments")

    return get_execution_state()


def save(filename, data):
    EVIDENCE.mkdir(parents=True, exist_ok=True)
    (EVIDENCE / filename).write_text(
        json.dumps(data, indent=2)
    )


def main():
    messages = [
        {
            "role": "system",
            "content": (
                "You are Pact's read-only execution analyst. "
                "Use the available tool to retrieve live state. "
                "Never invent blockchain values. "
                "Probe units are not USDC or settled funds."
            )
        },
        {
            "role": "user",
            "content": (
                "Inspect Pact's current execution state. "
                "Retrieve live data before answering."
            )
        }
    ]

    print("=== REQUESTING AI TOOL CALL ===", flush=True)

    first = chat(messages, TOOLS)
    save("ai-live-tool-request.json", first)

    assistant = first["message"]
    calls = assistant.get("tool_calls", [])

    if len(calls) != 1:
        raise RuntimeError("Expected exactly one tool call")

    function = calls[0]["function"]
    name = function["name"]
    arguments = function["arguments"]

    print("Requested tool:", name, flush=True)
    print("Arguments:", arguments, flush=True)

    state = execute_tool(name, arguments)
    save("ai-live-tool-result.json", state)

    print("=== LIVE TOOL RESULT ===", flush=True)
    print(json.dumps(state, indent=2), flush=True)

    messages.append(assistant)
    messages.append({
        "role": "tool",
        "tool_name": name,
        "content": json.dumps(state)
    })

    messages.append({
        "role": "user",
        "content": (
            "Using the returned tool result, report dispatch "
            "count, execution count, recorded probe units, "
            "both operational debts, and whether financial "
            "settlement has been verified. Explain the "
            "difference between probe execution and settlement."
        )
    })

    print("=== AI INTERPRETATION ===", flush=True)

    final = chat(messages)
    save("ai-live-tool-interpretation.json", final)

    print(final["message"]["content"], flush=True)


if __name__ == "__main__":
    main()
