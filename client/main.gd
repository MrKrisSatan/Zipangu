extends Node
const State = preload("res://core/state.gd")
const Slot = preload("res://core/slot.gd")
const PanelView = preload("res://ui/panel.gd")
const Router = preload("res://platform/router.gd")
const Island = preload("res://game/island.gd")
const LocalGarden = preload("res://game/garden.gd")
const FieldSource = preload("res://platform/heartgold.gd")
const MODES := ["Single","Side by side","Stacked","Two windows"]
var state := State.new()
var input := Router.new()
var slot := Slot.new("user://garden.zipangusave")
var field := PanelView.new()
var gear := PanelView.new()
var viewport := SubViewport.new()
var surface := SubViewportContainer.new()
var island
var promenade := preload("res://game/promenade.gd").new()
var local_art := false
var desktop: Window
var mode := 1
var swapped := false
var bridge: Object
var import_thread := Thread.new()
var attached := false
var info := ""
var testing := false
var arrival := preload("res://ui/arrival.gd").new()
var look := "down"
var pivot := ""
var held_direction := ""
var held_source := ""
var countdown := 0.0

func _ready() -> void:
	Engine.max_fps = 60
	testing = "--smoke" in OS.get_cmdline_user_args()
	if not testing:
		var prior := slot.read()
		if not prior.is_empty():
			state.data = prior
			if State.City.region(prior.get("district","garden")) != "":
				look = prior.journey.facing
		info = slot.warning
		state.persist = slot.save
		state.prepare = slot.prepare
		mode = input.prefs.get_value("display","mode",0 if OS.get_name()=="Android" else 1)
		swapped = input.prefs.get_value("display","swap",false)
	else:
		input = Router.new(false)
	add_child(field)
	add_child(gear)
	gear.gear = true
	surface.stretch = true
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(surface)
	surface.show_behind_parent = true
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.add_child(viewport)
	viewport.own_world_3d = true
	surface.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var images := {} if testing and "--field-smoke" not in OS.get_cmdline_user_args() else FieldSource.load_images()
	if not images.is_empty():
		local_art = true
		island = LocalGarden.new()
		state.grid = State.Town.load_grid()
		island.setup(images,state.grid)
		field.imported = true
		field.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		field.art = island.art
		field.land = island.has_mesh
		gear.land = island.has_mesh
		arrival.imported = true
		print("Verified field cache loaded: ",images.size())
	else:
		island = Island.new()
	viewport.add_child(island)
	if local_art:
		promenade.art = island.art
	viewport.add_child(promenade)
	field.chosen.connect(dispatch)
	field.direction.connect(direction)
	gear.chosen.connect(dispatch)
	get_window().size_changed.connect(layout)
	get_window().focus_exited.connect(clear_inputs)
	Input.joy_connection_changed.connect(func(_id,_on): clear_inputs())
	if DisplayServer.has_feature(DisplayServer.FEATURE_SUBWINDOWS) and OS.get_name() != "Android":
		desktop = Window.new()
		desktop.title = "Zipangu   /   Companion"
		desktop.size = Vector2i(480,640)
		desktop.min_size = Vector2i(340,320)
		desktop.visible = false
		add_child(desktop)
		desktop.close_requested.connect(fallback)
		desktop.focus_exited.connect(clear_inputs)
		desktop.size_changed.connect(layout)
		desktop.window_input.connect(_input)
	if Engine.has_singleton("ZipanguDisplay"):
		bridge = Engine.get_singleton("ZipanguDisplay")
		gear.native = true
		bridge.connect("displayEvent",native_event,CONNECT_DEFERRED)
	if mode == 3 and not desktop:
		mode = 0
	add_child(arrival)
	arrival.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arrival.enrol.connect(register)
	arrival.visible = not state.data.has("profile")
	arrival.notice = "Save locked. Check files." if slot.locked else ""
	if not arrival.visible and bridge:
		bridge.probe()
	refresh()
	if testing:
		smoke()

func register(name_text: String, gender: String, source: String) -> void:
	var cmd := state.command("register",source)
	cmd.payload = {"name":name_text,"gender":gender}
	if state.apply(cmd) != "ok":
		arrival.notice = "Could not save. Try again."
		arrival.queue_redraw()
		return
	arrival.visible = false
	clear_inputs()
	look = "down"
	pivot = look
	if bridge:
		bridge.probe()
	refresh()

func direction(action: String, source: String, pressed: bool) -> void:
	if not pressed:
		if held_direction == action and held_source == source:
			held_direction = ""
		return
	if arrival.visible or state.context not in ["field","study"]:
		return
	held_direction = action
	held_source = source
	if action != look:
		look = action
		pivot = action
		countdown = 0.115
		refresh()
	else:
		countdown = 0.24
		dispatch(action,source,state.revision)

func _process(delta: float) -> void:
	if held_direction == "":
		return
	if state.context not in ["field","study"]:
		held_direction = ""
		return
	countdown -= delta
	if countdown <= 0:
		countdown = 0.16
		dispatch(held_direction,held_source,state.revision)

func clear_inputs() -> void:
	held_direction = ""
	input.clear()
	field.captured.clear()
	gear.captured.clear()
	arrival.captured.clear()

func fallback() -> void:
	mode = 0
	clear_inputs()
	refresh()

func layout() -> void:
	if not is_node_ready() and not island.is_inside_tree():
		return
	if arrival.visible:
		field.visible = false
		gear.visible = false
		return
	var full := Vector2(get_window().size)
	var world := Rect2(Vector2.ZERO,full)
	var companion := world
	var dual := mode == 3 and desktop != null
	var first := gear if swapped else field
	var second := field if swapped else gear
	if first.get_parent() != self:
		first.reparent(self,false)
	var target: Node = desktop if dual else self
	if second.get_parent() != target:
		second.reparent(target,false)
	if desktop and desktop.visible != dual:
		desktop.visible = dual
	if dual:
		companion.size = Vector2(desktop.size)
	elif mode == 1:
		world.size.x = full.x * (0.36 if swapped else 0.64)
		companion.position.x = world.size.x
		companion.size.x -= world.size.x
	elif mode == 2:
		world.size.y = full.y*(0.45 if swapped else 0.55)
		companion.position.y = world.size.y
		companion.size.y -= world.size.y
	first.position = world.position
	first.size = world.size
	second.position = companion.position
	second.size = companion.size
	field.single = mode == 0 and (not attached or not state.practice.is_empty())
	gear.visible = mode != 0 or (state.context == "menu" and not attached) or state.context in ["admission","journal"]
	field.visible = mode != 0 or not gear.visible
	if promenade.visible:
		# Keep both rims in view on desktop. Small screens scroll to the player.
		surface.stretch_shrink = clampi(floori(minf(field.size.x/280,field.size.y/210)),1,12)
	elif local_art:
		surface.stretch_shrink = clampi(roundi(minf(field.size.x/256,field.size.y/192)),1,12)
	else:
		surface.stretch_shrink = 1
	if promenade.visible:
		promenade.fit(field.size)
	else:
		island.fit(field.size)
	field.queue_redraw()
	gear.queue_redraw()

func refresh() -> void:
	var snapshot := state.snapshot()
	for panel in [field,gear]:
		panel.notice = info if input.hint == "" else input.hint
		panel.mode = MODES[mode]
		panel.render(snapshot)
	var pose: Dictionary = snapshot.data.duplicate(true)
	pose.turn_to = pivot
	if state.context == "study":
		pose.x = state.study.x
		pose.y = state.study.y
		pose.study = true
	var in_city: bool = pose.get("district","garden") != "garden"
	if in_city and promenade.place != pose.district:
		held_direction = ""
	if in_city != promenade.visible:
		held_direction = ""
		if local_art:
			island.model = {}
		else:
			island.last = Vector2i(-1,-1)
	promenade.visible = in_city
	island.visible = not in_city
	promenade.set_process(in_city)
	island.set_process(not in_city)
	if in_city:
		promenade.show_state(pose)
	else:
		island.show_state(pose)
	layout()
	if bridge and not arrival.visible:
		bridge.publish(JSON.stringify(snapshot))

func dispatch(action: String, source: String, revision: int) -> void:
	if arrival.visible:
		arrival.navigate(action,source)
		return
	if revision != state.revision:
		return
	if not slot.locked:
		info = ""
	if not action in State.DIR:
		held_direction = ""
	match action:
		"layout","swap":
			if attached:
				bridge.detach()
				attached = false
			if action == "layout":
				mode = (mode+1) % (4 if desktop else 3)
			else:
				swapped = not swapped
			clear_inputs()
			input.prefs.set_value("display","mode",mode)
			input.prefs.set_value("display","swap",swapped)
			if not testing:
				input.prefs.save("user://layout.cfg")
		"picker":
			if bridge and not import_thread.is_started():
				bridge.pick()
		"physical":
			if bridge:
				if attached:
					bridge.detach()
					attached = false
				else:
					bridge.probe()
		"rebind":
			input.hint = "Press current key or button  ·  Esc cancels"
		"exit":
			if state.context == "pause":
				get_tree().quit()
		_:
			var old_place: String = state.data.get("district","garden")
			var moving: bool = action in State.DIR and state.context in ["study","field"]
			var result := state.apply(state.command(action,source))
			if moving:
				look = action
				pivot = action if result != "ok" else ""
			if old_place != state.data.get("district","garden"):
				look = state.data.get("journey",{}).get("facing","down") if not moving else action
				pivot = look
			if result == "storage":
				info = "Cannot save. Step cancelled. Check storage."
	refresh()

func native_event(raw: String) -> void:
	var event = JSON.parse_string(raw)
	if not event is Dictionary:
		return
	if event.has("staged"):
		if not import_thread.is_started():
			info = "Checking HeartGold graphics…"
			refresh()
			import_thread.start(convert_staged.bind(bridge.stagedFile()))
		return
	if event.has("action"):
		if not attached or not bridge or event.get("session_id") != state.session or event.get("context") != state.context:
			return
		if event.get("revision") != state.revision or not event.get("id") is String or not event.get("action") is String:
			return
		if event.action == "detach":
			bridge.detach()
			attached = false
			clear_inputs()
		else:
			var c := state.command(event.action,"touch")
			c.view_revision = int(event.revision)
			c.id = event.id
			if state.apply(c) == "storage":
				info = "Save failed. Check storage."
				refresh()
				return
	elif event.has("attached"):
		attached = event.attached
		mode = 0
		clear_inputs()
	info = event.get("notice","")
	refresh()

func convert_staged(source: String) -> void:
	var result := FieldSource.convert(source)
	if result == "ok":
		result = State.Town.convert(source)
	call_deferred("complete_import",result)

func complete_import(result: String) -> void:
	import_thread.wait_to_finish()
	bridge.clearStaged()
	if result != "ok":
		info = result
	else:
		var images := FieldSource.load_images()
		if not images.is_empty():
			viewport.remove_child(island)
			island.queue_free()
			local_art = true
			field.imported = true
			island = LocalGarden.new()
			state.grid = State.Town.load_grid()
			island.setup(images,state.grid)
			field.land = island.has_mesh
			gear.land = island.has_mesh
			viewport.add_child(island)
			promenade.art = island.art
			field.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			field.art = island.art
			info = "HeartGold graphics ready."
		else:
			info = "Cache verification failed."
	refresh()

func _exit_tree() -> void:
	if import_thread.is_started():
		import_thread.wait_to_finish()

func _input(e: InputEvent) -> void:
	if arrival.visible and arrival.step == 1 and e is InputEventKey:
		arrival.type_key(e)
		if not e.pressed:
			input.route(e)
		return
	var was := input.hint
	var action := input.route(e)
	if e is InputEventKey or e is InputEventJoypadButton:
		if not e.pressed:
			var released = input.keys.get(e.keycode) if e is InputEventKey else input.pad.get(e.button_index)
			if released == held_direction:
				held_direction = ""
	elif e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		if absf(e.axis_value) < 0.34 and input.axes.is_empty():
			held_direction = ""
	if action != "":
		field.show_controls = false
		var source := "keyboard" if e is InputEventKey else "controller"
		if not arrival.visible and action in State.DIR and state.context in ["field","study"]:
			direction(action,source,true)
			return
		else:
			held_direction = ""
		dispatch(action,source,state.revision)
	elif was != input.hint:
		refresh()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		dispatch("exit" if state.context == "pause" else "back","controller",state.revision)
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready():
		clear_inputs()

func smoke() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var passed := true
	await RenderingServer.frame_post_draw
	get_window().get_texture().get_image().save_png("user://arrival.png")
	passed = verify_smoke(301, arrival.visible and not field.visible) and passed
	arrival.navigate("confirm","controller")
	for ch in "Alex":
		var event := InputEventKey.new()
		event.unicode = ch.unicode_at(0)
		event.pressed = true
		get_window().push_input(event,true)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_window().get_texture().get_image().save_png("user://name.png")
	arrival.navigate("pause","controller")
	arrival.navigate("down","controller")
	arrival.navigate("confirm","controller")
	arrival.navigate("confirm","controller")
	passed = verify_smoke(302, not arrival.visible and state.data.profile.name == "Alex" and state.data.profile.gender == "Female") and passed
	await RenderingServer.frame_post_draw
	passed = verify_smoke(370,state.data.district=="female_room" and state.context=="field" and promenade.visible) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-dorm.png")
	dispatch("confirm","controller",state.revision)
	dispatch("confirm","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(320, gear.visible and state.context == "admission" and gear.targets.has("confirm")) and passed
	if not local_art:
		get_window().get_texture().get_image().save_png("user://desk.png")
	dispatch("back","controller",state.revision)
	passed = verify_smoke(321, state.context == "field" and not state.data.has("identity")) and passed
	for i in 7:
		dispatch("down","controller",state.revision)
	passed = verify_smoke(371,state.data.district=="female_dorms" and state.data.y==6) and passed
	# Approach three service streets through their public district entrances.
	for stop in ["shopping","medical","battle"]:
		for action in ["Map","confirm","locate/"+stop,"confirm","left","left","left"]:
			dispatch(action,"controller",state.revision)
		for i in 11:
			dispatch("up","controller",state.revision)
		await RenderingServer.frame_post_draw
		passed = verify_smoke(373,State.City.Campus.info(state.data.district).get("kind")=="street") and passed
		if "--private-preview" in OS.get_cmdline_user_args():
			get_window().get_texture().get_image().save_png("user://local-"+stop+"-street.png")
		dispatch("confirm","controller",state.revision)
		if stop=="medical":
			dispatch("other","controller",state.revision)
		var index := ["shopping","battle","medical"].find(stop)
		for action in ["door/"+str(index),"confirm","up","up","up","up","up","up"]:
			dispatch(action,"controller",state.revision)
		await RenderingServer.frame_post_draw
		passed = verify_smoke(374,state.data.district==["department","battle_club","centre"][index]) and passed
		if "--private-preview" in OS.get_cmdline_user_args():
			get_window().get_texture().get_image().save_png("user://local-"+stop+"-room.png")
		dispatch("confirm","controller",state.revision)
		await RenderingServer.frame_post_draw
		if stop=="shopping":
			dispatch("collect","controller",state.revision)
			passed = verify_smoke(377,state.data.campus.poster=="department") and passed
			dispatch("back","controller",state.revision)
			for a in ["Map","confirm","group/1","visit/female_dorms","right","right","right","right","up","up","confirm","up","up","up","up"]:
				dispatch(a,"controller",state.revision)
			await RenderingServer.frame_post_draw
			passed = verify_smoke(378,state.data.district=="female_room") and passed
			if "--private-preview" in OS.get_cmdline_user_args():
				get_window().get_texture().get_image().save_png("user://local-print.png")
		elif stop=="battle":
			dispatch("rent/totodile","controller",state.revision)
			await RenderingServer.frame_post_draw
			passed = verify_smoke(375,gear.targets.has("rally/1/strike")) and passed
			for action in ["confirm","confirm","back"]:
				dispatch(action,"controller",state.revision)
			passed = verify_smoke(376,not state.data.has("party") and "battle_club" in state.data.campus.wins) and passed
		else:
			dispatch("back","controller",state.revision)
	for a in ["Map","confirm","group/0"]:
		dispatch(a,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(372,gear.targets.has("visit/garden")) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-tram.png")
	dispatch("visit/garden","controller",state.revision)
	var first_revision := state.revision
	for i in (4 if desktop else 3):
		mode = i
		refresh()
		await get_tree().process_frame
		passed = verify_smoke(249, field.visible and (gear.visible == (i != 0))) and passed
		if i == 3:
			passed = verify_smoke(251, desktop.visible and gear.get_parent() == desktop) and passed
			dispatch("swap","keyboard",state.revision)
			passed = verify_smoke(253, field.get_parent() == desktop) and passed
			desktop.close_requested.emit()
			passed = verify_smoke(255, not desktop.visible and mode == 0) and passed
	mode = 1
	swapped = false
	refresh()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var pos: Vector2 = gear.position + gear.offset + gear.targets["Weather"].get_center()*gear.scale_ui
	for press in [true,false]:
		var tap := InputEventScreenTouch.new()
		tap.position = pos
		tap.pressed = press
		get_window().push_input(tap,true)
	passed = verify_smoke(267, state.tab == 3 and state.revision == first_revision + 1) and passed
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_B
	pad.pressed = true
	get_window().push_input(pad,true)
	passed = verify_smoke(272, state.context == "field" and state.revision == first_revision + 2) and passed
	pad.pressed = false
	get_window().push_input(pad,true)
	dispatch("Quests","mouse",state.revision)
	dispatch("back","mouse",state.revision)
	await RenderingServer.frame_post_draw
	var image := get_window().get_texture().get_image()
	if not local_art:
		image.save_png("user://smoke.png")
	elif "--private-preview" in OS.get_cmdline_user_args():
		image.save_png("user://local-field.png")
	if "--field-smoke" in OS.get_cmdline_user_args():
		passed = verify_smoke(310, local_art) and passed
	mode = 0
	dispatch("Map","keyboard",state.revision)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	passed = verify_smoke(284, gear.visible and not field.visible and gear.wide) and passed
	for rect in gear.targets.values():
		passed = verify_smoke(286, Rect2(Vector2.ZERO,gear.canvas).encloses(rect)) and passed
	get_window().get_texture().get_image().save_png("user://landscape.png")
	if "--town-smoke" in OS.get_cmdline_user_args():
		var original := state.data.duplicate(true)
		dispatch("confirm","controller",state.revision)
		dispatch("left","keyboard",state.revision)
		for tick in 12:
			await RenderingServer.frame_post_draw
		passed = verify_smoke(313, field.land and island.has_buildings and island.terrain.visible and island.camera.is_current()) and passed
		passed = verify_smoke(311, state.context == "study" and state.study == Vector2i(15,16) and field.visible) and passed
		if "--private-preview" in OS.get_cmdline_user_args():
			get_window().get_texture().get_image().save_png("user://local-study.png")
		dispatch("back","controller",state.revision)
		passed = verify_smoke(312, state.context == "field" and state.data == original) and passed
	else:
		dispatch("back","keyboard",state.revision)
	dispatch("Academy","keyboard",state.revision)
	dispatch("confirm","controller",state.revision)
	for action in ["right","right","confirm","confirm","right","confirm"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(322, state.page == 3 and gear.visible and not field.visible) and passed
	if not local_art:
		get_window().get_texture().get_image().save_png("user://review.png")
	for phase in ["down","up"]:
		gear.pointer(0,gear.offset+gear.targets["confirm"].get_center()*gear.scale_ui,phase,"touch")
	passed = verify_smoke(323, state.context == "field" and state.data.get("identity",{}).get("house") == "celebi") and passed
	var times := PackedFloat64Array()
	var start := Time.get_ticks_usec()
	for frame in 70:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if frame >= 10:
			times.append((now-start)/1000.0)
		start = now
	times.sort()
	print("Field 60 frames, median ms=",times[29]," p95 ms=",times[56])
	dispatch("left","keyboard",state.revision)
	passed = verify_smoke(300, state.data.x == 7) and passed
	# Use only the isolated smoke state. Walk the survey and sign the optional journal.
	for action in ["confirm","confirm","left","left","left","up","up","confirm","back",
			"right","right","right","right","right","right","right","right","confirm","back",
			"down","down","down","down","left","left","confirm","back","up","up","left","left","confirm","back",
			"Academy","confirm","next"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(324, state.context == "journal" and state.activity == 1 and gear.visible) and passed
	if not local_art:
		get_window().get_texture().get_image().save_png("user://journal.png")
	dispatch("confirm","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(325, state.context == "menu" and state.data.reward and state.data.identity.entry == "workshop") and passed
	dispatch("back","controller",state.revision)
	for i in 5:
		dispatch("down","keyboard",state.revision)
	passed = verify_smoke(330, state.data.get("district") == "park" and promenade.visible and not island.visible) and passed
	for i in 6:
		dispatch("down","controller",state.revision)
	for i in 5:
		dispatch("right","controller",state.revision)
	for frame in 12:
		await RenderingServer.frame_post_draw
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-park.png")
	dispatch("Map","keyboard",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(331, state.context == "menu" and gear.visible and not gear.targets.has("confirm")) and passed
	dispatch("back","keyboard",state.revision)
	for i in 5:
		dispatch("down","controller",state.revision)
	passed = verify_smoke(332, state.data.get("district") == "airport" and state.data.reward) and passed
	for i in 5:
		dispatch("down","keyboard",state.revision)
	for frame in 12:
		await RenderingServer.frame_post_draw
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-airport.png")
	for i in 6:
		dispatch("up","keyboard",state.revision)
	passed = verify_smoke(333, state.data.get("district") == "park" and state.data.identity.entry == "workshop") and passed
	# Visit the north entrance, enter the public hall and return through its door.
	for i in 4:
		dispatch("up","controller",state.revision)
	for i in 2:
		dispatch("left","controller",state.revision)
	for i in 5:
		dispatch("up","controller",state.revision)
	for i in 2:
		dispatch("right","controller",state.revision)
	for i in 2:
		dispatch("up","controller",state.revision)
	passed = verify_smoke(334, state.data.get("district") == "academy") and passed
	for i in 4:
		dispatch("up","controller",state.revision)
	for i in 4:
		dispatch("right","controller",state.revision)
	for i in 3:
		dispatch("up","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(335, state.data.get("district") == "hall") and passed
	dispatch("confirm","controller",state.revision)
	passed = verify_smoke(336, state.data.get("district") == "academy" and Vector2i(state.data.x,state.data.y) == State.City.DESK) and passed
	# Sign for a partner, cross West Residence, play the practical, then visit the Centre.
	dispatch("confirm","controller",state.revision)
	dispatch("up","keyboard",state.revision)
	dispatch("confirm","keyboard",state.revision)
	dispatch("right","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(340,state.context == "starter" and field.targets.has("choose_pikachu")) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-starter.png")
	if field.targets.has("choose_pikachu"):
		for phase in ["down","up"]:
			field.pointer(1,field.offset+field.targets["choose_pikachu"].get_center()*field.scale_ui,phase,"touch")
	dispatch("confirm","controller",state.revision)
	passed = verify_smoke(341,state.data.get("party",{}).get("starter") == "pikachu") and passed
	dispatch("confirm","keyboard",state.revision)
	dispatch("down","keyboard",state.revision)
	dispatch("down","keyboard",state.revision)
	for i in 2:
		dispatch("down","keyboard",state.revision)
	for i in 21:
		dispatch("left","keyboard",state.revision)
	for i in 10:
		dispatch("down","keyboard",state.revision)
	passed = verify_smoke(342,state.data.district == "battle") and passed
	mode = 1
	dispatch("confirm","controller",state.revision)
	dispatch("confirm","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(343,state.context == "battle" and gear.visible and gear.targets.size() >= 2) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-duel.png")
	for arrangement in [2,0,1]:
		mode = arrangement
		refresh()
		await RenderingServer.frame_post_draw
		var actions := field if mode == 0 else gear
		for rect in actions.targets.values():
			passed = verify_smoke(346, Rect2(Vector2.ZERO,actions.canvas).encloses(rect)) and passed
		passed = verify_smoke(347, actions.targets.size() == 2 and state.practice.duel.turn == 1) and passed
	for i in 20:
		if state.context != "battle":
			break
		dispatch("confirm","controller",state.revision)
	passed = verify_smoke(344,state.context == "results" and state.data.get("party",{}).get("practical") == "won") and passed
	dispatch("confirm","keyboard",state.revision)
	for i in 8:
		dispatch("down","keyboard",state.revision)
	dispatch("confirm","controller",state.revision)
	passed = verify_smoke(345,state.data.district == "medical" and state.data.get("party",{}).get("hp") == State.Trial.STATS.pikachu[0]) and passed
	# Return via the stadium, equip the survey hat and board Atlas from the park.
	for action in ["back","Trainer","change","back"]:
		dispatch(action,"controller",state.revision)
	passed = verify_smoke(350,state.snapshot().headwear == "Survey hat") and passed
	for i in 20:
		if state.data.district == "battle" and state.data.y == 6:
			break
		dispatch("up","keyboard",state.revision)
	for i in 10:
		dispatch("right","controller",state.revision)
	passed = verify_smoke(351,state.data.district == "park" and state.data.x == 1) and passed
	dispatch("confirm","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(352,state.context == "flights" and gear.targets.has("route/kanto")) and passed
	if gear.targets.has("route/kanto"):
		for phase in ["down","up"]:
			gear.pointer(9,gear.offset+gear.targets["route/kanto"].get_center()*gear.scale_ui,phase,"touch")
	for action in ["confirm","back"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(353,state.data.district == "kanto" and state.context == "field" and gear.targets.has("flight")) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-pallet.png")
	for action in ["confirm","right","confirm","confirm"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(354,state.context == "computer" and gear.targets.has("withdraw/academy")) and passed
	for action in ["withdraw/academy","back","down","Contacts","confirm","route/johto","land/johto","back"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(355,state.data.district == "johto" and state.context == "field") and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-elm.png")
	for action in ["flight","route/park","land/park","flight","route/kanto","resume/kanto"]:
		dispatch(action,"controller",state.revision)
	passed = verify_smoke(356,state.data.district == "kanto" and state.data.y == 5 and state.snapshot().team == "Charmander, Pikachu") and passed
	for action in ["Bag","confirm","buy","lot/1/0"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(357,state.context == "market" and gear.targets.has("trade/1/0")) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-market.png")
	for action in ["confirm","back","Quests","confirm","talents","confirm","preview","confirm","preview","confirm"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(358,state.context == "training" and state.data.profile.funds == 2780 and state.data.journey.training.nodes.size() == 2) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-talents.png")
	for action in ["back","picnic","share","back","back"]:
		dispatch(action,"controller",state.revision)
	passed = verify_smoke(359,state.context == "field" and state.data.journey.training.friendship_bp > 200000) and passed
	var before: int = state.data.steps
	var turn_pad := InputEventJoypadButton.new()
	turn_pad.button_index = JOY_BUTTON_DPAD_LEFT
	for press in [true,false]:
		turn_pad.pressed = press
		get_window().push_input(turn_pad,true)
	passed = verify_smoke(360,state.data.steps == before and promenade.face == 9 and held_direction == "") and passed
	field.show_controls = true
	field.last_pointer = Time.get_ticks_msec()
	refresh()
	await RenderingServer.frame_post_draw
	if field.targets.has("up"):
		for phase in ["down","up"]:
			field.pointer(14,field.offset+field.targets.up.get_center()*field.scale_ui,phase,"touch")
	passed = verify_smoke(365,state.data.steps == before and promenade.face == 1 and held_direction == "") and passed
	field.show_controls = false
	for action in ["down","left","left","left","left"]:
		dispatch(action,"controller",state.revision)
	for i in 11:
		dispatch("up","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(361,state.data.district == "kanto_route" and state.data.y == 6) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-trail.png")
	dispatch("left","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(362,state.context == "expedition" and gear.targets.has("turn/1/ball")) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-wild.png")
	for i in 3:
		dispatch("turn/%d/weaken" % (i+1),"controller",state.revision)
	await RenderingServer.frame_post_draw
	if gear.targets.has("turn/4/ball"):
		for phase in ["down","up"]:
			gear.pointer(11,gear.offset+gear.targets["turn/4/ball"].get_center()*gear.scale_ui,phase,"touch")
	await RenderingServer.frame_post_draw
	passed = verify_smoke(363,state.practice.get("duel",{}).get("result") == "caught" and state.data.journey.market.balls == 0) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		await get_tree().create_timer(1.35).timeout
		await RenderingServer.frame_post_draw
		get_window().get_texture().get_image().save_png("user://local-catch.png")
	for action in ["back","right","up","up","up","up","up","up","up","up","confirm","rest","challenge"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(364,state.data.district=="pewter" and gear.targets.has("turn/1/swap")) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-gym.png")
	for i in 20:
		if state.practice.get("duel",{}).get("result") != "":
			break
		dispatch("confirm","controller",state.revision)
	passed = verify_smoke(366,state.practice.get("award",false)) and passed
	dispatch("back","controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(367,state.practice.get("page")=="call") and passed
	for action in ["back","flight","route/park","land/park","left","left","up","up","up","up","right","right"]:
		dispatch(action,"controller",state.revision)
	for i in 7:
		dispatch("up","controller",state.revision)
	for action in ["right","right","right","right","up","up","confirm","up","confirm"]:
		dispatch(action,"controller",state.revision)
	await RenderingServer.frame_post_draw
	passed = verify_smoke(368,state.practice.get("page")=="class" and gear.targets.has("answer/0")) and passed
	if "--private-preview" in OS.get_cmdline_user_args():
		get_window().get_texture().get_image().save_png("user://local-lesson.png")
	for action in ["answer/0","back","down","down","flight","route/kanto","resume/kanto"]:
		dispatch(action,"controller",state.revision)
	passed = verify_smoke(369,state.data.district=="pewter" and not State.Expedition.pending(state.data)) and passed
	print("WINDOW SMOKE ", passed, " desktop=",desktop != null)
	get_tree().quit(0 if passed else 1)

func verify_smoke(line: int, ok: bool) -> bool:
	if not ok:
		push_error("Window assertion %d failed at revision %d in mode %d" % [line,state.revision,mode])
	return ok
