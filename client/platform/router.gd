extends RefCounted
const DEFAULTS := {
	KEY_LEFT:"left", KEY_A:"left", KEY_RIGHT:"right", KEY_D:"right",
	KEY_UP:"up", KEY_W:"up", KEY_DOWN:"down", KEY_S:"down",
	KEY_ENTER:"confirm", KEY_SPACE:"confirm", KEY_ESCAPE:"back", KEY_X:"gear",
	KEY_M:"Map", KEY_Q:"previous", KEY_E:"next", KEY_TAB:"layout", KEY_F2:"swap",
	KEY_P:"pause", KEY_F3:"rebind", KEY_F4:"picker", KEY_F5:"physical"
}
const PAD := {JOY_BUTTON_A:"confirm",JOY_BUTTON_B:"back",JOY_BUTTON_X:"gear",
	JOY_BUTTON_DPAD_UP:"up",JOY_BUTTON_DPAD_DOWN:"down",JOY_BUTTON_DPAD_LEFT:"left",
	JOY_BUTTON_DPAD_RIGHT:"right",JOY_BUTTON_LEFT_SHOULDER:"previous",JOY_BUTTON_RIGHT_SHOULDER:"next",
	JOY_BUTTON_START:"pause",JOY_BUTTON_BACK:"Map",JOY_BUTTON_Y:"layout",JOY_BUTTON_RIGHT_STICK:"swap"}
var keys := DEFAULTS.duplicate()
var pad := PAD.duplicate()
var held := {}
var axes := {}
var binding := ""
var hint := ""
var prefs := ConfigFile.new()

func _init(load_saved := true) -> void:
	if load_saved and prefs.load("user://layout.cfg") == OK:
		keys = prefs.get_value("controls","keys",keys)
		pad = prefs.get_value("controls","pad",pad)

func clear() -> void:
	held.clear()
	axes.clear()

func route(e: InputEvent) -> String:
	if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
		var axis := Vector2i(e.device,e.axis)
		if absf(e.axis_value) < 0.34:
			axes.erase(axis)
		elif absf(e.axis_value) >= 0.6 and axes.get(axis,0) != signf(e.axis_value):
			axes[axis] = signf(e.axis_value)
			if e.axis == JOY_AXIS_LEFT_X:
				return "left" if e.axis_value < 0 else "right"
			return "up" if e.axis_value < 0 else "down"
		return ""
	var keyboard := e is InputEventKey
	if not keyboard and not e is InputEventJoypadButton:
		return ""
	var code: int = e.keycode if keyboard else e.button_index
	var token := Vector3i(e.device,code,int(keyboard))
	if not e.pressed:
		held.erase(token)
		return ""
	if e.is_echo() or held.has(token):
		return ""
	held[token] = true
	var mapping := keys if keyboard else pad
	if hint != "":
		if code == KEY_ESCAPE:
			hint = ""
			binding = ""
		elif binding.is_empty():
			binding = mapping.get(code,"")
			if binding != "":
				hint = "New input for %s  ·  Esc cancels" % binding
		elif mapping.has(code) and mapping[code] != binding:
			hint = "Used by %s. Try another input." % mapping[code]
		else:
			mapping[code] = binding
			prefs.set_value("controls","keys",keys)
			prefs.set_value("controls","pad",pad)
			prefs.save("user://layout.cfg")
			hint = ""
			binding = ""
		return ""
	return mapping.get(code,"")
