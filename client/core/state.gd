extends RefCounted
## One game-thread writer. All views receive copies and submit revisioned commands.
const TABS := ["Party","Bag","Map","Weather","Dex","Academy","Contacts","Quests","Trainer","Settings"]
const GENDERS := ["Boy", "Girl", "Non-binary", "Prefer not to say"]
const OUTFITS := {"academy_uniform":"School uniform", "survey_jacket":"Survey jacket", "raincoat":"Storm coat"}
const SHOP := Vector2i(8,3)
const PRICE := 2400
const Identity = preload("res://core/identity.gd")
var draft := {}
var page := 0
var activity := 0
const Trial = preload("res://core/practical.gd")
var practice := {}
const City = preload("res://core/city.gd")
const Town = preload("res://platform/town.gd")
var grid := PackedByteArray()
var study := Vector2i(16,16)
var pending_sale := false
const DIR := {"left":Vector2i.LEFT, "right":Vector2i.RIGHT, "up":Vector2i.UP, "down":Vector2i.DOWN}
const STATIONS := [Vector2i(3,3), Vector2i(13,4), Vector2i(10,9)]
const SORA := Vector2i(7,5)
const MAP := [
	"    TTTTTTTTT    ",
	"  TTT..HHH..TTT  ",
	" TT....HHH....TT ",
	" T......=......T ",
	"T..======.....T.T",
	"T..=....======..T",
	"T..=....=....=..T",
	"T.~~~...=....=.T ",
	" T~~~...======.T ",
	" TT....T......T  ",
	"   TTT...TTTTT   ",
]
var session := Crypto.new().generate_random_bytes(16).hex_encode()
var revision := 0
var nonce := 0
var data := {"x":8, "y":6, "steps":0, "found":0, "reward":false, "met":false}
var context := "field"
var tab := 7
var message := ""
var accepted := {}
var persist := Callable()

class Command:
	var id: String
	var session_id: String
	var view_revision: int
	var context: String
	var action: String
	var source: String
	var payload: Dictionary = {}

func command(action: String, source: String) -> Command:
	nonce += 1
	var c := Command.new()
	c.session_id = session
	c.id = session + "-" + str(nonce)
	c.action = action
	if action == "confirm" and not practice.is_empty():
		c.action = Trial.options(practice)[practice.cursor].id
	c.source = source
	c.view_revision = revision
	c.context = context
	return c

static func walkable(p: Vector2i) -> bool:
	return p.y >= 0 and p.y < MAP.size() and p.x >= 0 and p.x < MAP[p.y].length() and MAP[p.y][p.x] in [".","="] and p != SORA and p not in STATIONS

static func can_stand(place: String, p: Vector2i) -> bool:
	return walkable(p) if place == "garden" else City.walkable(place,p)

static func at_counter(place: String, p: Vector2i) -> bool:
	return (place == "garden" and p.distance_squared_to(SHOP) <= 1) or (place == "shopping" and p == City.DESK)

static func valid_name(value: Variant) -> bool:
	if not value is String or value.length() < 1 or value.length() > 14 or value != value.strip_edges():
		return false
	for ch in value:
		if ch.unicode_at(0) < 32 or ch.unicode_at(0) in [127,8232,8233]:
			return false
	return true

static func clothes(d: Dictionary) -> Array:
	var list := ["academy_uniform"]
	if d.reward:
		list.append("survey_jacket")
	if d.has("profile") and d.profile.coat:
		list.append("raincoat")
	return list

static func valid(d: Dictionary) -> bool:
	if d.has("profile"):
		var profile = d.profile
		if not profile is Dictionary or profile.size() != 5 or not valid_name(profile.get("name")):
			return false
		if profile.get("gender") not in GENDERS or typeof(profile.get("coat")) != TYPE_BOOL:
			return false
		if typeof(d.get("reward")) != TYPE_BOOL or profile.get("outfit") not in clothes(d):
			return false
		if profile.get("funds") != (3000 - PRICE if profile.coat else 3000):
			return false
	if typeof(d.get("reward")) != TYPE_BOOL or typeof(d.get("met")) != TYPE_BOOL:
		return false
	if d.has("identity") and (not d.has("profile") or not Identity.valid(d.identity,d.reward)):
		return false
	if d.has("district") and (not d.has("profile") or not d.district is String or not City.NAMES.has(d.district)):
		return false
	if d.has("party") and (not d.has("identity") or not d.has("district") or not Trial.valid(d.party)):
		return false
	if d.size() != 6+int(d.has("profile"))+int(d.has("identity"))+int(d.has("district"))+int(d.has("party")):
		return false
	for k in ["x","y","found","steps"]:
		if typeof(d.get(k)) not in [TYPE_FLOAT,TYPE_INT] or d[k] < 0 or d[k] > 2147483647 or d[k] != int(d[k]):
			return false
	return can_stand(d.get("district","garden"),Vector2i(int(d.x),int(d.y))) and d.found <= 7 and (not d.reward or (d.met and d.found == 7))

static func objective(d: Dictionary) -> String:
	if d.has("party") and d.party.practical == "pending":
		return "Meet Dyanari at Celestial Stadium."
	if d.reward:
		return "Survey complete! You earned the Sky pin."
	if d.found == 7:
		return "Take the readings back to Sora."
	if not d.met:
		return "Talk to Sora in the blue coat."
	return "Check the three gold wind gauges."

static func weather(steps: int) -> String:
	return ["Clear", "Breeze", "Rain", "Cloud"][int(steps / 24.0) % 4]

func academy_summary() -> String:
	if not data.has("identity"):
		return ""
	var id: Dictionary = data.identity
	var note := Identity.result(id)
	if note == "":
		note = "Confirm for Sora’s journal" if data.reward else "Finish Sora’s survey"
	return "%s   ·   %s\n%s   ·   %s" % [Identity.HOUSES[id.house][0],
		Identity.BACKGROUNDS[id.background][0],Identity.AIMS[id.aim][0],note]

func snapshot() -> Dictionary:
	var place: String = data.get("district","garden")
	var route := ""
	var point := Vector2i(data.x,data.y)
	var gates := City.gates(place)
	if gates.has(point):
		route = "Check   ›   "+City.NAMES[gates[point].name]
	if place == "garden" and point == Vector2i(8,9):
		route = "▼   Celestial Park"
	if place == "shopping" and point == City.DESK:
		route = "Check   ›   Outfit counter"
	if route == "" and place in ["hall","battle","medical"]:
		route = {"hall":"Check   ›   Orientation","battle":"Check   ›   Practical","medical":"Check   ›   Restore HP and PP"}[place]
	return {"practice":Trial.view(practice),"session_id":session, "revision":revision, "context":context, "tab":tab,
		"location":City.NAMES[place],"route":route,"directions":City.directions(place),
		"academy":academy_summary(),"draft":draft.duplicate(true),"page":page,"activity":activity,
		"grid_ready":grid.size() == 2048, "study_x":study.x,"study_y":study.y,
		"data":data.duplicate(true), "sale":pending_sale, "message":message, "task":objective(data) if place == "garden" or (data.has("party") and data.party.practical == "pending") else "Open Map for walking routes."}

func apply(c: Command) -> String:
	if c.session_id != session:
		return "session"
	if accepted.has(c.id):
		return "duplicate"
	if c.view_revision != revision or c.context != context:
		return "stale"
	if c.id.is_empty() or c.id.length() > 128 or c.source not in ["touch","controller","keyboard","mouse"] or (not c.payload.is_empty() and c.action != "register"):
		return "invalid"
	var a := c.action
	var next := data.duplicate(true)
	var line := ""
	var place: String = data.get("district","garden")
	var here := Vector2i(data.x,data.y)
	var scene := practice.duplicate(true)
	if not practice.is_empty():
		if not Trial.navigate(scene,a,next):
			return "invalid"
		if context == "pledge" and scene.is_empty() and next.has("party"):
			line = "%s joined you! Take two Potions and a Pokédex. Meet Dyanari at Celestial Stadium." % next.party.starter.capitalize()
	elif context == "admission":
		if a == "back" and page > 0:
			page -= 1
		elif a in ["gear","pause","back"]:
			draft.clear()
			page = 0
			context = "field"
		elif a == "confirm":
			if page < 3:
				page += 1
			else:
				next.identity = draft.duplicate(true)
		elif page < 3 and (a in ["previous","next"] or DIR.has(a)):
			var key: String = Identity.FIELDS[page]
			var options: Array = Identity.TABLES[page].keys()
			var delta := -1 if a in ["left","up","previous"] else 1
			draft[key] = options[posmod(options.find(draft[key])+delta,options.size())]
		else:
			return "invalid"
	elif context == "journal":
		if a in ["gear","pause","back"]:
			context = "field"
		elif a in ["previous","next"] or DIR.has(a):
			activity = 1-activity
		elif a == "confirm":
			next.identity.entry = Identity.EVENTS[activity]
		else:
			return "invalid"
	elif context == "menu" and tab == 5 and a == "confirm" and data.has("profile"):
		if not data.has("identity"):
			draft = Identity.start()
			page = 0
			context = "admission"
		elif data.reward and data.identity.entry == "":
			activity = 0
			context = "journal"
		else:
			context = "field"
	elif context == "study":
		if a in ["back","gear","pause","confirm"]:
			context = "field"
		elif DIR.has(a):
			var destination := study + Vector2i(DIR[a])
			if not Town.permits(grid,destination):
				return "blocked"
			study = destination
		else:
			return "invalid"
	elif context == "menu" and tab == 2 and place == "garden" and a == "confirm" and grid.size() == 2048:
		var spawn := Vector2i(16,16)
		if not data.has("profile") or not Town.permits(grid,spawn):
			return "invalid"
		study = spawn
		context = "study"
	elif a == "register":
		if context != "field" or data.has("profile") or c.payload.size() != 2:
			return "invalid"
		if not valid_name(c.payload.get("name")) or c.payload.get("gender") not in GENDERS:
			return "invalid"
		next.profile = {"name":c.payload.name,"gender":c.payload.gender,"outfit":"academy_uniform","funds":3000,"coat":false}
	elif pending_sale:
		if a not in ["confirm","back"]:
			return "invalid"
		if a == "confirm":
			if next.profile.coat or next.profile.funds < PRICE or not at_counter(place,here):
				return "invalid"
			next.profile.funds -= PRICE
			next.profile.coat = true
			next.profile.outfit = "raincoat"
			line = "Storm coat equipped. Change clothes on your Trainer card."
	elif context == "menu" and tab == 8 and a in ["confirm","change"] and next.has("profile"):
		var owned := clothes(next)
		next.profile.outfit = owned[(owned.find(next.profile.outfit)+1) % owned.size()]
	elif context in ["dialogue","pause"]:
		if a not in ["confirm","back","pause"]:
			return "invalid"
		context = "field"
		message = ""
	elif a in ["back","gear","pause"]:
		if context == "menu":
			context = "field"
		elif a == "gear":
			context = "menu"
		else:
			context = "pause"
	elif a in TABS:
		tab = TABS.find(a)
		context = "menu"
	elif a in ["previous","next"] or (context == "menu" and DIR.has(a)):
		tab = posmod(tab + (-1 if a in ["left","up","previous"] else 1), TABS.size())
		context = "menu"
	elif context == "menu" and a == "confirm":
		context = "field"
	elif context == "field" and data.has("profile") and City.crossing(place,here,a):
		var gate: Dictionary = City.gates(place)[here]
		next.district = gate.name
		next.x = gate.arrival.x
		next.y = gate.arrival.y
		next.steps += 1
	elif context == "field" and DIR.has(a):
		var p := here + Vector2i(DIR[a])
		if not can_stand(place,p):
			return "blocked"
		next.x = p.x
		next.y = p.y
		next.steps += 1
	elif context == "field" and a == "confirm" and data.has("profile") and at_counter(place,here):
		if next.profile.coat:
			line = "Campus shop   /   You own the Storm coat. Change outfits on your Trainer card."
		else:
			pending_sale = true
			line = "Campus shop   /   Buy a Storm coat for ₽2,400? You have ₽3,000."
	elif context == "field" and a == "confirm" and place == "hall" and not data.has("party"):
		if data.has("identity"):
			scene = Trial.start("starter")
		else:
			line = "Professor Aster   /   Use Pokégear → Academy to enrol, then come back to choose a partner."
	elif context == "field" and a == "confirm" and place == "battle":
		if not data.has("party"):
			line = "Dyanari   /   Your partner is waiting at Founders’ Hall. Look inside the North Academy."
		elif data.party.hp == 0:
			line = "Dyanari   /   Let your partner rest. The Pokémon Centre is just south of here."
		else:
			scene = Trial.start("challenge",data.party)
	elif context == "field" and a == "confirm" and place == "medical":
		if data.has("party"):
			Trial.heal(next.party)
			line = "Pokémon Centre   /   Your %s is rested. HP and move PP are full." % data.party.starter.capitalize()
		else:
			line = "Pokémon Centre   /   We’ll look after your partner for free after orientation."
	elif context == "field" and a == "confirm" and place != "garden":
		line = City.inspect(place,here,data)
	elif context == "field" and a == "confirm":
		var p := here
		line = "Stand beside Sora or a gold wind gauge."
		if p.distance_squared_to(SORA) <= 2:
			next.met = true
			if next.reward:
				line = "Sora   /   The Sky pin suits you. Thanks for the readings!"
			elif next.found == 7:
				next.reward = true
				line = "Sora   /   Clear for take-off! Take this Sky pin and survey jacket. Check your Trainer card."
			else:
				line = "Sora   /   The winds have turned. Check all three gold gauges, then come back."
		for i in STATIONS.size():
			if p.distance_squared_to(STATIONS[i]) <= 2:
				next.found |= 1 << i
				line = "Gauge %d   /   %s. Reading logged." % [i+1, weather(next.steps)]
	else:
		return "invalid"
	if next != data:
		if not valid(next):
			return "invalid"
		if persist.is_valid() and not persist.call(next):
			return "storage"
		data = next
		if context in ["admission","journal"]:
			draft.clear()
			page = 0
			context = "field" if context == "admission" else "menu"
	if not practice.is_empty() or not scene.is_empty():
		practice = scene
		context = scene.get("stage","field")
	if pending_sale and context == "dialogue":
		pending_sale = false
		context = "field"
		message = ""
	if line != "":
		context = "dialogue"
		message = line
	revision += 1
	accepted[c.id] = revision
	if accepted.size() > 128:
		accepted.erase(accepted.keys()[0])
	return "ok"
