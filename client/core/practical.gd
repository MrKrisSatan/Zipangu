extends RefCounted
## Field Lab singles v1. One durable partner and a volatile pre-battle checkpoint.
const STARTERS := ["eevee","pikachu","riolu"]
const RIVAL := "zip:eclipse_cleffa"
# Level five, neutral nature. HP, Attack, Defence, Sp. Atk, Sp. Def, Speed.
const STATS := {
	"eevee":[21,11,10,10,12,11],"pikachu":[19,11,9,10,10,14],
	"riolu":[19,12,9,9,9,11],"zip:eclipse_cleffa":[20,8,8,10,11,7]
}
const TYPES := {"eevee":"Normal","pikachu":"Electric","riolu":"Fighting","zip:eclipse_cleffa":"Dark / Fairy"}
const SETS := {"eevee":["tackle","tail_whip"],"pikachu":["thunder_shock","growl"],
	"riolu":["quick_attack","endure"],"zip:eclipse_cleffa":["pound","sing"]}
# Name, PP, priority, power, help.
const MOVES := {
	"tackle":["Tackle",35,0,40,"Normal  ·  Physical"],
	"tail_whip":["Tail Whip",30,0,0,"Lower Defence"],
	"thunder_shock":["Thunder Shock",30,0,40,"Electric  ·  Special"],
	"growl":["Growl",40,0,0,"Lower Attack"],
	"quick_attack":["Quick Attack",30,1,40,"Normal  ·  Priority"],
	"endure":["Endure",10,4,0,"Survive this turn"],
	"pound":["Pound",35,0,40,"Normal  ·  Physical"],
	"sing":["Sing",15,0,0,"Sleep"],
	"struggle":["Struggle",0,0,50,"Recoil"],
	"potion":["Potion",0,6,0,"Restore 20 HP"]
}

static func claim(id: String) -> Dictionary:
	if id not in STARTERS:
		return {}
	return {"starter":id,"level":5,"hp":STATS[id][0],"pp":[MOVES[SETS[id][0]][1],MOVES[SETS[id][1]][1]],
		"potions":2,"practical":"pending"}

static func bounded(n: Variant, cap: int) -> bool:
	return typeof(n) in [TYPE_INT,TYPE_FLOAT] and n >= 0 and n <= cap and n == int(n)

static func valid(p: Variant) -> bool:
	if not p is Dictionary or p.size() != 6 or not p.get("starter") is String or p.starter not in STARTERS:
		return false
	if p.get("level") != 5 or not bounded(p.get("hp"),STATS[p.starter][0]) or not bounded(p.get("potions"),2):
		return false
	if not p.get("pp") is Array or p.pp.size() != 2:
		return false
	for i in 2:
		if not bounded(p.pp[i],MOVES[SETS[p.starter][i]][1]):
			return false
	if p.get("practical") == "pending":
		var initial := claim(p.starter)
		return p.hp == initial.hp and p.potions == 2 and p.pp[0] == initial.pp[0] and p.pp[1] == initial.pp[1]
	return p.get("practical") in ["won","lost"]

static func normalise(p: Dictionary) -> void:
	for key in ["level","hp","potions"]:
		p[key] = int(p[key])
	for i in 2:
		p.pp[i] = int(p.pp[i])

static func heal(p: Dictionary) -> void:
	var base := claim(p.starter)
	p.hp = base.hp
	p.pp = base.pp

static func battler(id: String, hp: int, pp: Array) -> Dictionary:
	return {"id":id,"hp":hp,"pp":pp.duplicate(),"attack":0,"defence":0,"sleep":0,
		"paralysed":false,"guard":false,"chain":0}

static func begin(p: Dictionary) -> Dictionary:
	return {"turn":1,"rng":82471,"weather":"Clear","terrain":"Indoor","result":"",
		"hero":battler(p.starter,p.hp,p.pp),"foe":battler(RIVAL,STATS[RIVAL][0],[35,15]),
		"potions":p.potions,"log":["Dyanari sent out Eclipse Cleffa."]}

static func roll(b: Dictionary, limit: int) -> int:
	b.rng = (b.rng*48271)%2147483647
	return b.rng%limit

static func stat(base: int, stage: int) -> int:
	return maxi(1,floori(base*2.0/(2-stage)))

static func move_at(mon: Dictionary, index: int) -> String:
	if index == 0 and mon.pp == [0,0]:
		return "struggle"
	return SETS[mon.id][index]

static func act(b: Dictionary, user: Dictionary, target: Dictionary, move: String) -> void:
	var name: String = "Cleffa" if user.id == RIVAL else user.id.capitalize()
	if move == "potion":
		b.potions -= 1
		user.hp = mini(user.hp+20,STATS[user.id][0])
		b.log.append("Potion restored HP.")
		return
	if move != "endure":
		user.chain = 0
	if user.sleep > 0:
		user.sleep -= 1
		b.log.append(name+" is asleep.")
		return
	if user.paralysed and roll(b,4) == 0:
		b.log.append(name+" is paralysed.")
		return
	if move != "struggle":
		user.pp[SETS[user.id].find(move)] -= 1
	var prefix: String = MOVES[move][0]+"   "
	match move:
		"sing":
			if target.sleep == 0 and not target.paralysed and roll(b,100) < 55:
				target.sleep = 1+roll(b,3)
				b.log.append(prefix+"Asleep")
			else:
				b.log.append(prefix+"Failed")
		"endure":
			user.guard = roll(b,int(pow(3,mini(6,user.chain)))) == 0
			user.chain = user.chain+1 if user.guard else 0
			b.log.append(prefix+("Braced" if user.guard else "Failed"))
		"growl","tail_whip":
			var key := "attack" if move == "growl" else "defence"
			target[key] = maxi(-6,target[key]-1)
			b.log.append(prefix+key.capitalize()+" "+str(target[key]))
		_:
			var special := move == "thunder_shock"
			var atk: int = STATS[user.id][3] if special else stat(STATS[user.id][1],user.attack)
			var defence: int = STATS[target.id][4] if special else stat(STATS[target.id][2],target.defence)
			var base := floori(4.0*MOVES[move][3]*atk/defence/50)+2
			var hit := floori(base*(85+roll(b,16))/100.0)
			if special or (move == "tackle" and user.id == "eevee"):
				hit = floori(hit*1.5)
			var loss := mini(target.hp-int(target.guard),maxi(1,hit))
			target.hp -= loss
			var status := ""
			if special and target.hp > 0 and not target.paralysed and roll(b,10) == 0:
				target.paralysed = true
				status = "  PAR"
			if move == "struggle":
				user.hp = maxi(0,user.hp-roundi(STATS[user.id][0]/4.0))
			b.log.append(prefix+"−"+str(loss)+" HP"+status)

static func resolve(b: Dictionary, choice: int) -> bool:
	if b.result != "" or choice < 0 or choice > 2:
		return false
	var hero: Dictionary = b.hero
	var foe: Dictionary = b.foe
	if choice == 2 and (b.potions == 0 or hero.hp >= STATS[hero.id][0]):
		return false
	var action := "potion" if choice == 2 else move_at(hero,choice)
	if choice < 2 and action != "struggle" and hero.pp[choice] <= 0:
		return false
	var sing: bool = foe.pp[1] > 0 and (foe.pp[0] == 0 or (b.turn%4 == 2 and hero.sleep == 0))
	var reply := move_at(foe,int(sing))
	var order: int = MOVES[action][2]-MOVES[reply][2]
	if order == 0:
		order = STATS[hero.id][5] - (STATS[foe.id][5] >> int(foe.paralysed))
	if order == 0:
		order = 1 if roll(b,2) else -1
	hero.guard = false
	foe.guard = false
	b.log = []
	for player in [order > 0,order < 0]:
		act(b,hero if player else foe,foe if player else hero,action if player else reply)
		if hero.hp <= 0 or foe.hp <= 0:
			b.result = "lost" if hero.hp <= 0 else "won"
			break
	b.turn += 1
	return true

static func option(id: String, name: String, detail := "", enabled := true) -> Dictionary:
	return {"id":id,"name":name,"detail":detail,"enabled":enabled}

static func options(scene: Dictionary) -> Array:
	match scene.stage:
		"starter":
			var list := []
			for id in STARTERS:
				list.append(option("choose_"+id,id.capitalize(),TYPES[id]+"   ·   Lv. 5"))
			list.append(option("back","Later"))
			return list
		"pledge":
			return [option("claim","Choose "+scene.starter.capitalize(),"Permanent choice"),option("back","Go back")]
		"challenge":
			return [option("start","Begin practical" if scene.first else "Start rematch","Singles   ·   Level 5"),option("back","Later")]
		"battle":
			var b: Dictionary = scene.duel
			var hero: Dictionary = b.hero
			var prefix := "turn/%d/%s/" % [b.turn,hero.id]
			var moves := []
			for i in 2:
				var key := move_at(hero,i)
				var info: Array = MOVES[key]
				var title: String = info[0] if key == "struggle" else "%s    %d/%d" % [info[0],hero.pp[i],info[1]]
				moves.append(option(prefix+key,title,info[4],key == "struggle" or hero.pp[i] > 0))
			moves.append(option(prefix+"potion","Potion   ×%d" % b.potions,"Restore 20 HP",b.potions > 0 and hero.hp < STATS[hero.id][0]))
			return moves
	return [option("close","Return to stadium")]

static func view(scene: Dictionary) -> Dictionary:
	if scene.is_empty():
		return {}
	var result := scene.duplicate(true)
	result.options = options(scene)
	return result

static func start(stage: String, party := {}) -> Dictionary:
	return {"stage":stage,"cursor":0,"starter":party.get("starter","eevee"),"first":party.get("practical","pending") == "pending"}

static func navigate(s: Dictionary, action: String, data: Dictionary) -> bool:
	var items := options(s)
	if action in ["left","up","previous","right","down","next"]:
		var delta := -1 if action in ["left","up","previous"] else 1
		for i in items.size():
			s.cursor = posmod(s.cursor+delta,items.size())
			if items[s.cursor].enabled:
				break
		return true
	if action == "back" and s.stage == "results":
		action = "close"
	var selected := -1
	for i in items.size():
		if items[i].id == action and items[i].enabled:
			selected = i
	if selected < 0:
		return false
	s.cursor = 0
	if action == "back":
		if s.stage == "pledge":
			s.stage = "starter"
			s.cursor = STARTERS.find(s.starter)
		else:
			s.clear()
	elif s.stage == "starter":
		s.starter = STARTERS[selected]
		s.stage = "pledge"
	elif s.stage == "pledge":
		if data.has("party"):
			return false
		data.party = claim(s.starter)
		s.clear()
	elif s.stage == "challenge":
		s.duel = begin(data.party)
		s.stage = "battle"
	elif s.stage == "battle":
		if not resolve(s.duel,selected):
			return false
		if s.duel.result != "":
			s.stage = "results"
			data.party.hp = s.duel.hero.hp
			data.party.pp = s.duel.hero.pp.duplicate()
			data.party.potions = s.duel.potions
			if s.first:
				data.party.practical = s.duel.result
		elif not options(s)[0].enabled:
			s.cursor = 1
	else:
		s.clear()
	return true
