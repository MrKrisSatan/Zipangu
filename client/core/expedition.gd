extends RefCounted
## Route battles use a separate level and health track from the fixed Lv. 5 practical.
## State applies each turn to a tentative copy, including the random sequence.
const City = preload("res://core/city.gd")
const Roster = preload("res://core/roster.gd")
const Trial = preload("res://core/practical.gd")
const GYMS := {
	"pewter":["kanto_gym_01","rock","geodude","onix","Boulder Badge"],
	"violet":["johto_gym_01","flying","pidgey","pidgeotto","Zephyr Badge"]
}
const CLASSES := [
	["academy_lesson_01","Field Botany","cut_tool","Pruning Shears","A vine blocks the trail. A nest hangs from a living stem. Which part can you trim?","The dead side shoot","The stem with the nest",0],
	["academy_lesson_02","Aquatic Safety","surf_tool","Inflatable Raft","Your raft drifts towards a shallow nesting site. Which route protects the eggs?","Cross the shallows","Follow the marked channel",1]
]
# Species, cumulative percentage, catch rate. Order defines the field guide.
const WILD := {
	"kanto":[["rattata",40,255],["pidgey",75,255],["bellsprout",100,255]],
	"johto":[["sentret",31,255],["hoothoot",60,255],["zubat",88,255],["cleffa",98,150],[Trial.RIVAL,100,150]]
}
const TYPES := {
	"eevee":"Normal","riolu":"Fighting","pikachu":"Electric","charmander":"Fire",
	"bulbasaur":"Grass","squirtle":"Water","chikorita":"Grass","cyndaquil":"Fire",
	"totodile":"Water","rattata":"Normal","pidgey":"Flying","pidgeotto":"Flying",
	"bellsprout":"Grass","sentret":"Normal","hoothoot":"Flying","zubat":"Flying",
	"cleffa":"Fairy",Trial.RIVAL:"Dark / Fairy","onix":"Rock","geodude":"Rock"
}
const MOVES := {"Normal":"Tackle","Fighting":"Force Palm","Electric":"Thunder Shock",
	"Fire":"Ember","Grass":"Vine Whip","Water":"Water Gun","Flying":"Gust",
	"Fairy":"Disarming Voice","Dark / Fairy":"Bite","Rock":"Rock Throw"}
const STRONG := {"Flying":["Grass","Fighting"],"Water":["Rock","Fire"],"Fighting":["Normal","Rock"],
	"Electric":["Flying","Water"],"Grass":["Rock","Water"],"Fire":["Grass"],"Rock":["Flying","Fire"]}

static func label(id: String) -> String:
	return "Eclipse Cleffa" if id == Trial.RIVAL else id.capitalize()

static func maximum(id: String, level: int) -> int:
	var stats: Array = Trial.STATS.get(id,Roster.STATS.get(id,[20]))
	return stats[0]+(level-5)*2

static func unit(id: String, level: int) -> Dictionary:
	var hp := maximum(id,level)
	return {"id":id,"name":label(id),"type":TYPES[id],"level":level,"max_hp":hp,"hp":hp}

static func partner(d: Dictionary, key: String) -> Dictionary:
	var r: Dictionary = d.journey.roster
	var id := Roster.species(r,key,d.party.starter)
	var record: Dictionary = d.journey.get("expedition",{}).get("members",{}).get(key,{})
	var u := unit(id,record.get("level",5))
	u.hp = record.get("hp",d.party.hp if key == "academy" else u.hp)
	return u

static func ensure(d: Dictionary) -> void:
	var j: Dictionary = d.journey
	if not j.has("expedition"):
		j.roster.caught = {}
		j.expedition = {"members":{},"badges":[],"lessons":[],"seen":[],"supply":5,"seed":18473}
	for key in j.roster.team+j.roster.pc:
		if not j.expedition.members.has(key):
			var id := Roster.species(j.roster,key,d.party.starter)
			j.expedition.members[key] = {"level":5,"hp":maximum(id,5)}

static func normalise(e: Dictionary) -> void:
	e.seed = int(e.seed)
	e.supply = int(e.supply)
	for record in e.members.values():
		record.hp = int(record.hp)
		record.level = int(record.level)

static func valid(d: Dictionary) -> bool:
	var j: Dictionary = d.journey
	var r: Dictionary = j.roster
	if not j.has("expedition"):
		return d.district not in City.OUTDOORS and not r.has("caught") and not j.market.has("used")
	var e = j.expedition
	if not e is Dictionary or e.size() != 6 or not r.has("caught") or not e.get("members") is Dictionary:
		return false
	if not Trial.bounded(e.get("supply"),5) or not Trial.bounded(e.get("seed"),2147483646) or e.seed == 0:
		return false
	if not e.get("seen") is Array or not e.get("badges") is Array or not e.get("lessons") is Array:
		return false
	var available := {}
	var badges := {}
	for region in j.visits:
		for row in WILD[region]:
			available[row[0]] = true
		badges[GYMS[City.TRAILS[region][2]][0]] = true
	for id in e.seen:
		if not available.erase(id):
			return false
	for id in e.badges:
		if not badges.erase(id):
			return false
	if e.badges.size()-e.lessons.size() not in [0,1]:
		return false
	for i in e.lessons.size():
		if e.lessons[i] != CLASSES[i][0]:
			return false
	if e.members.size() != r.team.size()+r.pc.size():
		return false
	for key in r.team+r.pc:
		var id: String = r.claims.get(key,r.caught.get(key,d.party.starter))
		if r.caught.has(key) and id not in e.seen:
			return false
		var m = e.members.get(key)
		if not m is Dictionary or m.size() != 2 or not Trial.bounded(m.get("level"),100) or m.level < 2:
			return false
		if not Trial.bounded(m.get("hp"),maximum(id,int(m.level))):
			return false
	return true

static func pending(d: Dictionary) -> bool:
	var e: Dictionary = d.get("journey",{}).get("expedition",{})
	return not e.is_empty() and e.badges.size() > e.lessons.size()

static func balls(d: Dictionary) -> int:
	return d.get("campus",{}).get("balls",0)+d.journey.market.balls+d.journey.get("expedition",{}).get("supply",0)

static func rest(d: Dictionary) -> void:
	if not d.get("journey",{}).has("expedition"):
		return
	var e: Dictionary = d.journey.expedition
	for key in d.journey.roster.team:
		e.members[key].hp = partner(d,key).max_hp
	if balls(d) == 0:
		e.supply = 5

static func roll(e: Dictionary, limit: int) -> int:
	e.seed = int(e.seed)*48271 % 2147483647
	return e.seed % limit

static func ready_member(d: Dictionary, after := "") -> String:
	var team: Array = d.journey.roster.team
	for offset in range(1,team.size()+1):
		var key: String = team[posmod(team.find(after)+offset,team.size())]
		if key != after and d.journey.expedition.members[key].hp > 0:
			return key
	return ""

static func ace(d: Dictionary) -> int:
	var level := 14
	for key in d.journey.roster.team:
		level = maxi(level,d.journey.expedition.members[key].level)
	return level

static func menu(d: Dictionary, page: String) -> Dictionary:
	return {"stage":"expedition","service":"expedition","origin":d.district,"cursor":0,"page":page,"note":"","index":0}

static func grass(d: Dictionary, search: bool) -> Dictionary:
	var e: Dictionary = d.journey.expedition
	if not search and not e.seen.is_empty() and roll(e,100) >= 30:
		return {}
	var s := menu(d,"camp")
	if ready_member(d) == "":
		s.note = "Your team needs a rest before it can explore the grass."
		return s
	var n := roll(e,100)
	var region := City.region(d.district)
	for row in WILD[region]:
		if n < row[1]:
			var level := (3 if d.x < 8 else 8)+roll(e,5)
			if row[0] == Trial.RIVAL:
				level = 5+roll(e,8)
			if row[0] not in e.seen:
				e.seen.append(row[0])
			begin(s,d,"wild",unit(row[0],level))
			s.rate = row[2]
			break
	return s

static func begin(s: Dictionary, d: Dictionary, kind: String, foe: Dictionary) -> void:
	s.key = ready_member(d)
	s.duel = {"kind":kind,"hero":partner(d,s.key),"foe":foe,"effect":"","result":"","turn":1}
	s.page = "battle"
	s.note = "A wild %s appeared! Weaken it before throwing a ball." % foe.name if kind == "wild" else "The Gym Leader sent out %s!" % foe.name

static func view(s: Dictionary, d: Dictionary) -> Dictionary:
	var v := s.duplicate(true)
	var e: Dictionary = d.journey.expedition
	var a := []
	v.title = City.NAMES[d.district].to_upper()
	v.hint = "Poké Balls ×%d    ·    Badges %d / 2" % [balls(d),e.badges.size()]
	v.actors = []
	v.text = s.note
	match s.page:
		"battle":
			var b: Dictionary = s.duel
			var wild: bool = b.kind == "wild"
			v.heading = "Wild encounter" if wild else b.kind.capitalize()+" Gym"
			if b.result == "":
				var prefix := "turn/%d/" % b.turn
				a.append(Trial.option(prefix+"strike",MOVES[b.hero.type],b.hero.type+"   ·   Attack"))
				if wild:
					a.append(Trial.option(prefix+"weaken","Weaken","Always leaves at least 1 HP"))
					var room: bool = d.journey.roster.team.size() < 6 or d.journey.roster.pc.size() < Roster.PC_CAPACITY
					a.append(Trial.option(prefix+"ball","Poké Ball   ×%d" % balls(d),"Throw a ball" if room else "Storage full",room and balls(d)>0))
				else:
					var key := ready_member(d,s.key)
					a.append(Trial.option(prefix+"swap","Switch","Send out "+partner(d,key).name if key != "" else "No reserve",key != ""))
					a.append(Trial.option(prefix+"heal","Potion   ×%d" % d.party.potions,"Restore up to 20 HP",d.party.potions>0 and b.hero.hp < b.hero.max_hp))
				a.append(Trial.option(prefix+"run","Run" if wild else "Concede","Leave the battle"))
			else:
				a.append(Trial.option("back","Answer Aster" if s.get("award",false) else "Continue"))
		"camp","gym":
			v.heading = "Trail camp"
			if s.page == "gym":
				var gym: Array = GYMS[d.district]
				v.heading = gym[1].capitalize()+" Gym"
				v.actors = [gym[3]]
				var rematch: bool = gym[0] in e.badges
				var locked := pending(d) and not rematch
				if not v.text:
					v.text = "Complete Aster’s lesson in Founders’ Hall first." if locked else "Face %s and %s for the %s." % [label(gym[2]),label(gym[3]),gym[4]]
				a.append(Trial.option("challenge","Rematch" if rematch else "Challenge","Ace   ·   Lv. %d" % ace(d),not locked and ready_member(d)!=""))
			elif not v.text:
				v.text = "Search the grass with Check. Try the west patch first. Stronger Pokémon live to the east."
			a.append(Trial.option("rest","Rest at camp","Heal team   ·   Refill if out of balls"))
			a.append(Trial.option("back","Leave"))
		"call":
			v.heading = "Professor Aster"
			v.text = "Congratulations! Call Atlas for a flight to Celestial Park. Meet me in Founders’ Hall for "+CLASSES[e.lessons.size()][1]+"."
			a.append(Trial.option("back","End call"))
		"class":
			var lesson: Array = CLASSES[e.lessons.size()]
			v.heading = lesson[1]
			v.hint = "Professor Aster   ·   Lesson %d" % (e.lessons.size()+1)
			v.text = s.note+lesson[4]
			for i in 2:
				a.append(Trial.option("answer/"+str(i),lesson[5+i]))
			a.append(Trial.option("back","Study later"))
		"graduate":
			v.heading = "Lesson passed"
			a.append(Trial.option("back","Finish"))
		"dex":
			var rows: Array = WILD.kanto+WILD.johto
			var id: String = rows[s.index][0]
			v.heading = "Field records"
			v.hint = "Seen %d / %d    ·    Catches %d" % [e.seen.size(),rows.size(),d.journey.roster.caught.size()]
			v.actors = [id] if id in e.seen else []
			v.text = "%02d   %s   ·   %s   ·   Caught ×%d" % [s.index+1,label(id) if id in e.seen else "???","Viridian Trail" if s.index < WILD.kanto.size() else "Alph Outskirts",d.journey.roster.caught.values().count(id)]
			a = [Trial.option("forward","Next entry"),Trial.option("reverse","Previous entry"),Trial.option("back","Close")]
	v.options = a
	return v

static func power(attacker: Dictionary, defender: Dictionary) -> int:
	var value := 4+int(attacker.level*0.55)
	if defender.type in STRONG.get(attacker.type,[]):
		return value*2
	if attacker.type in STRONG.get(defender.type,[]) or (attacker.type == "Normal" and defender.type == "Rock"):
		return maxi(2,int(value*0.65))
	return value

static func throw_ball(s: Dictionary, d: Dictionary) -> void:
	var j: Dictionary = d.journey
	var e: Dictionary = j.expedition
	var b: Dictionary = s.duel
	var f: Dictionary = b.foe
	if j.market.balls > 0:
		j.market.balls -= 1
		j.market.used = j.market.get("used",0)+1
	elif d.get("campus",{}).get("balls",0)>0:
		d.campus.balls -= 1
	else:
		e.supply -= 1
	# Ordinary ball, no status. Four independent shake checks.
	var rate := floori(float((3*f.max_hp-2*f.hp)*s.rate)/(3*f.max_hp))
	var threshold := floori(1048560.0/sqrt(sqrt(16711680.0/maxi(1,rate))))
	b.shakes = 3
	for i in 4:
		if roll(e,65536) >= threshold:
			b.effect = "breakout"
			b.shakes = i
			s.note = ["It broke free! ","One shake, then it escaped! ","Almost had it! ","So close! It broke free. "][i]
			return
	var r: Dictionary = j.roster
	var key := "wild_"+str(r.caught.size()+1)
	var team: bool = r.team.size() < Roster.TEAM_CAPACITY
	r.caught[key] = f.id
	e.members[key] = {"level":f.level,"hp":f.hp}
	if team:
		r.team.append(key)
	else:
		r.pc.append(key)
	b.effect = "caught"
	b.result = "caught"
	s.note = "Gotcha! %s %s." % [f.name,"joined your team" if team else "went to the PC"]

static func defeat(s: Dictionary, d: Dictionary) -> void:
	var e: Dictionary = d.journey.expedition
	var b: Dictionary = s.duel
	b.result = "won"
	if b.kind == "wild":
		var m: Dictionary = e.members[s.key]
		if m.level < 100:
			m.level += 1
			m.hp += 2
		b.hero = partner(d,s.key)
		s.note = "%s fainted. %s is now Lv. %d!" % [b.foe.name,b.hero.name,m.level]
		return
	var gym: Array = GYMS[d.district]
	if b.foe.id == gym[2]:
		b.result = ""
		b.foe = unit(gym[3],ace(d))
		s.note = "%s fainted! The leader sent out %s." % [label(gym[2]),b.foe.name]
	elif gym[0] not in e.badges:
		e.badges.append(gym[0])
		s.award = true
		s.note = "You earned the %s! Professor Aster is calling." % gym[4]
	else:
		s.note = "You won the rematch! Your %s gleams." % gym[4]

static func turn(s: Dictionary, d: Dictionary, move: String) -> void:
	var b: Dictionary = s.duel
	var e: Dictionary = d.journey.expedition
	b.turn += 1
	b.effect = ""
	s.note = ""
	match move:
		"run":
			b.result = "ran"
			s.note = "Got away safely." if b.kind == "wild" else "Challenge ended. You can try again any time."
			return
		"strike","weaken":
			var damage := power(b.hero,b.foe)
			b.foe.hp = maxi(int(move=="weaken"),b.foe.hp-damage)
			b.effect = "hit" if move == "strike" else "weaken"
			if b.foe.hp == 0:
				defeat(s,d)
				return
			s.note = "%s used %s. " % [b.hero.name,"Weaken" if move == "weaken" else MOVES[b.hero.type]]
		"ball":
			throw_ball(s,d)
			if b.result == "caught":
				return
		"swap":
			s.key = ready_member(d,s.key)
			b.hero = partner(d,s.key)
			s.note = "Go, %s! " % b.hero.name
		"heal":
			d.party.potions -= 1
			b.hero.hp = mini(b.hero.max_hp,b.hero.hp+20)
			b.effect = "healed"
			s.note = "Used a Potion. "
	var damage := maxi(1,int(power(b.foe,b.hero)*(0.48 if b.kind == "wild" else 0.75)))
	b.hero.hp = maxi(0,b.hero.hp-damage)
	e.members[s.key].hp = b.hero.hp
	s.note += "%s used %s for %d HP." % [b.foe.name,MOVES[b.foe.type],damage]
	if b.hero.hp == 0:
		var reserve := ready_member(d)
		if reserve == "":
			b.result = "lost"
			s.note = "Your team fainted. Check at camp or the gym to heal for free."
		else:
			s.note = "%s fainted. " % b.hero.name
			s.key = reserve
			b.hero = partner(d,s.key)
			s.note += "Go, %s!" % b.hero.name

static func navigate(s: Dictionary, action: String, d: Dictionary) -> bool:
	var items: Array = view(s,d).options
	if action in ["left","up","previous","right","down","next"]:
		var delta := -1 if action in ["left","up","previous"] else 1
		for i in items.size():
			s.cursor = posmod(s.cursor+delta,items.size())
			if items[s.cursor].enabled:
				break
		return true
	if not items.any(func(item): return item.id == action and item.enabled):
		return false
	var e: Dictionary = d.journey.expedition
	s.cursor = 0
	match action.get_slice("/",0):
		"turn":
			turn(s,d,action.get_slice("/",2))
		"challenge":
			var gym: Array = GYMS[d.district]
			begin(s,d,gym[1],unit(gym[2],ace(d)-2))
		"rest":
			rest(d)
			s.note = "Your team is rested. You have %d Poké Balls." % balls(d)
			s.cursor = 1 if s.page == "gym" and not view(s,d).options[0].enabled else 0
		"answer":
			var lesson: Array = CLASSES[e.lessons.size()]
			if int(action.get_slice("/",1)) == lesson[7]:
				e.lessons.append(lesson[0])
				s.page = "graduate"
				s.note = "Well done! You received the %s. You can challenge another gym." % lesson[3]
			else:
				s.note = "Try again. "
		"forward","reverse":
			s.index = posmod(s.index+(1 if action == "forward" else -1),WILD.kanto.size()+WILD.johto.size())
			s.cursor = int(action == "reverse")
		"back":
			if s.get("award",false):
				s.assign(menu(d,"call"))
			else:
				s.clear()
	return true
