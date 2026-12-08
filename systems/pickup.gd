class_name Pickup
extends Area2D

@export var flag: StringName = &""
@export_multiline var message: String = ""
@export var item: StringName = &""
@export var quest: StringName = &""
## Hand-drawn pages that open over the game after the pickup message.
@export var pages: Array[Texture2D] = []
## Show a bouncing arrow above the item until it is picked up.
@export var pointer: bool = false


func _ready() -> void:
	if GameState.has_flag(flag):
		queue_free()
		return
	body_entered.connect(_on_body_entered)
	if pointer:
		_add_pointer()
	if quest != &"" and QuestManager.get_state(quest) == QuestManager.State.NOT_STARTED:
		hide()
		set_deferred("monitoring", false)
		QuestManager.quest_started.connect(_on_quest_started)


func _add_pointer() -> void:
	AddPointer(self, 0.0)


## A yellow arrow bouncing above `target`, `height` pixels above its origin. Free it to remove it.
static func AddPointer(target: Node2D, height: float) -> Node2D:
	var arrow := Polygon2D.new()
	arrow.name = "Pointer"
	arrow.polygon = PackedVector2Array([Vector2(-6, -8), Vector2(6, -8), Vector2(0, 0)])
	arrow.color = Color(1.0, 0.85, 0.2)
	var outline := Line2D.new()
	outline.points = PackedVector2Array([Vector2(-6, -8), Vector2(6, -8), Vector2(0, 0), Vector2(-6, -8)])
	outline.width = 1.5
	outline.default_color = Color(0.15, 0.08, 0.05)
	arrow.add_child(outline)
	arrow.position = Vector2(0, -2 - height)
	arrow.z_index = 5
	target.add_child(arrow)
	var bob := arrow.create_tween().set_loops()
	bob.tween_property(arrow, "position:y", -8.0 - height, 0.45).set_trans(Tween.TRANS_SINE)
	bob.tween_property(arrow, "position:y", -2.0 - height, 0.45).set_trans(Tween.TRANS_SINE)
	return arrow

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
