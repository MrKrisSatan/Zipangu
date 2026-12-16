extends RefCounted
## Alternate verified generations. A failed replace leaves the other generation untouched.
const State = preload("res://core/state.gd")
var path: String
var generation := 0
var warning := ""
var locked := false

func _init(base: String) -> void:
	path = base

func decode(file: String) -> Dictionary:
	var f := FileAccess.open(file, FileAccess.READ)
	if not f or f.get_length() > 524288:
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK or not json.data is Dictionary:
		return {}
	var e: Dictionary = json.data
	var legacy: bool = e.get("schema_version") == 1 and e.get("content_revision") == "field-1"
	var enrolled: bool = e.get("schema_version") == 2 and e.get("content_revision") == "field-2"
	var city: bool = e.get("schema_version") == 3 and e.get("content_revision") == "field-3"
	var party: bool = e.get("schema_version") == 4 and e.get("content_revision") == "field-4"
	var journey: bool = e.get("schema_version") == 5 and e.get("content_revision") == "field-5"
	var expedition: bool = e.get("schema_version") == 6 and e.get("content_revision") == "field-6"
	var campus: bool = e.get("schema_version") == 7 and e.get("content_revision") == "field-7"
	journey = journey or expedition
	if not (legacy or enrolled or city or party or journey or campus) or e.get("slot_id") != "lab" or e.get("source_fingerprints") != []:
		locked = true
		return {}
	if not e.get("payload") is Dictionary or not State.valid(e.payload):
		return {}
	if campus != e.payload.has("campus"):
		return {}
	if campus:
		journey = e.payload.has("journey")
		party = e.payload.has("party")
		city = true
		expedition = e.payload.get("journey",{}).has("expedition")
		e.payload.campus.purchases = int(e.payload.campus.purchases)
		e.payload.campus.balls = int(e.payload.campus.balls)
	if journey != e.payload.has("journey") or expedition != e.payload.get("journey",{}).has("expedition"):
		return {}
	if e.has("flight") and (not (party or journey) or not intent_valid(e.payload,e.flight)):
		return {}
	if (party or journey) != e.payload.has("party") or (city or party or journey) != e.payload.has("district"):
		return {}
	if (legacy or enrolled) and enrolled != e.payload.has("identity"):
		return {}
	if typeof(e.get("generation")) != TYPE_FLOAT or e.generation < 1 or e.generation > 9007199254740991 or int(e.generation) != e.generation:
		return {}
	if e.payload.has("profile"):
		e.payload.profile.funds = int(e.payload.profile.funds)
	if journey:
		State.Journey.normalise(e.payload.journey)
	if party or journey:
		State.Trial.normalise(e.payload.party)
	e.schema_version = int(e.schema_version)
	e.generation = int(e.generation)
	for k in ["x","y","steps","found"]:
		e.payload[k] = int(e.payload[k])
	var digest = e.get("checksum")
	e.erase("checksum")
	return e if JSON.stringify(e).sha256_text() == digest else {}

func read() -> Dictionary:
	var best := {}
	var interrupted := false
	for i in 2:
		var file := path + "." + str(i)
		if not FileAccess.file_exists(file):
			continue
		var e := decode(file)
		if e.is_empty() or e.generation % 2 != i:
			warning = "Damaged checkpoint. Using last valid save."
		elif e.generation > generation:
			generation = e.generation
			best = e.payload
			interrupted = e.has("flight")
	if interrupted:
		warning = "Flight interrupted. Restored your departure point."
	if locked or (best.is_empty() and warning != ""):
		locked = true
		warning = "Save unavailable. Files preserved. Writes locked."
	return best

# The first durable write records intent at the safe origin. On interruption
# read() returns only that origin. Only the next completed write grants arrival.
func intent_valid(d: Dictionary, flight: Variant) -> bool:
	if not State.Journey.licensed(d) or not flight is Dictionary or flight.size() != 4:
		return false
	var dest = flight.get("destination")
	if not dest is String or not flight.get("id") is String or flight.id.is_empty() or flight.id.length() > 128:
		return false
	if flight.get("origin") != d.district or State.Life.indoor(d.district) or dest == d.district:
		return false
	if not d.has("journey") and d.district != "park":
		return false
	if dest == "park":
		return State.City.region(d.district) != "" and flight.get("action") == "land/park"
	return dest in State.Journey.LABS and (flight.get("action") == "land/"+dest or (
		flight.get("action") == "resume/"+dest and d.get("journey",{}).get("visits",{}).has(dest)))

func prepare(d: Dictionary, id: String, dest: String, action: String) -> bool:
	var intent := {"origin":d.district,"destination":dest,"id":id,"action":action}
	return intent_valid(d,intent) and write_generation(d,intent)

func save(d: Dictionary) -> bool:
	return write_generation(d,{})

func write_generation(d: Dictionary, intent: Dictionary) -> bool:
	if locked or not State.valid(d):
		return false
	# The first crossing upgrades either garden schema. Keep the previous generation.
	var version := 3 if d.has("district") else (2 if d.has("identity") else 1)
	if d.has("party"):
		version = 5 if d.has("journey") else 4
		if d.get("journey",{}).has("expedition"):
			version = 6
	if d.has("campus"):
		version = 7
	var e := {"schema_version":version,"content_revision":"field-"+str(version),"slot_id":"lab",
		"source_fingerprints":[],"generation":generation+1,"payload":d}
	if not intent.is_empty():
		e.flight = intent
	e.checksum = JSON.stringify(e).sha256_text()
	var dest := path + "." + str((generation+1)%2)
	var temp := dest + ".tmp"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if not f:
		return false
	f.store_string(JSON.stringify(e))
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok or decode(temp).get("payload") != d:
		return false
	if DirAccess.rename_absolute(temp, dest) != OK:
		return false
	generation += 1
	return true
