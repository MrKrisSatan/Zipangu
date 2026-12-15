extends RefCounted
## Responsive single surface, or a field paired with a separate move panel.
const Rules = preload("res://core/practical.gd")
const BLUE := Color("203553")
const CREAM := Color("fff5d9")
const COLOUR := {"eevee":"d79360","pikachu":"ffc95a","riolu":"5ba6e7","cleffa":"dc90f6"}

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

static func partner(p, id: String, foot: Vector2, size: int, rear := false, fainted := false) -> void:
	var key := "partner_"+id+"."+str((0 if rear else 2)+(int(p.clock_time*3)%2))
	var colour := Color(COLOUR[id])
	var offset: Vector2 = p.offset+foot*p.scale_ui
	p.draw_set_transform(offset,0,Vector2(1,0.22)*p.scale_ui)
	p.draw_circle(Vector2.ZERO,size*0.47,Color("409985"))
	p.draw_circle(Vector2(0,-12),size*0.46,Color("c1e689"))
	p.draw_circle(Vector2(0,-6),size*0.29,Color("77b877"))
	p.draw_set_transform(p.offset,0,Vector2.ONE*p.scale_ui)
	if fainted:
		return
	var bob := roundf(sin(p.clock_time*4)*1.5)
	if p.art.has(key):
		var tint := Color(0.80,0.65,1.0) if id == "cleffa" else Color.WHITE
		p.draw_texture_rect(p.art[key],Rect2(foot+Vector2(-size*0.5,-size*0.89+bob),Vector2.ONE*size),false,tint)
	else:
		var centre := foot-Vector2(0,42+bob)
		p.draw_circle(centre,36,BLUE)
		p.draw_circle(centre,32,colour)
		p.draw_circle(centre,25,CREAM)
		p.label(centre+Vector2(-24,9),id.left(1).to_upper(),28,BLUE,48,HORIZONTAL_ALIGNMENT_CENTER)
	if id == "cleffa":
		for i in 4:
			var light := foot+Vector2(-53+36*i,-72+roundf(5*sin(3*p.clock_time+i*2)))
			p.draw_line(light-Vector2(0,5),light+Vector2(0,5),Color("fff5ce"),2)
			p.draw_line(light-Vector2(3,0),light+Vector2(3,0),Color("fff5ce"),2)

static func gauge(p, mon: Dictionary, x: float, y: float) -> void:
	var maximum: int = Rules.STATS[mon.id][0]
	var name: String = "Eclipse Cleffa" if mon.id == Rules.RIVAL else mon.id.capitalize()
	var alert := "SLP" if mon.sleep else ("PAR" if mon.paralysed else "Lv. 5")
	p.box(Rect2(x,y,205,72),BLUE,10)
	p.label(Vector2(x+12,y+22),name,16,CREAM)
	p.label(Vector2(x+151,y+22),alert,13,p.GOLD)
	p.box(Rect2(x+12,y+32,181,9),p.INK,4)
	if mon.hp > 0:
		p.box(Rect2(x+12,y+32,181.0*mon.hp/maximum,9),p.MINT if mon.hp*3 > maximum else p.GOLD,4)
	p.label(Vector2(x+12,y+60),Rules.TYPES[mon.id],13,p.MINT)
	p.label(Vector2(x+112,y+60),"HP %d / %d" % [mon.hp,maximum],13,CREAM)

static func stage(p, s: Dictionary) -> void:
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
		partner(p,"cleffa",Vector2(366,148),120,false,duel.foe.hp == 0)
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
	var heading: String = {"starter":"First partner","pledge":"Confirm partner","challenge":"Practical exam",
		"results":"Match result","battle":"Choose an action"}[s.stage]
	p.label(Vector2(x+16,y+32),heading,22,CREAM)
	var hint := "Arrows to browse   ·   A to confirm"
	if s.stage == "battle":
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
		p.label(box.position+Vector2(14,23 if item.detail else 33),item.name,17,ink)
		if item.detail:
			p.label(box.position+Vector2(14,43),item.detail,13,ink)
		if active:
			p.label(box.position+Vector2(265,34),"›",23,ink)
