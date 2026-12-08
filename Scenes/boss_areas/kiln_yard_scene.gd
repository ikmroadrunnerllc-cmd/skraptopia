extends Node

const HISS_SOUND := preload("res://assets/audio/game/sfx/battle/poison.wav")
const BURN_SOUND := preload("res://assets/audio/ninja_adventure/Sounds/Elemental/Fire2.wav")
const SMOKE := preload("res://assets/effects/ninja_adventure/Particle/Fire.png")
const NEST_COUNT := 5
## Presentation run: only this many sludges are left to beat; the rest count as already cleared.
const PRESENTATION_NESTS := 2
const PIP_LINES := [
	["Pip", "Whoa there! That fire wall's way too hot to cross."],
	["Pip", "The Magma Sludges by the wall vents keep feeding it. Knock out 5 of them and it'll die down!"],
	["Casimir", "Five sludges. Five sections. Manageable."],
]
const FIRST_BURN := ["Casimir", "Ow! Right. The walls bite. Watch the glow before you cross."]

var _level: Node2D
var _last_progress := -1
var _burning := false
var _flicker := 0.0


func _ready() -> void:
	_level = get_parent() as Node2D
	GameState.flag_set.connect(_on_flag)
	QuestManager.quest_started.connect(_on_quest_started)
	_sync(false)
	var pip := _level.get_node_or_null("Pip") as Node2D
	if pip and not GameState.has_flag(&"kiln_cooled"):
		var pointer := Pickup.AddPointer(pip, 30.0)
		GameState.flag_set.connect(func(id: StringName) -> void:
			if id == &"kiln_cooled" and is_instance_valid(pointer):
				pointer.queue_free())
	var talk := _level.get_node_or_null("PipTalk") as Area2D
	if talk and not GameState.has_flag(&"pip_yard_seen"):
		talk.body_entered.connect(_on_pip_talk)
	_show_nests(QuestManager.get_state(&"cool_kiln") != QuestManager.State.NOT_STARTED)
	var fresh: Array[int] = []
	for i in NEST_COUNT:
		var spout := _spout(i)
		if not spout:
			continue
		spout.player_hit.connect(_on_burned)
		if GameState.has_flag(_vent_flag(i)):
			_go_dark(spout)
		elif GameState.is_defeated("kiln_nest_%d" % (i + 1)):
			fresh.append(i)
	if not fresh.is_empty():
		_plug.call_deferred(fresh)


func _process(delta: float) -> void:
	var p := QuestManager.get_progress(&"cool_kiln")
	if p != _last_progress:
		_sync(_last_progress >= 0)
	_flicker += delta
	var fw := _level.get_node_or_null("FireWall") as Node2D
	if fw and fw.visible:
		var step := int(_flicker * 10.0)
		for sec in fw.get_children():
			var tongues := sec.get_node_or_null("Tongues")
			if tongues and (sec as CanvasItem).visible:
				for f in tongues.get_children():
					var s := f as Sprite2D
					s.frame = (step + s.get_index()) % 8


func _on_flag(id: StringName) -> void:
	if id == &"kiln_cooled":
		_sync(true)


func _on_quest_started(quest: QuestData) -> void:
	if quest.id == &"cool_kiln":
		if GameState.presenting():
			QuestManager._progress[&"cool_kiln"] = NEST_COUNT - PRESENTATION_NESTS
		_show_nests(true)


func _show_nests(on: bool) -> void:
	var nests := _level.get_node_or_null("Nests")
	if not nests:
		return
	for n in nests.get_children():
		(n as CanvasItem).visible = on


func _spout(i: int) -> FireSpout:
	return _level.get_node_or_null("FireSpouts/Spout%d" % (i + 1)) as FireSpout


func _vent_flag(i: int) -> StringName:
	return StringName("yard_vent_%d_out" % (i + 1))


func _go_dark(spout: FireSpout) -> void:
	spout.active = false
	(spout.get_node("Mouth") as CanvasItem).modulate = Color(0.35, 0.3, 0.3)


# Back from beating a nest: its vent hisses, smokes and goes dark, and a part of the wall dies out
func _plug(fresh: Array[int]) -> void:
	while SceneManager.busy:
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	for i in fresh:
		var spout := _spout(i)
		GameState.set_flag(_vent_flag(i))
		spout.stop()
		_sfx(HISS_SOUND)
		_shake(0.2, 2.5)
		_smoke(spout.global_position)
		await get_tree().create_timer(0.35).timeout
	var fw := _level.get_node_or_null("FireWall") as Node2D
	if not fw or not fw.visible:
		return
	var progress := clampi(QuestManager.get_progress(&"cool_kiln"), 0, NEST_COUNT)
	var sec := fw.get_node_or_null("Section%d" % (progress - 1)) as CanvasItem
	if sec:
		sec.visible = true
		sec.modulate = Color.WHITE
		var t := create_tween()
		t.tween_property(sec, "modulate:a", 0.0, 0.6)
		t.tween_callback(func() -> void:
			sec.visible = false
			sec.modulate = Color.WHITE)
		_sfx(HISS_SOUND)
		_shake(0.25, 3.0)


func _smoke(at: Vector2) -> void:
	for k in 3:
		var s := Sprite2D.new()
		s.texture = SMOKE
		s.hframes = 8
		s.modulate = Color(0.45, 0.42, 0.42, 0.9)
		s.z_index = 5
		_level.add_child(s)
		s.global_position = at + Vector2(randf_range(-4, 4), -4.0 * k)
		var t := s.create_tween().set_parallel()
		t.tween_property(s, "frame", 7, 0.6).set_delay(k * 0.12)
		t.tween_property(s, "position:y", s.position.y - 14.0, 0.7).set_delay(k * 0.12)
		t.chain().tween_callback(s.queue_free)


func _sync(play_fx: bool) -> void:
	var fw := _level.get_node_or_null("FireWall") as Node2D
	if not fw:
		return
	var done := GameState.has_flag(&"kiln_cooled")
	var progress := NEST_COUNT if done else clampi(QuestManager.get_progress(&"cool_kiln"), 0, NEST_COUNT)
	for i in NEST_COUNT:
		var sec := fw.get_node_or_null("Section%d" % i) as Node2D
		if sec:
			var keep := i >= progress
			if sec.visible and not keep and play_fx:
				_sfx(HISS_SOUND)
				_shake(0.18, 2.5)
			sec.visible = keep
	var block := fw.get_node_or_null("Body/CollisionShape2D") as CollisionShape2D
	if block:
		block.set_deferred("disabled", progress >= NEST_COUNT)
	_last_progress = progress


func _on_pip_talk(body: Node) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"pip_yard_seen"):
		return
	GameState.set_flag(&"pip_yard_seen")
	for entry in PIP_LINES:
		await _say(entry[0], entry[1])


# Burned by a fireball: a flash and back to the yard's entrance, no HP lost
func _on_burned() -> void:
	if _burning:
		return
	_burning = true
	var player := _level.get_node("player") as Node2D
	_sfx(BURN_SOUND)
	_shake(0.2, 3.0)
	GameState.lock(&"burned")
	var spr := player.get_node_or_null("AnimatedSprite2D") as CanvasItem
	if spr:
		var t := create_tween()
		for k in 3:
			t.tween_property(spr, "modulate", Color(2.0, 0.7, 0.3), 0.07)
			t.tween_property(spr, "modulate", Color.WHITE, 0.07)
		await t.finished
	var arrive := _level.get_node_or_null("Arrive") as Node2D
	if arrive:
		player.global_position = arrive.global_position
	await get_tree().create_timer(0.2).timeout
	GameState.unlock(&"burned")
	if not GameState.has_flag(&"yard_burned_seen"):
		GameState.set_flag(&"yard_burned_seen")
		await _say(FIRST_BURN[0], FIRST_BURN[1])
	_burning = false


func _say(speaker: String, text: String) -> void:
	var d := DialogueData.new()
	d.speaker = speaker
	d.lines.append(text)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame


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
