extends Node

## The guard sprite with one sleeve torn off, so he looks like a guard but not quite.
const THIEF_SHEET: Texture2D = preload("res://assets/characters/thief/thief_sheet.png")
## His clay model photographed in 6 frames, outlined so it sits in the pixel world; it loops like stop-motion.
const ZEPHYRION_LOOK: Texture2D = preload("res://assets/characters/clay_enemies/zephyrion/overworld_idle.png")
const ZEPHYRION_FRAMES := 6
const BADGE_ICON: Texture2D = preload("res://assets/items/lair/needle_badge.png")
const THIEF_SPOT := Vector2(216, 248)
const ZEPHYRION_SPOT := Vector2(280, 248)
const TRAPDOOR := Vector2(488, 72)
const BACK_DOOR := Vector2(600, 330)
const MEET := [
	["", "The tavern goes quiet."],
	["", "A palace guard sits in the corner, counting a pile of coins."],
	["Casimir", "That's no guard. That uniform is missing a sleeve!"],
	["Casimir", "Wait... That's the guard who ran into the throne room shouting \"stolen\"! It was HIM!"],
	["Zephyrion", "Ugh. Customers. I said a QUIET table."],
	["Demari", "That voice... You're the shadow from the throne room!"],
	["Zephyrion", "You beat the spider. The sludge. Even the Orc Knight. My whole crew!"],
	["Zephyrion", "That's it. I'm paying off my partner and getting out of this kingdom."],
	["Demari", "How many eyes does one guy need?"],
	["Zephyrion", "All of them. I keep an eye on my money."],
	["Zephyrion", "The book's mine. My partner here is just collecting his half."],
]
const ESCAPE := [
	["", "In the mess, the fake guard grabs the coins and bolts for the back door."],
	["", "Something small and shiny clinks on the floor."],
	["", "It's a badge shaped like a sewing needle."],
]
const AFTER := [
	["Casimir", "That's Yalboa's mark. So the witch is behind this."],
	["Zephyrion", "Gotta run. Roll. Ooze. Whatever."],
]
const GONE := [
	["", "Zephyrion drops through a trapdoor behind the bar!"],
	["Casimir", "After him!"],
]

var _thief: Sprite2D
var _zephyrion: Sprite2D


func _ready() -> void:
	if GameState.has_flag(&"tavern_seen"):
		return
	_thief = Sprite2D.new()
	_thief.name = "Thief"
	_thief.texture = THIEF_SHEET
	_thief.hframes = 4
	_thief.vframes = 7
	_thief.frame = 0
	_thief.position = THIEF_SPOT
	_zephyrion = Sprite2D.new()
	_zephyrion.name = "Zephyrion"
	_zephyrion.texture = ZEPHYRION_LOOK
	_zephyrion.hframes = ZEPHYRION_FRAMES
	_zephyrion.offset.y = -ZEPHYRION_LOOK.get_height() * 0.5
	# Bound to Zephyrion so the endless loop stops when he drops through the trapdoor.
	var loop := create_tween().bind_node(_zephyrion).set_loops()
	loop.tween_property(_zephyrion, "frame", ZEPHYRION_FRAMES - 1, ZEPHYRION_FRAMES / 6.0).from(0)
	_zephyrion.position = ZEPHYRION_SPOT
	for actor: Sprite2D in [_thief, _zephyrion]:
		actor.z_index = 1
		get_parent().add_child.call_deferred(actor)
	_play.call_deferred()


func _play() -> void:
	while SceneManager.busy:
		await get_tree().process_frame
	GameState.lock(&"cutscene")
	for line in MEET:
		await _say(line[0], line[1])
	_shake()
	await _flip_table()
	await _say("", "Zephyrion flips the table! Mugs and plates fly everywhere!")
	var run := create_tween()
	run.tween_property(_thief, "position", BACK_DOOR, 0.6)
	# Face right and cycle the four walk frames (column 3 of the sheet) while running.
	run.parallel().tween_method(func(step: int) -> void: _thief.frame = (step % 4) * 4 + 3, 0, 8, 0.6)
	var badge := _drop_badge()
	for line in ESCAPE:
		await _say(line[0], line[1])
	_thief.queue_free()
	GameState.give_key_item(&"needle_badge")
	_raise_badge(badge)
	await _say("", "You got the Needle Badge!")
	badge.queue_free()
	for line in AFTER:
		await _say(line[0], line[1])
	var t := create_tween()
	t.tween_property(_zephyrion, "position", TRAPDOOR, 0.8)
	t.tween_property(_zephyrion, "scale", Vector2.ZERO, 0.25)
	await t.finished
	_zephyrion.queue_free()
	for line in GONE:
		await _say(line[0], line[1])
	GameState.set_flag(&"tavern_seen")
	GameState.unlock(&"cutscene")


func _flip_table() -> void:
	var table := get_parent().get_node_or_null("Table4") as Node2D
	if table == null:
		return
	var t := create_tween()
	t.tween_property(table, "position", table.position + Vector2(8, -22), 0.15).set_ease(Tween.EASE_OUT)
	t.tween_property(table, "position", table.position + Vector2(14, -8), 0.15).set_ease(Tween.EASE_IN)
	t.tween_property(table, "modulate", Color(0.7, 0.6, 0.55), 0.1)
	await t.finished


# The badge falls where the thief sat and bounces twice on the floor.
func _drop_badge() -> Sprite2D:
	var badge := Sprite2D.new()
	badge.texture = BADGE_ICON
	badge.z_index = 2
	badge.position = THIEF_SPOT + Vector2(0, -14)
	get_parent().add_child(badge)
	var t := create_tween()
	t.tween_property(badge, "position:y", THIEF_SPOT.y + 6, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(badge, "position:y", THIEF_SPOT.y, 0.12).set_ease(Tween.EASE_OUT)
	t.tween_property(badge, "position:y", THIEF_SPOT.y + 6, 0.12).set_ease(Tween.EASE_IN)
	return badge


# Picked up: the badge floats up, grows a little and glints.
func _raise_badge(badge: Sprite2D) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(badge, "position:y", THIEF_SPOT.y - 18, 0.4).set_ease(Tween.EASE_OUT)
	t.tween_property(badge, "scale", Vector2(1.5, 1.5), 0.4)
	var glint := create_tween().set_loops(3)
	glint.tween_property(badge, "modulate", Color(1.8, 1.8, 1.6), 0.12)
	glint.tween_property(badge, "modulate", Color.WHITE, 0.2)


func _shake() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var t := create_tween()
	for i in 6:
		t.tween_property(cam, "offset", Vector2(randf_range(-4, 4), randf_range(-3, 3)), 0.04)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.04)


func _say(speaker: String, text: String) -> void:
	var d := DialogueData.new()
	d.speaker = speaker
	d.lines.append(text)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame
