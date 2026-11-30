extends Node

const HISS_SOUND := preload("res://assets/audio/game/sfx/battle/poison.wav")
const PIP_LINES := [
	["Pip", "Whoa there! That fire wall's way too hot to cross."],
	["Pip", "The Magma Sludges in the bushes keep feeding it. Knock out 5 of them and it'll die down!"],
	["Casimir", "Five sludges. Five sections. Manageable."],
]

var _level: Node2D
var _last_progress := -1


func _ready() -> void:
	_level = get_parent() as Node2D
	GameState.flag_set.connect(_on_flag)
	_sync(false)
	var talk := _level.get_node_or_null("PipTalk") as Area2D
	if talk and not GameState.has_flag(&"pip_yard_seen"):
		talk.body_entered.connect(_on_pip_talk)


func _process(_delta: float) -> void:
	var p := QuestManager.get_progress(&"cool_kiln")
	if p != _last_progress:
		_sync(_last_progress >= 0)


func _on_flag(id: StringName) -> void:
	if id == &"kiln_cooled":
		_sync(true)


func _sync(play_fx: bool) -> void:
	var fw := _level.get_node_or_null("FireWall") as Node2D
	if not fw:
		return
	var done := GameState.has_flag(&"kiln_cooled")
	var progress := 5 if done else clampi(QuestManager.get_progress(&"cool_kiln"), 0, 5)
	for i in 5:
		var sec := fw.get_node_or_null("Section%d" % i) as Node2D
		if sec:
			var keep := i >= progress
			if sec.visible and not keep and play_fx:
				_sfx(HISS_SOUND)
				_shake(0.18, 2.5)
			sec.visible = keep
	var block := fw.get_node_or_null("Body/CollisionShape2D") as CollisionShape2D
	if block:
		block.set_deferred("disabled", progress >= 5)
	_last_progress = progress


func _on_pip_talk(body: Node) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"pip_yard_seen"):
		return
	GameState.set_flag(&"pip_yard_seen")
	for entry in PIP_LINES:
		var d := DialogueData.new()
		d.speaker = entry[0]
		d.lines.append(entry[1])
		await Dialogue.play(d)


func _shake(duration: float, amount: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if not cam:
		return
	var t := create_tween()
	var steps := maxi(2, int(duration / 0.05))
	for i in steps:
		t.tween_property(cam, "offset", Vector2(randf_range(-amount, amount), randf_range(-amount, amount)), 0.05)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.04)


func _sfx(stream: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = -5.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
