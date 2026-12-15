extends RefCounted
## US field subset v1. Only the exact sample and verified NitroFS members are decoded.
## No raw input enters res://. The output is a fixed-length RGBA stream, never code.
const SOURCE := "65f02a56842b75aa92d775d56d657a56fe3fa993550b04dc20704ab82d760105"
const GOLDEN := "6c9f1a419acf5974a3da8271a26adbcac5b3c06d272b478dc843340f7d836d01"
const CACHE := "user://hg-field-v1.rgba"
const ARCHIVES := {
	173:"cab5cc3f0cc28238363f27cd574ce718d719715c",
	199:"546a543b11555d572bcf78888269602d6f2c7883",
	210:"6190d96bea106745e0aab9f3011cb78f10d5c646"
}
const TERRAIN := {
	"grass02":"grass02_pl", "grass02_r":"grass02_r_pl", "grass01_a":"grass01_a",
	"road01":"road01", "road01_r":"road01_r", "egrass":"egrass_pl",
	"egrass_u":"egrass_u_pl", "tree01gs":"tree01", "tree01_re":"tree01_re",
	"flower01":"flower01", "flower02":"flower02", "rock01":"rock01",
	"wall01_g":"wall01_g", "pond_on":"pond_on", "pond_sub":"pond_sub_pl",
	"pond_edge":"pond_edge", "tree_kk01":"tree_kk01_pl"
}
const BUILDINGS := ["kn_h01_a","wk_door1","yo_sp1","board_ab"]
const ACTORS := {213:"hero",214:"heroine",35:"mount",68:"pikachu",5:"girl1"}

static func plan() -> Dictionary:
	var entries := {}
	for key in TERRAIN:
		var size := 32
		if key in ["grass02","grass01_a","flower01","flower02","egrass","egrass_u","pond_edge"]:
			size = 16
		if key.begins_with("tree"):
			size = 64
		entries[key] = [173,3,TERRAIN[key],size]
	for key in BUILDINGS:
		entries[key] = [199,0,key+"_pl",64 if key=="kn_h01_a" else 32]
	for i in ACTORS:
		for frame in range(1,17):
			entries[ACTORS[i]+"."+str(frame)] = [210,i,ACTORS[i],32]
	return entries

static func fits(data: PackedByteArray, start: int, count: int) -> bool:
	return start >= 0 and count > 0 and start <= data.size()-count

static func tag(data: PackedByteArray, start: int, expected: String) -> bool:
	return fits(data,start,4) and data.slice(start,start+4) == expected.to_ascii_buffer()

static func digest(data: PackedByteArray, algorithm: HashingContext.HashType) -> String:
	var ctx := HashingContext.new()
	ctx.start(algorithm)
	ctx.update(data)
	return ctx.finish().hex_encode()

static func member(archive: PackedByteArray, index: int) -> PackedByteArray:
	if archive.size() < 36 or index < 0 or not tag(archive,0,"NARC") or not tag(archive,16,"BTAF"):
		return []
	var count := archive.decode_u32(24)
	if index >= count or count > 4096 or archive.decode_u32(8) != archive.size():
		return []
	var names := 16 + archive.decode_u32(20)
	if names != 28+8*count or not tag(archive,names,"BTNF") or not fits(archive,names,8):
		return []
	var image := names+archive.decode_u32(names+4)
	if image < names+8 or not tag(archive,image,"GMIF") or not fits(archive,image,8):
		return []
	var start := archive.decode_u32(28+8*index)
	var end := archive.decode_u32(32+8*index)
	if end <= start or end-start > 262144 or end+8 > archive.decode_u32(image+4) or not fits(archive,image+8+start,end-start):
		return []
	return archive.slice(image+8+start,image+8+end)

static func dictionary(data: PackedByteArray, base: int, stride: int) -> Dictionary:
	if not fits(data,base,12):
		return {}
	var count := data[base+1]
	var records := base+12+4*count
	if count == 0 or not fits(data,records,4+(stride+16)*count):
		return {}
	if data.decode_u16(records) != stride or data.decode_u16(records+2) != 4+count*stride:
		return {}
	var table := {}
	for i in count:
		var pos := records+4+stride*count+i*16
		var key := data.slice(pos,pos+16).get_string_from_ascii()
		if table.has(key):
			return {}
		table[key] = records+4+stride*i
	return table

static func open_set(file: PackedByteArray) -> Dictionary:
	if not fits(file,0,20) or not tag(file,0,"BTX0") or file.decode_u32(8) != file.size():
		return {}
	var pos := file.decode_u32(16)
	if not fits(file,pos,60) or not tag(file,pos,"TEX0") or file.decode_u32(pos+4) != file.size()-pos:
		return {}
	var block := file.slice(pos)
	var pixels := block.decode_u32(20)
	var colours := block.decode_u32(56)
	var pixel_bytes := block.decode_u16(12)*8
	var colour_bytes := block.decode_u16(48)*8
	if not fits(block,pixels,pixel_bytes) or not fits(block,colours,colour_bytes):
		return {}
	return {"textures":dictionary(block,block.decode_u16(14),8),
		"palettes":dictionary(block,block.decode_u32(52),4),"block":block,
		"pixels":block.slice(pixels,pixels+pixel_bytes),"colours":block.slice(colours,colours+colour_bytes)}

static func decode(bank: Dictionary, key: String, palette: String, size: int, height := 0) -> PackedByteArray:
	if height == 0:
		height = size
	if height not in [8,16,32,64]:
		return []
	if bank.is_empty() or not bank.textures.has(key) or not bank.palettes.has(palette) or size not in [8,16,32,64]:
		return []
	var block: PackedByteArray = bank.block
	var record: int = bank.textures[key]
	var meta := block.decode_u16(record+2)
	var kind := (meta>>10)&7
	if kind not in [2,3,6] or 8<<((meta>>4)&7) != size or 8<<((meta>>7)&7) != height:
		return []
	var bits := 8 if kind == 6 else (2 if kind == 2 else 4)
	var count := 8 if kind == 6 else 1<<bits
	var off := block.decode_u16(record)*8
	var pal := block.decode_u16(bank.palettes[palette])*8
	if not fits(bank.pixels,off,size*height*bits/8) or not fits(bank.colours,pal,count*2):
		return []
	var lookup := PackedInt64Array()
	for entry in count:
		var rgb: int = bank.colours.decode_u16(pal+entry*2)
		var rgba := 0 if kind != 6 and entry == 0 and meta&0x2000 else 0xff000000
		for c in 3:
			var v := (rgb>>(5*c))&31
			rgba |= ((v<<3)|(v>>2))<<(8*c)
		lookup.append(rgba)
	var result := PackedByteArray()
	result.resize(size*height*4)
	var pixels: PackedByteArray = bank.pixels
	for i in size*height:
		var idx := (pixels[off+((i*bits)>>3)]>>((i*bits)&7))&((1<<bits)-1)
		var pixel: int = lookup[idx%count]
		if kind == 6:
			var alpha := idx>>3
			pixel = (pixel&0xffffff)|(((alpha<<3)|(alpha>>2))<<24)
		result.encode_u32(i*4,pixel)
	return result

static func read_tables(source: String, pins: Dictionary, tables: Dictionary) -> String:
	var f := FileAccess.open(source,FileAccess.READ)
	if not f or f.get_length() != 134217728 or FileAccess.get_sha256(source) != SOURCE:
		return "Unsupported HeartGold revision"
	f.seek(0x48)
	var fat := f.get_32()
	var length := f.get_32()
	if fat > f.get_length()-length or length % 8 != 0:
		return "Invalid file table"
	for id in pins:
		if id < 0 or id*8+8 > length:
			return "Missing archive"
		f.seek(fat+id*8)
		var first := f.get_32()
		var last := f.get_32()
		if first >= last or last-first > (19536660 if id == 194 else 8388608) or last > f.get_length():
			return "Invalid archive size"
		f.seek(first)
		var data := f.get_buffer(last-first)
		if digest(data,HashingContext.HASH_SHA1) != pins[id]:
			return "Archive fingerprint mismatch"
		tables[id] = data
	return "ok"

static func convert(source: String) -> String:
	var tables := {}
	var result := read_tables(source,ARCHIVES,tables)
	if result != "ok":
		return result
	var sets := {}
	var output := PackedByteArray()
	var specs := plan()
	for key in specs:
		var spec: Array = specs[key]
		var target := Vector2i(spec[0],spec[1])
		if not sets.has(target):
			sets[target] = open_set(member(tables[target.x],target.y))
		var decoded := decode(sets[target],key,spec[2],spec[3])
		if decoded.is_empty():
			return "Texture validation failed: "+key
		output.append_array(decoded)
	if digest(output,HashingContext.HASH_SHA256) != GOLDEN or FileAccess.get_sha256(source) != SOURCE:
		return "Field pack verification failed"
	var partners := decode_followers(tables[210],PARTNERS)
	var regional := decode_followers(tables[210],REGIONAL)
	var expedition := decode_followers(tables[210],EXPEDITION)
	if digest(partners,HashingContext.HASH_SHA256) != PARTNER_HASH:
		return "Partner pack verification failed"
	if digest(regional,HashingContext.HASH_SHA256) != REGIONAL_HASH:
		return "Regional follower verification failed"
	if digest(expedition,HashingContext.HASH_SHA256) != EXPEDITION_HASH or FileAccess.get_sha256(source) != SOURCE:
		return "Expedition follower verification failed"
	result = publish(PARTNER_PATH,PARTNER_HASH,partners)
	if result != "ok":
		return result
	result = publish(REGIONAL_PATH,REGIONAL_HASH,regional)
	if result != "ok":
		return result
	result = publish(EXPEDITION_PATH,EXPEDITION_HASH,expedition)
	return publish(CACHE,GOLDEN,output) if result == "ok" else result

const PARTNERS := {431:"eevee",322:"pikachu",790:"riolu",473:"cleffa"}
const PARTNER_PATH := "user://hg-orientation-v1.rgba"
const PARTNER_HASH := "df6bdee21ce7fcdd25bae7abcb1d2e448df7ff027b7dd7b5bbcd44a310fc60b3"
const REGIONAL := {303:"charizard",297:"bulbasaur",301:"charmander",304:"squirtle",
	450:"chikorita",454:"cyndaquil",457:"totodile"}
const REGIONAL_PATH := "user://hg-regional-followers-v1.rgba"
const REGIONAL_HASH := "9c92426b5e38254ef86263f40e231525ee50b79dbed4dc51f2e303f9a0c4357d"
const EXPEDITION := {316:"rattata",313:"pidgey",460:"sentret",462:"hoothoot",372:"geodude",
	393:"onix",314:"pidgeotto",367:"bellsprout",339:"zubat"}
const EXPEDITION_PATH := "user://hg-expedition-followers-v1.rgba"
const EXPEDITION_HASH := "1939bdcaefce279b5f70c7411e330b58f33330ad8afff1a0ed9f499ec673fe5b"
const FOLLOWER_FRAMES := [1,10,11,12,13,14,15,16]
const FRAME_BYTES := 32*32*4

static func decode_followers(archive: PackedByteArray, species: Dictionary) -> PackedByteArray:
	var output := PackedByteArray()
	for index in species:
		var sprites := open_set(member(archive,index))
		for frame in FOLLOWER_FRAMES:
			var pixels := decode(sprites,"tsure_poke."+str(frame),"tsure_poke0",32)
			if pixels.size() != FRAME_BYTES:
				return []
			output.append_array(pixels)
	return output

static func load_followers(path: String, expected: String, species: Dictionary) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var size := species.size()*FOLLOWER_FRAMES.size()*FRAME_BYTES
	var f := FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length() != size:
		return {}
	var data := f.get_buffer(size)
	if data.size() != size or digest(data,HashingContext.HASH_SHA256) != expected:
		return {}
	var result := {}
	var pos := 0
	for name in species.values():
		for i in FOLLOWER_FRAMES.size():
			var key: String = "partner_"+name+"."+str(i)
			result[key] = Image.create_from_data(32,32,false,Image.FORMAT_RGBA8,data.slice(pos,pos+FRAME_BYTES))
			pos += FRAME_BYTES
	return result

static func partner_images() -> Dictionary:
	# Each optional pack can be missing or damaged without invalidating the others.
	var result := load_followers(PARTNER_PATH,PARTNER_HASH,PARTNERS)
	result.merge(load_followers(REGIONAL_PATH,REGIONAL_HASH,REGIONAL))
	result.merge(load_followers(EXPEDITION_PATH,EXPEDITION_HASH,EXPEDITION))
	return result

static func publish(path: String, expected: String, output: PackedByteArray) -> String:
	if FileAccess.get_sha256(path) == expected:
		return "ok"
	var tmp := path+".tmp"
	var dest := FileAccess.open(tmp,FileAccess.WRITE)
	if not dest:
		return "Cannot stage field cache"
	dest.store_buffer(output)
	dest.flush()
	dest.close()
	if FileAccess.get_sha256(tmp) != expected or DirAccess.rename_absolute(tmp,path) != OK:
		DirAccess.remove_absolute(tmp)
		return "Cannot publish field cache"
	return "ok"

static func load_images() -> Dictionary:
	var result := {}
	if not FileAccess.file_exists(CACHE):
		return result
	var f := FileAccess.open(CACHE,FileAccess.READ)
	if not f or f.get_length() > 1048576:
		return result
	var bytes := f.get_buffer(f.get_length())
	if digest(bytes,HashingContext.HASH_SHA256) != GOLDEN:
		return result
	var pos := 0
	var specs := plan()
	for key in specs:
		var side: int = specs[key][3]
		var end := pos+side*side*4
		if end > bytes.size():
			return {}
		result[key] = Image.create_from_data(side,side,false,Image.FORMAT_RGBA8,bytes.slice(pos,end))
		pos = end
	return result if pos == bytes.size() else {}
