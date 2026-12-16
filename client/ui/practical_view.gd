extends RefCounted
## Responsive single surface, or a field paired with a separate move panel.
const CampusView = preload("res://ui/campus_view.gd")
const Rules = preload("res://core/practical.gd")
const BLUE := Color("203553")
const CREAM := Color("fff5d9")
const COLOUR := {"eevee":"d79360","pikachu":"ffc95a","riolu":"5ba6e7","cleffa":"dc90f6",
	"bulbasaur":"77c794","charmander":"ff995f","squirtle":"83cde8",
	"chikorita":"99cd6f","cyndaquil":"efaa55","totodile":"58acca",
	"rattata":"bb87c9","pidgey":"e6b371","sentret":"d7b788","hoothoot":"be885d",
	"geodude":"cbb897","onix":"a3a4b4","pidgeotto":"fcb05c","bellsprout":"e0dc6f","zubat":"8eb6e8"}

static func draw(p) -> void:
	var s: Dictionary = p.view.practice
	var joined: bool = p.single and not p.gear
	var across: bool = joined and p.size.x > p.size.y*1.25
	var board := Vector2(800,320) if across else Vector2(480,640 if joined else 320)
	if p.gear:
		board = Vector2(320,320)
	p.scale_ui = minf(p.size.x/board.x,p.size.y/board.y)
	p.offset = ((p.size-board*p.scale_ui)*0.5).round()
	p.canvas = board
	p.draw_rect(Rect2(Vector2.ZERO,p.size),p.INK)
	p.draw_set_transform(p.offset,0,Vector2.ONE*p.scale_ui)
	if not p.gear:
		stage(p,s)
	if p.gear or joined:
		choices(p,s,480 if across else (80 if joined else 0),320 if joined and not across else 0)
	if p.notice != "":
		p.box(Rect2(6,32,board.x-12,44),p.INK)
		p.label(Vector2(14,59),p.notice,14,p.GOLD,board.x-28)

static func scenery(p) -> void:
	for i in 10:
		p.draw_rect(Rect2(0,i*13,480,13),Color("6ebfe7").lerp(Color("c8f4eb"),i/9.0))
	for cloud in [Vector2(34,79),Vector2(256,60),Vector2(420,34)]:
		for i in 5:
			p.draw_circle(cloud+Vector2(14*i,0),[9,16,23,18,10][i],Color("fff9e6"))
	for i in 24:
		var h := 14+(i*37)%53
		var x := i*20
		p.draw_rect(Rect2(x,140-h,20,h),Color("75adb7"))
		p.draw_rect(Rect2(x,140-h,20,4),Color("6597ad"))
		for k in 3:
			p.draw_rect(Rect2(x+3+k*5,147-h,3,5),Color("bbe6d8"))
	p.draw_rect(Rect2(0,123,480,21),Color("385979"))
	for i in 60:
		p.draw_rect(Rect2(i*8,127+(i*7)%5,5,7),Color(["e6ad5e","f9e5ac","e38182","8bcfc7"][i%4]))
	p.draw_rect(Rect2(0,140,480,5),Color("fff5db"))
	p.draw_rect(Rect2(0,145,480,121),Color("68ba91"))
	for i in 7:
		p.draw_rect(Rect2(0,146+i*18,480,8),Color("76c898"))
	p.draw_line(Vector2(0,151),Vector2(480,245),Color("d8edae"),3)
	p.draw_line(Vector2(0,245),Vector2(480,151),Color("d8edae"),3)

static func partner(p, id: String, foot: Vector2, size: int, rear := false, fainted := false, arena := "") -> void:
	var species := "cleffa" if id == Rules.RIVAL else id
	var pose := 0 if rear else 2
	if arena != "":
		pose = 6 if rear else 4
	var key := "partner_"+species+"."+str(pose+(int(p.clock_time*3)%2))
	var colour := Color(COLOUR.get(species,"9ac4de"))
	var offset: Vector2 = p.offset+foot*p.scale_ui
	p.draw_set_transform(offset,0,Vector2(1,0.22)*p.scale_ui)
	var surface := Color("c1e689")
	if arena == "rock":
		surface = Color("f2ba71")
	elif arena == "flying":
		surface = Color("b9e6f6")
	p.draw_circle(Vector2.ZERO,size*0.47,Color("409985") if arena == "" else surface.darkened(0.52))
	p.draw_circle(Vector2(0,-12),size*0.46,surface)
	p.draw_circle(Vector2(0,-6),size*0.29,Color("77b877") if arena == "" else surface.darkened(0.23))
	p.draw_set_transform(p.offset,0,Vector2.ONE*p.scale_ui)
	if fainted:
		return
	var bob := roundf(sin(p.clock_time*4)*1.5)
	if p.art.has(key):
		var tint := Color(0.80,0.65,1.0) if id == Rules.RIVAL else Color.WHITE
		p.draw_texture_rect(p.art[key],Rect2(foot+Vector2(-size*0.5,-size*0.89+bob),Vector2.ONE*size),false,tint)
	else:
		var centre := foot-Vector2(0,42+bob)
		p.draw_circle(centre,36,BLUE)
		p.draw_circle(centre,32,colour)
		p.draw_circle(centre,25,CREAM)
		p.label(centre+Vector2(-24,9),species.left(1).to_upper(),28,BLUE,48,HORIZONTAL_ALIGNMENT_CENTER)
	if id == Rules.RIVAL:
		for i in 4:
			var light := foot+Vector2(-53+36*i,-72+roundf(5*sin(3*p.clock_time+i*2)))
			p.draw_line(light-Vector2(0,5),light+Vector2(0,5),Color("fff5ce"),2)
			p.draw_line(light-Vector2(3,0),light+Vector2(3,0),Color("fff5ce"),2)

static func species_name(id: String) -> String:
	return "Eclipse Cleffa" if id == Rules.RIVAL else id.capitalize()

static func gauge(p, mon: Dictionary, x: float, y: float, field := false) -> void:
	var maximum: int = mon.max_hp if field else Rules.STATS[mon.id][0]
	var name: String = mon.name if field else species_name(mon.id)
	var alert := "Lv. %d" % mon.level if field else ("SLP" if mon.sleep else ("PAR" if mon.paralysed else "Lv. 5"))
	p.box(Rect2(x,y,205,72),BLUE,10)
	p.label(Vector2(x+12,y+22),name,16,CREAM)
	p.label(Vector2(x+151,y+22),alert,13,p.GOLD)
	p.box(Rect2(x+12,y+32,181,9),p.INK,4)
	if mon.hp > 0:
		p.box(Rect2(x+12,y+32,181.0*mon.hp/maximum,9),p.MINT if mon.hp*3 > maximum else p.GOLD,4)
	p.label(Vector2(x+12,y+60),mon.type if field else Rules.TYPES[mon.id],13,p.MINT)
	p.label(Vector2(x+112,y+60),"HP %d / %d" % [mon.hp,maximum],13,CREAM,81,HORIZONTAL_ALIGNMENT_RIGHT)

# The service panel consumes snapshots only. Route, storage and claim decisions stay in Journey.
static func cloud(p, x: int, y: int, unit: int, shade: Color) -> void:
	for r in 6:
		var run: Array = [[6,5],[5,7],[2,12],[1,15],[0,17],[1,15]][r]
		var tint := shade if r < 4 else shade.darkened(0.04*(r-3))
		var strip := Rect2(x+run[0]*unit,y+r*unit,run[1]*unit,unit).intersection(Rect2(0,0,480,242))
		if strip.has_area():
			p.draw_rect(strip,tint)

static func airway(p, s: Dictionary) -> void:
	for r in 16:
		p.draw_rect(Rect2(0,r*16,480,16),Color("2b78aa").lerp(Color("baf0ec"),r/15.0))
	for i in 4:
		p.draw_circle(Vector2(404,65),45-i*9,Color("ffd692",0.15) if i < 3 else Color("fff8ca"))
	for layer in 2:
		for i in 6:
			var x := floori(fposmod(i*113+layer*64-p.clock_time*(6+8*layer),678))-123
			cloud(p,x,53+layer*82+(i*47)%68,3+layer*3,Color("fffbed") if layer else Color("c2e5ec"))
	# Route markers flank the actual local follower, with no artwork required for the fallback.
	var places := {"kanto":"Kanto","johto":"Johto","park":"Aetheris"}
	var destination: String = s.target
	if s.stage == "flights":
		destination = s.options[s.cursor].id.get_slice("/",1)
	for i in 23:
		if i >= 6 and i <= 16:
			continue
		var x := 75+i*15
		var y := roundi(183-74*sin(PI*i/22.0))
		p.draw_rect(Rect2(x-3,y-3,6,6),BLUE)
		p.draw_rect(Rect2(x-2,y-2,4,4),CREAM)
	for i in 2:
		var x := 75+330*i
		var name: String = places.get(s.origin,"Aetheris") if i == 0 else places.get(destination,"Choose stop")
		p.draw_circle(Vector2(x,183),11,BLUE)
		p.draw_circle(Vector2(x,183),7,p.GOLD if i else p.MINT)
		p.draw_rect(Rect2(x-2,188,4,14),BLUE)
		p.box(Rect2(x-64,199,128,31),BLUE,8)
		p.label(Vector2(x-64,220),name,15,CREAM,128,HORIZONTAL_ALIGNMENT_CENTER)
	var key := "partner_charizard."+str(6+int(p.clock_time*3)%2)
	var bob := roundi(4*sin(p.clock_time*2.5))-6
	if p.art.has(key):
		p.draw_texture_rect(p.art[key],Rect2(160,34+bob,160,160),false)
	else:
		# A winged flight badge for synthetic and earlier caches.
		for i in 4:
			p.draw_rect(Rect2(164+i*9,92+i*9,152-i*18,7),CREAM)
		p.draw_circle(Vector2(240,110),38,BLUE)
		p.draw_circle(Vector2(240,110),33,p.GOLD)
		p.label(Vector2(204,120),"A",31,BLUE,72,HORIZONTAL_ALIGNMENT_CENTER)
	p.box(Rect2(184,186,112,29),BLUE,8)
	p.label(Vector2(184,206),"ATLAS",14,p.GOLD,112,HORIZONTAL_ALIGNMENT_CENTER)

static func laboratory(p, s: Dictionary) -> void:
	var computer: bool = s.stage == "computer"
	var glass := Color("8bcae8") if s.origin == "johto" else Color("90d8be")
	if computer:
		glass = Color("6772b1")
	p.draw_rect(Rect2(0,0,480,245),glass.darkened(0.45))
	for i in 12:
		p.draw_rect(Rect2(i*40+1,0,38,172),glass)
		p.draw_rect(Rect2(i*40+1,44+(i*19)%90,38,3),glass.lightened(0.32))
	for i in 6:
		p.draw_rect(Rect2(0,172+i*14,480,14),glass.darkened(0.35-i*0.04))
	p.draw_rect(Rect2(0,168,480,5),CREAM)
	for i in s.actors.size():
		var id: String = s.actors[i]
		var x := 240+int((i-(s.actors.size()-1)*0.5)*156)
		var selected: bool = i == s.cursor
		var ink: Color = p.INK if selected else CREAM
		var rim: Color = p.GOLD if selected else BLUE
		p.box(Rect2(x-68,50,136,180),rim,10)
		p.box(Rect2(x-64,54,128,141),glass.lightened(0.76 if selected else 0.48),7)
		var tag := "Lv. 5"
		if computer:
			tag = "PC" if s.options[i].id.begins_with("withdraw/") else "Team"
			if i == 0 and s.get("offset",0) == 0:
				tag = "Lead"
		p.box(Rect2(x-36,61,72,23),BLUE,6)
		p.label(Vector2(x-36,78),tag,13,p.MINT,72,HORIZONTAL_ALIGNMENT_CENTER)
		partner(p,id,Vector2(x,176),128 if selected else 108)
		p.label(Vector2(x-65,218),species_name(id),16,ink,130,HORIZONTAL_ALIGNMENT_CENTER)

static func harbour(p, s: Dictionary) -> void:
	p.draw_rect(Rect2(0,0,480,242),Color("24746f"))
	for i in 16:
		var cloth := Color("dd5a48") if i%2 == 0 else CREAM
		p.draw_rect(Rect2(i*30,0,30,40),cloth)
		p.draw_circle(Vector2(i*30+15,40),15,cloth)
	for i in 2:
		p.draw_rect(Rect2(7+i*455,54,11,188),Color("824635"))
		p.draw_rect(Rect2(9+i*455,54,4,188),Color("cc8961"))
	p.box(Rect2(29,68,422,151),BLUE)
	if s.page in ["invoice","commitment"]:
		var levels: Dictionary = s.standing
		p.label(Vector2(46,96),"LOCAL REPUTATION",15,p.GOLD)
		for i in 5:
			var key: String = ["police","rocket","rangers","league","prism"][i]
			var n: int = levels[key]
			var x := 77+81*i
			p.draw_circle(Vector2(x,144),27,Color("395a74"))
			p.label(Vector2(x-35,151),"%+d" % n,18,p.MINT if n >= 0 else Color("ff9287"),70,HORIZONTAL_ALIGNMENT_CENTER)
			p.label(Vector2(x-40,198),key.capitalize(),15,CREAM,80,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		p.label(Vector2(46,99),"POKÉ BALLS",16,p.GOLD)
		p.label(Vector2(287,99),"Wallet    ₽%d" % s.funds,17,CREAM)
		for i in 2:
			var x := 45+i*202
			p.box(Rect2(x,112,188,62),Color("355671"),7)
			p.label(Vector2(x+13,150),"BUY" if not i else "SELL",14,p.MINT)
			p.label(Vector2(x+69,153),"₽%d" % (s.bid if i else s.ask),25,CREAM)
		p.label(Vector2(46,200),"Till     ₽%d" % s.cash,15,CREAM)
		p.label(Vector2(260,200),"Stall   ×%d    Bag   ×%d" % [s.stock,s.balls],15,CREAM)
	p.draw_rect(Rect2(0,229,480,13),Color("b3714a"))
	p.draw_rect(Rect2(0,229,480,4),Color("ffcf87"))

static func constellation(p, s: Dictionary) -> void:
	var t: Dictionary = p.view.data.journey.training
	for i in 12:
		p.draw_rect(Rect2(0,i*21,480,21),Color("132749").lerp(Color("555192"),i/12.0))
	for i in 78:
		var pos := Vector2(8+(i*117)%467,9+(i*i*29)%219)
		p.draw_rect(Rect2(pos,Vector2.ONE*(1+i%2)),Color("bbdfff",0.75))
	partner(p,s.actors[0],Vector2(84,182),134)
	p.label(Vector2(12,224),species_name(s.actors[0]),16,CREAM,144,HORIZONTAL_ALIGNMENT_CENTER)
	var points := [Vector2(185,133),Vector2(294,88),Vector2(403,133)]
	for i in 3:
		var at: Vector2 = points[i]
		var active: bool = t.nodes.size() >= i
		var colour: Color = p.GOLD if active else Color("9ab1d3")
		if i:
			var direction: Vector2 = (at-points[i-1]).normalized()
			p.draw_line(points[i-1]+direction*22,at,colour,3)
		p.draw_circle(at,23,BLUE)
		p.draw_circle(at,19,colour)
		p.draw_circle(at,14,BLUE)
		p.label(at+Vector2(-14,6),["★","1","2"][i],16,colour,28,HORIZONTAL_ALIGNMENT_CENTER)
		p.label(at+Vector2(-52,45),["Trainer","Gateway","Friendship"][i],15,CREAM,104,HORIZONTAL_ALIGNMENT_CENTER)
	p.box(Rect2(151,192,302,39),BLUE,8)
	var status: String = "Choose your origin" if t.origin == "" else t.origin.capitalize()+"   ·   %d / 2" % t.nodes.size()
	p.label(Vector2(156,218),status,16,p.MINT,292,HORIZONTAL_ALIGNMENT_CENTER)

# Local follower poses, with a shared outdoor horizon for service screens and wild encounters.
static func hills(p, flying: bool) -> void:
	for i in 16:
		var top := Color("577dce") if flying else Color("3fa7cc")
		var base := Color("ffdcac") if flying else Color("d7f3db")
		p.draw_rect(Rect2(0,i*8,480,8),top.lerp(base,i/14.0))
	var sun := Vector2(297 if flying else 257,58)
	p.draw_circle(sun,22,Color("fff9c8",0.28))
	p.draw_circle(sun,16,Color("fff9c8"))
	for i in 5:
		var x := floori(fposmod(i*132-p.clock_time*(12 if flying else 5),660))-110
		cloud(p,x,24+i*19%46,4+i%3,Color("fffbea"))
	for x in range(0,480,6):
		var y := 73+floori(3*sin(x*0.036)+sin(x*0.08))*3
		p.draw_rect(Rect2(x,y,6,108-y),Color("8ab4c7"))
		y = 81+floori(4*sin(x*0.05))*3
		p.draw_rect(Rect2(x,y,6,108-y),Color("627fa0") if flying else Color("4b9e95"))

static func meadow(p) -> void:
	hills(p,false)
	var leaves := [Color("96cd77"),Color("66b06a"),Color("379467"),Color("2b7d68")]
	for i in 24:
		var x := i*20
		var y := 82+(i*13)%17
		for k in 4:
			p.draw_rect(Rect2(x+6-k*2,y+k*4,8+k*4,114-y-k*4),leaves[k])
	for i in 16:
		p.draw_rect(Rect2(0,110+i*9,480,9),Color("bbdf77").lerp(Color("50b987"),i/15.0))
	for i in 91:
		var x := 5+(i*133+i*i*11)%468
		var y := 117+(i*37)%124
		var bloom := i%6 == 0
		p.draw_rect(Rect2(x-3,y,9,3),Color("48996a"))
		p.draw_rect(Rect2(x,y-5,3,6),Color("f8cd54") if bloom else Color("79b957"))
		p.draw_rect(Rect2(x-4,y-4,3,4),CREAM if bloom else Color("dbf18b"))
		p.draw_rect(Rect2(x+4,y-3,3,4),CREAM if bloom else Color("a8e788"))

static func court(p, flying: bool) -> void:
	if flying:
		hills(p,true)
		for i in 12:
			p.draw_rect(Rect2(14+i*40,82,6,30),BLUE)
		p.draw_rect(Rect2(0,80,480,5),CREAM)
		for x in [269,458]:
			p.draw_rect(Rect2(x,47,4,65),BLUE)
			p.draw_circle(Vector2(x+2,47),5,p.GOLD)
			for i in 8:
				var y := 51+i+roundi(3*sin(i*0.6-p.clock_time*5))
				p.draw_rect(Rect2(x-i*6-6,y,6,16-i),CREAM if i%2 else Color("d85648"))
	else:
		p.draw_rect(Rect2(0,0,480,112),Color("442f42"))
		for i in 15:
			var y := 14+(i*19)%55
			var x := i*32
			p.draw_rect(Rect2(x+2,y,30,112-y),Color("89504a"))
			p.draw_rect(Rect2(x+4,y,16,112-y),Color("b06848"))
			p.draw_rect(Rect2(x+2,y,30,6),Color("f9ac66"))
			p.draw_rect(Rect2(x+4,y+8,5,32),Color("df8750"))
		for x in [28,240,452]:
			p.draw_rect(Rect2(x-2,0,4,60),p.INK)
			p.draw_circle(Vector2(x,60),27,Color("ffcb61",0.16))
			p.draw_rect(Rect2(x-9,47,18,28),p.INK)
			p.draw_rect(Rect2(x-7,50,14,20),p.GOLD)
			p.draw_rect(Rect2(x-4,52,8,16),CREAM)
	var tile := Color("619abf") if flying else Color("bb795a")
	p.draw_rect(Rect2(0,108,480,136),tile)
	for i in 8:
		p.draw_rect(Rect2(0,108+i*17,480,4),tile.lightened(0.12))
		for k in 8:
			p.draw_rect(Rect2(k*64+i%2*32,108+i*17,3,17),tile.darkened(0.14))
	p.draw_rect(Rect2(0,108,480,4),CREAM)
	p.draw_set_transform(p.offset+Vector2(240,171)*p.scale_ui,0,Vector2(1,0.29)*p.scale_ui)
	for radius in [178,167,44]:
		p.draw_circle(Vector2.ZERO,radius,CREAM,false,4)
	p.draw_set_transform(p.offset,0,Vector2.ONE*p.scale_ui)

static func capture(p, foot: Vector2, settled: bool) -> void:
	var centre := foot-Vector2(0,23)
	p.draw_circle(centre,22,p.INK)
	p.draw_circle(centre,19,CREAM)
	p.draw_arc(centre,9.5,PI,TAU,20,Color("e65a4a"),19)
	p.draw_rect(Rect2(centre-Vector2(20,2),Vector2(40,5)),p.INK)
	p.draw_circle(centre,8,p.INK)
	p.draw_circle(centre,5,p.MINT if settled else Color("f06854"))
	if not settled:
		return
	for i in 3:
		var pos := centre+Vector2((i-1)*34,-26-(i%2)*12+roundf(3*sin(i+p.clock_time*4)))
		p.draw_rect(Rect2(pos-Vector2(2,7),Vector2(4,14)),p.GOLD)
		p.draw_rect(Rect2(pos-Vector2(6,2),Vector2(12,4)),CREAM)

# Keep the one-shot effect clock local to the drawing surface. Cursor updates
# leave the turn unchanged and must not replay a hit or a healing animation.
static func effect_time(p, d: Dictionary) -> float:
	var token := [d.kind,d.hero.id,d.foe.id,d.turn,d.effect]
	if p.get_meta("expedition_event",[]) != token:
		p.set_meta("expedition_event",token)
		p.set_meta("expedition_time",p.clock_time)
	return p.clock_time-p.get_meta("expedition_time")

static func feedback(p, d: Dictionary, hero: Vector2, foe: Vector2, elapsed: float) -> void:
	elapsed /= 0.65
	if elapsed >= 1.0 or d.effect not in ["hit","breakout","healed","weaken"]:
		return
	var opacity := 1.0-elapsed*elapsed
	if d.effect in ["healed","weaken"]:
		var healed: bool = d.effect == "healed"
		var centre := hero if healed else foe
		var ink := Color("cbffdb",opacity) if healed else Color("e74d67",opacity)
		for i in 5:
			var height := 24+i%2*19+roundi(38*(elapsed if healed else 1.0-elapsed))
			var pos := centre+Vector2(26*(i-2),-height)
			p.draw_rect(Rect2(pos-Vector2(7,2),Vector2(14,4)),ink)
			if healed:
				p.draw_rect(Rect2(pos-Vector2(2,7),Vector2(4,14)),ink)
	else:
		var centre := foe-Vector2(0,46)
		var ink := Color("ffd450",opacity) if d.effect == "hit" else Color("ffffff",opacity)
		for i in 10:
			var ray := Vector2.from_angle(TAU*i/10.0)
			var tip := centre+ray*(28+37*elapsed)
			p.draw_line(tip-ray*15,tip,ink,4)

static func expedition(p, s: Dictionary) -> void:
	if not s.has("duel"):
		meadow(p)
		var x := 240 if s.actors.is_empty() else 172
		for leg in [-90,90]:
			p.draw_rect(Rect2(x+leg-6,133,12,61),Color("704137"))
			p.draw_rect(Rect2(x+leg-4,133,5,61),Color("c68651"))
		p.box(Rect2(x-143,78,286,75),Color("704137"),8)
		p.box(Rect2(x-139,82,278,65),CREAM,6)
		for pin in [-124,124]:
			p.draw_circle(Vector2(x+pin,114),4,Color("b68258"))
		p.label(Vector2(x-116,121),s.heading,18,BLUE,232,HORIZONTAL_ALIGNMENT_CENTER)
		if not s.actors.is_empty():
			partner(p,s.actors[0],Vector2(391,199),160)
		return
	var d: Dictionary = s.duel
	if d.kind == "wild":
		meadow(p)
	else:
		court(p,d.kind == "flying")
	var caught: bool = d.result == "caught"
	var far := Vector2(356,149)
	var near := Vector2(109,216)
	var elapsed := effect_time(p,d)
	var throwing: bool = caught or d.effect == "breakout"
	var release_at := 0.50+0.25*int(d.get("shakes",0))
	var hidden: bool = throwing and elapsed >= 0.35 and (caught or elapsed < release_at)
	partner(p,d.foe.id,far,128,false,d.foe.hp == 0 or hidden,d.kind)
	partner(p,d.hero.id,near,160,true,d.hero.hp == 0 or d.result == "ran",d.kind)
	if throwing and (caught or elapsed < release_at):
		var t := minf(1.0,elapsed/0.35)
		var foot := (near+Vector2(40,-70)).lerp(far,t)
		foot.y -= 225.0*t*(1.0-t)
		if elapsed > 0.50 and elapsed < release_at:
			foot.x += 7*sin(TAU*(elapsed-0.50)/0.25)
		capture(p,foot.round(),elapsed >= release_at)
	else:
		feedback(p,d,near,far,elapsed-release_at if throwing else elapsed)
	gauge(p,d.foe,10,48,true)
	gauge(p,d.hero,265,165,true)
	p.box(Rect2(370,8,100,31),BLUE,8)
	p.label(Vector2(370,29),"Turn %d" % d.turn,14,CREAM,100,HORIZONTAL_ALIGNMENT_CENTER)

static func service(p, s: Dictionary) -> void:
	if s.stage == "campus" and not s.has("duel"):
		CampusView.draw(p,s)
	elif s.stage in ["campus","expedition"]:
		expedition(p,s)
	elif s.stage == "market":
		harbour(p,s)
	elif s.stage == "training":
		constellation(p,s)
	elif s.stage in ["flights","ticket"]:
		airway(p,s)
	else:
		laboratory(p,s)
	p.box(Rect2(10,8,350,31),BLUE,8)
	p.label(Vector2(22,29),s.title,14,p.GOLD,326)
	p.draw_rect(Rect2(0,242,480,78),BLUE)
	p.draw_rect(Rect2(0,242,480,3),p.GOLD)
	p.draw_multiline_string(ThemeDB.fallback_font,Vector2(16,267),s.text,HORIZONTAL_ALIGNMENT_LEFT,448,16,3,CREAM)

static func stage(p, s: Dictionary) -> void:
	if s.has("service"):
		service(p,s)
		return
	scenery(p)
	var intro: bool = s.stage in ["starter","pledge"]
	var top := "PROFESSOR ASTER    /    ORIENTATION" if intro else "DYANARI    /    CELESTIAL STADIUM"
	p.box(Rect2(10,8,332,31),BLUE,8)
	p.label(Vector2(22,29),top,14,p.GOLD)
	var line := ""
	if intro:
		var focus: String = Rules.STARTERS[s.cursor] if s.stage == "starter" and s.cursor < 3 else s.starter
		for i in 3:
			var id: String = Rules.STARTERS[i]
			var x := 83+157*i
			partner(p,id,Vector2(x,196),144 if focus == id else 116)
			p.box(Rect2(x-63,207,126,32),p.GOLD if id == focus else BLUE,8)
			p.label(Vector2(x-63,229),id.capitalize(),16,p.INK if id == focus else CREAM,126,HORIZONTAL_ALIGNMENT_CENTER)
		line = "Take your time. Which partner would you like beside you on your first day?"
		if s.stage == "pledge":
			line = "%s stays with you. You’ll also receive a Pokédex and two Potions. Ready?" % s.starter.capitalize()
	else:
		var duel: Dictionary = s.get("duel",{})
		if duel.is_empty():
			duel = Rules.begin(p.view.data.party)
		partner(p,Rules.RIVAL,Vector2(366,148),120,false,duel.foe.hp == 0)
		partner(p,s.starter,Vector2(115,235),158,true,duel.hero.hp == 0)
		gauge(p,duel.foe,17,57)
		gauge(p,duel.hero,258,178)
		if s.stage == "challenge":
			line = "I’m Dyanari. Cleffa and I have practised together for years. Let’s see how you two listen to each other."
		elif s.stage == "results":
			line = "You won! " if duel.result == "won" else "Dyanari won. "
			line += "Practical complete. Your trainer licence is ready." if s.first else "Rematch complete. Your first result stands."
		else:
			line = "     /     ".join(duel.log)
	p.draw_rect(Rect2(0,259,480,61),BLUE)
	p.draw_multiline_string(ThemeDB.fallback_font,Vector2(16,283),line,HORIZONTAL_ALIGNMENT_LEFT,451,16,2,CREAM)

static func choices(p, s: Dictionary, x: float, y: float) -> void:
	var heading: String = s.heading if s.has("service") else {"starter":"First partner","pledge":"Confirm partner","challenge":"Practical exam",
		"results":"Match result","battle":"Choose an action"}[s.stage]
	p.label(Vector2(x+16,y+32),heading,22,CREAM)
	var hint := "Arrows to browse   ·   A to confirm"
	if s.has("service"):
		hint = s.hint
	elif s.stage == "battle":
		hint = "Turn %d   ·   Indoor court   ·   Clear" % s.duel.turn
	elif s.stage == "results":
		hint = "Visit the Centre to restore HP and PP."
	elif s.stage == "challenge":
		hint = "Win or lose, you earn your licence." if s.first else "Practice only   ·   No rewards"
	elif s.stage == "pledge":
		hint = "One academy starter per trainer."
	p.label(Vector2(x+16,y+56),hint,14,p.MINT)
	for i in s.options.size():
		var item: Dictionary = s.options[i]
		var active: bool = i == s.cursor
		var box := Rect2(x+12,y+69+i*61,296,54)
		if item.enabled:
			p.targets[item.id] = box
		p.box(box,p.GOLD if active else (p.NAVY if item.enabled else Color("2b3545")),9)
		var ink: Color = p.INK if active else (CREAM if item.enabled else Color("a2adc0"))
		p.label(box.position+Vector2(14,23 if item.detail else 33),item.name,14 if item.name.length()>24 else 17,ink,251)
		if item.detail:
			p.label(box.position+Vector2(14,43),item.detail,13,ink,251)
		if active:
			p.label(box.position+Vector2(265,34),"›",23,ink)
