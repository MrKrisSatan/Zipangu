"""Host-only rival design reference; not DS engine code."""
from tools.validate import load
RIVAL=load('rival')
REGIONS=frozenset(RIVAL['regional_encounters'])
STAGES=tuple((s['id'],s['min_seals']) for s in RIVAL['stage_thresholds'])
def next_scene(seals,seen):
    seals=set(seals); seen=set(seen)
    if not seals<=REGIONS or not seen<={s for s,_ in STAGES}: raise ValueError('invalid story state')
    return next((s for s,n in STAGES if n<=len(seals) and s not in seen),None)
def relationship_choice(score,ledger,scene,choice):
    if choice not in RIVAL['relationship']['choices'] or not -3<=score<=3 or not scene: raise ValueError('invalid choice')
    ledger=frozenset(ledger)
    if scene in ledger: return score,ledger
    return max(-3,min(3,score+RIVAL['relationship']['choices'][choice])),ledger|{scene}
def rival_battle(local_badges,party_levels,intro=False,bond_seen=False):
    # caller supplies all non-egg levels, including fainted Pokémon
    if not 0<=local_badges<=8 or not party_levels or any(not 1<=n<=100 for n in party_levels): raise ValueError('invalid party/badges')
    ace=max(max(party_levels),5 if intro else RIVAL['battle']['min_ace_by_local_badges'][local_badges])
    size=1 if intro else max(s for threshold,s in RIVAL['battle']['team_size_by_ace'] if ace>=threshold)
    from tools.eclipse_rules import roster_size_limit
    return ace,roster_size_limit(size,ace,bond_seen)
def finale_available(seals): return set(seals)==REGIONS
