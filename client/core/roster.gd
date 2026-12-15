extends RefCounted
## The academy partner lives in data.party. Its slot and each regional claim
## have one stable origin ID that moves between party and PC without copying.
const LEVEL := 5
const TEAM_CAPACITY := 6
const PC_CAPACITY := 1800
const TRIOS := {
	"kanto":["bulbasaur","charmander","squirtle"],
	"johto":["chikorita","cyndaquil","totodile"]
}
# Fixed training stats in the practical's order. Neutral, 10 IVs, no EVs.
# Base values checked against https://pokemondb.net/pokedex/all.
const STATS := {
	"bulbasaur":[20,10,10,12,12,10],
	"charmander":[19,10,9,11,10,12],
	"squirtle":[19,10,12,10,11,9],
	"chikorita":[20,10,12,10,12,10],
	"cyndaquil":[19,10,9,11,10,12],
	"totodile":[20,12,11,9,10,9]
}

static func fresh() -> Dictionary:
	return {"claims":{},"team":["academy"],"pc":[]}

static func valid(r: Variant) -> bool:
	if not r is Dictionary or r.size() != 3+int(r.has("caught")) or not r.get("caught",{}) is Dictionary or not r.get("claims") is Dictionary:
		return false
	if not r.get("team") is Array or not r.get("pc") is Array:
		return false
	if r.team.is_empty() or r.team.size() > TEAM_CAPACITY or r.pc.size() > PC_CAPACITY:
		return false
	if r.claims.size() > TRIOS.size() or r.team.size()+r.pc.size() != r.claims.size()+1+r.get("caught",{}).size():
		return false
	var required := {"academy":true}
	for i in r.get("caught",{}).size():
		var tag := "wild_"+str(i+1)
		if not r.caught.get(tag) is String:
			return false
		required[tag] = true
	for region in r.claims:
		if not region is String or not TRIOS.has(region):
			return false
		if not r.claims[region] is String or not TRIOS[region].has(r.claims[region]):
			return false
		required[region] = true
	for group in [r.team,r.pc]:
		for origin in group:
			if not origin is String or not required.erase(origin):
				return false
	return required.is_empty()

static func species(r: Dictionary, region: String, academy: String) -> String:
	if not valid(r):
		return ""
	return academy if region == "academy" else r.claims.get(region,r.get("caught",{}).get(region,""))

# Optional limits reserve room for other storage users. They cannot raise the caps.
static func claim(r: Dictionary, region: String, choice: String, pc_limit := PC_CAPACITY) -> bool:
	if not valid(r) or r.claims.has(region) or not TRIOS.has(region) or choice not in TRIOS[region]:
		return false
	if r.pc.size()+r.team.size() > mini(pc_limit,PC_CAPACITY):
		return false
	r.pc.append_array(r.team)
	r.team = [region]
	r.claims[region] = choice
	return true

static func deposit(r: Dictionary, region: String, pc_limit := PC_CAPACITY) -> bool:
	if not valid(r) or r.team.size() <= 1 or not r.team.has(region) or r.pc.size() >= mini(pc_limit,PC_CAPACITY):
		return false
	r.team.erase(region)
	r.pc.append(region)
	return true

static func withdraw(r: Dictionary, region: String, team_limit := TEAM_CAPACITY) -> bool:
	if not valid(r) or not r.pc.has(region) or r.team.size() >= mini(team_limit,TEAM_CAPACITY):
		return false
	r.pc.erase(region)
	r.team.append(region)
	return true
