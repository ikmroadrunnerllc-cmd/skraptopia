extends Node

const HOOK := [
	["", "Click... clack... GRIND. A wind-up frog is stuck at the edge of the dock."],
	["", "Across the clay water, a huge clockwork fin circles a tin-can island. Block A sits right on top."],
	["Bobber", "Ribbit—krrrk!—that metal shark took the big A-block and chewed right through the bridge gears!"],
	["Bobber", "I could jump over and hit the manual lever, krrrk, if my spring wasn't rusted solid!"],
	["Casimir", "A fellow wind-up in distress? Say no more, friend. Tell us what you need."],
	["Asmara", "Make it quick. Every minute we play mechanic is another minute my SkrapBook gets further away."],
	["", "Demari quietly sketches Bobber's rusted spring in the notebook, then nods."],
]
const BRIDGE := [
	["", "Demari fits the New Spring and oils Bobber's key. Whirrrrr..."],
	["", "Bobber launches across the clay water and lands right on the lever!"],
]
const LEVER_SPOT := Vector2(360, 54)
const HOP_STEP := 14.0
const CLANK_SOUND := preload("res://assets/audio/game/sfx/world/step_wood.wav")

var _bobber: Node2D
var _fin: Node2D


func _ready() -> void:
	_bobber = get_parent().get_node_or_null("Bobber")
	_fin = get_parent().get_node_or_null("Fin")
	if GameState.is_defeated("boss_iron_jaws"):
		get_parent().get_node("BlockOnIsland").hide()
		_fin.hide()
	else:
		_circle_fin()
	if GameState.has_flag(&"bridge_down"):
		_bobber.position = LEVER_SPOT
	else:
		GameState.flag_set.connect(_on_flag)
	if not GameState.has_flag(&"creek_intro"):
		_hook.call_deferred()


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
	bridge.show()
	bridge.scale.y = 0.2
	var slam := create_tween()
	slam.tween_property(bridge, "scale:y", 1.0, 0.25).set_trans(Tween.TRANS_BOUNCE)
	await slam.finished
	await _say(BRIDGE[1][0], BRIDGE[1][1])
	await _say("Bobber", "All yours, kids! Watch the teeth!")
	GameState.unlock(&"cutscene")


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
