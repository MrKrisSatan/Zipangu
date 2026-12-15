extends "res://ui/panel.gd"
## Ephemeral enrolment draft. Only the final confirmation reaches the store.
signal enrol(name: String, gender: String, source: String)
const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const OPTIONS := ["Start","Name","Gender","Confirm"]
var step := 0
var draft := ""
var gender := 0
var cursor := 0
var upper := true
var hint := ""

func _ready() -> void:
	view = {"revision":0}
	chosen.connect(touch)
	resized.connect(queue_redraw)

func touch(action: String, source: String, rev: int) -> void:
	if rev == view.revision:
		activate(action,source)

func navigate(action: String, source: String) -> void:
	if action in State.DIR:
		var direction: Vector2i = State.DIR[action]
		if step == 1:
			cursor = posmod(cursor+direction.x+direction.y*8,32)
		elif step == 2:
			cursor = posmod(cursor+direction.x+direction.y,State.GENDERS.size())
		elif step == 3:
			cursor = 1-cursor
		queue_redraw()
	elif action == "confirm":
		if step == 1:
			activate(key_for(cursor),source)
		elif step == 2:
			activate("gender"+str(cursor),source)
		else:
			activate("edit" if cursor == 1 else "next",source)
	elif action == "back":
		activate("erase" if step == 1 and draft != "" else "back",source)
	elif action == "pause" and step == 1:
		activate("next",source)

func type_key(event: InputEventKey) -> void:
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_BACKSPACE:
			activate("erase","keyboard")
		KEY_ENTER,KEY_KP_ENTER:
			activate("next","keyboard")
		KEY_ESCAPE:
			activate("back","keyboard")
		_:
			if event.unicode >= 32 and not event.ctrl_pressed and not event.alt_pressed:
				activate("type"+String.chr(event.unicode),"keyboard")

func key_for(index: int) -> String:
	if index < 26:
		return "type"+(LETTERS[index] if upper else LETTERS[index].to_lower())
	return ["type-","type'","type ","case","erase","next"][index-26]

func activate(action: String, source: String) -> void:
	hint = ""
	if action == "back" or action == "edit":
		step = 1 if action == "edit" else maxi(0,step-1)
		cursor = gender if step == 2 else 0
	elif step == 0 and action == "next":
		step = 1
	elif step == 1:
		if action == "next":
			draft = draft.strip_edges()
			if State.valid_name(draft):
				step = 2
				cursor = gender
			else:
				hint = "Please enter a name."
		elif action == "erase":
			draft = draft.left(maxi(0,draft.length()-1))
			upper = draft.is_empty()
		elif action == "case":
			upper = not upper
		elif action.begins_with("type"):
			if draft.length() < 14:
				draft += action.substr(4)
				upper = false
			else:
				hint = "Up to 14 characters."
	elif step == 2 and action in ["gender0","gender1"]:
		gender = action.substr(6).to_int()
		cursor = 0
		step = 3
	elif step == 3 and action == "next":
		enrol.emit(draft,State.GENDERS[gender],source)
		return
	view.revision += 1
	captured.clear()
	queue_redraw()

func professor() -> void:
	# Original pixel portrait, one palette for coat, book, spectacles and face.
	var palette := {"#":"20304b","h":"4a3750","H":"815570","L":"e69b72","s":"ffc99c",
		"w":"fff8de","c":"c5d6dc","g":"66c4b1","d":"338988","y":"ffca60","r":"d75551"}
	var rows := [
		"          #######          ",
		"        ##HHHHHHH##        ",
		"      ##HHHHHHHHHHh##      ",
		"     #HHHHHHHHHHHhhh#      ",
		"    #HHHHHhhHHHHhhhhh#     ",
		"    #HHHHhsshhhhhhhhhh#    ",
		"   #HHHhsssssLhhhhhhhh#    ",
		"   #HHhssssssssLLhhhhh#    ",
		"   #Hhsshhhssssshhhshh#    ",
		"   #hsssssssssssssssshh#   ",
		"   #h######ss######ssh#    ",
		"  #sh#wssw####wssw#hhss#   ",
		"  #ss#s##s#ss#s##s#ssLs#   ",
		"  #Ls#s##s#ss#s##s#ssL#    ",
		"   #Ls####sLLs####ssL#     ",
		"    #LsssssssssssssL#      ",
		"     #Lssss###ssssL#       ",
		"      ##LsssssssLL#        ",
		"       h##LLLLL##hh#       ",
		"      #hw#LsssL#w#hh#      ",
		"     ##ww#sssss#ww###      ",
		"   ##wwwcw#ggg#wcwww##     ",
		"  #wwwwwcw#gyg#wcwwwww#    ",
		" #wwwwwcww#gdg#wwcwwwww#   ",
		" #wwwwwcww#gdg#wwcww#ww#   ",
		" #ww#wwwcw#gdg#wcww#rr##   ",
		" #ww#wwwww#gdg#www#rrrr#   ",
		" #ww#wwwww#gdg#ww#ryrrr#   ",
		" #wc#wwwww#gdg#w#rrrrr##   ",
		" #cw#wwwww#gdgw#rrrsss##   ",
		" #cw#wwwww#gdg#rrrssss##   ",
		" #cw#wwwww#gdg#rrrLLL#w#   ",
		" #cw#wwwww#gdg#rrr#wwww#   "]
	for y in rows.size():
		for x in rows[y].length():
			var ch: String = rows[y][x]
			if palette.has(ch):
				draw_rect(Rect2(36+x*8,74+y*8,8.1,8.1),Color(palette[ch]))

func _draw() -> void:
	targets.clear()
	scale_ui = minf(size.x/800.0,size.y/450.0)
	offset = (size-Vector2(800,450)*scale_ui)/2
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	draw_set_transform(offset,0,Vector2.ONE*scale_ui)
	for i in 18:
		draw_rect(Rect2(0,i*25,800,25),Color("599ebc").lerp(Color("ffe0aa"),i/17.0))
	draw_circle(Vector2(146,172),118,Color("fff3c4"))
	for i in 5:
		var p := Vector2(65+i*180,126+50*(i%3))
		box(Rect2(p,Vector2(108,13)),Color("fff5d7"))
		box(Rect2(p+Vector2(28,-13),Vector2(49,22)),Color("fff5d7"))
	for i in 9:
		draw_colored_polygon(PackedVector2Array([Vector2(i*112-134,336),Vector2(i*112,238+34*(i%2)),Vector2(i*112+134,336)]), Color("539398"))
	draw_rect(Rect2(0,330,800,120),Color("286070"))
	professor()
	box(Rect2(19,331,250,94),NAVY)
	label(Vector2(19,368),"Professor Aster",23,MILK,250,HORIZONTAL_ALIGNMENT_CENTER)
	label(Vector2(19,397),"AETHERIS  /  ACADEMY",14,MINT,250,HORIZONTAL_ALIGNMENT_CENTER)
	box(Rect2(281,25,499,400),INK,18)
	label(Vector2(306,63),"ZIPANGU    /    AETHERIS ACADEMY",15,GOLD)
	draw_line(Vector2(306,79),Vector2(755,79),NAVY,2)
	match step:
		0:
			label(Vector2(306,126),"Welcome to Zipangu!",30)
			draw_multiline_string(ThemeDB.fallback_font,Vector2(306,168),"I’m Professor Aster. I study the winds that carry Pokémon between our islands.\n\nThat speck above the clouds? That’s your new school. Let’s get you ready for your first day.",HORIZONTAL_ALIGNMENT_LEFT,442,20,-1,MILK)
			button("next","Begin   ›",306,346,448,true,54)
			label(Vector2(306,329),"FIELD LAB    ·    LOCAL GRAPHICS" if imported else "FIELD LAB    ·    SYNTHETIC PREVIEW",12,MINT)
		1:
			label(Vector2(306,113),"What’s your name?",21)
			label(Vector2(306,153),draft+"_",24,MINT,432)
			for i in 32:
				var key := key_for(i)
				var title: String = key.substr(4) if i < 28 else ["␣","Aa","⌫","OK"][i-28]
				button(key,title,306+(i%8)*56,173+int(i/8.0)*55,51,i == cursor or (i == 31 and draft != ""))
		2:
			label(Vector2(306,120),"And your gender, %s?" % draft,21,MILK,445)
			for i in State.GENDERS.size():
				button("gender"+str(i),State.GENDERS[i],306,173+i*86,448,i==cursor,68)
		3:
			label(Vector2(306,121),draft,27,MINT,436)
			label(Vector2(306,154),State.GENDERS[gender],18)
			draw_multiline_string(ThemeDB.fallback_font,Vector2(306,198),"Your uniform is ready. Sora’s waiting by the garden path. If you fancy a change later, visit the shop under the striped awning.",HORIZONTAL_ALIGNMENT_LEFT,440,20,-1,MILK)
			button("edit","Edit",306,346,100,cursor==1,54)
			button("next","Enter the grounds   ›",418,346,336,cursor==0,54)
	if step in [1,2]:
		button("back","‹",710,38,48,false,40)
	if hint != "" or notice != "":
		box(Rect2(19,282,250,43),INK)
		label(Vector2(25,310),notice if notice != "" else hint,15,GOLD,237,HORIZONTAL_ALIGNMENT_CENTER)
