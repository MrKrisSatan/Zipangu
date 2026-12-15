import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class PalletMarketContract(unittest.TestCase):
    def test_opposed_outcomes_and_stall_reference(self):
        def manifest(name):
            return json.loads((ROOT / "data" / name).read_text(encoding="utf-8"))

        code = (ROOT / "client/core/market.gd").read_text(encoding="utf-8")
        outcomes = json.loads(re.search(r"const DELTAS := (\{.*?\n\})", code, re.S).group(1))
        factions = manifest("factions.json")
        expected = {event["id"]: event["delta"] for event in factions["quest_delta_examples"]}
        self.assertEqual(set(outcomes), {"expose_smuggling", "covert_rocket_assignment"})
        self.assertIn(["police", "rocket"], factions["principal_conflicts"])
        for event, standing in outcomes.items():
            self.assertEqual(standing, expected[event])
        market = manifest("economy_v8.json")
        ball = next(item for item in market["example_items"] if item["item"] == "Poké Ball")
        self.assertIn(f'const TARGET := {ball["target_stock"]}', code)
        self.assertIn(f'const REFERENCE := {ball["reference_price"]}', code)
        pricing = market["price_model"]
        self.assertIn(f'({pricing["spread_buy_bp"]} if buy else {pricing["spread_sell_bp"]})', code)
