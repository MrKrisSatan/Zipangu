import unittest,json
from tools.living_rules import gym_ace,gym_size,enrol,Front,advance,weather_at,C,D
class LivingWorldTests(unittest.TestCase):
    def test_scaling(self):
        self.assertEqual(gym_ace(0,[5,100]),100)
        self.assertEqual(gym_ace(7,[30]),45)
        self.assertEqual(gym_ace(0,[5]),14)
        self.assertEqual(gym_size(0,[100]),6)
        with self.assertRaises(ValueError):gym_ace(0,[])
    def test_enrol(self):
        old={'level':100,'held_item':'Leftovers','id':1};starter={'level':5,'id':2}; party=[old];pc=[];claimed={'johto'}
        self.assertEqual(enrol(party,pc,1,claimed,'kanto',starter),([starter],[old],{'johto','kanto'}))
        with self.assertRaises(ValueError):enrol(party,pc,0,claimed,'kanto',starter)
        with self.assertRaises(ValueError):enrol(party,pc,1,claimed,'johto',starter)
        self.assertEqual((party,pc,claimed),([old],[],{'johto'}))
    def test_front_crossing(self):
        f=(Front(1,'thunderstorm',80,96,16,0,4,2,6),)
        self.assertEqual(weather_at(f,(5,6)),'thunderstorm')
        forecast=advance(f,2)
        self.assertEqual(weather_at(forecast,(7,6)),'thunderstorm')
        self.assertEqual(forecast,advance(advance(f),1))
        self.assertEqual(weather_at(f,(7,6)),'clear')
        self.assertEqual(advance(f,6),())
    def test_overlap(self):
        f=Front(1,'rain',80,96,0,0,10,2,6);g=Front(2,'snow',80,96,0,0,10,2,6)
        self.assertEqual(weather_at((g,f),(5,6)),'rain')
        self.assertEqual(weather_at((g,f),(5,6),{'snow'}),'snow')
    def test_services(self):
        w=json.loads((D/'world.json').read_text());ids={r['id'] for r in w['regions']}
        self.assertEqual(set(C['region_cells']),ids)
        s=w['services'];self.assertEqual(len({e['id'] for e in s}),len(s))
        self.assertTrue(all(e['a'] in ids and e['b'] in ids and e['bidirectional'] for e in s))
        self.assertEqual({r for e in s if e['mode']=='air' for r in (e['a'],e['b'])},ids)
    def test_offline(self):
        data=json.loads((D/'offline_mmo.json').read_text());self.assertTrue(all(f['offline'] and f['status']=='planned' for f in data))
