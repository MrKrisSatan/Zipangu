"""Persistent trainer design checks; not native simulation evidence."""
import json
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def load(name):
    return json.loads((ROOT/"data"/(name+".json")).read_text(encoding="utf-8"))
class PersistentTrainerDesignTests(unittest.TestCase):
    def test_population_and_archetypes(self):
        s=load("persistent_trainers")
        self.assertEqual(s["population"]["academy_students"],2000)
        self.assertTrue(s["population"]["named_included_in_students"])
        self.assertFalse(s["population"]["recycle_persistent_ids"])
        self.assertEqual(len({a["id"] for a in s["archetypes"]}),16)
        self.assertTrue(all(a["default_profession"] in load("v8_expansion")["identity"]["specialisation_ids"] for a in s["archetypes"]))
        self.assertIn("dyanari",s["protect_authored_ids"])
    def test_shared_progression(self):
        s=load("persistent_trainers")
        p=s["progression"]
        self.assertEqual(p["trainer_level_cap"],load("trainer_progression")["level_cap"])
        self.assertEqual(p["talent_points_cap"],load("trainer_talent_tree")["progression"]["maximum_points"])
        self.assertEqual(p["personal_badges_max"],len(load("gyms")))
        self.assertEqual(p["personal_lessons_max"],len(load("academy")["lessons"]))
        self.assertEqual(set(s["region_ids"]),{r["id"] for r in load("world")["regions"]})
        self.assertTrue(p["player_story_flags_owned_only_by_player"])
        self.assertTrue(p["can_outpace_player"])
        self.assertTrue(s["schedule"]["academy_return_after_each_new_badge"])
        self.assertTrue(s["schedule"]["lesson_before_next_new_badge"])
    def test_trade_battle_and_simulation_contract(self):
        s=load("persistent_trainers")
        for key in ("atomic","ownership_records","npc_to_npc","player_to_npc","require_consent","no_generated_on_offer"):
            self.assertTrue(s["trade"][key])
        self.assertTrue(s["battle"]["use_actual_owned_roster"])
        self.assertTrue(s["battle"]["no_player_level_scaling_for_persistent_ordinary_opponents"])
        self.assertTrue(s["invariants"]["one_owner_per_pokemon"])
        self.assertTrue(s["invariants"]["one_location_per_trainer"])
        self.assertFalse(s["schedule"]["offline_progress_default"])
