class_name StoryOnce
extends Node

@export var flag: StringName = &""
@export var lines: Array = []


func _ready() -> void:
	if GameState.has_flag(flag):
		return
	_play.call_deferred()


func _play() -> void:
	while SceneManager.busy:
		await get_tree().process_frame
	GameState.lock(&"cutscene")
	for line in lines:
		var d := DialogueData.new()
		d.speaker = line[0]
		d.lines.append(line[1])
		await Dialogue.play(d)
		while Dialogue.is_active():
			await get_tree().process_frame
	GameState.set_flag(flag)
	GameState.unlock(&"cutscene")
