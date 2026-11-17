extends Node

const JAWS_LOOK: Texture2D = preload("res://assets/characters/bosses/iron_jaws/idle/00.png")
const FROG_LOOK: Texture2D = preload("res://assets/characters/ninja_adventure/Character/MaskFrog/SpriteSheet.png")
const BLOCK_LOOK: Texture2D = preload("res://assets/items/toys/toyset_32.png")
const SPLASH := preload("res://assets/items/creek/splash.png")
const SPLASH_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const ROAR_SOUND := preload("res://assets/audio/game/sfx/battle/wind_up_charge.wav")
const WATER_TINT := Color(0.55, 0.6, 0.6)
const GEAR_COLORS := [Color(0.82, 0.62, 0.3), Color(0.72, 0.45, 0.28), Color(0.55, 0.45, 0.68)]
const AFTER := [
	["", "Iron Jaws' main spring pops right out of its back!"],
	["", "It shudders... ticks... and winds down."],
]
const THANKS := [
	["Bobber", "Ribbit! You did it! Here, kids. For the trouble, krrrk."],
	["", "Received 100 Buttons and 2 Glue Sticks!"],
]

var _level: Node2D
var _boss_spot := Vector2.ZERO
var _dock_spot := Vector2.ZERO
var _anims: Array[Sprite2D] = []
var _time := 0.0


var _pan_cam: Camera2D
var _player_cam: Camera2D

func _ready() -> void:
	_level = get_parent() as Node2D
	_boss_spot = (_level.get_node("BossSpot") as Node2D).position
	_dock_spot = (_level.get_node("BlockLanding") as Node2D).position
	for c in _level.get_node("Ripples").get_children():
		_anims.append(c as Sprite2D)
	for g in _level.get_node("Junk").get_children():
		_bob(g as Node2D)
	_bubbles()
	if GameState.has_flag(&"creek_done"):
		return
	if GameState.is_defeated("boss_iron_jaws"):
		_after_win.call_deferred()
	elif not GameState.has_flag(&"cove_intro"):
		_intro.call_deferred()


func _process(delta: float) -> void:
	_time += delta
	var f := int(_time * 5.0) % 4
	for s in _anims:
		s.frame = (f + s.get_index()) % 4


func _bob(n: Node2D) -> void:
	var home := n.position
	var t := create_tween().set_loops()
	t.tween_property(n, "position", home + Vector2(0, 2), randf_range(0.9, 1.4)).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(n, "rotation", n.rotation + 0.15, randf_range(0.9, 1.4))
	t.tween_property(n, "position", home, randf_range(0.9, 1.4)).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(n, "rotation", n.rotation, randf_range(0.9, 1.4))


func _bubbles() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(0.3, 0.8)).timeout
		_bubble(Vector2(randf_range(3, 45), randf_range(3, 20)) * 16, 3.0)


func _bubble(at: Vector2, size: float) -> void:
	var b := ColorRect.new()
	b.color = Color(0.75, 0.8, 0.8, 0.8)
	b.size = Vector2(size, size)
	b.position = at
	b.z_index = -1
	_level.add_child(b)
	var t := b.create_tween()
	t.tween_property(b, "scale", Vector2(1.7, 1.7), 0.5)
	t.tween_property(b, "modulate:a", 0.0, 0.15)
	t.tween_callback(b.queue_free)


func _intro() -> void:
	var boss := _level.get_node_or_null("Boss") as Node2D
	if boss:
		boss.modulate.a = 0.0
	await _wait_ready()
	GameState.lock(&"cutscene")
	await _pan_to(_level.to_global(_boss_spot))
	await _say("", "The clay water bubbles and churns...")
	await _circle_wake()
	for i in 12:
		_bubble(_boss_spot + Vector2(randf_range(-20, 20), randf_range(-12, 12)), 4.0)
		await get_tree().create_timer(0.06).timeout
	if boss:
		var home := boss.position
		boss.position = home + Vector2(0, 24)
		_splash(_boss_spot, 2.0)
		_sound(SPLASH_SOUND, 3.0, 0.7)
		_sound(ROAR_SOUND, 0.0, 0.6)
		_shake(0.6, 5.0)
		_gear_spray(_boss_spot)
		var t := create_tween().set_parallel()
		t.tween_property(boss, "position", home, 0.5).set_trans(Tween.TRANS_BACK)
		t.tween_property(boss, "modulate:a", 1.0, 0.3)
		await t.finished
	await _say("", "Iron Jaws bursts out of the water, Block A snapped between its hinged jaws!")
	await _say("Iron Jaws", "KRRK-CHOMP! Shiny block! Shiny scraps! All mine!")
	await _pan_back()
	GameState.set_flag(&"cove_intro")
	GameState.unlock(&"cutscene")


## Glides the view over to a spot with a temporary camera.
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


func _circle_wake() -> void:
	var fin := _level.get_node("Fin") as Node2D
	fin.show()
	var r := Vector2(6.2 * 16, 5.2 * 16)
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		fin.position = _boss_spot + Vector2(cos(k * TAU * 2.0 + PI / 2), sin(k * TAU * 2.0 + PI / 2)) * r
		if int(k * 60) % 3 == 0:
			_bubble(fin.position + Vector2(randf_range(-4, 4), 2), 2.0), 0.0, 1.0, 2.4)
	await t.finished
	fin.hide()


func _gear_spray(at: Vector2) -> void:
	for i in 9:
		var g := Polygon2D.new()
		var pts := PackedVector2Array()
		var r := randf_range(3.0, 6.0)
		for k in 16:
			var a := TAU * k / 16.0
			pts.append(Vector2(cos(a), sin(a)) * (r if k % 4 < 2 else r * 0.7))
		g.polygon = pts
		g.color = GEAR_COLORS[i % GEAR_COLORS.size()]
		g.position = at
		g.z_index = 6
		_level.add_child(g)
		var to := at + Vector2(randf_range(-90, 90), randf_range(-30, 50))
		var t := g.create_tween()
		t.tween_method(func(k: float) -> void:
			g.position = at.lerp(to, k) + Vector2(0, -60.0 * sin(k * PI))
			g.rotation = k * TAU * 2.0, 0.0, 1.0, randf_range(0.7, 1.0))
		t.tween_callback(func() -> void:
			_splash(g.position, 0.4)
			g.queue_free())


func _after_win() -> void:
	var jaws := Sprite2D.new()
	jaws.texture = JAWS_LOOK
	jaws.scale = Vector2(0.25, 0.25)
	jaws.position = _boss_spot
	jaws.offset.y = -JAWS_LOOK.get_height() * 0.5 + 32.0
	_level.add_child(jaws)
	await _wait_ready()
	GameState.lock(&"cutscene")
	var spring := Line2D.new()
	spring.width = 2.0
	spring.default_color = Color(0.8, 0.8, 0.85)
	for k in 7:
		spring.add_point(Vector2(4 if k % 2 == 0 else -4, -k * 3))
	spring.position = _boss_spot + Vector2(-10, -10)
	_level.add_child(spring)
	_sound(ROAR_SOUND, -2.0, 1.6)
	var pop := create_tween()
	pop.tween_property(spring, "position", spring.position + Vector2(-30, -60), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pop.tween_property(spring, "modulate:a", 0.0, 0.3)
	await _say(AFTER[0][0], AFTER[0][1])
	var shake := create_tween()
	for i in 6:
		shake.tween_property(jaws, "position:x", _boss_spot.x + (3 if i % 2 == 0 else -3), 0.06)
	shake.tween_property(jaws, "rotation", 0.5, 0.6)
	shake.parallel().tween_property(jaws, "modulate", Color(0.6, 0.6, 0.65), 0.6)
	await shake.finished
	await _say(AFTER[1][0], AFTER[1][1])
	var block := Sprite2D.new()
	block.texture = BLOCK_LOOK
	block.region_enabled = true
	block.region_rect = Rect2(0, 128, 32, 32)
	block.scale = Vector2(0.5, 0.5)
	block.position = _boss_spot
	_level.add_child(block)
	var spit := create_tween()
	spit.tween_method(func(k: float) -> void: block.position = _boss_spot.lerp(_dock_spot, k) + Vector2(0, -60 * sin(k * PI)), 0.0, 1.0, 0.8)
	await spit.finished
	_splash(_dock_spot, 0.6)
	_sound(SPLASH_SOUND, -2.0, 1.2)
	_shake(0.15, 2.0)
	var sink := create_tween()
	sink.tween_property(jaws, "position:y", _boss_spot.y + 14, 1.2)
	sink.parallel().tween_property(jaws, "modulate:a", 0.0, 1.2)
	for i in 8:
		get_tree().create_timer(i * 0.12).timeout.connect(_bubble.bind(_boss_spot + Vector2(randf_range(-14, 14), randf_range(-6, 6)), 4.0))
	await _say("", "Iron Jaws spits Block A out onto the dock!")
	var frog := Sprite2D.new()
	frog.texture = FROG_LOOK
	frog.hframes = 4
	frog.vframes = maxi(1, FROG_LOOK.get_height() / 16)
	frog.position = _dock_spot + Vector2(-40, 60)
	_level.add_child(frog)
	var hop := create_tween()
	hop.tween_property(frog, "position", _dock_spot + Vector2(-24, 10), 0.6)
	await hop.finished
	block.queue_free()
	GameState.add_buttons(100)
	GameState.add_item(&"glue_stick", 2)
	for line in THANKS:
		await _say(line[0], line[1])
	GameState.set_flag(&"creek_done")
	GameState.unlock(&"cutscene")


func _splash(at: Vector2, size: float) -> void:
	var s := Sprite2D.new()
	s.texture = SPLASH
	s.hframes = 12
	s.modulate = WATER_TINT
	s.scale = Vector2(size, size)
	s.position = at + Vector2(0, -10 * size)
	s.z_index = 5
	_level.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "frame", 11, 0.5)
	t.tween_callback(s.queue_free)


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
