extends Node

const HOOK := [
	["", "Click... clack... GRIND. A wind-up frog is stuck at the edge of the dock."],
	["", "Across the clay water, huge fuzzy pipe-cleaner legs poke out around a tin-can island. Block A sits right on top."],
	["Bobber", "Ribbit—krrrk!—that giant pipe spider took the big A-block and tangled the bridge gears in its web!"],
	["Bobber", "I could jump over and hit the manual lever, krrrk, if my spring wasn't rusted solid!"],
	["Casimir", "A fellow wind-up in distress? Say no more, friend. Tell us what you need."],
	["", "Demari quietly sketches Bobber's rusted spring in the notebook, then nods."],
]
const BRIDGE := [
	["", "Demari fits the New Spring and oils Bobber's key. Whirrrrr..."],
	["", "Bobber launches across the clay water and lands right on the lever!"],
]
const LEVER_SPOT := Vector2(360, 54)
const HOP_STEP := 14.0
const CLANK_SOUND := preload("res://assets/audio/game/sfx/world/step_wood.wav")
const SPLASH := preload("res://assets/items/creek/splash.png")
const SPLASH_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const GEAR_SOUND := preload("res://assets/audio/game/sfx/battle/wind_up_charge.wav")
const WATER_TINT := Color(0.85, 0.65, 0.45)

var _bobber: Node2D
var _fin: Node2D
var _anims: Array[Sprite2D] = []
var _time := 0.0


func _ready() -> void:
	_bobber = get_parent().get_node_or_null("Bobber")
	if _bobber and not GameState.has_flag(&"bridge_down"):
		var pointer := Pickup.AddPointer(_bobber, 30.0)
		GameState.flag_set.connect(func(id: StringName) -> void:
			if id == &"bridge_down" and is_instance_valid(pointer):
				pointer.queue_free())
	_fin = get_parent().get_node_or_null("Fin")
	var level := get_parent()
	for group in ["Ripples", "Fish"]:
		for c in level.get_node(group).get_children():
			_anims.append(c as Sprite2D)
	_swim(level.get_node("Fish/Dace") as Sprite2D, 90.0)
	_swim(level.get_node("Fish/Catfish") as Sprite2D, -70.0)
	_flicker(level.get_node("Lantern/Glow") as CanvasItem)
	if GameState.is_defeated("boss_iron_jaws"):
		level.get_node("BlockOnIsland").hide()
		_fin.hide()
	else:
		_circle_fin()
		_wake()
	if GameState.has_flag(&"bridge_down"):
		_bobber.position = LEVER_SPOT
	else:
		GameState.flag_set.connect(_on_flag)
	if not GameState.has_flag(&"creek_intro"):
		_hook.call_deferred()


func _process(delta: float) -> void:
	_time += delta
	var f := int(_time * 5.0) % 4
	for s in _anims:
		s.frame = (f + s.get_index()) % 4


func _swim(fish: Sprite2D, dist: float) -> void:
	var home := fish.position
	fish.flip_h = dist < 0
	var t := create_tween().set_loops()
	t.tween_property(fish, "position", home + Vector2(dist, 0), 3.5).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: fish.flip_h = not fish.flip_h)
	t.tween_property(fish, "position", home, 3.5).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: fish.flip_h = not fish.flip_h)


func _flicker(glow: CanvasItem) -> void:
	var t := create_tween().set_loops()
	t.tween_property(glow, "modulate:a", 0.6, 0.4)
	t.tween_property(glow, "modulate:a", 1.0, 0.3)
	t.tween_property(glow, "modulate:a", 0.8, 0.2)
	t.tween_property(glow, "modulate:a", 1.0, 0.5)


func _wake() -> void:
	while is_inside_tree() and _fin.visible:
		await get_tree().create_timer(0.35).timeout
		var w := Polygon2D.new()
		w.polygon = PackedVector2Array([Vector2(-6, 0), Vector2(0, -1.5), Vector2(6, 0), Vector2(0, 1.5)])
		w.color = Color(0.85, 0.85, 0.75, 0.5)
		w.position = _fin.position + Vector2(0, 1)
		w.z_index = -1
		get_parent().add_child(w)
		var t := w.create_tween()
		t.tween_property(w, "scale", Vector2(2.0, 1.5), 1.0)
		t.parallel().tween_property(w, "modulate:a", 0.0, 1.0)
		t.tween_callback(w.queue_free)


func _circle_fin() -> void:
	var home := _fin.position
	var t := create_tween().set_loops()
	t.tween_property(_fin, "position", home + Vector2(40, 10), 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(_fin, "position", home + Vector2(0, 22), 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(_fin, "position", home + Vector2(-30, 8), 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(_fin, "position", home, 1.6).set_trans(Tween.TRANS_SINE)


func _hook() -> void:
	await _wait_ready()
	GameState.lock(&"cutscene")
	var player := get_parent().get_node_or_null("player") as Node2D
	var home := _bobber.position if _bobber else Vector2.ZERO
	await _say(HOOK[0][0], HOOK[0][1])
	if _bobber and player:
		await _clank_to(player.position + Vector2(0, -24))
	for i in range(1, HOOK.size()):
		await _say(HOOK[i][0], HOOK[i][1])
	GameState.set_flag(&"creek_intro")
	GameState.unlock(&"cutscene")
	if _bobber and player:
		await _bobber.interact(player)
		while Dialogue.is_active():
			await get_tree().process_frame
		GameState.lock(&"cutscene")
		await _clank_to(home)
		GameState.unlock(&"cutscene")


func _clank_to(target: Vector2) -> void:
	var steps := maxi(1, ceili(_bobber.position.distance_to(target) / HOP_STEP))
	var start := _bobber.position
	for i in steps:
		var from := _bobber.position
		var to := start.lerp(target, float(i + 1) / steps)
		_sound(CLANK_SOUND, -6.0, randf_range(1.2, 1.5))
		var t := create_tween()
		t.tween_method(func(k: float) -> void: _bobber.position = from.lerp(to, k) + Vector2(0, -6.0 * sin(k * PI)), 0.0, 1.0, 0.2)
		if i % 3 == 2:
			t.tween_property(_bobber, "rotation", 0.15, 0.06)
			t.tween_property(_bobber, "rotation", -0.15, 0.06)
			t.tween_property(_bobber, "rotation", 0.0, 0.06)
		else:
			t.tween_interval(0.08)
		await t.finished


func _sound(stream: AudioStream, db: float, pitch: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _on_flag(id: StringName) -> void:
	if id == &"bridge_down":
		_bridge.call_deferred()


func _bridge() -> void:
	while Dialogue.is_active():
		await get_tree().process_frame
	GameState.lock(&"cutscene")
	var bridge := get_parent().get_node("Bridge") as Node2D
	bridge.hide()
	await _say(BRIDGE[0][0], BRIDGE[0][1])
	var from := _bobber.position
	var t := create_tween()
	t.tween_method(func(k: float) -> void: _bobber.position = from.lerp(LEVER_SPOT, k) + Vector2(0, -40 * sin(k * PI)), 0.0, 1.0, 0.9)
	await t.finished
	var knob := get_parent().get_node("Lever/Knob") as Control
	knob.position.x += 4
	_sound(GEAR_SOUND, 0.0, 1.2)
	var spin := create_tween().set_parallel()
	for g in get_parent().get_node("Gears").get_children():
		var dir := 1.0 if g.get_index() % 2 == 0 else -1.0
		spin.tween_property(g, "rotation", dir * TAU * 2.0, 0.9).set_trans(Tween.TRANS_QUAD)
	for k in 6:
		get_tree().create_timer(k * 0.15).timeout.connect(_sound.bind(CLANK_SOUND, -4.0, 0.8))
	await spin.finished
	bridge.show()
	bridge.scale.y = 0.2
	var slam := create_tween()
	slam.tween_property(bridge, "scale:y", 1.0, 0.25).set_trans(Tween.TRANS_BOUNCE)
	await slam.finished
	_splash(Vector2(20 * 16, 6 * 16))
	_sound(SPLASH_SOUND, 0.0, 0.9)
	_shake(0.4, 3.0)
	await _say(BRIDGE[1][0], BRIDGE[1][1])
	await _say("Bobber", "All yours, kids! Watch the teeth!")
	GameState.unlock(&"cutscene")


func _splash(at: Vector2) -> void:
	for dx in [-14.0, 14.0]:
		var s := Sprite2D.new()
		s.texture = SPLASH
		s.hframes = 12
		s.modulate = WATER_TINT
		s.position = at + Vector2(dx, 0)
		s.z_index = 5
		get_parent().add_child(s)
		var t := s.create_tween()
		t.tween_property(s, "frame", 11, 0.5)
		t.tween_callback(s.queue_free)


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
