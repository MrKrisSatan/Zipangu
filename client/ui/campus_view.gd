extends RefCounted
## Compact diagram, also used when the Pokégear is on a separate surface.
const City = preload("res://core/city.gd")
const STOPS := {
	"male_dorms":[85,65,"West dorms"],"academy":[240,65,"Academy"],"female_dorms":[395,65,"East dorms"],
	"battle":[85,109,"Stadium"],"park":[240,109,"Park"],"shopping":[395,109,"Market"],
	"medical":[85,153,"Centre"],"airport":[240,153,"Airport"],"entertainment":[395,153,"Arcade"],
	"research":[85,197,"Observatory"],"garden":[240,197,"Garden"],"administration":[395,197,"Civic Terrace"]
}
const NIGHT := Color("1c3549")
const JADE := Color("245461")
const LINEN := Color("f7e9ca")

static func draw(p, s: Dictionary) -> void:
	p.draw_rect(Rect2(0,0,480,244),JADE)
	for x in 24:
		for y in 12:
			p.draw_rect(Rect2(x*20,8+y*20,2,2),Color("366876"))
	if s.has("focus"):
		if s.page=="map":
			p.button("back","Close",371,8,96,false,31)
		for row in STOPS.values():
			var pos := Vector2(row[0],row[1])
			if row[0]<395:
				p.draw_line(pos,pos+Vector2(155,0),Color("7bbbad"),5)
			if row[1]<197:
				p.draw_line(pos,pos+Vector2(0,44),Color("7bbbad"),5)
		for id in STOPS:
			var row: Array = STOPS[id]
			var at := Vector2(row[0],row[1])
			p.targets["locate/"+id] = Rect2(at-Vector2(68,17),Vector2(136,34))
			var active: bool = id==s.focus
			var here: bool = id==City.Campus.info(s.origin).get("district",s.origin)
			p.box(Rect2(at-Vector2(68,17),Vector2(136,34)),p.GOLD if active else NIGHT,10)
			if here:
				p.draw_circle(at-Vector2(59,0),4,JADE if active else p.MINT)
			p.label(at+Vector2(-63,5),row[2],15,NIGHT if active else LINEN,126,HORIZONTAL_ALIGNMENT_CENTER)
		return
	# A wood-framed counter sign, suspended from the ceiling.
	for x in [104,372]:
		p.draw_rect(Rect2(x,0,4,98),NIGHT)
		p.draw_rect(Rect2(x,0,2,98),Color("edb968"))
	p.box(Rect2(50,68,380,141),NIGHT,13)
	p.box(Rect2(53,71,374,133),Color("a45d45"),11)
	p.box(Rect2(60,78,360,119),LINEN,8)
	for x in [78,402]:
		p.draw_circle(Vector2(x,94),4,Color("bd7c50"))
	p.label(Vector2(76,113),"C E L E S T I A L    •    A C A D E M Y",13,Color("96563d"),328,HORIZONTAL_ALIGNMENT_CENTER)
	p.label(Vector2(66,149),City.NAMES[s.origin],21,NIGHT,348,HORIZONTAL_ALIGNMENT_CENTER)
	p.label(Vector2(66,178),s.heading,15,JADE,348,HORIZONTAL_ALIGNMENT_CENTER)
