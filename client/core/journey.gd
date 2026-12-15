extends RefCounted
## Authoritative flight, laboratory and party actions. Every mutation targets a tentative copy.
const City = preload("res://core/city.gd")
const Roster = preload("res://core/roster.gd")
const Trial = preload("res://core/practical.gd")
const Market = preload("res://core/market.gd")
const Training = preload("res://core/training.gd")
const Expedition = preload("res://core/expedition.gd")
const SERVICE := "professor_charizard"
const LABS := {"kanto":"Professor Oak","johto":"Professor Elm"}
const FACES := {"up":1,"down":5,"left":9,"right":13}
const REVISION := "grounds-1"

static func licensed(d: Dictionary) -> bool:
	return d.has("party") and d.party.practical in ["won","lost"]

static func point(region: String, tile: Vector2i, facing: String) -> Dictionary:
	return {"map":region+"_professor_lab_exterior" if region in LABS else region,"x":tile.x,"y":tile.y,
		"facing":facing,"revision":REVISION,"access":"public"}

static func normalise(j: Dictionary) -> void:
	if j.has("expedition"):
		Expedition.normalise(j.expedition)
	Training.normalise(j.training)
	Market.normalise(j.market)
	for p in j.visits.values():
		p.x = int(p.x)
		p.y = int(p.y)

static func well_formed(p: Variant) -> bool:
	if not p is Dictionary or p.size() != 6 or p.get("facing") not in FACES:
		return false
	for key in ["map","revision","access"]:
		if not p.get(key) is String or p[key].length() > 80:
			return false
	return Trial.bounded(p.get("x"),65535) and Trial.bounded(p.get("y"),65535)

static func saved_place(region: String, p: Dictionary) -> String:
	return region if p.map == region+"_professor_lab_exterior" else (p.map if p.map in City.OUTDOORS else "")

static func safe(region: String, p: Dictionary) -> bool:
	var place := saved_place(region,p)
	return region in LABS and City.region(place) == region and p.revision == REVISION and p.access == "public" and City.walkable(place,Vector2i(p.x,p.y))

static func valid(d: Dictionary) -> bool:
	var here: String = d.get("district","garden")
	if not d.has("journey"):
		return City.region(here) == ""
	var j = d.journey
	if not licensed(d) or not j is Dictionary or j.size() != 6+int(j.has("expedition")) or j.get("service") != SERVICE or j.get("facing") not in FACES:
		return false
	if not Roster.valid(j.get("roster")) or not j.get("visits") is Dictionary or j.visits.is_empty():
		return false
	for region in j.visits:
		if region not in LABS or not well_formed(j.visits[region]):
			return false
	for region in j.roster.claims:
		if not j.visits.has(region):
			return false
	if not Market.valid(j.get("market")) or not Training.valid(j.get("training"),d):
		return false
	if "kanto" not in j.visits and (not j.market.trades.is_empty() or j.market.branch != "" or j.market.has("used")):
		return false
	return (City.region(here) == "" or j.visits.has(City.region(here))) and Expedition.valid(d)

static func start(stage: String, d: Dictionary) -> Dictionary:
	var s := {"service":SERVICE,"stage":stage,"cursor":0,"origin":d.district,"target":"","pick":""}
	if stage in ["market","training","computer"]:
		s.cursor = view(s,d).options.find_custom(func(item): return item.enabled)
	return s

static func member(d: Dictionary, key: String) -> String:
	return Roster.species(d.journey.roster,key,d.party.starter)

static func manifest(d: Dictionary) -> String:
	var names := PackedStringArray()
	for key in d.journey.roster.team:
		names.append(Expedition.label(member(d,key)))
	return ", ".join(names)

static func view(s: Dictionary, d: Dictionary) -> Dictionary:
	if s.stage == "expedition":
		return Expedition.view(s,d)
	if s.stage == "market":
		return Market.view(s,d)
	if s.stage == "training":
		return Training.view(s,d)
	var v := s.duplicate()
	var actions := []
	var visits: Dictionary = d.get("journey",{}).get("visits",{})
	var roster: Dictionary = d.get("journey",{}).get("roster",{})
	v.heading = "Atlas flights"
	v.hint = "Free transfer   ·   No badge required"
	v.title = "PROFESSOR ASTER    /    FIELD STUDIES"
	v.text = "My Charizard, Atlas, can take you to either lab. Call us from Contacts for a free flight home."
	if City.region(d.district) != "":
		v.text = "Atlas is ready. Return to Celestial Park or visit another laboratory. We’ll remember this spot."
	v.actors = ["charizard"]
	match s.stage:
		"flights":
			if City.region(d.district) != "":
				actions.append(Trial.option("route/park","Aetheris","Celestial Park   ·   Return"))
			for key in LABS:
				if key != City.region(d.district):
					actions.append(Trial.option("route/"+key,key.capitalize()+"   ·   "+City.NAMES[key],
						"Lab or saved location" if visits.has(key) else LABS[key]+"   ·   First visit"))
		"ticket":
			var key: String = s.target
			v.heading = "Confirm flight"
			v.title = "ATLAS    /    "+City.NAMES[key].to_upper()
			v.text = "We’ll land by the fountain. I’ll remember where we left you so you can come straight back."
			if key == "park":
				actions.append(Trial.option("land/park","Return to Aetheris","Remember this spot"))
			else:
				v.text = "We’ll land outside the lab. Speak to %s when you’re ready to enrol." % LABS[key]
				if visits.has(key):
					var p: Dictionary = visits[key]
					var available := safe(key,p)
					actions.append(Trial.option("resume/"+key,"Resume here" if available else "Use safe landing",
						"Saved spot   ·   %d, %d" % [p.x,p.y] if available else "Old spot unavailable   ·   Lab"))
					if available:
						v.text = "Your last stop is safe. Resume there, or start again outside the laboratory."
					else:
						v.text = "Your previous stop is unavailable. Atlas can still take you safely to the lab."
				actions.append(Trial.option("land/"+key,"Fly to "+City.NAMES[key],"Lab entrance   ·   "+LABS[key]))
		"research","enrol_region":
			var key: String = d.district
			v.title = LABS[key].to_upper()+"    /    "+key.to_upper()
			v.heading = "Regional partner"
			v.hint = "One permanent choice per region"
			v.text = "We study how partners adapt to new habitats. Would you like to join the field team?"
			v.actors = Roster.TRIOS[key].duplicate()
			if s.stage == "research":
				for species in v.actors:
					actions.append(Trial.option("select/"+species,species.capitalize(),"Level 5   ·   "+key.capitalize()))
			else:
				v.actors = [s.pick]
				v.heading = "Confirm enrolment"
				v.text = "Your whole team moves to the PC. Withdraw them right away through Party. Keep %s?" % s.pick.capitalize()
				actions.append(Trial.option("enrol/"+s.pick,"Choose "+s.pick.capitalize(),"Move current team to PC"))
		"computer":
			v.title = "POKÉGEAR    /    PARTNER STORAGE"
			v.heading = "Team and PC"
			v.hint = "Team  %d / 6     ·     PC  %d" % [roster.team.size(),roster.pc.size()]
			v.text = "The first team member walks with you. Keep one partner on your team at all times."
			v.actors = []
			var keys: Array = roster.team + roster.pc
			var offset: int = s.get("offset",0)
			for key in keys.slice(offset,offset+(2 if keys.size()>3 else 3)):
				var id := member(d,key)
				var active: bool = key in roster.team
				var enabled: bool = (roster.team.size()>1 and roster.pc.size()<Roster.PC_CAPACITY) if active else roster.team.size()<Roster.TEAM_CAPACITY
				var action := "Deposit" if active else "Withdraw"
				var u := Expedition.partner(d,key)
				v.actors.append(id)
				actions.append(Trial.option(("deposit/" if active else "withdraw/")+key,
					("Team   ·   " if active else "PC   ·   ")+u.name,
					"Lv. %d    %d HP    ·    %s" % [u.level,u.hp,action if enabled else ("Last partner" if active and roster.team.size()==1 else "Full")],enabled))
			if keys.size() > 3:
				actions.append(Trial.option("page","Next page","%d–%d of %d" % [offset+1,mini(offset+2,keys.size()),keys.size()]))
	actions.append(Trial.option("back","Close" if s.stage == "computer" else "Back"))
	v.options = actions
	return v

static func fly(d: Dictionary, region: String, resume: bool) -> bool:
	var here: String = d.district
	var home := City.region(here)
	if not licensed(d) or home == region or here == "hall" or (not d.has("journey") and here != "park"):
		return false
	if region not in LABS and (region != "park" or home == ""):
		return false
	if not d.has("journey"):
		d.journey = {"service":SERVICE,"visits":{},"facing":"down","roster":Roster.fresh(),"market":Market.fresh()}
	var j: Dictionary = d.journey
	if home != "":
		var origin := point(here,Vector2i(d.x,d.y),j.facing)
		if not safe(home,origin):
			return false
		j.visits[home] = origin
	var destination := region
	var landing := City.PARK_LANDING if region == "park" else City.LAB_LANDING
	j.facing = "down"
	if resume:
		if not j.visits.has(region):
			return false
		var prior: Dictionary = j.visits[region]
		if safe(region,prior) and (j.has("expedition") or saved_place(region,prior) == region):
			destination = saved_place(region,prior)
			landing = Vector2i(prior.x,prior.y)
			j.facing = prior.facing
	if not City.walkable(destination,landing):
		return false
	if region in LABS:
		j.visits[region] = point(destination,landing,j.facing)
	d.district = destination
	d.x = landing.x
	d.y = landing.y
	return destination not in LABS or Training.record(d)

static func navigate(s: Dictionary, action: String, d: Dictionary) -> bool:
	if s.origin != d.district or not licensed(d):
		return false
	if s.stage == "market":
		return Market.navigate(s,action,d)
	if s.stage == "expedition":
		return Expedition.navigate(s,action,d)
	if s.stage == "training":
		return Training.navigate(s,action,d)
	var items: Array = view(s,d).options
	if action in ["left","up","previous","right","down","next"]:
		var delta := -1 if action in ["left","up","previous"] else 1
		for i in items.size():
			s.cursor = posmod(s.cursor+delta,items.size())
			if items[s.cursor].enabled:
				break
		return true
	var index := items.find_custom(func(item): return item.id == action and item.enabled)
	if index < 0:
		return false
	s.cursor = 0
	if action == "back":
		if s.stage == "enrol_region":
			s.stage = "research"
			s.cursor = Roster.TRIOS[d.district].find(s.pick)
		elif s.stage == "ticket":
			s.stage = "flights"
		else:
			s.clear()
		return true
	var key := action.get_slice("/",1)
	match action.get_slice("/",0):
		"route":
			s.stage = "ticket"
			s.target = key
		"land","resume":
			if not fly(d,key,action.begins_with("resume/")):
				return false
			s.clear()
		"select":
			s.stage = "enrol_region"
			s.pick = key
		"enrol":
			if not Roster.claim(d.journey.roster,d.district,key):
				return false
			if d.journey.has("expedition"):
				Expedition.ensure(d)
			s.stage = "computer"
			s.cursor = 1
		"page":
			var r: Dictionary = d.journey.roster
			s.offset = s.get("offset",0)+2
			if s.offset >= r.team.size()+r.pc.size():
				s.offset = 0
			s.cursor = view(s,d).options.find_custom(func(item): return item.enabled)
		"deposit","withdraw":
			var r: Dictionary = d.journey.roster
			if not (Roster.deposit(r,key) if action.begins_with("deposit/") else Roster.withdraw(r,key)):
				return false
			s.cursor = view(s,d).options.find_custom(func(item): return item.enabled)
		_:
			return false
	return true
