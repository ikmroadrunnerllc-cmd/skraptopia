extends Node

const KILNOXX_LOOK: Texture2D = preload("res://assets/characters/bosses/kilnoxx/idle/00.png")
const PIP_LOOK: Texture2D = preload("res://assets/characters/ninja_adventure/Character/OldMan2/SpriteSheet.png")
const FEATHER_LOOK: Texture2D = preload("res://assets/items/ninja_adventure/Resource/feather.png")
const CRUMBLE_SOUND := preload("res://assets/audio/game/sfx/battle/zephyrion_crumble.wav")
const SCREECH_SOUND := preload("res://assets/audio/game/sfx/battle/zephyrion_roar.mp3")
const HISS_SOUND := preload("res://assets/audio/game/sfx/battle/poison.wav")
const SHARD_COLORS := [Color(0.85, 0.55, 0.38), Color(0.7, 0.4, 0.28), Color(1.0, 0.6, 0.2)]
const COLD_DARK := Color(0.4, 0.36, 0.38)
const THANKS := [
	["Pip", "It's out. After all these days... it's finally out."],
	["Pip", "Here. Take this."],
]

var _level: Node2D
var _boss_spot := Vector2.ZERO
var _light: PointLight2D
var _time := 0.0
var _flicker := true
var _player_cam: Camera2D
var _pan_cam: Camera2D


func _ready() -> void:
	_level = get_parent() as Node2D
	_boss_spot = (_level.get_node("BossSpot") as Node2D).position
	_light = _level.get_node("PitLight") as PointLight2D
	if GameState.has_flag(&"kiln_done"):
		_go_cold()
		return
	if GameState.is_defeated("boss_kilnoxx"):
		(_level.get_node("BlockInCoals") as CanvasItem).hide()
		_after_win.call_deferred()
		return
	if not GameState.has_flag(&"heart_intro"):
		var boss := _level.get_node_or_null("Boss") as Node2D
		if boss:
			boss.modulate.a = 0.0
			boss.process_mode = Node.PROCESS_MODE_DISABLED
		(_level.get_node("IntroZone") as Area2D).body_entered.connect(_on_intro_zone)


func _process(delta: float) -> void:
	if not _flicker:
		return
	_time += delta
	_light.energy = 1.1 + sin(_time * 7.0) * 0.08 + sin(_time * 13.0) * 0.05


func _on_intro_zone(body: Node) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"heart_intro") or GameState.is_locked():
		return
	_intro()


func _intro() -> void:
	GameState.set_flag(&"heart_intro")
	GameState.lock(&"cutscene")
	var boss := _level.get_node_or_null("Boss") as Node2D
	var pit := (_level.get_node("FirePit") as Node2D)
	var pit_mid := (pit.get_node("Flames") as Node2D).position
	_flicker = false
	await _pan_to(_boss_spot + Vector2(0, 10))
	for i in 3:
		var t := create_tween()
		t.tween_property(_light, "energy", 2.0 + i * 0.4, 0.18)
		t.tween_property(_light, "energy", 1.0, 0.25)
		_sound(CRUMBLE_SOUND, -8.0 + i * 2.0, 1.4 - i * 0.15)
		_shake(0.2, 1.5 + i)
		await t.finished
	_sparks(pit_mid, 30)
	_shards(pit_mid)
	_sound(CRUMBLE_SOUND, 0.0, 0.8)
	_sound(SCREECH_SOUND, -2.0, 1.6)
	_shake(0.7, 6.0)
	if boss:
		var home := boss.position
		boss.position = pit_mid
		boss.scale = Vector2(0.4, 0.4)
		var t := create_tween().set_parallel()
		t.tween_property(boss, "position", home, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(boss, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK)
		t.tween_property(boss, "modulate:a", 1.0, 0.25)
		t.tween_property(_light, "energy", 1.6, 0.3)
		await t.finished
	await _say("", "The kiln cracks open. Clay shards and sparks fly across the chamber.")
	if boss:
		boss.process_mode = Node.PROCESS_MODE_INHERIT
	_flicker = true
	await _pan_back()
	GameState.unlock(&"cutscene")


func _after_win() -> void:
	var bird := Sprite2D.new()
	bird.texture = KILNOXX_LOOK
	bird.scale = Vector2(0.25, 0.25)
	bird.offset.y = -KILNOXX_LOOK.get_height() * 0.5 + 32.0
	bird.position = _boss_spot
	_level.add_child(bird)
	await _wait_ready()
	GameState.lock(&"cutscene")
	await _pan_to(_boss_spot + Vector2(0, 20))
	var crack := create_tween()
	for i in 6:
		crack.tween_property(bird, "position:x", _boss_spot.x + (3 if i % 2 == 0 else -3), 0.06)
	crack.tween_property(bird, "rotation", -0.4, 0.5)
	crack.parallel().tween_property(bird, "modulate", Color(0.5, 0.45, 0.45), 0.8)
	_sound(CRUMBLE_SOUND, -2.0, 1.1)
	_shards(_boss_spot + Vector2(0, -10))
	await crack.finished
	_flicker = false
	_sound(HISS_SOUND, -2.0, 0.7)
	var fade := create_tween().set_parallel()
	fade.tween_property(_light, "energy", 0.15, 1.4)
	fade.tween_property(_level.get_node("Dark"), "color", COLD_DARK, 1.4)
	(_level.get_node("FirePit/Flames") as CPUParticles2D).emitting = false
	(_level.get_node("Embers") as CPUParticles2D).emitting = false
	fade.tween_property(_level.get_node("FirePit/Coals"), "modulate", Color(0.4, 0.3, 0.3), 1.4)
	await _say("", "Kilnoxx drops, wings cracking, the kiln goes dark.")
	var pip := Sprite2D.new()
	pip.texture = PIP_LOOK
	pip.hframes = 4
	pip.vframes = maxi(1, PIP_LOOK.get_height() / 16)
	pip.frame = 1
	pip.position = Vector2(_boss_spot.x - 24, 25 * 16)
	_level.add_child(pip)
	var walk := create_tween()
	var steps := 10
	for i in steps:
		walk.tween_callback(func() -> void: pip.frame = 1 + 4 * (1 + i % 3))
		walk.tween_property(pip, "position:y", lerpf(25 * 16, _boss_spot.y + 40, float(i + 1) / steps), 0.14)
	walk.tween_callback(func() -> void: pip.frame = 1)
	await walk.finished
	await _say(THANKS[0][0], THANKS[0][1])
	var feather := Sprite2D.new()
	feather.texture = FEATHER_LOOK
	feather.position = _boss_spot + Vector2(0, -24)
	_level.add_child(feather)
	var drift := create_tween()
	drift.tween_method(func(k: float) -> void: feather.position = (_boss_spot + Vector2(0, -24)).lerp(pip.position + Vector2(8, -18), k) + Vector2(sin(k * TAU * 1.5) * 10.0, 0), 0.0, 1.0, 1.4)
	await drift.finished
	await _say(THANKS[1][0], THANKS[1][1])
	feather.queue_free()
	var block := _level.get_node("BlockInCoals") as Sprite2D
	var start := _boss_spot + Vector2(0, -16)
	var land := (_level.get_node("BlockLanding") as Node2D).position
	block.position = start
	block.show()
	_sound(CRUMBLE_SOUND, -4.0, 1.5)
	var arc := create_tween()
	arc.tween_method(func(k: float) -> void: block.position = start.lerp(land, k) + Vector2(0, -40 * sin(k * PI)), 0.0, 1.0, 0.7)
	await arc.finished
	_shake(0.15, 2.0)
	await _say("", "Block B clatters out of Kilnoxx's shattered wing.")
	var gone := create_tween().set_parallel()
	gone.tween_property(bird, "modulate:a", 0.0, 1.0)
	gone.tween_property(block, "modulate:a", 0.0, 0.6)
	await _say("Asmara", "Two down. One block left.")
	GameState.set_flag(&"kiln_done")
	await _pan_back()
	GameState.unlock(&"cutscene")


## The kiln after the fight: no glow, no flames, no block in the coals.
func _go_cold() -> void:
	_flicker = false
	_light.energy = 0.15
	(_level.get_node("Dark") as CanvasModulate).color = COLD_DARK
	(_level.get_node("FirePit/Flames") as CPUParticles2D).emitting = false
	(_level.get_node("Embers") as CPUParticles2D).emitting = false
	(_level.get_node("FirePit/Coals") as CanvasItem).modulate = Color(0.4, 0.3, 0.3)
	(_level.get_node("BlockInCoals") as CanvasItem).hide()


func _sparks(at: Vector2, count: int) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.z_index = 3
	p.one_shot = true
	p.amount = count
	p.lifetime = 0.9
	p.explosiveness = 0.9
	p.direction = Vector2.UP
	p.spread = 70.0
	p.gravity = Vector2(0, 90)
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 140.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = Color(1.0, 0.75, 0.3)
	_level.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _shards(at: Vector2) -> void:
	for i in 10:
		var s := Polygon2D.new()
		s.polygon = PackedVector2Array([Vector2(-3, -2), Vector2(3, -3), Vector2(2, 3), Vector2(-2, 2)])
		s.color = SHARD_COLORS[i % SHARD_COLORS.size()]
		s.position = at
		s.z_index = 3
		_level.add_child(s)
		var dir := Vector2.from_angle(randf_range(PI * 1.05, PI * 1.95))
		var t := create_tween().set_parallel()
		t.tween_property(s, "position", at + dir * randf_range(40, 90) + Vector2(0, 30), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "rotation", randf_range(-6, 6), 0.7)
		t.tween_property(s, "modulate:a", 0.0, 0.7).set_delay(0.3)
		t.chain().tween_callback(s.queue_free)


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


## Hands the view to a cutscene camera that glides over to `world`.
func _pan_to(world: Vector2) -> void:
	_player_cam = get_viewport().get_camera_2d()
	if _player_cam == null:
		return
	_pan_cam = Camera2D.new()
	_pan_cam.zoom = _player_cam.zoom
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_pan_cam.set_limit(side, _player_cam.get_limit(side))
	_level.add_child(_pan_cam)
	_pan_cam.global_position = _player_cam.get_screen_center_position()
	_pan_cam.make_current()
	var t := create_tween()
	t.tween_property(_pan_cam, "global_position", world, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished


## Glides back to the player and gives the view back to the player's camera.
func _pan_back() -> void:
	if _pan_cam == null:
		return
	var t := create_tween()
	t.tween_property(_pan_cam, "global_position", _player_cam.get_screen_center_position(), 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_player_cam.make_current()
	_pan_cam.queue_free()
	_pan_cam = null


func _wait_ready() -> void:
	while SceneManager.busy:
		await get_tree().process_frame


func _say(speaker: String, text: String) -> void:
	var d := DialogueData.new()
	d.speaker = speaker
	d.lines.append(text)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame
