import json
import unittest
from unittest.mock import patch

import financial_service as service


ORG = "0x" + "ab" * 32


class FinancialServiceSafetyTest(unittest.TestCase):
    def test_rejects_invalid_amount_before_any_rpc(self):
        with patch.object(service, "cast", side_effect=AssertionError("unexpected RPC")):
            with self.assertRaises(ValueError):
                service.read_snapshot(ORG, "1.0000001")

    def test_rejects_accounting_that_exceeds_real_custody(self):
        def rpc(*args):
            if args[0] == "chain-id": return "84532"
            if args[0] == "block-number": return "100"
            if args[0] == "block": return "0x" + "11" * 32
            if args[0] == "code": return "0x6000"
            signature = args[2]
            return {"registry()(address)": service.REGISTRY,
                    "usdc()(address)": service.USDC,
                    "isActiveOrg(bytes32)(bool)": "true",
                    "getOrgAccounting(bytes32)(uint256,uint256,uint256,uint256,uint256)": "100000000\n30000000\n70000000\n0\n0",
                    "balanceOf(address)(uint256)": "99000000"}[signature]
        with patch.object(service, "cast", side_effect=rpc):
            with self.assertRaisesRegex(RuntimeError, "custody"):
                service.read_snapshot(ORG, "1")

    def test_rejects_ai_override_of_unaffordable_request(self):
        class Response:
            def __enter__(self): return self
            def __exit__(self, *_): return False
        response = Response()
        response.read = lambda: json.dumps({"message": {"content": json.dumps({"recommendation": "review", "reason": "Proceed"})}}).encode()
        with patch.object(service, "urlopen", return_value=response):
            with self.assertRaisesRegex(RuntimeError, "solvency"):
                service.assess({"affordable_at_snapshot": False})


if __name__ == "__main__":
    unittest.main()
