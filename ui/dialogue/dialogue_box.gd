extends CanvasLayer

signal _step(value: int)

const CHARS_PER_SECOND := 45.0
const INPUT_GRACE_MS := 150
const VOICE_DIR := "res://assets/audio/game/sfx/voices/"
const VOWELS := "aeiou"
const DEEP_VOICES := ["Casimir", "Royal Guard", "Battalion Guard", "Zephyrion", "Clay Sludge", "Village Elder", "???", "Giant Mecha Orc Knight", "Pip", "The Conductor", "Nutcracker Cadet"]
const SILENT_SPEAKERS := ["", "Sign"]
## Painted portraits shown at the left of the talk box while that character speaks.
const PORTRAITS := {
	"Asmara": "res://assets/characters/portraits/asmara.png",
	"Princess Asmara": "res://assets/characters/portraits/asmara.png",
	"Demari": "res://assets/characters/portraits/demari.png",
	"Casimir": "res://assets/characters/portraits/casimir.png",
}
const PORTRAIT_WIDTH := 92.0
const BOX_LEFT := 12.0
## Lines of text the talk box shows at once; longer lines continue in another box.
const MAX_LINES := 3

@onready var _root: Control = %DialogueRoot
@onready var _nameplate: PanelContainer = %Nameplate
@onready var _name: Label = %SpeakerName
@onready var _text: RichTextLabel = %DialogueText
@onready var _more: Label = %MoreIndicator
@onready var _choices: ChoiceList = %Choices
@onready var _choice_panel: PanelContainer = %ChoicePanel

var _active: bool = false
var _typing: bool = false
var _opened_ms: int = 0
var _blink: float = 0.0
var _voice: AudioStreamPlayer
var _voice_set: String = ""
var _voice_pitch: float = 1.0
var _voiced_chars: int = 0
var voice_count: int = 0
var _portrait_frame: PanelContainer
var _portrait: TextureRect


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_voice = AudioStreamPlayer.new()
	_voice.name = "Voice"
	_voice.volume_db = 0.0
	add_child(_voice)
	_root.hide()
	_choice_panel.hide()
	_choices.chosen.connect(func(i: int) -> void: _step.emit(i))
	_make_portrait()
	# The blinking "more" arrow floats in the box's corner instead of taking a text row.
	_more.reparent(_root.get_node("Box/Panel"))
	_more.size_flags_horizontal = Control.SIZE_SHRINK_END
	_more.size_flags_vertical = Control.SIZE_SHRINK_END


## A framed picture the same height as the talk box, at its left edge.
func _make_portrait() -> void:
	var box := _root.get_node("Box") as Control
	_portrait_frame = PanelContainer.new()
	_portrait_frame.name = "PortraitFrame"
	_portrait_frame.anchor_top = 1.0
	_portrait_frame.anchor_bottom = 1.0
	_portrait_frame.offset_left = BOX_LEFT
	_portrait_frame.offset_right = BOX_LEFT + PORTRAIT_WIDTH
	_portrait_frame.offset_top = box.offset_top
	_portrait_frame.offset_bottom = box.offset_bottom
	_portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_portrait_frame)
	_portrait = TextureRect.new()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_portrait_frame.add_child(_portrait)
	_portrait_frame.hide()


func _show_portrait(speaker: String) -> void:
	var path: String = PORTRAITS.get(speaker, "")
	var box := _root.get_node("Box") as Control
	_portrait_frame.visible = path != ""
	if path != "":
		_portrait.texture = load(path)
	box.offset_left = BOX_LEFT + (PORTRAIT_WIDTH + 4.0 if path != "" else 0.0)


func is_active() -> bool:
	return _active


## Bosses stand in their areas as a node called "Boss".
const BOSS_SPEAKERS: Array[String] = ["Giant Pipe Spider", "Giant Magma Sludge", "Giant Mecha Orc Knight", "Zephyrion"]


## Demari turns toward whoever talks; Casimir turns toward them too (or toward Demari).
func _face_speaker(speaker: String) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or speaker == "" or not player.has_method("face_toward"):
		return
	var casimir := player.get_parent().get_node_or_null("CasimirFollower") as Node2D
	if speaker == "Demari":
		if casimir:
			casimir.face_toward(player.global_position)
		return
	var who: Node2D = casimir if speaker == "Casimir" else _speaker_node(speaker)
	if who == null:
		return
	player.face_toward(who.global_position)
	if casimir and who != casimir:
		casimir.face_toward(who.global_position)


func _speaker_node(speaker: String) -> Node2D:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	var n := scene.find_child(speaker.replace(" ", ""), true, false) as Node2D
	if n == null and speaker in BOSS_SPEAKERS:
		n = scene.find_child("Boss", true, false) as Node2D
	return n


func play(data: DialogueData, default_speaker: String = "") -> int:
	if _active or data == null or data.lines.is_empty():
		return -1
	_active = true
	_opened_ms = Time.get_ticks_msec()
	GameState.lock(&"dialogue")
	var speaker := data.speaker if data.speaker != "" else default_speaker
	_face_speaker(speaker)
	_name.text = speaker
	_nameplate.visible = speaker != ""
	_show_portrait(speaker)
	_set_voice(speaker)
	_root.show()
	await get_tree().process_frame
	var pages: Array[String] = []
	for line: String in data.lines:
		pages.append_array(SplitToFit(line))
	var result := -1
	for i in pages.size():
		var last := i == pages.size() - 1
		_show_line(pages[i])
		if last and not data.choices.is_empty():
			while _typing:
				await get_tree().process_frame
			if not _active:
				break
			_more.hide()
			_choices.set_choices(data.choices)
			_choice_panel.show()
			_choices.focus_first()
			result = await _step
			_choice_panel.hide()
		else:
			var r: int = await _step
			if r == -2:
				result = -1
				break
	_close()
	return result


## Break a line that is too tall for the box into several boxes, cutting between words.
func SplitToFit(line: String) -> Array[String]:
	var out: Array[String] = []
	var words := line.split(" ")
	var current := ""
	for word in words:
		var attempt := word if current == "" else current + " " + word
		_text.text = attempt
		if current != "" and _text.get_line_count() > MAX_LINES:
			out.append(current)
			current = word
		else:
			current = attempt
	out.append(current)
	return out

func abort() -> void:
	if _active:
		_typing = false
		_step.emit(-2)
		_close()


func _close() -> void:
	if not _active:
		return
	_active = false
	_choices.disarm()
	_choice_panel.hide()
	_root.hide()
	await get_tree().create_timer(0.15).timeout
	if not _active:
		GameState.unlock(&"dialogue")


func _show_line(text: String) -> void:
	_text.text = text
	_text.visible_characters = 0
	_voiced_chars = 0
	_typing = true
	_more.hide()


func _set_voice(speaker: String) -> void:
	if speaker in SILENT_SPEAKERS:
		_voice_set = ""
		return
	_voice_set = "deep" if speaker in DEEP_VOICES else "light"
	_voice_pitch = 0.9 + float(absi(speaker.hash()) % 30) / 100.0


func _babble(upto: int) -> void:
	var plain := _text.get_parsed_text()
	while _voiced_chars < upto and _voiced_chars < plain.length():
		var ch := plain[_voiced_chars].to_lower()
		_voiced_chars += 1
		if _voice_set == "" or _voiced_chars % 2 == 0 or not (ch >= "a" and ch <= "z"):
			continue
		var v := ch if VOWELS.contains(ch) else VOWELS[ch.unicode_at(0) % 5]
		_voice.stream = load(VOICE_DIR + "%s_%s.ogg" % [_voice_set, v])
		_voice.pitch_scale = _voice_pitch + randf_range(-0.05, 0.05)
		_voice.play()
		voice_count += 1


func _process(delta: float) -> void:
	if not _active:
		return
	if _typing:
		var total := _text.get_total_character_count()
		_text.visible_characters = mini(_text.visible_characters + maxi(1, int(CHARS_PER_SECOND * delta + 0.5)), total)
		_babble(_text.visible_characters)
		if _text.visible_characters >= total:
			_typing = false
	elif not _choice_panel.visible:
		_blink += delta
		_more.visible = fmod(_blink, 0.8) < 0.5


func _unhandled_input(event: InputEvent) -> void:
	if not _active or _choice_panel.visible:
		return
	if not (event.is_action_pressed("ui_accept") or event.is_action_pressed("interact")) or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if Time.get_ticks_msec() - _opened_ms < INPUT_GRACE_MS:
		return
	if _typing:
		_text.visible_characters = -1
		_typing = false
	else:
		_step.emit(0)
