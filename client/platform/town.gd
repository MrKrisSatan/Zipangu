extends RefCounted
## One US revision. Read the outdoor matrix and one uncompressed land member.
const HG = preload("res://platform/heartgold.gd")
const Model = preload("res://platform/land_model.gd")
const Houses = preload("res://platform/buildings.gd")
const TABLES := {
	169:"66ac6045abc2d48084e1e04b624ed09e53f35168",
	199:HG.ARCHIVES[199],
	171:"3693dbec3678c13c79aeda468c8a6c09fdcc359a",
	173:HG.ARCHIVES[173],
	170:"e0ed3ae85dcf40a1b588072d2f761e98ed9d5b64",
	194:"e98a8d144035f8b8f4373d203aab62c04d7c05f7"
}
const NEW_BARK := 60
const CACHE := "user://hg-new-bark-v1.grid"
const GOLDEN := "5a1ffd62e57ac2ba24a8f506745e858c68bd349b6fb3ad07dc94796ca42de4d5"

static func locate(matrix: PackedByteArray, header: int) -> Dictionary:
	if matrix.size() < 5 or matrix[2] != 1 or matrix[3] != 1:
		return {}
	var w := matrix[0]
	var h := matrix[1]
	var n := w*h
	var base := 5+matrix[4]
	if n == 0 or n > 4096 or matrix[4] > 16 or matrix.size() != base+n*5:
		return {}
	var cell := {}
	for i in n:
		if matrix.decode_u16(base+i*2) != header:
			continue
		var land := matrix.decode_u16(base+3*n+2*i)
		if not cell.is_empty() or land >= 676:
			return {}
		cell = {"x":i%w,"y":floori(float(i)/w),"altitude":matrix[base+2*n+i],"land":land}
	return cell

static func land_data(data: PackedByteArray) -> Dictionary:
	if data.size() < 20 or data.size() > 262144 or data.decode_u16(16) != 0x1234:
		return {}
	var grid := 20+data.decode_u16(18)
	var objects := data.decode_u32(4)
	var model := data.decode_u32(8)
	var terrain := data.decode_u32(12)
	if data.decode_u32(0) != 2048 or objects%48 != 0 or objects > 48*512:
		return {}
	var m := grid+2048+objects
	var t := m+model
	if model < 28 or terrain < 16 or t+terrain != data.size():
		return {}
	# This adapter only accepts one external-texture model block.
	if not HG.tag(data,m,"BMD0") or data.decode_u32(m+8) != model:
		return {}
	if data.decode_u16(m+12) != 16 or data.decode_u16(m+14) != 1 or data.decode_u32(m+16) != 20:
		return {}
	if not HG.tag(data,m+20,"MDL0") or data.decode_u32(m+24) != model-20 or not HG.tag(data,t,"BDHC"):
		return {}
	var size := 16
	for i in 6:
		size += data.decode_u16(t+4+i*2)*[8,12,4,8,8,2][i]
	if size != terrain:
		return {}
	return {"tiles":data.slice(grid,grid+2048),"buildings":int(objects/48.0),
		"placements":data.slice(grid+2048,m),"model":data.slice(m+20,t),"model_size":model,"terrain_size":terrain}

static func convert(source: String) -> String:
	var tables := {}
	var result := HG.read_tables(source,TABLES,tables)
	if result != "ok":
		return result
	var cell := locate(HG.member(tables[170],0),NEW_BARK)
	if cell != {"x":21,"y":12,"altitude":0,"land":0}:
		return "New Bark matrix mismatch"
	var surface := land_data(HG.member(tables[194],cell.land))
	if surface.is_empty() or surface.buildings != 17 or surface.model_size != 16604 or surface.terrain_size != 658:
		return "New Bark land mismatch"
	if HG.digest(surface.tiles,HashingContext.HASH_SHA256) != GOLDEN or FileAccess.get_sha256(source) != HG.SOURCE:
		return "New Bark verification failed"
	var area := HG.member(tables[171],2)
	if area.size() != 8 or area.decode_u16(0) != 0 or area.decode_u16(2) != 2:
		return "Unexpected town texture bank"
	var bank := HG.open_set(HG.member(tables[173],area.decode_u16(2)))
	var pack := Model.convert_model(surface.model,bank)
	if pack.size() != Model.LENGTH or HG.digest(pack,HashingContext.HASH_SHA256) != Model.GOLDEN:
		return "Town model verification failed"
	var houses := Houses.convert(surface.placements,tables[169],HG.open_set(HG.member(tables[199],0)))
	if houses.size() != Houses.LENGTH or HG.digest(houses,HashingContext.HASH_SHA256) != Houses.GOLDEN:
		return "Building verification failed"
	if FileAccess.get_sha256(source) != HG.SOURCE:
		return "Source changed"
	result = HG.publish(Houses.CACHE,Houses.GOLDEN,houses)
	if result != "ok":
		return result
	result = HG.publish(Model.CACHE,Model.GOLDEN,pack)
	return HG.publish(CACHE,GOLDEN,surface.tiles) if result == "ok" else result

static func load_grid() -> PackedByteArray:
	if not FileAccess.file_exists(CACHE):
		return []
	var file := FileAccess.open(CACHE,FileAccess.READ)
	if not file or file.get_length() != 2048:
		return []
	var grid := file.get_buffer(2048)
	return grid if HG.digest(grid,HashingContext.HASH_SHA256) == GOLDEN else PackedByteArray()

static func index_at(p: Vector2i) -> int:
	if p.x < 0 or p.x >= 32 or p.y < 0 or p.y >= 32:
		return -1
	return (p.x+32*p.y)*2

static func permits(grid: PackedByteArray, p: Vector2i) -> bool:
	# Survey normal ground only. Exclude all special behaviours and collision bits.
	var offset := index_at(p)
	return grid.size() == 2048 and offset >= 0 and grid[offset] == 0 and (grid[offset+1]&128) == 0
