extends Node

const SHALLOWS_LAYER := 2
const SPLASH := preload("res://assets/items/creek/splash.png")
const SPLASH_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const THUNK_SOUND := preload("res://assets/audio/game/sfx/battle/enemy_hit.wav")
const BOING_SOUND := preload("res://assets/audio/game/sfx/battle/wind_up_charge.wav")
const CLAY_TINT := Color(0.85, 0.6, 0.42)
const DAM_LINES := [
	["Casimir", "A dam with three holes. Three crates lying about. I sense a pattern."],
	["", "Demari sketches the dam in the notebook: three holes, three crates."],
]
const DRAIN_ROW_SECONDS := 0.2
const STREAM_TOP := Vector2(25.5 * 16, 9 * 16)

var _level: Node2D
var _puzzle: BlockPuzzle
var _filled: Array[bool] = [false, false, false]
var _time := 0.0
var _anims: Array[Sprite2D] = []
var _spring_popped := false


func _ready() -> void:
	_level = get_parent() as Node2D
	var player := _level.get_node_or_null("player") as CollisionObject2D
	if player:
		player.set_collision_mask_value(SHALLOWS_LAYER, true)
	_puzzle = _level.get_node("DamPuzzle") as BlockPuzzle
	for p in _puzzle.blocks:
		(_puzzle.get_node(p) as PushBlock).pushed.connect(_refresh_spills.bind(true))
	_puzzle.was_reset.connect(_refresh_spills.bind(false))
	for group in ["PondFish", "PondRipples", "Stream"]:
		for c in _level.get_node(group).get_children():
			if c is Sprite2D:
				_anims.append(c)
	_swim(_level.get_node("PondFish/Dace") as Sprite2D, 70.0)
	_swim(_level.get_node("PondFish/Catfish") as Sprite2D, -60.0)
	if GameState.has_flag(&"bank_dammed"):
		_dry_now()
	else:
		_refresh_spills(false)
		GameState.flag_set.connect(_on_flag)
	if not GameState.has_flag(&"clay_dam_seen"):
		(_level.get_node("DamTalk") as Area2D).body_entered.connect(_on_dam_talk)
	var spring := _level.get_node_or_null("NewSpring") as Node2D
	if spring:
		(spring.get_node("Sprite2D") as Sprite2D).hide()
		(_level.get_node("SpringMud") as Area2D).body_entered.connect(_on_spring_mud)
	(_level.get_node("SecretPass") as Area2D).body_entered.connect(_on_secret)


func _process(delta: float) -> void:
	_time += delta
	var f := int(_time * 6.0) % 4
	for s in _anims:
		if is_instance_valid(s):
			s.frame = (f + s.get_index()) % 4
	for i in 3:
		var spill := _level.get_node("Spills/Spill%d" % i) as Node2D
		for k in 3:
			var streak := spill.get_node("Streak%d" % k) as ColorRect
			streak.position.y = fmod(_time * 40.0 + k * 9.0, 26.0)


func _swim(fish: Sprite2D, dist: float) -> void:
	var home := fish.position
	fish.flip_h = dist < 0
	var t := create_tween().set_loops()
	t.tween_property(fish, "position", home + Vector2(dist, 0), 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: fish.flip_h = not fish.flip_h)
	t.tween_property(fish, "position", home, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: fish.flip_h = not fish.flip_h)


func _refresh_spills(juice: bool) -> void:
	for i in 3:
		var spot: Vector2 = _puzzle.spots[i]
		var full := _puzzle.blocks.any(func(p: NodePath) -> bool: return (_puzzle.get_node(p) as Node2D).position.distance_to(spot) <= 1.0)
		if juice and full and not _filled[i]:
			_splash(_puzzle.position + spot + Vector2(0, -8))
		_filled[i] = full
		(_level.get_node("Spills/Spill%d" % i) as Node2D).visible = not full and not GameState.has_flag(&"bank_dammed")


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
	_shake(0.15, 2.0)


func _sound(stream: AudioStream, db := 0.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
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
	if id == &"bank_dammed":
		_drain.call_deferred()


func _on_spring_flag(id: StringName) -> void:
	if id == &"spring_found":
		_spring_line.call_deferred()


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


func _on_dam_talk(body: Node2D) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"clay_dam_seen") or GameState.has_flag(&"bank_dammed"):
		return
	GameState.set_flag(&"clay_dam_seen")
	await _wait_dialogue()
	GameState.lock(&"cutscene")
	for line in DAM_LINES:
		await _say(line[0], line[1])
	GameState.unlock(&"cutscene")


func _on_spring_mud(body: Node2D) -> void:
	var spring := _level.get_node_or_null("NewSpring") as Node2D
	if _spring_popped or not body.is_in_group("player") or spring == null or not spring.visible:
		return
	_spring_popped = true
	GameState.flag_set.connect(_on_spring_flag)
	var sprite := spring.get_node("Sprite2D") as Sprite2D
	sprite.show()
	sprite.scale = Vector2(1.0, 0.3)
	_sound(BOING_SOUND)
	var t := create_tween()
	t.tween_property(sprite, "position:y", -18.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sprite, "scale", Vector2(0.8, 1.3), 0.18)
	t.tween_property(sprite, "position:y", 0.0, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sprite, "scale", Vector2.ONE, 0.4)


func _spring_line() -> void:
	await _wait_dialogue()
	await _say("Casimir", "Now that's a spring in one's step.")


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
