import unittest
from tools.eclipse_rules import *
class EclipseTests(unittest.TestCase):
    def test_form_coverage(self):
        forms=ECLIPSE['forms']; self.assertEqual({f['species'] for f in forms},{'Cleffa','Clefairy','Clefable'})
        self.assertEqual(len({f['id'] for f in forms}),len(forms))
        regions={r['id'] for r in load('world')['regions']}
        for f in forms:
            self.assertEqual({e['kind'] for e in f['encounters']},{'wild','base'})
            for e in f['encounters']:
                self.assertIn(e['region'],regions); self.assertTrue(1<=e['levels'][0]<=e['levels'][1]<=100)
    def test_permanent_capture(self):
        for f in ECLIPSE['forms']:
            for e in f['encounters']:
                self.assertTrue(e['repeatable'] and e['available_after_finale']); self.assertFalse(e['requires_relationship'])
                self.assertGreater(encounter_chance(e,'clear'),0)
    def test_weather_bonus(self):
        for f in ECLIPSE['forms']:
            for e in f['encounters']:
                self.assertEqual(encounter_chance(e,'eclipse'),e['chance_percent']*(2 if e['kind']=='wild' else 1))
                self.assertLessEqual(encounter_chance(e,'eclipse'),100)
    def test_rival_roster(self):
        self.assertEqual(RIVAL['team_candidates'],['Clefable (Eclipse form)','Mew','Houndoom','Lucario','Milotic','Garchomp'])
        self.assertTrue(RIVAL['mew']['required_in_full_team']); self.assertTrue(RIVAL['mew']['normal_battle_rules'])
    def test_mew_gate(self):
        self.assertFalse(mew_eligible(100,False)); self.assertFalse(mew_eligible(49,True)); self.assertTrue(mew_eligible(50,True))
        self.assertEqual(roster_size_limit(6,100,False),5); self.assertEqual(roster_size_limit(6,100,True),6)
