import unittest
from tools.academy_rules import *
from tools.living_rules import enrol
class AcademyTests(unittest.TestCase):
    def test_all_links(self):
        self.assertEqual({l['region'] for l in A['links']},{r['id'] for r in load('world')['regions']})
        self.assertEqual(len(A['links']),10)
        self.assertTrue(all(l['bidirectional'] and l['zero_badge_access'] and l['free_academy_return'] and l['storm_fallback'] for l in A['links']))
    def test_starter(self):
        for s in A['starter_options']:
            claimed,mon=academy_start(False,s)
            for r in load('world')['regions']:
                party,pc,claims=enrol([mon],[],10,set(),r['id'],{'species':r['starter_options'][0],'level':5})
                self.assertEqual(pc,[mon]);self.assertEqual(len(party),1)
            with self.assertRaises(ValueError):academy_start(claimed,s)
    def test_badge_gate_and_call(self):
        a,b=sorted(GYMS)[:2]; s=award_badge(School(),a)
        self.assertEqual(award_badge(s,a),s)
        self.assertEqual(acknowledge_call(s,False),s)
        self.assertEqual(acknowledge_call(s,True).calls_ack,1)
        with self.assertRaises(ValueError):award_badge(s,b)
    def test_reward_atomic(self):
        s=award_badge(School(),sorted(GYMS)[0]); l=pending(s)['id']
        for args in [('wrong',True,True),(l,False,True),(l,True,False)]:self.assertEqual(attend(s,*args),s)
        t=attend(s,l,True);self.assertEqual(t.completed,1); self.assertTrue(can_traverse(t,'cut')); self.assertFalse(can_traverse(t,'cut',False)); self.assertEqual(attend(t,l,True),t)
    def test_all_lessons_both_orders(self):
        for order in [sorted(GYMS),list(reversed(sorted(GYMS)))]:
            s=School()
            for g in order:
                s=award_badge(s,g);s=attend(s,pending(s)['id'],True)
            self.assertEqual(s.completed,80);self.assertEqual(len(set(s.rewards)),80);self.assertEqual(len(s.tools),11);self.assertIsNone(pending(s)); self.assertFalse(can_traverse(s,'fly',discovered=False))
    def test_bond(self):
        x,l=bond_event(0,[],'scene1',5);self.assertEqual(bond_rank(x),2);self.assertEqual(bond_event(x,l,'scene1',5),(x,l));self.assertEqual(next_bond_scene(x,[]),1);self.assertEqual(next_bond_scene(x,[1]),2);self.assertEqual(next_bond_scene(x,[1,2]),None)
    def test_bond_cap(self):
        x,l=bond_event(64,[],'gift_day_1',5);self.assertEqual(x,65);self.assertEqual(bond_rank(x),10);self.assertIsNone(S['required_story_rank'])
