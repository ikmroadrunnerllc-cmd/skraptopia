class_name Shrine
extends StaticBody2D


func _ready() -> void:
	$Prompt.hide()
	$InteractionZone.body_entered.connect(func(b: Node) -> void: if b.has_method("add_interactable"): b.add_interactable(self))
	$InteractionZone.body_exited.connect(func(b: Node) -> void: if b.has_method("remove_interactable"): b.remove_interactable(self))


func set_prompt_visible(value: bool) -> void:
	$Prompt.visible = value


func interact(_player: Node2D) -> void:
	var ask := DialogueData.new()
	ask.lines.append("A little shrine glows softly. Rest and save?")
	ask.choices.append("Yes")
	ask.choices.append("No")
	if await Dialogue.play(ask, "Shrine") != 0:
		return
	while Dialogue.is_active():
		await get_tree().process_frame
	GameState.restore_party()
	var saved := GameState.save_game(get_tree().current_scene.scene_file_path, global_position + Vector2(0, 20))
	var done := DialogueData.new()
	done.lines.append("The party feels rested. Game saved." if saved else "The shrine flickers... the game could not be saved.")
	await Dialogue.play(done, "Shrine")
