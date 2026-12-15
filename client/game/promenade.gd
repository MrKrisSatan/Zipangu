extends "res://game/garden.gd"
## Public Aetheris courtyards. Rounded native pixels, shared field actor frames.
const City = State.City
const ROOFS := {"park":"419c83","academy":"565399","medical":"dc4960","battle":"e07e3c",
	"airport":"477eb6","male_dorms":"6474bf","female_dorms":"bd597f","research":"536699",
	"entertainment":"a04fb0","shopping":"df515a","administration":"42847f","hall":"8c515f"}
var place := ""
var exits := {}

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 1

func show_state(d: Dictionary) -> void:
	if place != d.district:
		place = d.district
		exits = City.gates(place)
		model = {}
		face = 5
	super.show_state(d)
	if not City.walkable(place,Vector2i(follower)):
		for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.UP]:
			if City.walkable(place,Vector2i(world+dir)):
				follower = world+dir
				trailing = follower
				break

func sky(size: Vector2) -> void:
	rect(Vector2.ZERO,ceili(size.x),ceili(size.y),"7cc6ea")
	for layer in 2:
		for i in 9:
			var x := fposmod(i*119+elapsed*(3+layer*4),size.x+138)-86
			var y := fposmod(i*71+layer*107,size.y+60)-30
			var p := Vector2(x,y).round()
			var c := "d6eff8" if layer else "a4ddf3"
			for j in 5:
				draw_circle(p+Vector2(j*10,0),[8,13,20,14,9][j],Color(c))
			rect(p-Vector2(8,-2),56,6,c)
			rect(p+Vector2(3,8),33,2,"98d7ed")

func paving(p: Vector2, x: int, y: int) -> void:
	var hall := place == "hall"
	var road := y == 6 or x == 8 or (x == 12 and y >= 4 and y < 6)
	if place == "park":
		road = road or (x == 3 and y < 6) or (x in [6,10] and y in [2,3,4,5]) or (x in [7,9] and y == 2)
	if hall:
		rect(p,16,15,"80544c")
		for j in 3:
			rect(p+Vector2(0,j*5),15,4,"bd8661" if (x+y+j)%2 else "b77c59")
		if x in [7,8,9]:
			rect(p,16,15,"a33151")
			if x != 8:
				rect(p+Vector2(2 if x==7 else 12,0),2,15,"ffcb75")
	elif road or place in ["airport","battle","administration"]:
		var stone := place in ["airport","administration"]
		rect(p,16,15,"94a9be" if stone else "c9a16d")
		var colour := "c6d5db" if stone else ("f5d693" if (x+y)%2 else "efd09b")
		rect(p,15,7,colour)
		rect(p+Vector2(0,8),7,7,colour)
		rect(p+Vector2(8,8),8,7,colour)
		rect(p+Vector2(15,0),1,7,colour)
		if place == "airport" and y in [7,8]:
			rect(p,16,15,"586780")
			if x%2 and y == 7:
				rect(p+Vector2(0,14),14,2,"fff4c7")
	else:
		if not art.is_empty():
			blit("grass02",p,Rect2(0,0,16,16),CELL)
		else:
			rect(p,16,15,"72cf9d")
			rect(p+Vector2(3,4),2,2,"61b794")
			rect(p+Vector2(11,10),3,1,"97dfa5")
		if (x*7+y*13)%17 in [3,4] and x != 12:
			if not art.is_empty():
				stamp("flower01" if x%2 else "flower02",p)
			else:
				for dx in [3,10]:
					rect(p+Vector2(dx,5+dx%3),4,4,"fff9c6")
					rect(p+Vector2(dx+1,6+dx%3),2,2,"f58e61")

func terminal(p: Vector2) -> void:
	var a := p-Vector2(19,32)
	rect(a+Vector2(0,9),55,38,"374565")
	rect(a+Vector2(2,11),51,33,"f9e8c3")
	rect(a+Vector2(1,13),53,21,"658caa")
	for x in 8:
		var pane := a+Vector2(3+6*x,16)
		rect(pane,5,15,"7dd1e4")
		rect(pane,5,4,"beeff3")
		rect(pane+Vector2(0,7),5,1,"5483a6")
		rect(pane+Vector2(0,12),5,3,"64bbd9")
	rect(a+Vector2(-3,6),61,8,"395577")
	rect(a+Vector2(-2,5),59,6,"649ed3")
	rect(a+Vector2(0,4),55,2,"ecf4fa")
	rect(a+Vector2(15,29),25,18,"42496a")
	rect(a+Vector2(16,32),23,14,"94c6dd")
	rect(a+Vector2(27,32),1,14,"304966")
	rect(a+Vector2(12,27),31,5,"346ba4")
	rect(a+Vector2(14,27),27,2,"ffc745")
	rect(a+Vector2(3,-13),10,18,"525b79")
	rect(a+Vector2(4,-13),5,18,"f4dfc2")
	rect(a+Vector2(-3,-19),22,11,"334563")
	rect(a+Vector2(-1,-17),18,6,"77dbeb")
	rect(a+Vector2(7,-17),1,6,"34496c")
	rect(a+Vector2(-4,-20),24,3,"526492")
	rect(a+Vector2(7,-26),2,6,"394465")
	rect(a+Vector2(6,-27),4,3,"ff6758" if int(elapsed*2)%2 else "ffc280")

func beacon(p: Vector2) -> void:
	rect(p+Vector2(1,9),14,5,"333e5b")
	rect(p+Vector2(5,0),6,11,"e4ab62")
	rect(p+Vector2(4,4),8,3,"fff5ce")
	rect(p+Vector2(3,0),10,3,"ef6c4c")

func shuttle(a: Vector2) -> void:
	# Parked island shuttle. The terminal has no travel actions yet.
	draw_set_transform(a+Vector2(39,32),0,Vector2(1,0.28))
	draw_circle(Vector2.ZERO,39,Color("8ca7b6"))
	draw_set_transform(Vector2.ZERO,0)
	for side in [-1,1]:
		for i in 19:
			var root := a+Vector2(38-i,22+side*(i+5))
			rect(root,18-int(i/2.0),2,"394c71")
			rect(root+Vector2(1,0),15-int(i/2.0),1,"f3f6e9" if i<15 else "f3734a")
			if i < 8:
				rect(a+Vector2(9-i,22+side*(i+4)),9,2,"406c96")
		var engine := a+Vector2(36,19+side*14)
		rect(engine,13,8,"35405c")
		rect(engine+Vector2(1,1),10,6,"4c92c1")
		rect(engine+Vector2(2,1),8,2,"a8def0")
		rect(engine+Vector2(11,0),2,8,"f9e6c7")
	for i in 15:
		var dy := absi(i-7)
		var edge := int(dy*dy/5.0)
		var span := 75-edge*2
		var p := a+Vector2(4+edge,15+i)
		rect(p,span,1,"354969")
		if dy < 7:
			rect(p+Vector2(1,0),span-2,1,"f8f8e9" if i<10 else "c3d7db")
	rect(a+Vector2(10,23),57,3,"e87746")
	rect(a+Vector2(21,19),39,3,"48749a")
	for i in 8:
		rect(a+Vector2(23+5*i,19),2,3,"f9f6e6")
	for i in 5:
		rect(a+Vector2(64+i,17+i),4,2,"344861")
	for i in 12:
		rect(a+Vector2(3+i,10+i),6,2,"406ea6")
		rect(a+Vector2(5+i,10+i),2,2,"e87551")

func landmark(p: Vector2) -> void:
	if place == "airport":
		terminal(p)
		return
	if place == "shopping" and not art.is_empty():
		shop(p)
		return
	var a := (p-Vector2(17,33)).round()
	var roof: String = ROOFS[place]
	rect(a+Vector2(-2,39),55,9,"526269")
	rect(a,50,46,"534763")
	rect(a+Vector2(2,2),46,41,"ffe5b4")
	rect(a+Vector2(1,38),48,5,"e2ae80")
	for side in [5,34]:
		rect(a+Vector2(side,24),11,12,"58516a")
		rect(a+Vector2(side+1,25),9,9,"70c4d9")
		rect(a+Vector2(side+1,25),9,2,"dcffff")
		rect(a+Vector2(side+5,25),1,9,"f9e8cd")
		rect(a+Vector2(side-1,35),13,2,"c88a62")
	rect(a+Vector2(18,24),14,22,"734557")
	rect(a+Vector2(20,26),10,19,"433b59" if place == "academy" else "a66456")
	rect(a+Vector2(27,36),2,2,"ffe99d")
	for i in 5:
		var shift := 6-i*3
		rect(a+Vector2(shift,i*4),50-2*shift,5,"594361")
		rect(a+Vector2(shift+1,i*4),48-2*shift,3,roof)
		rect(a+Vector2(shift+2,i*4),46-2*shift,1,"f9c581")
	if place == "medical":
		draw_circle(a+Vector2(25,11),10,Color("fff6db"))
		rect(a+Vector2(23,4),4,14,roof)
		rect(a+Vector2(18,9),14,4,roof)
	elif place == "research":
		draw_circle(a+Vector2(25,8),15,Color("6472a0"))
		draw_line(a+Vector2(23,6),a+Vector2(40,-6),Color("28395a"),6)
		draw_line(a+Vector2(23,4),a+Vector2(40,-8),Color("b0d9ed"),2)
	elif place in ["academy","administration"]:
		for x in [0,41]:
			rect(a+Vector2(x,-5),9,21,"f0ca95")
			for i in 7:
				rect(a+Vector2(x+4-i,-12+i),i*2+1,1,roof)
		draw_circle(a+Vector2(25,8),8,Color("51475d"))
		draw_circle(a+Vector2(25,8),6,Color("fff6cb"))
		rect(a+Vector2(25,4),1,5,"453b50")
		rect(a+Vector2(25,8),4,1,"453b50")
	elif place == "entertainment":
		for i in 9:
			rect(a+Vector2(2+5*i,14),3,3,"ffefa1" if (i+int(elapsed*4))%2 else "ff89bb")
	else:
		rect(a+Vector2(24,-9),2,13,"654362")
		rect(a+Vector2(26,-9),11,6,roof)
		rect(a+Vector2(27,-8),8,2,"ffdb7a")

func fountain(p: Vector2) -> void:
	for i in 4:
		var shift: int = [0,-4,-6,-8][i]
		draw_set_transform(p+Vector2(0,shift),0,Vector2(1,0.5))
		draw_circle(Vector2.ZERO,[25,25,22,19][i],Color(["576083","e9d3a4","fff4d7","44b6d2"][i]))
	draw_set_transform(Vector2.ZERO,0)
	rect(p-Vector2(4,28),8,21,"8587a6")
	rect(p-Vector2(3,28),3,20,"fff2d3")
	rect(p-Vector2(10,28),20,5,"fbe7b8")
	rect(p-Vector2(8,29),16,2,"51cee4")
	for i in 24:
		var t := fposmod(elapsed+i*0.093,1)
		var reach := 17*t*(1 if i%2 else -1)
		rect(p+Vector2(reach,-30+22*t-56*t*(1-t)),2,3,"dcffff" if i%3 else "74ddfa")

func marker(p: Vector2, port: String) -> void:
	var dir: Vector2i = State.DIR[City.OUT[port]]
	var mid := (p+Vector2(8,7)+Vector2(dir)*(4+roundf(sin(elapsed*4)))).round()
	draw_set_transform(mid,Vector2.UP.angle_to(Vector2(dir)))
	for i in 6:
		rect(Vector2(-i-1,i-4),i*2+3,2,"754439")
	for i in 5:
		rect(Vector2(-i,i-3),i*2+1,1,"ffe16d")
	rect(Vector2(-2,2),5,4,"754439")
	rect(Vector2(-1,1),3,4,"ffe16d")
	draw_set_transform(Vector2.ZERO,0)

func _draw() -> void:
	if model.is_empty() or not visible:
		return
	var size := get_viewport_rect().size
	var player := (from.lerp(world,progress)*CELL).round()
	var partner := (trailing.lerp(follower,progress)*CELL).round()
	var origin := (size/2-player-Vector2(8,0)).round()
	origin.x = clampf(origin.x,minf(size.x-290,(size.x-272)/2),maxf(18,(size.x-272)/2))
	origin.y = clampf(origin.y,minf(size.y-185,16),maxf(40,(size.y-165)/2+10))
	if size.y >= 180 and player.y < 120:
		origin.y = maxf(origin.y,16)
	if size.y >= 210:
		origin.y = (size.y-165)/2+4
	if size.x >= 280:
		origin.x = (size.x-272)/2
	origin = origin.round()
	sky(size)
	rect(origin,272,176,"695772")
	rect(origin,272,171,"aa876e")
	for y in 11:
		for x in 17:
			var spot := Vector2i(x,y)
			var p := origin+Vector2(spot)*CELL
			paving(p,x,y)
			if x in [0,16] or y in [0,10]:
				if exits.has(spot):
					for i in 3:
						rect(p+Vector2(0,i*5),16,4,"f6e6ba")
				else:
					rect(p,16,15,"397365" if place != "hall" else "603c51")
					rect(p,16,10,"579568" if place != "hall" else "9f6957")
					rect(p,16,2,"afd774" if place != "hall" else "e8b671")
					rect(p+Vector2(2,3),4,2,"86be70" if place != "hall" else "bd8267")
	if place == "park":
		for x in [76,188]:
			for y in [9,151]:
				var pt := origin+Vector2(x,y)
				rect(pt,26,5,"518e61")
				for i in 6:
					rect(pt+Vector2(i*4+1,(i%2)-1),3,3,"ffe383" if i%2 else "fff3ea")
	if place == "hall":
		for i in 4:
			var a := origin+Vector2(69+i*24,8)
			rect(a,17,29,"533b56")
			rect(a+Vector2(1,1),15,25,["b93449","583980","218469","b14c89"][i])
			rect(a+Vector2(-1,0),19,3,"ffc667")
			draw_circle(a+Vector2(8,13),4,Color("ffe6a2"))
	if place == "battle":
		var court := origin+Vector2(76,47)
		draw_rect(Rect2(court,Vector2(108,68)),Color("ba764e"))
		draw_rect(Rect2(court,Vector2(108,68)),Color("fff3c7"),false,2)
		rect(court+Vector2(0,33),108,2,"fff3c7")
		draw_arc(court+Vector2(54,34),13,0,TAU,24,Color("fff3c7"),2)
	for spot in exits:
		marker(origin+Vector2(spot)*CELL,exits[spot].port)
	for row in 11:
		if row == 3:
			landmark(origin+Vector2(12,3)*CELL)
		if row == 4 and place == "airport":
			shuttle(origin+Vector2(32,28))
		if row == 4 and place == "park":
			fountain(origin+Vector2(136,70))
		for spot in [Vector2i(2,3),Vector2i(3,8),Vector2i(14,8)]:
			if row == spot.y:
				var p := origin+Vector2(spot)*CELL
				if place == "airport":
					if row == 8:
						beacon(p)
					continue
				if not art.is_empty() and place != "hall":
					tree(p,false)
				else:
					rect(p+Vector2(3,2),11,11,"95585a")
					draw_circle(p+Vector2(8,-3),9,Color("347969"))
					draw_circle(p+Vector2(7,-6),7,Color("7dbf68"))
		if not art.is_empty() and row == roundi(partner.y/CELL.y):
			actor(origin+partner,"pikachu",tail_face,true)
		if row == roundi(player.y/CELL.y):
			if not art.is_empty():
				actor(origin+player,bank,face,true)
			else:
				var a := origin+player
				draw_ellipse_shadow(a+Vector2(8,13),8)
				rect(a+Vector2(3,1),10,12,"233457")
				rect(a+Vector2(2,-7),12,10,"f4bb8f")
				rect(a+Vector2(1,-10),14,6,"c94151")
				rect(a+Vector2(4,-2),2,2,"342e43")
				rect(a+Vector2(10,-2),2,2,"342e43")
				rect(a+Vector2(7,4),2,5,"ffbd54")
