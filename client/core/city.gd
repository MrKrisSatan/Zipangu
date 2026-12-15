extends RefCounted
## Each endpoint is a safe standing tile. Use Check or walk out through a gate.
const NAMES := {
	"garden":"Survey Garden","park":"Celestial Park","academy":"North Academy",
	"battle":"Celestial Stadium","shopping":"Market Street","medical":"Pokémon Centre",
	"airport":"South Airport","hall":"Founders’ Hall","male_dorms":"West Residence",
	"female_dorms":"East Residence","research":"Observatory","entertainment":"Arcade Square",
	"administration":"Civic Terrace"
}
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
	"park":"Four streams meet at the fountain. The north steps lead to the academy.",
	"academy":"The open door leads to Founders’ Hall. Both residence courtyards are public.",
	"hall":"Welcome to Founders’ Hall. Every house shares this room.",
	"battle":"The stadium is setting up its practice courts. Come back for the first match.",
	"shopping":"Check the striped awning for the Storm coat. Your garden purchases count here.",
	"medical":"The Pokémon Centre is preparing its wards. The observatory lies west.",
	"airport":"Public terminal under construction. Professor flights will leave from Celestial Park.",
	"male_dorms":"West courtyard. Please respect the privacy of residents. The stadium is south.",
	"female_dorms":"East courtyard. The market is south. Private rooms are for residents.",
	"research":"The observatory tracks storms above Aetheris. Head east for the Pokémon Centre.",
	"entertainment":"The arcade lights mark the way to Civic Terrace in the east.",
	"administration":"Registration office. Use the Academy tab to review your trainer record."
}

static func gates(place: String) -> Dictionary:
	var result := {}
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
	return "\n".join(lines)
