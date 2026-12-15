"""Host-only design rules; not a DS implementation."""
from tools.validate import load
STORY=load('story'); WARD=load('customisation')
SEALS=frozenset(STORY['finale']['requires_seals'])
ITEMS={x['id']:x for x in WARD['items']}
SHOPS={x['id']:x for x in WARD['shops']}
DEFAULTS=WARD['appearance_defaults']
def chapter_stage(seals):
    seals=frozenset(seals)
    if not seals <= SEALS: raise ValueError('unknown seal region')
    return max((a for a in STORY['acts'] if a['min_seals']<=len(seals)),key=lambda a:a['min_seals'])['id']
def resolve(seals,region):
    if region not in SEALS: raise ValueError('unknown region')
    before=frozenset(seals); chapter_stage(before)
    after=before|{region}
    return after,region not in before

def purchase(money,owned,shop,item,confirm=True):
    owned=frozenset(owned)
    if money<0: raise ValueError('invalid balance')
    if not confirm or shop not in SHOPS or item not in ITEMS or item in owned: return money,owned,False
    record=ITEMS[item]
    if record['unlock']!='shop' or item not in SHOPS[shop]['stock'] or money<record['price']: return money,owned,False
    return money-record['price'],owned|{item},True

def equip(current,owned,item):
    if item not in ITEMS or (item not in owned and ITEMS[item]['unlock'] != 'default'): return dict(current),False
    if ITEMS[item]['unlock']=='story_disguise': return dict(current),False
    return {**current,ITEMS[item]['slot']:item},True

def visible_slots(current,disguise=False):
    shown=dict(current)
    if disguise: shown['outfit']='rocket_uniform'
    if shown.get('outfit','outfit_none') != 'outfit_none':
        for slot in WARD['outfit_masks_slots']: shown.pop(slot,None)
    return shown
