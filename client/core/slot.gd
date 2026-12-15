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
	if not f or f.get_length() > 16384:
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK or not json.data is Dictionary:
		return {}
	var e: Dictionary = json.data
	var legacy: bool = e.get("schema_version") == 1 and e.get("content_revision") == "field-1"
	var enrolled: bool = e.get("schema_version") == 2 and e.get("content_revision") == "field-2"
	var city: bool = e.get("schema_version") == 3 and e.get("content_revision") == "field-3"
	var party: bool = e.get("schema_version") == 4 and e.get("content_revision") == "field-4"
	if not (legacy or enrolled or city or party) or e.get("slot_id") != "lab" or e.get("source_fingerprints") != []:
		locked = true
		return {}
	if not e.get("payload") is Dictionary or not State.valid(e.payload):
		return {}
	if party != e.payload.has("party") or (city or party) != e.payload.has("district"):
		return {}
	if (legacy or enrolled) and enrolled != e.payload.has("identity"):
		return {}
	if typeof(e.get("generation")) != TYPE_FLOAT or e.generation < 1 or e.generation > 9007199254740991 or int(e.generation) != e.generation:
		return {}
	if e.payload.has("profile"):
		e.payload.profile.funds = int(e.payload.profile.funds)
	if party:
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
	if locked or (best.is_empty() and warning != ""):
		locked = true
		warning = "Save unavailable. Files preserved. Writes locked."
	return best

func save(d: Dictionary) -> bool:
	if locked or not State.valid(d):
		return false
	# The first crossing upgrades either garden schema. Keep the previous generation.
	var version := 3 if d.has("district") else (2 if d.has("identity") else 1)
	if d.has("party"):
		version = 4
	var e := {"schema_version":version,"content_revision":"field-"+str(version),"slot_id":"lab",
		"source_fingerprints":[],"generation":generation+1,"payload":d}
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
