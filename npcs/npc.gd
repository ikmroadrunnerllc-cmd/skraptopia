class_name NPC
extends CharacterBody2D

const SHOP_MARKER: Texture2D = preload("res://assets/items/ninja_adventure/Object/MoneyBag.png")

@export var data: NPCData

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _zone: Area2D = $InteractionZone
@onready var _prompt: Control = $Prompt


func _ready() -> void:
	_prompt.hide()
	if data and data.sprite_sheet:
		_sprite.texture = data.sprite_sheet
		if data.row_per_direction:
			_sprite.vframes = 4
			# These sheets are drawn at double size, like the player's: show them at half scale to match.
			_sprite.scale = Vector2(0.5, 0.5)
			_sprite.position.y = -10
		else:
			# Sheets are 16-pixel frames; some are only 2 rows tall instead of 7.
			_sprite.vframes = maxi(1, data.sprite_sheet.get_height() / 16)
		_face(data.facing)
	else:
		_sprite.hide()
		$Placeholder.show()
	if data and not data.sells.is_empty():
		_add_shop_marker()
	_zone.body_entered.connect(func(b: Node) -> void: if b.has_method("add_interactable"): b.add_interactable(self))
	_zone.body_exited.connect(func(b: Node) -> void: if b.has_method("remove_interactable"): b.remove_interactable(self))


## A small money bag bobbing over the head, so shopkeepers stand out from a distance.
func _add_shop_marker() -> void:
	var bag := Sprite2D.new()
	bag.texture = SHOP_MARKER
	bag.position = Vector2(0, -34)
	bag.scale = Vector2(0.75, 0.75)
	add_child(bag)
	var bob := bag.create_tween().set_loops()
	bob.tween_property(bag, "position:y", -38.0, 0.6).set_trans(Tween.TRANS_SINE)
	bob.tween_property(bag, "position:y", -34.0, 0.6).set_trans(Tween.TRANS_SINE)


func set_prompt_visible(value: bool) -> void:
	_prompt.visible = value


func interact(player: Node2D) -> void:
	if data == null:
		return
	_face_towards(player.global_position)
	var quest := data.quest
	if quest == null:
		await Dialogue.play(data.dialogue, data.display_name)
		if data.heals:
			GameState.restore_party()
		if not data.sells.is_empty():
			await _after_close()
			await Shop.open(self, data.sells)
	else:
		match QuestManager.get_state(quest.id):
			QuestManager.State.NOT_STARTED:
				var choice: int = await Dialogue.play(quest.offer_dialogue, data.display_name)
				if choice == 0:
					QuestManager.accept(quest)
					await _after_close()
					await Dialogue.play(quest.accepted_dialogue, data.display_name)
				elif choice > 0:
					await _after_close()
					await Dialogue.play(quest.declined_dialogue, data.display_name)
			QuestManager.State.ACTIVE:
				await Dialogue.play(quest.active_dialogue, data.display_name)
			QuestManager.State.READY_TO_TURN_IN:
				await Dialogue.play(quest.ready_dialogue, data.display_name)
				QuestManager.complete(quest.id)
			QuestManager.State.COMPLETED:
				await Dialogue.play(quest.completed_dialogue if quest.completed_dialogue else data.dialogue, data.display_name)
	if data:
		_face(data.facing)


func _after_close() -> void:
	while Dialogue.is_active():
		await get_tree().process_frame


func _face_towards(target: Vector2) -> void:
	var d := target - global_position
	if absf(d.x) > absf(d.y):
		_face(3 if d.x > 0 else 2)
	else:
		_face(0 if d.y > 0 else 1)


func _face(direction: int) -> void:
	var d := clampi(direction, 0, 3)
	_sprite.frame = d * 4 if data and data.row_per_direction else d
