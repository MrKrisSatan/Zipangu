"""Host-only references for v2. No DS integration or save engine."""
from dataclasses import dataclass, replace
import json
from pathlib import Path
D=Path(__file__).resolve().parents[1]/'data'
J=json.loads((D/'journey.json').read_text())
C=json.loads((D/'climate.json').read_text())

def gym_ace(local_badges,party_levels):
    levels=list(party_levels) # caller includes fainted, excludes eggs
    if not isinstance(local_badges,int) or not 0<=local_badges<8 or not levels or any(not isinstance(x,int) or not 1<=x<=100 for x in levels):raise ValueError('invalid gym challenge')
    return max(J['local_ace_floors'][local_badges],max(levels))

def gym_size(local_badges,party_levels):
    ace=gym_ace(local_badges,party_levels)
    return max(2+local_badges//3,6 if ace>=80 else 5 if ace>=50 else 4 if ace>=30 else 2)

def enrol(party,pc,capacity,claimed,region,starter):
    """Pure all-or-nothing reference; actual DS transaction must be separately implemented."""
    if region in claimed: raise ValueError('starter already claimed')
    if len(pc)+len(party)>capacity:raise ValueError('insufficient storage')
    if starter['level']!=5:raise ValueError('starter level')
    return ([starter],list(pc)+list(party),set(claimed)|{region})

@dataclass(frozen=True)
class Front:
    id:int; weather:str; x:int; y:int; vx:int; vy:int; radius:int; intensity:int; remaining:int

def advance(fronts,hours=1):
    """Movement/expiry reference only; seeded generation still planned."""
    if not 0<=hours<=C['max_catchup_hours']:raise ValueError('invalid horizon')
    return tuple(replace(f,x=f.x+f.vx*hours,y=f.y+f.vy*hours,remaining=f.remaining-hours) for f in fronts if f.remaining>hours)

def weather_at(fronts,cell,eligible=None,background='clear'):
    x,y=(v*C['position_units_per_cell'] for v in cell)
    active=[f for f in fronts if f.remaining>0 and (eligible is None or f.weather in eligible) and (x-f.x)**2+(y-f.y)**2<=f.radius**2]
    return min(active,key=lambda f:(-f.intensity,f.id)).weather if active else background
