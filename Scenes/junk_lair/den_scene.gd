extends Node

const ZEPHYRION_LOOK: Texture2D = preload("res://assets/characters/clay_enemies/zephyrion/idle/01.png")
const BOOK_LOOK: Texture2D = preload("res://assets/items/ninja_adventure/Object/Book.png")
const THRONE_ROOM := "res://Scenes/castle/throne_room.tscn"
const BOSS_SPOT := Vector2(312, 256)
const TALK := [
	["Zephyrion", "You followed me through all that junk? Fine. Let's talk business."],
	["Zephyrion", "Yalboa pays in gold. Your princess pays in \"thank yous\"."],
	["Zephyrion", "I'm a lump of dirt clay in a kingdom of toys. Nobody hires clay."],
	["Zephyrion", "I take the jobs I get."],
	["Asmara", "You could have come to the castle."],
	["Zephyrion", "And stood in line behind the tin soldiers? No thanks, Your Highness."],
	["Zephyrion", "The book stays with me. Come and get it."],
]
const LAST_WORDS := [
	["Zephyrion", "You think I wanted this? Clay doesn't pay rent, kid..."],
]
const REVERSAL := [
	["", "Zephyrion crumbles into a pile of dirt."],
	["", "The SkrapBook drops into the dust... and Demari's notebook starts to glow."],
	["", "The notebook's pages tear free and fly into the SkrapBook!"],
	["Asmara", "It... opened for you. Nobody has ever been able to open it."],
	["Demari", "It feels like it remembers everything. Every page we wrote."],
	["Casimir", "Well! I suppose it's found its owner."],
	["Asmara", "Come. Back to the castle. There's something I need to do."],
]


func _ready() -> void:
	if GameState.has_flag(&"skrapbook_recovered"):
		return
	if GameState.is_defeated("boss_zephyrion"):
		_after_win.call_deferred()
	elif not GameState.has_flag(&"den_talk"):
		_talk.call_deferred()


func _talk() -> void:
	await _wait_ready()
	GameState.lock(&"cutscene")
	for line in TALK:
		await _say(line[0], line[1])
	GameState.set_flag(&"den_talk")
	GameState.unlock(&"cutscene")


func _after_win() -> void:
	var zephyrion := Sprite2D.new()
	zephyrion.texture = ZEPHYRION_LOOK
	zephyrion.scale = Vector2.ONE * (56.0 / ZEPHYRION_LOOK.get_height())
	zephyrion.offset.y = -ZEPHYRION_LOOK.get_height() * 0.5
	zephyrion.position = BOSS_SPOT
	get_parent().add_child(zephyrion)
	await _wait_ready()
	GameState.lock(&"cutscene")
	for line in LAST_WORDS:
		await _say(line[0], line[1])
	var t := create_tween().set_parallel()
	t.tween_property(zephyrion, "scale:y", 0.0, 0.8)
	t.tween_property(zephyrion, "modulate", Color(0.45, 0.3, 0.2), 0.8)
	await t.finished
	zephyrion.queue_free()
	var dirt := ColorRect.new()
	dirt.color = Color(0.4, 0.28, 0.18)
	dirt.size = Vector2(28, 6)
	dirt.position = BOSS_SPOT + Vector2(-14, -4)
	dirt.z_index = -1
	get_parent().add_child(dirt)
	var book := Sprite2D.new()
	book.texture = BOOK_LOOK
	book.position = BOSS_SPOT + Vector2(0, -10)
	get_parent().add_child(book)
	for i in 2:
		await _say(REVERSAL[i][0], REVERSAL[i][1])
	await _pages_fly(book.position)
	for i in range(2, REVERSAL.size()):
		await _say(REVERSAL[i][0], REVERSAL[i][1])
	GameState.give_key_item(&"skrapbook")
	await _say("", "You got the SkrapBook!")
	GameState.set_flag(&"skrapbook_recovered")
	QuestManager.complete(&"skrapbook")
	GameState.unlock(&"cutscene")
	SceneManager.change_to(THRONE_ROOM, "FromTown")


func _pages_fly(to: Vector2) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var from := player.global_position if player else to + Vector2(0, 80)
	var t := create_tween().set_parallel()
	for i in 6:
		var page := ColorRect.new()
		page.color = Color(1, 1, 0.92)
		page.size = Vector2(5, 7)
		page.position = from + Vector2(randf_range(-8, 8), randf_range(-12, 0))
		page.z_index = 5
		get_parent().add_child(page)
		t.tween_property(page, "position", to, 0.5 + i * 0.1).set_trans(Tween.TRANS_SINE)
		t.tween_property(page, "modulate:a", 0.0, 0.2).set_delay(0.45 + i * 0.1)
	await t.finished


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
