extends RefCounted
## Draw the academy's floating promenades in native field pixels. Every door
## and directional sign is placed from the same gate table as movement.
const Campus = preload("res://core/campus.gd")
const INK := "363451"
const MILK := "fff4cb"
const GOLD := "ffce68"
const TILE := Vector2(16,15)
const TITLE := {
	"garden":"GARDEN","park":"PARK","academy":"ACADEMY","medical":"CENTRE","battle":"STADIUM",
	"airport":"AIRPORT","male_dorms":"WEST DORM","female_dorms":"EAST DORM","research":"SCIENCE",
	"entertainment":"ARCADE","shopping":"MARKET","administration":"CIVIC","hall":"HALL"
}
# Three pixel capitals remain legible with nearest filtering at integer scale.
const TYPE := {
	"A":"25755","B":"65656","C":"34443","D":"65556","E":"74647","F":"74644",
	"G":"34553","H":"55755","I":"72227","J":"11152","K":"55655","L":"44447",
	"M":"57755","N":"57555","O":"25552","P":"65644","Q":"25573","R":"65655",
	"S":"34216","T":"72222","U":"55557","V":"55552","W":"55775","X":"55255",
	"Y":"55222","Z":"71247","0":"75557","1":"26227","2":"71247","3":"71317",
	"4":"55711","5":"74717","6":"34757","7":"71122","8":"75757","9":"75716",
	"-":"00700","&":"24253","+":"02720"
}
const HOUSE := {"victini":"dd5345","darkrai":"69538e","celebi":"309b70","hoopa":"ae4d97"}
const SHOPS := ["dc5553","2e9689","ca7340","9260aa","317dae","db6389"]
var g
var district := ""
var hue := ""
var gates := {}


func prepare(field, details: Dictionary) -> void:
	g = field
	district = details.get("district",field.place)
	hue = field.ROOFS.get(district,"4384ac")
	gates = field.exits

func box(pos: Vector2, w: int, h: int, tint: String) -> void:
	g.draw_rect(Rect2(pos.round(),Vector2(w,h)),Color(tint))

func disc(mid: Vector2, radius: int, tint: String) -> void:
	g.draw_circle(mid.round(),radius,Color(tint))

func plate(centre: Vector2, title: String, colour := INK) -> void:
	var a := centre-Vector2(title.length()*2+2,4)
	box(a,title.length()*4+3,9,INK)
	box(a+Vector2.ONE,title.length()*4+1,7,colour)
	for i in title.length():
		var rows: String = TYPE.get(title[i],"00000")
		for y in 5:
			var bits := rows.unicode_at(y)-48
			for x in 3:
				if bits & (4>>x):
					box(a+Vector2(2+i*4+x,y+2),1,1,MILK)

func skyline(o: Vector2, size: Vector2) -> void:
	g.sky(size)
	# Distant faculty towers and conservatories below the floating gardens.
	for layer in 2:
		var wall := "96cde1" if not layer else "659dc3"
		var cap := "79b5d6" if not layer else "517fa7"
		var step := 19+layer*8
		for i in range(-1,ceili(size.x/step)+1):
			var x := i*step+layer*8
			var y := o.y+35+posmod(i*87+layer*71,89)+layer*42
			var p := Vector2(x,y)
			box(p,step-2,ceili(size.y),wall)
			box(p,step-2,3,cap)
			box(p+Vector2(3,-4),step-9,4,cap)
			if i%3 == 0:
				for j in 6:
					box(p+Vector2(4+j,-5-j*2),step-11-j,2,cap)
			for k in range(7,ceili(size.y-y),11):
				for j in 3:
					box(p+Vector2(2+5*j,k),3,5,"c3e9ec" if layer == 0 else "90c2d3")
	for i in 6:
		var a := o+Vector2(6+i*16,174+i*6)
		box(a,260-32*i,7,"58617d")
		box(a+Vector2(3,0),254-32*i,4,"8487a0")
		for x in range(13,251-32*i,21):
			box(a+Vector2(x,0),4,4,"66919d")
	box(o,272,176,INK)
	box(o,272,173,"9c745c")
	box(o+Vector2(0,166),272,3,"ffd886")

func border(p: Vector2, gate: bool, side: bool) -> void:
	if gate:
		for i in 3:
			if side:
				box(p+Vector2(i*5,0),4,15,MILK)
			else:
				box(p+Vector2(0,i*5),16,4,MILK)
		return
	box(p,16,15,"456962")
	box(p,16,11,"438765")
	box(p,16,7,"72ad5a")
	box(p,16,2,"b6de70")
	for x in [1,8]:
		box(p+Vector2(x,3),4,2,"98cd64")
		box(p+Vector2(x+2,8),5,2,"5f9954")
		box(p+Vector2(x+1,11),2,2,"38755e")
	if district in ["research","administration","airport","battle"]:
		box(p,16,13,"5b6180")
		box(p,16,9,"9caec0")
		box(p,16,3,"e4e7c5")
		box(p+Vector2(0,3),1,6,"858da6")
		box(p+Vector2(3,5),10,3,hue)
		box(p+Vector2(4,5),7,1,MILK)

func street_ground(o: Vector2) -> void:
	var green := district in ["park","male_dorms","female_dorms","research"]
	var cool := district in ["medical","airport","administration","research"]
	var road := ["8f7281","af8790","c59b91"] if not cool else ["647591","8a99b0","9eadbf"]
	if district == "entertainment":
		road = ["5f4d81","796499","8972a2"]
	for y in 11:
		for x in 17:
			var p := o+Vector2(x,y)*TILE
			var portal := gates.has(Vector2i(x,y))
			if x in [0,16] or y in [0,10]:
				border(p,portal,x in [0,16])
			elif y <= 3:
				box(p,16,15,"50616d")
			elif y in [5,6,7]:
				box(p,16,15,road[0])
				for row in 3:
					var tone: String = road[1+(x+y+row)%2]
					box(p+Vector2(0,row*5),16,4,tone)
					box(p+Vector2(4+((row+y)%2)*8,row*5),1,4,road[0])
				if y != 6:
					var edge := p+Vector2(0,13 if y == 7 else 0)
					box(edge,16,2,MILK)
					box(edge+Vector2(0,1),16,1,GOLD)
				elif x%2:
					box(p+Vector2(3,6),10,2,MILK)
			elif green and y > 7 and x not in [7,8,9]:
				g.paving(p,x,y)
			else:
				box(p,16,15,"b6a188" if not cool else "92adbf")
				box(p,15,14,"f5d5a2" if not cool else "c7e1dc")
				box(p,15,1,"fff2c7")
				box(p+Vector2(0,1),1,13,"fff2c7")
				if y == 4 and portal:
					box(p+Vector2(0,0),16,11,INK)
					box(p+Vector2(1,0),14,11,hue)
					box(p+Vector2(1,9),14,1,GOLD)
	if gates.has(Vector2i(8,10)):
		for i in 5:
			box(o+Vector2(126,79+i*7),20,3,MILK)

func window(p: Vector2, glow: bool, shutter: String) -> void:
	box(p,10,12,INK)
	box(p+Vector2.ONE,8,10,"df824e" if glow else "4d91b3")
	box(p+Vector2(1,4),8,7,"f7c95f" if glow else "7ad3d6")
	for i in 4:
		box(p+Vector2(2+i,6-i),2,2,MILK if glow else "bef9ea")
	box(p+Vector2(5,1),1,10,MILK)
	box(p+Vector2(1,5),8,1,MILK)
	box(p+Vector2(-1,12),12,2,shutter)
	box(p+Vector2(0,12),10,1,"fff1b6")

func entrance(p: Vector2, glass: bool) -> void:
	box(p,16,20,INK)
	for x in [1,8]:
		var a := p+Vector2(x,1)
		box(a,7,18,"326086" if glass else "8c4d42")
		box(a+Vector2(1,2),6,12 if glass else 6,"74d3df" if glass else "e9b161")
		box(a+Vector2(1,2),6,2,MILK)
		box(a+Vector2(1,4),2,2,"d2fff1")
		box(a+Vector2(5 if x == 1 else 1,11),1,4,GOLD)
		box(a+Vector2(1,16),5,1,"b3ebed" if glass else "db8151")
	box(p+Vector2(8,1),1,18,INK)
	box(p+Vector2(-2,18),20,2,INK)
	box(p+Vector2(-1,18),18,1,MILK)

func canopy(a: Vector2, paint: String, cafe: bool) -> void:
	box(a+Vector2(1,3),46,17,INK)
	for i in 9:
		var stripe := MILK if i%2 else paint
		var p := a+Vector2(1+i*5,1)
		box(p,5,14,stripe)
		box(p+Vector2(0,2),5,2,Color(stripe).lightened(0.3).to_html(false))
		box(p+Vector2(0,9),5,1,Color(stripe).darkened(0.22).to_html(false))
		box(p+Vector2(0,14),5,2,INK)
		box(p+Vector2(1,15),3,2,INK)
		box(p+Vector2(1,13),3,3,stripe)
	if cafe:
		for x in [3,35]:
			box(a+Vector2(x,33),10,6,"986044")
			box(a+Vector2(x-1,32),12,2,"50975e")
			box(a+Vector2(x+1,31),3,2,GOLD)
			box(a+Vector2(x+6,31),3,2,"fa8276")

func gable(a: Vector2, paint: String, tower: bool) -> void:
	var light := Color(paint).lightened(0.32).to_html(false)
	var shade := Color(paint).darkened(0.23).to_html(false)
	for i in 5:
		var inset := 8-2*i
		var p := a+Vector2(inset,3*i)
		box(p,48-2*inset,5,INK)
		box(p+Vector2(1,0),46-2*inset,3,paint)
		box(p+Vector2(1,0),46-2*inset,1,light)
		for x in range(5,46-inset*2,6):
			box(p+Vector2(x,1),1,2,shade)
	for x in [7,32]:
		var p := a+Vector2(x,-2 if tower else 3)
		box(p,9,11,INK)
		box(p+Vector2.ONE,7,10,MILK)
		box(p+Vector2(3,3),3,7,"427397")
		box(p+Vector2(3,6),3,3,"72dbda")
		for i in 6:
			box(p+Vector2(i-1,-i),11-i*2,1,INK)
			if i < 5:
				box(p+Vector2(i,-i),9-i*2,1,paint)
		if tower:
			box(p+Vector2(4,-10),1,5,INK)
			box(p+Vector2(5,-10),6,3,paint)
			box(p+Vector2(5,-10),4,1,GOLD)

func crest(mid: Vector2, kind: String, paint: String) -> void:
	if kind == "lab":
		disc(mid,11,INK)
		disc(mid,10,"507ebb")
		disc(mid-Vector2(2,2),7,"76ccda")
		g.draw_line(mid,mid+Vector2(10,-9),Color(INK),5)
		g.draw_line(mid,mid+Vector2(10,-9),Color("c4ebea"),2)
	elif kind == "clinic":
		disc(mid,9,INK)
		disc(mid,8,MILK)
		box(mid-Vector2(2,6),4,12,paint)
		box(mid-Vector2(6,2),12,4,paint)
	elif kind in ["battle","leisure"]:
		disc(mid,10,INK)
		disc(mid,9,GOLD)
		disc(mid,7,paint)
		for i in 5:
			box(mid+Vector2(-5+i,-4+i*2),3,2,MILK)
			box(mid+Vector2(3-i,-4+i*2),3,2,MILK)
	elif kind == "terminal":
		for i in 4:
			box(mid+Vector2(-11+i*2,-5+i*3),22-i*4,2,MILK)
	else:
		disc(mid,7,INK)
		disc(mid,6,GOLD)
		disc(mid,5,MILK)
		box(mid-Vector2(0,4),1,5,INK)
		box(mid,3,1,INK)

func venue(p: Vector2, id: String) -> void:
	var entry := Campus.info(id)
	var kind: String = entry.kind
	var shop := kind in ["shop","cafe"]
	var modern := kind in ["lab","clinic","office","battle","terminal","leisure"]
	var tower := kind in ["hall","clubhouse","classroom","library"]
	var variation := posmod(hash(entry.name),SHOPS.size())
	var paint: String = HOUSE.get(entry.get("house",""),hue)
	if shop:
		paint = SHOPS[variation]
	elif kind == "clinic":
		paint = "e54c59"
	elif kind in ["battle","leisure","lab"] and not entry.house:
		paint = ["d67543","925baf","447eab"][["battle","leisure","lab"].find(kind)]
	var roof := p-Vector2(16,40 if shop else (48 if modern else 52))
	var wall := p-Vector2(16,29)
	box(wall+Vector2(0,24),48,5,"656168")
	box(roof+Vector2(1,2),46,roundi(p.y-roof.y-3),INK)
	box(roof+Vector2(2,3),44,roundi(p.y-roof.y-5),"c5e1de" if modern else "ffe7b8")
	box(wall+Vector2(2,23),44,4,"87acb9" if modern else "d49370")
	box(wall+Vector2(2,3),44,4,"8fb7cb" if modern else "efb77c")
	for x in [4,34]:
		window(wall+Vector2(x,10),kind == "cafe" or (variation%2 == 1 and not modern),paint)
		box(wall+Vector2(x+4,25),3,1,"b9ded9" if modern else "f6bf96")
	entrance(p-Vector2(0,20),shop or modern)
	if shop:
		# A second storey with an awning over the display windows.
		var upper := roof-Vector2(0,13+(variation%2)*4)
		box(upper+Vector2(3,0),42,17,INK)
		box(upper+Vector2(4,1),40,15,paint)
		for x in [7,19,31]:
			window(upper+Vector2(x,2),kind == "cafe",INK)
		box(upper+Vector2(1,-1),46,3,INK)
		box(upper+Vector2(2,0),44,1,GOLD)
		canopy(roof,paint,kind == "cafe")
	elif modern:
		box(roof,48,17,INK)
		box(roof+Vector2.ONE,46,15,paint)
		for i in 7:
			var pane := roof+Vector2(3+6*i,3)
			box(pane,5,10,"365782")
			box(pane+Vector2(0,2),5,6,"75c8dd")
			box(pane+Vector2(0,3+i%3),5,1,"c0ffff")
		box(roof+Vector2(0,13),48,2,MILK)
		crest(roof+Vector2(24,6),kind,paint)
		if kind == "leisure":
			for i in 9:
				box(roof+Vector2(3+i*5,15),2,2,"fff9a2" if (i+int(g.elapsed*5))%2 else "ff5781")
	else:
		gable(roof,paint,tower)
		box(roof+Vector2(1,17),46,5,paint)
		box(roof+Vector2(2,17),44,1,GOLD)
		if tower:
			crest(roof+Vector2(24,6),kind,paint)
	plate(p-Vector2(-8,25),caption(id,entry),"303956" if modern else "623643")

func bench(p: Vector2) -> void:
	g.draw_ellipse_shadow(p+Vector2(8,11),10)
	for x in [1,12]:
		box(p+Vector2(x,1),3,12,INK)
	for y in [0,4,8]:
		box(p+Vector2(-1,y),18,4,INK)
		box(p+Vector2(0,y+1),16,2,"c87552")
		box(p+Vector2(0,y+1),16,1,"ffc580")
	var post := p+Vector2(13,-19)
	box(post,2,21,INK)
	box(post+Vector2(-3,1),8,9,INK)
	box(post+Vector2(-2,2),6,6,GOLD)
	box(post+Vector2(-1,2),3,5,MILK)
	for i in 3:
		box(post+Vector2(-4+i,-i),10-i*2,1,INK)

func street_row(o: Vector2, row: int) -> void:
	if row == 3:
		for tile in gates:
			if gates[tile].port == "door":
				venue(o+Vector2(tile)*TILE,gates[tile].name)
	if row == 8:
		for x in [1,6,15]:
			g.woodland(o+Vector2(x,row)*TILE)
		for x in [4,12]:
			bench(o+Vector2(x,row)*TILE)

func signs(o: Vector2) -> void:
	for tile in gates:
		var target: String = gates[tile].name
		var label: String = SIGNS.get(target,TITLE.get(target,""))
		var p := o+Vector2(tile)*TILE
		match gates[tile].port:
			"east": plate(p+Vector2(6-label.length()*2,-6),label)
			"west": plate(p+Vector2(10+label.length()*2,-6),label)
			"south": plate(p+Vector2(21+label.length()*2,7),label)
			"north","annex":
				var side := -1 if tile.x < 5 or (tile.x == 5 and district != "park") else 1
				plate(p+Vector2(8+side*(11+label.length()*2),7),label)
			"door":
				if district in ["male_dorms","female_dorms","academy"] and tile.x == 12:
					plate(p+Vector2(8,-24),label)

func district_detail(o: Vector2) -> void:
	for tile in gates:
		if tile.y != 0:
			continue
		var x: int = tile.x
		for y in range(1,6):
			var p := o+Vector2(x,y)*TILE
			if x != 8:
				if district != "airport" or y == 1:
					g.paving(p,8,y)
			if district in ["academy","park"] and x == 8 and y in [1,2]:
				for i in 3:
					var a := p+Vector2(-10,i*5)
					box(a,36,5,"99604b")
					box(a,36,3,"eec896")
					box(a,36,1,MILK)
	for i in 2:
		var a := o+Vector2(20+i*216,124)
		if district in ["academy","male_dorms","female_dorms","medical"]:
			for k in 3:
				var pos := a+Vector2(k*5,0)
				box(pos,5,6,"347960")
				box(pos+Vector2(1,-2),4,4,GOLD if k == 1 else MILK)
				box(pos+Vector2(2,-1),2,2,"ed7453")

const SIGNS := {
	"male_room":"ROOM","female_room":"ROOM",
	"scholars_walk":"SCHOLARS","spire_walk":"SPIRE","clubs_walk":"CLUBS",
	"lotus_walk":"LOTUS","orchard_walk":"ORCHARD","west_halls":"HALLS","west_annex":"ANNEX",
	"east_halls":"HALLS","east_annex":"ANNEX","stadium_walk":"RINGS","arena_walk":"ARENAS",
	"centre_walk":"RECOVERY","care_walk":"CARE","market_walk":"SHOPS","fashion_walk":"FASHION",
	"craft_walk":"CRAFTS","training_walk":"TRAINING","book_walk":"BOOKS","food_walk":"FOOD",
	"neon_walk":"NEON","festival_walk":"FESTIVAL","arts_walk":"ARTS","astral_walk":"ASTRAL",
	"museum_walk":"MUSEUM","civic_walk":"CIVIC","staff_walk":"STAFF","terminal_walk":"FLIGHTS","dock_walk":"DOCKS",
	"library":"LIBRARY","lecture":"LECTURES","registrar":"ENROL","science":"HABITAT",
	"archives":"ARCHIVES","exam":"EXAMS","cup_gallery":"HOUSE CUP","dining":"DINING","council":"COUNCIL",
	"common_library":"DEBATE","lotus_cafe":"LOTUS TEA","wildlife":"LAKE HIDE","gazebo":"BANDSTAND",
	"treehouse":"CANOPY","picnic":"PICNIC","glasshouse":"PALMS","icecream":"ICE CREAM",
	"amphitheatre":"THEATRE","bouquet":"PETAL POST","gardener":"RANGERS",
	"tactics":"TACTICS","battle_club":"BATTLE","stadium":"MAIN RING","simulator":"RENTALS","tutor":"MOVE TUTOR",
	"rescue":"RESCUE","storage":"PC","centre":"CENTRE","nursery":"NURSERY","shelter":"SHELTER",
	"rehab":"REHAB","hospital":"HOSPITAL","spa":"SPRING SPA","medical_lab":"CLINIC LAB",
	"department":"NORTHSTAR","ball_shop":"POKE BALLS","outfitter":"OUTFITS","uniforms":"UNIFORMS",
	"ribbons":"RIBBONS","salon":"SALON","caps":"HATS","imports":"IMPORTS","vintage":"VINTAGE",
	"furnishings":"FURNITURE","frames":"FRAMES","pottery":"POTTERY","papercraft":"ORIGAMI","lamps":"LANTERNS",
	"equipment":"SUPPLIES","apricorns":"APRICORNS","evolution":"EVOLUTION","training_shop":"SPORTS",
	"tm_shop":"TMS","bookshop":"BOOKS","gear_shop":"POKEGEAR","camera":"CAMERAS","maps":"MAPS","pens":"QUILL",
	"berry_shop":"BERRIES","noodles":"NOODLES","bakery":"BAKERY","sushi":"BENTO","patisserie":"CAKES",
	"arcade":"ARCADE","cinema":"CINEMA","karaoke":"KARAOKE","bowling":"BOWLING","corner":"TOKENS",
	"milk_bar":"MILK BAR","dance":"DANCE","costumes":"COSTUMES","music_shop":"VINYL",
	"radio":"RADIO","news":"NEWS","contest":"CONTEST","concert":"CONCERT","art_studio":"STUDIO",
	"weather":"WEATHER","planets":"PLANETS","observatory":"ZENITH","workshop":"WORKSHOP","reserve":"RESERVE",
	"museum":"MUSEUM","fossils":"FOSSILS","botany":"BOTANY","breeding":"BREEDING","genetics":"GENETICS",
	"security":"WATCH","discipline":"HEARINGS","registry":"REGISTRY","bank":"BANK","post":"POST",
	"staff":"FACULTY","guidance":"CAREERS","transit":"TRANSPORT","record_office":"RECORDS","alumni":"ALUMNI",
	"arrivals":"ARRIVALS","customs":"CUSTOMS","departures":"DEPARTURES","baggage":"BAGGAGE",
	"hangar":"HANGAR","cargo":"CARGO","tower":"TOWER","airship":"AIRSHIP","roost":"FLIGHT"
}

func caption(id: String, details: Dictionary) -> String:
	if id.begins_with("tram_"):
		return "TRAM"
	if details.get("house","") != "":
		return details.house.to_upper()
	for suffix in ["bath","kitchen","laundry","partners","study"]:
		if id.ends_with("_"+suffix):
			return suffix.to_upper()
	return SIGNS.get(id,details.name.to_upper().left(10))
