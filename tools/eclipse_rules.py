"""Host design reference only; not DS encounter or battle code."""
from tools.validate import load
ECLIPSE = load('eclipse')
RIVAL = load('rival')
def encounter_chance(encounter, weather):
    return encounter['weather_bonus_percent'] if weather in encounter['bonus_weather'] else encounter['chance_percent']
def mew_eligible(ace, bond_seen):
    return bool(bond_seen and ace >= RIVAL['mew']['minimum_ace_level'])
def roster_size_limit(requested, ace, bond_seen):
    return min(requested, 6 if mew_eligible(ace,bond_seen) else 5)
