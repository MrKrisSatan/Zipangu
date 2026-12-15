"""Pure host design reference. No DS implementation or persistence claim."""
from dataclasses import dataclass, replace
from tools.validate import load
A=load('academy'); S=load('social'); GYMS=frozenset(g['id'] for g in load('gyms'))
@dataclass(frozen=True)
class School:
    badges: tuple=()
    completed: int=0
    calls_ack: int=0
    tools: frozenset=frozenset()
    rewards: tuple=()

def academy_start(claimed,choice):
    if claimed or choice not in A['starter_options']: raise ValueError('invalid starter claim')
    return True, {'species':choice,'level':5}

def award_badge(state,gym):
    if gym not in GYMS: raise ValueError('unknown gym')
    if gym in state.badges: return state
    if state.completed != len(state.badges): raise ValueError('attend required class')
    return replace(state,badges=state.badges+(gym,))

def pending(state):
    return A['lessons'][state.completed] if state.completed<len(state.badges) else None

def acknowledge_call(state,safe_field):
    if not safe_field or state.calls_ack>=len(state.badges): return state
    return replace(state,calls_ack=state.calls_ack+1)

def attend(state,lesson_id,passed,grant_available=True):
    lesson=pending(state)
    if lesson is None or lesson['id']!=lesson_id or not passed or not grant_available: return state
    reward=lesson['reward']; tools=state.tools
    if reward['kind']=='key_item':tools=tools|{reward['action']}
    return replace(state,completed=state.completed+1,tools=tools,rewards=state.rewards+(lesson_id,))

def can_traverse(state,action,story_gate=True,discovered=True):
    return action in state.tools and story_gate and (action!='fly' or discovered)

def bond_rank(xp):
    if xp<0: raise ValueError('invalid XP')
    return max(i for i,n in enumerate(S['xp_thresholds']) if xp>=n)

def bond_event(xp,ledger,event_id,points):
    if not event_id or not 0<=points<=5 or xp<0: raise ValueError('invalid event')
    ledger=frozenset(ledger)
    if event_id in ledger:return xp,ledger
    return min(S['xp_thresholds'][-1],xp+points),ledger|{event_id}

def next_bond_scene(xp,seen_ranks):
    return next((i for i in range(1,bond_rank(xp)+1) if i not in seen_ranks),None)
