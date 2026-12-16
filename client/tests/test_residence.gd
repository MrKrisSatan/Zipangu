extends SceneTree
const State = preload("res://core/state.gd")
const Slot = preload("res://core/slot.gd")
var game := State.new()
var checks := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(message)

func play(actions: Array) -> void:
	for action in actions:
		var status := game.apply(game.command(action,"controller"))
		check(status=="ok","%s rejected in %s (%s) %s" % [action,game.data.district,game.context,status])

func walk(action: String, steps: int) -> void:
	for i in steps:
		play([action])

func start(gender: String) -> void:
	game = State.new()
	var cmd := game.command("register","touch")
	cmd.payload = {"gender":gender,"name":"Ren"}
	check(game.apply(cmd)=="ok" and game.data.district==State.Life.home(gender),"home")
	check(game.snapshot().route.contains("Room menu"),"bedroom prompt")

func visit(place: String, x := 8, y := 4) -> void:
	game.data.merge({"district":place,"x":x,"y":y},true)
	check(State.valid(game.data),place+" fixture")

func _initialize() -> void:
	for gender in State.GENDERS:
		start(gender)
		var path := "user://residence-"+game.session
		var slot := Slot.new(path)
		game.persist = slot.save
		game.prepare = slot.prepare
		check(slot.save(game.data) and Slot.new(path).read()==game.data,"wake in room")
		play(["confirm","admission","confirm","confirm","confirm","confirm"])
		check(game.data.identity.house=="victini","desk enrolment")
		play(["confirm","closet","change","back","Map","confirm","group/1","visit/shopping"])
		walk("left",3)
		walk("up",7)
		check(game.data.district=="market_walk","market walk")
		walk("up",4)
		walk("left",6)
		walk("up",2)
		play(["confirm"])
		walk("up",6)
		check(game.data.district=="department","shop counter")
		play(["confirm","collect"])
		check(game.apply(game.command("collect","touch"))=="invalid" and game.data.campus.poster=="department","one souvenir per shop")
		play(["themes","offer/ocean"])
		var pay := game.command("pay","touch")
		game.persist = func(_copy): return false
		check(game.apply(pay)=="storage" and game.data.profile.funds==3000 and game.data.campus.themes.is_empty(),"rollback purchase")
		game.persist = slot.save
		check(game.apply(pay)=="ok" and game.apply(pay)=="duplicate","one purchase")
		play(["back"])
		check(game.data.campus.decor=="ocean" and game.data.profile.funds==2880,"decorated room")
		visit("ball_shop")
		play(["confirm","offer/ball","pay","back"])
		check(game.data.campus.balls==1 and game.data.profile.funds==2680,"campus supplies")
		visit("outfitter")
		play(["confirm","confirm","back"])
		check(game.data.profile.funds==280 and game.snapshot().headwear=="Storm hood","outfitter")
		visit(State.Life.home(gender),12,3)
		play(["confirm","poster","decorate","change","back"])
		check(game.data.campus.poster=="" and game.data.campus.prints==["department"],"keep unequipped print")
		check(game.data.campus.decor=="" and game.data.profile.outfit=="academy_uniform","closet changes")
		check(Slot.new(path).read()==game.data,"room save")
		visit("battle_club")
		var original := game.data.duplicate(true)
		play(["confirm","rent/cyndaquil","rally/1/strike","rally/2/strike","rally/3/guard"])
		for i in 5:
			if game.practice.duel.result!="":
				break
			play(["confirm"])
		check(game.practice.duel.result=="won","rental match")
		play(["back"])
		original.campus.wins = ["battle_club"]
		check(original==game.data and Slot.new(path).read()==original,"rental kept out of save")
		visit("centre")
		game.data.party = State.Trial.claim("riolu")
		game.data.party.practical = "lost"
		game.data.party.hp = 0
		play(["confirm","back"])
		check(game.data.party.hp>0,"Centre recovery")
		visit("park",8,6)
		play(["confirm","route/johto","land/johto","back"])
		walk("down",2)
		walk("left",4)
		walk("up",11)
		play(["left","turn/1/ball"])
		check(game.data.campus.balls==0 and game.data.journey.expedition.supply==5,"campus purchase used")
		check(Slot.new(path).read()==game.data,"field-7 expedition reload")
		for suffix in [".0",".1"]:
			DirAccess.remove_absolute(path+suffix)
	start("Female")
	for place in State.City.NAMES:
		var info := State.City.Campus.info(place)
		if info.get("kind")=="street":
			for i in 5:
				visit(place,8,6)
				play(["confirm"])
				if i>=2:
					play(["other"])
				var action := "door/"+str(i)
				var target: String = State.City.gates(place)[Vector2i(State.City.Campus.DOORS[i],4)].name
				var options: Array = game.snapshot().practice.options
				check(options[i if i<2 else i-2].name.ends_with(State.City.NAMES[target]),place+" directory "+action)
				play([action,"confirm"])
				check(game.data.district==target,"directory arrival")
		if info.get("kind","street") in ["street","bedroom"]:
			continue
		visit(place)
		check(State.Life.activity(place,Vector2i(8,4))==info.service,"counter "+place)
		play(["confirm"])
		check(game.context!="field","active "+place)
		var options: Array = game.snapshot().practice.get("options",[])
		if not options.is_empty():
			check(options.size()<=4 and options[game.practice.cursor].enabled,"valid actions "+place)
		if info.service=="shop":
			play(["collect"])
			check(game.data.campus.poster==place,"unique print "+place)
		play(["back"])
	check(game.data.campus.prints.size()==State.Life.PRINTS.size(),"complete print catalogue")
	print("Residence checks: %d, failures: %d" % [checks,failed])
	quit(1 if failed else 0)
