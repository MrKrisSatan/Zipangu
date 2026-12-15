"""Trainer progression design reference checks; not native client evidence."""
import json
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def load(name):
    return json.loads((ROOT/"data"/(name+".json")).read_text(encoding="utf-8"))
def level_for(xp, thresholds):
    return max(row["level"] for row in thresholds if row["total_xp"]<=xp)
class TrainerProgressionDesignTests(unittest.TestCase):
    def test_curve(self):
        p=load("trainer_progression")
        rows=p["xp_curve"]["thresholds"]
        self.assertEqual([r["level"] for r in rows],list(range(1,101)))
        self.assertEqual(rows[0]["total_xp"],0)
        for l in range(1,100):
            self.assertEqual(rows[l]["total_xp"]-rows[l-1]["total_xp"],100+12*(l-1)+(l-1)**2//4)
            self.assertEqual(level_for(rows[l]["total_xp"]-1,rows),l)
            self.assertEqual(level_for(rows[l]["total_xp"],rows),l+1)
        self.assertEqual(rows[-1]["total_xp"],147737)
    def test_points_and_milestones(self):
        p=load("trainer_progression")
        talent=load("trainer_talent_tree")["progression"]
        self.assertEqual([m["level"] for m in p["milestones"]],[1]+list(range(5,101,5)))
        self.assertEqual(len({m["id"] for m in p["milestones"]}),21)
        self.assertEqual(p["talent_points"]["orientation"]+99*p["talent_points"]["per_level_after_first"]+80*p["talent_points"]["per_unique_lesson"]+10*p["talent_points"]["per_unique_seal"],190)
        self.assertEqual(p["talent_points"]["max"],talent["maximum_points"])
        self.assertTrue(p["legacy"]["no_extra_talent_points"])
        self.assertTrue(p["protections"]["no_main_story_level_gate"])
    def test_careers_and_events(self):
        p=load("trainer_progression")
        self.assertEqual({c["id"] for c in p["career_mastery"]["tracks"]},set(load("v8_expansion")["identity"]["specialisation_ids"]))
        self.assertEqual(len(p["career_mastery"]["tracks"]),16)
        self.assertEqual(len(p["career_mastery"]["rank_thresholds"]),11)
        self.assertTrue(all(a<b for a,b in zip(p["career_mastery"]["rank_thresholds"],p["career_mastery"]["rank_thresholds"][1:])))
        self.assertEqual(len({e["id"] for e in p["experience_events"]}),len(p["experience_events"]))
        self.assertTrue({"trade","breeding","research","rescue","craft","contest"} <= {e["family"] for e in p["experience_events"] if not e["unique"]} | {e["family"] for e in p["experience_events"]})
        self.assertEqual(p["repeat_rules"]["exact_duplicate_event_xp"],0)
        self.assertTrue(p["career_mastery"]["no_extra_talent_points"])
