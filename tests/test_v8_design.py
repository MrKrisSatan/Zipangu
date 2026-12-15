"""V8 design contract only; no client/device implementation claims."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def load(name):
    return json.loads((ROOT / 'data' / (name + '.json')).read_text(encoding='utf-8'))

class V8DesignTests(unittest.TestCase):
    def test_identity_counts(self):
        identity = load('v8_expansion')['identity']
        for key, count in [('house_ids',4),('background_ids',16),('specialisation_ids',16)]:
            self.assertEqual(len(identity[key]), count)
            self.assertEqual(len(set(identity[key])), count)
        self.assertEqual(identity['active_specialisations_max'], 1)
        self.assertFalse(identity['competitive_stats_modified'])

    def test_city_topology(self):
        city = load('v8_expansion')['city']
        self.assertEqual(len(city['districts']), 10)
        self.assertEqual(city['districts']['academy'], 'north')
        self.assertEqual(city['districts']['park'], 'centre')
        self.assertEqual(city['transport_subdistricts']['airport'], 'south')
        nodes = set(city['districts']) | set(city['transport_subdistricts'])
        graph = {node:set() for node in nodes}
        for a,b in city['pedestrian_links_bidirectional']:
            self.assertNotEqual(a,b)
            graph[a].add(b); graph[b].add(a)
        seen = {'park'}; todo = ['park']
        while todo:
            for node in graph[todo.pop()] - seen:
                seen.add(node); todo.append(node)
        self.assertEqual(seen, nodes)
        self.assertEqual(len(city['dorm_groups']) * city['halls_per_group'], 8)
        self.assertEqual(city['clubhouses'], 4)
        self.assertEqual(sum(city['population_targets'].values()), 3000)
        self.assertEqual(city['population_targets']['students'], 2000)
        self.assertTrue(set(city['tram_ring']) <= nodes)

    def test_campaign_preservation(self):
        v8 = load('v8_expansion'); city = v8['city']; req = load('requirements')
        self.assertEqual(set(city['regional_airport_destinations']), {r['id'] for r in load('world')['regions']})
        self.assertEqual(len(city['regional_airport_destinations']), 10)
        self.assertTrue(city['reciprocal_routes'] and city['free_academy_return'] and city['safe_onward_route'])
        self.assertEqual(req['regions'], v8['release_invariants']['gym_regions'])
        self.assertEqual(req['gyms'], v8['release_invariants']['badges'])
        self.assertEqual(len(load('academy')['lessons']), v8['release_invariants']['lessons'])
        self.assertEqual(len(set(v8['feature_ids'])), 15)
        self.assertEqual(v8['status'], 'planned')
