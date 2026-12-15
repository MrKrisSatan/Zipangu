extends RefCounted
## Pallet's Poké Ball stall. All writes target State's tentative save copy.
const Trial = preload("res://core/practical.gd")
const TARGET := 100
const REFERENCE := 200
const FLOAT_CASH := 5000
const WALLET := 3000
const LOTS := [1,5,10]
const DELTAS := {
	"expose_smuggling":{"police":15,"rocket":-20,"rangers":5,"league":5,"prism":-5},
	"covert_rocket_assignment":{"police":-20,"rocket":15,"rangers":-5,"league":-5,"prism":5}
}

static func fresh() -> Dictionary:
	return {"stock":TARGET,"cash":FLOAT_CASH,"balls":0,"trades":[],"branch":""}

static func balance(m: Dictionary) -> int:
	return FLOAT_CASH-int(m.cash)

# Pallet's geography and demand factors start at parity. At this target the
# scarcity term is exactly 200 basis points per missing unit, with no fractions.
static func price(stock: int, buy: bool) -> int:
	var scarcity := clampi(10000+200*(TARGET-stock),5000,30000)
	var scaled := REFERENCE*scarcity*(11000 if buy else 9000)
	@warning_ignore("integer_division")
	return (scaled+(99999999 if buy else 0))/100000000

static func total(stock: int, quantity: int) -> int:
	var cost := 0
	for i in absi(quantity):
		cost += price(stock-i,true) if quantity > 0 else -price(stock+i+1,false)
	return cost

static func normalise(m: Dictionary) -> void:
	if m.has("used"):
		m.used = int(m.used)
	for key in ["cash","balls","stock"]:
		m[key] = int(m[key])
	for i in m.trades.size():
		m.trades[i] = int(m.trades[i])

static func valid(m: Variant) -> bool:
	if not m is Dictionary or m.size() != 5+int(m.has("used")) or not Trial.bounded(m.get("used",0),TARGET) or not m.get("branch") is String:
		return false
	if m.branch != "" and not DELTAS.has(m.branch):
		return false
	if not Trial.bounded(m.get("stock"),TARGET) or not Trial.bounded(m.get("balls"),TARGET):
		return false
	if not Trial.bounded(m.get("cash"),FLOAT_CASH+WALLET) or m.balls+m.stock+m.get("used",0) != TARGET:
		return false
	# Each completed pair costs at least ₽40 and each held unit at least ₽220.
	# With no external ball supply or earned money this bounds the entire ledger.
	if not m.get("trades") is Array or m.trades.size() > 150:
		return false
	var stock := TARGET
	var cash := FLOAT_CASH
	for q in m.trades:
		if typeof(q) not in [TYPE_INT,TYPE_FLOAT] or not Trial.bounded(absf(q),10):
			return false
		if absi(int(q)) not in LOTS or stock-q < 0 or stock-q > TARGET:
			return false
		cash += total(stock,int(q))
		if cash < FLOAT_CASH or cash > FLOAT_CASH+WALLET:
			return false
		stock -= int(q)
	return stock == m.stock and cash == m.cash

static func standing(m: Dictionary) -> Dictionary:
	return DELTAS.get(m.branch,{"police":0,"rocket":0,"rangers":0,"league":0,"prism":0}).duplicate()

static func blocked(m: Dictionary, funds: int, q: int, cost: int) -> String:
	if q > m.stock:
		return "Not enough stock"
	if -q > m.balls:
		return "Not enough in Bag"
	if cost > funds:
		return "Not enough money"
	if -cost > m.cash:
		return "Till too low"
	return ""

static func quote(m: Dictionary, funds: int, q: int) -> Dictionary:
	return {"rev":m.trades.size(),"q":q,"stock":m.stock,"cash":m.cash,"funds":funds,
		"balls":m.balls,"cost":total(m.stock,q)}

static func view(s: Dictionary, d: Dictionary) -> Dictionary:
	var m: Dictionary = d.journey.market
	var funds: int = d.profile.funds
	var page: String = s.get("page","shop")
	var ask := price(m.stock,true)
	var bid := price(m.stock+1,false)
	var v := {"stage":"market","cursor":s.cursor,"page":page,"service":"pallet_market",
		"title":"PALLET TOWN    /    HARBOUR MARKET","heading":"Harbour market","actors":[],
		"hint":"Poké Balls   ·   Bag ×%d    Stock ×%d" % [m.balls,m.stock],
		"text":"Buying a Poké Ball pushes the next price up. Selling one brings it back down.",
		"stock":m.stock,"cash":m.cash,"funds":funds,"balls":m.balls,"ask":ask,"bid":bid,
		"branch":m.branch,"standing":standing(m),"options":[]}
	var a: Array = v.options
	match page:
		"shop":
			if s.has("receipt"):
				v.text = s.receipt
			for q in [1,-1]:
				var cost := total(m.stock,q)
				var reason := blocked(m,funds,q,cost)
				a.append(Trial.option("buy" if q > 0 else "sell","Buy Poké Balls" if q > 0 else "Sell Poké Balls",
					reason if reason else "Next unit   ₽%d" % absi(cost),reason == ""))
			a.append(Trial.option("invoice","A disputed invoice","Optional investigation" if m.branch == "" else "Review your decision"))
		"buy","sell":
			var verb := page.capitalize()
			v.heading = verb+" Poké Balls"
			v.text = "Each unit has its own price. Choose a quantity to check the full quote before you trade."
			for n in LOTS:
				var q: int = n if page == "buy" else -n
				var cost := total(m.stock,q)
				var reason := blocked(m,funds,q,cost)
				a.append(Trial.option("lot/%d/%d" % [q,m.trades.size()],"%s ×%d   ·   ₽%d" % [verb,n,absi(cost)],
					reason if reason else "Review quote",reason == ""))
		"quote":
			var q: int = s.quote.q
			var cost: int = s.quote.cost
			var current := quote(m,funds,q)
			var reason := blocked(m,funds,q,current.cost)
			var verb := "Buy" if q > 0 else "Sell"
			v.heading = "Confirm trade"
			var next := price(m.stock-q+int(q<0),q>0)
			v.text = "%s %d for ₽%d. Average ₽%.1f each. Next %s price after this trade is ₽%d." % [
				verb,absi(q),absi(cost),absf(float(cost)/q),verb.to_lower(),next]
			if s.quote != current:
				reason = "Quote expired"
				v.text = "The market has changed. Go back to check the latest prices."
			a.append(Trial.option("trade/%d/%d" % [q,s.quote.rev],"%s ×%d   ·   ₽%d" % [verb,absi(q),absi(cost)],
				reason if reason else "Money left   ₽%d" % (funds-cost),reason == ""))
		"invoice","commitment":
			v.title = "PALLET TOWN    /    A DISPUTED INVOICE"
			v.heading = "A disputed invoice"
			v.hint = "Optional   ·   No travel restrictions"
			if m.branch != "":
				var police: bool = m.branch == "expose_smuggling"
				v.text = "The Police kept the invoice. Rocket withdrew its offer." if police else "Rocket kept the invoice. The Police can no longer use it."
				a.append(Trial.option("locked","Police" if police else "Rocket","Invoice already handed over",false))
				a.append(Trial.option("closed","Rocket" if police else "Police","Closed by your decision",false))
			elif page == "invoice":
				v.text = "A merchant shows you two relief bills for the same crate. The Police and Rocket both want the original."
				a.append(Trial.option("case/expose_smuggling","Show the Police","Review the consequences"))
				a.append(Trial.option("case/covert_rocket_assignment","Tell Rocket","Review the consequences"))
			else:
				var police: bool = s.case_id == "expose_smuggling"
				v.heading = "Hand over invoice?"
				v.hint = "Permanent   ·   Other offer closes"
				v.text = "Police +15, Rocket −20, Rangers +5, League +5, Prism −5. This closes Rocket’s offer." if police else "Rocket +15, Police −20, Rangers −5, League −5, Prism +5. This closes the Police offer."
				a.append(Trial.option("give/"+s.case_id,"Give to Police" if police else "Give to Rocket","Confirm permanent decision"))
	a.append(Trial.option("back","Close" if page == "shop" else "Back"))
	return v

static func navigate(s: Dictionary, action: String, d: Dictionary) -> bool:
	if s.get("stage") != "market" or d.get("district") != "kanto" or not d.has("journey"):
		return false
	var m: Dictionary = d.journey.market
	var items: Array = view(s,d).options
	if action in ["left","up","previous","right","down","next"]:
		var delta := -1 if action in ["left","up","previous"] else 1
		for i in items.size():
			s.cursor = posmod(s.cursor+delta,items.size())
			if items[s.cursor].enabled:
				break
		return true
	if not items.any(func(item): return item.id == action and item.enabled):
		return false
	var page: String = s.get("page","shop")
	var key := action.get_slice("/",1)
	s.cursor = 0
	s.erase("receipt")
	match action.get_slice("/",0):
		"back":
			if page == "shop":
				s.clear()
				return true
			if page == "quote":
				s.page = "buy" if s.quote.q > 0 else "sell"
				s.erase("quote")
			elif page == "commitment":
				s.page = "invoice"
				s.erase("case_id")
			else:
				s.page = "shop"
		"buy","sell","invoice":
			s.page = action
		"lot":
			s.page = "quote"
			s.quote = quote(m,d.profile.funds,int(key))
		"trade":
			var q: int = s.quote.q
			var cost: int = s.quote.cost
			m.trades.append(q)
			m.stock -= q
			m.balls += q
			m.cash += cost
			d.profile.funds -= cost
			s.receipt = "%s ×%d for ₽%d. Your Bag now holds %d Poké Balls." % ["Bought" if q > 0 else "Sold",absi(q),absi(cost),m.balls]
			s.erase("quote")
			s.page = "shop"
		"case":
			s.case_id = key
			s.page = "commitment"
		"give":
			m.branch = key
			s.erase("case_id")
			s.page = "invoice"
	var options: Array = view(s,d).options
	s.cursor = options.find_custom(func(item): return item.enabled)
	return true
