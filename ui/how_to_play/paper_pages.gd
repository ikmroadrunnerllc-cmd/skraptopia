class_name PaperPages
extends CanvasLayer
## Hand-drawn pages shown over the game world. Left/Right flip, confirm or Back closes.

signal closed

const HINT_COLOR := Color(1, 1, 1, 0.85)

var pages: Array[Texture2D] = []
var index: int = 0
var _paper: TextureRect
var _hint: Label


## Show the pages over the current scene and wait until the player closes them.
static func Open(list: Array[Texture2D]) -> void:
	if list.is_empty():
		return
	var tree := Engine.get_main_loop() as SceneTree
	var overlay := PaperPages.new()
	overlay.pages = list
	tree.root.add_child(overlay)
	await overlay.closed


func _ready() -> void:
	layer = 30
	GameState.lock(&"paper_pages")
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	_paper = TextureRect.new()
	_paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	_paper.offset_top = 6
	_paper.offset_bottom = -22
	_paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_paper.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_paper.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_paper)
	_hint = Label.new()
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -18
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 8)
	_hint.add_theme_color_override("font_color", HINT_COLOR)
	_hint.add_theme_color_override("font_outline_color", Color.BLACK)
	_hint.add_theme_constant_override("outline_size", 4)
	add_child(_hint)
	ShowPage(0)


func ShowPage(i: int) -> void:
	index = clampi(i, 0, pages.size() - 1)
	_paper.texture = pages[index]
	var arrows := "< Left    Page %d / %d    Right >" % [index + 1, pages.size()]
	_hint.text = arrows + "        Confirm: close"


func Close() -> void:
	GameState.unlock(&"paper_pages")
	closed.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("ui_left"):
		ShowPage(index - 1)
	elif event.is_action_pressed("ui_right"):
		ShowPage(index + 1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
		Close()
	else:
		return
	get_viewport().set_input_as_handled()
