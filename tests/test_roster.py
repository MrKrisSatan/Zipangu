"""Check native regional choices against the approved journey and world manifests."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class RegionalRosterContract(unittest.TestCase):
    def test_lab_starter_options(self):
        regions = json.loads((ROOT / "data/world.json").read_text(encoding="utf-8"))["regions"]
        journey = json.loads((ROOT / "data/journey.json").read_text(encoding="utf-8"))
        source = (ROOT / "client/core/roster.gd").read_text(encoding="utf-8")
        trios = json.loads(re.search(r"const TRIOS := (\{.*?\})", source, re.S).group(1))
        self.assertTrue({"kanto", "johto"} <= trios.keys())
        world = {region["id"]: region for region in regions}
        for key, trio in trios.items():
            self.assertTrue(world[key]["starter_claim_once"])
            self.assertEqual(trio, [s.lower() for s in world[key]["starter_options"]])
        self.assertEqual(int(re.search(r"const LEVEL := (\d+)", source).group(1)),
                         journey["starter_level"])
