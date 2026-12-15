"""Keep runtime enrolment IDs aligned with the v8 design contract."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class AdmissionTests(unittest.TestCase):
    def test_runtime_choices(self):
        rules = (ROOT / "client/core/identity.gd").read_text(encoding="utf-8")
        spec = json.loads((ROOT / "data/v8_expansion.json").read_text(encoding="utf-8"))
        for table, field in [("HOUSES", "house"), ("BACKGROUNDS", "background"),
                             ("AIMS", "specialisation")]:
            section = rules.split("const " + table + " := {", 1)[1].split("\n}", 1)[0]
            ids = re.findall(r'^\s*"([a-z_]+)":', section, re.M)
            self.assertEqual(ids, spec["identity"][field + "_ids"])
