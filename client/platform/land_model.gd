extends RefCounted
## Single static New Bark model. Convert geometry records to a fixed triangle stream.
## The cache contains width, height, vertex count, RGBA8, then XYZ and signed UV.
const HG = preload("res://platform/heartgold.gd")
const LENGTH := 106216
const GOLDEN := "2b1a1b65572629e63e0c5ddda50ce3fd174ff302a2cacd367d07b6c10b3ee6cc"
const CACHE := "user://hg-new-bark-v1.landpack"

static func triangulate(out: PackedByteArray, piece: Array, mode: int) -> bool:
	var n := piece.size()
	if n < 3 or (mode == 0 and n%3) or (mode == 1 and n%4) or (mode == 3 and n%2):
		return false
	var stride: int = [3,4,1,2][mode]
	for i in range(0,n-2,stride):
		var order := [0,1,2]
		if mode == 1:
			order = [0,1,2,0,2,3]
		elif mode == 2 and i%2:
			order = [1,0,2]
		elif mode == 3:
			order = [0,1,3,0,3,2]
		for j in order:
			if out.size() >= 98304:
				return false
			out.append_array(piece[i+j])
	return true

static func vertices(data: PackedByteArray) -> PackedByteArray:
	if data.size() > 65536 or data.size()%4:
		return []
	var out := PackedByteArray()
	var pos := Vector3i.ZERO
	var uv := Vector2i.ZERO
	var mode := -1
	var piece := []
	var i := 0
	while i < data.size():
		var packet := data.slice(i,i+4)
		i += 4
		for op in packet:
			if op == 0:
				continue
			if op == 65:
				if mode < 0 or not triangulate(out,piece,mode):
					return []
				mode = -1
				piece.clear()
				continue
			if not HG.fits(data,i,8 if op == 35 else 4):
				return []
			var word := data.decode_u32(i)
			var a := data.decode_s16(i)
			var b := data.decode_s16(i+2)
			i += 4
			match op:
				64:
					if mode >= 0 or word > 3:
						return []
					mode = word
					continue
				32,33: # Colour and normals are unused by the unlit preview.
					continue
				34:
					uv = Vector2i(a,b)
					continue
				35:
					pos = Vector3i(a,b,data.decode_s16(i))
					i += 4
				36,40:
					var v := Vector3i.ZERO
					for axis in 3:
						v[axis] = (((word>>(axis*10))&1023)^512)-512
					pos = v*64 if op == 36 else pos+v
				37:
					pos.x = a
					pos.y = b
				38:
					pos.x = a
					pos.z = b
				39:
					pos.y = a
					pos.z = b
				_:
					return []
			if mode < 0 or piece.size() >= 2048:
				return []
			var point := PackedByteArray()
			point.resize(16)
			for axis in 3:
				point.encode_s32(axis*4,pos[axis])
			point.encode_s16(12,uv.x)
			point.encode_s16(14,uv.y)
			piece.append(point)
	return out if mode < 0 else PackedByteArray()

static func bindings(data: PackedByteArray, materials: int, shapes: int) -> Array:
	if data.size() > 512 or shapes < 1 or shapes > 64:
		return []
	var result := []
	result.resize(shapes)
	result.fill(-1)
	var material := -1
	var i := 0
	while i < data.size():
		var op := data[i]
		i += 1
		match op:
			0,11,43:
				continue
			1:
				while i < data.size():
					if data[i] != 0:
						return []
					i += 1
				return result if -1 not in result else []
			38,6,2:
				var count := 4 if op == 38 else (3 if op == 6 else 2)
				if not HG.fits(data,i,count) or data[i] != 0:
					return []
				i += count
			4,5:
				if i >= data.size():
					return []
				var index := data[i]
				i += 1
				if op == 4:
					if index >= materials:
						return []
					material = index
				else:
					if index >= shapes or material < 0 or result[index] != -1:
						return []
					result[index] = material
			_:
				return []
	return []

static func entries(data: PackedByteArray, base: int) -> Dictionary:
	if not HG.fits(data,base,16):
		return {}
	var count := data[base+1]
	if count > 64 or data.decode_u16(base+2) != 16+count*24:
		return {}
	return HG.dictionary(data,base,4)

static func names(mat: PackedByteArray, base: int, count: int) -> Dictionary:
	var records := entries(mat,base)
	var linked := {}
	for key in records:
		var off := mat.decode_u16(records[key])
		var n := mat[records[key]+2]
		if not HG.fits(mat,off,n):
			return {}
		for i in n:
			var id := mat[off+i]
			if id >= count or linked.has(id):
				return {}
			linked[id] = key
	return linked

static func convert_model(block: PackedByteArray, bank: Dictionary, scale_bits := 262144) -> PackedByteArray:
	if block.size() > 65536 or not HG.tag(block,0,"MDL0") or block.size() < 48 or block.decode_u32(4) != block.size():
		return []
	var models := entries(block,8)
	if models.size() != 1:
		return []
	var start := block.decode_u32(models.values()[0])
	if not HG.fits(block,start,64):
		return []
	var obj := block.slice(start)
	var state := obj.decode_u32(4)
	var material := obj.decode_u32(8)
	var shapes := obj.decode_u32(12)
	if obj.decode_u32(0) != obj.size() or obj.decode_u32(16) != obj.size():
		return []
	if state < 64 or state >= material or material+4 >= shapes or shapes >= obj.size():
		return []
	if obj[23] != 1 or obj.decode_u32(28) != scale_bits:
		return []
	var nodes := entries(obj,64)
	if nodes.size() != 1:
		return []
	var joint := 64+obj.decode_u32(nodes.values()[0])
	if joint+2 > state or (obj.decode_u16(joint)&7) != 7:
		return []
	var mat := obj.slice(material,shapes)
	var parts := obj.slice(shapes)
	var materials := entries(mat,4)
	var pieces := entries(parts,0)
	if materials.size() != obj[24] or pieces.size() != obj[25] or pieces.is_empty():
		return []
	var ids := bindings(obj.slice(state,material),materials.size(),pieces.size())
	var textures := names(mat,mat.decode_u16(0),materials.size())
	var palettes := names(mat,mat.decode_u16(2),materials.size())
	if ids.is_empty():
		return []
	var pack := PackedByteArray()
	for i in ids.size():
		var id: int = ids[i]
		if not textures.has(id) or not palettes.has(id):
			return []
		var rec := mat.decode_u32(materials.values()[id])
		if not HG.fits(mat,rec,36):
			return []
		var w := mat.decode_u16(rec+32)
		var h := mat.decode_u16(rec+34)
		var pixels := HG.decode(bank,textures[id],palettes[id],w,h)
		if scale_bits != 262144:
			var alpha := (mat.decode_u32(rec+12)>>16)&31
			if alpha != 31:
				for channel in range(3,pixels.size(),4):
					pixels[channel] = roundi(pixels[channel]*alpha/31.0)
		var shape := parts.decode_u32(pieces.values()[i])
		if pixels.is_empty() or h == 0 or not HG.fits(parts,shape,16):
			return []
		var offset := shape+parts.decode_u32(shape+8)
		var length := parts.decode_u32(shape+12)
		if offset < shape+16 or not HG.fits(parts,offset,length):
			return []
		var points := vertices(parts.slice(offset,offset+length))
		if points.is_empty() or pack.size()+4+pixels.size()+points.size() > LENGTH:
			return []
		var header := PackedByteArray([w,h,0,0])
		header.encode_u16(2,points.size()>>4)
		pack.append_array(header)
		pack.append_array(pixels)
		pack.append_array(points)
	return pack

static func unpack(pack: PackedByteArray, expected := 18) -> Array:
	var parts := []
	var i := 0
	while i < pack.size():
		if parts.size() >= expected or not HG.fits(pack,i,4):
			return []
		var w := pack[i]
		var h := pack[i+1]
		var n := pack.decode_u16(i+2)
		i += 4
		if w not in [16,32,64] or h not in [16,32,64] or n < 3 or n%3 or n > 6144:
			return []
		if not HG.fits(pack,i,w*h*4+n*16):
			return []
		var pixels := pack.slice(i,i+w*h*4)
		i += w*h*4
		var points := PackedVector3Array()
		var uv := PackedVector2Array()
		for j in n:
			points.append(Vector3(pack.decode_s32(i),pack.decode_s32(i+4),pack.decode_s32(i+8))/1024.0)
			uv.append(Vector2(pack.decode_s16(i+12)/(16.0*w),pack.decode_s16(i+14)/(16.0*h)))
			i += 16
		parts.append({"image":Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,pixels),"points":points,"uv":uv})
	return parts if parts.size() == expected else []

static func load_shapes() -> Array:
	if not FileAccess.file_exists(CACHE):
		return []
	var f := FileAccess.open(CACHE,FileAccess.READ)
	if not f or f.get_length() != LENGTH:
		return []
	var pack := f.get_buffer(LENGTH)
	return unpack(pack) if HG.digest(pack,HashingContext.HASH_SHA256) == GOLDEN else []
