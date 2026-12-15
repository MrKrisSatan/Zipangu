import unittest,itertools
from tools.rival_rules import *
class RivalTests(unittest.TestCase):
    def test_region_coverage(self):
        self.assertEqual(REGIONS,{r['id'] for r in load('world')['regions']})
        self.assertEqual(RIVAL['starter']['species'],'Cleffa')
    def test_stage_thresholds_every_subset(self):
        regions=sorted(REGIONS)
        for n in range(11):
            for subset in itertools.combinations(regions,n):
                seen=set(); actual=[]
                while (s:=next_scene(subset,seen)) is not None:
                    actual.append(s); seen.add(s)
                self.assertEqual(actual,[s for s,m in STAGES if m<=n])
    def test_intro_once(self):
        self.assertEqual(next_scene([],[]),'first_meeting')
        self.assertIsNone(next_scene([],['first_meeting']))
    def test_scaling(self):
        self.assertEqual(rival_battle(0,[5],True),(5,1))
        self.assertEqual(rival_battle(0,[100,5]),(100,5))
        self.assertEqual(rival_battle(0,[100,5],bond_seen=True),(100,6))
        self.assertEqual(rival_battle(8,[5]),(45,4))
        with self.assertRaises(ValueError): rival_battle(0,[])
    def test_relationship_idempotent(self):
        score,ledger=relationship_choice(0,[],'first','respect')
        self.assertEqual(relationship_choice(score,ledger,'first','dismiss'),(1,ledger))
        self.assertEqual(relationship_choice(3,ledger,'second','respect')[0],3)
        self.assertEqual(relationship_choice(-3,ledger,'second','dismiss')[0],-3)
    def test_finale_independent(self):
        self.assertTrue(finale_available(REGIONS))
        self.assertFalse(finale_available(REGIONS-{'johto'}))
        self.assertTrue(RIVAL['no_exclusive_capture_lock'])
