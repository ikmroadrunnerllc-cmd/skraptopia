class_name Clue
extends Signpost

@export var flag: StringName = &""
@export var needs_flags: Array[StringName] = []
@export var lines: Array = []
@export var locked_lines: Array = []
@export var done_lines: Array = []
@export_file("*.tscn") var target_scene: String = ""
@export var target_spawn: String = ""


func is_ready() -> bool:
	return needs_flags.all(func(f: StringName) -> bool: return GameState.has_flag(f))


func interact(_player: Node2D) -> void:
	var talk := lines
	if not is_ready():
		talk = locked_lines
	elif flag != &"" and GameState.has_flag(flag) and not done_lines.is_empty():
		talk = done_lines
	GameState.lock(&"clue")
	for line in talk:
		var d := DialogueData.new()
		d.speaker = line[0]
		d.lines.append(line[1])
		await Dialogue.play(d)
		while Dialogue.is_active():
			await get_tree().process_frame
	GameState.unlock(&"clue")
	if talk == lines and flag != &"":
		GameState.set_flag(flag)
	if talk != locked_lines and target_scene != "":
		SceneManager.change_to(target_scene, target_spawn)
