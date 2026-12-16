extends RefCounted
## Aetheris activities. Every paid choice and transfer runs on State's tentative copy.
const City = preload("res://core/city.gd")
const Trial = preload("res://core/practical.gd")
const Field = preload("res://core/expedition.gd")
const Plan = preload("res://core/interior_plan.gd")
const THEMES := {"ocean":"Ocean blue","sunset":"Sunset","forest":"Woodland","star":"Starlight"}
# Name, ink and seven rows of a miniature print, keyed by the issuing shop.
const PRINTS := {
	"picnic":["Field daisy","fff1aa",[8,42,28,119,28,42,8]],
	"bouquet":["Garden rose","ff8398",[28,62,42,28,8,24,8]],
	"department":["North star","ffe05d",[8,8,28,127,28,8,8]],
	"ribbons":["Prize ribbon","ff93db",[28,34,34,28,20,34,34]],
	"imports":["Ocean sail","8ee4ff",[8,12,14,15,8,127,62]],
	"vintage":["Vinyl single","ffac89",[28,62,119,107,119,62,28]],
	"furnishings":["A little nest","ffeb9a",[0,8,28,73,65,62,28]],
	"frames":["Maple leaf","ff966d",[8,42,28,127,62,8,8]],
	"pottery":["Drifting cloud","bdefff",[0,12,18,33,65,63,0]],
	"papercraft":["Folded crane","fff6de",[0,65,99,54,28,8,0]],
	"lamps":["Lantern night","ffb160",[8,28,62,42,62,28,8]],
	"evolution":["Cut crystal","bfbeff",[62,85,127,34,20,8,0]],
	"training_shop":["Victory flag","f67762",[64,124,126,124,64,64,64]],
	"gear_shop":["Signal tower","70f6ee",[8,42,42,8,28,20,34]],
	"camera":["First light","ffcc76",[8,42,0,28,62,127,0]],
	"maps":["Sky compass","c3f8bf",[8,28,28,42,42,65,0]],
	"pens":["Golden quill","ffe098",[7,15,29,26,20,32,64]],
	"music_shop":["Evening song","beaeff",[31,17,17,17,51,51,0]],
	"art_studio":["Fireworks","ffa4d0",[8,42,20,99,20,42,8]],
	"post":["First flight","a5ebff",[0,28,62,127,62,8,28]]
}
const DECOR_COST := 120
const PACK_COST := 200
const GROUPS := [
	["Academy & park","academy","park","garden"],
	["Student life","male_dorms","female_dorms","shopping"],
	["Training & care","battle","medical","entertainment"],
	["Civic & airport","research","administration","airport"]
]
const STOPS := {
	"academy":"Founders’ Hall, classrooms and clubs",
	"park":"Atlas flights and the fountain",
	"garden":"Sora’s survey and the outfit stall",
	"male_dorms":"Boys’ halls and West Residence",
	"female_dorms":"Girls’ halls and East Residence",
	"shopping":"Boutiques, supplies and cafés",
	"battle":"Stadium practical and rental matches",
	"medical":"Pokémon Centre and free recovery",
	"entertainment":"Leisure and performances",
	"research":"Observatory and research labs",
	"administration":"Civic services and offices",
	"airport":"Airfield and terminal"
}
const DRILLS := [
	["Which move leaves a wild Pokémon with at least 1 HP?","Weaken","Tackle",0],
	["What happens to the seventh partner you catch?","It runs away","It joins the PC",1],
	["Which attack has an advantage against a Flying opponent?","Vine Whip","Thunder Shock",1],
	["Where does Professor Aster offer the first free flight?","Celestial Park","South Airport",0],
	["Which patch on the wild trail has the strongest ordinary encounters?","East","West",0]
]
const RENTALS := ["bulbasaur","cyndaquil","totodile"]
const OPPONENTS := ["bellsprout","geodude","cyndaquil","pidgey","totodile","rattata"]

static func home(gender: String) -> String:
	return "female_room" if gender in ["Female","Girl"] else "male_room"

static func fresh() -> Dictionary:
	return {"prints":[],"poster":"","themes":[],"decor":"","purchases":0,"balls":0,"wins":[]}

static func ensure(d: Dictionary) -> void:
	if not d.has("campus"):
		d.campus = fresh()

static func cost(d: Dictionary) -> int:
	if not d.has("campus"):
		return 0
	return d.campus.themes.size()*DECOR_COST+int(d.campus.purchases)*PACK_COST

static func valid(d: Dictionary) -> bool:
	var place: String = d.get("district","garden")
	if not d.has("campus"):
		return City.Campus.info(place).is_empty()
	var c = d.campus
	if not c is Dictionary or c.size()!=7 or not d.has("profile") or not d.has("district"):
		return false
	if place in ["female_room","male_room"] and place != home(d.profile.gender):
		return false
	if not Trial.bounded(c.get("purchases"),15) or not Trial.bounded(c.get("balls"),int(c.purchases)):
		return false
	if not c.get("wins") is Array or not c.get("themes") is Array or c.themes.size()>THEMES.size():
		return false
	for id in c.themes:
		if id not in THEMES or c.themes.count(id)>1:
			return false
	if c.get("decor") != "" and c.get("decor") not in c.themes:
		return false
	if not c.get("prints") is Array or c.prints.size()>PRINTS.size():
		return false
	for id in c.prints:
		if id not in PRINTS or c.prints.count(id)>1:
			return false
	if c.get("poster")!="" and c.get("poster") not in c.prints:
		return false
	if c.wins.size()>City.NAMES.size():
		return false
	for key in c.wins:
		if not key is String or City.Campus.info(key).get("service") not in ["spar","battle"] or c.wins.count(key)>1:
			return false
	return true

static func indoor(place: String) -> bool:
	var info := City.Campus.info(place)
	return place=="hall" or (not info.is_empty() and info.kind!="street")

static func activity(place: String, pos: Vector2i) -> String:
	var info := City.Campus.info(place)
	if not info or info.kind == "street":
		return ""
	var fixture := Plan.nearby(place,pos)
	if info.kind=="bedroom":
		return {"wardrobe":"wardrobe","desk":"desk","bed":"rest","dorm_mate":"welcome"}.get(fixture,"room")
	if fixture=="visitor":
		return "welcome"
	return info.service

static func prompt(place: String, pos: Vector2i) -> String:
	var service := activity(place,pos)
	return {"room":"Room menu","desk":"Study desk","wardrobe":"Wardrobe","rest":"Rest",
		"welcome":"Talk","coat":"Storm coat","balls":"Poké Balls","class":"Lesson","identity":"Enrolment",
		"tram":"Tram map","battle":"Practical","spar":"Rental battle","study":"Quiz","shop":"Room décor",
		"heal":"Restore HP","pc":"Partner PC","cafe":"Take a break"}.get(service,"Explore")

static func start(d: Dictionary, page: String) -> Dictionary:
	var s := {"service":"campus","stage":"campus","origin":d.get("district","garden"),
		"page":page,"cursor":0,"note":"","index":0}
	if page=="map":
		s.index = 0
		s.parent = "map"
	if page=="study":
		s.index = int(s.origin.hash())%DRILLS.size()
	if page=="spar":
		s.opponent = OPPONENTS[int(s.origin.hash())%OPPONENTS.size()]
	s.cursor = view(s,d).options.find_custom(func(item): return item.enabled)
	return s

static func view(s: Dictionary, d: Dictionary) -> Dictionary:
	var info := City.Campus.info(s.origin)
	var v := s.duplicate(true)
	var c: Dictionary = d.get("campus",fresh())
	var a := []
	v.actors = []
	v.title = City.NAMES[s.origin].to_upper()
	v.heading = "Campus life"
	v.hint = "Aetheris   ·   Celestial Academy"
	v.text = info.get("text","")
	match s.page:
		"map","stops":
			v.heading = "Campus tram"
			v.hint = "Free service   ·   Back to cancel"
			v.title = "AETHERIS    /    CITY DIRECTORY"
			v.text = "Choose a district. The tram and connecting footpaths take you to its central plaza."
			v.focus = ""
			if s.page=="map":
				for i in GROUPS.size():
					a.append(Trial.option("group/"+str(i),GROUPS[i][0]))
				v.focus = GROUPS[s.cursor][1]
			else:
				for id in GROUPS[s.index].slice(1):
					a.append(Trial.option("visit/"+id,City.NAMES[id],STOPS[id]))
				if s.cursor<3:
					v.focus = GROUPS[s.index][s.cursor+1]
				a.append(Trial.option("back","All lines"))
			if v.focus!="":
				v.text = City.NAMES[v.focus]+"   ·   "+STOPS[v.focus]+"."
		"directory":
			v.heading = "Street directory"
			v.hint = "From left to right   ·   Choose a door"
			v.text = info.text
			var doors := City.gates(s.origin)
			var count := 2 if s.index==0 else 3
			for i in range(s.index,s.index+count):
				var venue := City.Campus.info(doors[Vector2i(City.Campus.DOORS[i],4)].name)
				a.append(Trial.option("door/"+str(i),str(i+1)+"   "+venue.name,venue.kind.capitalize()))
			if s.index==0:
				a.append(Trial.option("other","Doors 3 to 5"))
			a.append(Trial.option("back","Close" if s.index==0 else "Doors 1 and 2"))
		"room","desk":
			v.heading = "My room"
			v.text = "Welcome, %s! Choose a house or go exploring. The south door leads to the residence. Map opens the tram." % d.profile.name
			if d.has("identity"):
				v.text = "%s House   ·   %d rental courts won. Visit Founders’ Hall in North Academy for your partner or classes." % [d.identity.house.capitalize(),c.wins.size()]
				a.append(Trial.option("map","Campus tram","Choose a destination"))
			else:
				a.append(Trial.option("admission","Academy enrolment","House, background and goal"))
			a.append(Trial.option("closet","Wardrobe & décor","Change clothes or room theme"))
			a.append(Trial.option("sleep","Rest","Recover the team for free"))
			a.append(Trial.option("back","Close"))
		"closet","wardrobe":
			v.heading = "Wardrobe"
			v.text = "Change your outfit and headwear here. Pick up room themes in the shopping district."
			a.append(Trial.option("change","Change clothes","Cycle owned outfits"))
			a.append(Trial.option("decorate","Change décor",THEMES.get(c.decor,"Academy colours")))
			a.append(Trial.option("poster","Wall print   %d / %d" % [c.prints.size(),PRINTS.size()],PRINTS[c.poster][0] if c.poster!="" else "Collect free shop prints",not c.prints.is_empty()))
			a.append(Trial.option("back","Close"))
		"shop":
			v.heading = "Campus keepsakes"
			v.hint = "Wall prints   %d / %d" % [c.prints.size(),PRINTS.size()]
			var owned: bool = s.origin in c.prints
			a.append(Trial.option("collect",PRINTS[s.origin][0],"Collected" if owned else "Free print   ·   Hang in my room",not owned))
			a.append(Trial.option("themes","Room themes","Browse four colours"))
			a.append(Trial.option("back","Leave"))
		"themes","balls":
			v.heading = "Room décor" if s.page=="themes" else "Trainer supplies"
			v.hint = "Wallet   ₽%d" % d.profile.funds
			if s.page=="themes":
				for i in 2:
					var id: String = THEMES.keys()[(s.index+i)%4]
					var owned: bool = id in c.themes
					a.append(Trial.option("offer/"+id,THEMES[id],"Owned" if owned else "Room theme   ·   ₽120",not owned and d.profile.funds>=DECOR_COST))
				a.append(Trial.option("more","Other colours"))
			else:
				a.append(Trial.option("offer/ball","Poké Ball","One ball   ·   ₽200",d.profile.funds>=PACK_COST))
			a.append(Trial.option("back","Leave"))
		"quote":
			v.heading = "Confirm purchase"
			var price := PACK_COST if s.item=="ball" else DECOR_COST
			var item: String = "a Poké Ball" if s.item=="ball" else "the "+THEMES[s.item]+" room theme"
			v.text = "Buy %s for ₽%d? You’ll have ₽%d left." % [item,price,d.profile.funds-price]
			a.append(Trial.option("pay","Buy","Confirm payment",d.profile.funds>=price))
			a.append(Trial.option("back","Cancel"))
		"study":
			var quiz: Array = DRILLS[s.index]
			v.heading = "Study session"
			v.text = quiz[0]
			for i in 2:
				a.append(Trial.option("answer/"+str(i),quiz[i+1]))
			a.append(Trial.option("back","Close book"))
		"spar":
			v.heading = "Rental battle"
			v.text = "Choose a loan partner to face %s. Watch for a heavy hit every third turn. Your own team rests." % Field.label(s.opponent)
			v.hint = "Free   ·   "+("Court won" if s.origin in c.wins else "Practice court")
			v.actors = [s.opponent]
			for id in RENTALS:
				a.append(Trial.option("rent/"+id,Field.label(id),Field.TYPES[id]+"   ·   Lv. 8"))
			a.append(Trial.option("back","Leave"))
		"match":
			var b: Dictionary = s.duel
			v.heading = "Rental battle"
			v.hint = "Heavy hit incoming!" if b.turn%3==0 else "Turn "+str(b.turn)
			if b.result=="":
				var prefix := "rally/%d/" % b.turn
				a.append(Trial.option(prefix+"strike",Field.MOVES[b.hero.type],b.hero.type+" attack"))
				a.append(Trial.option(prefix+"guard","Brace","Block and counter a heavy hit"))
				a.append(Trial.option(prefix+"leave","Concede"))
			else:
				a.append(Trial.option("back","Return rentals"))
		"done":
			v.heading = "Campus life"
			a.append(Trial.option("back","Continue"))
	if s.note!="":
		v.text = s.note
	v.options = a
	return v

static func rally(s: Dictionary, d: Dictionary, move: String) -> void:
	var b: Dictionary = s.duel
	var heavy: bool = b.turn%3==0
	if move=="leave":
		b.result = "ran"
		s.note = "Match conceded. Both loan partners are safe."
		return
	var guard := move=="guard"
	var damage := (12 if heavy else 0) if guard else Field.power(b.hero,b.foe)
	b.foe.hp = maxi(0,b.foe.hp-damage)
	if b.foe.hp==0:
		b.result = "won"
		ensure(d)
		if s.origin not in d.campus.wins:
			d.campus.wins.append(s.origin)
		s.note = "Court won! %s returns to the club. You’ve won on %d courts." % [b.hero.name,d.campus.wins.size()]
		return
	var hit := (0 if heavy else 2) if guard else (17 if heavy else 6)
	b.hero.hp = maxi(0,b.hero.hp-hit)
	b.effect = "hit" if damage else ""
	s.note = "%s dealt %d damage and took %d." % [b.hero.name,damage,hit]
	if b.hero.hp==0:
		b.result = "lost"
		s.note = "The club wins this round. Try a different partner or brace on turn three."
	b.turn += 1

static func rest(d: Dictionary) -> void:
	if d.has("party"):
		Trial.heal(d.party)
		Field.rest(d)

static func navigate(s: Dictionary, action: String, d: Dictionary, outfits: Array) -> String:
	if s.origin != d.get("district","garden"):
		return "invalid"
	var items: Array = view(s,d).options
	if action in ["left","up","previous","right","down","next"]:
		var delta := -1 if action in ["left","up","previous"] else 1
		for i in items.size():
			s.cursor = posmod(s.cursor+delta,items.size())
			if items[s.cursor].enabled:
				break
		return "ok"
	if action.begins_with("locate/") and s.page in ["map","stops"]:
		var stop := action.get_slice("/",1)
		if stop not in STOPS:
			return "invalid"
		for i in GROUPS.size():
			if stop in GROUPS[i]:
				s.page = "stops"
				s.index = i
				s.cursor = GROUPS[i].find(stop)-1
				return "ok"
	if action=="back" and s.page=="map":
		s.clear()
		return "ok"
	if not items.any(func(item): return item.id==action and item.enabled):
		return "invalid"
	var key := action.get_slice("/",1)
	s.cursor = 0
	s.note = ""
	match action.get_slice("/",0):
		"back":
			if s.page=="directory" and s.index==2:
				s.index = 0
			elif s.page=="quote":
				s.page = "balls" if s.item=="ball" else "themes"
			elif s.page=="themes":
				s.page = "shop"
			elif s.page=="stops":
				s.page = "map"
				s.cursor = s.index
				return "ok"
			else:
				s.clear()
				return "ok"
		"admission":
			s.clear()
			return "admission"
		"map":
			s.assign(start(d,"map"))
		"group":
			s.index = int(key)
			s.page = "stops"
		"other":
			s.index = 2
		"door":
			d.x = City.Campus.DOORS[int(key)]
			d.y = 4
			s.clear()
			return "ok"
		"visit":
			d.district = key
			d.x = 8
			d.y = 6
			s.clear()
			return "ok"
		"sleep":
			rest(d)
			s.note = "You and your partners feel rested."
		"closet":
			s.page = "closet"
		"change":
			d.profile.outfit = outfits[(outfits.find(d.profile.outfit)+1)%outfits.size()]
			s.note = "Wearing your "+d.profile.outfit.replace("_"," ")+" with matching headwear."
		"decorate":
			ensure(d)
			var set_list: Array = [""]+d.campus.themes
			d.campus.decor = set_list[(set_list.find(d.campus.decor)+1)%set_list.size()]
			s.note = "Try a shop on Market Street to collect room themes." if set_list.size()==1 else "Room theme   ·   "+THEMES.get(d.campus.decor,"Academy colours")
			s.cursor = 1
			return "ok"
		"collect":
			d.campus.prints.append(s.origin)
			d.campus.poster = s.origin
			s.note = PRINTS[s.origin][0]+" is on your bedroom wall. Change the print at your wardrobe."
		"poster":
			var posters: Array = [""]+d.campus.prints
			d.campus.poster = posters[(posters.find(d.campus.poster)+1)%posters.size()]
			s.note = "Displayed   ·   "+(PRINTS[d.campus.poster][0] if d.campus.poster!="" else "Academy crest")
			s.cursor = 2
			return "ok"
		"themes":
			s.page = "themes"
		"more":
			s.index = 2-s.index
		"offer":
			s.item = key
			s.page = "quote"
		"pay":
			ensure(d)
			if s.item=="ball":
				d.campus.purchases += 1
				d.campus.balls += 1
				d.profile.funds -= PACK_COST
				s.note = "One Poké Ball added to your Bag. Campus supplies cannot be resold."
			else:
				d.campus.themes.append(s.item)
				d.campus.decor = s.item
				d.profile.funds -= DECOR_COST
				s.note = THEMES[s.item]+" is ready in your room. Use your wardrobe to swap themes."
			s.page = "done"
		"answer":
			s.note = "Correct! You’re ready to try it in the field." if int(key)==DRILLS[s.index][3] else "Try again. "+DRILLS[s.index][0]
			if int(key)==DRILLS[s.index][3]:
				s.page = "done"
		"rent":
			s.page = "match"
			s.duel = {"kind":"flying","turn":1,"effect":"","result":"","hero":Field.unit(key,8),"foe":Field.unit(s.opponent,8)}
			s.note = "Go, "+s.duel.hero.name+"!"
		"rally":
			rally(s,d,action.get_slice("/",2))
	s.cursor = view(s,d).options.find_custom(func(item): return item.enabled)
	return "ok"
