extends RefCounted
## Each endpoint is a safe standing tile. Use Check or walk out through a gate.
const NAMES := {
	"garden":"Survey Garden","park":"Celestial Park","academy":"North Academy",
	"battle":"Celestial Stadium","shopping":"Market Street","medical":"Pokémon Centre",
	"airport":"South Airport","hall":"Founders’ Hall","male_dorms":"West Residence",
	"female_dorms":"East Residence","research":"Observatory","entertainment":"Arcade Square",
	"administration":"Civic Terrace",
	"kanto":"Pallet Town","johto":"New Bark Town",
	"kanto_route":"Viridian Trail","johto_route":"Alph Outskirts",
	"pewter":"Pewter City","violet":"Violet City"
}
# Original lab grounds for the transport prototype. The north path leads to the trail.
# Every passable tile is a public outdoor pickup. The same cells drive collision and drawing.
const LAB_LANDING := Vector2i(12,4)
const PARK_LANDING := Vector2i(8,6)
const LABS := {
	"kanto":[
		"TTTTTTTT=TTTTTTTT",
		"Tff..TTf=.#####.T",
		"T..=...f=.#####.T",
		"T..=..f.=.#####fT",
		"T..=..f.=s.P=...T",
		"T..==========..fT",
		"T..=v...=....f..T",
		"~..=..Tf=.T...f.T",
		"~~~|~~~~..ff....T",
		"~~~|~~~~~~~....fT",
		"~~~~~~~~~~~~~~~~~"
	],
	"johto":[
		"TTTTTTTT=TTTTTTTT",
		"TT..f~~T=.#####fT",
		"T..f.~~.=.#####.T",
		"T....~~.=.#####.T",
		"TfTs.~~.=..P=.s.T",
		"T....~~.=...=...T",
		"T..==||======.f.T",
		"T.v=.~~.f...=..TT",
		"T..f.~~T..f.=.f.T",
		"Tf..T~~....f....T",
		"TTTTT~~TTTTTTTTTT"
	]
}

# Paths run from each laboratory to its first gym. Keep the academy graph independent.
const TRAILS := {
	"kanto":["kanto","kanto_route","pewter"],
	"johto":["johto","johto_route","violet"]
}
# g = encounter grass, r = rock, u = ruined pillar, b = banner, # = building.
const OUTDOORS := {
	"kanto_route":[
		"TTTTTTTT=TTTTTTTT",
		"TTgggg..=.sff.TTT",
		"Tggggg..=...rrrTT",
		"Tggg..f.=.gggggTT",
		"T..=======ggggggT",
		"Trr.gggg=ggggg..T",
		"TT..gggg=ggg...rT",
		"Tggggggg=.f..rrrT",
		"Tgggggg.====sgggT",
		"TTf.....=..ggggTT",
		"TTTTTTTT=TTTTTTTT"
	],
	"johto_route":[
		"TTT~~TTT=TTTTTTTT",
		"TTf~~...=.ggggg.T",
		"Tu.~~.u.=.ggggguT",
		"T..~~...=..gggg.T",
		"T==||=======...sT",
		"Tggggggg=ggg.uu.T",
		"Tggggggg=ggg..f.T",
		"T..~~.gg=gggggggT",
		"Tu.~~..s=..gggguT",
		"TT.~~...=.f...fTT",
		"TTT~~TTT=TTTTTTTT"
	],
	"pewter":[
		"TTTTTTTTTTTTTTTTT",
		"Trrr.#######.rrrT",
		"Tr...#######...rT",
		"T.f..#######..f.T",
		"T..r.#######.r..T",
		"T..r.b.===.b.r..T",
		"T.f.=========.f.T",
		"Tr..=s.===.v=..rT",
		"Trr.=========.rrT",
		"TTrr.ff.=.ff.rrTT",
		"TTTTTTTT=TTTTTTTT"
	],
	"violet":[
		"TTTTTTTTTTTTTTTTT",
		"Tf.f.#######.f.fT",
		"T..f.#######.f..T",
		"Tff..#######..ffT",
		"T..b.#######.b..T",
		"T.s===========v.T",
		"~~~|~~~===~~~|~~~",
		"~~~|~~~===~~~|~~~",
		"T..===========..T",
		"Tf.f....=....f.fT",
		"TTTTTTTT=TTTTTTTT"
	]
}

static func region(place: String) -> String:
	for key in TRAILS:
		if place in TRAILS[key]:
			return key
	return ""

static func grass(place: String, tile: Vector2i) -> bool:
	return OUTDOORS.has(place) and lab_tile(place,tile.x,tile.y) == "g"

static func lab_tile(place: String, x: int, y: int) -> String:
	if x < 0 or x > 16 or y < 0 or y > 10:
		return ""
	if OUTDOORS.has(place):
		return OUTDOORS[place][y][x]
	return LABS[place][y][x]

const DESK := Vector2i(12,4)
const PORTS := {
	"north":Vector2i(8,0),"east":Vector2i(16,6),"south":Vector2i(8,10),
	"west":Vector2i(0,6),"annex":Vector2i(3,0),"door":DESK
}
const OUT := {"north":"up","east":"right","south":"down","west":"left","annex":"up","door":"up"}
const LINKS := [
	["garden","south","park","annex"],
	["park","north","academy","south"],
	["park","east","shopping","west"],
	["park","south","airport","north"],
	["park","west","battle","east"],
	["academy","door","hall","south"],
	["academy","west","male_dorms","east"],
	["academy","east","female_dorms","west"],
	["male_dorms","south","battle","north"],
	["female_dorms","south","shopping","north"],
	["battle","south","medical","north"],
	["shopping","south","entertainment","north"],
	["medical","east","airport","west"],
	["entertainment","west","airport","east"],
	["medical","west","research","east"],
	["entertainment","east","administration","west"]
]
const SIGNS := {
	"kanto_route":"The path runs north to Pewter City. Wild Pokémon shelter in the tall grass.",
	"johto_route":"Beyond these ruins lies Violet City. Search the grass for wild Pokémon.",
	"pewter":"Pewter City Gym   /   Rock",
	"violet":"Violet City Gym   /   Flying",
	"kanto":"Professor Oak is by the lab. Use Pokégear → Contacts for the return flight.",
	"johto":"Professor Elm is by the lab. Use Pokégear → Contacts for the return flight.",
	"park":"Four streams meet at the fountain. The north steps lead to the academy.",
	"academy":"The open door leads to Founders’ Hall. Both residence courtyards are public.",
	"hall":"Welcome to Founders’ Hall. Every house shares this room.",
	"battle":"Dyanari is waiting on the practice court.",
	"shopping":"Check the striped awning for the Storm coat. Your garden purchases count here.",
	"medical":"We restore HP and move PP for free. The observatory lies west.",
	"airport":"Public terminal under construction. Professor flights will leave from Celestial Park.",
	"male_dorms":"West courtyard. Please respect the privacy of residents. The stadium is south.",
	"female_dorms":"East courtyard. The market is south. Private rooms are for residents.",
	"research":"The observatory tracks storms above Aetheris. Head east for the Pokémon Centre.",
	"entertainment":"The arcade lights mark the way to Civic Terrace in the east.",
	"administration":"Registration office. Use the Academy tab to review your trainer record."
}

static func gates(place: String) -> Dictionary:
	var result := {}
	var origin := region(place)
	if origin != "":
		var route: Array = TRAILS[origin]
		var index := route.find(place)
		if index > 0:
			result[PORTS.south] = {"name":route[index-1],"arrival":PORTS.north,"port":"south"}
		if index+1 < route.size():
			result[PORTS.north] = {"name":route[index+1],"arrival":PORTS.south,"port":"north"}
		return result
	for link in LINKS:
		for i in [0,2]:
			if link[i] == place:
				var port: String = link[i+1]
				result[PORTS[port]] = {"name":link[2-i],"arrival":PORTS[link[3-i]],"port":port}
	return result

static func crossing(place: String, p: Vector2i, action: String) -> bool:
	var gate: Dictionary = gates(place).get(p,{})
	return not gate.is_empty() and (action == "confirm" or action == OUT[gate.port])

static func walkable(place: String, p: Vector2i) -> bool:
	if LABS.has(place) or OUTDOORS.has(place):
		return lab_tile(place,p.x,p.y) in [".","f","=","|","g"]
	if p.x < 1 or p.x > 15 or p.y < 1 or p.y > 9:
		return gates(place).has(p)
	if place == "park" and p.x in [7,8,9] and p.y in [3,4]:
		return false
	if place == "airport" and p.x in [2,3,4,5,6] and p.y in [2,3,4]:
		return false
	if p.y in [1,2,3] and p.x in [11,12,13]:
		return false
	return p not in [Vector2i(2,3),Vector2i(3,8),Vector2i(14,8)]

static func inspect(place: String, p: Vector2i, d: Dictionary) -> String:
	if place == "airport" and p.x <= 6 and p.y <= 5:
		return "The island shuttle is parked for servicing. Its next public flight has yet to be scheduled."
	if place == "hall" and d.has("identity"):
		return "Welcome, %s of %s House. The four banners hang here together." % [d.profile.name,d.identity.house.capitalize()]
	if place == "park" and p.distance_squared_to(Vector2i(8,4)) <= 4:
		return "A plaque reads, “Four houses, one sky.” Cool spray drifts across the path."
	return SIGNS[place]

static func directions(place: String) -> String:
	var lines := PackedStringArray()
	var exits := gates(place)
	for gate in exits.values():
		var direction: String = {"north":"N","south":"S","east":"E","west":"W","annex":"NW","door":"Door"}[gate.port]
		lines.append(direction+"   "+NAMES[gate.name])
	if LABS.has(place):
		lines.append("Check   ·   Professor Oak" if place == "kanto" else "Check   ·   Professor Elm")
	elif place in ["pewter","violet"]:
		lines.append("Check   ·   Rock Gym" if place == "pewter" else "Check   ·   Flying Gym")
	elif OUTDOORS.has(place):
		lines.append("Tall grass   ·   Wild Pokémon")
	if region(place) != "":
		lines.append("Pokégear → Contacts to fly back")
	return "\n".join(lines)
