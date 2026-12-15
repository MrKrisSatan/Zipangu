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
	var images := Source.load_images()
	print("Verified local field textures: ",images.size())
	quit(0 if images.size() == Source.plan().size() else 1)
