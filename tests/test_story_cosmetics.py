import unittest,random
from tools.story_cosmetic_rules import *
from tools.validate import load
class StoryCosmeticsTests(unittest.TestCase):
    def test_story_manifest(self):
        regions={r['id'] for r in load('world')['regions']}
        self.assertEqual(regions,SEALS)
        self.assertEqual(len(STORY['arcs']),10)
        self.assertEqual({a['region'] for a in STORY['arcs']},regions)
        self.assertEqual(len({a['id'] for a in STORY['arcs']}),10)
        self.assertTrue(all(not a['requires_regions'] for a in STORY['arcs']))
        self.assertEqual(len(STORY['brothers']),4)
        self.assertTrue(all(a['brother'] in {b['id'] for b in STORY['brothers']} for a in STORY['arcs']))
    def test_any_origin_order(self):
        for origin in sorted(SEALS):
            for seed in range(10):
                rest=sorted(SEALS-{origin}); random.Random(seed).shuffle(rest); seals=set()
                for i,r in enumerate([origin]+rest,1):
                    seals,new=resolve(seals,r); self.assertTrue(new)
                    self.assertEqual(chapter_stage(seals), 'cracks' if i<4 else 'rainbow_reveal' if i<8 else 'brothers_divided' if i<10 else 'finale')
                    self.assertEqual(resolve(seals,r),(seals,False))
    def test_bad_seal(self):
        with self.assertRaises(ValueError):resolve(set(),'unknown')
    def test_shop_manifest(self):
        self.assertEqual({s['region'] for s in SHOPS.values()},SEALS)
        self.assertEqual(set(DEFAULTS),set(WARD['slots']))
        self.assertEqual(len(ITEMS),len(WARD['items']))
        for shop in SHOPS.values():
            self.assertTrue({'wardrobe','salon'}<=set(shop['services']))
            self.assertTrue(all(ITEMS[i]['unlock']=='shop' for i in shop['stock']))
            self.assertIn(shop['regional_feature'],shop['stock'])
    def test_purchase(self):
        money,owned,ok=purchase(5000,set(),'johto_boutique','kimono'); self.assertTrue(ok); self.assertEqual(money,200)
        self.assertEqual(purchase(money,owned,'johto_boutique','kimono'),(money,owned,False))
        self.assertEqual(purchase(10,set(),'johto_boutique','kimono'),(10,frozenset(),False))
        self.assertEqual(purchase(5000,set(),'johto_boutique','rocket_uniform'),(5000,frozenset(),False))
        self.assertEqual(purchase(5000,set(),'johto_boutique','kimono',False),(5000,frozenset(),False))
    def test_equip_and_disguise(self):
        current=dict(DEFAULTS); owned={'kimono','top_hoodie'}
        current,ok=equip(current,owned,'top_hoodie');self.assertTrue(ok)
        current,ok=equip(current,owned,'kimono');self.assertTrue(ok)
        self.assertNotIn('top',visible_slots(current));self.assertEqual(current['top'],'top_hoodie')
        self.assertEqual(visible_slots(current,True)['outfit'],'rocket_uniform');self.assertEqual(current['outfit'],'kimono')
        current,ok=equip(current,owned,'outfit_none');self.assertTrue(ok);self.assertEqual(visible_slots(current)['top'],'top_hoodie')
        self.assertEqual(equip(current,owned,'hair_long'),(current,False))

    def test_school_uniform_and_free_separates(self):
        self.assertEqual(DEFAULTS['outfit'], 'academy_uniform')
        self.assertNotIn('top', visible_slots(DEFAULTS))
        separates, ok = equip(DEFAULTS, set(), 'outfit_none')
        self.assertTrue(ok)
        self.assertEqual(visible_slots(separates)['top'], DEFAULTS['top'])
        self.assertEqual(equip(separates, set(), 'academy_uniform'), (DEFAULTS, True))
        self.assertFalse(equip(DEFAULTS, set(), 'survey_jacket')[1])
        self.assertTrue(equip(DEFAULTS, {'survey_jacket'}, 'survey_jacket')[1])
