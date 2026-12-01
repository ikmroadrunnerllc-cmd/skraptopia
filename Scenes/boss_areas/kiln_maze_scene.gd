extends Node

const THUD_SOUND := preload("res://assets/audio/game/sfx/battle/enemy_hit.wav")
const CHIME_SOUND := preload("res://assets/audio/game/sfx/ui/confirm.wav")
const GATE_SOUND := preload("res://assets/audio/game/sfx/battle/zephyrion_crumble.wav")
const INTRO_LINES := [
	["Casimir", "Three urns. Three marks on the floor. I sense a pattern."],
	["", "Demari sketches the maze in the notebook."],
	["Asmara", "Think before you push. Clay urns don't bounce back."],
]

var _level: Node2D
var _puzzle: BlockPuzzle
var _spots: Array[Vector2] = []
var _plates: Array[Node2D] = []
var _blocks: Array[Node2D] = []
var _lit: Array[bool] = [false, false, false]
var _opened := false


func _ready() -> void:
	_level = get_parent() as Node2D
	_puzzle = _level.get_node("MazePuzzle") as BlockPuzzle
	_spots = _puzzle.spots
	for i in _spots.size():
		_plates.append(_level.get_node("Plates/Plate%d" % i) as Node2D)
	_lit.resize(_plates.size())
	for p in _puzzle.blocks:
		var b := _puzzle.get_node(p) as PushBlock
		_blocks.append(b)
		b.pushed.connect(_on_pushed)
	_puzzle.was_reset.connect(_refresh.bind(false))
	_opened = GameState.has_flag(&"kiln_maze_open")
	_refresh(false)
	GameState.flag_set.connect(_on_flag)
	if not GameState.has_flag(&"kiln_maze_seen"):
		(_level.get_node("MazeTalk") as Area2D).body_entered.connect(_on_maze_talk)


func _on_pushed() -> void:
	_sfx(THUD_SOUND)
	_refresh(true)


func _refresh(play_chime: bool) -> void:
	var newly_lit := false
	var count := 0
	for i in _plates.size():
		var on := false
		for b in _blocks:
			if b.position.distance_to(_spots[i]) <= 1.0:
				on = true
				break
		if on:
			count += 1
		if on and not _lit[i] and play_chime:
			newly_lit = true
		_lit[i] = on
		var glow := _plates[i].get_node_or_null("Glow") as CanvasItem
		if glow:
			glow.visible = on
		_plates[i].modulate = Color(1.5, 1.0, 0.55) if on else Color(1.0, 0.92, 0.88)
	if newly_lit:
		_sfx(CHIME_SOUND)
		var opened_msg := ""
		if _lit.size() > 2 and _lit[2] and not GameState.has_flag(&"kiln_gate_1"):
			GameState.set_flag(&"kiln_gate_1")
			_sfx(GATE_SOUND)
			_shake(0.2, 3.0)
			opened_msg = "Click! The west gate rumbles open! (%d of %d)" % [count, _plates.size()]
		elif _lit.size() > 1 and _lit[1] and not GameState.has_flag(&"kiln_gate_2"):
			GameState.set_flag(&"kiln_gate_2")
			_sfx(GATE_SOUND)
			_shake(0.2, 3.0)
			opened_msg = "Click! The north hall gate rumbles open! (%d of %d)" % [count, _plates.size()]
		if opened_msg != "" and count < _plates.size():
			var d := DialogueData.new()
			d.lines.append(opened_msg)
			await Dialogue.play(d)
		elif count < _plates.size() and not GameState.has_flag(&"kiln_maze_open"):
			var d := DialogueData.new()
			d.lines.append("Click! %d of %d plates lit. Light all %d to open the north kiln gate." % [count, _plates.size(), _plates.size()])
			await Dialogue.play(d)


func _on_flag(id: StringName) -> void:
	var gate_name: String = {&"kiln_gate_1": "Gate1", &"kiln_gate_2": "Gate2", &"kiln_maze_open": "KilnGate"}.get(id, "")
	if gate_name != "":
		_gate_sparks(_level.get_node_or_null(gate_name))
	if id == &"kiln_maze_open" and not _opened:
		_opened = true
		_sfx(GATE_SOUND)
		_shake(0.3, 4.0)


func _on_maze_talk(body: Node) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"kiln_maze_seen"):
		return
	GameState.set_flag(&"kiln_maze_seen")
	for entry in INTRO_LINES:
		var d := DialogueData.new()
		d.speaker = entry[0]
		d.lines.append(entry[1])
		await Dialogue.play(d)


# A one-shot burst of sparks across the bars of a gate that just opened
func _gate_sparks(gate: Node) -> void:
	if gate == null:
		return
	var bars := gate.get_children().filter(func(c: Node) -> bool: return c is Sprite2D)
	if bars.is_empty():
		return
	var mid := Vector2.ZERO
	for b: Sprite2D in bars:
		mid += b.position + Vector2(8, 8)
	mid /= bars.size()
	var p := CPUParticles2D.new()
	p.position = mid
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 24
	p.lifetime = 0.7
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(bars.size() * 8, 6)
	p.direction = Vector2.UP
	p.spread = 70.0
	p.gravity = Vector2(0, 160)
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 90.0
	p.color = Color(1.0, 0.75, 0.3)
	_level.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _sfx(stream: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = -4.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _shake(duration: float, amount: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if not cam:
		return
	var t := create_tween()
	var steps := maxi(2, int(duration / 0.05))
	for i in steps:
		t.tween_property(cam, "offset", Vector2(randf_range(-amount, amount), randf_range(-amount, amount)), 0.05)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.04)
