extends SceneTree

const Roster = preload("res://core/roster.gd")
var checks := 0
var failed := 0

func check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(reason)

func _initialize() -> void:
	var initial := Roster.fresh()
	check(Roster.valid(initial) and initial.team == ["academy"] and initial.pc == [],"academy start")
	check(Roster.species(initial,"academy","riolu") == "riolu","academy reference")
	check(Roster.species(initial,"johto","riolu") == "","absent regional partner")
	check(not Roster.deposit(initial,"academy"),"last active partner")
	check(not Roster.claim(initial,"kanto","totodile"),"outside lab options")
	check(not Roster.claim(initial,"kanto","charizard"),"no transport mount")
	check(not Roster.claim(initial,"unknown","bulbasaur"),"unknown location")
	check(not Roster.claim(initial,"kanto","squirtle",0),"first deposit blocked")
	check(initial == Roster.fresh(),"failed operations leave state unchanged")
	for first in Roster.TRIOS:
		var second := "kanto" if first == "johto" else "johto"
		for a in Roster.TRIOS[first]:
			for b in Roster.TRIOS[second]:
				enrol(first,second,a,b)
	malformed()
	print("Roster checks: ",checks,", failures: ",failed)
	quit(1 if failed else 0)

func enrol(first: String, second: String, a: String, b: String) -> void:
	var r := Roster.fresh()
	check(Roster.claim(r,first,a,1),"claim at exact PC capacity")
	check(r.team == [first] and r.pc == ["academy"],"first deposit")
	check(Roster.species(r,r.team[0],"eevee") == a and Roster.STATS[a].size() == 6,"lead species and stats")
	check(Roster.withdraw(r,"academy"),"immediate academy withdrawal")
	var original := r.duplicate(true)
	check(not Roster.claim(r,second,b,1) and r == original,"enrolment needs room for the entire team")
	check(not Roster.deposit(r,first,0) and r == original,"full PC")
	check(Roster.claim(r,second,b),"second enrolment")
	check(r.team == [second] and r.pc == [first,"academy"],"whole team deposited")
	var loaded: Dictionary = JSON.parse_string(JSON.stringify(r))
	check(Roster.valid(loaded) and r == loaded,"save round trip")
	check(not Roster.claim(loaded,first,a) and not Roster.claim(loaded,second,b),"replay after reload")
	check(not Roster.withdraw(loaded,first,1) and loaded == r,"full team")
	check(Roster.withdraw(loaded,first) and Roster.withdraw(loaded,"academy"),"restore both partners")
	check(not Roster.withdraw(loaded,first) and not Roster.deposit(loaded,"unknown"),"ignore stale PC operation")
	check(Roster.deposit(loaded,second) and not Roster.deposit(loaded,second),"one deposit only")
	check(Roster.valid(loaded) and loaded.team == [first,"academy"] and loaded.pc == [second],"stable ordering")
	check(loaded.claims == r.claims and loaded.claims[first] == a and loaded.claims[second] == b,"entitlements preserved")

func malformed() -> void:
	for bad in [null,7,{},{"claims":{},"pc":null,"team":["academy"]},
			{"claims":{},"pc":["academy"],"team":[]},
			{"claims":{},"pc":[],"team":["academy"],"extra":true},
			{"claims":{"kanto":"squirtle"},"pc":[],"team":["academy"]},
			{"claims":{"kanto":"squirtle"},"pc":["kanto"],"team":["kanto"]},
			{"claims":{"kanto":"riolu"},"pc":["academy"],"team":["kanto"]},
			{"claims":{"kanto":null},"pc":["academy"],"team":["kanto"]},
			{"claims":{"academy":"eevee"},"pc":[],"team":["academy"]},
			{"claims":{"bad":"squirtle"},"pc":["academy"],"team":["bad"]},
			{"claims":{},"pc":[],"team":[false]}]:
		check(not Roster.valid(bad),"invalid roster")
		if bad is Dictionary:
			var snapshot: Dictionary = bad.duplicate(true)
			check(not Roster.claim(bad,"johto","totodile") and not Roster.deposit(bad,"academy")
				and not Roster.withdraw(bad,"academy") and bad == snapshot,"malformed state cannot be edited")
