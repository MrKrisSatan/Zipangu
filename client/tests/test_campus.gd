extends SceneTree
## Walk the campus without a save, imported graphics, enrolment or a tram.
const State = preload("res://core/state.gd")
const City = State.City
const Campus = City.Campus
var failed := 0
var checks := 0
var tiles := 0
var crossings := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func check_spawn(gender: String) -> void:
	var game := State.new()
	var enrol := game.command("register","touch")
	enrol.payload = {"name":"Ashby","gender":gender}
	check(game.apply(enrol) == "ok","register "+gender)
	check(game.data.get("district") == gender.to_lower()+"_room" and game.data.x == 8 and game.data.y == 6,
		"private bedroom for "+gender)
	var cross := ["right",13] if gender == "Male" else ["left",21]
	for leg in [["down",7],cross,["down",6],["left",5],["up",6]]:
		for i in leg[1]:
			check(game.apply(game.command(leg[0],"controller")) == "ok","walk from "+gender+" bedroom")
	check(game.data.district == "garden" and game.data.x == 8 and game.data.y == 6,
		"reach Survey Garden before selecting a house")
	var other := "female_dorms" if gender == "Male" else "male_dorms"
	game.data.merge({"district":other,"x":12,"y":4},true)
	var before := game.data.duplicate(true)
	game.apply(game.command("confirm","keyboard"))
	check(game.data == before and game.context == "dialogue","privacy at "+other)

func check_path(place: String, start: Vector2i) -> void:
	var exits := City.gates(place)
	var reached := {start:true}
	var queue := [start]
	while not queue.is_empty():
		var tile: Vector2i = queue.pop_back()
		for direction in State.DIR:
			if exits.has(tile) and direction == City.OUT[exits[tile].port]:
				continue
			var next: Vector2i = tile+State.DIR[direction]
			if not reached.has(next) and State.can_stand(place,next):
				reached[next] = true
				queue.append(next)
	tiles += reached.size()
	for tile in exits:
		var gate: Dictionary = exits[tile]
		var back: Dictionary = City.gates(gate.name).get(gate.arrival,{})
		check(reached.has(tile) and State.can_stand(place,tile),place+" doorway accessible")
		check(back.get("name") == place and back.get("arrival") == tile,place+" paired exit")
		check(City.crossing(place,tile,"confirm") and City.crossing(place,tile,City.OUT[gate.port]),
			place+" direction and Check")
		crossings += 1
	var info := Campus.info(place)
	if info.is_empty():
		return
	for x in 17:
		for y in 11:
			var tile := Vector2i(x,y)
			if City.walkable(place,tile):
				check(reached.has(tile),"%s isolated tile %s" % [place,tile])
	if info.kind == "street":
		for x in Campus.DOORS:
			check(exits.has(Vector2i(x,4)) and not City.walkable(place,Vector2i(x,3)),place+" shopfront")
	else:
		check(exits.size() == 1 and exits.has(Campus.SOUTH),place+" south exit")
		if info.kind == "bedroom":
			for fixture in ["bed","desk","wardrobe","dorm_mate"]:
				check(reached.keys().any(func(p): return City.Plan.nearby(place,p) == fixture),place+" "+fixture)
		else:
			var counter := Vector2i(8,4)
			check(reached.has(counter) and City.Plan.nearby(place,counter) == "staff",place+" reachable service")

func _initialize() -> void:
	for gender in State.GENDERS:
		check_spawn(gender)
	var visited := {"garden":Vector2i(8,6)}
	var queue := ["garden"]
	while not queue.is_empty():
		var place: String = queue.pop_back()
		check_path(place,visited[place])
		for gate in City.gates(place).values():
			if not visited.has(gate.name):
				visited[gate.name] = gate.arrival
				queue.append(gate.name)
	var venues := 0
	var shops := 0
	var streets := 0
	var halls := 0
	var clubs := 0
	var services := {}
	for place in City.NAMES:
		if City.region(place) != "":
			continue
		check(visited.has(place),place+" connected to garden")
		var info := Campus.info(place)
		if info.is_empty():
			continue
		check(info.district in Campus.STREETS and not info.text.is_empty(),place+" directory listing")
		if info.kind == "street":
			streets += 1
			continue
		venues += 1
		if info.commercial:
			shops += 1
		if info.kind == "hall":
			halls += 1
		if info.kind == "clubhouse":
			clubs += 1
		check(not info.service.is_empty() and info.private == (info.kind == "bedroom"),place+" service and access")
		services[info.service] = true
	for house in State.Identity.HOUSES:
		for prefix in ["male_","female_","club_"]:
			check(Campus.info(prefix+house).get("house") == house,prefix+house)
	for id in Campus.TRAM:
		check(Campus.info(id).get("service") == "tram",id)
	for id in ["wardrobe","coat","balls","shop","heal","pc","class","battle","spar","rest","study","tram","identity"]:
		check(services.has(id),"service "+id)
	check(venues >= 100 and shops >= 40,"city scale")
	check(Campus.STREETS.size() == 11 and halls == 8 and clubs == 4,"districts and houses")
	print("Campus: %d streets, %d venues, %d commercial, %d tiles, %d directed gates" % [streets,venues,shops,tiles,crossings])
	print("Campus checks: %d, failures: %d" % [checks,failed])
	quit(1 if failed else 0)
