extends RefCounted
## Field Lab progression. Only visited outdoor laboratories grant landmark XP.
const Trial = preload("res://core/practical.gd")
const Identity = preload("res://core/identity.gd")
const LANDMARK_XP := 70
const XP := [0,100,212,337,475]
const BONUS_BP := 100
const CAP_BP := 7500
const PICNIC_GAIN := 20
# Only paths with a working entry effect are available in this slice.
const PATHS := {
	"pokemon_master":["c2","Bond of Champions"],
	"breeder":["c3","Trust and Care"],
	"medic":["c2","Rehabilitation"],
	"ace_trainer":["c4","Battle Bond"],
	"strategist":["c4","Partner Tactics"]
}

static func entry(origin: String) -> String:
	return origin+"_"+PATHS[origin][0]+"_entry"

static func fresh(d: Dictionary) -> Dictionary:
	var visits: Dictionary = d.get("journey",{}).get("visits",{})
	var events := []
	for region in ["kanto","johto"]:
		if visits.has(region):
			events.append("first_landmark/"+region+"_professor_lab_exterior")
	var xp := events.size()*LANDMARK_XP
	var earned := ["orientation"]
	for i in range(1,XP.size()):
		if xp >= XP[i]:
			earned.append("trainer_level_"+str(i+1))
	return {"events":events,"xp":xp,"level":earned.size(),"earned":earned,
		"origin":"","nodes":[],"picnic":"","friendship_bp":0}

static func record(d: Dictionary) -> bool:
	if not d.has("journey") or d.get("district") not in ["kanto","johto"]:
		return false
	if not d.journey.visits.has(d.district):
		return false
	var next := fresh(d)
	if d.journey.has("training"):
		# Rebuild the deterministic entitlement ledger, keeping all spent points.
		var t: Dictionary = d.journey.training
		for key in ["events","xp","level","earned"]:
			t[key] = next[key]
	else:
		d.journey.training = next
	return true

static func modifier(d: Dictionary, boosted: bool) -> int:
	var identity: Dictionary = d.get("identity",{})
	var bp := 1000 if identity.get("house") == "celebi" else 0
	# Provisional care bonuses for the two friendship backgrounds in doc 22.
	if identity.get("background") in ["breeder_child","rescue_volunteer"]:
		bp += 1000
	return clampi(clampi(bp,-2500,3000)+(BONUS_BP if boosted else 0),-2500,CAP_BP)

static func gain(d: Dictionary, boosted: bool) -> int:
	# Carry fractional friendship so a 1% benefit survives small actions.
	return PICNIC_GAIN*(10000+modifier(d,boosted))

static func valid(t: Variant, d: Dictionary) -> bool:
	if not t is Dictionary or t.size() != 8 or not t.get("nodes") is Array:
		return false
	if not Trial.bounded(t.get("level"),2) or not Trial.bounded(t.get("xp"),2*LANDMARK_XP):
		return false
	if not Trial.bounded(t.get("friendship_bp"),PICNIC_GAIN*(10000+CAP_BP)):
		return false
	if not t.get("events") is Array or not t.get("earned") is Array:
		return false
	var expected := fresh(d)
	for key in ["level","xp","events","earned"]:
		if t.get(key) != expected[key]:
			return false
	if not t.get("origin") is String or not t.get("picnic") is String:
		return false
	if t.origin != "" and not PATHS.has(t.origin):
		return false
	if t.nodes.size() > expected.level or t.nodes.size() > 2:
		return false
	for id in t.nodes:
		if not id is String:
			return false
	if not t.nodes.is_empty():
		if t.origin == "" or t.nodes[0] != t.origin+"_gateway":
			return false
		if t.nodes.size() == 2 and t.nodes[1] != entry(t.origin):
			return false
	# Record the effect used at the picnic. A later reset cannot change a past gain.
	if t.picnic == "":
		return t.get("friendship_bp") == 0
	if t.picnic == "base":
		return t.get("friendship_bp") == gain(d,false)
	for path in PATHS:
		if t.picnic == entry(path) and expected.level >= 2:
			return t.get("friendship_bp") == gain(d,true)
	return false

static func normalise(t: Dictionary) -> void:
	for key in ["xp","level","friendship_bp"]:
		t[key] = int(t[key])

static func summary(t: Dictionary) -> String:
	return "Lv. %d   ·   %d/%d XP   ·   %d pts" % [t.level,t.xp,XP[int(t.level)],t.level-t.nodes.size()]

static func available(d: Dictionary) -> bool:
	return "academy" in d.journey.roster.team and d.party.hp > 0

static func view(s: Dictionary, d: Dictionary) -> Dictionary:
	var t: Dictionary = d.journey.training
	var v := s.duplicate()
	v.service = s.get("service","training")
	v.stage = "training"
	v.origin = d.district
	v.actors = [d.party.starter]
	v.heading = "Trainer record"
	v.title = "ACADEMY NOVICE    /    TRAINER"
	v.hint = summary(t)
	var partner: String = d.party.starter.capitalize()
	var bonded: bool = t.picnic != ""
	var boosted: bool = t.nodes.size() == 2
	var effect := modifier(d,boosted)
	var ready := available(d)
	var extra := "Friendship earned   +%.1f" % (t.friendship_bp/10000.0) if bonded else "Once with "+partner
	if not bonded and not ready:
		extra = "Withdraw and heal "+partner
	var options := []
	var page: String = s.get("page","home")
	match page:
		"home":
			v.text = "Labs visited   %d/2   ·   70 XP per discovery\nPoints earned   %d   ·   Spent   %d\nFriendship bonus   +%d%%   ·   Cap 75%%" % [t.events.size(),t.level,t.nodes.size(),int(effect/100.0)]
			options.append(Trial.option("talents","Constellation","Choose a friendship path"))
			options.append(Trial.option("picnic","Partner picnic",extra,ready and not bonded))
			options.append(Trial.option("milestone","Next milestone","Lv. 5   ·   Field Student"))
		"milestone":
			v.heading = "Field Student"
			v.text = "Level 5 requires 475 XP. Preview only.\nChoose basic balls, berries or medicine.\nAlso unlock a field notebook theme."
		"talents","preview":
			var locked: bool = t.origin != ""
			var path: String = t.origin if locked else s.sector
			var title: String = Identity.AIMS[path][0]
			var node: String = PATHS[path][1]
			var entry_next: bool = not t.nodes.is_empty()
			v.heading = title
			v.title = "TRAINER CONSTELLATION"
			v.text = "Free origin   ›   Gateway   ›   "+node+"\nThe gateway costs 1 point. The next point\nadds 1% to friendship gains. Reset for free."
			if page == "preview":
				v.heading = "Spend 1 point?"
				var key := entry(path) if entry_next else path+"_gateway"
				options.append(Trial.option("learn/"+key,node if entry_next else title+" gateway",
					"+1% friendship gain" if entry_next else "Open the next friendship node"))
			elif not locked:
				options.append(Trial.option("origin/"+path,"Choose this origin","Free   ·   No career change"))
				options.append(Trial.option("cycle","Next path","Browse five friendship paths"))
			else:
				if boosted:
					v.text = "Gateway and "+node+" active.\nFriendship gains include the extra 1%.\nYou can refund both points for free."
				else:
					var can_buy: bool = t.nodes.size() < t.level
					options.append(Trial.option("preview",node if entry_next else "Open gateway",
						"Preview   ·   1 point" if can_buy else "Visit both labs to earn a point",can_buy))
				options.append(Trial.option("reset","Reset path","Free through level 20"))
		"reset":
			v.heading = "Reset path?"
			v.text = "Clear your origin and refund %d points.\nPast friendship gains stay with %s.\nThis won’t repeat the picnic." % [t.nodes.size(),partner]
			options.append(Trial.option("refund","Reset for free","Keep all earned points"))
		"picnic":
			v.heading = "Partner picnic"
			v.text = "Share a quiet picnic with %s.\nFriendship   +%.1f   ·   Bonus included\nYou can do this once. No trainer XP." % [partner,gain(d,boosted)/10000.0]
			options.append(Trial.option("share","Share a picnic","One time only",ready and not bonded))
		"shared":
			v.heading = "A quiet moment"
			v.text = "%s settles beside you and watches\nthe clouds drift across the sky.\nFriendship earned   +%.1f" % [partner,t.friendship_bp/10000.0]
	options.append(Trial.option("back","Close" if page == "home" else "Back"))
	v.options = options
	return v

static func navigate(s: Dictionary, action: String, d: Dictionary) -> bool:
	if s.get("stage") != "training" or not d.has("journey") or not valid(d.journey.get("training"),d):
		return false
	var options: Array = view(s,d).options
	if action in ["left","up","previous","right","down","next"]:
		var delta := -1 if action in ["left","up","previous"] else 1
		for i in options.size():
			s.cursor = posmod(s.cursor+delta,options.size())
			if options[s.cursor].enabled:
				break
		return true
	if not options.any(func(item): return item.enabled and item.id == action):
		return false
	var t: Dictionary = d.journey.training
	var page: String = s.get("page","home")
	s.cursor = 0
	match action.get_slice("/",0):
		"back":
			if page == "home":
				s.clear()
			else:
				s.page = "talents" if page in ["reset","preview"] else "home"
				if s.page == "talents" and t.nodes.size() == 1 and t.level == 1:
					s.cursor = 1
		"talents":
			var aim: String = d.identity.aim
			s.sector = aim if PATHS.has(aim) else "pokemon_master"
			s.page = action
			if t.nodes.size() == 1 and t.level == 1:
				s.cursor = 1
		"cycle":
			s.sector = PATHS.keys()[(PATHS.keys().find(s.sector)+1)%PATHS.size()]
			s.cursor = 1
		"origin":
			t.origin = s.sector
		"learn":
			t.nodes.append(action.get_slice("/",1))
			s.page = "talents"
			if t.nodes.size() == 1 and t.level == 1:
				s.cursor = 1
		"refund":
			t.origin = ""
			t.nodes.clear()
			s.page = "home"
		"share":
			var boosted: bool = t.nodes.size() == 2
			t.picnic = t.nodes[1] if boosted else "base"
			t.friendship_bp = gain(d,boosted)
			s.page = "shared"
		_:
			s.page = action
	return true
