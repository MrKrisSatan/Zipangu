"""Validate starter design manifests. Passing is not native client implementation evidence."""
import json, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def load(name): return json.loads((ROOT/'data'/f'{name}.json').read_text())
def validate():
    errors=[]
    def check(condition,message):
        if not condition: errors.append(message)
    types=load('types'); req=load('requirements'); wx=load('weather'); world=load('world'); gyms=load('gyms'); fakemon=load('fakemon')
    check(len(set(types))==len(types)==req['standard_types'],'type count')
    wids={w['id'] for w in wx}; check(len(wids)==len(wx)==22,'weather count/IDs')
    check(sum(w['category']=='custom' for w in wx)==12,'custom weather count')
    for w in wx:
        check(w['weather_ball_type'] in types and set(w['immune_types'])<=set(types) and set(w['damage_percent'])<=set(types),f"weather types: {w['id']}")
        check(w['chip_divisor'] in (0,16),f"chip divisor: {w['id']}")
        check(all(0<=v<=200 for v in w['damage_percent'].values()),f"damage values: {w['id']}")
        if w['extender']: check(w['extended_duration']==8,f"extender: {w['id']}")
    regions=world['regions']; ids={r['id'] for r in regions}; check(len(ids)==len(regions)==req['regions'],'region count/IDs')
    check(sum(r['origin']=='original' for r in regions)==4,'four original regions')
    for r in regions:
        check(sum(r['weather_weights'].values())==100 and set(r['weather_weights'])<=wids and all(v>=0 for v in r['weather_weights'].values()),f"weather profile: {r['id']}")
        check(len(set(r['starter_options']))==3,f"starter options: {r['id']}")
        check(len([g for g in gyms if g['region']==r['id']])==8,f"gym count: {r['id']}")
    graph={r:set() for r in ids}; zero={r:set() for r in ids}
    for edge in world['links']:
        a,b=edge['a'],edge['b']; check(a in ids and b in ids and a!=b,'invalid link')
        if a not in ids or b not in ids: continue
        check(edge['bidirectional'],'one-way link'); graph[a].add(b); graph[b].add(a)
        if edge['zero_badge_access']: zero[a].add(b); zero[b].add(a)
    for start in ids:
        seen={start}; todo=[start]
        while todo:
            for other in graph[todo.pop()]-seen: seen.add(other); todo.append(other)
        check(seen==ids,f'disconnected region: {start}'); check(bool(zero[start]),f'no zero-badge exit: {start}')
    check(len({g['id'] for g in gyms})==len(gyms)==req['gyms'],'gym count/IDs')
    check({g['global_bit'] for g in gyms}==set(range(80)),'badge bit allocation')
    for g in gyms: check(g['region'] in ids and g['type'] in types and 1<=g['local_badge']<=8,f"gym references: {g['id']}")
    for r in ids: check({g['local_badge'] for g in gyms if g['region']==r}==set(range(1,9)),f'local badge numbering: {r}')
    check(len({f['id'] for f in fakemon})==len(fakemon)==req['initial_fakemon_concepts'],'Fakemon IDs/count')
    for f in fakemon:
        check(f['id'].startswith('zip:') and set(f['types'])<=set(types) and f['habitat'] in ids and len(f['stats'])==6 and all(1<=v<=255 for v in f['stats']),f"Fakemon: {f['id']}")
        check(f['status']=='planned' and f['assets']=='missing',f"concept status: {f['id']}")
    return errors
if __name__=='__main__':
    errors=validate()
    if errors: print('\n'.join(errors)); sys.exit(1)
    print('PASS: 10 regions, 80 gym IDs, connected travel graph, 22 weather states, 18 types, 4 proposed Fakemon. Design data only.')
