extends SceneTree
## No imported graphics needed. Check the compositor commands before rendering.
class Probe extends "res://game/garden.gd":
	var layers := []
	var crops := []
	var stamps := []

	func rect(p: Vector2, w: int, h: int, hex: String) -> void:
		layers.append([Rect2(p,Vector2(w,h)),hex])

	func blit(key: String, p: Vector2, src: Rect2, target: Vector2, tint := Color.WHITE) -> void:
		crops.append([key,Rect2(p,target),src,tint])

	func stamp(key: String, _p: Vector2) -> void:
		stamps.append(key)

	func draw_ellipse_shadow(_p: Vector2, _radius: int) -> void:
		pass

var checks := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var field := Probe.new()
	for preset in ["hero","heroine"]:
		field.bank = preset
		for heading in [1,5,9,13]:
			for step in 3:
				field.turn = step
				field.progress = 1.0 if step == 0 else 0.5
				test_pose(field,heading)
	test_follower(field)
	test_turning(field)
	field.free()
	var island := preload("res://game/island.gd").new()
	root.add_child(island)
	for coat in ["academy_uniform","survey_jacket","raincoat","academy_uniform"]:
		island.show_state({"profile":{"outfit":coat},"found":0,"x":8,"y":6})
		for key in island.headwear:
			check(island.headwear[key].visible == (key == coat),"one matching 3D hat")
	for direction in Probe.State.DIR:
		var step: Vector2i = Probe.State.DIR[direction]
		island.show_state({"found":0,"x":8,"y":6,"turn_to":direction})
		var gaze := island.player.basis.z
		check(Vector2(gaze.x,gaze.z).is_equal_approx(Vector2(step)),"3D player turns on the spot")
		check(island.player.position == Vector3(8,0,6),"3D turn leaves position unchanged")
	island.free()
	print("Headwear checks: ",checks,", failures: ",failed)
	quit(1 if failed else 0)

func test_pose(field: Probe, heading: int) -> void:
	var appearances := []
	for coat in ["academy_uniform","survey_jacket","raincoat"]:
		field.profile = {"outfit":coat}
		field.layers = []
		field.crops.clear()
		field.actor(Vector2(8,16),field.bank,heading,true)
		check(field.crops.size() == 1 and field.crops[0][1] == field.crops[0][2],"source retains pixel alignment")
		var inside := true
		for layer in field.layers:
			if not Rect2(0,0,32,32).encloses(layer[0]):
				inside = false
		check(inside,"clothing fits the trainer frame")
		check(not appearances.has(field.layers),"outfit changes appearance")
		appearances.append(field.layers)

func test_follower(field: Probe) -> void:
	field.progress = 1
	field.art = {"partner_totodile.4":true,"partner_eevee.4":true}
	var roster := {"team":["johto"],"pc":["academy"],"claims":{"johto":"totodile"}}
	field.show_state({"district":"johto","x":12,"y":4,"journey":{"facing":"left","roster":roster},
		"party":{"starter":"eevee","hp":0}})
	check(field.face == 9,"regional arrival facing")
	field.stamps.clear()
	field.partner_sprite(Vector2.ZERO)
	check(field.stamps == ["partner_totodile.4"],"regional partner follows while academy partner is fainted")
	roster.team = ["academy"]
	roster.pc = ["johto"]
	field.stamps.clear()
	field.partner_sprite(Vector2.ZERO)
	check(field.stamps.is_empty(),"fainted academy partner stays hidden")

	roster.team = ["wild_1"]
	roster.pc = ["academy","johto"]
	for species in ["rattata","pidgey","sentret","hoothoot","cleffa","bellsprout"]:
		roster.caught = {"wild_1":species}
		var key: String = "partner_"+species+".4"
		field.art[key] = true
		field.stamps.clear()
		field.partner_sprite(Vector2.ZERO)
		check(field.stamps == [key],"caught "+species+" can lead the party")
	roster.caught = {"wild_1":Probe.State.Trial.RIVAL}
	field.crops.clear()
	field.partner_sprite(Vector2.ZERO)
	check(field.crops.size() == 1 and field.crops[0][0] == "partner_cleffa.4" and field.crops[0][3] != Color.WHITE,"Eclipse Cleffa has a distinct tint")

func test_turning(field: Probe) -> void:
	field.model = {}
	var at := Probe.State.SORA + Vector2i.DOWN
	for gender in ["Male","Boy","Female","Girl"]:
		field.show_state({"x":at.x,"y":at.y,"profile":{"gender":gender}})
		check(field.bank == ("heroine" if gender in ["Female","Girl"] else "hero"),"correct trainer for "+gender)
	for direction in Probe.State.DIR:
		var step: Vector2i = Probe.State.DIR[direction]
		var heading: int = {"up":1,"down":5,"left":9,"right":13}[direction]
		field.progress = 1
		var previous_follower := field.follower
		var previous_stride := field.turn
		field.show_state({"x":at.x,"y":at.y,"turn_to":direction})
		check(field.face == heading and field.world == Vector2(at),"turn without taking a step")
		check(field.follower == previous_follower and field.turn == previous_stride and field.progress == 1,"turn leaves stride and follower unchanged")
		field.show_state({"x":at.x,"y":at.y,"turn_to":""})
		check(field.face == heading,"heading persists when the view refreshes")
		at -= step
		field.show_state({"x":at.x,"y":at.y})
		check(field.face == field.facing(-Vector2(step)) and field.progress == 0,"walking overrides a turn")
		field.world = Vector2(Probe.State.SORA+step)
		field.stamps.clear()
		field.draw_sora(Vector2.ZERO)
		check(field.stamps == ["sora."+str(heading)],"Sora faces the approaching player")
		field.world = Vector2(at)
