extends Node

## The Block Hub's door effects: a socket opens its wing door with that boss's flourish (tin lid clanks up,
## kiln bricks slide down in sparks, parade curtains draw apart). Each solved wing lights one lamp over the
## D door and wakes one of its eyes; when all three are lit the clay door yawns open. Clay drips now and then.

const SPLASH := preload("res://assets/items/creek/splash.png")
const SPLASH_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const THUNK_SOUND := preload("res://assets/audio/game/sfx/battle/enemy_hit.wav")
const CHIME_SOUND := preload("res://assets/audio/game/sfx/ui/confirm.wav")
const DRUM_SOUND := preload("res://assets/audio/game/sfx/battle/march_order.wav")
const LETTERS := "ABC"
const LAMP_ON := Color(1.0, 0.85, 0.35)

var _level: Node2D
var _time := 0.0
var _drip_in := 2.0


func _ready() -> void:
	_level = get_parent() as Node2D
	for i in 3:
		if GameState.has_flag(_socket(i)):
			_door_open_now(i)
	var lit := 0
	for i in 3:
		if GameState.has_flag(_wing(i)) and GameState.has_flag(_lamp(i)):
			_lamp_on_now(lit)
			lit += 1
	if _all_wings() and GameState.has_flag(&"hub_d_awake"):
		_d_open_now()
	GameState.flag_set.connect(_on_flag)
	_wake_lamps.call_deferred()


func _process(delta: float) -> void:
	_time += delta
	var embers := _level.get_node_or_null("DoorFrames/EmbersB")
	if embers:
		for e in embers.get_children():
			(e as CanvasItem).modulate.a = 0.5 + 0.5 * sin(_time * 5.0 + e.get_index() * 1.7)
	_drip_in -= delta
	if _drip_in <= 0.0:
		_drip_in = randf_range(2.5, 5.0)
		_drip()


func _socket(i: int) -> StringName:
	return StringName("socket_" + LETTERS[i].to_lower())


func _wing(i: int) -> StringName:
	return StringName("wing_%s_done" % LETTERS[i].to_lower())


func _lamp(i: int) -> StringName:
	return StringName("hub_lamp_" + LETTERS[i].to_lower())


func _all_wings() -> bool:
	return GameState.has_flag(&"wing_a_done") and GameState.has_flag(&"wing_b_done") and GameState.has_flag(&"wing_c_done")


## How many lamps are lit right now (the playtest reads this).
func lamps_lit() -> int:
	var n := 0
	for lamp in _level.get_node("Lamps").get_children():
		if (lamp as Polygon2D).color == LAMP_ON:
			n += 1
	return n


func _on_flag(id: StringName) -> void:
	for i in 3:
		if id == _socket(i):
			_open_door.call_deferred(i)


# --- Wing doors ---

func _art(i: int) -> Node2D:
	return _level.get_node("DoorArt" + LETTERS[i]) as Node2D


func _door_open_now(i: int) -> void:
	var art := _art(i)
	if i == 2:
		(art.get_node("Curtain0") as Control).size.x = 4.0
		var right := art.get_node("Curtain1") as Control
		right.position.x = 3 * 16 - 4.0
		right.size.x = 4.0
	else:
		art.hide()


func _open_door(i: int) -> void:
	await _wait_ready()
	var art := _art(i)
	var center := art.global_position + Vector2(24, 16)
	_shake(0.2, 2.0)
	match i:
		0:
			_sound(THUNK_SOUND, -2.0, 0.6)
			_splash(center + Vector2(0, 20))
			var t := create_tween()
			t.tween_property(art, "scale:y", 0.1, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			await t.finished
		1:
			_sound(THUNK_SOUND, -2.0, 0.5)
			_sparks(center)
			var t := create_tween()
			t.tween_property(art, "position:y", art.position.y + 28.0, 0.5).set_trans(Tween.TRANS_SINE)
			t.parallel().tween_property(art, "modulate:a", 0.0, 0.5)
			await t.finished
		2:
			_sound(DRUM_SOUND, -2.0, 1.0)
			var left := art.get_node("Curtain0") as Control
			var right := art.get_node("Curtain1") as Control
			var t := create_tween().set_parallel()
			t.tween_property(left, "size:x", 4.0, 0.6).set_trans(Tween.TRANS_SINE)
			t.tween_property(right, "position:x", 3 * 16 - 4.0, 0.6).set_trans(Tween.TRANS_SINE)
			t.tween_property(right, "size:x", 4.0, 0.6).set_trans(Tween.TRANS_SINE)
			await t.finished
			_confetti(center)
			return
	art.hide()


# --- The D door, its lamps and eyes ---

func _lamp_on_now(k: int) -> void:
	(_level.get_node("Lamps/Lamp%d" % k) as Polygon2D).color = LAMP_ON
	(_level.get_node("DoorArtD/Eyes/Eye%d" % k) as Node2D).scale.y = 1.0


func _d_open_now() -> void:
	_level.get_node("DoorArtD").hide()


## On arrival, light a lamp for every wing solved since the last visit; with all three, the D door wakes.
func _wake_lamps() -> void:
	var waiting: Array[int] = []
	for i in 3:
		if GameState.has_flag(_wing(i)) and not GameState.has_flag(_lamp(i)):
			waiting.append(i)
	var opens := _all_wings() and not GameState.has_flag(&"hub_d_awake")
	if waiting.is_empty() and not opens:
		return
	for i in waiting:
		GameState.set_flag(_lamp(i))
	if opens:
		GameState.set_flag(&"hub_d_awake")
	await _wait_ready()
	await get_tree().create_timer(0.4).timeout
	var lit := lamps_lit()
	for i in waiting:
		_sound(CHIME_SOUND, -2.0, 0.8 + lit * 0.15)
		var lamp := _level.get_node("Lamps/Lamp%d" % lit) as Polygon2D
		lamp.color = LAMP_ON
		var pop := create_tween()
		pop.tween_property(lamp, "scale", Vector2(1.5, 1.5), 0.1)
		pop.tween_property(lamp, "scale", Vector2.ONE, 0.15)
		var eye := create_tween()
		eye.tween_property(_level.get_node("DoorArtD/Eyes/Eye%d" % lit), "scale:y", 1.0, 0.2)
		lit += 1
		await get_tree().create_timer(0.35).timeout
	if opens:
		var d := _level.get_node("DoorArtD") as Node2D
		_sound(THUNK_SOUND, 0.0, 0.5)
		_shake(0.5, 3.0)
		var t := create_tween()
		t.tween_property(d, "position:x", d.position.x + 32.0, 0.8).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_property(d, "modulate:a", 0.0, 0.8)
		await t.finished
		d.hide()


# --- Small effects ---

func _drip() -> void:
	var at := Vector2(randf_range(4, 36), randf_range(4, 20)) * 16.0
	var drop := Polygon2D.new()
	drop.polygon = PackedVector2Array([Vector2(0, -2), Vector2(1.5, 1), Vector2(0, 2), Vector2(-1.5, 1)])
	drop.color = Color(0.55, 0.38, 0.28)
	drop.position = at + Vector2(0, -60)
	drop.z_index = 4
	_level.add_child(drop)
	var t := drop.create_tween()
	t.tween_property(drop, "position", at, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(drop, "scale", Vector2(2.5, 0.4), 0.08)
	t.tween_property(drop, "modulate:a", 0.0, 0.6)
	t.tween_callback(drop.queue_free)


func _sparks(at: Vector2) -> void:
	for k in 12:
		var s := ColorRect.new()
		s.size = Vector2(2, 2)
		s.color = Color(1.0, randf_range(0.4, 0.8), 0.15)
		s.position = at
		s.z_index = 5
		_level.add_child(s)
		var t := s.create_tween().set_parallel()
		t.tween_property(s, "position", at + Vector2(randf_range(-28, 28), randf_range(-10, 24)), 0.5)
		t.tween_property(s, "modulate:a", 0.0, 0.5)
		t.chain().tween_callback(s.queue_free)


func _confetti(at: Vector2) -> void:
	var colors := [Color(0.85, 0.15, 0.2), Color(0.95, 0.95, 0.92), Color(0.2, 0.35, 0.8)]
	for k in 16:
		var c := ColorRect.new()
		c.size = Vector2(2, 2)
		c.color = colors[k % 3]
		c.position = at
		c.z_index = 5
		_level.add_child(c)
		var t := c.create_tween().set_parallel()
		t.tween_property(c, "position", at + Vector2(randf_range(-30, 30), randf_range(4, 30)), 0.7).set_trans(Tween.TRANS_QUAD)
		t.tween_property(c, "rotation", randf_range(-3, 3), 0.7)
		t.chain().tween_property(c, "modulate:a", 0.0, 0.4)
		t.chain().tween_callback(c.queue_free)


func _splash(at: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = SPLASH
	s.hframes = 12
	s.position = at
	s.z_index = 5
	_level.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "frame", 11, 0.5)
	t.tween_callback(s.queue_free)
	_sound(SPLASH_SOUND, -4.0)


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


func _wait_ready() -> void:
	while Dialogue.is_active() or SceneManager.busy:
		await get_tree().process_frame
