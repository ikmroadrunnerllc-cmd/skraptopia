extends Node

signal run_done(result: String)

const SPLASH := preload("res://assets/items/creek/splash.png")
const SPLASH_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const THUNK_SOUND := preload("res://assets/audio/game/sfx/battle/enemy_hit.wav")
const BOING_SOUND := preload("res://assets/audio/game/sfx/battle/wind_up_charge.wav")
const TOOT_SOUND := preload("res://assets/audio/game/sfx/ui/confirm.wav")
const CLAY_TINT := Color(0.85, 0.6, 0.42)
const POND_LINES := [
	["Casimir", "A boat, a pond, and three gates. I sense a pattern."],
	["Demari", "And a spring. Sitting in the boat. Of course."],
	["", "Demari sketches the channels in the notebook."],
]
const DRAIN_ROW_SECONDS := 0.2
const STREAM_TOP := Vector2(25.5 * 16, 9 * 16)
const SPEED := 60.0
const PIPE_OUT := Vector2i(18, 3)

var ways := {}
var running := false
var _level: Node2D
var _water: Dictionary
var _gates: Dictionary
var _boat: Node2D
var _player_cam: Camera2D
var _ride_cam: Camera2D
var _time := 0.0
var _anims: Array[Sprite2D] = []


func _ready() -> void:
	_level = get_parent() as Node2D
	_water = _level.get_meta("gate_water")
	_gates = _level.get_meta("gates")
	ways = (_level.get_meta("gate_start") as Dictionary).duplicate()
	_boat = _level.get_node("Boat") as Node2D
	for group in ["PondFish", "PondRipples", "Stream"]:
		for c in _level.get_node(group).get_children():
			if c is Sprite2D:
				_anims.append(c)
	_anims.append(_level.get_node("Whirlpool") as Sprite2D)
	_swim(_level.get_node("PondFish/Dace") as Sprite2D, 70.0)
	_swim(_level.get_node("PondFish/Catfish") as Sprite2D, -60.0)
	for nm: String in _gates:
		(_level.get_node("Levers/%s/Sprite2D" % nm) as CanvasItem).hide()
		(_level.get_node("Levers/" + nm) as UsePoint).used.connect(flip.bind(nm))
	(_boat.get_node("Sprite2D") as CanvasItem).hide()
	(_boat as UsePoint).used.connect(wind)
	var spring := _level.get_node_or_null("NewSpring") as Area2D
	if GameState.has_flag(&"clay_boat_docked"):
		for nm: String in ways:
			ways[nm] = 1
		var land: Array = _water["land"]
		_boat.position = _center(land[-1])
		_boat.get_node("Spring").hide()
	elif spring:
		spring.hide()
		spring.set_deferred("monitoring", false)
	if QuestManager.get_state(&"oil_spring") == QuestManager.State.NOT_STARTED:
		_boat_visible(false)
		QuestManager.quest_started.connect(func(q: QuestData) -> void: if q.id == &"oil_spring": _boat_visible(true))
	_show_water()
	if GameState.has_flag(&"bank_dammed"):
		_dry_now()
	else:
		GameState.flag_set.connect(_on_flag)
	if not GameState.has_flag(&"clay_dam_seen"):
		(_level.get_node("PondTalk") as Area2D).body_entered.connect(_on_pond_talk)
	(_level.get_node("SecretPass") as Area2D).body_entered.connect(_on_secret)


func _process(delta: float) -> void:
	_time += delta
	var f := int(_time * 6.0) % 4
	for s in _anims:
		if is_instance_valid(s):
			s.frame = (f + s.get_index()) % 4
	(_level.get_node("Whirlpool") as Node2D).rotation = _time * 4.0
	for i in 3:
		var spill := _level.get_node("Spills/Spill%d" % i) as Node2D
		for k in 3:
			var streak := spill.get_node("Streak%d" % k) as ColorRect
			streak.position.y = fmod(_time * 40.0 + k * 9.0, 26.0)


func _boat_visible(on: bool) -> void:
	_boat.visible = on
	(_boat.get_node("InteractionZone") as Area2D).set_deferred("monitoring", on)
	var spring := _level.get_node_or_null("NewSpring") as Area2D
	if spring and not GameState.has_flag(&"clay_boat_docked"):
		spring.hide.call_deferred()
		spring.set_deferred("monitoring", false)


func route() -> Array[String]:
	var out: Array[String] = ["top"]
	for nm: String in ["G1", "G2", "G3"]:
		var seg: String = _gates[nm].ways[ways[nm]]
		out.append(seg)
		if ways[nm] == 0 or nm == "G3":
			break
	return out


func flip(nm: String) -> void:
	if running or GameState.is_locked():
		return
	if GameState.has_flag(&"clay_boat_docked"):
		await _say("", "The gates are stuck fast now. The boat is safe at the landing.")
		return
	ways[nm] = 1 - ways[nm]
	if _player_in_water():
		ways[nm] = 1 - ways[nm]
		await _say("", "Better step out of the channel first!")
		return
	_sound(THUNK_SOUND, -6.0, 0.7)
	_sound(SPLASH_SOUND, -10.0, 1.3)
	_show_water()


func _player_in_water() -> bool:
	var player := _level.get_node_or_null("player") as Node2D
	if player == null:
		return false
	var cell := Vector2i(floori(player.global_position.x / 16.0), floori(player.global_position.y / 16.0))
	for seg in route():
		if cell in _water[seg] and cell.y > 5:
			return true
	return false


func _show_water() -> void:
	var wet := route()
	for seg: String in _water:
		var body := _level.get_node("Channels/" + seg) as StaticBody2D
		var on := seg in wet
		for c in body.get_children():
			if c is CollisionShape2D:
				(c as CollisionShape2D).set_deferred("disabled", not on)
			elif c is CanvasItem:
				(c as CanvasItem).visible = on
	for nm: String in _gates:
		var cells: Array = _water[_gates[nm].ways[ways[nm]]]
		var dir := Vector2(cells[1] - cells[0]).normalized()
		(_level.get_node(nm + "Arrow") as Node2D).rotation = dir.angle()
		(_level.get_node("Levers/%s/Handle" % nm) as Node2D).rotation = -0.5 if ways[nm] == 0 else 0.5


func wind() -> void:
	if running or GameState.is_locked() or not _boat.visible:
		return
	if GameState.has_flag(&"clay_boat_docked"):
		await _say("", "The little boat rests at the landing.")
		return
	running = true
	GameState.lock(&"cutscene")
	_sound(BOING_SOUND, -4.0, 1.4)
	var spin := create_tween()
	spin.tween_property(_boat.get_node("Look"), "rotation", TAU, 0.5)
	await spin.finished
	(_boat.get_node("Look") as Node2D).rotation = 0.0
	_follow_boat()
	var segs := route()
	var path: Array = []
	for seg in segs:
		for c: Vector2i in _water[seg]:
			if path.is_empty() or path[-1] != c:
				path.append(c)
	var result: String = segs[-1]
	await _drive(path)
	match result:
		"whirl":
			_sound(SPLASH_SOUND, -2.0, 0.8)
			var t := create_tween()
			t.tween_property(_boat, "rotation", TAU * 3, 1.2).set_trans(Tween.TRANS_SINE)
			await t.finished
			_boat.rotation = 0.0
			await _say("", "The boat spins round and round... and gets spat back into the pond.")
			await _drive(_back(path))
		"snag":
			_sound(THUNK_SOUND, -2.0, 1.2)
			var t := create_tween()
			for k in 4:
				t.tween_property(_boat, "rotation", 0.3, 0.1)
				t.tween_property(_boat, "rotation", -0.3, 0.1)
			t.tween_property(_boat, "rotation", 0.0, 0.1)
			await t.finished
			await _say("", "The boat is caught in old fishing line! It wobbles free and drifts back.")
			await _drive(_back(path))
		"loop":
			var look := _boat.get_node("Look") as Node2D
			var cargo := _boat.get_node("Spring") as Node2D
			var full := look.scale
			var small := cargo.scale
			var t := create_tween().set_parallel()
			t.tween_property(look, "scale", full * 0.1, 0.3)
			t.tween_property(cargo, "scale", small * 0.1, 0.3)
			await t.finished
			_sound(SPLASH_SOUND, -4.0, 0.6)
			await get_tree().create_timer(0.4).timeout
			_boat.position = _center(PIPE_OUT)
			var out := create_tween().set_parallel()
			out.tween_property(look, "scale", full, 0.3).set_trans(Tween.TRANS_BACK)
			out.tween_property(cargo, "scale", small, 0.3).set_trans(Tween.TRANS_BACK)
			await out.finished
			await _drive([path[0]])
			await _say("", "The boat floats the long way round... right back to the pond.")
		"land":
			await _dock()
	await _back_to_player()
	running = false
	GameState.unlock(&"cutscene")
	run_done.emit(result)


func _dock() -> void:
	GameState.set_flag(&"clay_boat_docked")
	_sound(TOOT_SOUND, 0.0, 0.6)
	_shake(0.2, 2.0)
	await _say("", "Toot! The boat bumps the landing.")
	var cargo := _boat.get_node("Spring") as Node2D
	var spring := _level.get_node_or_null("NewSpring") as Area2D
	if spring == null:
		cargo.hide()
		return
	var from := _boat.position + cargo.position
	var to := spring.position
	cargo.hide()
	spring.position = from
	spring.show()
	_sound(BOING_SOUND)
	var arc := create_tween()
	arc.tween_method(func(k: float) -> void: spring.position = from.lerp(to, k) + Vector2(0, -24 * sin(k * PI)), 0.0, 1.0, 0.5)
	await arc.finished
	spring.set_deferred("monitoring", true)


func _follow_boat() -> void:
	_player_cam = get_viewport().get_camera_2d()
	if _player_cam == null:
		return
	_ride_cam = Camera2D.new()
	_ride_cam.zoom = _player_cam.zoom
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_ride_cam.set_limit(side, _player_cam.get_limit(side))
	_ride_cam.position_smoothing_enabled = true
	_ride_cam.position_smoothing_speed = 4.0
	_boat.add_child(_ride_cam)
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
	var t := create_tween()
	var at := _boat.position
	for c: Vector2i in cells:
		var p := _center(c)
		if p.distance_to(at) < 0.5:
			continue
		var look := _boat.get_node("Look") as Sprite2D
		var dx := p.x - at.x
		if absf(dx) > 0.5:
			t.tween_callback(func() -> void: look.flip_h = dx < 0)
		t.tween_property(_boat, "position", p, at.distance_to(p) / SPEED)
		at = p
	if t.is_valid() and at != _boat.position:
		await t.finished
	else:
		t.kill()


func _back(path: Array) -> Array:
	var out := path.duplicate()
	out.reverse()
	return out


func _center(c: Vector2i) -> Vector2:
	return Vector2(c.x * 16 + 8, c.y * 16 + 8)


func _swim(fish: Sprite2D, dist: float) -> void:
	var home := fish.position
	fish.flip_h = dist < 0
	var t := create_tween().set_loops()
	t.tween_property(fish, "position", home + Vector2(dist, 0), 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: fish.flip_h = not fish.flip_h)
	t.tween_property(fish, "position", home, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: fish.flip_h = not fish.flip_h)


func _splash(at: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = SPLASH
	s.hframes = 12
	s.modulate = CLAY_TINT
	s.position = at + Vector2(0, -10)
	s.z_index = 5
	_level.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "frame", 11, 0.5)
	t.tween_callback(s.queue_free)
	_sound(SPLASH_SOUND)
	_sound(THUNK_SOUND, -4.0)
	_shake(0.25, 3.0)


func _sound(stream: AudioStream, db := 0.0, pitch := 1.0) -> void:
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


func _on_flag(id: StringName) -> void:
	if id == &"spring_found":
		_after_spring.call_deferred()
	elif id == &"bank_dammed":
		_drain.call_deferred()


func _after_spring() -> void:
	await _wait_dialogue()
	await _say("Casimir", "Now that's a spring in one's step.")
	_splash(_center(_gates["G3"].at))
	GameState.set_flag(&"bank_dammed")


func _drain() -> void:
	await _wait_dialogue()
	GameState.lock(&"cutscene")
	var player_cam := get_viewport().get_camera_2d()
	var cam := Camera2D.new()
	_level.add_child(cam)
	if player_cam:
		cam.zoom = player_cam.zoom
		cam.limit_left = player_cam.limit_left
		cam.limit_top = player_cam.limit_top
		cam.limit_right = player_cam.limit_right
		cam.limit_bottom = player_cam.limit_bottom
		cam.global_position = player_cam.get_screen_center_position()
	cam.make_current()
	var pan := create_tween()
	pan.tween_property(cam, "global_position", STREAM_TOP, 0.7).set_trans(Tween.TRANS_SINE)
	await pan.finished
	for i in 3:
		(_level.get_node("Spills/Spill%d" % i) as Node2D).hide()
	_sound(SPLASH_SOUND, 2.0)
	_shake(0.6, 4.0)
	var water := _level.get_node("Stream/Water") as TileMapLayer
	var rows := water.get_used_rect()
	for by in range(rows.position.y, rows.end.y):
		for bx in range(rows.position.x, rows.end.x):
			water.erase_cell(Vector2i(bx, by))
		for c in _level.get_node("Stream").get_children():
			if c is Sprite2D and (c as Sprite2D).position.y < (by + 2) * 32:
				(c as Sprite2D).hide()
		var follow := create_tween()
		follow.tween_property(cam, "global_position:y", maxf(STREAM_TOP.y, by * 32.0 - 40.0), DRAIN_ROW_SECONDS)
		await get_tree().create_timer(DRAIN_ROW_SECONDS).timeout
	_dry_now()
	var back := create_tween()
	back.tween_property(cam, "global_position", STREAM_TOP + Vector2(0, 120), 0.5).set_trans(Tween.TRANS_SINE)
	_flop()
	_crab()
	await get_tree().create_timer(1.6).timeout
	await _say("Asmara", "Good. Now move, before it changes its mind.")
	if player_cam:
		var home := create_tween()
		home.tween_property(cam, "global_position", player_cam.get_screen_center_position(), 0.6).set_trans(Tween.TRANS_SINE)
		await home.finished
		player_cam.make_current()
	cam.queue_free()
	GameState.unlock(&"cutscene")


func _dry_now() -> void:
	var stream := _level.get_node("Stream") as Node2D
	stream.hide()
	(stream.get_node("Body/CollisionShape2D") as CollisionShape2D).set_deferred("disabled", true)
	for i in 3:
		(_level.get_node("Spills/Spill%d" % i) as Node2D).hide()


func _flop() -> void:
	var pond_y := 4.0 * 16.0
	for f in _level.get_node("Flop").get_children():
		var fish := f as Sprite2D
		fish.show()
		var from := fish.position
		var t := create_tween()
		for k in 4:
			t.tween_property(fish, "position:y", from.y - 6.0, 0.12)
			t.tween_callback(func() -> void: fish.flip_h = not fish.flip_h)
			t.tween_property(fish, "position:y", from.y, 0.12)
		t.tween_method(func(k: float) -> void: fish.position = from.lerp(Vector2(from.x, pond_y), k) + Vector2(0, -30.0 * sin(k * PI)), 0.0, 1.0, 0.7 + fish.get_index() * 0.15)
		t.tween_callback(func() -> void:
			_splash_small(fish.position)
			fish.hide())


func _splash_small(at: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = SPLASH
	s.hframes = 12
	s.modulate = CLAY_TINT
	s.scale = Vector2(0.5, 0.5)
	s.position = at
	s.z_index = 5
	_level.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "frame", 11, 0.4)
	t.tween_callback(s.queue_free)


func _crab() -> void:
	var crab := _level.get_node("Crab") as Sprite2D
	crab.show()
	_anims.append(crab)
	var t := create_tween()
	t.tween_property(crab, "position", crab.position + Vector2(14 * 16, 2 * 16), 3.0)
	t.tween_property(crab, "modulate:a", 0.0, 0.4)
	t.tween_callback(crab.hide)


func _on_pond_talk(body: Node2D) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"clay_dam_seen") or not _boat.visible:
		return
	GameState.set_flag(&"clay_dam_seen")
	await _wait_dialogue()
	GameState.lock(&"cutscene")
	for line in POND_LINES:
		await _say(line[0], line[1])
	GameState.unlock(&"cutscene")


func _on_secret(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var reed := _level.get_node("Bramble/SecretReed") as Sprite2D
	var t := create_tween()
	t.tween_property(reed, "skew", 0.35, 0.12)
	t.tween_property(reed, "skew", -0.2, 0.15)
	t.tween_property(reed, "skew", 0.0, 0.15)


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
