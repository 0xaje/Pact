import io
import json
import unittest
from unittest.mock import patch

import financial_service as service


ORG = "0x" + "ab" * 32


class FinancialServiceSafetyTest(unittest.TestCase):
    def test_parses_real_cast_uint_annotations_without_losing_units(self):
        self.assertEqual(service.decoded_uints("102000000 [1.02e8]\n30000000 [3e7]", 2),
                         [102000000, 30000000])
        with self.assertRaisesRegex(RuntimeError, "decoded uint"):
            service.decoded_uints("102000000 garbage", 1)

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
                    "getOrgAccounting(bytes32)(uint256,uint256,uint256,uint256,uint256)": "100000000 [1e8]\n30000000 [3e7]\n70000000 [7e7]\n0\n0",
                    "balanceOf(address)(uint256)": "99000000 [9.9e7]"}[signature]
        with patch.object(service, "cast", side_effect=rpc):
            with self.assertRaisesRegex(RuntimeError, "custody"):
                service.read_snapshot(ORG, "1")

    def test_rejects_ai_override_of_unaffordable_request(self):
        response = io.BytesIO(json.dumps({"message": {"content": json.dumps({"recommendation": "review", "reason_code": "funds_available"})}}).encode())
        with patch.object(service, "urlopen", return_value=response):
            with self.assertRaisesRegex(RuntimeError, "solvency"):
                service.assess({"affordable_at_snapshot": False})

    def test_rejects_false_unaffordable_claim_on_funded_snapshot(self):
        response = io.BytesIO(json.dumps({"message": {"content": json.dumps({"recommendation": "hold", "reason_code": "funds_insufficient"})}}).encode())
        with patch.object(service, "urlopen", return_value=response):
            with self.assertRaisesRegex(RuntimeError, "solvency"):
                service.assess({"affordable_at_snapshot": True, "available_units": 1000000, "proposed_units": 1000000})

    def test_funded_ai_response_uses_verified_amounts(self):
        response = io.BytesIO(json.dumps({"message": {"content": json.dumps({"recommendation": "review", "reason_code": "funds_available"})}}).encode())
        with patch.object(service, "urlopen", return_value=response):
            result = service.assess({"affordable_at_snapshot": True, "available_units": 1000000, "proposed_units": 1000000})
        self.assertIn("1 USDC", result["ai"]["reason"])
        self.assertNotIn("100,000,000", result["ai"]["reason"])


if __name__ == "__main__":
    unittest.main()
