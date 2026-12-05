extends Node

const QUEST: QuestData = preload("res://data/quests/skrapbook.tres")
const BLOCKS_QUEST: QuestData = preload("res://data/quests/three_blocks.tres")
const SHADOW_LOOK: Texture2D = preload("res://assets/characters/clay_enemies/zephyrion/idle/01.png")
const BOSS_LOOKS := {
	&"iron_jaws": preload("res://assets/characters/bosses/iron_jaws/idle/00.png"),
	&"kilnoxx": preload("res://assets/characters/bosses/kilnoxx/idle/00.png"),
	&"captain_crackjack": preload("res://assets/characters/bosses/captain_crackjack/idle/00.png"),
}
const BUTTONS := 100
const TALK := [
	["Asmara", "Casimir! There you are. And who is this brave stranger?"],
	["Casimir", "Your Highness! This is Demari. They fought off a Clay Sludge to save me."],
	["Asmara", "Then you're welcome in my castle, Demari. Now, tell me everything."],
	["Demari", "I found an old game called SkrapTopia. I pressed Start... and woke up in a forest made of paper."],
	["Asmara", "Another soul pulled in from the other side... I'm sorry, Demari. That game has trapped many before you."],
	["Asmara", "The only way out is to defeat Yalboa, the Arts n' Krafts Witch. His castle lies far to the south."],
	["Asmara", "To reach it, you'd have to cross the Paper, Cloth and Scrap Metal kingdoms. And crossing a border is no easy thing."],
	["Demari", "Then how am I supposed to get there?"],
	["Asmara", "Leave that to me. With a royal pass, any border will open for..."],
]
const ALARM := [
	["Royal Guard", "Your Highness! Your Highness! The SkrapBook... it's been stolen from your chambers!"],
	["Asmara", "WHAT?! Seal the castle! Search every hall!"],
	["Royal Guard", "At once, Your Highness! I'll... go alert the Battalion!"],
]
const DEAL := [
	["Asmara", "The SkrapBook is one of the Sacred Items. It keeps its owner's memories safe... the one thing Yalboa's magic can't twist."],
	["Asmara", "Demari. Bring it back to me, and I'll guarantee your passage to the next kingdom, with everything you need for the road."],
	["Demari", "Deal. Where do we start?"],
	["Casimir", "Whoever took it can't have gone far. Let's search Block Town."],
	["Asmara", "I can't leave the castle unguarded. Take these Buttons for supplies."],
	["", "Received %d Buttons!" % BUTTONS],
	["", "New quest: The Stolen SkrapBook."],
]
# Each row: [boss to drop in (or ""), speaker, line].
const REVEAL := [
	["", "", "*CRACK!* The ceiling splits open!"],
	["", "???", "Want your little book back, princess?"],
	["", "???", "Then get past my crew. I'm on a deadline."],
	["iron_jaws", "", "A wind-up piranha drops in, ticking! It snaps up a letter block."],
	["kilnoxx", "", "A clay phoenix bursts down in flames and grabs another block!"],
	["captain_crackjack", "Captain CrackJack", "Attention! The Captain takes this block into protective custody!"],
	["", "???", "Subcontractors. Cheaper than wings."],
	["", "", "The shadow and its crew blast out through the roof!"],
	["", "Casimir", "Your Highness! They took the alphabet blocks!"],
	["", "Asmara", "The blocks that lock the old back alley... That's no accident."],
	["", "Asmara", "The fish dove into the woods pond. The bird flew to the kiln off the Road Carpet."],
	["", "Asmara", "And that pompous nutcracker marched to the train depot, east of town."],
	["", "Demari", "So we win back the blocks, and they lead us to the book?"],
	["", "Asmara", "Exactly. Now go!"],
	["", "", "New quest: The Three Blocks."],
]
const KNIGHTING := [
	["Asmara", "You opened the SkrapBook? Nobody has ever... Show me."],
	["Asmara", "Kneel, Demari."],
	["Asmara", "For returning the SkrapBook, I name you my personal knight, Knight of the Toy Box Kingdom."],
	["Asmara", "(The one person who can use the SkrapBook... I'll keep you close.)"],
	["Asmara", "As promised: a royal pass. The border to the Paper Kingdom will open for you."],
	["Asmara", "Casimir, go with them. Keep my knight in one piece."],
	["Casimir", "Polished and ready, Your Highness!"],
]
const ENDING := "res://ui/title/ending.tscn"
const BOSS_SPOTS: Array[Vector2] = [Vector2(-70, 50), Vector2(0, 62), Vector2(70, 50)]

@export var asmara_path: NodePath
@export var guard_path: NodePath
@export var throne_spot: Vector2
@export var door_spot: Vector2
@export var guard_stop: Vector2


func _ready() -> void:
	if GameState.has_flag(&"skrapbook_recovered") and not GameState.has_flag(&"knighted"):
		var g := get_node_or_null(guard_path)
		if g:
			g.queue_free()
		var a := get_node_or_null(asmara_path) as Node2D
		if a:
			a.position = throne_spot
		_knight.call_deferred()
		return
	if GameState.has_flag(&"quest_skrapbook"):
		var g := get_node_or_null(guard_path)
		if g:
			g.queue_free()
		var a := get_node_or_null(asmara_path) as Node2D
		if a:
			a.position = throne_spot
		return
	var guard := get_node_or_null(guard_path) as Node2D
	if guard:
		guard.hide()
	var asmara := get_node_or_null(asmara_path) as Node2D
	if asmara:
		asmara.position = throne_spot
	_play.call_deferred()


func _play() -> void:
	while SceneManager.busy:
		await get_tree().process_frame
	GameState.lock(&"cutscene")
	var asmara := get_node_or_null(asmara_path) as Node2D
	var guard := get_node_or_null(guard_path) as Node2D
	for line in TALK:
		await _say(line[0], line[1])
	if guard:
		guard.position = door_spot
		guard.show()
		await _walk(guard, guard_stop, 0.5)
	for line in ALARM:
		await _say(line[0], line[1])
	if guard:
		await _walk(guard, door_spot, 0.35)
		guard.queue_free()
	for line in DEAL:
		await _say(line[0], line[1])
	GameState.add_buttons(BUTTONS)
	QuestManager.accept(QUEST)
	GameState.set_flag(&"quest_skrapbook")
	await _reveal()
	if asmara:
		await _walk(asmara, throne_spot, 0.4)
	GameState.unlock(&"cutscene")


func _knight() -> void:
	while SceneManager.busy:
		await get_tree().process_frame
	GameState.lock(&"cutscene")
	for line in KNIGHTING:
		await _say(line[0], line[1])
	GameState.set_flag(&"knighted")
	GameState.unlock(&"cutscene")
	# Save here so Continue after the ending lands in the castle with every boss beaten.
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		GameState.restore_party()
		GameState.save_game(get_tree().current_scene.scene_file_path, player.global_position)
	SceneManager.change_to(ENDING)


## The shadow (Zephyrion, kept as a silhouette) and the three bosses drop through the roof.
func _reveal() -> void:
	var stage := get_parent() as Node2D
	var top := throne_spot + Vector2(0, -10)
	var shadow := Sprite2D.new()
	shadow.texture = SHADOW_LOOK
	shadow.scale = Vector2.ONE * (56.0 / SHADOW_LOOK.get_height())
	shadow.modulate = Color(0, 0, 0, 0.85)
	shadow.position = top + Vector2(0, -200)
	shadow.z_index = 5
	var drops: Array[Sprite2D] = []
	for row in REVEAL:
		if row[0] == "" and row[2].begins_with("*CRACK"):
			_shake()
		if row[1] == "???" and shadow.get_parent() == null:
			await _hop_aside()
			stage.add_child(shadow)
			await _drop(shadow, top)
		if row[0] != "":
			var boss := Sprite2D.new()
			boss.texture = BOSS_LOOKS[StringName(row[0])]
			boss.scale = Vector2(0.25, 0.25)
			boss.z_index = 5
			var spot: Vector2 = throne_spot + BOSS_SPOTS[drops.size()]
			boss.position = spot + Vector2(0, -220)
			stage.add_child(boss)
			drops.append(boss)
			await _drop(boss, spot)
		if row[2].begins_with("The shadow and its crew"):
			_shake()
			var t := create_tween().set_parallel()
			for n: Sprite2D in drops + [shadow]:
				t.tween_property(n, "position:y", n.position.y - 260, 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
			await t.finished
			for n: Sprite2D in drops + [shadow]:
				n.queue_free()
		await _say(row[1], row[2])
	GameState.set_flag(&"bosses_revealed")
	QuestManager.accept(BLOCKS_QUEST)


## Asmara jumps off the throne to the left so the shadow doesn't land on her.
func _hop_aside() -> void:
	var asmara := get_node_or_null(asmara_path) as Node2D
	if asmara == null:
		return
	var to := throne_spot + Vector2(-36, 22)
	var t := create_tween()
	t.tween_property(asmara, "position", (asmara.position + to) / 2 + Vector2(0, -14), 0.15).set_ease(Tween.EASE_OUT)
	t.tween_property(asmara, "position", to, 0.15).set_ease(Tween.EASE_IN)
	await t.finished
	await _say("Asmara", "Eek!")


func _drop(n: Node2D, to: Vector2) -> void:
	var t := create_tween()
	t.tween_property(n, "position", to, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await t.finished
	_shake()


func _shake() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var t := create_tween()
	for i in 6:
		t.tween_property(cam, "offset", Vector2(randf_range(-4, 4), randf_range(-3, 3)), 0.04)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.04)


func _walk(actor: Node2D, to: Vector2, seconds: float) -> void:
	var t := create_tween()
	t.tween_property(actor, "position", to, seconds)
	await t.finished


func _say(speaker: String, text: String) -> void:
	var d := DialogueData.new()
	d.speaker = speaker
	d.lines.append(text)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame
