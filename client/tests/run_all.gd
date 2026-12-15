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
	test_inputs()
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
	for action in ["confirm","confirm","left","left","left","left","up","up","confirm","back",
			"right","right","right","right","right","right","right","right","confirm","back",
			"down","down","down","down","left","left","confirm","back","up","up","left","left","confirm","back"]:
		check(game.apply(game.command(action,"touch")) == "ok", "walk " + action)
	check(game.data.reward and game.data.found == 7, "survey reward")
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
