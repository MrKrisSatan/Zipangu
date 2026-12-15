extends Node2D
## Aetheris uses the same collision, quest and state as the synthetic garden.
## Draw a small orthographic pixel field at native texel scale, nearest-filtered.
const State = preload("res://core/state.gd")
const Roster = preload("res://core/roster.gd")
const FABRIC := {"academy_uniform":"293965","survey_jacket":"216c68","raincoat":"f8ad36"}
const STUDY_CELL := Vector2(16,12)
const CELL := Vector2(16,15)
var art := {}
var world := Vector2.ZERO
var from := Vector2.ZERO
var follower := Vector2.ZERO
var trailing := Vector2.ZERO
var face := 5
var tail_face := 5
var turn := 0
var progress := 1.0
var model := {}
var bank := "hero"
var profile := {}
var elapsed := 0.0


var grid := PackedByteArray()
var terrain: Node3D
var camera: Camera3D
var has_mesh := false
var has_buildings := false

func setup_land() -> void:
	var shapes := State.Town.Model.load_shapes()
	if shapes.is_empty() or grid.is_empty():
		return
	terrain = Node3D.new()
	camera = Camera3D.new()
	has_mesh = true
	add_child(terrain)
	terrain.visible = false
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation.x = -asin(STUDY_CELL.y/STUDY_CELL.x)
	terrain.add_child(camera)
	var ground_mesh := MeshInstance3D.new()
	ground_mesh.mesh = make_mesh(shapes)
	terrain.add_child(ground_mesh)
	print("New Bark terrain ready: ",shapes.size()," surfaces")
	var town := State.Town.Houses.load_pack()
	if town.is_empty():
		return
	var meshes := {}
	for item in town.instances:
		var source: Dictionary = town.models[item.id]
		if not meshes.has(item.id):
			meshes[item.id] = make_mesh(source.shapes,true)
		var building := MeshInstance3D.new()
		building.mesh = meshes[item.id]
		building.scale = Vector3.ONE*source.scale
		building.position = item.pos
		terrain.add_child(building)
	has_buildings = true
	print("New Bark building instances: ",town.instances.size())

func make_mesh(shapes: Array, building := false) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for shape in shapes:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = shape.points
		arrays[Mesh.ARRAY_TEX_UV] = shape.uv
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_texture = ImageTexture.create_from_image(shape.image)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.3
		if building and shape.image.detect_alpha() == Image.ALPHA_BLEND:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mesh.surface_set_material(mesh.get_surface_count()-1,mat)
	return mesh

func follow_land() -> void:
	if not has_mesh or not terrain.visible:
		return
	var pos := (from.lerp(world,progress)*STUDY_CELL).round()/STUDY_CELL
	var target := Vector3(pos.x-15.5,1,pos.y-15.5-8.0/STUDY_CELL.y)
	camera.size = maxf(1,get_viewport_rect().size.y/CELL.x)
	camera.position = target+camera.basis.z*48.0

func setup(images: Dictionary, town_grid: PackedByteArray) -> void:
	grid = town_grid
	setup_land()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	images.merge(State.Town.HG.partner_images())
	for key in images:
		art[key] = ImageTexture.create_from_image(images[key])

func fit(_area: Vector2) -> void:
	follow_land()
	queue_redraw()

func facing(delta: Vector2) -> int:
	if delta.x != 0:
		return 13 if delta.x > 0 else 9
	return 5 if delta.y >= 0 else 1

func show_state(d: Dictionary) -> void:
	var dest := Vector2(d.x,d.y)
	if model.is_empty() or d.has("study") != model.has("study"):
		if model.is_empty() and d.has("journey") and d.get("district") in ["kanto","johto"]:
			face = {"left":9,"right":13,"up":1,"down":5}[d.journey.facing]
		world = dest
		from = dest
		progress = 1.0
		follower = dest + Vector2.RIGHT
		if d.has("study") and not State.Town.permits(grid,Vector2i(follower)):
			follower = dest
		trailing = follower
		tail_face = 9
	elif dest != world:
		from = world
		trailing = follower
		follower = world
		world = dest
		face = facing(world-from)
		tail_face = facing(follower-trailing)
		turn += 1
		progress = 0.0
	var turn_to: String = d.get("turn_to","")
	if turn_to in State.DIR:
		face = facing(Vector2(State.DIR[turn_to]))
	model = d
	if has_mesh:
		terrain.visible = model.has("study")
		follow_land()
	profile = d.get("profile",{})
	bank = "heroine" if profile.get("gender") in ["Female","Girl"] else "hero"
	queue_redraw()

func _process(delta: float) -> void:
	var tick := int(elapsed*6.0)
	elapsed += delta
	if progress < 1.0 or tick != int(elapsed*6.0) or State.weather(model.get("steps",0))=="Rain":
		progress = minf(1,progress+delta/0.15)
		follow_land()
		queue_redraw()

func blit(key: String, p: Vector2, src: Rect2, target: Vector2, tint := Color.WHITE) -> void:
	draw_texture_rect_region(art[key],Rect2(p.round(),target),src,tint)

func stamp(key: String, p: Vector2) -> void:
	draw_texture(art[key],p.round())

func rect(p: Vector2, w: int, h: int, hex: String) -> void:
	draw_rect(Rect2(p.round(),Vector2(w,h)),Color(hex))

func tile(x: int, y: int) -> String:
	if model.has("study"):
		var spot := Vector2i(x,y)
		var offset := State.Town.index_at(spot)
		if offset < 0:
			return " "
		if State.Town.permits(grid,spot):
			return "."
		if grid[offset] == 21:
			return "~"
		if grid[offset] == 109:
			return ">"
		return "H" if grid[offset] in [0,105] else "T"
	if y < 0 or y >= State.MAP.size() or x < 0 or x >= State.MAP[y].length():
		return " "
	return State.MAP[y][x]

func path_at(x: int, y: int) -> bool:
	if model.has("study"):
		return false
	return tile(x,y) == "=" or (y == 6 and x >= 2 and x <= 14) or (x == 7 and y == 5)

func ground(x: int,y: int,p: Vector2) -> void:
	var kind := tile(x,y)
	var seed_id := posmod(x*47+y*71+x*y*11,37)
	blit("grass02",p,Rect2(0,0,16,16),CELL)
	if path_at(x,y):
		blit("road01",p,Rect2((x&1)*16,(y&1)*16,16,16),CELL)
		# Sample the hand-drawn verge from the road atlas, rotating for each open edge.
		for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			if path_at(x+dir.x,y+dir.y):
				continue
			var angle := Vector2.LEFT.angle_to(Vector2(dir))
			draw_set_transform(p+Vector2(8,8),angle)
			blit("road01_r",Vector2(-8,-8),Rect2(2,0,11,16),Vector2(5,16))
			draw_set_transform(Vector2.ZERO,0)
	elif kind == "~":
		blit("pond_on",p,Rect2((x&1)*16,(y&1)*16,16,16),CELL)
		if tile(x,y-1) != "~":
			blit("pond_edge",p,Rect2(0,0,16,16),Vector2(16,5))
		if seed_id%3 == 0:
			blit("pond_sub",p,Rect2(1,2,14,14),Vector2(14,14))
	elif kind == ".":
		if model.has("study"):
			if seed_id in [0,9]:
				stamp("flower01" if x%2 else "flower02",p)
			elif seed_id%4 == 0:
				stamp("grass01_a",p)
		elif (y>=7 and x>=6 and x<=11) or (y==4 and x>=9 and x<=11):
			blit("egrass",p,Rect2(0,0,16,16),CELL)
			stamp("egrass_u",p-Vector2(0,6))
		elif (x in [4,5,6,10,11] and y in [2,3]) or (y==5 and x in [4,5,11]) or seed_id == 2:
			stamp("flower01" if (x+y)%2 else "flower02",p)
		elif seed_id%4 == 1:
			stamp("grass01_a",p)
	if not model.has("study") and y == 1 and x in [4,5,6,10,11,12]:
		blit("wall01_g",p,Rect2((x&1)*16,0,16,16),CELL)

func tree(p: Vector2, foreground: bool) -> void:
	var shift := 11 if foreground else 0
	draw_ellipse_shadow(p+Vector2(8,10+shift),12)
	blit("tree01gs",p+Vector2(-6,-19+shift),Rect2(11,15,42,43),Vector2(28,34))

func draw_ellipse_shadow(p: Vector2, radius: int) -> void:
	draw_set_transform(p.round(),0,Vector2(1,0.38))
	draw_circle(Vector2.ZERO,radius,Color(0.06,0.17,0.21,0.35))
	draw_set_transform(Vector2.ZERO,0)

func shop(p: Vector2) -> void:
	var a := p+Vector2(-19,-34)
	rect(a+Vector2(-3,39),61,12,"478b70")
	rect(a,45,47,"564858")
	rect(a+Vector2(1,1),43,45,"fae3b0")
	for i in 6:
		blit("kn_h01_a",a+Vector2(i*8,21),Rect2(34,3,8,23),Vector2(8,24))
	for i in 7:
		blit("kn_h01_a",a+Vector2(i*8-4,2),Rect2(2,1,8,30),Vector2(8,22))
	rect(a+Vector2(-4,24),56,2,"833948")
	rect(a+Vector2(-3,1),54,2,"bd5355")
	rect(a+Vector2(-3,0),54,1,"663c4b")
	blit("wk_door1",a+Vector2(19,30),Rect2(0,0,16,31),Vector2(16,17))
	for side in [4,38]:
		var b := a+Vector2(side,30)
		rect(b,11,11,"61505a")
		rect(b+Vector2(1,1),9,8,"8ee3ea")
		rect(b+Vector2(1,2),9,3,"5aa6c7")
		rect(b+Vector2(5,0),1,10,"fff3cb")
		rect(b+Vector2(-1,10),13,2,"c37945")
	for i in 7:
		rect(a+Vector2(13+i*4,25),4,6,"fff6d7" if i%2 else "dc4545")
		rect(a+Vector2(13+i*4,31),4,1,"b3977c" if i%2 else "96363d")
	for side in [0,40]:
		blit("yo_sp1",a+Vector2(side,39),Rect2(0,0,16,32),Vector2(9,13))

func post(p: Vector2,index: int) -> void:
	var done: bool = (int(model.found)&(1<<index))!=0
	var a := p+Vector2(6,-5)
	draw_ellipse_shadow(p+Vector2(8,12),6)
	rect(a,4,18,"57483f")
	rect(a+Vector2(1,1),2,16,"c58d59")
	rect(a-Vector2(4,1),14,9,"4b4347")
	rect(a-Vector2(3,0),12,7,"6fa896" if done else "f9c45a")
	rect(a+Vector2(-3,0),12,1,"fff4ab")
	rect(a+Vector2(-1,3),8,1,"665539")
	if not done:
		rect(a+Vector2(2,-5),1,4,"fff7aa")
		rect(a+Vector2(1,-4),3,1,"fff7aa")

## Sora's ribbon, hair and dress are drawn separately from the imported actors.
## The side pose faces right and is mirrored for the opposite approach.
const SORA_COLOURS := {
	"#":"23203a","h":"40324c","H":"64516d","l":"8a7692",
	"s":"ffcea0","r":"e88e79","w":"fff9e8","y":"ffc451",
	"d":"203c8c","b":"2765db","B":"429aff","c":"8be5ff"}
const SORA_FRONT := [
	"    ##     ##    ",
	"    #B#####B#    ",
	"   ##cBByBBc##   ",
	"  #h#Bbd#dbB#h#  ",
	" #hHH##hhh##Hhh# ",
	" #HHllHHHHHllHh# ",
	"#hHllHHhHHhHHHhh#",
	"#hHHHhhshhhshHhh#",
	"#hhhhhssssssshhh#",
	"#hhhs##sss##shhh#",
	"#h#ss#wsss#wss#h#",
	"###rs#hsss#hsr###",
	"#h#srrsssssrrs#h#",
	"#hh#rssrrrssr#hh#",
	" #h##wrrrrrw##h# ",
	" ###BcwwywwcB### ",
	"  #cb#bByBb#bc#  ",
	"  #ws#ddddd#sw#  ",
	"  #rsbBcBcBbsr#  ",
	"   #bBcBBbBBb#   ",
	"  #dbbBbbBbbbd#  ",
	"   #ddbbbbbdd#   ",
	"    ##ww#ww##    ",
	"    #hh###hh#    ",
	"    #### ####    "]
const SORA_SIDE := [
	"         ##  ##  ",
	"      ###cB##B#  ",
	"    ##hh#BBByb#  ",
	"   #hhHH#Bbd#b#  ",
	"  #hHHHHH##hHhh# ",
	" #hhHllHHHllHHh# ",
	" #hHHHHHhhHHHHhh#",
	"#hhhHHHhhhhhhhhh#",
	"#hhhhhhhhshhssh# ",
	"#hhhhh#hhss##ss# ",
	"#hhhh#sssss#wss# ",
	"#hhhhh#rsss#hss# ",
	"#hhhhhh#ssrrsss# ",
	"#hhhhh#rssssrr#  ",
	" #hh#h##wrrrr#   ",
	"  ##h#BcBwww#    ",
	"   ##bBcb#by#    ",
	"    #dbww#dd#    ",
	"   #db#ss#bBb#   ",
	"   #bB#rr#bBb#   ",
	"  #dbbB##bBbbd#  ",
	"   #ddbbbbbdd#   ",
	"    ###www###    ",
	"      #hhhh#     ",
	"      ######     "]
const SORA_BACK := [
	"    ##     ##    ",
	"    #B#####B#    ",
	"   ##BBbybBB##   ",
	"  #hh##hhh##hh#  ",
	" #hhHHHHHHHHHhh# ",
	" #HHHllHHHllHHh# ",
	"#hHHllHHHHHllHHh#",
	"#hhHHHHHHHHHHHhh#",
	"#hHhhhhhhhhhhhHh#",
	"#hHhhhhhhhhhhhHh#",
	"#hhhhhHhhhHhhhhh#",
	"#hhhhhHhhhHhhhhh#",
	"#hhhhhHhhhHhhhhh#",
	"#hhh#hhhhhhh#hhh#",
	" #hh##hhhhh##hh# ",
	" ###Bc#####cB### ",
	"  #cb#bbbbb#bc#  ",
	"  #ws#ddcdd#sw#  ",
	"  #rsbBcccBbsr#  ",
	"   #bBcBBbBBb#   ",
	"  #dbbBbbBbbbd#  ",
	"   #ddbbbbbdd#   ",
	"    ##ww#ww##    ",
	"    #hh###hh#    ",
	"    #### ####    "]

func draw_sora(p: Vector2) -> void:
	var delta := world-Vector2(State.SORA)
	var heading := facing(delta if absf(delta.x) > absf(delta.y) else Vector2(0,delta.y))
	var key := "sora."+str(heading)
	if not art.has(key):
		var rows := SORA_FRONT if heading == 5 else (SORA_BACK if heading == 1 else SORA_SIDE)
		var image := Image.create_empty(17,rows.size(),false,Image.FORMAT_RGBA8)
		for y in rows.size():
			for x in rows[y].length():
				var ch: String = rows[y][x]
				if ch != " ":
					image.set_pixel(x,y,Color(SORA_COLOURS[ch]))
		if heading == 9:
			image.flip_x()
		art[key] = ImageTexture.create_from_image(image)
	draw_ellipse_shadow(p+Vector2(8,12),8)
	stamp(key,p-Vector2(0,11))

func partner_sprite(p: Vector2) -> void:
	if not model.has("party"):
		actor(p,"pikachu",tail_face,true)
		return
	var id: String = model.party.starter
	var leader := "academy"
	if model.has("journey"):
		var roster: Dictionary = model.journey.roster
		leader = roster.team[0]
		id = Roster.species(roster,leader,id)
	if leader == "academy" and model.party.hp == 0:
		return
	var frame := ((tail_face-1)>>1)+int(progress > 0.06 and progress < 0.85)
	var eclipse := id == State.Trial.RIVAL
	if eclipse:
		id = "cleffa"
	var key: String = "partner_"+id+"."+str(frame)
	if art.has(key):
		draw_ellipse_shadow(p+Vector2(8,11),8)
		if eclipse:
			blit(key,p+Vector2(-8,-16),Rect2(0,0,32,32),Vector2(32,32),Color(0.80,0.65,1.0))
		else:
			stamp(key,p+Vector2(-8,-16))

## Pixel layers relative to the crown. The brim follows the trainer's facing.
func draw_headwear(p: Vector2, heading: int, coat: String) -> void:
	var side := -1 if heading == 9 else (1 if heading == 13 else 0)
	var rear := heading == 1
	var hood := coat == "raincoat"
	var field := coat == "survey_jacket"
	var edge := "27334c"
	var shade: String = FABRIC[coat]
	var cloth := "ffc547" if hood else ("379d90" if field else "425993")
	var light := "fff09a" if hood else ("88dbb5" if field else "8099cf")
	var crown := p+Vector2(0,int(rear))
	rect(crown+Vector2(-4,0),9,1,edge)
	rect(crown+Vector2(-6,1),13,1,edge)
	rect(crown+Vector2(-7,2),15,2,edge)
	rect(crown+Vector2(-8,4),17,7,edge)
	rect(crown+Vector2(-4,1),9,1,cloth)
	rect(crown+Vector2(-6,2),13,7,cloth)
	rect(crown+Vector2(-7,4),15,6,shade)
	rect(crown+Vector2(-6,3),11,4,cloth)
	rect(crown+Vector2(-4,2),5,1,light)
	rect(crown+Vector2(-5,3),2,1,light)
	if hood:
		# Raised storm hood with a dark seal and reflective seam.
		rect(crown+Vector2(-5,7),11,1,light)
		rect(crown+Vector2(-6,9),13,3,edge)
		for x in [-8,6]:
			if signi(x) == side:
				continue
			rect(crown+Vector2(x,7),3,6,edge)
			rect(crown+Vector2(x+1,7),1,5,cloth)
		if rear:
			rect(crown+Vector2(-5,10),11,2,shade)
		elif side != 0:
			rect(crown+Vector2(-8 if side < 0 else 2,9),7,2,shade)
	else:
		rect(crown+Vector2(-7,7),15,1,"f6cb6b" if field else "a6b7db")
		if field:
			rect(crown+Vector2(-10,9),21,2,edge)
			rect(crown+Vector2(-8,8),17,2,shade)
			rect(crown+Vector2(-9,9),19,1,"4bb69a")
			rect(crown+Vector2(-7,11),15,1,edge)
		elif side != 0:
			rect(crown+Vector2(-7,10),15,2,edge)
			var brim := crown+Vector2(4 if side > 0 else -10,8)
			rect(brim,7,3,edge)
			rect(brim+Vector2(1,1),5,1,"637bb2")
		elif not rear:
			rect(crown+Vector2(-6,9),13,3,edge)
			rect(crown+Vector2(-5,9),11,2,shade)
			rect(crown+Vector2(-4,10),9,1,"637bb2")
		if not rear:
			var pin := crown+Vector2(side*5,5)
			rect(pin+Vector2(-2,-1),5,4,edge)
			rect(pin+Vector2(-1,-1),3,3,"f7bb49")
			rect(pin+Vector2(0,-2),1,5,"fff5b2")

func fallback_player(p: Vector2) -> void:
	var coat: String = profile.get("outfit","academy_uniform")
	draw_ellipse_shadow(p+Vector2(8,13),8)
	rect(p+Vector2(3,1),10,12,"233457")
	rect(p+Vector2(3,4),10,6,FABRIC[coat])
	rect(p+Vector2(1,-7),14,11,"48304a")
	if face != 1:
		var shift := -2 if face == 9 else (2 if face == 13 else 0)
		rect(p+Vector2(2+shift,-6),12,9,"f4bb8f")
		for x in [4,10]:
			if (x == 4 and face != 13) or (x == 10 and face != 9):
				rect(p+Vector2(x+shift,-2),2,2,"342e43")
		rect(p+Vector2(7+shift,4),2,5,"ffbd54")
	draw_headwear(p+Vector2(8,-14),face,coat)

func actor(p: Vector2, key: String, heading: int, walking: bool) -> void:
	var frame := heading
	if walking and progress < 0.85 and progress > 0.06:
		frame += 1 if turn%2 else 3
	var a := p.round()+Vector2(-8,-16)
	draw_ellipse_shadow(a+Vector2(16,28),9)
	var source := key+"."+str(frame)
	if key != bank:
		stamp(source,a)
	if key == bank:
		# Replace only the original cap, preserving the lower face and hair.
		# Both trainer banks bob up by one pixel on alternate walking frames.
		var lift := int(frame != heading)
		var cut := (18 if heading == 1 else 16)-lift
		blit(source,a+Vector2(0,cut),Rect2(0,cut,32,32-cut),Vector2(32,32-cut))
		var coat: String = profile.get("outfit","academy_uniform")
		var fabric: String = FABRIC[coat]
		draw_headwear(a+Vector2(16 if heading == 13 else 15,6-lift),heading,coat)
		if heading == 1 and bank == "heroine":
			rect(a+Vector2(11,18-lift),9,2,"263148")
			rect(a+Vector2(13,19-lift),5,2,"334669")
		var body := a+Vector2(12,22-lift)
		if heading == 5:
			rect(body,8,5,fabric)
			rect(body+Vector2(1,0),6,1,"fffce7")
			rect(body+Vector2(3,1),2,3,"ffc744")
			rect(body+Vector2(6,3),1,1,"ffe18a")
		elif heading == 1:
			rect(body+Vector2(-1,1),2,4,fabric)
			rect(body+Vector2(7,1),2,4,fabric)
		else:
			var sleeve := body+Vector2(1 if heading == 9 else 3,0)
			rect(sleeve,4,5,fabric)
			rect(sleeve+Vector2(0,3),4,1,"ffd27b" if coat != "raincoat" else "34405d")

func study_block(spot: Vector2i, p: Vector2) -> void:
	# Fallback for older installations with only the movement grid.
	var x := spot.x
	var y := spot.y
	var left := tile(x-1,y) == "H"
	var right := tile(x+1,y) == "H"
	var door: bool = grid[State.Town.index_at(spot)] == 105
	if not left and not right and not door:
		blit("rock01",p-Vector2(1,5),Rect2(0,0,32,32),Vector2(18,20))
		return
	if tile(x,y+1) != "H":
		rect(p,16,15,"805256")
		rect(p,16,12,"ffe8be")
		rect(p,16,2,"bc8a75")
		if door:
			rect(p+Vector2(1,0),14,15,"613d4b")
			blit("wk_door1",p+Vector2(2,-2),Rect2(0,0,16,31),Vector2(12,16))
		else:
			rect(p+Vector2(3,2),10,9,"714f58")
			rect(p+Vector2(4,3),8,6,"83c8da")
			rect(p+Vector2(4,3),8,1,"e4ffff")
			rect(p+Vector2(7,3),1,6,"f0dfb6")
			rect(p+Vector2(2,10),12,1,"bb7869")
	else:
		rect(p,16,15,"79394c")
		for i in 3:
			var line := p+Vector2(0,5*i)
			rect(line,16,4,"c35254")
			rect(line,16,1,"fc876c")
			for j in 2:
				rect(line+Vector2(j*8+(i%2)*4,1),1,3,"983b4a")
		if tile(x,y-1) != "H":
			rect(p,16,3,"693a50")
			rect(p+Vector2(0,1),16,1,"fba46b")
		if tile(x,y+2) != "H":
			rect(p+Vector2(-1,13),18,3,"643747")
	if not left:
		rect(p,2,15,"6a4052")
	if not right:
		rect(p+Vector2(14,0),2,15,"6a4052")

func _draw() -> void:
	if model.is_empty() or art.is_empty():
		return
	var size := get_viewport_rect().size
	var spacing := STUDY_CELL if has_mesh and model.has("study") else CELL
	var player := (from.lerp(world,progress)*spacing).round()
	var partner := (trailing.lerp(follower,progress)*spacing).round()
	var origin := (size/2-player-Vector2(8,0)).round()
	var low := Vector2i((-origin/spacing).floor())-Vector2i(2,2)
	var high := Vector2i(((size-origin)/spacing).ceil())+Vector2i(2,3)
	var use_land := has_mesh and model.has("study")
	if not use_land:
		for y in range(low.y,high.y):
			for x in range(low.x,high.x):
				ground(x,y,origin+Vector2(x,y)*spacing)
	var row := roundi(player.y/spacing.y)
	for y in range(low.y,high.y):
		for x in range(low.x,high.x):
			var spot := Vector2i(x,y)
			var p := origin+Vector2(spot)*spacing
			var kind := tile(x,y)
			if model.has("study"):
				if (kind == "T" and not use_land) or (kind==" " and (x+y)%2==0):
					tree(p,tile(x,y-1)==".")
				elif kind == "H" and not has_buildings:
					study_block(spot,p)
				elif kind == ">":
					blit("board_ab",p,Rect2(0,0,32,32),spacing)
				continue
			if spot in [Vector2i(1,3),Vector2i(14,4),Vector2i(7,9)]:
				blit("rock01",p-Vector2(1,4),Rect2(0,0,32,32),Vector2(18,19))
			elif kind == "T" or (kind==" " and (x+y)%2==0):
				tree(p,tile(x,y-1) in [".","=","~"])
			elif spot in State.STATIONS:
				pass
			elif spot == State.SORA:
				draw_sora(p)
			elif spot == Vector2i(8,2):
				shop(p)
		for i in (0 if model.has("study") else State.STATIONS.size()):
			var gauge: Vector2i = State.STATIONS[i]
			if y == gauge.y:
				post(origin+Vector2(gauge)*spacing,i)
		if y == roundi(partner.y/spacing.y):
			partner_sprite(origin+partner)
		if y == row:
			actor(origin+player,bank,face,true)
	if not model.has("study"):
		var gate := origin+Vector2(8,10)*spacing
		for i in 5:
			rect(gate+Vector2(2+i,5+i),13-i*2,2,"6f4350")
			rect(gate+Vector2(3+i,5+i),11-i*2,1,"ffe577")
	if State.weather(model.steps) == "Rain":
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.08,0.14,0.26,0.14))
		for i in 46:
			var pt := Vector2(fposmod(i*67-elapsed*27,size.x),fposmod(i*97+elapsed*132,size.y))
			draw_line(pt,pt+Vector2(-2,10),Color(0.7,0.9,1,0.65))
