import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class PracticalContract(unittest.TestCase):
    def test_approved_academy_roster(self):
        academy = json.loads((ROOT / "data/academy.json").read_text(encoding="utf-8"))
        rival = json.loads((ROOT / "data/rival.json").read_text(encoding="utf-8"))
        rules = (ROOT / "client/core/practical.gd").read_text(encoding="utf-8")
        options = json.loads(re.search(r"const STARTERS := (.*)", rules).group(1))
        self.assertEqual(options, [name.lower() for name in academy["starter_options"]])
        self.assertEqual(rival["starter"]["form"], re.search(r'const RIVAL := "(.*?)"', rules).group(1))
        self.assertEqual(rival["starter"]["level"], academy["starter_level"])
        self.assertIn('"level":' + str(academy["starter_level"]), rules)
        self.assertTrue(academy["licence_after_intro"])
        self.assertIn(" / ".join(rival["starter"]["types"]), rules)
