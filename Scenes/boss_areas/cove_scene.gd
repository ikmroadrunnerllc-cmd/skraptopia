extends Node

const JAWS_LOOK: Texture2D = preload("res://assets/characters/bosses/iron_jaws/idle/00.png")
const FROG_LOOK: Texture2D = preload("res://assets/characters/ninja_adventure/Character/MaskFrog/SpriteSheet.png")
const BLOCK_LOOK: Texture2D = preload("res://assets/items/toys/toyset_32.png")
const BOSS_SPOT := Vector2(328, 126)
const DOCK_SPOT := Vector2(328, 262)
const AFTER := [
	["", "Iron Jaws' main spring pops right out of its back!"],
	["", "It shudders... ticks... and winds down."],
]
const THANKS := [
	["Bobber", "Ribbit! You did it! Here, kids. For the trouble, krrrk."],
	["", "Received 100 Buttons and 2 Glue Sticks!"],
	["Asmara", "One block down. Two to go. Let's move."],
]


func _ready() -> void:
	if GameState.has_flag(&"creek_done"):
		return
	if GameState.is_defeated("boss_iron_jaws"):
		_after_win.call_deferred()
	elif not GameState.has_flag(&"cove_intro"):
		_intro.call_deferred()


func _intro() -> void:
	var boss := get_parent().get_node_or_null("Boss") as Node2D
	if boss:
		boss.modulate.a = 0.0
	await _wait_ready()
	GameState.lock(&"cutscene")
	await _say("", "The clay water bubbles and churns...")
	if boss:
		var home := boss.position
		boss.position = home + Vector2(0, 24)
		var t := create_tween().set_parallel()
		t.tween_property(boss, "position", home, 0.5).set_trans(Tween.TRANS_BACK)
		t.tween_property(boss, "modulate:a", 1.0, 0.3)
		await t.finished
	await _say("", "Iron Jaws bursts out of the water, Block A snapped between its hinged jaws!")
	await _say("Iron Jaws", "KRRK-CHOMP! Shiny block! Shiny scraps! All mine!")
	GameState.set_flag(&"cove_intro")
	GameState.unlock(&"cutscene")


func _after_win() -> void:
	var jaws := Sprite2D.new()
	jaws.texture = JAWS_LOOK
	jaws.scale = Vector2(0.25, 0.25)
	jaws.position = BOSS_SPOT
	get_parent().add_child(jaws)
	await _wait_ready()
	GameState.lock(&"cutscene")
	var spring := Line2D.new()
	spring.width = 2.0
	spring.default_color = Color(0.8, 0.8, 0.85)
	for k in 7:
		spring.add_point(Vector2(4 if k % 2 == 0 else -4, -k * 3))
	spring.position = BOSS_SPOT + Vector2(-10, -10)
	get_parent().add_child(spring)
	var pop := create_tween()
	pop.tween_property(spring, "position", spring.position + Vector2(-30, -60), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pop.tween_property(spring, "modulate:a", 0.0, 0.3)
	await _say(AFTER[0][0], AFTER[0][1])
	var shake := create_tween()
	for i in 6:
		shake.tween_property(jaws, "position:x", BOSS_SPOT.x + (3 if i % 2 == 0 else -3), 0.06)
	shake.tween_property(jaws, "rotation", 0.5, 0.6)
	shake.parallel().tween_property(jaws, "modulate", Color(0.6, 0.6, 0.65), 0.6)
	await shake.finished
	await _say(AFTER[1][0], AFTER[1][1])
	var block := Sprite2D.new()
	block.texture = BLOCK_LOOK
	block.region_enabled = true
	block.region_rect = Rect2(0, 128, 32, 32)
	block.scale = Vector2(0.5, 0.5)
	block.position = BOSS_SPOT
	get_parent().add_child(block)
	var spit := create_tween()
	spit.tween_method(func(k: float) -> void: block.position = BOSS_SPOT.lerp(DOCK_SPOT, k) + Vector2(0, -50 * sin(k * PI)), 0.0, 1.0, 0.7)
	await spit.finished
	await _say("", "Iron Jaws spits Block A out onto the dock!")
	var frog := Sprite2D.new()
	frog.texture = FROG_LOOK
	frog.hframes = 4
	frog.vframes = maxi(1, FROG_LOOK.get_height() / 16)
	frog.position = DOCK_SPOT + Vector2(-40, 60)
	get_parent().add_child(frog)
	var hop := create_tween()
	hop.tween_property(frog, "position", DOCK_SPOT + Vector2(-24, 10), 0.6)
	await hop.finished
	block.queue_free()
	GameState.add_buttons(100)
	GameState.add_item(&"glue_stick", 2)
	for line in THANKS:
		await _say(line[0], line[1])
	GameState.set_flag(&"creek_done")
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
