class_name Controls
extends RefCounted
## The rows on the Controls page and the input actions each one drives.
## A row's binding is one keyboard key and one controller button; rows the player never changed keep the defaults.

const ROWS := [
	["Move up", [&"ControllerUpMovement", &"ui_up"]],
	["Move down", [&"ControllerDownMovement", &"ui_down"]],
	["Move left", [&"ControllerLeftMovement", &"ui_left"]],
	["Move right", [&"ControllerRightMovement", &"ui_right"]],
	["Confirm / Talk", [&"ui_accept", &"interact"]],
	["Back", [&"ui_cancel"]],
	["Menu", [&"menu"]],
]
const PAD_NAMES := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Select", JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "L-stick", JOY_BUTTON_RIGHT_STICK: "R-stick",
	JOY_BUTTON_DPAD_UP: "D-pad Up", JOY_BUTTON_DPAD_DOWN: "D-pad Down",
	JOY_BUTTON_DPAD_LEFT: "D-pad Left", JOY_BUTTON_DPAD_RIGHT: "D-pad Right",
}


static func _default_events(i: int) -> Array:
	return ProjectSettings.get_setting("input/" + String(ROWS[i][1][0])).events


static func _key_code(e: InputEventKey) -> int:
	return e.physical_keycode if e.physical_keycode != 0 else e.keycode


static func default_value(i: int, kind: String) -> int:
	for e: InputEvent in _default_events(i):
		if kind == "key" and e is InputEventKey:
			return _key_code(e)
		if kind == "pad" and e is InputEventJoypadButton:
			return e.button_index
	return -1


static func value(binds: Dictionary, i: int, kind: String) -> int:
	var row: Dictionary = binds.get(str(i), {})
	return row.get(kind, default_value(i, kind))


## Sets row `i`'s key or button to `code`. A row already using it takes row i's old one (the two swap).
static func rebind(binds: Dictionary, i: int, kind: String, code: int) -> Dictionary:
	var out := binds.duplicate(true)
	var old := value(out, i, kind)
	for j in ROWS.size():
		if j != i and value(out, j, kind) == code:
			_own(out, j)[kind] = old
	_own(out, i)[kind] = code
	return out


static func _own(binds: Dictionary, i: int) -> Dictionary:
	if not binds.has(str(i)):
		binds[str(i)] = {"key": default_value(i, "key"), "pad": default_value(i, "pad")}
	return binds[str(i)]


## Rebuilds the input map: defaults first, then every changed row's key and button. The left stick always stays.
static func apply(binds: Dictionary) -> void:
	InputMap.load_from_project_settings()
	for k: String in binds:
		var i := int(k)
		for action: StringName in ROWS[i][1]:
			for e in InputMap.action_get_events(action):
				if e is InputEventKey or e is InputEventJoypadButton:
					InputMap.action_erase_event(action, e)
			var key := InputEventKey.new()
			key.physical_keycode = binds[k].key
			InputMap.action_add_event(action, key)
			if binds[k].pad >= 0:
				var pad := InputEventJoypadButton.new()
				pad.button_index = binds[k].pad
				InputMap.action_add_event(action, pad)


static func key_name(code: int) -> String:
	return "-" if code < 0 else OS.get_keycode_string(code)


static func pad_name(code: int) -> String:
	return "-" if code < 0 else PAD_NAMES.get(code, "Button %d" % code)
