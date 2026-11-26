class_name FlagSwitch
extends Node2D
## Shows this node (and turns on its collisions and scripts) only when every flag in `flags` is set.
## With `show_when_set` off it works the other way: it disappears once the flags are set (a gate opening).

@export var flags: Array[StringName] = []
@export var show_when_set: bool = true


func _ready() -> void:
	GameState.flag_set.connect(func(_id: StringName) -> void: _apply())
	_apply()


func _apply() -> void:
	var all_set := flags.all(func(f: StringName) -> bool: return GameState.has_flag(f))
	var on := all_set == show_when_set
	visible = on
	process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
