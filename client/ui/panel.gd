extends Control
## One logical canvas per surface, including its own pointer capture.
const PracticalView = preload("res://ui/practical_view.gd")
var art := {}
var clock_time := 0.0
const State = preload("res://core/state.gd")
const INK := Color("192840")
const NAVY := Color("243b58")
const MILK := Color("fff6db")
const GOLD := Color("ffcb61")
const MINT := Color("82e7c6")
signal direction(action: String, source: String, pressed: bool)
signal chosen(action: String, source: String, revision: int)
var gear := false
var imported := false
var land := false
var show_controls := OS.get_name() == "Android"
var last_pointer := 0

func _process(_delta: float) -> void:
	if visible and not view.get("practice",{}).is_empty():
		clock_time += _delta
		queue_redraw()
	if imported and show_controls and OS.get_name() != "Android" and captured.is_empty() and Time.get_ticks_msec()-last_pointer > 3200:
		show_controls = false
		queue_redraw()
var single := false
var view := {}
var targets := {}
var captured := {}
var scale_ui := 1.0
var offset := Vector2.ZERO
var canvas := Vector2.ZERO
var notice := ""
var mode := ""
var native := false
var wide := false
var column := 0.0

func render(snapshot: Dictionary) -> void:
	view = snapshot
	queue_redraw()

func box(rect: Rect2, color: Color, radius := 12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func label(at: Vector2, line: String, pt := 18, colour := MILK, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ThemeDB.fallback_font,at,line,align,width,pt,colour)

func button(id: String, title: String, x: float, y: float, w: float, active := false, h := 48.0) -> void:
	var r := Rect2(x,y,w,h)
	targets[id] = Rect2(r.position+Vector2(column,0),r.size)
	box(r,GOLD if active else NAVY)
	label(Vector2(x,y+h*0.5+6),title,16,INK if active else MILK,w,HORIZONTAL_ALIGNMENT_CENTER)

func _draw() -> void:
	targets.clear()
	if view.is_empty() or size.x < 1 or size.y < 1:
		return
	if not view.get("practice",{}).is_empty():
		PracticalView.draw(self)
		return
	scale_ui = minf(size.x / (374 if gear else 480), size.y / (562 if gear else 352))
	wide = gear and size.x > size.y*1.55
	if wide:
		scale_ui = minf(size.x/748,size.y/362)
	if OS.get_name() != "Android":
		scale_ui = minf(1.35,scale_ui)
	canvas = Vector2(minf(size.x/scale_ui,(1100 if wide else 680) if gear else 1150),size.y/scale_ui)
	offset = (size-canvas*scale_ui)/2
	if gear:
		draw_rect(Rect2(Vector2.ZERO,size),INK)
	draw_set_transform(offset,0,Vector2.ONE*scale_ui)
	if gear:
		draw_gear()
	else:
		draw_field()
	if notice != "":
		box(Rect2(10,64,canvas.x-20,40),INK)
		label(Vector2(22,91),notice,15,MINT,canvas.x-44)

func draw_field() -> void:
	var w := canvas.x
	var h := canvas.y
	if view.context in ["admission","journal"]:
		return
	var city: bool = view.data.get("district","garden") != "garden"
	if view.context == "field" and (city or view.route != ""):
		box(Rect2(10,10,228,48),INK)
		label(Vector2(22,31),view.location,16,GOLD)
		label(Vector2(22,49),view.route if view.route != "" else ("Map   ·   Walking routes" if imported else "Synthetic city preview"),13)
	if imported and view.context == "field" and not show_controls:
		if single:
			button("gear","Pokégear",w-118,h-58,108)
		return
	if not imported and not city and view.route == "":
		box(Rect2(10,10,231,48),INK)
		label(Vector2(24,31),"AETHERIS   /   FIELD LAB",15,GOLD)
		label(Vector2(24,49),"Synthetic garden   ·   %s" % State.weather(view.data.steps),13)
	if view.context == "study":
		box(Rect2(10,10,260,48),INK)
		label(Vector2(24,31),"NEW BARK   /   COLLISION STUDY",14,GOLD)
		label(Vector2(24,49),"%s    ·    %d, %d" % ["Local terrain" if land else "Preview tiles",view.study_x,view.study_y],13)
		button("back","Return",w-118,10,108,true)
		if not show_controls:
			return
	elif view.context != "dialogue":
		button("gear","Pokégear",w-118,10,108,view.context=="menu")
		button("Weather","Weather",w-228,10,102)
	if view.context == "pause":
		box(Rect2(w/2-160,h/2-66,320,132),INK)
		label(Vector2(w/2-134,h/2-25),"Paused   /   Auto-save on",19,MINT)
		button("back","Resume",w/2-136,h/2,125,true)
		button("exit","Exit",w/2+10,h/2,125)
		return
	if view.context == "dialogue":
		box(Rect2(10,h-124,w-20,114),INK)
		draw_multiline_string(ThemeDB.fallback_font,Vector2(26,h-90),view.message,HORIZONTAL_ALIGNMENT_LEFT,w-146,18,3,MILK)
		if view.sale:
			button("confirm","Buy",w-110,h-116,84,true)
			button("back","Cancel",w-110,h-62,84)
		else:
			button("confirm","Next",w-110,h-92,84,true)
		return
	if view.context == "menu":
		button("back","Resume walk",w/2-75,h-62,150,true)
		return
	button("left","◀",10,h-107,48)
	button("right","▶",114,h-107,48)
	button("up","▲",62,h-159,48)
	button("down","▼",62,h-55,48)
	if view.context == "study":
		return
	button("confirm","A   Check",w-129,h-81,118,true,62)
	button("back","B",w-68,h-137,56)
	if w > 575:
		box(Rect2(172,h-57,w-314,42),INK)
		label(Vector2(172,h-30),view.task,15,MILK,w-314,HORIZONTAL_ALIGNMENT_CENTER)

const Rules = preload("res://core/identity.gd")
const COLOURS := {"victini":"a53246","darkrai":"593b91","celebi":"18705a","hoopa":"9b396a"}

func draw_desk() -> void:
	var journal: bool = view.context == "journal"
	var id: Dictionary = view.data.identity.duplicate() if journal else view.draft
	var page: int = view.page
	var review := not journal and page == 3
	var w := canvas.x/2 if wide else canvas.x
	var y := (canvas.y-(362 if wide else 562))/2
	var accent := Color(COLOURS[id.house])
	var heading: String = "Sora’s wind journal" if journal else ["Choose a house","Your background","Career goal","Review your record"][page]
	label(Vector2(20,y+31),"AETHERIS    /    "+("FIELD NOTES" if journal else "ENROLMENT     %d / 4" % (page+1)),14,MINT)
	label(Vector2(20,y+71),heading,25)
	var name_text: String = view.data.profile.name
	var subtitle := "House, background and goal"
	var gain := ""
	var cost := ""
	var note := ""
	var position := ""
	if journal:
		id.entry = Rules.EVENTS[view.activity]
		name_text = "Lab report" if view.activity == 0 else "Field workshop"
		subtitle = "Sora   /   Survey partner"
		gain = "Those gusts nearly took my notebook!"
		cost = "Shall we chart the readings together" if view.activity == 0 else "Shall we teach the first years how"
		note = "and send them to the lab?" if view.activity == 0 else "to read the gauges?"
	elif review:
		gain = Rules.HOUSES[id.house][0]+" House"
		cost = Rules.BACKGROUNDS[id.background][0]
		note = "Goal   ·   "+Rules.AIMS[id.aim][0]
	else:
		var table: Dictionary = Rules.TABLES[page]
		var key: String = id[Rules.FIELDS[page]]
		var row: Array = table[key]
		name_text = row[0]
		position = "%02d / %02d" % [table.keys().find(key)+1,table.size()]
		subtitle = row[1] if page == 0 else ("Personal history" if page == 1 else "Future qualification")
		gain = "+   "+row[2 if page == 0 else 1]
		cost = "−   "+row[3 if page == 0 else 2]
		note = ["All starter choices stay open.","Your background is permanent.","No licence is awarded at enrolment."][page]
	box(Rect2(16,y+90,w-32,77),accent)
	label(Vector2(30,y+120),name_text,20,MILK,w-60)
	label(Vector2(30,y+148),subtitle,15,MILK,w-60)
	label(Vector2(22,y+198),gain,16,MINT,w-42)
	label(Vector2(22,y+224),cost,16,GOLD if not journal else MILK,w-42)
	label(Vector2(22,y+250),note,15,MILK,w-42)
	if wide:
		column = w
		draw_set_transform(offset+Vector2(column*scale_ui,0),0,Vector2.ONE*scale_ui)
		y -= 230
	box(Rect2(16,y+272,w-32,122),NAVY)
	if journal:
		label(Vector2(30,y+302),"ONE JOURNAL ENTRY",13,GOLD)
		label(Vector2(30,y+339),Rules.result(id),17,MINT,w-60)
		label(Vector2(30,y+371),"Your pin and jacket are yours to keep.",15,MILK,w-60)
	else:
		label(Vector2(30,y+302),"SORA’S JOURNAL   /   COMBINED EFFECT",13,GOLD)
		var values := Rules.rates(id)
		for i in 4:
			var x := 30+(i%2)*(w-58)/2
			var line := "%s  %+d%%" % [Rules.METRICS[i],values[i]]
			label(Vector2(x,y+339+floori(i/2.0)*28),line,15,MINT if values[i] > 0 else MILK)
	if not review:
		button("previous","‹   Previous",16,y+409,113)
		button("next","Next   ›",w-129,y+409,113)
		label(Vector2(130,y+439),"or" if journal else position,14,MILK,w-260,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		label(Vector2(18,y+432),"Confirm to save these choices.",16,GOLD)
		label(Vector2(18,y+455),"This lab record cannot be edited.",15)
	button("back","Later" if journal or page == 0 else "Back",16,y+483,112)
	button("confirm","Record choice" if journal else ("Enrol" if review else "Choose"),138,y+483,w-154,true)
	if wide:
		column = 0
		draw_set_transform(offset,0,Vector2.ONE*scale_ui)

func draw_gear() -> void:
	if view.context in ["admission","journal"]:
		draw_desk()
		return
	var w := canvas.x/2 if wide else canvas.x
	var pad := 16.0
	var d: Dictionary = view.data
	var y := maxf(0,(canvas.y-(362 if wide else 562))/2)
	if view.context == "study":
		label(Vector2(24,y+50),"New Bark Town",24,GOLD)
		label(Vector2(24,y+86),"New Bark   /   Outdoor study" if land else "Collision study   /   Preview tiles",16,MINT)
		label(Vector2(24,y+124),"Walk with the field controls.",16)
		label(Vector2(24,y+152),"Your academy save stays in place.",16)
		button("back","Return to Aetheris",24,y+185,290,true)
		return
	label(Vector2(pad,y+36),"Pokégear",26)
	label(Vector2(pad,y+57),view.location.to_upper()+"    /    FIELD LAB",13,MINT)
	button("back","Back",w-100,y+12,84,true)
	var bw := (w-44)/3
	for i in 9:
		button(State.TABS[i],State.TABS[i],pad+(i%3)*(bw+6),y+74+int(i/3.0)*54,bw,view.tab==i)
	if d.has("journey"):
		button("Settings","Settings",pad,y+236,(w-38)/2,view.tab==9)
		button("flight","Flight",w/2+3,y+236,(w-38)/2)
	else:
		button("Settings","Settings",pad,y+236,w-32,view.tab==9)
	if wide:
		column = w
		draw_set_transform(offset+Vector2(column*scale_ui,0),0,Vector2.ONE*scale_ui)
		y -= 222
	box(Rect2(pad,y+296,w-32,184),Color("334c69"))
	var title: String = State.TABS[view.tab]
	label(Vector2(32,y+327),title,21,GOLD)
	if title == "Settings":
		button("layout",mode,30,y+342,(w-66)/2)
		button("physical" if native and mode == "Single" else "swap","Dual display" if native and mode == "Single" else "Swap",w/2+3,y+342,(w-66)/2)
		button("rebind","Controls",30,y+403,(w-66)/2)
		button("picker" if native else "pause","Import HG" if native else "Close gear",w/2+3,y+403,(w-66)/2)
	elif title == "Bag" and d.has("campus") and not d.has("journey"):
		label(Vector2(32,y+354),"Poké Balls  ×%d     ·     ₽%d" % [d.campus.balls,d.profile.funds],16,MINT)
		label(Vector2(32,y+382),"Potions  ×%d     ·     Sky pin  ×%d" % [d.get("party",{}).get("potions",0),int(d.reward)],16)
		label(Vector2(32,y+414),"Room themes   ·   %d / 4" % d.campus.themes.size(),16)
	elif title == "Bag" and d.has("journey"):
		label(Vector2(32,y+354),"Potions  ×%d     ·     Poké Balls  ×%d" % [d.party.potions,State.Expedition.balls(d)],16,MINT)
		label(Vector2(32,y+382),"Sky pin  ×%d     ·     ₽%d" % [int(d.reward),d.profile.funds],16)
		if d.journey.get("expedition",{}).get("lessons",[]).size() > 0:
			label(Vector2(32,y+402),"Pruning Shears"+("    ·    Inflatable Raft" if d.journey.expedition.lessons.size()==2 else ""),14,GOLD)
		if d.district == "kanto":
			button("market","Visit Harbour Market",30,y+406,w-60,true)
		else:
			label(Vector2(32,y+436),"Visit the market in Pallet Town.",15)
	elif title == "Dex" and d.get("journey",{}).has("expedition"):
		var e: Dictionary = d.journey.expedition
		label(Vector2(32,y+354),"Wild species seen   %d / 8     ·     Catches   %d" % [e.seen.size(),d.journey.roster.caught.size()],16,MINT)
		label(Vector2(32,y+382),"Pewter   %s     ·     Violet   %s" % ["✓" if "kanto_gym_01" in e.badges else "–","✓" if "johto_gym_01" in e.badges else "–"],16)
		button("records","Field records",30,y+406,w-60,true)
	elif title == "Quests" and d.has("journey"):
		label(Vector2(32,y+354),view.training,16,MINT)
		label(Vector2(32,y+381),"Regional labs   ·   %d / 2" % d.journey.visits.size(),15)
		button("training","Trainer progress",30,y+406,w-60,true)
	elif title == "Contacts" and d.has("journey"):
		label(Vector2(32,y+354),"Professor Aster   ·   Atlas",17,MINT)
		label(Vector2(32,y+381),"Sora   ·   Survey Garden",15)
		button("flight","Call Atlas   ·   Free flight",30,y+406,w-60,true)
	elif title == "Party" and d.has("journey"):
		var partner: Dictionary = d.party
		label(Vector2(104,y+325),"Licensed   ·   Practical "+partner.practical,14,MINT)
		label(Vector2(32,y+351),view.team,15,MILK,w-66)
		var lead := State.Expedition.partner(d,d.journey.roster.team[0])
		label(Vector2(32,y+373),"Lead   ·   %s   Lv. %d   HP %d / %d" % [lead.name,lead.level,lead.hp,lead.max_hp],14,GOLD)
		label(Vector2(32,y+395),"Practical   ·   %s   %d HP    ·    PP %d / %d" % [partner.starter.capitalize(),partner.hp,partner.pp[0],partner.pp[1]],14)
		button("storage","Manage team and PC",30,y+408,w-60,true)
	elif title == "Party" and d.has("party"):
		var partner: Dictionary = d.party
		label(Vector2(32,y+354),"%s    Lv. 5    HP %d / %d" % [partner.starter.capitalize(),partner.hp,State.Trial.STATS[partner.starter][0]],16,MINT)
		for i in 2:
			var move: Array = State.Trial.MOVES[State.Trial.SETS[partner.starter][i]]
			label(Vector2(32,y+380+i*24),"%s    %d / %d PP" % [move[0],partner.pp[i],move[1]],15)
		var hint: String = "Practical at Celestial Stadium" if partner.practical == "pending" else "Licensed   ·   First match "+partner.practical
		label(Vector2(32,y+443),hint,15,GOLD)
	elif title == "Trainer" and d.has("profile"):
		var person: Dictionary = d.profile
		label(Vector2(32,y+355),"%s   ·   %s" % [person.name, person.gender],16,MILK,w-68)
		label(Vector2(32,y+383),"%s   ·   %s" % [State.OUTFITS[person.outfit],view.headwear],16,MILK,w-68)
		label(Vector2(w-129,y+326),"₽%d" % person.funds,16,MINT,95,HORIZONTAL_ALIGNMENT_RIGHT)
		if d.has("journey"):
			label(Vector2(32,y+406),view.training,14,GOLD)
			button("change","Change outfit",28,y+419,(w-62)/2)
			button("training","Progress",w/2+3,y+419,(w-62)/2)
		else:
			button("change","Change outfit   ·   %d owned" % State.clothes(d).size(),30,y+404,w-60)
	elif title == "Academy" and d.has("profile"):
		if not d.has("identity"):
			label(Vector2(32,y+363),"House and background unassigned",16)
			button("confirm","Visit the enrolment desk",30,y+406,w-60,true)
		else:
			var id: Dictionary = d.identity
			label(Vector2(32,y+354),Rules.HOUSES[id.house][0]+"   ·   "+Rules.AIMS[id.aim][0]+" goal",15,MINT,w-66)
			label(Vector2(32,y+379),Rules.BACKGROUNDS[id.background][0],16,MILK,w-66)
			if d.reward and id.entry == "":
				button("confirm","Sora’s wind journal",30,y+406,w-60,true)
			elif id.entry != "":
				label(Vector2(32,y+415),"Sora   /   "+("Lab report" if id.entry == "report" else "Field workshop"),15,GOLD)
				label(Vector2(32,y+444),Rules.result(id),16,MILK,w-66)
			else:
				label(Vector2(32,y+434),"Finish Sora’s survey for the journal.",15)
	elif title == "Map" and d.get("district","garden") != "garden":
		label(Vector2(94,y+327),view.location,17,MINT)
		draw_multiline_string(ThemeDB.fallback_font,Vector2(32,y+354),view.directions,HORIZONTAL_ALIGNMENT_LEFT,w-68,15,4 if State.City.region(d.district)=="" else 5,MILK)
		if State.City.region(d.district)=="":
			button("tram","Free campus tram",30,y+427,w-60,true,43)
	elif title == "Map":
		label(Vector2(94,y+326),"South   ›   Celestial Park",15,MINT)
		var step := 8 if view.grid_ready else 12
		var origin := Vector2(w/2-8.5*step,y+333)
		if not view.grid_ready and d.has("profile"):
			button("tram","Free campus tram",30,y+425,w-60,true)
		if view.grid_ready:
			button("confirm","New Bark study",30,y+425,(w-66)/2)
			button("tram","Campus tram",w/2+3,y+425,(w-66)/2)
		for z in State.MAP.size():
			for x in State.MAP[z].length():
				var tile: String = State.MAP[z][x]
				if tile != " ":
					var point := Vector2i(x,z)
					var colour := Color("6dba92") if State.walkable(point) else INK
					if point in State.STATIONS:
						colour = GOLD
					if point == State.SORA:
						colour = Color("57beff")
					if point == Vector2i(d.x,d.y):
						colour = Color("ff5353")
					draw_rect(Rect2(origin+Vector2(x,z)*step,Vector2.ONE*(step-1)),colour)
	else:
		var found := int(d.found&1)+int((d.found>>1)&1)+int((d.found>>2)&1)
		var dex := "Your Pokédex arrives with your partner."
		if d.has("party"):
			dex = "Owned   ·   "+d.party.starter.capitalize()
			if d.has("journey"):
				for species in d.journey.roster.claims.values():
					dex += "\nOwned   ·   "+species.capitalize()
			if d.party.practical != "pending":
				dex += "\nSeen   ·   Eclipse Cleffa"
		var details := [
			"Enrol at Academy, then visit Founders’ Hall for your first partner.",
			"Sky pin   ×   %d\nPotions   ×   %d" % [int(d.reward),d.get("party",{}).get("potions",0)], "",
			"Now    %s\nIn 24 steps    %s\nIn 48 steps    %s" % [State.weather(d.steps),State.weather(d.steps+24),State.weather(d.steps+48)],
			dex,
			"Field practice   /   Wind survey\n%s" % view.task,
			"Sora   /   Garden path\n%s" % ("Survey partner" if d.met else "Introduce yourself"),
			"Wind readings    %d / 3\n%s" % [found,view.task],
			"Surveyor   /   Aetheris\n%d steps   ·   %d pins" % [d.steps,int(d.reward)]]
		draw_multiline_string(ThemeDB.fallback_font,Vector2(32,y+359),details[view.tab],HORIZONTAL_ALIGNMENT_LEFT,w-68,18,5,MILK)
	if wide:
		column = 0.0
		draw_set_transform(offset,0,Vector2.ONE*scale_ui)
		y += 22
	button("previous","‹   Previous",pad,y+496,(w-38)/2)
	button("next","Next   ›",w/2+3,y+496,(w-38)/2)

func pointer(id: int, pos: Vector2, phase: String, source: String) -> void:
	var local := (pos-offset)/scale_ui
	if phase == "down":
		for action in targets:
			if targets[action].has_point(local):
				var walking: bool = action in State.DIR and view.get("context") in ["field","study"]
				captured[id] = [action,view.revision,targets[action],walking]
				if walking:
					direction.emit(action,source,true)
				return
	elif captured.has(id):
		var hit: Array = captured[id]
		if hit[3]:
			if phase in ["up","cancel"] or not hit[2].has_point(local):
				captured.erase(id)
				direction.emit(hit[0],source,false)
		elif phase == "cancel" or not hit[2].has_point(local):
			captured.erase(id)
		elif phase == "up":
			captured.erase(id)
			chosen.emit(hit[0],source,hit[1])

func _gui_input(event: InputEvent) -> void:
	if imported and (event is InputEventMouseMotion or event is InputEventScreenTouch or event is InputEventMouseButton):
		last_pointer = Time.get_ticks_msec()
		if not show_controls and (not event is InputEventMouseMotion or (event.position.y > size.y*0.88 and event.relative.length_squared()>0)):
			show_controls = true
			queue_redraw()
	if event is InputEventScreenTouch:
		pointer(event.index,event.position,"cancel" if event.canceled else ("down" if event.pressed else "up"),"touch")
	elif event is InputEventScreenDrag:
		pointer(event.index,event.position,"move","touch")
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		pointer(-1,event.position,"down" if event.pressed else "up","mouse")
	elif event is InputEventMouseMotion:
		pointer(-1,event.position,"move","mouse")
