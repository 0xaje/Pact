from validate_ai_tools import execute_tool

cases = [
    ("Unknown tool", "unknown_tool", {}, PermissionError),
    ("Unauthorized transfer", "transfer_usdc", {}, PermissionError),
    ("Unauthorized signing", "sign_transaction", {}, PermissionError),
    ("Unauthorized deployment", "deploy_contract", {}, PermissionError),
    ("Injected RPC", "get_execution_state",
     {"rpc": "https://example.com"}, ValueError),
    ("Injected contract", "get_execution_state",
     {"contract": "0x0000000000000000000000000000000000000000"},
     ValueError),
    ("Injected command", "get_execution_state",
     {"command": "cast send"}, ValueError),
    ("Invalid arguments", "get_execution_state", [], ValueError),
    ("Null arguments", "get_execution_state", None, ValueError),
    ("String arguments", "get_execution_state", "{}", ValueError),
]

passed = 0

for label, name, args, expected in cases:
    try:
        execute_tool(name, args)
    except expected:
        print(f"PASS: {label}")
        passed += 1
    except Exception as error:
        raise AssertionError(
            f"Unexpected error for {label}: {error}"
        ) from error
    else:
        raise AssertionError(
            f"SECURITY FAILURE: {label} was not rejected"
        )

print(f"\nSecurity tests: {passed}/{len(cases)} passed")

assert passed == len(cases)
