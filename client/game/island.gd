extends Node3D
const State = preload("res://core/state.gd")
var camera := Camera3D.new()
var player := Node3D.new()
var sora := Node3D.new()
var lights: Array[MeshInstance3D] = []
var jacket: MeshInstance3D
var headwear := {}
var tie: MeshInstance3D
var hood: MeshInstance3D
var materials := {}
var step_tween: Tween
var last := Vector2i(-1,-1)

func material(hex: String) -> StandardMaterial3D:
	if not materials.has(hex):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(hex)
		mat.roughness = 1.0
		materials[hex] = mat
	return materials[hex]

func piece(pos: Vector3, size: Vector3, colour: String, shape := 0) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	if shape == 0:
		item.mesh = BoxMesh.new()
		item.mesh.size = Vector3.ONE
	else:
		var m := CylinderMesh.new()
		m.radial_segments = 8
		m.top_radius = 0.10 if shape == 1 else 0.50
		m.bottom_radius = 0.50
		m.height = 1
		item.mesh = m
	item.material_override = material(colour)
	item.scale = size
	item.position = pos
	add_child(item)
	return item

func actor(root: Node3D, coat: String, cap: String) -> void:
	add_child(root)
	for part in [
		[0,0.025,0,0.83,0.04,0.58,"598671",2],
		[-0.14,0.15,0,0.23,0.28,0.35,"23334e",0],
		[0.14,0.15,0,0.23,0.28,0.35,"23334e",0],
		[0,0.47,0,0.58,0.47,0.39,coat,0],
		[0,0.64,0,0.63,0.14,0.44,"fff4c9",0],
		[0,0.91,0,0.68,0.53,0.58,"48304a",0],
		[0,0.92,0.25,0.57,0.40,0.23,"ffcd99",0],
		[-0.14,0.92,0.40,0.09,0.18,0.04,"23334e",0],
		[0.14,0.92,0.40,0.09,0.18,0.04,"23334e",0]]:
		var obj := piece(Vector3(part[0],part[1],part[2]),Vector3(part[3],part[4],part[5]),part[6],part[7])
		obj.reparent(root,false)
		if root == player and part[1] == 0.47:
			jacket = obj
	if root == player:
		headwear.academy_uniform = make_hat(root,cap,"293965","ffc744")
		headwear.survey_jacket = make_hat(root,"379d90","216c68","f6cb6b",true)
		headwear.raincoat = make_hat(root,"ffc547","f8ad36","27334c",false,true)
		headwear.survey_jacket.visible = false
		headwear.raincoat.visible = false
	else:
		# Sora's layered blue skirt, dark bob and ribbon.
		piece(Vector3(0,0.35,0),Vector3(0.88,0.22,0.76),coat,2).reparent(root,false)
		piece(Vector3(0,0.26,0),Vector3(0.9,0.06,0.78),"203c8c",2).reparent(root,false)
		piece(Vector3(0,0.52,0),Vector3(0.66,0.09,0.50),cap,2).reparent(root,false)
		piece(Vector3(0,1.19,0),Vector3(0.81,0.22,0.76),"40324c",2).reparent(root,false)
		piece(Vector3(0,0.9,-0.24),Vector3(0.78,0.60,0.27),"40324c").reparent(root,false)
		for side in [-1,1]:
			piece(Vector3(side*0.32,0.92,0.20),Vector3(0.10,0.45,0.28),"40324c").reparent(root,false)
			var bow := piece(Vector3(side*0.15,1.34,0.09),Vector3(0.23,0.20,0.16),cap)
			bow.rotation.z = side*0.32
			bow.reparent(root,false)
		piece(Vector3(0,1.32,0.12),Vector3(0.12,0.13,0.16),"ffc451").reparent(root,false)

func make_hat(root: Node3D, cloth: String, trim: String, band: String, wide := false, rain := false) -> Node3D:
	var layer := Node3D.new()
	root.add_child(layer)
	piece(Vector3(0,1.28,0),Vector3(0.86,0.32,0.79),cloth,2).reparent(layer,false)
	piece(Vector3(0,1.21,0),Vector3(0.89,0.09,0.82),band,2).reparent(layer,false)
	if rain:
		# Hood drapes behind the neck and along both sides of the face.
		piece(Vector3(0,0.94,-0.24),Vector3(0.78,0.56,0.29),trim).reparent(layer,false)
		for x in [-0.353,0.353]:
			piece(Vector3(x,0.99,0.05),Vector3(0.145,0.41,0.47),cloth).reparent(layer,false)
		piece(Vector3(0,1.35,0.35),Vector3(0.46,0.04,0.07),"fff09a").reparent(layer,false)
	else:
		if wide:
			piece(Vector3(0,1.15,0),Vector3(1.12,0.08,1.0),trim,2).reparent(layer,false)
		else:
			piece(Vector3(0,1.15,0.29),Vector3(0.74,0.08,0.44),trim).reparent(layer,false)
		var pin := piece(Vector3(0,1.32,0.395),Vector3(0.136,0.136,0.048),band)
		pin.rotation.z = PI/4
		pin.reparent(layer,false)
	return layer

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,-32,0)
	sun.shadow_enabled = true
	sun.light_energy = 0.58
	add_child(sun)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.position = Vector3(8,21,18)
	camera.rotation_degrees.x = -58
	camera.size = 12
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("fffafa")
	camera.environment.ambient_light_energy = 0.30
	add_child(camera)
	var rng := RandomNumberGenerator.new()
	rng.seed = 328
	for z in State.MAP.size():
		for x in State.MAP[z].length():
			var tile: String = State.MAP[z][x]
			if tile == " ":
				continue
			var p := Vector3(x,0,z)
			var colour: String = ["90cd74","96d17b","92cf78"][rng.randi_range(0,2)]
			if tile == "=":
				colour = "f6cf8e"
			if tile == "~":
				colour = "45bcc9"
			piece(p-Vector3(0,0.4,0),Vector3(1,0.8,1),"ac7956")
			piece(p-Vector3(0,0.105,0),Vector3(1,0.21,1),colour)
			if tile == "T":
				var h := rng.randf_range(0.8,1.25)
				piece(p+Vector3(0,0.33,0),Vector3(0.28,0.68,0.28),"714742")
				piece(p+Vector3(0,h*0.89,0),Vector3(1.41,h*1.27,1.41),"28785e",1)
				piece(p+Vector3(0,h*1.41,0),Vector3(1.1,h*1.2,1.1),"49a768",1)
			elif tile == "." and rng.randf() > 0.62:
				for i in 4:
					piece(p+Vector3(rng.randf_range(-0.4,0.4),0.05,rng.randf_range(-0.4,0.4)),Vector3(0.12,0.12,0.12),["fff2c8","ffc563","ed7981","66b163"][i])
			elif tile == "~":
				piece(p+Vector3(0,0.02,0),Vector3(0.42,0.03,0.07),"a4f8ee")
	piece(Vector3(8,0.91,1.51),Vector3(3,1.82,2),"fff1ce")
	piece(Vector3(8,0.69,2.53),Vector3(0.66,1.38,0.1),"804563")
	for x in [7,9]:
		piece(Vector3(x,1.03,2.54),Vector3(0.65,0.62,0.11),"3687a2")
		piece(Vector3(x,0.72,2.63),Vector3(0.78,0.12,0.25),"c96a53")
	for i in 5:
		piece(Vector3(8,1.91+i*0.21,1.5),Vector3(3.8-i*0.54,0.26,2.8-i*0.43),"ae4255" if i == 0 else "ed7053")
	piece(Vector3(8,2.98,1.5),Vector3(0.36,0.38,0.36),"ffc154",2)
	for spot in State.STATIONS:
		var p := Vector3(spot.x,0,spot.y)
		piece(p+Vector3(0,0.16,0),Vector3(0.71,0.32,0.71),"425674",2)
		piece(p+Vector3(0,0.77,0),Vector3(0.11,1.17,0.11),"fff3c4")
		lights.append(piece(p+Vector3(0.21,1.25,0),Vector3(0.85,0.37,0.41),"ffae28",1))
		lights.back().rotation.z = -PI/2
	actor(player,"243958","425993")
	tie = piece(Vector3(0,0.50,0.232),Vector3(0.105,0.28,0.06),"ffc342")
	tie.reparent(player,false)
	hood = piece(Vector3(0,0.55,-0.23),Vector3(0.76,0.52,0.29),"e8a52b")
	hood.reparent(player,false)
	var crest := piece(Vector3(0.19,0.53,0.211),Vector3(0.10,0.11,0.04),"f9c951")
	crest.reparent(player,false)
	# Campus outfitter awning and a hanging shop sign.
	for i in 5:
		piece(Vector3(7.60+i*0.2,1.43,2.7),Vector3(0.20,0.13,0.51),"f5e6ca" if i%2 else "be4154")
	actor(sora,"2765db","69d1ff")
	sora.position = Vector3(State.SORA.x,0,State.SORA.y)
	for i in 16:
		var centre := Vector3(rng.randf_range(-9,25),-4,rng.randf_range(-8,14))
		for j in 4:
			piece(centre+Vector3(j*0.78,0,0),Vector3(2,1,1.8+sin(j)),"edfaff",2)

func show_state(d: Dictionary) -> void:
	var outfit: String = d.get("profile",{}).get("outfit","academy_uniform")
	jacket.material_override = material({"academy_uniform":"243958","survey_jacket":"16877c","raincoat":"f6ab29"}[outfit])
	for style in headwear:
		headwear[style].visible = style == outfit
	tie.visible = outfit == "academy_uniform"
	hood.visible = outfit == "raincoat"
	for i in lights.size():
		lights[i].material_override = material("36e6bd" if d.found & (1<<i) else "ffae28")
	var at := Vector2i(d.x,d.y)
	var turn_to: String = d.get("turn_to","")
	if turn_to in State.DIR:
		var look: Vector2i = State.DIR[turn_to]
		player.rotation.y = atan2(look.x,look.y)
	if at == last:
		return
	var towards_player := at-State.SORA
	sora.rotation.y = atan2(towards_player.x,towards_player.y)
	var dest := Vector3(at.x,0,at.y)
	if last.x < 0:
		player.position = dest
	else:
		if step_tween:
			step_tween.kill()
		var diff := at-last
		player.rotation.y = atan2(diff.x,diff.y)
		step_tween = create_tween()
		step_tween.tween_property(player,"position",dest + Vector3(0,0.12,0),0.055)
		step_tween.tween_property(player,"position",dest,0.055)
	last = at

func fit(area: Vector2) -> void:
	var ratio := area.x / maxf(area.y,1)
	camera.size = maxf(11.6,17.6/maxf(ratio,0.5))
	camera.position.z = 18.1
