class_name BlockPuzzle
extends Node2D

@export var blocks: Array[NodePath] = []
@export var spots: Array[Vector2] = []
@export var hidden_until: StringName = &"blocks_recovered"
@export var always_shown: int = 3
@export var flag: StringName = &"alley_open"


func _ready() -> void:
	for p in blocks:
		(get_node(p) as PushBlock).pushed.connect(_check)
	GameState.flag_set.connect(func(_id: StringName) -> void: _apply())
	_apply()
	if GameState.has_flag(flag):
		for i in blocks.size():
			(get_node(blocks[i]) as Node2D).position = spots[i]


func _apply() -> void:
	var on := GameState.has_flag(hidden_until)
	for i in blocks.size():
		if i == always_shown:
			continue
		var b := get_node(blocks[i]) as Node2D
		b.visible = on
		b.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func is_solved() -> bool:
	for i in blocks.size():
		if (get_node(blocks[i]) as Node2D).position.distance_to(spots[i]) > 1.0:
			return false
	return true


func reset() -> void:
	for p in blocks:
		var b := get_node(p) as PushBlock
		b.position = b.start


func _check() -> void:
	if GameState.has_flag(flag) or not GameState.has_flag(hidden_until) or not is_solved():
		return
	GameState.set_flag(flag)
	var d := DialogueData.new()
	d.lines.append("Click! The alley gate swings open.")
	await Dialogue.play(d)
