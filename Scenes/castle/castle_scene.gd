extends Node

const QUEST: QuestData = preload("res://data/quests/skrapbook.tres")
const BLOCKS_QUEST: QuestData = preload("res://data/quests/three_blocks.tres")
const SHADOW_LOOK: Texture2D = preload("res://assets/characters/clay_enemies/zephyrion/idle/01.png")
const BUTTONS := 100
const TALK := [
	["Asmara", "Cas, girl, where have you been? What took you so long?"],
	["Asmara", "..."],
	["Asmara", "What happened to your arm?"],
	["Asmara", "And who is that rando behind you?"],
	["Casimir", "A thousand apologies, Your Highness! I was ambushed!"],
	["Asmara", "Ambush...?"],
	["Casimir", "Yes! Ambushed! I was attacked from behind by a Clay Sludge."],
	["Casimir", "It caught me off guard and injured my arm. But luckily, this kind stranger was there to help."],
	["Asmara", "Hmm... You don't say..."],
	["Demari", "I'm sorry, if I may interject."],
	["Asmara", "Go ahead..."],
	["Demari", "I really need your help getting me home. I'm not sure where or what this place is..."],
	["Demari", "But I don't belong here, and I don't know how to get back."],
	["Asmara", "...Alright. Since you protected one of my own, I'll return the favor by telling you how you can get back home."],
	["Asmara", "This world is known as 'SkrapTopia.' Everything and everyone is made out of skrap."],
	["Asmara", "Nobody knows how this world started, nor how long it's been here..."],
	["Asmara", "However... What we do know is that the Arts n' Krafts witch, Yalboa, maintains this world and traps us here with magic."],
	["Demari", "...Magic?"],
	["Asmara", "If you have any hope of getting home, you must kill the witch and release the magic."],
	["Demari", "...Hmm... So, where can I find the witch?"],
	["Asmara", "Well, aren't we courageous..."],
	["Asmara", "...The witch's castle is stationed at the outskirts of the continent. From here, you'd have to traverse several kingdoms: paper, thread, and scrap metal."],
	["Demari", "...Oh..."],
	["Asmara", "Not to mention the expenses of travel..."],
	["Demari", "...."],
	["Asmara", "But don't sweat it, I'll repay your kindness for saving Cas by--"],
]
const ALARM := [
	["Royal Guard", "YOUR HIGHNESS!!!"],
	["Asmara", "What's the matter? Why are you yelling?"],
	["Royal Guard", "It's... GONE!!"],
	["Asmara", "Complete sentences, please..."],
	["Royal Guard", "The sacred item you've been hoarding... THE SKRAPBOOK HAS BEEN STOLEN!"],
	["Asmara", "What!?"],
	["Asmara", "Close all the kingdom borders NEOW! I refuse to let some thief run off with my stuff!"],
	["Casimir", "Your Highness, what shall I do?"],
	["Asmara", "Track down the thief and get back the SkrapBook, of course."],
	["Demari", "...and me?"],
	["Asmara", "Do I need to repeat myself? Both of you hurry and locate the thief before they have a chance to escape."],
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
	["iron_jaws", "", "A giant pipe-cleaner spider drops in on a thread! It snaps up a letter block."],
	["kilnoxx", "", "A blob of molten clay oozes down, sizzling, and swallows another block!"],
	["captain_crackjack", "Giant Mecha Orc Knight", "Attention! This block is in my protective custody!"],
	["", "???", "Subcontractors. Cheaper than wings."],
	["", "", "The shadow and its crew blast out through the roof!"],
	["", "Casimir", "Your Highness! They took the alphabet blocks!"],
	["", "Asmara", "The blocks that lock the old back alley... That's no accident."],
	["", "Asmara", "The spider hid in the woods pond. The blob oozed off to the kiln by the Road Carpet."],
	["", "Asmara", "And that pompous tin knight marched to the train depot, east of town."],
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
	if GameState.presenting():
		for line in GameState.PRESENTATION_CATCH_UP:
			await _say("", line)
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
	SceneManager.present_next()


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
			var boss := GameState.boss_look(StringName(row[0]))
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
