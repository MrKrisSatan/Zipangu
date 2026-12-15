"""Deterministic reference expansion of the Trainer Constellation design.
Not a runtime talent implementation. Run from repository root:
python tools/trainer_talent_graph.py --origin breeder
"""
import argparse
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def load_spec():
    return json.loads((ROOT / "data" / "trainer_talent_tree.json").read_text(encoding="utf-8"))

def build_graph(spec, origin):
    order = spec["layout"]["sector_order"]
    if origin not in order:
        raise ValueError("Invalid origin")
    sectors = {s["id"]:s for s in spec["sectors"]}
    nodes = {}
    edges = set()
    values = spec["node_effects"]
    def add(id_, title, kind, sector, x, y, effects=(), cost=1):
        if id_ in nodes:
            raise ValueError("Duplicate node: " + id_)
        nodes[id_] = {"id":id_, "title":title, "kind":kind, "sector":sector,
                      "x":round(x,3), "y":round(y,3), "cost":cost, "effects":list(effects)}
    def edge(a,b):
        edges.add(tuple(sorted((a,b))))
    def effect(metric, kind):
        prefix = {"affection_proc_pp":"affection_proc_", "merchant_spread_improvement":"merchant_spread_"}.get(metric,"")
        return {"metric":metric,"bp":values[prefix+kind+"_bp"]}
    add("trainer_root","Trainer Constellation","root",None,0,0,cost=0)
    for i,sid in enumerate(order):
        s=sectors[sid]
        angle=math.tau*i/len(order)
        def point(radius, offset=0):
            return radius*math.cos(angle+offset),radius*math.sin(angle+offset)
        gate=sid+"_gateway"
        add(gate,s["title"],"gateway",sid,*point(10))
        if sid==origin:
            edge("trainer_root",gate)
        for j,c in enumerate(s["clusters"]):
            pre=sid+"_"+c["id"]
            # Fan four clusters across each sector; coordinates are layout hints, not collision geometry.
            off=(j-1.5)*0.085
            metrics=c["metrics"]
            entry=pre+"_entry"
            add(entry,c["title"],"entry",sid,*point(25,off),[effect(metrics[0],"entry")])
            edge(gate,entry)
            for route in range(2):
                last=entry
                for k in range(4):
                    kind="notable" if k==3 else "minor"
                    metric=metrics[2+route] if k==3 else metrics[(k+route)%2]
                    nid=pre+("_a_" if route==0 else "_b_")+str(k+1)
                    add(nid,c["title"]+" "+("A" if route==0 else "B")+str(k+1),kind,sid,
                        *point(34+k*9,off+(-0.025 if route==0 else 0.025)),[effect(metric,kind)])
                    edge(last,nid)
                    last=nid
                edge(last,pre+"_mastery")
            add(pre+"_mastery",c["title"]+" Mastery","mastery",sid,*point(72,off),
                [effect(metrics[2],"mastery"),effect(metrics[3],"mastery")])
        key=sid+"_keystone"
        add(key,s["keystone"]["title"],"keystone",sid,*point(89),s["keystone"]["effects"])
        for c in s["clusters"]:
            edge(sid+"_"+c["id"]+"_mastery",key)
        bridge=sid+"_bridge"
        next_sid=order[(i+1)%len(order)]
        add(bridge,"Path to "+sectors[next_sid]["title"],"bridge",sid,*point(79,math.pi/len(order)))
        edge(sid+"_c4_mastery",bridge)
        edge(bridge,next_sid+"_c1_mastery")
    for perk in spec["affection"]["additional_perk_unlocks"]:
        nodes[perk["node"]].setdefault("perks",[]).append(perk["perk"])
    if any(a not in nodes or b not in nodes for a,b in edges):
        raise ValueError("Dangling edge")
    return {"origin":origin,"nodes":list(nodes.values()),"edges":[list(e) for e in sorted(edges)]}

def reachable(graph, allocated=None):
    allowed={n["id"] for n in graph["nodes"]} if allocated is None else set(allocated)|{"trainer_root"}
    adj={n:set() for n in allowed}
    for a,b in graph["edges"]:
        if a in allowed and b in allowed:
            adj[a].add(b)
            adj[b].add(a)
    seen={"trainer_root"}
    todo=list(seen)
    while todo:
        for other in adj[todo.pop()]-seen:
            seen.add(other)
            todo.append(other)
    return seen

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--origin",default="pokemon_master")
    args=parser.parse_args()
    print(json.dumps(build_graph(load_spec(),args.origin),ensure_ascii=False,indent=2))
if __name__=="__main__":
    main()
