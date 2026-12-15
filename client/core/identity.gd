extends RefCounted
## Field Lab v1. Optional Sora journal modifiers, in percentage points.
## Report uses research and competitive standing. Workshop uses fieldwork and faculty trust.
const HOUSES := {
	"victini":["Victini","Victory through courage","Competitive standing","Less time for research",[-10,10,0,0]],
	"darkrai":["Darkrai","Power through knowledge","Investigative fieldwork","Faculty scrutiny",[0,0,10,-10]],
	"celebi":["Celebi","Wisdom through harmony","Research experience","Lower competitive prestige",[15,-10,0,0]],
	"hoopa":["Hoopa","Freedom above all","Expedition experience","Lower faculty trust",[0,0,10,-10]]
}
const BACKGROUNDS := {
	"professor_assistant":["Professor’s Assistant","Research contacts","High faculty expectations",[15,0,0,-10]],
	"scholarship_student":["Scholarship Student","Academic practice","Grade pressure",[10,0,0,-5]],
	"former_rocket_recruit":["Former Rocket Recruit","Inside knowledge","Official distrust",[0,0,10,-15]],
	"breeder_child":["Breeder’s Child","Field care experience","Lower competitive standing",[0,-10,10,0]],
	"ranger_cadet":["Ranger Cadet","Tracking practice","Conservation duties",[-5,0,15,0]],
	"gym_leader_descendant":["Gym Leader’s Descendant","Competitive contacts","Public scrutiny",[0,15,0,-10]],
	"travelling_performer":["Travelling Performer","Performance skills","Less academic experience",[-10,10,0,0]],
	"ordinary_student":["Ordinary Student","Flexible field practice","No specialist contacts",[-5,0,5,0]],
	"wealthy_heir":["Wealthy Heir","Access to equipment","Peer resentment",[0,-10,10,0]],
	"orphan":["Orphan","Independent fieldcraft","Limited research funds",[-10,0,10,0]],
	"fishing_village_native":["Fishing Village Native","Aquatic research","Few city contacts",[10,-5,0,0]],
	"temple_acolyte":["Temple Acolyte","Shrine knowledge","Fewer free field days",[10,0,-5,0]],
	"former_delinquent":["Former Delinquent","Informal contacts","Disciplinary record",[0,0,10,-15]],
	"rescue_volunteer":["Pokémon Rescue Volunteer","Care experience","On-call commitments",[-5,0,10,0]],
	"foreign_exchange_student":["Foreign Exchange Student","Cultural knowledge","Unfamiliar institutions",[10,0,0,-5]],
	"academy_legacy":["Academy Legacy","Faculty connections","Family comparisons",[0,-10,0,10]]
}
const AIMS := {
	"pokemon_master":["Pokémon Master","Battle experience","Higher competitive stakes"],
	"ranger":["Ranger","Tracking","Habitat protection duties"],
	"professor":["Professor","Research experience","Extra assignments"],
	"breeder":["Breeder","Faster hatching","Nursery duties"],
	"coordinator":["Coordinator","Contest results","Preparation expenses"],
	"archaeologist":["Archaeologist","Excavation rewards","Expedition costs"],
	"medic":["Medic","Field healing","Rescue commitments"],
	"detective":["Detective","Investigation","Criminal suspicion"],
	"ace_trainer":["Ace Trainer","Efficient training","Frequent challenges"],
	"naturalist":["Naturalist","Observation","Ecological accountability"],
	"merchant":["Merchant","Trading margins","Licence fees"],
	"mystic":["Mystic","Spiritual research","Scientific scepticism"],
	"engineer":["Engineer","Crafting and repair","Costly materials"],
	"historian":["Historian","Ancient languages","Lengthy assignments"],
	"adventurer":["Adventurer","Expedition rewards","Lower formal prestige"],
	"strategist":["Strategist","Detailed scouting","Costlier upset losses"]
}
const TABLES := [HOUSES,BACKGROUNDS,AIMS]
const FIELDS := ["house","background","aim"]
const EVENTS := ["report","workshop"]
const METRICS := ["Research","Standing","Fieldwork","Trust"]

static func valid(id: Variant, reward: bool) -> bool:
	if not id is Dictionary or id.size() != 4:
		return false
	for i in FIELDS.size():
		var key = id.get(FIELDS[i])
		if not key is String or not TABLES[i].has(key):
			return false
	return id.get("entry") == "" or (reward and id.get("entry") in EVENTS)

static func start() -> Dictionary:
	return {"house":"victini","background":"ordinary_student","aim":"pokemon_master","entry":""}

static func adjust(base: int, percent: int) -> int:
	return maxi(0,roundi(base*(100+clampi(percent,-25,30))/100.0))

static func rates(id: Dictionary) -> Array:
	var totals := []
	for i in 4:
		totals.append(clampi(HOUSES[id.house][-1][i]+BACKGROUNDS[id.background][-1][i],-25,30))
	return totals

static func award(id: Dictionary) -> Array:
	if id.entry not in EVENTS:
		return []
	var i := EVENTS.find(id.entry)*2
	var mods := rates(id)
	return [adjust(100,mods[i]),adjust(100,mods[i+1])]

static func result(id: Dictionary) -> String:
	var points := award(id)
	if points.is_empty():
		return ""
	var i := EVENTS.find(id.entry)*2
	return "%s %d   ·   %s %d" % [METRICS[i],points[0],METRICS[i+1],points[1]]
