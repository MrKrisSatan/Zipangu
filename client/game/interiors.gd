extends RefCounted
## Native-pixel campus interiors. The painter lasts one draw call.
const Plan = preload("res://core/interior_plan.gd")
const INK := "4b364a"
const WOOD := "965543"
const HONEY := "e6995f"
const MILK := "fff5d7"
const GOLD := "ffda77"
const THEMES := {
	"ocean":["274975","3f82b7","73c7d9"], "sunset":["873d51","d65a60","ff9a73"],
	"forest":["245962","388678","82c985"], "star":["493865","7652a4","b793d9"],
	"berry":["772f50","b44277","f08aa2"], "copper":["7a3942","bd6842","f9ab51"]}
const HOUSES := {"victini":"sunset","celebi":"forest","hoopa":"berry","darkrai":"star"}
const STYLES := {"clinic":"sunset","battle":"copper","cafe":"copper","library":"forest",
	"leisure":"star","classroom":"forest","lab":"ocean","terminal":"ocean"}
var field
var origin: Vector2
var anchor: Vector2
var kind: String
var theme: String
var deep: String
var base: String
var light: String
var venue: Dictionary

static func draw(view, start: Vector2) -> void:
	var painter = new()
	painter.paint(view,start)

func paint(view, start: Vector2) -> void:
	field = view
	origin = start
	anchor = origin
	venue = Plan.Campus.info(field.place)
	kind = venue.kind
	theme = HOUSES.get(venue.house,STYLES.get(kind,"berry" if venue.gender == "Female" else "copper"))
	if kind in ["shop","lab","office","cafe","leisure"] or (kind == "battle" and venue.house == ""):
		var colours := THEMES.keys()
		theme = colours[posmod(field.place.hash(),colours.size())]
	if kind == "bedroom":
		var decor: String = field.model.get("campus",{}).get("decor","")
		if THEMES.has(decor):
			theme = decor
	deep = THEMES[theme][0]
	base = THEMES[theme][1]
	light = THEMES[theme][2]
	var size: Vector2 = field.get_viewport_rect().size
	field.rect(Vector2.ZERO,ceili(size.x),ceili(size.y),"231e34")
	shell()
	var layout := Plan.layout(field.place)
	var player: Vector2 = (field.from.lerp(field.world,field.progress)*field.CELL).round()
	var partner: Vector2 = (field.trailing.lerp(field.follower,field.progress)*field.CELL).round()
	for row in range(2,11):
		for item in layout:
			if item[1]+item[3]-1 == row:
				anchor = origin+Vector2(item[0],item[1])*field.CELL
				furniture(item[4],item[2]*16)
		if row == roundi(partner.y/15) and not field.art.is_empty():
			field.partner_sprite(origin+partner)
		if row == roundi(player.y/15):
			if field.art.is_empty():
				field.fallback_player(origin+player)
			else:
				field.actor(origin+player,field.bank,field.face,true)

func r(x: int,y: int,w: int,h: int,colour: String) -> void:
	field.rect(anchor+Vector2(x,y),w,h,colour)

func frame(x: int,y: int,w: int,h: int,fill: String,edge := INK) -> void:
	r(x,y,w,h,edge)
	r(x+1,y+1,w-2,h-2,fill)

func gem(x: int,y: int,colour: String) -> void:
	r(x-2,y,5,1,colour)
	r(x-1,y-1,3,3,colour)
	r(x,y-3,1,7,colour)

func shell() -> void:
	var tiled := kind in ["lab","clinic","shop","leisure","terminal","battle"]
	if kind == "dorm":
		tiled = field.place.ends_with("_bath") or field.place.ends_with("_laundry")
	frame(8,-9,256,178,"754754","171629")
	r(12,-6,248,162,"b87754")
	r(16,1,240,29,"ffdeac" if not tiled else "d6edf0")
	r(16,24,240,6,deep)
	r(16,24,240,2,base)
	r(16,-4,240,4,HONEY if not tiled else light)
	for x in [9,256]:
		r(x,-6,7,165,deep)
		r(x,-6,2,165,light)
		r(x+2,-6,3,165,base)
	r(16,30,240,120,"c38c60" if not tiled else "87a5ba")
	for row in (8 if tiled else 16):
		var height := 15 if tiled else 8
		var y := 30+height*row
		for col in (15 if tiled else 9):
			var hash_id := (col*19+row*7+col*row)%11
			if tiled:
				r(16+16*col,y,15,14,"cee1de" if (row+col)%2 else "e5eeea")
				r(17+16*col,y,13,1,"f7fbf0")
			else:
				var x := 16+col*32-(16 if row%2 else 0)
				var width := mini(x+31,256)-maxi(16,x)
				x = maxi(16,x)
				if width > 0:
					r(x,y,width,7,["e8ae78","f3bd81","f8c789","eeb579"][hash_id%4])
					r(x,y,width,1,"ffdb98")
					r(x+2+hash_id,y+4,mini(width-2-hash_id,6),1,"dda46b")
	for x in [21,104,169,232]:
		r(x,0,2,24,"ca8162" if not tiled else "a4bdce")
	if kind == "bedroom":
		window(44)
		window(136)
		poster(88)
		var id: String = field.model.get("campus",{}).get("poster","")
		if id=="":
			poster(172)
		else:
			var print_data: Array = field.State.Life.PRINTS[id]
			frame(164,2,17,20,"313553",HONEY)
			for y in 7:
				for x in 7:
					if print_data[2][y] & (64>>x):
						r(165+x*2,5+y*2,2,2,print_data[1])
		rug(80,69,112,61)
		# Clock and bedside lamp on the back wall.
		frame(63,2,14,14,WOOD)
		r(65,4,10,10,MILK)
		r(70,5,1,5,INK)
		r(67,9,4,1,INK)
		r(67,16,6,5,HONEY)
		r(69,17,2,3,GOLD)
		# Warm trapezoid of daylight falling from the centre window.
		for i in 32:
			r(119-i,30+i*2,34,2,"fff9bd32")
			r(125-i,30+i*2,10,2,"ffffd736")
		for i in 8:
			var y := (i*19+int(field.elapsed*4))%58
			r(123-(y>>1)+(i*5)%24,31+y,1,1,"fff8d9cb")
	elif kind == "battle":
		battle_floor()
	elif kind == "classroom":
		frame(90,0,92,26,"356053",WOOD)
		for i in 3:
			r(96,5+5*i,18+6*i,1,"dff0b4")
			r(130,5+5*i,9+6*i,1,"dff0b4")
		gem(165,11,GOLD)
		r(87,24,98,2,HONEY)
	elif kind == "clinic":
		frame(109,-3,54,24,base,deep)
		r(133,1,6,16,MILK)
		r(128,6,16,6,MILK)
		rug(104,78,64,51)
	else:
		window(83)
		window(188)
		frame(116,-3,40,22,base,deep)
		gem(136,7,GOLD)
		for x in [122,149]:
			r(x,6,4,2,light)
		if kind in ["hall","clubhouse"]:
			for x in [52,214]:
				frame(x,-1,13,17,base,deep)
				r(x-1,-2,15,2,GOLD)
				gem(x+6,7,GOLD)
		if kind in ["hall","clubhouse","dorm","office"]:
			rug(102,60,68,72)
		elif kind in ["terminal","shop"]:
			for i in 3:
				r(127+i*2,84-i*2,2,3,base)
				r(143-i*2,84-i*2,2,3,base)
	for x in [10,144]:
		frame(x,150,118,16,deep)
		r(x+2,151,114,3,light)
		r(x+2,154,114,4,base)
		for xx in range(x+10,x+116,16):
			r(xx,158,2,6,base)
	r(128,150,16,20,INK)
	for i in 4:
		r(128,150+i*4,16,3,HONEY)
	r(118,138,36,12,deep)
	r(120,139,32,10,base)
	r(121,140,30,1,GOLD)
	field.marker(origin+Vector2(128,150),"south")

func window(x: int) -> void:
	frame(x-18,-3,36,28,"8c594f")
	r(x-15,0,30,21,"79ccec")
	r(x-15,11,30,10,"b9eafb")
	for i in 3:
		r(x-12+7*i,9-i*2,8,3,MILK)
	r(x-1,0,2,21,MILK)
	r(x-15,13,30,1,MILK)
	for side in [0,1]:
		var a: int = x-20+side*33
		r(a,-1,8,25,deep)
		r(a+1,-1,6,23,base)
		r(a+2,-1,2,23,light)
		r(a,12,8,3,GOLD)
	r(x-21,-3,43,2,WOOD)
	r(x-19,23,38,3,HONEY)

func poster(x: int) -> void:
	frame(x-8,2,17,20,base)
	r(x-7,3,15,2,MILK)
	gem(x,11,GOLD)
	r(x-4,18,9,1,light)

func rug(x: int,y: int,w: int,h: int) -> void:
	for dx in [x-2,x+w]:
		for dy in range(y+1,y+h,3):
			r(dx,dy,2,2,MILK)
	frame(x,y,w,h,base,deep)
	frame(x+3,y+3,w-6,h-6,base,light)
	frame(x+5,y+5,w-10,h-10,base,deep)
	for dx in [x+11,x+w-12]:
		for dy in [y+11,y+h-12]:
			gem(dx,dy,GOLD)
	for dx in range(x+17,x+w-9,15):
		r(dx,y+9,3,1,light)
		r(dx,y+h-10,3,1,light)
	for i in 19:
		var span := 18-absi(9-i)*2
		r(136-span,y+(h>>1)-9+i,1+span*2,1,light)
	gem(136,y+(h>>1),MILK)

func battle_floor() -> void:
	frame(65,36,142,104,deep)
	frame(68,39,136,98,base,MILK)
	r(69,87,134,2,MILK)
	for i in 29:
		var d := roundi(sqrt(196-(i-14)*(i-14)))
		r(136-d,74+i,d*2+1,1,MILK)
		if d>3:
			r(138-d,74+i,d*2-3,1,deep)
	gem(136,88,GOLD)
	for x in [79,184]:
		for y in [50,112]:
			frame(x,y,10,12,base,MILK)
	for x in [68,154]:
		frame(x,1,50,20,deep)
		for j in 5:
			r(x+5+j*8,6,6,9,GOLD if j<3 else light)


func furniture(piece: String,w: int) -> void:
	var end := 44 if piece == "bed" else 14
	r(1,end-3,w,5,"683b4852")
	match piece:
		"staff","friend":
			var nurse := piece == "staff" and kind == "clinic"
			var hair := "cc5162" if nurse else ("704259" if piece == "staff" else "a95d38")
			field.researcher(anchor,hair,"fdf8e2" if nurse or kind == "lab" else base)
			if nurse:
				frame(2,-13,12,6,MILK)
				r(7,-12,2,4,"d73a51")
				r(6,-11,4,2,"d73a51")
			if piece == "friend" and venue.gender == "Female":
				r(1,-8,3,10,hair)
				r(12,-8,3,10,hair)
				r(10,-11,5,3,GOLD)
		"pool":
			frame(1,-3,46,47,HONEY)
			frame(4,0,40,39,"4eb3c8",WOOD)
			r(6,2,36,3,"2488a4")
			for i in 7:
				r(7+posmod(i*11+int(field.elapsed*3),27),7+i*4,7,1,"acfbef")
			for x in [10,24,32]:
				r(x,-7,2,9,"fffff58c")
				r(x+1,-10,2,4,"fffff569")
		"washer":
			frame(1,-11,30,26,"aec0c7")
			r(3,-9,26,5,"faf9e5")
			r(6,-8,5,3,base)
			r(22,-8,4,3,"52cba2")
			frame(7,-3,18,16,deep)
			r(10,-1,12,11,base)
			r(11,3,10,5,light)
			r(12,2,4,3,MILK)
		"bed":
			frame(1,-8,30,52,WOOD)
			frame(0,-10,32,6,HONEY)
			frame(3,-4,26,43,"f0d8b7")
			frame(6,-3,20,12,MILK,"bc9082")
			r(8,-2,14,2,"ffffff")
			r(8,6,16,1,"f8dbad")
			r(19,8,4,1,"f2c987")
			frame(2,10,28,26,base,deep)
			r(3,11,26,5,light)
			r(4,12,24,1,MILK)
			for x in [5,26]:
				r(x,17,1,18,light)
			r(4,32,23,2,deep)
			r(6,31,20,1,light)
			for x in [8,23]:
				r(x,19,1,1,MILK)
				r(x,28,1,1,MILK)
			gem(16,25,GOLD)
			frame(0,35,32,7,HONEY)
			r(2,36,28,1,"ffe49e")
		"wardrobe":
			frame(1,-19,30,34,WOOD)
			frame(0,-21,32,6,HONEY)
			r(2,-20,28,1,GOLD)
			for x in [3,16]:
				frame(x,-14,13,22,HONEY,INK)
				frame(x+2,-11,9,15,"bd6950",WOOD)
				r(x+2,10,11,2,HONEY)
			for x in [12,18]:
				r(x,-3,2,4,GOLD)
		"desk","table":
			frame(1,1,w-2,13,WOOD)
			frame(0,-3,w,13,HONEY)
			r(2,-2,w-4,2,"ffd891")
			if piece == "desk":
				frame(12,-4,17,11,"f6ebc6",WOOD)
				r(20,-3,1,9,"d8b893")
				for i in 3:
					r(15,-1+i*2,4,1,"a89090")
					r(22,-1+i*2,4,1,"a89090")
				for i in 3:
					r(33,i*2,11,2,[light,deep,"b6444a"][i])
				r(6,-9,2,12,INK)
				r(3,-2,8,3,INK)
				frame(2,-10,10,7,GOLD)
				r(4,-8,4,3,MILK)
			else:
				frame(3,-2,9,7,MILK)
				r(5,-1,5,2,WOOD)
				r(16,0,10,5,MILK)
				r(18,-1,6,4,"d94b48")
		"chair":
			frame(2,0,12,14,WOOD)
			frame(1,1,14,10,light)
			frame(1,-5,14,7,HONEY)
		"sofa":
			frame(1,-6,w-2,20,deep)
			for x in [3,17,31]:
				frame(x,-5,14,10,base,deep)
				r(x+1,-4,12,2,light)
				r(x+1,5,12,5,light)
			for x in [0,42]:
				frame(x,0,6,12,base)
				r(x+1,1,4,2,light)
			frame(7,-2,8,8,GOLD,WOOD)
		"plant":
			frame(2,3,12,11,"bc6352")
			frame(1,1,14,5,HONEY)
			r(7,-8,2,10,"356759")
			for i in 5:
				var x := [0,8,1,9,4][i] as int
				var y := -5-(i>>1)*4
				r(x,y,7,5,"225753")
				r(x,y-2,6,5,"47955d")
				r(x+1,y-2,4,2,"a2d568")
			gem(8,-8,GOLD)
		"books","goods":
			if field.place in ["outfitter","uniforms","caps","vintage","costumes","salon","ribbons"]:
				clothing()
			else:
				shelves(w,piece == "books" or field.place in ["bookshop","maps","pens"])
		"pc","score":
			frame(1,-11,w-2,25,deep)
			frame(0,-13,w,16,"3c879c")
			r(2,-11,w-4,3,"8bf9dc")
			r(4,-6,w-10,1,MILK)
			frame(0,3,w,6,light)
			r(w-6,5,3,2,GOLD)
		"post":
			frame(2,-10,12,24,deep)
			for i in 3:
				frame(0,-8+i*7,16,5,light)
		"trunk":
			frame(1,-3,w-2,17,deep)
			frame(0,-4,w,8,light)
			for x in [5,w-8]:
				r(x,-3,3,16,HONEY)
			frame(13,1,6,6,GOLD)
		"counter":
			frame(1,1,w-2,13,deep)
			r(3,6,w-6,4,base)
			frame(0,-3,w,11,light)
			r(1,-2,w-2,2,MILK)
			for x in [5,59]:
				frame(x,-9,16,12,deep)
				r(x+2,-7,12,6,"7bdad3")
				r(x+2,-7,8,2,"d3fcee")
			if kind == "clinic":
				r(38,-2,4,9,MILK)
				r(35,1,10,3,MILK)
			else:
				gem(40,2,GOLD)

func shelves(w: int,books: bool) -> void:
	var stock := ["609c79","ee8255","7c67aa","ffd785","499db9","c44457"]
	frame(1,-12,w-2,27,WOOD)
	frame(0,-14,w,5,HONEY)
	for y in [-9,2]:
		r(2,y,w-4,9,INK)
		if books:
			for x in range(3,w-4,4):
				var h := 6+posmod(x+y,4)
				r(x,y+9-h,3,h,stock[posmod((x>>2)+y,6)])
				r(x,y+10-h,2,1,MILK)
		else:
			for x in range(4,w-6,9):
				var colour: String = stock[posmod((x>>1)+y+field.place.length(),6)]
				r(x,y+3,6,6,colour)
				r(x+1,y+1,4,2,MILK)
				r(x+1,y+5,3,2,GOLD)
		r(2,y+9,w-4,2,HONEY)

func clothing() -> void:
	frame(1,-13,46,27,"794456")
	r(2,-12,44,3,HONEY)
	for i in 3:
		var x := i*14+4
		r(x+5,-9,2,4,GOLD)
		r(x,-5,12,9,INK)
		r(x+2,-5,8,16,INK)
		var fabric: String = [light,"59b296","ffc263"][i]
		r(x+1,-4,10,7,fabric)
		r(x+3,-4,6,13,fabric)
		r(x+4,-4,4,2,MILK)
		r(x+5,-2,2,6,deep)
	r(1,11,46,2,HONEY)
