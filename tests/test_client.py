import json, tempfile, unittest
from pathlib import Path
from tools.client_rules import fit,map_touch,layout,Gate,envelope,verify,save,recover
from tools.preflight import inspect
ROOT=Path(__file__).resolve().parents[1]
def load(name):return json.loads((ROOT/'data'/f'{name}.json').read_text())
class ClientTests(unittest.TestCase):
    def test_platform_contract(self):
        c=load('client');r=load('requirements');self.assertTrue(c['offline'] and c['touch'] and c['controller'] and r['android_dual_display_required']);self.assertFalse(r['rom_execution']);self.assertIn('android_arm64',c['platforms'])
    def test_layout(self):
        self.assertEqual(layout('android_physical_dual',True,True),'android_physical_dual')
        for a,b in [(False,False),(True,False),(False,True)]:self.assertEqual(layout('android_physical_dual',a,b),'single')
    def test_touch_letterbox(self):
        self.assertEqual(fit(1240,1080,400,400),(80,0,2.7));self.assertIsNone(map_touch(79,0,1240,1080,400,400));self.assertEqual(map_touch(620,540,1240,1080,400,400),(200,200));self.assertIsNone(map_touch(1160,540,1240,1080,400,400))
        with self.assertRaises(ValueError):fit(0,10,10,10)
    def test_gate(self):
        g=Gate('s',context='battle');c={'id':'a','session_id':'s','view_revision':0,'context':'battle','action':'fight','payload':{},'source':'touch'}
        self.assertEqual(g.accept(c,{'fight'}),'accepted');self.assertEqual(g.accept(dict(c,source='controller'),{'fight'}),'duplicate');self.assertEqual(g.accept(dict(c,id='b'),{'fight'}),'stale');self.assertEqual(g.accept(dict(c,id='b',view_revision=1,session_id='wrong'),{'fight'}),'wrong_session');self.assertEqual(g.accept(dict(c,id='b',view_revision=1,action='invalid'),{'fight'}),'invalid');self.assertEqual(g.accept(dict(c,id='b',view_revision=1),{'fight'}),'accepted')
    def test_save(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'slot.json';a=envelope('1',{'badges':1},1);b=envelope('1',{'badges':2},2)
            save(p,a);save(p,b);self.assertEqual(recover(p),b)
            with self.assertRaises(ValueError):save(p,a)
            with self.assertRaises(ValueError):verify(dict(b,payload={'badges':99}))
            p.write_text('corrupt');self.assertEqual(recover(p),a)
            p.with_suffix('.json.bak').unlink()
            with self.assertRaises(ValueError):recover(p)
    def test_unknown_rom(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'fake.nds';p.write_bytes(b'synthetic');res=inspect(p);self.assertEqual(res['status'],'unknown_revision');self.assertFalse(res['import_verified']);self.assertEqual(p.read_bytes(),b'synthetic')
    def test_milestone_order(self):
        seen=set()
        for row in load('backlog'):
            self.assertTrue(set(row['depends_on'])<=seen);self.assertNotIn(row['id'],seen);self.assertEqual(row['status'],'planned');seen.add(row['id'])
        self.assertIn('M0A',seen);self.assertIn('M0B',seen)
    def test_regions_preserved(self):
        world=load('world');self.assertEqual(len(world['regions']),10);self.assertEqual(len(load('gyms')),80);self.assertNotIn('unova',{x['id'] for x in world['regions']})
