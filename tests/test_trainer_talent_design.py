"""Host design tests: no native client or physical-device claims."""
import importlib.util
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
module_spec=importlib.util.spec_from_file_location("trainer_talent_graph",ROOT/"tools"/"trainer_talent_graph.py")
g=importlib.util.module_from_spec(module_spec)
module_spec.loader.exec_module(g)
class TalentTreeDesignTests(unittest.TestCase):
    def test_all_origins_connected(self):
        spec=g.load_spec()
        self.assertEqual(len(spec["sectors"]),16)
        self.assertEqual(sum(len(s["clusters"]) for s in spec["sectors"]),64)
        for origin in spec["layout"]["sector_order"]:
            graph=g.build_graph(spec,origin)
            nodes=graph["nodes"]
            self.assertEqual(len(nodes),689)
            self.assertEqual(len({n["id"] for n in nodes}),689)
            self.assertEqual(sum(n["cost"] for n in nodes),688)
            self.assertEqual(len(g.reachable(graph)),689)
            self.assertEqual([e for e in graph["edges"] if "trainer_root" in e],
                             [[origin+"_gateway","trainer_root"]] if origin+"_gateway"<"trainer_root" else [["trainer_root",origin+"_gateway"]])
    def test_points_and_metrics(self):
        spec=g.load_spec()
        p=spec["progression"]
        self.assertEqual(p["initial_points"]+(p["trainer_level_cap"]-1)*p["points_per_level_after_first"]+
                         80*p["points_per_first_completed_lesson"]+10*p["points_per_unique_seal"],190)
        graph=g.build_graph(spec,"breeder")
        for node in graph["nodes"]:
            for e in node["effects"]:
                self.assertIn(e["metric"],spec["metric_caps_bp"])
        keys=[n for n in graph["nodes"] if n["kind"]=="keystone"]
        self.assertEqual(len(keys),16)
        self.assertTrue(all(any(e["bp"]>0 for e in n["effects"]) and any(e["bp"]<0 for e in n["effects"]) for n in keys))
        self.assertEqual(len([n for n in graph["nodes"] if n.get("perks")]),3)
    def test_refund_connectivity(self):
        graph=g.build_graph(g.load_spec(),"breeder")
        allocated={"breeder_gateway","breeder_c1_entry","breeder_c1_a_1"}
        self.assertEqual(g.reachable(graph,allocated),allocated|{"trainer_root"})
        self.assertNotEqual(g.reachable(graph,allocated-{"breeder_c1_entry"}), (allocated-{"breeder_c1_entry"})|{"trainer_root"})
