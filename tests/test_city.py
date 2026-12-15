"""The native walking graph must agree with the approved Aetheris links."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class CityTests(unittest.TestCase):
    def test_runtime_routes(self):
        spec = json.loads((ROOT / "data/v8_expansion.json").read_text(encoding="utf8"))["city"]
        source = (ROOT / "client/core/city.gd").read_text(encoding="utf8")
        links = re.findall(r'^\s*\["(\w+)","(\w+)","(\w+)","(\w+)"\]', source, re.M)
        self.assertTrue(links)
        expected = {frozenset(link) for link in spec["pedestrian_links_bidirectional"]}
        expected |= {frozenset(("garden", "park")), frozenset(("academy", "hall"))}
        self.assertEqual({frozenset((a, b)) for a, _, b, _ in links}, expected)
        self.assertEqual(len(links), len(expected))
        used = set()
        for a, left, b, right in links:
            for key in ((a, left), (b, right)):
                self.assertNotIn(key, used)
                used.add(key)
