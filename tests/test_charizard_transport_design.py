"""Design checks only; no runtime or device claims."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def load(name):
    return json.loads((ROOT / "data" / (name + ".json")).read_text(encoding="utf-8"))

class CharizardTransportDesignTests(unittest.TestCase):
    def test_all_regions_and_lab_waypoints(self):
        spec = load("charizard_transport")
        world = {r["id"]: r for r in load("world")["regions"]}
        destinations = {r["region_id"]: r for r in spec["regions"]}
        self.assertEqual(len(spec["regions"]), 10)
        self.assertEqual(set(destinations), set(world))
        self.assertEqual(len({r["arrival_waypoint_id"] for r in destinations.values()}), 10)
        for key, row in destinations.items():
            self.assertEqual(row["existing_transport_hub"], world[key]["transport_hub"])
            self.assertEqual(row["lab_town"], "Sandgem Town" if key == "sinnoh" else world[key]["start_town"])
            self.assertEqual(row["first_visit_badges_required"], 0)
        self.assertEqual(destinations["kanto"]["public_airport_area"], "Near Celadon City")
        self.assertEqual(destinations["johto"]["public_airport_area"], "Near Goldenrod City")
        self.assertEqual(destinations["kanto"]["first_gym"], "Pewter City")
        self.assertEqual(destinations["johto"]["first_gym"], "Violet City")
        self.assertEqual(destinations["hoenn"]["first_gym"], "Rustboro City")
        self.assertEqual(destinations["sinnoh"]["first_gym"], "Oreburgh City")

    def test_free_service_and_preserved_campaign(self):
        spec = load("charizard_transport")
        academy = load("academy")
        self.assertEqual(spec["fee"], 0)
        self.assertEqual(spec["badges_required"], 0)
        self.assertFalse(spec["owned_by_player"] or spec["party_slot_required"] or spec["hm_required"])
        self.assertTrue(spec["postgame_available"] and spec["preserve_regional_starter_claims"])
        self.assertFalse(spec["arrival_awards_starter"])
        self.assertTrue(academy["regional_starters_additional"])
        self.assertTrue(academy["badge_rule"]["mandatory_before_next_badge"])
        self.assertEqual(len(academy["lessons"]), 80)
        self.assertTrue(spec["return_policy"]["per_region"])
        self.assertTrue(spec["return_policy"]["mandatory_lesson_return_free"])
        self.assertTrue(spec["public_airport"]["retained"] and spec["public_airport"]["reciprocal"])
        self.assertFalse(spec["public_airport"]["first_departure_default"])
        self.assertFalse(spec["optional_owned_mounts"]["replaces_service"])
        self.assertEqual(spec["status"], "planned")
