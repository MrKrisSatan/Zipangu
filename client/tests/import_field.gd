extends SceneTree
const Source = preload("res://platform/heartgold.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(2)
		return
	var result := Source.convert(args[0])
	print("Field import: ",result)
	if result != "ok":
		quit(1)
		return
	var town := preload("res://platform/town.gd")
	result = town.convert(args[0])
	print("Town grid import: ",result)
	if result != "ok" or town.load_grid().size() != 2048:
		quit(1)
		return
	var shapes := town.Model.load_shapes()
	print("Verified town shapes: ",shapes.size())
	if shapes.size() != 18:
		quit(1)
		return
	var buildings := town.Houses.load_pack()
	var partners := Source.partner_images()
	print("Building models: ",buildings.get("models",{}).size(),", partner frames: ",partners.size())
	if buildings.get("models",{}).size() != 6 or partners.size() != 160:
		quit(1)
		return
	for name in Source.PARTNERS.values()+Source.REGIONAL.values()+Source.EXPEDITION.values():
		for i in 8:
			var frame: Image = partners.get("partner_"+name+"."+str(i))
			if not frame or frame.get_size() != Vector2i(32,32) or frame.get_used_rect().has_area() == false:
				quit(1)
				return
	var images := Source.load_images()
	print("Verified local field textures: ",images.size())
	quit(0 if images.size() == Source.plan().size() else 1)
