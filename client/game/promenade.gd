extends "res://game/garden.gd"
## Public Aetheris courtyards. Rounded native pixels, shared field actor frames.
const City = State.City
const Interiors = preload("res://game/interiors.gd")
const Streets = preload("res://game/streets.gd")
const ROOFS := {"park":"419c83","academy":"565399","medical":"dc4960","battle":"e07e3c",
	"airport":"477eb6","male_dorms":"6474bf","female_dorms":"bd597f","research":"536699",
	"entertainment":"a04fb0","shopping":"df515a","administration":"42847f","hall":"8c515f"}
var place := ""
var exits := {}
var streets := Streets.new()
var street := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 1

func show_state(d: Dictionary) -> void:
	if place != d.district:
		place = d.district
		exits = City.gates(place)
		var venue := City.Campus.info(place)
		street = venue.get("kind","") == "street"
		streets.prepare(self,venue)
		model = {}
		face = State.Journey.FACES[d.journey.facing] if City.region(place) != "" and d.has("journey") else 5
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
	if Interiors.Plan.is_interior(place):
		Interiors.draw(self,origin)
		return
	var regional := City.region(place) != ""
	if regional:
		lab_ground(origin,size)
	else:
		streets.skyline(origin,size)
		if street:
			streets.street_ground(origin)
		else:
			courtyard(origin)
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
		if regional:
			lab_row(origin,row)
		elif street:
			streets.street_row(origin,row)
		elif row == 3:
			landmark(origin+Vector2(12,3)*CELL)
		if row == 4 and place == "airport":
			shuttle(origin+Vector2(32,28))
		if row == 4 and place == "park":
			fountain(origin+Vector2(136,70))
			professor(origin+Vector2(7,4)*CELL)
			atlas(origin+Vector2(9,4)*CELL)
		for spot in [Vector2i(2,3),Vector2i(3,8),Vector2i(14,8)]:
			if not regional and not street and row == spot.y:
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
		if not regional and place != "hall" and row == 4:
			streets.signs(origin)
		if not art.is_empty() and row == roundi(partner.y/CELL.y):
			partner_sprite(origin+partner)
		if row == roundi(player.y/CELL.y):
			if not art.is_empty():
				actor(origin+player,bank,face,true)
			else:
				fallback_player(origin+player)

func courtyard(origin: Vector2) -> void:
	for y in 11:
		for x in 17:
			var spot := Vector2i(x,y)
			var p := origin+Vector2(spot)*CELL
			paving(p,x,y)
			if x in [0,16] or y in [0,10]:
				if place != "hall" or exits.has(spot):
					streets.border(p,exits.has(spot),x in [0,16])
				else:
					rect(p,16,15,"603c51")
					rect(p,16,10,"9f6957")
					rect(p,16,2,"e8b671")
					rect(p+Vector2(2,3),4,2,"bd8267")
	if place != "hall":
		streets.district_detail(origin)

# Extend the shore or woodland past the navigable perimeter.
func lab_ground(origin: Vector2, size: Vector2) -> void:
	var coast := place == "kanto"
	rect(Vector2.ZERO,ceili(size.x),ceili(size.y),"319fc3" if coast else "306d64")
	for y in range(floori(-origin.y/15),ceili((size.y-origin.y)/15)+1):
		for x in range(floori(-origin.x/16),ceili((size.x-origin.x)/16)):
			var p := origin+Vector2(x,y)*CELL
			var kind := City.lab_tile(place,x,y)
			if kind != "":
				lab_cell(p,x,y,kind)
			elif x == 8 and exits.has(Vector2i(8,0 if y < 0 else 10)):
				lab_cell(p,x,y,"=")
			elif place == "johto_route" and x in [3,4]:
				lab_cell(p,x,y,"~")
			elif place == "violet" and y in [6,7]:
				lab_cell(p,x,y,"~")
			elif place == "johto" and x in [5,6] and y >= 11:
				lab_cell(p,x,y,"~")
			elif coast and y >= (7 if x < 0 else 10):
				lab_cell(p,x,y,"~")
			else:
				woodland(p)

func woodland(p: Vector2) -> void:
	if art.has("tree01gs"):
		tree(p,false)
		return
	rect(p+Vector2(5,2),6,11,"684541")
	draw_ellipse_shadow(p+Vector2(8,11),9)
	for i in 3:
		var r := 11-i*2
		var mid := p+Vector2(8,-i*6)
		draw_circle(mid,r,Color("26514e"))
		draw_circle(mid-Vector2(0,1),r-1,Color(["408557","4d9d5a","79be68"][i]))
		rect(mid-Vector2(4,4),5,2,"bce57a")
		rect(mid-Vector2(6,2),3,2,"bce57a")

func lab_cell(p: Vector2, x: int, y: int, kind: String) -> void:
	var coastal := place == "kanto"
	var src := Rect2((x&1)*16,(y&1)*16,16,16)
	if kind == "~":
		if art.has("pond_on"):
			blit("pond_on",p,src,CELL)
		else:
			rect(p,16,15,"48bdce" if coastal else "3899c5")
		var motion := roundf(3*sin(elapsed*2+x+y))
		if posmod(x*5+y*7,3) == 0:
			rect(p+Vector2(5+motion,6+posmod(x*3+y*5,7)),6,1,"adf5f5")
		var shore := City.lab_tile(place,x,y-1) not in ["~","|",""]
		if shore or (coastal and ((x < 0 and y == 7) or (x > 16 and y == 10))) or (place == "violet" and y == 6):
			rect(p,16,5,"966645")
			rect(p,16,2,"559450")
			rect(p+Vector2(3,2),2,2,"dba968")
			rect(p+Vector2(0,5),16,1,"d9ffed")
		if place in ["johto","johto_route"]:
			rect(p+Vector2(0 if x in [3,5] else 14,0),2,15,"2e7071")
		return
	if kind == "|":
		var vertical := coastal or place == "violet"
		rect(p,16,15,"714444")
		for i in (5 if vertical else 4):
			var pos := p+Vector2(1,i*3) if vertical else p+Vector2(i*4,1)
			rect(pos,14 if vertical else 3,2 if vertical else 13,"ebb172" if i%2 else "d89862")
		for i in [0,12]:
			var post := p+Vector2(i,5) if vertical else p+Vector2(6,i-3)
			rect(post,4,6,"683f3b")
			rect(post+Vector2(0,-1),4,3,"ffe28b")
		return
	if kind == "g":
		if art.has("egrass"):
			blit("egrass",p,Rect2(0,0,16,16),CELL)
			stamp("egrass_u",p-Vector2(0,6))
		else:
			rect(p,16,15,"27795e")
			for i in 6:
				var a := p+Vector2((x*3+y*7+i*5)%13,7*(i%2))
				rect(a,2,5,"acd953")
				rect(a+Vector2(1,3),3,4,"50ad55")
				rect(a+Vector2(3,1),1,3,"77d577")
		return
	if kind == "=" and place in ["violet","pewter"]:
		var violet := place == "violet"
		rect(p,16,15,"655268" if violet else "99816c")
		for i in 3:
			var a := p+Vector2(0,5*i)
			rect(a,16,4,"d9c7b7" if violet else "e0c293")
			rect(a,16,1,"ffeed5")
			rect(a+Vector2(4+((i+y)&1)*8,0),1,4,"9b8183")
		return
	if art.has("grass02"):
		blit("grass02",p,Rect2(0,0,16,16),CELL,Color("faffdf") if coastal else Color.WHITE)
		if kind == "=":
			blit("road01",p,src,CELL)
			for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if City.lab_tile(place,x+dir.x,y+dir.y) in ["=","|","#"] or (x == 8 and dir.y != 0 and (y+dir.y < 0 or y+dir.y > 10)):
					continue
				draw_set_transform(p+Vector2(8,8),Vector2.LEFT.angle_to(Vector2(dir)))
				blit("road01_r",Vector2(-8,-8),Rect2(2,0,11,16),Vector2(5,16))
				draw_set_transform(Vector2.ZERO,0)
		elif kind == "f":
			stamp("flower01" if coastal else "flower02",p)
		elif (x*7+y*3)%4 == 2:
			stamp("grass01_a",p)
	else:
		var path := kind == "="
		rect(p,16,15,"f3d292" if path else ("99d572" if coastal else "71c794"))
		for i in 3:
			var a := p+Vector2((x*3+y*11+i*5)%13,(y*7+x+i*4)%12)
			rect(a,2,1,"daa97e" if path else "55af78")
			if kind == "f":
				rect(a-Vector2(1,2),4,3,"fffbd6")
				rect(a-Vector2(0,1),2,2,"f77d47")

func lab_row(origin: Vector2, row: int) -> void:
	for x in 17:
		var p := origin+Vector2(x,row)*CELL
		match City.lab_tile(place,x,row):
			"T":
				woodland(p+Vector2(0,10) if row == 10 else p)
			"s":
				draw_ellipse_shadow(p+Vector2(8,12),7)
				rect(p+Vector2(6,4),4,9,"694344")
				rect(p-Vector2(0,3),16,12,"784239")
				rect(p+Vector2(1,-2),14,9,"fff2c2")
				for i in 2:
					rect(p+Vector2(3,1+i*3),10-i*3,1,"8c5a3a")
			"r":
				if art.has("rock01"):
					blit("rock01",p-Vector2(1,5),Rect2(0,0,32,32),Vector2(18,20))
				else:
					draw_circle(p+Vector2(8,5),8,Color("534a58"))
					draw_circle(p+Vector2(8,4),7,Color("958682"))
					rect(p+Vector2(4,0),6,3,"e2cdc3")
			"u":
				draw_ellipse_shadow(p+Vector2(8,11),9)
				rect(p+Vector2(2,-9),12,21,"355958")
				rect(p+Vector2(3,-7),8,17,"8fa48e")
				rect(p+Vector2(4,-6),2,15,"d4d6a2")
				rect(p+Vector2(0,-11),16,6,"587760")
				rect(p+Vector2(1,-10),14,3,"afce78")
				rect(p+Vector2(7,-3),4,5,"3e6263")
				rect(p+Vector2(8,-2),2,2,"cce8b2")
				rect(p+Vector2(1,9),14,3,"648570")
			"b":
				draw_ellipse_shadow(p+Vector2(8,12),6)
				rect(p+Vector2(7,-12),2,25,"533746")
				rect(p+Vector2(2,-12),12,2,"fff1af")
				rect(p+Vector2(3,-10),10,15,"7650a4" if place == "violet" else "ce573b")
				for i in 4:
					rect(p+Vector2(7-i,-8+i),2+2*i,7-i*2,"ffd770")
			"P":
				professor(p)
			"v":
				if art.has("girl1.5"):
					actor(p,"girl1",5,false)
				else:
					researcher(p,"b85945","ec7868")
	if row == 3 and City.LABS.has(place):
		laboratory(origin+Vector2(10,1)*CELL)
	if row == 4 and place in ["violet","pewter"]:
		gym(origin+Vector2(5,1)*CELL)

func gym(a: Vector2) -> void:
	var violet := place == "violet"
	var ink := "403552"
	var trim := "5b448a" if violet else "964633"
	var roof := "8266c6" if violet else "da7940"
	var shine := "c9aafa" if violet else "ffc76a"
	rect(a+Vector2(0,49),112,11,"497861")
	rect(a+Vector2(1,19),110,40,ink)
	rect(a+Vector2(2,20),108,37,"ffe9c0")
	rect(a+Vector2(2,52),108,5,"d29575")
	rect(a+Vector2(2,32),108,4,"b57160")
	for x in [10,25,74,89]:
		var b := a+Vector2(x,37)
		rect(b,13,13,ink)
		rect(b+Vector2(1,1),11,11,"497aac")
		rect(b+Vector2(1,4),11,8,"77d5e2")
		rect(b+Vector2(1,6),11,1,"fcf7da")
		rect(b+Vector2(6,1),1,11,"fcf7da")
		rect(b+Vector2(-1,13),15,2,trim)
	for x in [3,40,67,103]:
		rect(a+Vector2(x,30),6,28,trim)
		rect(a+Vector2(x+1,31),3,25,roof)
		rect(a+Vector2(x-1,54),8,3,shine)
	if art.has("wk_door1"):
		blit("wk_door1",a+Vector2(48,39),Rect2(0,0,16,31),Vector2(16,20))
	else:
		rect(a+Vector2(48,39),16,20,ink)
		for x in [49,57]:
			rect(a+Vector2(x,41),6,16,"46719c")
			rect(a+Vector2(x,43),6,6,"8fe7e4")
	rect(a+Vector2(45,58),22,2,"ffefca")
	# Raised eaves on the violet roof, stone parapets above the rock gym.
	for i in 7:
		var inset := (28-5*i) if violet else (10-2*i)
		var p := a+Vector2(inset,i*4+3)
		var width := 112-2*inset
		rect(p,width,6,ink)
		rect(p+Vector2(1,0),width-2,4,trim)
		rect(p+Vector2(1,0),width-2,3,roof)
		rect(p+Vector2(2,0),width-4,1,shine)
		for j in range(7,width-3,8):
			rect(p+Vector2(j,1),1,2,trim)
	if violet:
		for i in 5:
			var p := a+Vector2(40-i*6,i*3-10)
			rect(p,32+i*12,5,ink)
			rect(p+Vector2(1,0),30+i*12,3,roof)
			rect(p+Vector2(2,0),28+i*12,1,shine)
		for x in [-2,105]:
			for i in 4:
				rect(a+Vector2(x+i*2,22+mini(i,3-i)*2),3,6,"ffd367")
	else:
		for x in [3,19,80,96]:
			var p := a+Vector2(x,-1)
			rect(p,13,17,ink)
			rect(p+Vector2(1,1),11,15,"938081")
			rect(p+Vector2(1,1),8,13,"d4b591")
			rect(p+Vector2(1,1),11,3,"ffdd9a")
			rect(p+Vector2(5,7),3,6,ink)
	var centre := a+Vector2(56,17)
	draw_circle(centre,13,Color(ink))
	draw_circle(centre,11,Color("ffda87"))
	draw_circle(centre,9,Color(trim))
	for i in 5:
		if violet:
			for side in [-1,1]:
				rect(centre+Vector2(side*(6-i)-1,i*2-5),4,3,"fef4d9")
		else:
			rect(centre+Vector2(-2-i,2*i-5),5+2*i,2,"fff4d7")
			rect(centre+Vector2(2,i*2-4),i+1,2,"dd965d")
	rect(a+Vector2(43,28),26,11,ink)
	rect(a+Vector2(44,29),24,9,"fff5cc")
	var glyphs := ["01110 10001 10001","10000 01010 11011","10111 00100 10101","10001 00100 10001","01110 00100 10001"]
	for y in glyphs.size():
		for x in glyphs[y].length():
			if glyphs[y][x] == "1":
				rect(a+Vector2(48+x,31+y),1,1,ink)

func researcher(p: Vector2, hair: String, coat: String) -> void:
	var a := p-Vector2(0,11)
	var ink := "393653"
	draw_ellipse_shadow(p+Vector2(8,11),8)
	rect(a+Vector2(2,12),12,9,ink)
	rect(a+Vector2(3,13),10,7,coat)
	rect(a+Vector2(6,13),4,8,"4c627c")
	rect(a+Vector2(7,14),2,3,"ef7054")
	for x in [1,11]:
		rect(a+Vector2(x,14),4,5,ink)
		rect(a+Vector2(x+1,14),2,4,coat)
		rect(a+Vector2(x+1,18),2,2,"fac384")
	for x in [3,9]:
		rect(a+Vector2(x,21),4,3,ink)
		rect(a+Vector2(x,21),3,1,"975c4a")
	rect(a+Vector2(2,1),12,12,ink)
	rect(a+Vector2(1,3),14,8,ink)
	rect(a+Vector2(3,5),10,7,"ffca88")
	rect(a+Vector2(2,7),12,3,"ffda9a")
	rect(a+Vector2(3,0),10,5,ink)
	rect(a+Vector2(2,2),12,4,hair)
	rect(a+Vector2(4,1),7,2,hair)
	rect(a+Vector2(5,5),2,2,hair)
	rect(a+Vector2(7,11),2,1,"b7664d")
	for x in [4,10]:
		rect(a+Vector2(x,7),2,3,ink)

func professor(p: Vector2) -> void:
	var hair: String = {"park":"6a4350","johto":"5c423c","kanto":"dad6ba"}[place]
	researcher(p,hair,"f8ffff")
	if place != "kanto":
		rect(p+Vector2(3,-4),10,1,"483552")
		for x in [3,9]:
			rect(p+Vector2(x,-4),4,4,"4d4652")
			rect(p+Vector2(x+1,-3),2,2,"aff3ef")
			rect(p+Vector2(x+2,-3),1,2,"333452")
	else:
		for x in [2,11]:
			rect(p+Vector2(x,-10),3,3,hair)
		for x in [4,9]:
			rect(p+Vector2(x,-5),3,1,"725653")
			rect(p+Vector2(x,-4),2,3,"323349")
		rect(p+Vector2(7,0),3,1,"9f5648")
	var q := p+Vector2(8,-17+roundf(sin(elapsed*3)))
	for i in 5:
		rect(q+Vector2(i-4,i),9-i*2,1,"643c44")
	for i in 3:
		rect(q+Vector2(i-2,i+1),5-i*2,1,"ffdb54")

func atlas(p: Vector2) -> void:
	var frame := "partner_charizard."+str(2+int(elapsed*3)%2)
	draw_ellipse_shadow(p+Vector2(8,11),12)
	if art.has(frame):
		stamp(frame,p-Vector2(8,16))
		return
	# Flight marker for installations without the matching local graphics.
	for side in [-1,1]:
		for i in 4:
			rect(p+Vector2(6+side*(6+i*2),-i*3),5,7,"684640")
			rect(p+Vector2(7+side*(6+i*2),1-i*3),3,5,"ffcd59")
	draw_circle(p+Vector2(8,1),9,Color("553748"))
	draw_circle(p+Vector2(8,1),8,Color("ee7049"))
	for i in 4:
		rect(p+Vector2(7-i,i-4),3+2*i,2,"fff3c1")
	rect(p+Vector2(7,0),3,7,"fff3c1")

func laboratory(a: Vector2) -> void:
	var coast := place == "kanto"
	var ink := "4a4054"
	var trim := "ac4c45" if coast else "335580"
	var tile_base := "e3714d" if coast else "4281ad"
	var shine := "ffb267" if coast else "6dc1d9"
	rect(a+Vector2(0,35),80,10,"497861")
	rect(a+Vector2(1,13),78,31,ink)
	rect(a+Vector2(2,14),76,28,"fff0cb")
	rect(a+Vector2(2,37),76,5,"c38f77")
	rect(a+Vector2(2,22),76,3,"e0ad7d")
	for x in [5,17,52,64]:
		var b := a+Vector2(x,26)
		rect(b,11,11,ink)
		rect(b+Vector2(1,1),9,9,"6ab7d3")
		rect(b+Vector2(1,1),9,3,"3b718e")
		rect(b+Vector2(1,5),9,1,"f5feda")
		rect(b+Vector2(5,1),1,9,"f5feda")
		rect(b+Vector2(-1,11),13,2,trim)
		rect(b+Vector2(1,12),10,1,shine)
	if art.has("wk_door1"):
		blit("wk_door1",a+Vector2(32,24),Rect2(0,0,16,31),Vector2(16,20))
	else:
		rect(a+Vector2(32,24),16,20,ink)
		rect(a+Vector2(34,27),12,17,"995a4b")
		rect(a+Vector2(35,28),10,6,"74cadd")
		rect(a+Vector2(42,36),2,2,"ffecae")
	rect(a+Vector2(30,43),20,2,"ebe5dd")
	for i in 6:
		var inset := 7-2*i
		var b := a+Vector2(inset,i*4-1)
		var length := 80-inset*2
		rect(b,length,5,ink)
		rect(b+Vector2(1,0),length-2,4,trim)
		rect(b+Vector2(1,0),length-2,3,tile_base)
		rect(b+Vector2(2,0),length-4,1,shine)
		for j in range(6,length-4,7):
			rect(b+Vector2(j,1),1,2,trim)
	rect(a+Vector2(6,-3),68,3,ink)
	rect(a+Vector2(7,-2),66,2,tile_base)
	if coast:
		# Glazed roof panels and a weather mast.
		for x in [8,54]:
			var b := a+Vector2(x,4)
			rect(b,18,11,ink)
			for i in 3:
				rect(b+Vector2(1+5*i,1),5,9,"316893")
				rect(b+Vector2(1+5*i,2),4,7,"76cddc")
				rect(b+Vector2(1+5*i,3+i),4,2,"e7fff2")
		rect(a+Vector2(62,-17),2,16,ink)
		for i in 3:
			rect(a+Vector2(59-i*2,-14+i*4),8+i*4,1,ink)
		rect(a+Vector2(61,-18),4,3,"ffb844" if int(elapsed*2)%2 else "e55541")
	else:
		# Twin vents and a rooftop wind turbine.
		for x in [6,11]:
			rect(a+Vector2(x,-9),5,13,ink)
			rect(a+Vector2(x+1,-8),3,11,"efe6ca")
			rect(a+Vector2(x,-8),4,2,"b7835c")
		var hub := a+Vector2(65,-6)
		rect(hub+Vector2(-2,0),5,17,ink)
		rect(hub+Vector2(-1,0),2,16,"fcecca")
		for i in 3:
			var axis := Vector2.UP.rotated(elapsed*1.4+TAU*i/3)
			draw_line(hub,hub+axis*14,Color(ink),4)
			draw_line(hub,hub+axis*13,Color("fff7d7"),2)
		draw_circle(hub,3,Color("f27f4e"))
	for i in 13:
		var b := a+Vector2(39-i,3+i)
		rect(b,3+i*2,2,ink)
		rect(b+Vector2(1,0),1+i*2,1,"fff7db")
	rect(a+Vector2(26,17),29,9,ink)
	rect(a+Vector2(27,18),27,6,"fff1cc")
	for i in 3:
		rect(a+Vector2(30+i*8,19),5,4,"48718a")
	var centre := a+Vector2(40,13)
	draw_circle(centre,7,Color(ink))
	draw_circle(centre,6,Color("fff7db"))
	rect(centre-Vector2(5,4),11,4,"dd5352")
	rect(centre-Vector2(6,0),13,1,ink)
	draw_circle(centre,3,Color(ink))
	draw_circle(centre,2,Color("fffdfa"))
