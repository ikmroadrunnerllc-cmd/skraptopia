extends Control

signal _next

const TITLE := "res://ui/title/title_screen.tscn"
const MUSIC := "res://assets/audio/game/music/credits.ogg"
const PAGES: Array[String] = [
	"With the SkrapBook in hand and a royal pass in their pocket, Demari set out from the Toy Box Kingdom.",
	"Casimir marched beside them, humming a battalion song, a little off key.",
	"Somewhere far to the south, Yalboa the Arts n' Krafts Witch was waiting.",
	"End of Level 1.",
]
const CREDITS: Array[String] = [
	"SKRAPTOPIA",
	"Level 1: The Toy Box Kingdom",
	"",
	"Made by the SkrapTopia team",
	"",
	"Jason Appling",
	"Scenario Writer, Character Writer, Programmer",
	"Level 1 Story, Controls Page Art",
	"",
	"Steven Tran",
	"Character Artist, Environmental Artist",
	"Demari, Princess Asmara and Casimir portraits and sprite sheets",
	"",
	"Mario Gutierrez Espinal",
	"Co-Scenario Writer",
	"",
	"Paris Slayton-Hatch",
	"Co-Scenario Writer, Character Writer",
	"",
	"BATTLE MUSIC",
	"\"Oh Dear (Demo)\" by Nasenbluten",
	"\"why don't u like me? (Instrumental)\" by Toxic Lipstick",
	"Used for a class project, not for sale",
	"",
	"AI-MADE ART",
	"Made with PixelLab (pixellab.ai), AI pixel art:",
	"boss-area entrances, kiln, cove, oil pit",
	"and parade props, the lair cave and clay door",
	"Full list: AI_ASSETS.txt",
	"",
	"ART",
	"Ninja Adventure by Pixel-boy & AAA (CC0)",
	"Mana Seed by Seliel the Shaper",
	"Swords by Hedgy (Swordtember)",
	"Icons by Kyrise (CC BY 4.0)",
	"Retro Inventory by ElvGames",
	"Brackeys Platformer Assets (CC0):",
	"sprites by analogStudios_ and RottingPixels",
	"",
	"EFFECTS",
	"Super Pixel Effects by Will Tice / unTied Games",
	"",
	"MUSIC AND SOUND",
	"Ninja Adventure by Pixel-boy & AAA (CC0)",
	"RPG Essentials SFX by Leohpaz",
	"Pixel Combat SFX by Helton Yan",
	"Monsters SFX Vol.1 by Ririsaurus",
	"Animalese Voices by Pinguis",
	"",
	"FONTS",
	"Pixel Operator by Jayvee Enaguas (CC0)",
	"Boss fonts (SIL Open Font License):",
	"Creepster by Font Diner",
	"Ewert by Johan Kallas",
	"New Rocker by Pablo Impallari",
	"WDXL Lubrifont by the WDXL Lubrifont Project Authors",
	"",
	"Made with the Godot Engine",
	"",
	"",
	"Thank you for playing!",
]
const ROLL_SECONDS := 60.0

var page: int = -1
var _story: Label
var _hint: Label
var _waiting: bool = false
var _roll: Label
var _rolling: Tween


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
	await _roll_credits()
	GameState.unlock(&"ending")
	SceneManager.change_to(TITLE)


func _roll_credits() -> void:
	_roll = Label.new()
	_roll.text = "
".join(CREDITS)
	_roll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_roll.add_theme_font_size_override("font_size", 8)
	_roll.size = Vector2(640, 0)
	_roll.position = Vector2(0, 360)
	add_child(_roll)
	await get_tree().process_frame
	_hint.text = "Press confirm to skip"
	_hint.modulate.a = 0.6
	_waiting = true
	_rolling = create_tween()
	_rolling.tween_property(_roll, "position:y", 180.0 - _roll.size.y + 12.0, ROLL_SECONDS)
	_rolling.finished.connect(func() -> void: _next.emit())
	await _next
	_waiting = false
	if _rolling.is_running():
		_rolling.kill()
	_hint.modulate.a = 0.0
	await get_tree().create_timer(1.5).timeout
	await _fade(_roll, 0.0)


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
