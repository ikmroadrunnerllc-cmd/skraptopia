extends Node

signal run_done(result: String)

const CLUNK_SOUND := preload("res://assets/audio/game/sfx/battle/enemy_hit.wav")
const WIND_SOUND := preload("res://assets/audio/game/sfx/battle/wind_up_charge.wav")
const CRASH_SOUND := preload("res://assets/audio/game/sfx/battle/zephyrion_crumble.wav")
const TOOT_SOUND := preload("res://assets/audio/game/sfx/ui/confirm.wav")
const SPEED := 70.0
const FIRST_LINES := [
	["Casimir", "A whole yard of tracks. I sense a puzzle."],
	["Demari", "That's the Conductor's whistle! It's stuck on the little engine's smokestack."],
]

var ways := {"S1": 0, "S2": 0, "S3": 0}
var running := false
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
	var whistle := _level.get_node_or_null("Whistle") as Area2D
	if GameState.has_flag(&"yard_toot"):
		_engine.position = _center(_tracks["s3_north"][-1])
		_engine.get_node("Whistle").hide()
	elif whistle:
		whistle.hide()
		whistle.set_deferred("monitoring", false)
	var chest := _level.get_node_or_null("YardChest") as Area2D
	if GameState.has_flag(&"yard_crates_down"):
		_scatter_crates(false)
	elif chest:
		chest.hide()
		chest.set_deferred("monitoring", false)
	GameState.flag_set.connect(func(id: StringName) -> void: if id == &"yard_chest": GameState.add_buttons(60))
	if not GameState.has_flag(&"switch_yard_seen"):
		(_level.get_node("YardTalk") as Area2D).body_entered.connect(_on_first_visit)


func flip(nm: String) -> void:
	if running or GameState.is_locked():
		return
	ways[nm] = 1 - ways[nm]
	_sound(CLUNK_SOUND, -6.0, 0.7)
	_show_switch(nm)


func wind() -> void:
	if running or GameState.is_locked():
		return
	if GameState.has_flag(&"yard_toot"):
		await _say("", "The little engine rests at the platform.")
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
	var path: Array = _tracks["start"].duplicate()
	var result := ""
	if ways["S1"] == 0:
		_join(path, "s1_east")
		result = "bumper"
	else:
		_join(path, "s1_north")
		if ways["S2"] == 0:
			_join(path, "s2_north")
			result = "crates"
		else:
			_join(path, "s2_east")
			if ways["S3"] == 1:
				_join(path, "s3_north")
				result = "platform"
			else:
				_join(path, "s3_south")
				path.append(_tracks["start"][0])
				result = "loop"
	await _drive(path)
	match result:
		"bumper":
			_sound(CLUNK_SOUND, -2.0, 0.5)
			_shake(0.25, 3.0)
			await _say("", "BONK! The engine hits the bumper and chugs back.")
			await _drive(_back(path))
		"crates":
			_sound(CRASH_SOUND, -2.0, 1.2)
			_shake(0.35, 4.0)
			if not GameState.has_flag(&"yard_crates_down"):
				GameState.set_flag(&"yard_crates_down")
				_scatter_crates(true)
				await _say("", "CRASH! The crates tumble down, and a chest falls out!")
			else:
				await _say("", "BONK! The engine bumps the crates and chugs back.")
			await _drive(_back(path))
		"platform":
			await _toot()
	await _back_to_player()
	running = false
	GameState.unlock(&"cutscene")
	run_done.emit(result)


func _toot() -> void:
	GameState.set_flag(&"yard_toot")
	var steam := _engine.get_node("Steam") as CPUParticles2D
	steam.amount = 24
	steam.emitting = true
	_sound(TOOT_SOUND, 0.0, 0.6)
	_shake(0.2, 2.0)
	var whistle_look := _engine.get_node("Whistle") as Node2D
	var whistle := _level.get_node_or_null("Whistle") as Area2D
	if whistle:
		var from := _engine.position + whistle_look.position
		var to := whistle.position
		whistle_look.hide()
		whistle.position = from
		whistle.show()
		var arc := create_tween()
		arc.tween_method(func(k: float) -> void: whistle.position = from.lerp(to, k) + Vector2(0, -30 * sin(k * PI)), 0.0, 1.0, 0.6)
		await arc.finished
		whistle.set_deferred("monitoring", true)
	await _say("", "TOOT! The whistle pops off the smokestack and lands on the platform!")
	steam.emitting = false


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


func _drive(cells: Array) -> void:
	var steam := _engine.get_node("Steam") as CPUParticles2D
	steam.emitting = true
	var t := create_tween()
	var at := _engine.position
	for c: Vector2i in cells:
		var p := _center(c)
		if p.distance_to(at) < 0.5:
			continue
		t.tween_property(_engine, "position", p, at.distance_to(p) / SPEED)
		at = p
	await t.finished
	steam.emitting = false


func _join(path: Array, piece: String) -> void:
	var cells: Array = _tracks[piece]
	for i in range(1, cells.size()):
		path.append(cells[i])


func _back(path: Array) -> Array:
	var out := path.duplicate()
	out.reverse()
	return out


func _show_switch(nm: String) -> void:
	var sw: Dictionary = _switches[nm]
	var cells: Array = _tracks[sw.ways[ways[nm]]]
	var dir := Vector2(cells[1] - cells[0]).normalized()
	(_level.get_node(nm + "Arrow") as Node2D).rotation = dir.angle()
	(_level.get_node("Levers/%s/Handle" % nm) as Node2D).rotation = -0.5 if ways[nm] == 0 else 0.5


func _scatter_crates(animate: bool) -> void:
	var pile := _level.get_node("CratePile") as Node2D
	var chest := _level.get_node_or_null("YardChest") as Area2D
	for i in pile.get_child_count():
		var crate := pile.get_child(i) as Node2D
		var to := crate.position + Vector2((i - 1.5) * 14.0, -6.0 if i == 3 else 4.0)
		if animate:
			var t := create_tween().set_parallel()
			t.tween_property(crate, "position", to, 0.4).set_trans(Tween.TRANS_BACK)
			t.tween_property(crate, "rotation", (i - 1.5) * 0.4, 0.4)
		else:
			crate.position = to
			crate.rotation = (i - 1.5) * 0.4
	if chest:
		chest.show()
		chest.set_deferred("monitoring", true)


func _on_first_visit(body: Node) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"switch_yard_seen"):
		return
	GameState.set_flag(&"switch_yard_seen")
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
