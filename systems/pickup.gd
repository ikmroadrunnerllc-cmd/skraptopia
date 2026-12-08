class_name Pickup
extends Area2D

@export var flag: StringName = &""
@export_multiline var message: String = ""
@export var item: StringName = &""
@export var quest: StringName = &""
## Hand-drawn pages that open over the game after the pickup message.
@export var pages: Array[Texture2D] = []


func _ready() -> void:
	if GameState.has_flag(flag):
		queue_free()
		return
	body_entered.connect(_on_body_entered)
	if quest != &"" and QuestManager.get_state(quest) == QuestManager.State.NOT_STARTED:
		hide()
		set_deferred("monitoring", false)
		QuestManager.quest_started.connect(_on_quest_started)


func _on_quest_started(q: QuestData) -> void:
	if q.id != quest:
		return
	show()
	set_deferred("monitoring", true)


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player") or GameState.has_flag(flag) or SceneManager.busy:
		return
	GameState.set_flag(flag)
	if GameState.KEY_ITEMS.has(item):
		GameState.give_key_item(item)
	elif item != &"":
		GameState.add_item(item)
	hide()
	var d := DialogueData.new()
	d.lines.append(message)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame
	await PaperPages.Open(pages)
	queue_free()
