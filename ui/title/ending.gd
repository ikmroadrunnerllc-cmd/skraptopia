extends Control

signal _next

const TITLE := "res://ui/title/title_screen.tscn"
const MUSIC := "res://assets/audio/game/music/credits.ogg"
const PAGES: Array[String] = [
	"With the SkrapBook in hand and a royal pass in their pocket, Demari set out from the Toy Box Kingdom.",
	"Casimir marched beside them, humming a battalion song, a little off key.",
	"Somewhere far to the south, Yalboa the Arts n' Krafts Witch was waiting.",
	"End of Level 1. Thank you for playing!",
]

var page: int = -1
var _story: Label
var _hint: Label
var _waiting: bool = false


func _ready() -> void:
	theme = load("res://ui/themes/jrpg_theme.tres")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_story = Label.new()
	_story.set_anchors_preset(Control.PRESET_FULL_RECT)
	_story.offset_left = 80
	_story.offset_right = -80
	_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_story.add_theme_font_size_override("font_size", 16)
	_story.modulate.a = 0.0
	add_child(_story)
	_hint = Label.new()
	_hint.text = "Press confirm"
	_hint.position = Vector2(520, 330)
	_hint.add_theme_font_size_override("font_size", 8)
	_hint.modulate = Color(1, 1, 1, 0)
	add_child(_hint)
	var music := AudioStreamPlayer.new()
	music.stream = load(MUSIC)
	music.volume_db = -6.0
	add_child(music)
	music.play()
	GameState.lock(&"ending")
	_play.call_deferred()


func _play() -> void:
	while SceneManager.busy:
		await get_tree().process_frame
	for i in PAGES.size():
		page = i
		_story.text = PAGES[i]
		await _fade(_story, 1.0)
		_hint.modulate.a = 0.6
		_waiting = true
		await _next
		_hint.modulate.a = 0.0
		await _fade(_story, 0.0)
	page = PAGES.size()
	GameState.unlock(&"ending")
	SceneManager.change_to(TITLE)


func _fade(node: CanvasItem, alpha: float) -> void:
	var t := create_tween()
	t.tween_property(node, "modulate:a", alpha, 0.5)
	await t.finished


func _unhandled_input(event: InputEvent) -> void:
	if not _waiting or event.is_echo():
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_waiting = false
		_next.emit()
