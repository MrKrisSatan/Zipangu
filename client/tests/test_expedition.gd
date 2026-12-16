extends SceneTree
const State = preload("res://core/state.gd")
const Slot = preload("res://core/slot.gd")
const Rules = State.Expedition
var checks := 0
var failures := 0
var game := State.new()

func check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(reason)

func do_actions(actions: Array) -> void:
	for a in actions:
		var result := game.apply(game.command(a,"controller"))
		check(result=="ok","%s at %s %d,%d in %s returned %s" % [a,game.data.district,game.data.x,game.data.y,game.context,result])

func walk(dir: String, count: int) -> void:
	for i in count:
		do_actions([dir])

func setup() -> void:
	game = State.new()
	var c := game.command("register","touch")
	c.payload = {"name":"Ren","gender":"Non-binary"}
	check(game.apply(c)=="invalid","retired option")
	c.payload.gender = "Male"
	check(game.apply(c)=="ok","profile")
	var d := game.data
	# Exercise legacy field-5 and field-6 on both paths.
	d.erase("campus")
	d.district = "park"
	d.profile.gender = "Girl"
	check(State.valid(d),"legacy profile")
	d.profile.gender = "Male"
	d.identity = State.Identity.start()
	d.party = State.Trial.claim("pikachu")
	d.party.practical = "won"
	d.district = "park"
	check(State.valid(d),"licensed")

func trail(region: String) -> void:
	do_actions(["flight" if game.data.has("journey") else "confirm","route/"+region,"land/"+region,"back"])
	round_trip()
	if region == "kanto":
		do_actions(["Bag","confirm","buy","lot/1/0","confirm","back"])
	walk("down",2)
	walk("left",4)
	walk("up",11)
	check(game.data.district == region+"_route" and game.data.y == 6,"trail")
	check(game.context=="field","clear middle")
	round_trip()

func attack(move: String) -> void:
	do_actions(["turn/%d/" % game.practice.duel.turn+move])

func catches() -> void:
	setup()
	trail("kanto")
	do_actions(["left"])
	check(game.practice.duel.foe.id=="bellsprout","seeded first encounter")
	attack("weaken")
	attack("weaken")
	attack("weaken")
	attack("weaken")
	check(game.practice.duel.foe.hp==1,"safe weakening")
	var c := game.command("turn/5/ball","touch")
	var before := game.data.duplicate(true)
	game.persist = func(_d): return false
	check(game.apply(c)=="storage" and game.data==before and game.practice.duel.turn==5,"failed save rolls back throw")
	game.persist = Callable()
	check(game.apply(c)=="ok" and game.apply(c)=="duplicate","one throw")
	check(game.practice.duel.result=="caught" and game.data.journey.market.used==1 and Rules.balls(game.data)==5,"paid throw")
	do_actions(["back","Dex","confirm","forward","reverse","back","right"])
	for i in 5:
		do_actions(["confirm","rest","back","left"])
		if game.context=="field":
			do_actions(["confirm"])
		var tries := 0
		while game.practice.duel.result=="" and tries < 12:
			tries += 1
			if game.practice.duel.foe.hp>1:
				attack("weaken")
			else:
				attack("ball")
		check(game.practice.duel.result=="caught","catch %d" % i)
		do_actions(["back","right"])
	var r: Dictionary = game.data.journey.roster
	check(r.team.size()==6 and r.pc==["wild_6"],"full party to PC")
	do_actions(["Party","confirm","deposit/academy","page","page","withdraw/wild_6","back"])
	check(game.data.journey.roster.team[0]=="wild_1","new follower")
	var bad := game.data.duplicate(true)
	bad.journey.roster.caught.wild_1 = "missing"
	check(not State.valid(bad),"unknown species")
	bad = game.data.duplicate(true)
	bad.journey.expedition.members.wild_1.hp = 999
	check(not State.valid(bad),"impossible HP")
	round_trip()
	do_actions(["flight","route/johto","land/johto","back","confirm","select/totodile","enrol/totodile","back"])
	check(game.data.journey.roster.pc.size()==7,"regional enrolment keeps all catches")
	round_trip()

func round_trip() -> void:
	var path := "user://test-trails-"+game.session
	var slot := Slot.new(path)
	check(slot.save(game.data),"field-6 save")
	var read := Slot.new(path)
	check(read.read()==game.data and not read.locked,"field-6 reload")
	for i in 2:
		if FileAccess.file_exists(path+"."+str(i)):
			DirAccess.remove_absolute(path+"."+str(i))

func challenge() -> String:
	do_actions(["confirm","rest","challenge"])
	check(game.apply(game.command("turn/1/ball","touch"))=="invalid","no trainer captures")
	for i in 30:
		if game.practice.duel.result!="":
			break
		attack("strike")
	var result: String = game.practice.duel.result
	do_actions(["back"])
	if game.context=="expedition":
		check(game.practice.page=="call","incoming lesson")
		do_actions(["back"])
	return result

func lesson(index: int) -> void:
	do_actions(["flight","route/park","land/park"])
	walk("left",2)
	walk("up",4)
	walk("right",2)
	walk("up",3)
	walk("up",4)
	walk("right",4)
	walk("up",2)
	do_actions(["confirm","up","confirm","answer/"+str(1-index)])
	check(Rules.pending(game.data),"failed quiz can retry")
	do_actions(["answer/"+str(index),"back","down","down"])
	check(not Rules.pending(game.data) and game.data.district=="academy","lesson complete")
	round_trip()

func gyms(first: String, second: String) -> void:
	setup()
	trail(first)
	walk("up",8)
	check(challenge()=="lost" and not Rules.pending(game.data),"no award on loss")
	walk("down",8)
	for i in 9:
		do_actions(["confirm","rest","back","left"])
		if game.context=="field":
			do_actions(["confirm"])
		for j in 12:
			if game.practice.duel.result!="":
				break
			attack("strike")
		check(game.practice.duel.result=="won","train on west patch")
		do_actions(["back","right"])
	check(game.data.journey.expedition.members.academy.level==14,"level progress")
	walk("up",8)
	# Both regions are open regardless of badge order. Bring a reserve for Rock.
	if first=="kanto":
		add_partner(first)
	check(challenge()=="won" and Rules.pending(game.data),"first badge")
	check(challenge()=="won" and game.data.journey.expedition.badges.size()==1,"no rematch duplication")
	trail(second)
	walk("up",8)
	do_actions(["confirm"])
	check(game.apply(game.command("challenge","touch"))=="invalid","lesson lock")
	do_actions(["back"])
	lesson(0)
	do_actions(["flight","route/"+second,"resume/"+second])
	check(game.data.district==State.City.TRAILS[second][2] and game.data.y==9,"resume gym")
	if second=="kanto":
		add_partner(second)
	check(challenge()=="won","second badge")
	lesson(1)
	check(game.data.journey.expedition.lessons==["academy_lesson_01","academy_lesson_02"],"global lesson order")
	var bad := game.data.duplicate(true)
	bad.journey.expedition.badges[1] = bad.journey.expedition.badges[0]
	check(not State.valid(bad),"duplicate badge")

func add_partner(region: String) -> void:
	walk("down",18)
	do_actions(["confirm","select/squirtle","enrol/squirtle","withdraw/academy","back"])
	check(game.data.district==region,"second team member")
	walk("up",18)

func rare_catches() -> void:
	setup()
	trail("johto")
	var e: Dictionary = game.data.journey.expedition
	# Reproducible stream, no injection of species or throw results.
	e.members.academy.level = 20
	do_actions(["confirm","rest","back","left"])
	var escaped := false
	var caught := 0
	for i in 500:
		if game.context=="field":
			do_actions(["confirm"])
		var wild: Dictionary = game.practice.duel.foe
		if wild.id == State.Trial.RIVAL:
			check(wild.level>=5 and wild.level<=12,"Eclipse Cleffa level")
			while game.practice.duel.foe.hp>1:
				attack("weaken")
			while game.practice.duel.result=="" and Rules.balls(game.data)>0:
				attack("ball")
				if game.practice.duel.effect=="breakout":
					escaped = true
			if game.practice.duel.result=="caught":
				caught += 1
		if game.practice.duel.result=="":
			attack("run")
		do_actions(["back"])
		if caught>=2 and escaped:
			break
		do_actions(["right","confirm","rest","back","left"])
	check(caught>=2 and escaped,"repeatable rare encounter and breakout")
	check(game.data.journey.roster.caught.values().count(State.Trial.RIVAL)==caught,"individual form records")
	round_trip()

func checkpoint_journey() -> void:
	setup()
	var path := "user://test-flights-"+game.session
	var slot := Slot.new(path)
	game.persist = slot.save
	game.prepare = slot.prepare
	trail("johto")
	do_actions(["left"])
	attack("run")
	do_actions(["back","flight","route/park","land/park"])
	check(Slot.new(path).read()==game.data,"return from grass")
	do_actions(["flight","route/johto","resume/johto"])
	check(game.data.district=="johto_route" and game.data.x==7 and game.context=="field","no encounter on landing")
	check(Slot.new(path).read()==game.data,"restored route arrival")
	check(slot.prepare(game.data,"interrupt","park","land/park"),"departure from route")
	var recovered := Slot.new(path)
	check(recovered.read()==game.data and recovered.warning.contains("interrupted"),"safe route on flight interruption")
	for i in 2:
		DirAccess.remove_absolute(path+"."+str(i))

func _initialize() -> void:
	checkpoint_journey()
	catches()
	rare_catches()
	gyms("kanto","johto")
	gyms("johto","kanto")
	print("Expedition checks: ",checks,", failures: ",failures)
	quit(1 if failures else 0)
