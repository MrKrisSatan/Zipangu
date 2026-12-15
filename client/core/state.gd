extends RefCounted
## One game-thread writer. All views receive copies and submit revisioned commands.
const TABS := ["Party","Bag","Map","Weather","Dex","Academy","Contacts","Quests","Trainer","Settings"]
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
	c.source = source
	c.view_revision = revision
	c.context = context
	return c

static func walkable(p: Vector2i) -> bool:
	return p.y >= 0 and p.y < MAP.size() and p.x >= 0 and p.x < MAP[p.y].length() and MAP[p.y][p.x] in [".","="] and p != SORA and p not in STATIONS

static func valid(d: Dictionary) -> bool:
	if d.size() != 6 or typeof(d.get("reward")) != TYPE_BOOL or typeof(d.get("met")) != TYPE_BOOL:
		return false
	for k in ["x","y","found","steps"]:
		if typeof(d.get(k)) not in [TYPE_FLOAT,TYPE_INT] or d[k] < 0 or d[k] > 2147483647 or d[k] != int(d[k]):
			return false
	return walkable(Vector2i(int(d.x),int(d.y))) and d.found <= 7 and (not d.reward or (d.met and d.found == 7))

static func objective(d: Dictionary) -> String:
	if d.reward:
		return "Survey complete! You earned the Sky pin."
	if d.found == 7:
		return "Take the readings back to Sora."
	if not d.met:
		return "Talk to Sora in the blue coat."
	return "Check the three gold wind gauges."

static func weather(steps: int) -> String:
	return ["Clear", "Breeze", "Rain", "Cloud"][int(steps / 24.0) % 4]

func snapshot() -> Dictionary:
	return {"session_id":session, "revision":revision, "context":context, "tab":tab,
		"data":data.duplicate(), "message":message, "task":objective(data)}

func apply(c: Command) -> String:
	if c.session_id != session:
		return "session"
	if accepted.has(c.id):
		return "duplicate"
	if c.view_revision != revision or c.context != context:
		return "stale"
	if c.id.is_empty() or c.id.length() > 128 or c.source not in ["touch","controller","keyboard","mouse"] or not c.payload.is_empty():
		return "invalid"
	var a := c.action
	var next := data.duplicate()
	var line := ""
	if context in ["dialogue","pause"]:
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
	elif context == "field" and DIR.has(a):
		var p := Vector2i(data.x, data.y) + Vector2i(DIR[a])
		if not walkable(p):
			return "blocked"
		next.x = p.x
		next.y = p.y
		next.steps += 1
	elif context == "field" and a == "confirm":
		var p := Vector2i(data.x, data.y)
		line = "Stand beside Sora or a gold wind gauge."
		if p.distance_squared_to(SORA) <= 2:
			next.met = true
			if next.reward:
				line = "Sora   /   The Sky pin suits you. Thanks for the readings!"
			elif next.found == 7:
				next.reward = true
				line = "Sora   /   All three agree. Clear for take-off! This Sky pin is yours."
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
	if line != "":
		context = "dialogue"
		message = line
	revision += 1
	accepted[c.id] = revision
	if accepted.size() > 128:
		accepted.erase(accepted.keys()[0])
	return "ok"
