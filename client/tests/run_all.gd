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
	reg.payload = {"name":"Rin","gender":"Non-binary"}
	check(game.apply(reg) == "ok","survey profile")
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
	cmd.payload = {"name":"  ","gender":"Girl"}
	check(game.apply(cmd) == "invalid" and slot.generation == 0, "blank name")
	cmd.payload = {"name":"Alex","gender":"unknown"}
	check(game.apply(cmd) == "invalid", "unknown option")
	cmd.payload = {"name":"Alex","gender":"Girl"}
	check(game.apply(cmd) == "ok" and game.data.profile.outfit == "academy_uniform", "first uniform")
	check(game.apply(cmd) == "duplicate", "no duplicate registration")
	var retry := game.command("register","touch")
	retry.payload = cmd.payload
	check(game.apply(retry) == "invalid", "no identity overwrite")
	var resumed := Slot.new(path).read()
	check(resumed == game.data and resumed.profile.name == "Alex" and resumed.profile.gender == "Girl", "profile restore")
	var display := game.snapshot()
	display.data.profile.funds = 0
	check(game.data.profile.funds == 3000, "snapshot isolation")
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
	for action in ["back","confirm","back","Trainer","change"]:
		check(game.apply(game.command(action,"controller")) == "ok", "wardrobe " + action)
	check(game.data.profile.outfit == "academy_uniform" and game.data.profile.funds == 600, "switch back free")
	check(Slot.new(path).read() == game.data, "wardrobe resume")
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
