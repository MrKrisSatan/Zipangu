extends SceneTree
const State = preload("res://core/state.gd")
const Slot = preload("res://core/slot.gd")
var failures := 0
var count := 0

func check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	test_admission()
	test_study()
	test_city()
	test_journey()
	test_duel()
	test_orientation()
	test_buildings()
	test_mesh()
	test_town_reader()
	test_texture_reader()
	test_inputs()
	test_profile()
	test_survey()
	var s := State.new()
	var cmd := s.command("left", "keyboard")
	check(s.apply(cmd) == "ok", "step")
	check(s.apply(cmd) == "duplicate", "repeat")
	cmd.id += "x"
	check(s.apply(cmd) == "stale", "stale")
	cmd = s.command("right", "touch")
	cmd.session_id += "x"
	check(s.apply(cmd) == "session", "session")
	cmd = s.command("right", "controller")
	cmd.context = "battle"
	check(s.apply(cmd) == "stale", "context")
	check(s.apply(s.command("pay", "mouse")) == "invalid", "action")
	check(s.apply(s.command("gear", "keyboard")) == "ok", "gear")
	check(s.apply(s.command("left", "keyboard")) == "ok" and s.data.steps == 1, "focus")
	check(s.apply(s.command("back", "controller")) == "ok", "close")
	var path := "user://test-" + s.session
	var slot := Slot.new(path)
	check(slot.save(s.data), "write")
	check(slot.save(s.data), "second generation")
	var file := FileAccess.open(path + ".0", FileAccess.WRITE)
	file.store_string("interrupted")
	file.close()
	var recovered := Slot.new(path)
	check(recovered.read() == s.data and recovered.warning != "", "recover previous")
	DirAccess.remove_absolute(path + ".0")
	DirAccess.remove_absolute(path + ".1")
	print("Native checks: ", count, ", failures: ", failures)
	quit(1 if failures else 0)

func test_inputs() -> void:
	var router := preload("res://platform/router.gd").new(false)
	var key := InputEventKey.new()
	key.keycode = KEY_W
	key.pressed = true
	check(router.route(key) == "up" and router.route(key) == "", "key once")
	key.pressed = false
	check(router.route(key) == "", "release")
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	pad.pressed = true
	check(router.route(pad) == "confirm" and router.route(pad) == "", "pad once")
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 0.2
	check(router.route(stick) == "", "deadzone")
	stick.axis_value = 0.9
	check(router.route(stick) == "right", "stick right")
	stick.axis_value = -0.9
	check(router.route(stick) == "left" and router.route(stick) == "", "stick edge")
	router.clear()
	check(router.route(stick) == "left", "reset")
	var panel := preload("res://ui/panel.gd").new()
	panel.targets["right"] = Rect2(0,0,48,48)
	panel.view = {"revision":17}
	panel.offset = Vector2(25,10)
	panel.scale_ui = 2
	var seen := []
	panel.chosen.connect(func(a,b,r): seen.append([a,b,r]))
	for phase in ["down","up","up"]:
		panel.pointer(1,Vector2(30,20),phase,"touch")
	check(seen == [["right","touch",17]], "scaled touch once")
	for phase in ["down","move","up"]:
		panel.pointer(1,Vector2(130 if phase=="move" else 30,20),phase,"touch")
	check(seen.size() == 1, "drag cancel")
	panel.pointer(1,Vector2(30,20),"down","touch")
	panel.pointer(1,Vector2(30,20),"cancel","touch")
	panel.pointer(1,Vector2(30,20),"up","touch")
	check(seen.size() == 1, "pointer cancel")
	panel.free()

func test_survey() -> void:
	var game := State.new()
	var path := "user://test-" + game.session
	var slot := Slot.new(path)
	game.persist = slot.save
	var reg := game.command("register","touch")
	reg.payload = {"name":"Rin","gender":"Female"}
	check(game.apply(reg) == "ok","survey profile")
	play(game,["Map","confirm","group/0","visit/garden"])
	for action in ["confirm","confirm","left","left","left","left","up","up","confirm","back",
			"right","right","right","right","right","right","right","right","confirm","back",
			"down","down","down","down","left","left","confirm","back","up","up","left","left","confirm","back"]:
		check(game.apply(game.command(action,"touch")) == "ok", "walk " + action)
	check(game.data.reward and game.data.found == 7, "survey reward")
	check("survey_jacket" in State.clothes(game.data), "collect jacket")
	var restarted := Slot.new(path)
	check(restarted.read() == game.data and restarted.warning == "", "resume survey")
	var before := restarted.generation
	game.persist = restarted.save
	game.apply(game.command("confirm","controller"))
	check(before == restarted.generation, "no second reward")
	game.apply(game.command("back","controller"))
	play(game,["Trainer","change","back"])
	check(game.snapshot().headwear == "Survey hat" and Slot.new(path).read() == game.data,"survey hat follows jacket and save")
	var copy := game.data.duplicate()
	game.persist = func(_next): return false
	check(game.apply(game.command("left","controller")) == "storage" and game.data == copy, "rollback")
	var bad := copy.duplicate()
	bad.x = 7
	bad.y = 5
	check(not slot.save(bad), "npc collision")
	var future := FileAccess.open(path+".1",FileAccess.WRITE)
	future.store_string('{"schema_version":2}')
	future.close()
	var unknown := Slot.new(path)
	unknown.read()
	check(unknown.locked and not unknown.save(copy), "future protected")
	for suffix in [".0",".1"]:
		DirAccess.remove_absolute(path+suffix)

func test_profile() -> void:
	var game := State.new()
	var path := "user://profile-test-"+game.session
	var slot := Slot.new(path)
	game.persist = slot.save
	var cmd := game.command("register","keyboard")
	cmd.payload = {"name":"  ","gender":"Female"}
	check(game.apply(cmd) == "invalid" and slot.generation == 0, "blank name")
	cmd.payload = {"name":"Alex","gender":"unknown"}
	check(game.apply(cmd) == "invalid", "unknown option")
	cmd.payload = {"name":"Alex","gender":"Female"}
	check(game.apply(cmd) == "ok" and game.data.profile.outfit == "academy_uniform", "first uniform")
	check(game.apply(cmd) == "duplicate", "no duplicate registration")
	var retry := game.command("register","touch")
	retry.payload = cmd.payload
	check(game.apply(retry) == "invalid", "no identity overwrite")
	var resumed := Slot.new(path).read()
	check(resumed == game.data and resumed.profile.name == "Alex" and resumed.profile.gender == "Female", "profile restore")
	var display := game.snapshot()
	display.data.profile.funds = 0
	check(game.data.profile.funds == 3000, "snapshot isolation")
	play(game,["Map","confirm","group/0","visit/garden"])
	for action in ["up","up","up","confirm","back"]:
		check(game.apply(game.command(action,"keyboard")) == "ok", "shop " + action)
	check(not game.data.profile.coat and game.data.profile.funds == 3000 and not game.pending_sale,"cancel purchase")
	game.apply(game.command("confirm","keyboard"))
	var buy := game.command("confirm","touch")
	game.persist = func(_d): return false
	check(game.apply(buy) == "storage" and game.pending_sale and game.data.profile.funds == 3000, "purchase rollback")
	game.persist = slot.save
	check(game.apply(buy) == "ok" and game.data.profile.funds == 600 and game.data.profile.coat, "buy once")
	check(game.apply(buy) == "duplicate", "purchase duplicate")
	check(game.snapshot().headwear == "Storm hood","coat includes storm hood")
	for action in ["back","confirm","back","Trainer","change"]:
		check(game.apply(game.command(action,"controller")) == "ok", "wardrobe " + action)
	check(game.data.profile.outfit == "academy_uniform" and game.data.profile.funds == 600, "switch back free")
	check(Slot.new(path).read() == game.data and game.snapshot().headwear == "Academy cap", "wardrobe resume")
	for suffix in [".0",".1"]:
		DirAccess.remove_absolute(path+suffix)

func test_texture_reader() -> void:
	var reader = preload("res://platform/heartgold.gd")
	var empty := PackedByteArray()
	check(reader.member(empty,0).is_empty(), "short NARC")
	check(reader.open_set(empty).is_empty(), "short BTX")
	var container := PackedByteArray()
	container.resize(64)
	for tag in {0:"NARC",16:"BTAF",36:"BTNF",44:"GMIF"}:
		var name: String = {0:"NARC",16:"BTAF",36:"BTNF",44:"GMIF"}[tag]
		for i in 4:
			container[tag+i] = name.unicode_at(i)
	container.encode_u32(8,64)
	container.encode_u32(20,20)
	container.encode_u32(24,1)
	container.encode_u32(32,12)
	container.encode_u32(40,8)
	container.encode_u32(48,20)
	check(reader.member(container,0).size() == 12, "bounded synthetic member")
	check(reader.member(container,1).is_empty(), "index limit")
	container.encode_u32(32,0xffffffff)
	check(reader.member(container,0).is_empty(), "oversized span")
	container.encode_u32(20,0xffff)
	check(reader.member(container,0).is_empty(), "bad names table")
	var block := PackedByteArray()
	block.resize(16)
	var pixels := PackedByteArray()
	pixels.resize(32)
	var colours := PackedByteArray()
	colours.resize(32)
	var bank := {"textures":{"test":0},"palettes":{"p":8},"block":block,"pixels":pixels,"colours":colours}
	block.encode_u16(2,(3<<10)|0x2000)
	colours.encode_u16(2,31)
	colours.encode_u16(4,31<<5)
	pixels[0] = 0x21
	var rgba: PackedByteArray = reader.decode(bank,"test","p",8)
	check(rgba.size() == 256 and rgba.decode_u32(0) == 0xff0000ff and rgba.decode_u32(4) == 0xff00ff00 and rgba[11] == 0, "I4 pixel order and alpha")
	block.encode_u16(2,2<<10)
	pixels[0] = 9
	rgba = reader.decode(bank,"test","p",8)
	check(rgba.size() == 256 and rgba.decode_u32(4) == 0xff00ff00 and rgba[11] == 255, "I2 palette and opaque zero")
	block.encode_u16(8,64)
	check(reader.decode(bank,"test","p",8).is_empty(), "palette offset")
	check(reader.decode(bank,"test","p",4096).is_empty(), "pixel cap")
	check(reader.decode(bank,"test","missing",8).is_empty(), "missing palette")
	check(reader.plan().size() == 101, "field subset coverage")
	check(reader.convert("res://project.godot") != "ok", "wrong source refused")

func test_town_reader() -> void:
	var reader = preload("res://platform/town.gd")
	var matrix := PackedByteArray([2,1,1,1,1,65,9,0,60,0,3,4,7,0,10,0])
	var cell: Dictionary = reader.locate(matrix,60)
	check(cell == {"x":1,"y":0,"altitude":4,"land":10}, "matrix section order")
	check(reader.locate(matrix,11).is_empty(), "missing town")
	for entry in [[0,0],[1,255],[2,0],[3,2],[4,250],[6,60],[14,255]]:
		var bad := matrix.duplicate()
		bad[entry[0]] = entry[1]
		if entry[0] == 14:
			bad[15] = 255
		check(reader.locate(bad,60).is_empty(), "invalid matrix %d" % entry[0])
	check(reader.locate(matrix.slice(0,-1),60).is_empty(), "short matrix")
	check(reader.locate(matrix+PackedByteArray([0]),60).is_empty(), "trailing matrix")
	var land := PackedByteArray()
	land.resize(20+2048+48+28+16)
	for pair in [[0,2048],[4,48],[8,28],[12,16],[16,0x1234],[20,0x8000],[2124,28],[2132,20],[2140,8]]:
		land.encode_u32(pair[0],pair[1])
	for pos in [2116,2136,2144]:
		var tag: String = {2116:"BMD0",2136:"MDL0",2144:"BDHC"}[pos]
		for i in 4:
			land[pos+i] = tag.unicode_at(i)
	land.encode_u16(2128,16)
	land.encode_u16(2130,1)
	var surface: Dictionary = reader.land_data(land)
	check(surface.get("buildings") == 1 and surface.tiles.size() == 2048, "land boundaries")
	check(not reader.permits(surface.tiles,Vector2i.ZERO) and reader.permits(surface.tiles,Vector2i.ONE), "foot grid")
	for pos in [Vector2i(-1,1),Vector2i(32,0),Vector2i(0,32)]:
		check(not reader.permits(surface.tiles,pos), "no row wrap")
	for pos in [0,4,8,12,16,18,2116,2124,2130,2132,2136,2140,2144,2148]:
		var bad := land.duplicate()
		bad[pos] ^= 1
		check(reader.land_data(bad).is_empty(), "invalid land section at %d" % pos)
	check(reader.land_data(land.slice(0,-1)).is_empty(), "truncated terrain")
	check(reader.land_data(land+PackedByteArray([0])).is_empty(), "trailing terrain")
	check(reader.land_data(PackedByteArray()).is_empty(), "empty land")

func test_study() -> void:
	var game := State.new()
	var register := game.command("register","touch")
	register.payload = {"name":"Lee","gender":"Male"}
	game.apply(register)
	play(game,["Map","confirm","group/0","visit/garden"])
	var initial := game.data.duplicate(true)
	game.persist = func(_d): return false
	game.apply(game.command("Map","keyboard"))
	game.apply(game.command("confirm","controller"))
	check(game.context == "field","missing pack keeps garden")
	game.grid.resize(2048)
	game.grid[State.Town.index_at(Vector2i(16,15))+1] = 128
	game.grid[State.Town.index_at(Vector2i(17,16))] = 21
	game.apply(game.command("Map","keyboard"))
	game.apply(game.command("confirm","controller"))
	check(game.context == "study","local study")
	for action in ["up","right"]:
		check(game.apply(game.command(action,"keyboard")) == "blocked","exclude blocked or special")
	check(game.apply(game.command("left","touch")) == "ok" and game.study == Vector2i(15,16),"study movement")
	check(game.apply(game.command("Trainer","touch")) == "invalid","study isolates tabs")
	game.apply(game.command("back","controller"))
	check(game.context == "field" and game.data == initial,"study preserves save")

func test_admission() -> void:
	var rules = State.Identity
	var game := State.new()
	var path := "user://academy-"+game.session
	var slot := Slot.new(path)
	game.persist = slot.save
	var reg := game.command("register","touch")
	reg.payload = {"name":"Lee","gender":"Female"}
	game.apply(reg)
	var old := game.data.duplicate(true)
	var legacy := Slot.new(path).read()
	check(legacy == old and not legacy.has("identity"),"old save stays unassigned")
	for action in ["Academy","confirm","right","back"]:
		check(game.apply(game.command(action,"keyboard")) == "ok","defer "+action)
	check(game.data == old and game.context == "field" and slot.generation == 1,"defer leaves original")
	for action in ["Academy","confirm","right","right","confirm","left","left","left","left",
			"left","left","left","confirm","right","confirm","back","confirm"]:
		check(game.apply(game.command(action,"controller")) == "ok","review "+action)
	check(game.context == "admission" and game.page == 3,"review required")
	var sign := game.command("confirm","touch")
	game.persist = func(_d): return false
	check(game.apply(sign) == "storage" and game.data == old and game.page == 3,"enrolment rollback")
	game.persist = slot.save
	check(game.apply(sign) == "ok" and game.apply(sign) == "duplicate","one signature")
	var id: Dictionary = game.data.identity
	check(id.house == "celebi" and id.background == "professor_assistant" and id.aim == "ranger","stable selection")
	check(game.data.profile == old.profile and Slot.new(path).read() == game.data,"upgrade preserves profile")
	check(slot.decode(path+".1").payload == old,"legacy backup retained")
	game.apply(game.command("Academy","touch"))
	game.apply(game.command("confirm","touch"))
	check(game.context != "admission" and game.context != "journal","no reroll or early reward")
	var bad := game.data.duplicate(true)
	bad.identity.house = "other"
	check(not slot.save(bad),"reject unknown house")
	bad = game.data.duplicate(true)
	bad.identity.entry = "report"
	check(not slot.save(bad),"reject premature event")
	bad = game.data.duplicate(true)
	bad.identity.licence = true
	check(not slot.save(bad),"no free licence")
	game.data.merge({"reward":true,"found":7,"met":true},true)
	for action in ["Academy","confirm","next","back","Academy","confirm"]:
		game.apply(game.command(action,"controller"))
	check(game.context == "journal" and game.data.identity.entry == "","social choice cancellable")
	var event := game.command("confirm","touch")
	game.persist = func(_d): return false
	check(game.apply(event) == "storage" and game.data.identity.entry == "","event rollback")
	game.persist = slot.save
	check(game.apply(event) == "ok" and game.apply(event) == "duplicate","one social entry")
	var restored := Slot.new(path).read()
	check(restored == game.data and restored.identity.entry == "report" and restored.reward,"journal survives restart")
	check(rules.award(restored.identity) == [130,90],"combined effects capped and rounded")
	check(rules.adjust(11,100) == 14 and rules.adjust(10,-100) == 8,"clamp once before rounding")
	var valid_combos := 0
	for house in rules.HOUSES:
		for background in rules.BACKGROUNDS:
			for aim in rules.AIMS:
				var item := {"house":house,"background":background,"aim":aim,"entry":"workshop"}
				var points: Array = rules.award(item)
				if rules.valid(item,true) and points[0] >= 75 and points[1] >= 75 and points.max() <= 130:
					valid_combos += 1
	check(valid_combos == 1024,"every identity has a valid workshop")
	var finished := State.new()
	finished.data = restored
	finished.apply(finished.command("Academy","controller"))
	finished.apply(finished.command("confirm","controller"))
	check(finished.context == "field" and finished.data == restored,"no second social entry after restart")
	var failed := FileAccess.open(path+"."+str(slot.generation%2),FileAccess.WRITE)
	failed.store_string("truncated")
	failed.close()
	var recovery := Slot.new(path)
	var fallback := recovery.read()
	check(fallback.has("identity") and fallback.identity.entry == "" and recovery.warning != "", "recover prior enrolled generation")
	for suffix in [".0",".1"]:
		DirAccess.remove_absolute(path+suffix)

func test_mesh() -> void:
	var reader = preload("res://platform/land_model.gd")
	var packet := PackedByteArray([64,34,35,36,0,0,0,0,16,0,240,255,1,0,2,0,3,0,0,0,
		255,3,0,0,40,65,0,0,1,0,0,0])
	var points: PackedByteArray = reader.vertices(packet)
	check(points.size() == 48 and points.decode_s32(16) == -64 and points.decode_s32(32) == -63,"signed vertex and delta")
	check(points.size() == 48 and points.decode_s16(46) == -16,"texture coordinate retained")
	for i in [0,8,15,24,27]:
		check(reader.vertices(packet.slice(0,i)).is_empty(),"truncated geometry")
	for change in [[0,254],[2,64],[4,4],[4,1],[25,0],[26,65]]:
		var bad := packet.duplicate()
		bad[change[0]] = change[1]
		check(reader.vertices(bad).is_empty(),"malformed primitive")
	for kind in 4:
		var p := PackedByteArray([64,36,36,36,kind,0,0,0,0,0,0,0,1,0,0,0,2,0,0,0])
		p.append_array(PackedByteArray([65,0,0,0]) if kind == 0 else PackedByteArray([36,65,0,0,3,0,0,0]))
		var out: PackedByteArray = reader.vertices(p)
		check(out.size() == (48 if kind == 0 else 96),"triangulate mode %d" % kind)
	check(reader.bindings(PackedByteArray([4,0,5,0,1]),1,1) == [0],"material binding")
	for raw in [[4,0],[4,0,5,0,5,0,1],[4,1,5,0,1],[4,0,5,1,1],[5,0,1],[4,0,5,0,1,5]]:
		check(reader.bindings(PackedByteArray(raw),1,1).is_empty(),"bad binding")
	check(reader.convert_model(PackedByteArray(),{}).is_empty(),"missing model")
	check(reader.unpack(PackedByteArray([64,64,3,0])).is_empty(),"incomplete cache")
	var block := PackedByteArray()
	block.resize(16)
	block.encode_u16(2,(6<<10)|(1<<7))
	var colours := PackedByteArray()
	colours.resize(16)
	colours.encode_u16(2,31)
	var pixels := PackedByteArray()
	pixels.resize(128)
	pixels[0] = 249
	var bank := {"textures":{"x":0},"palettes":{"p":8},"block":block,"pixels":pixels,"colours":colours}
	var rgba: PackedByteArray = reader.HG.decode(bank,"x","p",8,16)
	check(rgba.size() == 512 and rgba[0] == 255 and rgba[3] == 255 and rgba[7] == 0,"rectangular A5I3")
	check(reader.HG.decode(bank,"x","p",8,8).is_empty(),"texture size mismatch")

func test_city() -> void:
	var game := State.new()
	var path := "user://city-"+game.session
	var slot := Slot.new(path)
	game.persist = slot.save
	var reg := game.command("register","touch")
	reg.payload = {"name":"Lee","gender":"Male"}
	game.apply(reg)
	# Build a genuine pre-campus garden checkpoint for the migration cases.
	game.data.erase("district")
	game.data.erase("campus")
	for i in 4:
		game.apply(game.command("down","controller"))
	var garden := game.data.duplicate(true)
	var cross := game.command("down","controller")
	game.persist = func(_d): return false
	check(game.apply(cross) == "storage" and game.data == garden,"city exit rollback")
	game.persist = slot.save
	check(game.apply(cross) == "ok" and game.apply(cross) == "duplicate","single park entry")
	check(game.data.get("district") == "park" and game.data.steps == 5,"garden south to park")
	check(Slot.new(path).read() == game.data and slot.decode(path+".1").payload == garden,"legacy to city")
	var bad := game.data.duplicate(true)
	bad.district = "johto"
	check(not slot.save(bad),"cannot teleport to region")
	bad.district = "park"
	bad.x = 8
	bad.y = 4
	check(not slot.save(bad),"cannot spawn inside fountain")
	var city = State.City
	var traversed := 0
	for place in city.NAMES:
		if city.region(place) != "" or not city.Campus.info(place).is_empty():
			continue
		var gates: Dictionary = city.gates(place)
		var start: Vector2i = gates.keys()[0] if not gates.is_empty() else city.LAB_LANDING
		var seen := {start:true}
		var todo := [start]
		while not todo.is_empty():
			var p: Vector2i = todo.pop_back()
			for dir in State.DIR.values():
				var step: Vector2i = p+dir
				if not seen.has(step) and State.can_stand(place,step):
					seen[step] = true
					todo.append(step)
		for gate in gates:
			check(seen.has(gate),place+" connected gate")
			var target: Dictionary = gates[gate]
			if target.get("campus",false):
				continue
			var actor := State.new()
			actor.data = garden.duplicate(true)
			actor.data.merge({"district":place,"x":gate.x,"y":gate.y},true)
			var status := actor.apply(actor.command("confirm","touch"))
			if status == "ok" and actor.data.district == target.name and State.valid(actor.data):
				traversed += 1
			check(actor.data.profile == garden.profile and actor.data.found == garden.found,"travel preserves profile")
			actor.apply(actor.command("confirm","touch"))
			check(actor.data.district == place and actor.data.x == gate.x and actor.data.y == gate.y,"route returns")
	check(traversed == 32,"all paths work both ways")
	game.apply(game.command("confirm","keyboard"))
	check(game.data.district == "garden" and game.data.x == 8 and game.data.y == 10,"return to garden")
	game.apply(game.command("Academy","controller"))
	for i in 5:
		game.apply(game.command("confirm","controller"))
	check(game.data.has("identity") and Slot.new(path).read() == game.data,"enrol after walking")
	game.apply(game.command("down","controller"))
	check(game.data.district == "park" and Slot.new(path).read() == game.data,"enrolled travel")
	var signed_path := path+"-signed"
	var signed_slot := Slot.new(signed_path)
	var signed_game := State.new()
	signed_game.data = game.data.duplicate(true)
	signed_game.data.erase("district")
	signed_game.data.x = 8
	signed_game.data.y = 10
	var signed_before := signed_game.data.duplicate(true)
	check(signed_slot.save(signed_before) and signed_slot.decode(signed_path+".1").schema_version == 2,"field-2 fixture")
	signed_game.persist = signed_slot.save
	signed_game.apply(signed_game.command("down","controller"))
	check(signed_slot.decode(signed_path+".0").schema_version == 3 and Slot.new(signed_path).read() == signed_game.data,"field-2 city migration")
	var interrupted := FileAccess.open(signed_path+".0",FileAccess.WRITE)
	interrupted.store_string("{")
	interrupted.close()
	check(Slot.new(signed_path).read() == signed_before,"damaged field-3 falls back to field-2")
	for suffix in [".0",".1"]:
		DirAccess.remove_absolute(signed_path+suffix)
	var store := State.new()
	store.data = game.data.duplicate(true)
	store.data.merge({"district":"shopping","x":12,"y":4},true)
	store.apply(store.command("confirm","touch"))
	check(store.pending_sale,"same coat counter")
	store.apply(store.command("confirm","touch"))
	check(store.data.profile.coat and store.data.profile.funds == 600,"shared shop funds")
	store.apply(store.command("confirm","touch"))
	check(not store.pending_sale,"no duplicate coat")
	for suffix in [".0",".1"]:
		DirAccess.remove_absolute(path+suffix)

func test_buildings() -> void:
	var reader = State.Town.Houses
	var fixture := PackedByteArray()
	fixture.resize(48)
	fixture.encode_u32(0,21)
	fixture.encode_s32(4,-32768)
	for i in [28,32,36]:
		fixture.encode_s32(i,4096)
	var one: PackedByteArray = reader.placements(fixture)
	check(one.size() == 13 and one.decode_s32(1) == -32768,"placement fraction and sign")
	for field in [0,7,16,28,32,36,40]:
		var bad := fixture.duplicate()
		bad[field] ^= 64
		check(reader.placements(bad).is_empty(),"reject unsupported placement")
	check(reader.placements(fixture.slice(0,-1)).is_empty(),"truncated placement")
	check(reader.unpack(one).is_empty(),"partial model cache")
	check(reader.block(fixture).is_empty(),"bad building container")
	check(reader.convert(fixture,fixture,{}).is_empty(),"incomplete town")

func prepared_game():
	var game := State.new()
	var cmd := game.command("register","touch")
	cmd.payload = {"name":"Ren","gender":"Male"}
	game.apply(cmd)
	game.data.erase("campus")
	game.data.merge({"district":"hall","x":8,"y":6},true)
	game.data.identity = State.Identity.start()
	return game

func test_orientation() -> void:
	var game = prepared_game()
	var path: String = "user://orientation-"+game.session
	var slot := Slot.new(path)
	game.persist = slot.save
	check(slot.save(game.data),"pre-orientation checkpoint")
	var before: Dictionary = game.data.duplicate(true)
	for a in ["confirm","right","confirm","back","back"]:
		check(game.apply(game.command(a,"controller")) == "ok","starter browse")
	check(game.context == "field" and game.data == before,"no implicit choice")
	for a in ["confirm","right","confirm"]:
		game.apply(game.command(a,"keyboard"))
	check(game.context == "pledge" and not game.data.has("party"),"explicit starter confirmation")
	var accept = game.command("confirm","touch")
	game.persist = func(_d): return false
	check(game.apply(accept) == "storage" and game.data == before and game.context == "pledge","claim rollback")
	game.persist = slot.save
	check(game.apply(accept) == "ok" and game.apply(accept) == "duplicate","one academy claim")
	check(game.data.party.starter == "pikachu" and game.data.party.level == 5,"chosen partner")
	check(Slot.new(path).read() == game.data and slot.decode(path+".1").payload == before,"field-3 to field-4")
	var bad: Dictionary = game.data.duplicate(true)
	bad.party.starter = "cleffa"
	check(not slot.save(bad),"no rival party import")
	bad = game.data.duplicate(true)
	bad.party.pp[0] = -1
	check(not slot.save(bad),"no negative PP")
	bad = game.data.duplicate(true)
	bad.party.licence = true
	check(not slot.save(bad),"no unearned licence flag")
	game.apply(game.command("confirm","keyboard"))
	check(game.context != "starter","no second starter")
	if game.context == "dialogue":
		game.apply(game.command("back","touch"))
	game.data.district = "battle"
	check(slot.save(game.data),"arena checkpoint")
	var start: Dictionary = game.data.duplicate(true)
	for a in ["confirm","confirm"]:
		game.apply(game.command(a,"controller"))
	check(game.context == "battle","Dyanari practical")
	var stale = game.command("confirm","touch")
	var first = game.command("confirm","controller")
	check(game.apply(first) == "ok" and game.apply(first) == "duplicate","no repeat attack")
	check(game.apply(stale) == "stale","second screen stale attack")
	check(game.apply(game.command(first.action,"touch")) == "invalid","prior turn ID")
	check(game.apply(game.command("Trainer","keyboard")) == "invalid","no field actions in battle")
	check(Slot.new(path).read() == start,"interruption returns to pre-battle checkpoint")
	var turn: Dictionary
	for i in 32:
		if game.context != "battle":
			break
		turn = game.snapshot().practice
		var action = game.command("confirm","controller")
		game.persist = func(_d): return false
		if game.apply(action) == "storage":
			check(game.snapshot().practice == turn and game.data == start,"atomic final turn")
			game.persist = slot.save
			check(game.apply(action) == "ok","final turn retry")
			break
	check(game.context == "results" and game.data.party.practical in ["won","lost"],"licence earned")
	check(Slot.new(path).read() == game.data,"recorded once")
	game.apply(game.command("confirm","touch"))
	game.data.district = "medical"
	game.apply(game.command("confirm","keyboard"))
	check(game.data.party.hp == State.Trial.STATS.pikachu[0] and game.data.party.pp[0] == 30,"Centre restores HP and PP")
	for suffix in [".0",".1"]:
		DirAccess.remove_absolute(path+suffix)

func test_duel() -> void:
	var rules = State.Trial
	for id in rules.STARTERS:
		var party: Dictionary = rules.claim(id)
		var a: Dictionary = rules.begin(party)
		var b: Dictionary = rules.begin(party)
		for i in 40:
			if a.result != "":
				break
			rules.resolve(a,0)
			rules.resolve(b,0)
		check(a == b and a.result != "","seeded duel "+id)
		check(party == rules.claim(id),"encounter isolation")
		var passive: Dictionary = rules.begin(party)
		for i in 40:
			if passive.result != "":
				break
			rules.resolve(passive,1)
		check(passive.result == "lost","status-only loss "+id)
	var duel: Dictionary = rules.begin(rules.claim("eevee"))
	var full := duel.duplicate(true)
	check(not rules.resolve(duel,2) and duel == full,"no waste at full health")
	duel.hero.hp = 3
	check(rules.resolve(duel,2) and duel.potions == 1 and duel.hero.hp > 3,"potion consumes turn")
	duel.hero.pp[0] = 0
	var spent := duel.duplicate(true)
	check(not rules.resolve(duel,0) and duel == spent,"depleted move blocked")
	duel.hero.pp = [0,0]
	check(rules.resolve(duel,0),"struggle prevents lock")
	var lose = prepared_game()
	lose.data.party = rules.claim("eevee")
	lose.data.district = "battle"
	for a in ["confirm","confirm"]:
		lose.apply(lose.command(a,"touch"))
	for i in 40:
		if lose.context != "battle":
			break
		lose.apply(lose.command(lose.snapshot().practice.options[1].id,"touch"))
	check(lose.data.party.practical == "lost" and lose.context == "results","loss grants licence")
	lose.apply(lose.command("confirm","keyboard"))
	lose.apply(lose.command("confirm","keyboard"))
	check(lose.context == "dialogue","fainted partner needs care")
	lose.apply(lose.command("back","keyboard"))
	lose.data.district = "medical"
	lose.apply(lose.command("confirm","touch"))
	lose.apply(lose.command("back","touch"))
	lose.data.district = "battle"
	for a in ["confirm","confirm"]:
		lose.apply(lose.command(a,"touch"))
	check(lose.practice.first == false,"repeat is a practice match")
	for i in 40:
		if lose.context != "battle":
			break
		lose.apply(lose.command("confirm","controller"))
	check(lose.practice.duel.result == "won" and lose.data.party.practical == "lost","rematch preserves first result")
	check(lose.data.profile.funds == 3000 and lose.data.party.potions == 2,"no extra rematch reward")
	var visitor = prepared_game()
	visitor.data.erase("identity")
	visitor.apply(visitor.command("confirm","touch"))
	check(visitor.context == "dialogue" and not visitor.data.has("party"),"enrolment precedes orientation")
	for id in rules.STARTERS:
		var student = prepared_game()
		for action in ["confirm","choose_"+id,"claim"]:
			student.apply(student.command(action,"touch"))
		check(student.data.party == rules.claim(id),"touch selection "+id)
		var altered: Dictionary = student.snapshot()
		altered.data.party.pp[0] = 0
		check(student.data.party.pp[0] > 0,"party snapshot isolated")

func play(game, actions: Array) -> void:
	for a in actions:
		var result: String = game.apply(game.command(a,"controller"))
		check(result == "ok",str(a)+" in "+game.context+" "+result)

func test_journey() -> void:
	var game = prepared_game()
	var path: String = "user://trip-"+game.session
	var slot := Slot.new(path)
	game.data.district = "park"
	game.data.party = State.Trial.claim("eevee")
	check(game.snapshot().headwear == "Academy cap","uniform hat")
	check(game.apply(game.command("route/kanto","touch")) == "invalid","no unlicensed flight")
	play(game,["confirm"])
	check(game.context == "dialogue","practical required")
	play(game,["back"])
	game.data.party.practical = "lost"
	var prior: Dictionary = game.data.duplicate(true)
	check(slot.save(prior),"field-4 prior")
	game.persist = slot.save
	game.prepare = slot.prepare
	play(game,["confirm","route/kanto","back","back"])
	check(game.context == "field" and game.data == prior and slot.generation == 1,"cancel does not register")
	play(game,["confirm"])
	check(game.apply(game.command("route/hoenn","touch")) == "invalid","unavailable destination")
	play(game,["route/kanto"])
	check(game.apply(game.command("resume/kanto","touch")) == "invalid","no unvisited resume")
	var fly = game.command("land/kanto","touch")
	game.prepare = func(_d,_id,_key,_action): return false
	check(game.apply(fly) == "storage" and game.data == prior and slot.generation == 1,"intent failure")
	game.prepare = slot.prepare
	game.persist = func(_d): return false
	check(game.apply(fly) == "storage" and game.data == prior and game.context == "ticket","arrival write rollback")
	var reader := Slot.new(path)
	check(reader.read() == prior and "interrupted" in reader.warning,"interruption leaves safe origin")
	game.persist = slot.save
	var stale = game.command("land/kanto","keyboard")
	check(game.apply(fly) == "ok" and game.apply(fly) == "duplicate" and game.apply(stale) == "stale","single destination commit")
	check(game.data.has("journey"),"registered")
	if not game.data.has("journey"):
		return
	check(game.data.district == "kanto" and Vector2i(game.data.x,game.data.y) == State.City.LAB_LANDING,"Pallet landing")
	check(game.data.journey.roster.claims.is_empty() and game.data.party == prior.party and game.data.profile == prior.profile,"no automatic gifts or fees")
	check(slot.decode(path+".0").schema_version == 5 and Slot.new(path).read() == game.data,"field-5 reload")
	play(game,["confirm","confirm","select/squirtle","back","back"])
	check(game.data.journey.roster.claims.is_empty(),"defer lab partner")
	play(game,["confirm","select/bulbasaur"])
	var accept = game.command("confirm","controller")
	game.persist = func(_d): return false
	check(game.apply(accept) == "storage" and game.data.journey.roster.team == ["academy"],"deposit rolls back")
	game.persist = slot.save
	check(game.apply(accept) == "ok" and game.apply(accept) == "duplicate","one local claim")
	check(game.data.journey.roster.pc == ["academy"] and game.data.journey.roster.team == ["kanto"],"regional transfer")
	play(game,["withdraw/academy","back","down","left","Contacts","confirm","route/johto","land/johto"])
	var k: Dictionary = game.data.journey.visits.kanto.duplicate()
	check([k.x,k.y,k.facing] == [11,5,"left"],"remember Pallet")
	play(game,["confirm","confirm","select/cyndaquil","enrol/cyndaquil"])
	check(game.data.journey.roster.pc == ["kanto","academy"],"deposit a full current team")
	check(game.apply(game.command("deposit/johto","touch")) == "invalid","last team member protected")
	play(game,["back","down","flight","route/park","confirm"])
	check(game.data.district == "park" and Vector2i(game.data.x,game.data.y) == State.City.PARK_LANDING,"free home flight")
	play(game,["right","Party","confirm","withdraw/academy","back","Contacts","confirm","route/kanto","resume/kanto"])
	check([game.data.x,game.data.y,game.data.journey.facing] == [11,5,"left"],"resume exactly")
	check(game.data.journey.visits.johto.y == 5 and game.data.party == prior.party and game.data.profile == prior.profile,"preserved Johto and licence")
	play(game,["confirm"])
	check(game.context == "dialogue","no second Pallet claim")
	play(game,["back","flight","route/park","confirm"])
	game.data.journey.visits.johto.revision = "removed"
	play(game,["flight","route/johto"])
	check("unavailable" in game.snapshot().practice.text,"explain stale location")
	play(game,["resume/johto"])
	check(game.data.x == 12 and game.data.y == 4 and Slot.new(path).read() == game.data,"safe lab fallback and reload")
	check(game.data.journey.training.xp == 140 and game.data.journey.training.level == 2,"two unique lab visits only")
	play(game,["Quests","confirm","talents","confirm","preview","confirm","preview","confirm","back","picnic","share","back","back"])
	check(game.data.journey.training.friendship_bp > 200000 and Slot.new(path).read() == game.data,"friendship perk and persistence")
	check(game.apply(game.command("market","touch")) == "invalid","no remote shopping")
	play(game,["flight","route/kanto","land/kanto","Bag","confirm","buy","lot/1/0"])
	var sale = game.command("trade/1/0","touch")
	var wallet: int = game.data.profile.funds
	game.persist = func(_d): return false
	check(game.apply(sale) == "storage" and game.data.profile.funds == wallet,"market rollback")
	game.persist = slot.save
	check(game.apply(sale) == "ok" and game.apply(sale) == "duplicate","buy once")
	check(game.data.profile.funds == wallet-220 and game.data.journey.market.balls == 1,"inventory and funds")
	play(game,["sell","lot/-1/1","trade/-1/1","invoice","case/expose_smuggling","give/expose_smuggling","back","back"])
	check(game.data.profile.funds == wallet-40 and game.data.journey.market.balls == 0,"market spread")
	check(game.data.journey.market.branch == "expose_smuggling" and Slot.new(path).read() == game.data,"persist invoice")
	play(game,["flight","route/park","land/park","flight","route/johto","resume/johto"])
	check(game.data.journey.training.xp == 140 and game.data.profile.funds == wallet-40,"no XP or cash reset")
	var bad: Dictionary = game.data.duplicate(true)
	bad.journey.roster.pc.append("academy")
	check(not slot.save(bad),"no duplicate slots")
	bad = game.data.duplicate(true)
	bad.journey.visits.erase("kanto")
	check(not slot.save(bad),"no claim without visit")
	bad = game.data.duplicate(true)
	bad.journey.visits.johto.x = 1.5
	check(not slot.save(bad),"no fractional point")
	game.data.merge({"district":"hall","x":8,"y":5},true)
	play(game,["flight"])
	check(game.context == "dialogue" and game.data.district == "hall","exit hall first")
	for suffix in [".0",".1"]:
		DirAccess.remove_absolute(path+suffix)
