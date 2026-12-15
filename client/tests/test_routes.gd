extends SceneTree
## Run without a graphics cache or saved character.
const City = preload("res://core/city.gd")
const Field = preload("res://game/promenade.gd")
const State = preload("res://core/state.gd")
var checks := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(message)

func check_map(place: String, start: Vector2i) -> void:
	var reached := {start:true}
	var pending := [start]
	while not pending.is_empty():
		var tile: Vector2i = pending.pop_back()
		for step in State.DIR.values():
			var neighbour: Vector2i = tile+step
			if not reached.has(neighbour) and City.walkable(place,neighbour):
				reached[neighbour] = true
				pending.append(neighbour)
	for x in 17:
		for y in 11:
			var tile := Vector2i(x,y)
			if City.walkable(place,tile) or City.grass(place,tile):
				check(reached.has(tile),"%s inaccessible tile %s" % [place,tile])
			if City.grass(place,tile):
				check(place.ends_with("_route"),"grass outside a trail")
	for tile in City.gates(place):
		check(reached.has(tile),place+" inaccessible gate")
	var field := Field.new()
	var pose := {"district":place,"x":start.x,"y":start.y,"steps":0}
	field.show_state(pose)
	for direction in State.DIR:
		pose.turn_to = direction
		field.show_state(pose)
		check(field.world == Vector2(start) and field.face == State.Journey.FACES[direction],
			place+" stationary turn "+direction)
	field.free()

func check_link(south: String, north: String) -> void:
	for pair in [[south,north,"north","south","up"],[north,south,"south","north","down"]]:
		var tile: Vector2i = City.PORTS[pair[2]]
		var gate: Dictionary = City.gates(pair[0]).get(tile,{})
		check(gate.get("name") == pair[1] and gate.get("arrival") == City.PORTS[pair[3]],
			"%s connects to %s" % [pair[0],pair[1]])
		for action in ["confirm","up","down","left","right"]:
			check(City.crossing(pair[0],tile,action) == (action in ["confirm",pair[4]]),
				"%s gate action %s" % [pair[0],action])

func _initialize() -> void:
	check(City.region("park") == "" and City.gates("park").size() == 5,"city links preserved")
	var gyms := {"kanto":"pewter","johto":"violet"}
	for lab in gyms:
		var route: String = lab+"_route"
		var gym: String = gyms[lab]
		for place in [lab,route,gym]:
			check(City.region(place) == lab,place+" region")
			check_map(place,City.LAB_LANDING if place == lab else City.PORTS.south)
		check_link(lab,route)
		check_link(route,gym)
		var pos := City.LAB_LANDING
		for leg in [["down",2],["left",4],["up",6]]:
			for i in leg[1]:
				pos += State.DIR[leg[0]]
				check(City.walkable(lab,pos),lab+" path from landing")
		check(pos == City.PORTS.north,lab+" north exit")
		for y in 11:
			var tile := Vector2i(8,y)
			check(City.walkable(route,tile) and not City.grass(route,tile),route+" clear path")
			if y >= 5:
				check(City.walkable(gym,tile),gym+" open entrance")
		for x in [7,9]:
			check(City.grass(route,Vector2i(x,6)),route+" tall grass by the path")
	print("Routes checks: ",checks,", failures: ",failed)
	quit(1 if failed else 0)
