extends Node

const AMBUSH_ID := "oil_pit_tackle_box"
const CREAK_SOUND := preload("res://assets/audio/game/sfx/battle/wind_up_charge.wav")
const GLUG_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const BOX_LINES := [
	["Demari", "That's Bobber's tackle box. It's been leaking for years."],
	["Casimir", "Mind your boots."],
]

var _level: Node2D
var _hop: HopGrid
var _time := 0.0
var _ripples: Array[Sprite2D] = []


func _ready() -> void:
	_level = get_parent() as Node2D
	_hop = _level.get_node("HopGrid") as HopGrid
	for c in _level.get_node("OilRipples").get_children():
		_ripples.append(c as Sprite2D)
	for c in _level.get_node("Sheen").get_children():
		_drift(c as Control)
	if GameState.has_flag(&"oil_pit_drained"):
		_hop.drain(false)
	elif GameState.has_flag(&"oil_can_found"):
		# The ambush must be won before the oil drains; if it wasn't, it springs again.
		if GameState.is_defeated(AMBUSH_ID):
			_after_can.call_deferred()
		else:
			_ambush.call_deferred()
	else:
		GameState.flag_set.connect(_on_flag)
	if not GameState.has_flag(&"oil_box_seen"):
		(_level.get_node("BoxTalk") as Area2D).body_entered.connect(_on_box_talk)
	(_level.get_node("Valve") as UsePoint).used.connect(_on_valve)
	if GameState.has_flag(&"oil_valve_open"):
		(_level.get_node("Valve/Look") as Node2D).rotation = PI
	_bubbles()


func _process(delta: float) -> void:
	_time += delta
	var f := int(_time * 5.0) % 4
	for s in _ripples:
		s.frame = (f + s.get_index()) % 4


func _drift(n: Control) -> void:
	var home := n.position
	var t := create_tween().set_loops()
	t.tween_property(n, "position", home + Vector2(randf_range(10, 24), randf_range(-3, 3)), randf_range(2.5, 4.0)).set_trans(Tween.TRANS_SINE)
	t.tween_property(n, "position", home, randf_range(2.5, 4.0)).set_trans(Tween.TRANS_SINE)


func _bubbles() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(0.4, 0.9)).timeout
		var cell := Vector2i(randi_range(_hop.oil_rect.position.x, _hop.oil_rect.end.x - 1), randi_range(_hop.oil_rect.position.y, _hop.oil_rect.end.y - 1))
		if not _hop.is_oil(cell):
			continue
		var b := ColorRect.new()
		b.color = Color(0.45, 0.4, 0.5)
		b.size = Vector2(3, 3)
		b.position = Vector2(cell * 16) + Vector2(randf_range(3, 12), randf_range(3, 12))
		b.z_index = -1
		_level.add_child(b)
		var t := b.create_tween()
		t.tween_property(b, "scale", Vector2(1.6, 1.6), 0.5)
		t.tween_property(b, "modulate:a", 0.0, 0.15)
		t.tween_callback(b.queue_free)


func _on_flag(id: StringName) -> void:
	if id == &"oil_can_found":
		_ambush.call_deferred()


func _ambush() -> void:
	await _wait_dialogue()
	GameState.lock(&"cutscene")
	var box := _level.get_node("TackleBox") as Node2D
	_sound(CREAK_SOUND, 0.0, 0.7)
	var t := create_tween()
	for k in 6:
		t.tween_property(box, "position:x", 2.0 if k % 2 == 0 else -2.0, 0.06)
	t.tween_property(box, "position:x", 0.0, 0.06)
	t.tween_property(box, "position:y", -6.0, 0.1)
	t.tween_property(box, "position:y", 0.0, 0.1)
	await t.finished
	_hop.splash((box.get_node("Box/Box0") as Node2D).global_position, 1.2)
	_sound(GLUG_SOUND, 2.0, 0.6)
	await get_tree().create_timer(0.3).timeout
	GameState.unlock(&"cutscene")
	if GameState.is_defeated(AMBUSH_ID):
		_after_can()
		return
	var pool: Array = [load("res://data/enemies/clay_sludge.tres"), load("res://data/enemies/pipe_spider.tres"), load("res://data/enemies/frost_spider.tres")]
	var group: Array = [pool[2]]
	for i in randi_range(0, 2):
		group.append(pool.pick_random())
	SceneManager.start_battle(group, AMBUSH_ID, "woods", false)


func _after_can() -> void:
	await _wait_dialogue()
	GameState.lock(&"cutscene")
	await _say("Asmara", "Got it. Now let's get off this muck before it gets us.")
	_sound(GLUG_SOUND, 0.0, 0.5)
	_shake(0.8, 3.0)
	await _hop.drain(true)
	GameState.set_flag(&"oil_pit_drained")
	GameState.unlock(&"cutscene")


## Turning the drain valve lowers the oil over the north-east line of lead sinkers.
func _on_valve() -> void:
	if GameState.has_flag(&"oil_valve_open"):
		await _say("", "The valve is open as far as it goes.")
		return
	GameState.lock(&"cutscene")
	var look := _level.get_node("Valve/Look") as Node2D
	_sound(CREAK_SOUND, 0.0, 0.5)
	var t := create_tween()
	t.tween_property(look, "rotation", PI, 0.9).set_trans(Tween.TRANS_SINE)
	await t.finished
	_sound(GLUG_SOUND, 2.0, 0.45)
	_shake(0.6, 2.5)
	GameState.set_flag(&"oil_valve_open")
	await get_tree().create_timer(1.2).timeout
	GameState.unlock(&"cutscene")
	await _say("", "Glug... The oil drops a little, and a line of lead sinkers rises out of the muck to the north.")


func _on_box_talk(body: Node2D) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"oil_box_seen"):
		return
	GameState.set_flag(&"oil_box_seen")
	await _wait_dialogue()
	GameState.lock(&"cutscene")
	for line in BOX_LINES:
		await _say(line[0], line[1])
	GameState.unlock(&"cutscene")


func _sound(stream: AudioStream, db: float, pitch: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _shake(seconds: float, power: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var t := create_tween()
	t.tween_method(func(k: float) -> void: cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * power * (1.0 - k), 0.0, 1.0, seconds)
	t.tween_callback(func() -> void: cam.offset = Vector2.ZERO)


func _wait_dialogue() -> void:
	while Dialogue.is_active() or SceneManager.busy:
		await get_tree().process_frame


func _say(speaker: String, text: String) -> void:
	var d := DialogueData.new()
	d.speaker = speaker
	d.lines.append(text)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame
