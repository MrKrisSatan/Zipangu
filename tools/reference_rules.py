"""Host-side reference for proposed rules; not Nintendo DS engine code."""
import json
from pathlib import Path
DATA=Path(__file__).resolve().parents[1]/'data'
WEATHERS={w['id']:w for w in json.loads((DATA/'weather.json').read_text())}

def chip(weather,max_hp,hp,types=(),ability='',item='',suppressed=False):
    if max_hp<1 or not 0<=hp<=max_hp: raise ValueError('invalid HP')
    w=WEATHERS[weather]
    if not hp or suppressed or not w['chip_divisor'] or set(types)&set(w['immune_types']): return 0
    if ability in {'Magic Guard','Overcoat','Weatherproof'} or item=='Safety Goggles': return 0
    if (weather,ability) in {('volcanic_ash','Ash Absorption'),('pollen_storm','Pollen Absorption')}: return 0
    return min(hp,max(1,max_hp//w['chip_divisor']))

def damage_percent(weather,attack_type,suppressed=False):
    return 100 if suppressed else WEATHERS[weather]['damage_percent'].get(attack_type,100)

def weather_ball(weather,suppressed=False):
    return ('Normal',50) if suppressed or weather=='clear' else (WEATHERS[weather]['weather_ball_type'],100)

from tools.living_rules import gym_ace, gym_size
