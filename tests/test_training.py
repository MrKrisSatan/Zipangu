"""Cross-check the native first-landmark and friendship slice with the design."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class TrainingContract(unittest.TestCase):
    def test_landmarks_and_friendship_paths(self):
        source = (ROOT / "client/core/training.gd").read_text(encoding="utf-8")
        levels = json.loads((ROOT / "data/trainer_progression.json").read_text(encoding="utf-8"))
        tree = json.loads((ROOT / "data/trainer_talent_tree.json").read_text(encoding="utf-8"))
        xp = next(e for e in levels["experience_events"] if e["id"] == "first_landmark")
        self.assertTrue(xp["unique"])
        self.assertIn(f'const LANDMARK_XP := {xp["base_xp"]}', source)
        self.assertIn(f'const BONUS_BP := {tree["node_effects"]["entry_bp"]}', source)
        self.assertIn(f'const CAP_BP := {tree["metric_caps_bp"]["friendship_gain"]}', source)
        paths = json.loads(re.search(r"const PATHS := (\{.*?\})", source, re.S).group(1))
        self.assertEqual(paths, {s["id"]: [c["id"], c["title"]] for s in tree["sectors"]
                                 for c in s["clusters"] if c["metrics"][0] == "friendship_gain"})
        thresholds = [t["total_xp"] for t in levels["xp_curve"]["thresholds"][:5]]
        self.assertEqual(thresholds, json.loads(re.search(r"const XP := (\[.*?\])", source).group(1)))
