"""Design/reference checks only; not a native gameplay implementation."""
import json
import unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
def load(name):
    return json.loads((ROOT / "data" / (name + ".json")).read_text(encoding="utf-8"))
def clamp(n, lo, hi):
    return min(hi,max(lo,n))
def quote(base, stock, target, geography=10000, buy=True):
    p = load("economy_v8")["price_model"]
    scarcity=clamp(10000+20000*(target-stock)//max(1,target),p["scarcity_min_bp"],p["scarcity_max_bp"])
    factor=clamp(scarcity*geography//10000,p["total_min_bp"],p["total_max_bp"])
    num=base*factor*p["spread_buy_bp" if buy else "spread_sell_bp"]
    return max(1,(num+99999999)//100000000 if buy else num//100000000)
class CampaignEconomyDesignTests(unittest.TestCase):
    def test_story_and_factions(self):
        c=load("campaign_expansion"); f=load("factions"); s=load("story")
        base=next(a for a in s.values() if isinstance(a,list) and len(a)==10 and isinstance(a[0],dict) and "region" in a[0])
        self.assertEqual(len(c["campaign"]),10)
        self.assertEqual({(r["region"],r["story_id"],r["seal"]) for r in c["campaign"]},{(r["region"],r["id"],r["seal"]) for r in base})
        self.assertEqual(sum(len(r["acts"]) for r in c["campaign"]),50)
        quests=[q for r in c["campaign"] for q in r["faction_questlines"]]
        self.assertEqual(len(quests),61)
        self.assertEqual(len(c["academy"]["faction_questlines"]),7)
        self.assertEqual([a["min_seals"] for a in c["academy"]["acts"]],[0,1,4,8,10])
        all_quests=quests+c["academy"]["faction_questlines"]
        self.assertEqual(len({q["id"] for q in all_quests}),68)
        self.assertTrue(all(q["optional"] and q["faction"] in {x["id"] for x in f["factions"]} for q in all_quests))
        self.assertFalse(f["main_story_reputation_gates"])
        self.assertIn(["police","rocket"],f["incompatible_memberships"])
        self.assertEqual(len(load("gyms")),80)
        self.assertEqual(len(load("academy")["lessons"]),80)
    def test_reputation_threshold(self):
        f=load("factions")
        delta=next(x["delta"] for x in f["quest_delta_examples"] if x["id"]=="expose_smuggling")
        rep=clamp(3*delta["rocket"],-100,100)
        self.assertEqual(rep,-60)
        self.assertLess(rep,f["reputation"]["optional_quests_min"])
        self.assertEqual(3*delta["police"],45)
    def test_market_examples(self):
        self.assertEqual(quote(200,100,100),220)
        self.assertEqual(quote(200,50,100),440)
        self.assertEqual(quote(200,75,100),330)
        self.assertEqual(quote(200,50,100,buy=False),360)
        self.assertGreater(quote(1000,100,100,40000),quote(5000,100,100,5000))
        self.assertGreater(quote(1000,100,100,40000,False),quote(5000,100,100,5000,False))
    def test_bulk_round_trip_default_spread(self):
        cost=sum(quote(200,s,100) for s in range(100,50,-1))
        proceeds=sum(quote(200,s,100,buy=False) for s in range(51,101))
        self.assertGreater(cost,50*220)
        self.assertLess(proceeds,cost)
        self.assertTrue(load("economy_v8")["protections"]["arbitrage_allowed"])
