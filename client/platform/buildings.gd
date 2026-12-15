extends RefCounted
## Only the static building shells and doors of this one verified land cell.
const HG = preload("res://platform/heartgold.gd")
const Model = preload("res://platform/land_model.gd")
const CACHE := "user://hg-new-bark-buildings-v1.landpack"
const LENGTH := 116249
const GOLDEN := "3177f02ce36d37c6cdaa795e2dc582456365d9af4976a398c592f2c9e2b7aeb7"
const SHAPES := {20:4,21:4,22:3,24:1,25:1,26:2}

static func placements(raw: PackedByteArray) -> PackedByteArray:
	if raw.size()%48 or raw.size() > 17*48:
		return []
	var result := PackedByteArray()
	for i in range(0,raw.size(),48):
		var id := raw.decode_u32(i)
		if id not in [20,21,22,24,25,26,27,28,29,30]:
			return []
		for j in 3:
			if absi(raw.decode_s32(i+4+j*4)) > 32*65536:
				return []
			if raw.decode_s32(i+16+j*4) != 0 or raw.decode_s32(i+28+j*4) != 4096:
				return []
		if raw.decode_u64(i+40) != 0:
			return []
		result.append(id)
		result.append_array(raw.slice(i+4,i+16))
	return result

static func block(data: PackedByteArray) -> PackedByteArray:
	if data.size() < 40 or not HG.tag(data,0,"BMD0") or data.decode_u32(8) != data.size():
		return []
	var begin := data.decode_u32(16)
	var end := data.decode_u32(20)
	if data.decode_u16(12) != 16 or data.decode_u16(14) != 2 or begin != 24 or end < begin+8:
		return []
	if not HG.fits(data,end,8) or not HG.tag(data,end,"TEX0") or data.decode_u32(end+4) != data.size()-end:
		return []
	return data.slice(begin,end)

static func convert(raw: PackedByteArray, models: PackedByteArray, textures: Dictionary) -> PackedByteArray:
	var result := placements(raw)
	if result.size() != 221:
		return []
	for id in SHAPES:
		var scale_bits := 65536 if id < 24 else 16384
		var chunk := Model.convert_model(block(HG.member(models,id)),textures,scale_bits)
		if chunk.is_empty() or chunk.size() > LENGTH-result.size()-8:
			return []
		var i := result.size()
		result.resize(i+8)
		result.encode_u32(i,scale_bits)
		result.encode_u32(i+4,chunk.size())
		result.append_array(chunk)
	return result

static func unpack(pack: PackedByteArray) -> Dictionary:
	if pack.size() != LENGTH:
		return {}
	var models := {}
	var instances := []
	var i := 221
	for id in SHAPES:
		if not HG.fits(pack,i,8):
			return {}
		var factor := pack.decode_u32(i)
		var span := pack.decode_u32(i+4)
		i += 8
		if factor != (65536 if id < 24 else 16384) or not HG.fits(pack,i,span):
			return {}
		var shapes := Model.unpack(pack.slice(i,i+span),SHAPES[id])
		if shapes.is_empty():
			return {}
		models[id] = {"shapes":shapes,"scale":factor/262144.0}
		i += span
	if i != pack.size():
		return {}
	for offset in range(0,221,13):
		var id := pack[offset]
		if not models.has(id):
			continue
		var pos := Vector3.ZERO
		for j in 3:
			pos[j] = pack.decode_s32(offset+1+4*j)/65536.0
		instances.append({"id":id,"pos":pos})
	return {"models":models,"instances":instances} if instances.size() == 8 else {}

static func load_pack() -> Dictionary:
	if not FileAccess.file_exists(CACHE):
		return {}
	var f := FileAccess.open(CACHE,FileAccess.READ)
	if not f or f.get_length() != LENGTH:
		return {}
	var pack := f.get_buffer(LENGTH)
	return unpack(pack) if HG.digest(pack,HashingContext.HASH_SHA256) == GOLDEN else {}
