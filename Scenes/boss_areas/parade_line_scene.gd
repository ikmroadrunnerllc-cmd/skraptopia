extends Node

signal run_done(result: String)

const CLUNK_SOUND := preload("res://assets/audio/game/sfx/battle/enemy_hit.wav")
const WIND_SOUND := preload("res://assets/audio/game/sfx/battle/wind_up_charge.wav")
const TOOT_SOUND := preload("res://assets/audio/game/sfx/ui/confirm.wav")
const DENIED_SOUND := preload("res://assets/audio/game/sfx/ui/denied.wav")
const DRUM_SOUND := preload("res://assets/audio/game/sfx/battle/march_order.wav")
const JET_SOUND := preload("res://assets/audio/game/sfx/battle/eraser_blast.wav")
const SPEED := 120.0
const SPACING := 18.0
const ORDER := ["red", "white", "blue"]
const FIRST_LINES := [
	["Demari", "Those are the parade floats. Red, white and blue, all over the place."],
	["Casimir", "A parade without floats is just people walking."],
]

var ways := {"S1": 0, "S2": 0, "S3": 0}
var running := false
var train: Array[Node2D] = []
var _level: Node2D
var _tracks: Dictionary
var _switches: Dictionary
var _engine: Node2D
var _player_cam: Camera2D
var _ride_cam: Camera2D


func _ready() -> void:
	_level = get_parent() as Node2D
	_tracks = _level.get_meta("tracks")
	_switches = _level.get_meta("switches")
	_engine = _level.get_node("Engine") as Node2D
	(_engine.get_node("Sprite2D") as CanvasItem).hide()
	for nm: String in _switches:
		(_level.get_node("Levers/%s/Sprite2D" % nm) as CanvasItem).hide()
		(_level.get_node("Levers/" + nm) as UsePoint).used.connect(flip.bind(nm))
		_show_switch(nm)
	(_engine as UsePoint).used.connect(wind)
	for color: String in ORDER:
		if GameState.has_flag(StringName("float_" + color)):
			train.append(_float(color))
	var boss := _level.get_node_or_null("Boss") as Node2D
	if GameState.has_flag(&"parade_started"):
		_place(_route(_stage_cells()), _length(_route(_stage_cells())))
		if boss:
			boss.position = (_level.get_node("BossLanding") as Node2D).position
	else:
		_place(_route([]), _start_distance())
		if boss:
			boss.process_mode = Node.PROCESS_MODE_DISABLED
	if not GameState.has_flag(&"parade_line_seen"):
		(_level.get_node("LineTalk") as Area2D).body_entered.connect(_on_first_visit)
	if GameState.is_defeated("boss_captain_crackjack"):
		SceneManager.present_next()


func flip(nm: String) -> void:
	if running or GameState.is_locked():
		return
	ways[nm] = 1 - ways[nm]
	_sound(CLUNK_SOUND, -6.0, 0.7)
	_show_switch(nm)


func wind() -> void:
	if running or GameState.is_locked():
		return
	if GameState.has_flag(&"parade_started"):
		await _say("", "The parade train rests by the stage.")
		return
	running = true
	GameState.lock(&"cutscene")
	_sound(WIND_SOUND, -4.0, 1.3)
	var key := _engine.get_node("Key") as Node2D
	var spin := create_tween()
	spin.tween_property(key, "rotation", TAU * 2, 0.6)
	await spin.finished
	key.rotation = 0.0
	_follow_engine()
	var target := _target()
	var cells: Array = _stage_cells() if target == "stage" else _side_cells(target)
	var path := _route(cells)
	var home := _start_distance()
	var end := _length(path)
	await _drive(path, home, end)
	var result := target
	if target == "stage":
		if train.size() == ORDER.size():
			await _parade()
			result = "parade"
		else:
			_sound(DENIED_SOUND, -2.0, 1.0)
			await _say("Nutcracker Cadet", "No floats, no parade! Back you go!")
			await _drive(path, end, home)
	else:
		var flag := StringName("float_" + target)
		if GameState.has_flag(flag):
			_sound(CLUNK_SOUND, -2.0, 0.5)
			_shake(0.25, 3.0)
			await _say("", "BONK! The engine hits the bumper and chugs back.")
			result = "empty"
		elif ORDER[train.size()] != target:
			_sound(TOOT_SOUND, 0.0, 1.8)
			await _say("Nutcracker Cadet", "Halt! Red leads the parade, then white, then blue!")
			result = "wrong"
		else:
			await _couple(target, path, end)
			result = "coupled"
		await _drive(path, end, home)
	await _back_to_player()
	running = false
	GameState.unlock(&"cutscene")
	run_done.emit(result)


func _target() -> String:
	if ways["S1"] == 1:
		return "blue"
	if ways["S2"] == 1:
		return "red"
	if ways["S3"] == 1:
		return "white"
	return "stage"


func _side_cells(color: String) -> Array:
	var cells: Array = []
	var pieces := {"blue": ["s1", "blue"], "red": ["s1", "s2", "red"], "white": ["s1", "s2", "s3", "white"]}
	for piece: String in pieces[color]:
		_join(cells, piece)
	return cells


func _stage_cells() -> Array:
	var cells: Array = []
	for piece: String in ["s1", "s2", "s3", "stage"]:
		_join(cells, piece)
	return cells


## The full polyline for a run: the yard tail behind the start, then the chosen track.
func _route(cells: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for c: Vector2i in _tracks["tail"]:
		pts.append(_center(c))
	for c: Vector2i in cells:
		if pts[-1].distance_to(_center(c)) > 0.5:
			pts.append(_center(c))
	return pts


func _start_distance() -> float:
	return _length(_route([]))


func _length(pts: PackedVector2Array) -> float:
	var total := 0.0
	for i in range(1, pts.size()):
		total += pts[i - 1].distance_to(pts[i])
	return total


func _point_at(pts: PackedVector2Array, d: float) -> Vector2:
	d = maxf(d, 0.0)
	for i in range(1, pts.size()):
		var seg := pts[i - 1].distance_to(pts[i])
		if d <= seg:
			return pts[i - 1].lerp(pts[i], d / seg)
		d -= seg
	return pts[-1]


## Puts the engine `d` pixels along the route and each coupled float one car-length further back.
func _place(pts: PackedVector2Array, d: float) -> void:
	_engine.position = _point_at(pts, d)
	for i in train.size():
		train[i].position = _point_at(pts, d - (i + 1) * SPACING) + Vector2(0, 4)


func _drive(pts: PackedVector2Array, from: float, to: float) -> void:
	var steam := _engine.get_node("Steam") as CPUParticles2D
	steam.emitting = true
	var t := create_tween()
	t.tween_method(func(d: float) -> void: _place(pts, d), from, to, absf(to - from) / SPEED)
	await t.finished
	steam.emitting = false


func _couple(color: String, pts: PackedVector2Array, end: float) -> void:
	var car := _float(color)
	var from := car.position
	var to := _point_at(pts, end - (train.size() + 1) * SPACING) + Vector2(0, 4)
	var hop := create_tween()
	hop.tween_method(func(k: float) -> void: car.position = from.lerp(to, k) + Vector2(0, -18 * sin(k * PI)), 0.0, 1.0, 0.45)
	await hop.finished
	train.append(car)
	GameState.set_flag(StringName("float_" + color))
	_sound(CLUNK_SOUND, 0.0, 0.9)
	_shake(0.15, 2.0)
	await _say("", "Clunk! The %s float hooks on." % color)


## The full train reaches the stage: drums, flags, confetti, then the Orc Knight jets down.
func _parade() -> void:
	GameState.set_flag(&"parade_started")
	var steam := _engine.get_node("Steam") as CPUParticles2D
	steam.amount = 24
	steam.emitting = true
	_sound(TOOT_SOUND, 0.0, 0.6)
	for i in 3:
		_sound(DRUM_SOUND, -4.0, 0.9 + i * 0.1)
		_shake(0.12, 1.5)
		await get_tree().create_timer(0.3).timeout
	(_level.get_node("Confetti") as CPUParticles2D).emitting = true
	await _say("", "The parade train rolls up to the stage. Drums! Flags! Confetti!")
	steam.emitting = false
	var boss := _level.get_node_or_null("Boss") as Node2D
	if boss:
		var land := (_level.get_node("BossLanding") as Node2D).position
		var start := boss.position
		if _ride_cam:
			_ride_cam.reparent(_level)
			_ride_cam.make_current()
			var pan := create_tween()
			pan.tween_property(_ride_cam, "global_position", start + Vector2(0, 20), 0.5)
			await pan.finished
		_sound(JET_SOUND, -2.0, 0.6)
		var smoke := _smoke(start)
		var lift := create_tween()
		for i in 6:
			lift.tween_property(boss, "position:x", start.x + (2 if i % 2 == 0 else -2), 0.05)
		lift.tween_property(boss, "position:y", start.y - 40, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await lift.finished
		var top := boss.position
		var fly := create_tween()
		fly.tween_method(func(k: float) -> void: boss.position = top.lerp(land, k) + Vector2(0, -24 * sin(k * PI)), 0.0, 1.0, 0.6)
		fly.parallel().tween_property(smoke, "position", land, 0.6)
		await fly.finished
		smoke.emitting = false
		_smoke(land)
		_sound(JET_SOUND, 0.0, 0.4)
		_shake(0.5, 5.0)
		await _say("Giant Mecha Orc Knight", "WHO started MY parade without ME?!")
		boss.process_mode = Node.PROCESS_MODE_INHERIT
	(_level.get_node("Confetti") as CPUParticles2D).emitting = false


func _smoke(at: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = at
	p.z_index = 2
	p.amount = 24
	p.lifetime = 0.9
	p.explosiveness = 0.3
	p.direction = Vector2.DOWN
	p.spread = 60.0
	p.gravity = Vector2(0, -30)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 50.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = Color(0.85, 0.85, 0.88, 0.8)
	_level.add_child(p)
	p.emitting = true
	get_tree().create_timer(3.0).timeout.connect(p.queue_free)
	return p


func _float(color: String) -> Node2D:
	return _level.get_node("Floats/" + color.capitalize()) as Node2D


## A camera that rides along with the engine so the whole run stays on screen.
func _follow_engine() -> void:
	_player_cam = get_viewport().get_camera_2d()
	if _player_cam == null:
		return
	_ride_cam = Camera2D.new()
	_ride_cam.zoom = _player_cam.zoom
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_ride_cam.set_limit(side, _player_cam.get_limit(side))
	_ride_cam.position_smoothing_enabled = true
	_ride_cam.position_smoothing_speed = 4.0
	_engine.add_child(_ride_cam)
	_ride_cam.make_current()


func _back_to_player() -> void:
	if _ride_cam == null:
		return
	var view := _ride_cam.get_screen_center_position()
	_ride_cam.reparent(_level)
	_ride_cam.make_current()
	_ride_cam.position_smoothing_enabled = false
	_ride_cam.global_position = view
	var t := create_tween()
	t.tween_property(_ride_cam, "global_position", _player_cam.get_screen_center_position(), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_player_cam.make_current()
	_ride_cam.queue_free()
	_ride_cam = null


func _join(path: Array, piece: String) -> void:
	var cells: Array = _tracks[piece]
	for i in range(1 if not path.is_empty() else 0, cells.size()):
		path.append(cells[i])


func _show_switch(nm: String) -> void:
	var sw: Dictionary = _switches[nm]
	var cells: Array = _tracks[sw.ways[ways[nm]]]
	var dir := Vector2(cells[1] - cells[0]).normalized()
	(_level.get_node(nm + "Arrow") as Node2D).rotation = dir.angle()
	(_level.get_node("Levers/%s/Handle" % nm) as Node2D).rotation = -0.5 if ways[nm] == 0 else 0.5


func _on_first_visit(body: Node) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"parade_line_seen"):
		return
	GameState.set_flag(&"parade_line_seen")
	for line in FIRST_LINES:
		await _say(line[0], line[1])


func _center(c: Vector2i) -> Vector2:
	return Vector2(c.x * 16 + 8, c.y * 16 + 8)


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


func _say(speaker: String, text: String) -> void:
	var d := DialogueData.new()
	d.speaker = speaker
	d.lines.append(text)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame
