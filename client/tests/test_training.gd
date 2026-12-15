extends SceneTree
const T = preload("res://core/training.gd")
const R = preload("res://core/roster.gd")
var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	for origin in T.PATHS:
		test_path(origin)
	print("Training checks: ",checks,", failures: ",failures)
	quit(1 if failures else 0)

func test_path(origin: String) -> void:
	var d := {"identity":{"house":"victini","background":"ordinary_student","aim":origin},
		"party":{"starter":"riolu","practical":"lost","hp":8},
		"journey":{"visits":{"johto":{}},"roster":R.fresh()},"district":"johto"}
	check(T.record(d),"first discovery")
	var t: Dictionary = d.journey.training
	check(t.xp == 70 and t.level == 1 and T.valid(t,d),"orientation and one landmark")
	var s := {"stage":"training","cursor":0}
	check(T.navigate(s,"talents",d) and T.navigate(s,"origin/"+origin,d),"free origin")
	var snapshot := t.duplicate(true)
	check(T.navigate(s,"preview",d) and T.navigate(s,"back",d) and t == snapshot,"cancel gateway")
	check(T.navigate(s,"preview",d) and T.navigate(s,"learn/"+origin+"_gateway",d),"gateway")
	check(t.nodes.size() == 1 and not T.navigate(s,"preview",d),"second node locked")
	d.journey.visits.kanto = {}
	d.district = "kanto"
	check(T.record(d) and t.level == 2 and t.xp == 140,"second landmark")
	snapshot = t.duplicate(true)
	T.record(d)
	check(t == snapshot,"revisit earns nothing")
	check(T.navigate(s,"preview",d) and T.navigate(s,"learn/"+T.entry(origin),d),"entry")
	check(not T.navigate(s,"learn/"+T.entry(origin),d),"duplicate allocation")
	check(T.navigate(s,"back",d) and T.navigate(s,"picnic",d),"preview picnic")
	check(T.navigate(s,"share",d) and t.friendship_bp == 202000,"positive friendship gain")
	check(not T.navigate(s,"share",d) and not T.navigate(s,"picnic",d),"one picnic")
	check(T.navigate(s,"back",d) and T.navigate(s,"talents",d) and T.navigate(s,"reset",d) and T.navigate(s,"refund",d),"full refund")
	check(t.nodes.is_empty() and t.origin == "" and t.friendship_bp == 202000,"gain preserved on refund")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(t))
	check(T.valid(saved,d),"validate before normalisation")
	T.normalise(saved)
	check(JSON.stringify(saved) == JSON.stringify(t),"checksum round trip")
	for bad in [{"level":true},{"xp":[]},{"events":null},{"earned":4},{"nodes":[42]},{"friendship_bp":"50"},{"xp":141},{"level":3},{"nodes":["trainer_root"]},{"friendship_bp":0},{"events":[]},{"origin":"fake"}]:
		var invalid := t.duplicate(true)
		invalid.merge(bad,true)
		check(not T.valid(invalid,d),"reject altered progress")
	d.identity.house = "celebi"
	d.journey.training = T.fresh(d)
	var fresh: Dictionary = d.journey.training
	s = {"stage":"training","cursor":0}
	check(R.claim(d.journey.roster,"kanto","bulbasaur") and not T.navigate(s,"picnic",d),"partner stored")
	check(R.withdraw(d.journey.roster,"academy") and T.navigate(s,"picnic",d) and T.navigate(s,"share",d),"partner active")
	check(fresh.friendship_bp == 220000 and T.valid(fresh,d),"house applied once")
