extends SceneTree
const Market = preload("res://core/market.gd")
var checks := 0
var failed := 0

func check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(reason)

func trainer(funds := 3000) -> Dictionary:
	return {"district":"kanto","journey":{"market":Market.fresh()},"profile":{"funds":funds}}

func scene() -> Dictionary:
	return {"stage":"market","cursor":0}

func _initialize() -> void:
	check(Market.price(100,true) == 220 and Market.price(100,false) == 180,"neutral ask and bid")
	check(Market.price(50,true) == 440 and Market.price(0,true) == 660,"depletion")
	check(Market.price(125,true) == 110 and Market.price(150,false) == 90,"oversupply floor")
	check(Market.total(100,5) == 1146 and Market.total(95,-5) == -934,"marginal rounding")
	check(Market.total(100,50) > 50*220,"50-unit price changes within order")
	for n in range(1,101):
		check(Market.total(100,n)+Market.total(100-n,-n) >= 40*n,"no profitable round trip")
		check(Market.price(100-n,true) > Market.price(101-n,true),"price monotonicity")
	buy_sell()
	blocked()
	factions()
	malformed()
	print("Market checks: ",checks,", failures: ",failed)
	quit(1 if failed else 0)

func buy_sell() -> void:
	var d := trainer()
	var s := scene()
	var m: Dictionary = d.journey.market
	var v := Market.view(s,d)
	check(v.options.size() == 4 and not v.options[1].enabled,"sell disabled without stock")
	check(Market.navigate(s,"down",d) and s.cursor == 2,"skip disabled option")
	check(Market.navigate(s,"up",d) and s.cursor == 0,"cursor returns")
	check(Market.navigate(s,"buy",d) and Market.navigate(s,"lot/5/0",d),"five ball quote")
	check(Market.view(s,d).text.contains("1146") and d == trainer(),"preview only")
	var stale := s.duplicate(true)
	check(Market.navigate(s,"trade/5/0",d),"complete purchase")
	check(m.stock == 95 and m.balls == 5 and m.cash == 6146 and d.profile.funds == 1854,"buy conservation")
	check(Market.valid(m) and Market.balance(m) == -1146,"durable wallet delta")
	check(not Market.navigate(stale,"trade/5/0",d) and not Market.navigate(s,"trade/5/0",d),"stale and duplicate rejected")
	check(Market.view(stale,d).text.contains("changed"),"stale quote explanation")
	check(Market.navigate(stale,"back",d) and stale.page == "buy","review current quote")
	check(Market.navigate(s,"sell",d) and Market.navigate(s,"lot/-5/1",d),"sale preview")
	check(Market.navigate(s,"trade/-5/1",d),"complete sale")
	check(m.stock == 100 and m.balls == 0 and m.cash == 5212 and d.profile.funds == 2788,"sell conservation")
	check(Market.valid(m) and Market.balance(m) == -212,"ledger")
	var loaded: Dictionary = JSON.parse_string(JSON.stringify(m))
	check(Market.valid(loaded),"JSON ledger")
	Market.normalise(loaded)
	check(loaded == m and typeof(loaded.trades[0]) == TYPE_INT,"integer restoration")
	check(Market.navigate(s,"back",d) and s.is_empty(),"close stall")

func blocked() -> void:
	var d := trainer(600)
	var s := scene()
	check(not Market.navigate(s,"sell",d),"sell without stock")
	check(Market.navigate(s,"buy",d) and not Market.navigate(s,"lot/5/0",d),"unaffordable")
	check(Market.navigate(s,"lot/1/0",d) and Market.navigate(s,"back",d),"cancel quote")
	check(d == trainer(600),"no debit after cancelling")
	check(Market.navigate(s,"lot/1/0",d),"repeat quote")
	d.profile.funds = 500
	check(not Market.navigate(s,"trade/1/0",d) and d == trainer(500),"wallet changed")
	d.district = "johto"
	check(not Market.navigate(s,"back",d),"remote market unavailable")
	var m := Market.fresh()
	m.balls = 2
	m.cash = 40
	m.stock = 0
	check(Market.blocked(m,3000,-1,-180) == "Till too low","cash constraint")
	check(Market.blocked(m,3000,1,220) == "Not enough stock","stock constraint")

func factions() -> void:
	for branch in Market.DELTAS:
		var d := trainer()
		var s := scene()
		var m: Dictionary = d.journey.market
		check(Market.navigate(s,"invoice",d) and Market.navigate(s,"case/"+branch,d),"inspect invoice")
		check(Market.navigate(s,"back",d) and d == trainer(),"no implicit reputation")
		check(Market.navigate(s,"case/"+branch,d) and Market.navigate(s,"give/"+branch,d),"commit one decision")
		check(Market.valid(m) and Market.standing(m) == Market.DELTAS[branch],"authorised reputation delta")
		check(s.cursor == 2 and Market.view(s,d).options[2].id == "back","only review available")
		for other in Market.DELTAS:
			check(not Market.navigate(s,"case/"+other,d) and not Market.navigate(s,"give/"+other,d),"no second decision")
		check(Market.navigate(s,"back",d) and Market.navigate(s,"buy",d),"neutral services preserved")

func malformed() -> void:
	for field in ["branch","trades","stock","cash","balls"]:
		var bad := Market.fresh()
		bad[field] = null
		check(not Market.valid(bad),"malformed "+field)
	for ledger in [[null],[true],[2.5],[-1,1],[10,10],[1,-1],["1"]]:
		var bad := Market.fresh()
		bad.trades = ledger
		check(not Market.valid(bad),"illegal trade or balance mismatch")
	var altered := Market.fresh()
	altered.branch = "unknown"
	check(not Market.valid(altered),"invalid branch")
