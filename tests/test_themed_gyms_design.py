"""Themed gym design checks, not gameplay verification."""
import json
import unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
def load(name):
    return json.loads((ROOT / "data" / (name + ".json")).read_text(encoding="utf-8"))
class ThemedGymDesignTests(unittest.TestCase):
    def test_unchanged_badge_topology(self):
        gyms = load("gyms")
        spec = load("themed_gyms")
        self.assertEqual(len(gyms), 80)
        self.assertEqual({g["global_bit"] for g in gyms}, set(range(80)))
        original = {g["id"]:g for g in gyms if g["region"] in spec["scope"]}
        entries = spec["entries"]
        self.assertEqual(len(entries), 32)
        self.assertEqual(len({g["gym_id"] for g in entries}), 32)
        self.assertEqual(len({g["challenge_id"] for g in entries}), 32)
        self.assertEqual(set(original), {g["gym_id"] for g in entries})
        self.assertEqual(len(gyms)-len(entries), spec["unchanged_gyms"])
        for row in entries:
            for key in ("region","town","local_badge","global_bit"):
                self.assertEqual(row[key], original[row["gym_id"]][key])
            self.assertFalse(row["monotype_required"])
        self.assertEqual(len(load("academy")["lessons"]), 80)
    def test_kitchen_stadium(self):
        spec = load("themed_gyms")
        row, = (r for r in spec["entries"] if r["challenge_id"] == "kitchen_stadium")
        self.assertEqual((row["town"],row["local_badge"],row["global_bit"]),("Sunorchard",4,75))
        self.assertEqual(row["badge_name"],"Gourmet Badge")
        rental = row["rental"]
        self.assertEqual(rental["assignment"],"seeded_random")
        self.assertEqual(rental["count"],1)
        self.assertEqual(len(set(rental["pool"])),12)
        for key in ("required_in_every_trainer_and_leader_battle","persist_on_reload","free","progression_scaled"):
            self.assertTrue(rental[key])
        self.assertFalse(rental["force_active_turn"])
        self.assertEqual(rental["adoption_after_first_clear"],"optional_once")
        self.assertTrue(spec["theme_is_not_elemental_type"])
        self.assertEqual(spec["status"],"planned")
