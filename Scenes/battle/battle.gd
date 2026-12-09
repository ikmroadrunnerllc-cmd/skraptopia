extends Control

signal target_picked(index: int)

enum State { BATTLE_START, PLAYER_TURN, ACTION_RESOLUTION, ENEMY_TURN, VICTORY, DEFEAT, TARGETING }
enum Command { ATTACK, SKILLS, ITEMS, DEFEND, RUN }

const COMMANDS: Array[String] = ["Attack", "Skills", "Items", "Defend", "Run"]
const STEP_TIME := 0.9
## Battle lines stay up long enough to read: a base time plus a bit per letter (confirm skips ahead).
const READ_BASE := 1.0
const READ_PER_CHAR := 0.025
const READ_MAX := 3.0
const SKIP_AFTER := 0.3
const DAMAGE_COLOR := Color(1.0, 0.35, 0.3)
const HEAL_COLOR := Color(0.45, 1.0, 0.5)
const DOODLE_HELP := "Demari casts skills by drawing them on a notebook page.
Copy a shape from the top of the page: hold the left mouse button and draw (controller: move with the left stick, hold confirm).
You have 5 seconds of ink. Neat, quick drawings hit harder.
Right-click or Esc to cast. New shapes come as Demari levels up."
const LINK_HELP := "Draw again before the ink runs out to link up to 3 drawings in one turn.
Each link hits harder: the 2nd +15%, the 3rd +30%.
Some pairs make a combo, like Ink Splash then Scribble Strike.
Each link costs MP, and a messy drawing ends the chain."
## Help pages need a wider window than the victory/defeat boxes.
const HELP_WIDTH := 600
## Short reminder of what each status does, shown after the line that inflicts it.
const STATUS_INFO := {
	&"poison": "loses HP every turn", &"burn": "loses HP every turn",
	&"sleep": "skips turns until it wakes", &"def_down": "takes more damage",
	&"slow": "only one move per turn", &"weak": "hits softer",
	&"stun": "loses the next turn", &"atk_up": "hits 50% harder", &"def_up": "takes less damage",
}
const FALLBACK_ENEMY: EnemyData = preload("res://data/enemies/slime.tres")
const PALETTE: Shader = preload("res://resources/shaders/palette_shift.gdshader")
const FX_PATH := "res://assets/effects/battle/%s.tres"
const BACKDROP_PATH := "res://assets/backgrounds/battle_%s.png"
## Backdrop colour per area, matched against the map's file path.
const AREA_TINT := {
	"clay_bank": Color(0.8, 0.95, 1.0),
	"oil_pit": Color(0.8, 0.85, 0.9),
	"sunken_cove": Color(0.7, 0.9, 1.0),
	"kiln": Color(1.0, 0.75, 0.55),
	"switch_yard": Color(0.85, 0.8, 0.9),
	"parade": Color(0.8, 0.75, 0.9),
	"block_town": Color(1.0, 0.95, 0.85),
	"junk_lair": Color(0.6, 0.5, 0.75),
}
const BATTLE_MUSIC := "res://assets/audio/game/music/battle_oh_dear.mp3"
## Normal battles skip the song's slow intro: they start, and loop back, at this point (seconds).
const BATTLE_MUSIC_START := 11.0
const BOSS_MUSIC := {
	&"zephyrion": "res://assets/audio/game/music/boss_why_dont_u_like_me.mp3",
	&"iron_jaws": "res://assets/audio/game/music/boss_why_dont_u_like_me.mp3",
	&"kilnoxx": "res://assets/audio/game/music/boss_why_dont_u_like_me.mp3",
	&"captain_crackjack": "res://assets/audio/game/music/boss_why_dont_u_like_me.mp3",
}
## Every boss shares one theme; each starts it at its own point (seconds) and speed,
## so every fight sounds different.
const BOSS_MUSIC_TWIST := {
	&"iron_jaws": [0.0, 1.0],
	&"kilnoxx": [60.0, 0.9],
	&"captain_crackjack": [120.0, 1.1],
	&"zephyrion": [30.0, 1.05],
}
const BOSS_FONTS := "res://assets/ui/fonts/bosses/%s.ttf"
## Enraged look (glow colour, shining eyes) and the thing each boss throws.
## "aim" is the direction the projectile art points, "arc" lobs it instead of a straight line.
const RAGE_LOOK := {
	&"zephyrion": {"color": Color(0.67, 0.27, 0.9), "shot": "clay_glob", "aim": 0.0, "arc": true},
}
const RAGE_SHADER: Shader = preload("res://resources/shaders/rage_glow.gdshader")
const EYE_GLOW: Texture2D = preload("res://assets/effects/rage/eye_glow.png")
## Eye spots for every boss frame, in frame pixels: {boss: {"r": eye size, anim: [[[x, y], ...], ...]}}.
const EYES_PATH := "res://data/boss_eyes.json"
const SHOT_PATH := "res://assets/effects/rage/%s.png"
const SHOT_TIME := 0.35
const SHOT_SIZE := 30.0
const SHOT_ARC := 70.0
const BOSS_RAGE := {
	&"zephyrion": {
		"line": "CLAY DOESN'T BREAK. IT RESHAPES!", "font": "Creepster-Regular", "color": Color(0.67, 0.27, 0.9),
		"special": "Landslide", "both": true,
		"quips": [[&"demari", "He's... getting bigger?!"], [&"casimir", "Hold on to something that isn't dirt!"]],
	},
}
## Difficulty: each enemy's base level (its area), and how it grows when the party is stronger.
const BASE_LEVEL := {
	&"slime": 1, &"clay_sludge": 1, &"pipe_spider": 2, &"paper_dactyl": 3, &"magma_sludge": 3,
	&"mecha_orc_knight": 4, &"mecha_orc_lancer": 4, &"iron_jaws": 4, &"frost_spider": 5, &"ink_dactyl": 5,
	&"kilnoxx": 5, &"captain_crackjack": 6, &"gold_orc_knight": 7, &"zephyrion": 7,
}
const LEVEL_GROWTH := 0.10
const BOSS_LEVEL_LEAD := 2
const MAX_LEVEL_LEAD := 2
## Gear ATK + DEF per hero that counts as "strong gear" (enemies get +1 level).
const STRONG_GEAR := 6
## Bosses: no hit does more than this share of max HP, and none skips the half-HP rage.
const BOSS_HIT_CAP := 0.25
const BOSS_BONUS_CHANCE := 0.4
const RAGE_THIRD_MOVE := 0.25
const FOE_SHIELD := 0.6
const HEAL_SHARE := 0.15
const HERO_DEF_DOWN := 1.25
const HERO_WEAK := 0.75
const HERO_STATUS_TEXT := {
	&"burn": "%s is burning!", &"def_down": "%s's Defense drops!",
	&"weak": "%s is weighed down by mud!", &"stun": "%s snaps to attention and freezes!",
}
const RAGE_ATTACK := 1.3
const BONUS_MOVE_CHANCE := 0.35
const SPEED_JITTER := 3
const RAGE_SPECIAL_EVERY := 4
const HERO_ARROW_COLOR := Color(1, 0.84, 0.2)
const TARGET_ARROW_COLOR := Color(1, 0.25, 0.25)
const TARGET_MARK_TIME := 0.35
const FOE_STEP := 12.0
const QUIP_TIME := 1.6
const RUN_CHANCE := 0.7
const ENEMY_MAX := Vector2(220, 150)
const GROUP_MAX := Vector2(100, 100)
const SLOTS := [
	[Vector2(470, 272)],
	[Vector2(420, 264), Vector2(550, 282)],
	[Vector2(385, 258), Vector2(475, 284), Vector2(565, 262)],
]
const FRONT_MAX := Vector2(150, 130)
const FRONT_GROUP_MAX := Vector2(105, 110)
const FRONT_SLOTS := [
	[Vector2(320, 220)],
	[Vector2(250, 215), Vector2(390, 215)],
	[Vector2(200, 215), Vector2(320, 215), Vector2(440, 215)],
]
const SIDE_PARTY := {&"demari": Vector2(175, 272), &"casimir": Vector2(105, 276), &"asmara": Vector2(58, 244)}
const FRONT_PARTY := {&"demari": [Vector2(128, 272), 2.0], &"casimir": [Vector2(512, 278), 2.0], &"asmara": [Vector2(320, 276), 2.0]}
const ASMARA_FRAMES: SpriteFrames = preload("res://assets/characters/party/asmara/asmara_frames.tres")
const COMMAND_ICONS: Array[Texture2D] = [
	preload("res://assets/ui/kyrise/sword_01a.png"),
	preload("res://assets/ui/kyrise/spellbook_01a.png"),
	preload("res://assets/ui/kyrise/potion_01a.png"),
	preload("res://assets/ui/kyrise/shield_01a.png"),
	preload("res://assets/ui/kyrise/boots_01a.png"),
]
const SLOT_TEX: Texture2D = preload("res://assets/ui/retro_inventory/Inventory_Slot_1.png")
const HEART_FRAME: Texture2D = preload("res://assets/ui/retro_inventory/Health_01.png")
const HP_FILL: Texture2D = preload("res://assets/ui/retro_inventory/Health_01_Bar01.png")
const MP_FILL: Texture2D = preload("res://assets/ui/retro_inventory/Health_01_Bar03.png")
const HINT_KEYS := ["res://assets/ui/ninja_adventure/Input/Keyboard/KeyE.png", "res://assets/ui/ninja_adventure/Input/Keyboard/KeyEscape.png"]
const HINT_PADS := ["res://assets/ui/ninja_adventure/Input/Gamepad/ButtonA/Idle.png", "res://assets/ui/ninja_adventure/Input/Gamepad/ButtonB/Idle.png"]
const STATUS_ICONS := {
	&"poison": "res://assets/ui/ninja_adventure/Skill Icon/Spell/OrbPlant.png",
	&"sleep": "res://assets/ui/ninja_adventure/Skill Icon/Meteo/Moon.png",
	&"def_down": "res://assets/ui/ninja_adventure/Skill Icon/Spell/Downgrade.png",
	&"def_up": "res://assets/ui/ninja_adventure/Skill Icon/Spell/DefenseUpgrade.png",
	&"atk_up": "res://assets/ui/ninja_adventure/Skill Icon/Spell/AttackUpgrade.png",
	&"burn": "res://assets/ui/ninja_adventure/Skill Icon/Spell/OrbFire.png",
	&"slow": "res://assets/ui/ninja_adventure/Skill Icon/Spell/BookIce.png",
	&"weak": "res://assets/ui/ninja_adventure/Skill Icon/Spell/BookIce.png",
	&"stun": "res://assets/ui/ninja_adventure/Skill Icon/Meteo/Moon.png",
}
const STATUS_SFX := {&"poison": "poison", &"sleep": "sleep", &"def_down": "debuff", &"def_up": "def_buff", &"atk_up": "march_order", &"burn": "debuff", &"slow": "debuff"}
const WEAPON_STATUS := {&"burn": [3, "%s is burning!"], &"slow": [2, "%s slows down!"], &"poison": [3, "%s is poisoned!"]}
const CASIMIR_EFFECT_BONUS := 1.5
const BOTTLE_CAP_BLOCK := 0.15
const BOUNTY_BONUS := 1.25
const SFX_PATH := "res://assets/audio/game/sfx/%s.wav"
const DEF_DOWN := 1.3
const DEF_UP := 0.7
const GOLD := Color(1, 0.84, 0.35)
const FX_SIZE := 72.0
const STEP_FORWARD := 28.0
const FIZZLE := 0.7
const FAST_TIME := 1.2
const FAST_BONUS := 1.1
## A doodle chain: up to 3 drawings in one turn; later links hit harder.
const CHAIN_MAX := 3
const LINK_BONUS: Array[float] = [1.0, 1.15, 1.3]
## Two drawings in a row that make a named combo ("first>second").
const COMBOS := {
	"ink_splash>scribble_strike": "Ink Storm",
	"scribble_strike>eraser_blast": "Clean Slate",
	"lullaby_doodle>eraser_blast": "Rude Awakening",
	"patch_up>group_patch": "Bandage Party",
}
const COMBO_BOOST := 1.25
const COMBO_COLOR := Color(0.35, 0.55, 1.0)
const PANEL_SCENE := preload("res://battle/battler_panel.tscn")
const COMMAND_WINDOW := preload("res://battle/command_window.tscn")
const TURN_STRIP: Texture2D = preload("res://assets/ui/ninja_adventure/Theme/Theme Wood/nine_path_bg.png")
const HUD_FONT: FontFile = preload("res://assets/ui/brackeys/fonts/PixelOperator8.ttf")
const OLD_HUD := ["HudBar", "HudShade", "PartyRows", "Commands", "CommandName", "Hints", "EnemyInfo"]
const TURN_SLOTS := 12

@onready var _backdrop: TextureRect = %Backdrop
@onready var _enemy_info: Control = %EnemyInfo
@onready var _party_rows: Control = %PartyRows
@onready var _commands: ChoiceList = %Commands
@onready var _command_name: Label = %CommandName
@onready var _skill_panel: PanelContainer = %SkillPanel
@onready var _skill_list: ChoiceList = %SkillList
@onready var _hints: HBoxContainer = %Hints
@onready var _message: Label = %Message
@onready var _result: PanelContainer = %ResultWindow
@onready var _result_title: Label = %ResultTitle
@onready var _result_text: Label = %ResultText
@onready var _result_choices: ChoiceList = %ResultChoices

var state: State = State.BATTLE_START
var foes: Array[Dictionary] = []
var actor: StringName = &""
var shield_up: bool = false
var buff_turns: int = 0
var guard_turns: int = 0
var charging: bool = false
var charge_target: int = 0
var guarding: Dictionary = {}
var music: AudioStreamPlayer
var _target: int = 0
var _arrow: Polygon2D
var _hero_arrow: Polygon2D
var _head_room: Dictionary = {}
var _bonus: Dictionary = {}
var _moves_left: Dictionary = {}
var _extra_turn: bool = false
var _queue: Array = []
var _opening: bool = true
var _index: int = 0
var _menu: String = "main"
var _menu_skills: Array[SkillData] = []
var _sprites: Dictionary = {}
var _rows: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _front: bool = false
var _pad: bool = false
var _feather_used: bool = false
var _pages: Array = []
var _items: Array[StringName] = []
var _item_pick: StringName = &""
var _party_icons: Dictionary = {}
var _page: DoodlePage
## The named combo the current link belongs to, read by _use_skill.
var _combo: String = ""
var _cmd: BattleCommandWindow
var _cmd_disabled: Array[int] = []
var _turn_bar: TurnOrderBar
var _turn_seq: Array[String] = []
var _turn_who: Dictionary = {}   # "p:<id>" / "f:<index>" -> battler dict for the turn strip
var _cards: Dictionary = {}      # same keys -> BattlerPanel
var _card_state: Dictionary = {} # last value sent to each card, so tweens only restart on change
var _foe_turn: int = -1
var _member_input: bool = false
var _eyes: Dictionary = {}
## Hero statuses from boss moves: {hero id: {status: turns left}}.
var _hero_status: Dictionary = {}
## HP each fighter showed at the last refresh ("p:<id>" / "f:<index>"), so changes pop up as numbers.
var _last_hp: Dictionary = {}


func _ready() -> void:
	GameState.lock(&"battle")
	_result.hide()
	_commands.chosen.connect(_on_command)
	_skill_list.chosen.connect(_on_command)
	_result_choices.chosen.connect(_on_result_choice)
	var asmara: AnimatedSprite2D = %Demari.duplicate()
	asmara.name = "Asmara"
	asmara.unique_name_in_owner = false
	asmara.sprite_frames = ASMARA_FRAMES
	%Stage.add_child(asmara)
	_sprites = {&"demari": %Demari, &"casimir": %Casimir, &"asmara": asmara}
	_setup_view()
	_play_music()
	_refresh()
	_start()


func _setup_view() -> void:
	var bd := BACKDROP_PATH % GameState.pending_battle.get("backdrop", "woods")
	if ResourceLoader.exists(bd):
		_backdrop.texture = load(bd)
	var mapPath: String = GameState.pending_battle.get("return_scene", "")
	for key: String in AREA_TINT:
		if key in mapPath:
			_backdrop.modulate = AREA_TINT[key]
			break
	var list: Array = GameState.pending_battle.get("enemies", [FALLBACK_ENEMY])
	_front = not list.any(func(e: EnemyData) -> bool: return BOSS_RAGE.has(e.id) and e.id != &"zephyrion")
	for id: StringName in _sprites:
		var spr: AnimatedSprite2D = _sprites[id]
		spr.visible = id in GameState.party and GameState.show_party_in_battle
		if _front:
			spr.position = FRONT_PARTY[id][0]
			spr.scale = Vector2.ONE * FRONT_PARTY[id][1]
			spr.animation = &"Walking_Up"
		else:
			spr.position = SIDE_PARTY[id]
		spr.frame = 0
	for i in GameState.party.size():
		var id := GameState.party[i]
		_rows[id] = _make_row(id, 292 + i * 28)
	_set_hints(false)
	for id: StringName in _sprites:
		var spr: AnimatedSprite2D = _sprites[id]
		var h := spr.sprite_frames.get_frame_texture(spr.animation, 0).get_height() * spr.scale.y
		_party_icons[id] = _icon_box(spr.position + Vector2(-60, -h - 14))
	var counts := {}
	for e: EnemyData in list:
		counts[e.display_name] = counts.get(e.display_name, 0) + 1
	var seen := {}
	for i in list.size():
		var e: EnemyData = _scaled(list[i])
		var label := e.display_name
		if counts[label] > 1:
			seen[label] = seen.get(label, 0) + 1
			label += " " + "ABC"[seen[label] - 1]
		if _front:
			_add_foe(e, label, FRONT_SLOTS[list.size() - 1][i], (ENEMY_MAX if BOSS_MUSIC.has(e.id) else FRONT_MAX) if list.size() == 1 else FRONT_GROUP_MAX)
		else:
			_add_foe(e, label, SLOTS[list.size() - 1][i], ENEMY_MAX if list.size() == 1 else GROUP_MAX)
	if GameState.pending_battle.get("rush", false):
		for i in foes.size():
			_rage_look(i)
	# Draw the party in front of the enemies; effects added later still go on top.
	for id: StringName in _sprites:
		%Stage.move_child(_sprites[id], -1)
	_arrow = _make_arrow(Color(1, 0.9, 0.3))
	_hero_arrow = _make_arrow(HERO_ARROW_COLOR)
	var bob := _hero_arrow.create_tween().set_loops()
	bob.tween_property(_hero_arrow, "offset:y", -3.0, 0.3)
	bob.tween_property(_hero_arrow, "offset:y", 0.0, 0.3)
	_build_hud()


func _make_arrow(color: Color) -> Polygon2D:
	var arrow := Polygon2D.new()
	arrow.polygon = PackedVector2Array([Vector2(-7, -10), Vector2(7, -10), Vector2(0, 0)])
	arrow.color = color
	arrow.hide()
	%Stage.add_child(arrow)
	return arrow


func _above(id: StringName) -> Vector2:
	var spr: AnimatedSprite2D = _sprites[id]
	if not spr.visible:
		return Vector2.INF
	var tex := spr.sprite_frames.get_frame_texture(spr.animation, 0)
	if not _head_room.has(id):
		_head_room[id] = tex.get_image().get_used_rect().position.y
	var top: float = (int(_head_room[id]) - tex.get_height()) * spr.scale.y
	return spr.position + Vector2(0, top - 4)


## New HUD (res://battle/): party + enemy cards, command menu, turn-order strip.
## The old HUD nodes stay in battle.tscn but are hidden.
func _build_hud() -> void:
	for n: String in OLD_HUD:
		get_node("Hud/" + n).hide()
	var layer := Control.new()
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Hud.add_child(layer)
	for i in GameState.party.size():
		var id: StringName = GameState.party[i]
		var m := GameState.member(id)
		var key := "p:%s" % id
		_cards[key] = _card(layer, {"name": m.display_name, "hp": GameState.get_hp(id), "hpMax": m.max_hp,
			"mp": GameState.get_mp(id), "mpMax": m.max_mp, "ap": 0, "apMax": 100}, true, Vector2(532, 30 + 62 * i))
		_turn_who[key] = {"portrait": _portrait(id), "isMember": true}
	for i in foes.size():
		var f: Dictionary = foes[i]
		var key := "f:%d" % i
		_cards[key] = _card(layer, {"name": f.label, "hp": f.hp, "hpMax": f.data.max_hp}, false, Vector2(12, 30 + 46 * i))
		var portrait: Texture2D = f.data.portrait if f.data.portrait else f.sprite.sprite_frames.get_frame_texture(&"idle", 0)
		_turn_who[key] = {"portrait": portrait, "isMember": false, "material": f.sprite.material}
	_turn_bar = TurnOrderBar.new()
	_turn_bar.position = Vector2(150, 338)  # leaves the bottom-left corner for the command menu
	var strip := NinePatchRect.new()
	strip.name = "Strip"
	strip.texture = TURN_STRIP
	strip.patch_margin_left = 4
	strip.patch_margin_top = 4
	strip.patch_margin_right = 4
	strip.patch_margin_bottom = 4
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var next := Label.new()
	next.name = "NextLabel"
	next.text = "NEXT"
	next.add_theme_font_override("font", HUD_FONT)
	next.add_theme_font_size_override("font_size", 8)
	var items := Control.new()
	items.name = "Items"
	items.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for n: Control in [strip, next, items]:
		_turn_bar.add_child(n)
	layer.add_child(_turn_bar)
	_turn_bar.Open()
	_cmd = COMMAND_WINDOW.instantiate()
	_cmd.position = Vector2(26, 282)
	layer.add_child(_cmd)
	_cmd.commandChosen.connect(func(i: int) -> void:
		_cmd.Close()
		_on_command(i))
	# Skill / item lists open in the command menu's corner (the menu closes), growing upward, drawn on top.
	_skill_panel.offset_left = 10
	_skill_panel.offset_right = 190
	_skill_panel.offset_top = 356
	_skill_panel.offset_bottom = 356
	$Hud.move_child(_skill_panel, -1)


func _card(layer: Control, data: Dictionary, member: bool, at: Vector2) -> BattlerPanel:
	var c: BattlerPanel = PANEL_SCENE.instantiate()
	layer.add_child(c)
	c.position = at
	if member:
		c.apGauge.caption = "THR"
		c.apGauge.ApplyLayout()
		c.apGauge.currentText.hide()
	c.Setup(data, member)
	c.SetBackdrop(true)
	return c


func _update_hud() -> void:
	if _turn_bar == null:
		return
	var choosing := state in [State.PLAYER_TURN, State.TARGETING]
	for id: StringName in GameState.party:
		var key := "p:%s" % id
		var c: BattlerPanel = _cards[key]
		var m := GameState.member(id)
		var hp := GameState.get_hp(id)
		_gauge(c.hpGauge, hp, m.max_hp)
		_gauge(c.mpGauge, GameState.get_mp(id), m.max_mp)
		_gauge(c.apGauge, roundi(_threat_share(id) * 100.0), 100)
		c.nameText.color = BattleStyle.HpColor(hp, m.max_hp, BattleStyle.COLOR_BASE)
		var marks := []
		if hp > 0 and buff_turns > 0:
			marks.append([&"atk_up", buff_turns])
		if hp > 0 and guard_turns > 0:
			marks.append([&"def_up", guard_turns])
		_card_statuses(key, c, marks, 1)
		_card_flag(key + ":input", choosing and id == actor, c.SetInputActive)
	for i in foes.size():
		var key := "f:%d" % i
		var f: Dictionary = foes[i]
		var c: BattlerPanel = _cards[key]
		_gauge(c.hpGauge, f.hp, f.data.max_hp)
		c.nameText.color = BattleStyle.HpColor(f.hp, f.data.max_hp, BattleStyle.COLOR_BASE)
		c.modulate.a = 1.0 if f.hp > 0 else 0.4
		var marks := []
		if f.hp > 0:
			for k: StringName in f.status:
				marks.append([k, f.status[k]])
		_card_statuses(key, c, marks, 2)
		_card_flag(key + ":target", state == State.TARGETING and i == _target, c.SetSelected)
	_sync_turns()


func _gauge(g: BattleGauge, value: int, maximum: int) -> void:
	if g.maxValue != maxi(maximum, 1):
		g.SetValues(value, maximum)
	elif g.currentValue != value:
		g.AnimateTo(value)


func _card_flag(key: String, on: bool, apply: Callable) -> void:
	if _card_state.get(key, false) != on:
		_card_state[key] = on
		apply.call(on)


## marks: [[status key, turns left], ...]; category 1 = buff, 2 = debuff.
func _card_statuses(key: String, c: BattlerPanel, marks: Array, category: int) -> void:
	if _card_state.get(key + ":status") == marks:
		return
	_card_state[key + ":status"] = marks.duplicate(true)
	var list := []
	for mark: Array in marks:
		if STATUS_ICONS.has(mark[0]):
			list.append({"icon": load(STATUS_ICONS[mark[0]]), "category": category, "count": int(mark[1])})
	c.SetStatuses(list)


## Who acts next, as turn-strip keys: the rest of this round, then whole rounds in plain speed order.
## "*" marks Casimir's charged attack; "!" marks an enemy whose next move is its rage special.
func _turn_keys() -> Array[String]:
	var seq: Array[String] = []
	var party := _alive()
	var living := _living()
	if state in [State.VICTORY, State.DEFEAT] or party.is_empty() or living.is_empty():
		return seq
	for k in range(_index, _queue.size()):
		var who: Variant = _queue[k]
		if who is int:
			if foes[who].hp > 0:
				var moves: int = _moves_left.get(who, 1) if state == State.ENEMY_TURN and k == _index else _move_count(who)
				for _n in moves:
					seq.append("f:%d" % who)
		elif GameState.get_hp(who) > 0:
			seq.append("p:%s" % who)
	var preview := _round_order(false)
	while seq.size() < TURN_SLOTS:
		for who: Variant in preview:
			if who is int:
				for _n in (2 if foes[who].raging else 1):
					seq.append("f:%d" % who)
			else:
				seq.append("p:%s" % who)
	seq.resize(TURN_SLOTS)
	var marked := {}
	for n in seq.size():
		var key := seq[n]
		if marked.has(key):
			continue
		marked[key] = true
		if key == "p:casimir" and charging:
			seq[n] = key + "*"
		elif key.begins_with("f:") and _rage_next(int(key.substr(2))):
			seq[n] = key + "!"
	return seq


func _rage_next(i: int) -> bool:
	var f: Dictionary = foes[i]
	if not BOSS_RAGE.has(f.data.id):
		return false
	if f.get("winding", false):
		return true
	return f.rage_turns % RAGE_SPECIAL_EVERY == 0 if f.raging else f.hp * 2 <= f.data.max_hp


func _move_count(i: int) -> int:
	var f: Dictionary = foes[i]
	var will_rage: bool = BOSS_RAGE.has(f.data.id) and f.hp * 2 <= f.data.max_hp
	if f.status.has(&"slow"):
		return 1
	return 1 + maxi(int(_bonus.get(i, 0)), 1 if f.raging or will_rage else 0)


func _roll_bonus() -> void:
	_bonus = {}
	var slowest := 1 << 30
	for id in _alive():
		slowest = mini(slowest, GameState.member(id).speed)
	for i in _living():
		var f: Dictionary = foes[i]
		if BOSS_RAGE.has(f.data.id):
			if f.raging:
				if _rng.randf() < RAGE_THIRD_MOVE:
					_bonus[i] = 2
			elif _rng.randf() < BOSS_BONUS_CHANCE:
				_bonus[i] = 1
		elif f.data.speed > slowest and _rng.randf() < BONUS_MOVE_CHANCE:
			_bonus[i] = 1


func _turn_entry(key: String) -> Dictionary:
	var entry := {"battler": _turn_who[key.trim_suffix("*").trim_suffix("!")]}
	if key.ends_with("*"):
		entry.charge = {"icon": COMMAND_ICONS[Command.ATTACK]}
	if key.ends_with("!"):
		entry.intent = true
	return entry


func _sync_turns() -> void:
	if _turn_bar == null:
		return
	var input := state in [State.PLAYER_TURN, State.TARGETING]
	if not input and _member_input:
		_member_input = false
		_turn_bar.SetMemberInput(false)
	var seq := _turn_keys()
	if seq != _turn_seq:
		if seq.size() == TURN_SLOTS and _turn_seq.size() == TURN_SLOTS and seq.slice(0, TURN_SLOTS - 1) == _turn_seq.slice(1):
			_turn_bar.Advance(_turn_entry(seq[-1]))
		else:
			_turn_bar.SetOrder(seq.map(_turn_entry))
		_turn_seq = seq
	_turn_bar.visible = not seq.is_empty()
	if input and not _member_input:
		_member_input = true
		_turn_bar.SetMemberInput(true)


func _disarm_commands() -> void:
	_commands.disarm()
	if _cmd and _cmd.isOpen:
		_cmd.Close()


func _cmd_items() -> Array:
	var items := []
	for j in COMMANDS.size():
		items.append({"icon": COMMAND_ICONS[j], "text": COMMANDS[j], "enabled": not j in _cmd_disabled})
	return items


func _make_row(id: StringName, y: float) -> Dictionary:
	var slot := TextureRect.new()
	slot.texture = SLOT_TEX
	slot.position = Vector2(16, y)
	_party_rows.add_child(slot)
	var portrait := TextureRect.new()
	portrait.texture = _portrait(id)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.size = Vector2(20, 20)
	portrait.position = Vector2(22, y + 6)
	_party_rows.add_child(portrait)
	var name_label := Label.new()
	name_label.text = GameState.member(id).display_name
	name_label.position = Vector2(52, y + 11)
	_party_rows.add_child(name_label)
	return {"name": name_label, "hp": _make_heart_bar(Vector2(100, y + 8), HP_FILL), "mp": _make_heart_bar(Vector2(228, y + 8), MP_FILL)}


## The hero's face for the turn strip: a square crop of the painted talk-box portrait.
func _portrait(id: StringName) -> Texture2D:
	var painted := "res://assets/characters/portraits/%s.png" % id
	if ResourceLoader.exists(painted):
		var face := AtlasTexture.new()
		face.atlas = load(painted)
		face.region = Rect2(17, 0, 150, 150)
		return face
	var tex: AtlasTexture = _sprites[id].sprite_frames.get_frame_texture(&"Walking_Down", 0)
	var r := tex.region
	var side := minf(r.size.x, 20.0)
	var out := AtlasTexture.new()
	out.atlas = tex.atlas
	out.region = Rect2(r.position.x + (r.size.x - side) / 2.0, r.position.y + (2.0 if r.size.y > r.size.x else 0.0), side, side)
	return out


func _make_heart_bar(at: Vector2, fill: Texture2D) -> Dictionary:
	var frame := TextureRect.new()
	frame.texture = HEART_FRAME
	frame.position = at
	_party_rows.add_child(frame)
	var fill_tex := AtlasTexture.new()
	fill_tex.atlas = fill
	fill_tex.region = Rect2(16, 0, 45, 16)
	var bar := TextureProgressBar.new()
	bar.texture_progress = fill_tex
	bar.position = at + Vector2(16, 0)
	_party_rows.add_child(bar)
	var value := Label.new()
	value.position = at + Vector2(68, 3)
	_party_rows.add_child(value)
	return {"bar": bar, "value": value}


func _set_heart_bar(b: Dictionary, current: int, maximum: int) -> void:
	b.bar.max_value = maxi(maximum, 1)
	b.bar.value = clampi(current, 0, maximum)
	b.value.text = "%d/%d" % [maxi(current, 0), maximum]


func _add_foe(e: EnemyData, label: String, at: Vector2, max_size: Vector2) -> void:
	var name_label := Label.new()
	name_label.text = label
	name_label.add_theme_color_override("font_color", GOLD)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var bar := ProgressBar.new()
	bar.theme_type_variation = &"EnemyHPBar"
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(60, 4)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 1)
	row.custom_minimum_size.x = 120
	row.add_child(name_label)
	row.add_child(bar)
	_enemy_info.add_child(row)
	var spr := AnimatedSprite2D.new()
	spr.position = at
	%Stage.add_child(spr)
	var foe := {"data": e, "hp": e.max_hp, "label": label, "sprite": spr, "name": name_label, "bar": bar, "raging": false, "rage_turns": 0, "rest": &"idle", "status": {}, "threat": ThreatTable.new(), "turns": 0, "stolen": false}
	foes.append(foe)
	GameState.atlas_entry(e)
	var sf := e.frames
	if sf == null:
		sf = SpriteFrames.new()
		sf.add_animation(&"idle")
		if e.sprite_sheet:
			var at_tex := AtlasTexture.new()
			at_tex.atlas = e.sprite_sheet
			at_tex.region = Rect2(Vector2.ZERO, e.sprite_sheet.get_size() / Vector2(maxi(e.hframes, 1), maxi(e.vframes, 1)))
			sf.add_frame(&"idle", at_tex)
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		else:
			sf.add_frame(&"idle", PlaceholderTexture2D.new())
	spr.sprite_frames = sf
	var first := sf.get_frame_texture(&"idle", 0)
	var k := minf(max_size.x / first.get_width(), max_size.y / first.get_height())
	spr.scale = Vector2(k, k)
	if e.hue_shift != 0.0 or e.saturation != 1.0 or e.brightness != 1.0:
		var m := ShaderMaterial.new()
		m.shader = PALETTE
		m.set_shader_parameter("hue_shift", e.hue_shift)
		m.set_shader_parameter("saturation", e.saturation)
		m.set_shader_parameter("brightness", e.brightness)
		spr.material = m
	spr.frame_changed.connect(_align_enemy.bind(spr))
	spr.animation_finished.connect(func() -> void: if foe.hp > 0: spr.play(foe.rest))
	spr.play(&"idle")
	_align_enemy(spr)
	row.position = at + Vector2(-60, -first.get_height() * k - 22)
	foe.icons = _icon_box(row.position + Vector2(0, -14))


func _icon_box(at: Vector2) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 1)
	box.position = at
	box.size = Vector2(120, 12)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_enemy_info.add_child(box)
	return box


func _set_icons(box: HBoxContainer, keys: Array) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	for k: StringName in keys:
		var r := TextureRect.new()
		r.texture = load(STATUS_ICONS[k])
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.custom_minimum_size = Vector2(12, 12)
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		box.add_child(r)


func _party_status_keys() -> Array:
	var keys := []
	if buff_turns > 0:
		keys.append(&"atk_up")
	if guard_turns > 0:
		keys.append(&"def_up")
	return keys


func _sfx(id: String) -> void:
	var path := SFX_PATH % id
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _align_enemy(spr: AnimatedSprite2D) -> void:
	var tex := spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
	if tex:
		spr.offset = Vector2(0, -tex.get_height() / 2.0)


func _enemy_anim(i: int, anim: StringName) -> void:
	var spr: AnimatedSprite2D = foes[i].sprite
	if spr.sprite_frames.has_animation(anim):
		spr.play(anim)


func _play_music() -> void:
	var path := BATTLE_MUSIC
	var twist: Array = [BATTLE_MUSIC_START, 1.0]
	for f in foes:
		if BOSS_MUSIC.has(f.data.id):
			path = BOSS_MUSIC[f.data.id]
			twist = BOSS_MUSIC_TWIST.get(f.data.id, twist)
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	stream.set("loop", true)
	if path == BATTLE_MUSIC:
		stream.set("loop_offset", BATTLE_MUSIC_START)
	music = AudioStreamPlayer.new()
	music.stream = stream
	music.volume_db = -8.0
	music.pitch_scale = twist[1]
	add_child(music)
	music.play(twist[0])


func _refresh() -> void:
	for i in foes.size():
		var f: Dictionary = foes[i]
		f.bar.max_value = f.data.max_hp
		f.bar.value = f.hp
		f.name.modulate = Color(1.3, 1.3, 1.3) if state == State.TARGETING and i == _target else Color.WHITE
		_set_icons(f.icons, f.status.keys() if f.hp > 0 else [])
	for id: StringName in _party_icons:
		_set_icons(_party_icons[id], _party_status_keys() + _hero_status.get(id, {}).keys() if GameState.get_hp(id) > 0 and id in GameState.party else [])
	for id: StringName in _rows:
		var m := GameState.member(id)
		_set_heart_bar(_rows[id].hp, GameState.get_hp(id), m.max_hp)
		_set_heart_bar(_rows[id].mp, GameState.get_mp(id), m.max_mp)
		_rows[id].name.modulate = GOLD if id == actor and state in [State.PLAYER_TURN, State.TARGETING] else Color.WHITE
		var spr: AnimatedSprite2D = _sprites[id]
		spr.modulate = Color(0.45, 0.45, 0.45) if GameState.get_hp(id) <= 0 else Color.WHITE
	_pop_hp_changes()
	var spot: Vector2 = _above(actor) if _sprites.has(actor) and state in [State.PLAYER_TURN, State.TARGETING] else Vector2.INF
	_hero_arrow.visible = spot.is_finite()
	if _hero_arrow.visible:
		_hero_arrow.position = spot
	_update_hud()


func _alive() -> Array[StringName]:
	var out: Array[StringName] = []
	for id in GameState.party:
		if GameState.get_hp(id) > 0:
			out.append(id)
	return out


func _living() -> Array[int]:
	var out: Array[int] = []
	for i in foes.size():
		if foes[i].hp > 0:
			out.append(i)
	return out


func _start() -> void:
	_skill_panel.hide()
	_set_commands([0, 1, 2, 3, 4])
	_disarm_commands()
	await _say(_intro_text())
	_begin_round()


func _party_first() -> bool:
	if GameState.party_has_set(&"parade_captain"):
		return true
	return GameState.party.any(func(id: StringName) -> bool: return GameState.gear_effect(id, &"first") != null)


func _weapon(id: StringName) -> EquipmentData:
	return GameState.equipment(GameState.equipped.get(id, {}).get(&"weapon", &""))


func _mp_cost(s: SkillData) -> int:
	return maxi(0, s.mp_cost - (1 if GameState.full_set(actor) == &"felt_wizard" else 0))


func _intro_text() -> String:
	if GameState.pending_battle.get("rush", false):
		return "Boss Rush %d/%d: an overpowered %s appears!" % [GameState.rush.get("step", 0) + 1, GameState.RUSH_BOSSES.size(), foes[0].label]
	if foes.size() == 1:
		return "A wild %s appears!" % foes[0].label
	var names: Array[String] = []
	for f in foes:
		names.append(f.label)
	return "%s and %s appear!" % [", ".join(PackedStringArray(names.slice(0, -1))), names[-1]]


func _begin_round() -> void:
	if state == State.VICTORY or state == State.DEFEAT:
		return
	_roll_bonus()
	_queue = _round_order(true)
	_opening = false
	_index = 0
	for f in foes:
		for id in _alive():
			f.threat.add_low_hp(id, GameState.get_hp(id), GameState.member(id).max_hp)
	_next_actor()


## Everyone who acts this round, fastest first: hero ids and foe indexes mixed together.
## With `jitter`, each gets a small random speed roll so the order changes from round to round.
## Gear that lets the party strike first puts every hero ahead in the opening round.
func _round_order(jitter: bool) -> Array:
	var keyed: Array = []
	var head_start := _opening and _party_first()
	for id in _alive():
		keyed.append([GameState.member(id).speed + (_rng.randi_range(0, SPEED_JITTER) if jitter else 0) + (1000 if head_start else 0), id])
	for i in _living():
		keyed.append([foes[i].data.speed + (_rng.randi_range(0, SPEED_JITTER) if jitter else 0), i])
	keyed.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return keyed.map(func(k: Array) -> Variant: return k[1])


func _next_actor() -> void:
	if state == State.VICTORY or state == State.DEFEAT:
		return
	if _living().is_empty():
		_victory()
		return
	if _alive().is_empty():
		_defeat()
		return
	if _index >= _queue.size():
		await _end_round()
		return
	var who: Variant = _queue[_index]
	if who is int:
		if foes[who].hp > 0:
			await _foe_act(who)
		_index += 1
		_next_actor()
		return
	actor = who
	if GameState.get_hp(actor) <= 0:
		_index += 1
		_next_actor()
		return
	guarding[actor] = false
	if _hero_status.get(actor, {}).has(&"stun"):
		_hero_status[actor].erase(&"stun")
		_refresh()
		await _say("%s is still frozen at attention and loses the turn!" % GameState.member(actor).display_name)
		_index += 1
		_next_actor()
		return
	if actor == &"casimir" and charging:
		state = State.ACTION_RESOLUTION
		await _unleash_charge()
		_end_action()
		return
	_show_main_menu()


func _show_main_menu() -> void:
	state = State.PLAYER_TURN
	_menu = "main"
	var disabled: Array[int] = []
	if GameState.inventory.is_empty():
		disabled.append(Command.ITEMS)
	if GameState.skills_for(actor).is_empty():
		disabled.append(Command.SKILLS)
	if actor != &"demari" or not _can_run():
		disabled.append(Command.RUN)
	_message.text = "What will %s do?" % GameState.member(actor).display_name
	_skill_panel.hide()
	_set_commands(disabled)
	_cmd.Setup(_cmd_items())
	_refresh()


func _set_commands(disabled: Array[int]) -> void:
	_cmd_disabled = disabled
	_commands.set_choices(COMMANDS, disabled)
	var slot := StyleBoxTexture.new()
	slot.texture = SLOT_TEX
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.set_border_width_all(1)
	ring.border_color = Color(1, 0.94, 0.59)
	for j in _commands.get_child_count():
		var b: Button = _commands.get_child(j)
		b.text = ""
		b.icon = COMMAND_ICONS[j]
		b.custom_minimum_size = Vector2(26, 26)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, slot)
		b.add_theme_stylebox_override("focus", ring)
		b.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.3))
		b.focus_entered.connect(func() -> void: _command_name.text = COMMANDS[j])


func _can_run() -> bool:
	if not GameState.pending_battle.get("can_run", true):
		return false
	for f in foes:
		if not f.data.can_run:
			return false
	return true


func _show_skill_menu() -> void:
	state = State.PLAYER_TURN
	_menu = "skills"
	_menu_skills = GameState.skills_for(actor)
	var names: Array[String] = []
	var disabled: Array[int] = []
	for i in _menu_skills.size():
		var s := _menu_skills[i]
		names.append("%s  %dMP" % [s.display_name, _mp_cost(s)])
		if _mp_cost(s) > GameState.get_mp(actor):
			disabled.append(i)
	names.append("Back")
	_message.text = _menu_skills[0].description if not _menu_skills.is_empty() else ""
	_disarm_commands()
	_skill_list.set_choices(names, disabled)
	_describe_on_focus(_menu_skills.map(func(sk: SkillData) -> String: return sk.description))
	_skill_panel.show()
	_skill_list.focus_first()
	_refresh()


func _show_item_menu() -> void:
	state = State.PLAYER_TURN
	_menu = "items"
	_items.clear()
	var names: Array[String] = []
	for i in GameState.ITEMS:
		if GameState.inventory.get(i.id, 0) > 0:
			_items.append(i.id)
			names.append("%s  x%d" % [i.display_name, GameState.inventory[i.id]])
	names.append("Back")
	_message.text = GameState.item(_items[0]).description if not _items.is_empty() else ""
	_disarm_commands()
	_skill_list.set_choices(names)
	_describe_on_focus(_items.map(func(id: StringName) -> String: return "%s: %s" % [GameState.item(id).display_name, GameState.item(id).description]))
	_skill_panel.show()
	_skill_list.focus_first()
	_refresh()


## Show the highlighted entry's description in the message line while scrolling.
func _describe_on_focus(texts: Array) -> void:
	for i in _skill_list.get_child_count():
		var b := _skill_list.get_child(i) as Button
		var text: String = texts[i] if i < texts.size() else ""
		b.focus_entered.connect(func() -> void: _message.text = text)


func _show_item_targets() -> void:
	_menu = "item_target"
	var names: Array[String] = []
	for id in GameState.party:
		var m := GameState.member(id)
		names.append("%s  %d/%d HP  %d/%d MP" % [m.display_name, GameState.get_hp(id), m.max_hp, GameState.get_mp(id), m.max_mp])
	names.append("Back")
	_message.text = "Use the %s on who?" % GameState.item(_item_pick).display_name
	_skill_list.set_choices(names)
	_skill_list.focus_first()


func _on_command(index: int) -> void:
	if state != State.PLAYER_TURN:
		return
	if _menu == "items":
		if index >= _items.size():
			_show_main_menu()
			return
		_item_pick = _items[index]
		_show_item_targets()
		return
	if _menu == "item_target":
		if index >= GameState.party.size():
			_show_item_menu()
			return
		var who := GameState.party[index]
		if GameState.get_hp(who) <= 0 and not GameState.item(_item_pick).full_heal:
			_show_item_targets()
			_message.text = "%s is knocked out. Only Bandage Tape can help." % GameState.member(who).display_name
			return
		state = State.ACTION_RESOLUTION
		_skill_panel.hide()
		await _step(actor)
		var hp_before := GameState.get_hp(who)
		var text := GameState.use_item(_item_pick, who)
		_heal_threat(who, GameState.get_hp(who) - hp_before)
		_sfx("ui/use_item")
		_play_fx(&"sp_magic_burst_green", _center_of(who))
		_refresh()
		await _say(text)
		_end_action()
		return
	if _menu == "skills":
		if index >= _menu_skills.size():
			_show_main_menu()
			return
		var s := _menu_skills[index]
		var t := -1
		if s.kind in ["damage", "charge", "status", "steal", "inspect"] and not s.hits_all:
			t = await _choose_target()
			if t < 0:
				_show_skill_menu()
				return
		state = State.ACTION_RESOLUTION
		_skill_panel.hide()
		await _use_skill(s, t)
		_end_action()
		return
	match index:
		Command.ATTACK:
			var t := await _choose_target()
			if t < 0:
				_show_main_menu()
				return
			state = State.ACTION_RESOLUTION
			await _attack(t)
			_end_action()
		Command.SKILLS:
			if _doodle_skills().is_empty():
				_show_skill_menu()
			elif not GameState.has_flag(&"doodle_help_seen"):
				GameState.set_flag(&"doodle_help_seen")
				_menu = "doodle_help"
				_result.custom_minimum_size.x = HELP_WIDTH
				_show_result("Drawing skills", DOODLE_HELP, ["Got it, let me draw!"])
			elif not GameState.has_flag(&"link_help_seen"):
				GameState.set_flag(&"link_help_seen")
				_menu = "doodle_help"
				_result.custom_minimum_size.x = HELP_WIDTH
				_show_result("Linking drawings", LINK_HELP, ["Got it, let me draw!"])
			else:
				_open_doodle()
		Command.ITEMS:
			_show_item_menu()
		Command.DEFEND:
			state = State.ACTION_RESOLUTION
			guarding[actor] = true
			await _say("%s is defending." % GameState.member(actor).display_name)
			_end_action()
		Command.RUN:
			state = State.ACTION_RESOLUTION
			await _try_run()


func _choose_target() -> int:
	var alive := _living()
	if alive.size() == 1:
		return alive[0]
	if not alive.has(_target):
		_target = alive[0]
	state = State.TARGETING
	_disarm_commands()
	get_viewport().gui_release_focus()
	_show_target()
	var pick: int = await target_picked
	_arrow.hide()
	return pick


func _show_target() -> void:
	var spr: AnimatedSprite2D = foes[_target].sprite
	var tex := spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
	_arrow.position = spr.position + Vector2(0, -tex.get_height() * spr.scale.y - 26)
	_arrow.show()
	_message.text = "Choose a target: %s" % foes[_target].label
	_refresh()


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5):
		_set_hints(true)
	elif event is InputEventKey:
		_set_hints(false)


func _set_hints(pad: bool) -> void:
	if pad == _pad and _hints.get_child_count() > 0:
		return
	_pad = pad
	for c in _hints.get_children():
		_hints.remove_child(c)
		c.queue_free()
	var icons: Array = HINT_PADS if pad else HINT_KEYS
	for n in 2:
		var icon := TextureRect.new()
		icon.texture = load(icons[n])
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		_hints.add_child(icon)
		var label := Label.new()
		label.text = ["Select", "Back"][n]
		_hints.add_child(label)


func _unhandled_input(event: InputEvent) -> void:
	if state != State.TARGETING:
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up") or event.is_action_pressed("ControllerLeftMovement"):
		_move_target(-1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down") or event.is_action_pressed("ControllerRightMovement"):
		_move_target(1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		state = State.ACTION_RESOLUTION
		target_picked.emit(_target)
	elif event.is_action_pressed("ui_cancel"):
		state = State.PLAYER_TURN
		target_picked.emit(-1)
	else:
		return
	get_viewport().set_input_as_handled()


func _move_target(step: int) -> void:
	var alive := _living()
	_target = alive[(alive.find(_target) + step + alive.size()) % alive.size()]
	_show_target()


func _end_action() -> void:
	_refresh()
	if state == State.VICTORY or state == State.DEFEAT:
		return
	for i in foes.size():
		var rage: Dictionary = BOSS_RAGE.get(foes[i].data.id, {})
		if not rage.is_empty() and foes[i].hp > 0 and not foes[i].raging and foes[i].hp * 2 <= foes[i].data.max_hp:
			await _enrage(i, rage)
	if _extra_turn and not _living().is_empty() and GameState.get_hp(actor) > 0:
		_extra_turn = false
		await _say("%s gets another turn!" % GameState.member(actor).display_name)
		_show_main_menu()
		return
	_extra_turn = false
	_index += 1
	_next_actor()


func _attack_power(id: StringName) -> int:
	var a := GameState.member(id).attack
	if _hero_status.get(id, {}).has(&"weak"):
		a = int(a * HERO_WEAK)
	return int(a * 1.5) if buff_turns > 0 else a


func _foe_damage(i: int, power: float) -> int:
	var dmg := _damage(int(_attack_power(actor) * power), foes[i].data.defense)
	if foes[i].status.has(&"def_down"):
		dmg = int(dmg * DEF_DOWN)
	if GameState.has_key_item(&"steel_fang"):
		dmg = int(dmg * 1.15)
	var w := _weapon(actor)
	if w and w.effect == &"bane" and w.bane == foes[i].data.family:
		dmg *= 2
	if foes[i].status.has(&"def_up"):
		dmg = int(dmg * FOE_SHIELD)
	return _boss_guard(i, maxi(dmg, 1))


## Bosses can't be one-shot: a hit is capped, and before raging it stops at half HP.
func _boss_guard(i: int, dmg: int) -> int:
	var f: Dictionary = foes[i]
	if not BOSS_RAGE.has(f.data.id):
		return dmg
	dmg = mini(dmg, ceili(f.data.max_hp * BOSS_HIT_CAP))
	if not f.raging and f.hp * 2 > f.data.max_hp:
		dmg = mini(dmg, f.hp - f.data.max_hp / 2)
	return dmg


## The enemy at its fight level: never below its area level, at most 2 above the party (bosses 2 above).
func _scaled(e: EnemyData) -> EnemyData:
	var base: int = BASE_LEVEL.get(e.id, 0)
	if base <= 0 or GameState.presenting():
		return e
	var party := GameState.level
	var level := maxi(base, party + (1 if _strong_gear() else 0))
	if BOSS_RAGE.has(e.id):
		level = maxi(base, party + BOSS_LEVEL_LEAD)
	level = mini(level, maxi(base, party + MAX_LEVEL_LEAD))
	if level == base:
		return e
	var k := 1.0 + LEVEL_GROWTH * (level - base)
	var s: EnemyData = e.duplicate()
	s.max_hp = roundi(e.max_hp * k)
	s.attack = roundi(e.attack * k)
	s.defense = roundi(e.defense * k)
	s.speed = e.speed + int((level - base) / 3.0)
	s.exp_reward = roundi(e.exp_reward * k)
	s.buttons_reward = roundi(e.buttons_reward * k)
	return s


func _strong_gear() -> bool:
	var bonus := 0
	for id in GameState.party:
		for g in GameState.gear_on(id):
			bonus += g.stats.get("attack", 0) + g.stats.get("defense", 0)
	return bonus >= STRONG_GEAR * GameState.party.size()


func _hit_enemy(i: int, dmg: int, fx: StringName) -> void:
	var f: Dictionary = foes[i]
	f.status.erase(&"sleep")
	f.hp = maxi(f.hp - dmg, 0)
	if actor != &"":
		f.threat.add(actor, dmg)
	_play_fx(fx, _enemy_center(i))
	_enemy_anim(i, &"damage")
	_flash(f.sprite)
	_refresh()
	if f.hp <= 0:
		var t := create_tween()
		t.tween_property(f.sprite, "modulate:a", 0.0, 0.6)
		f.name.modulate = Color(0.5, 0.5, 0.5)


func _attack(t: int) -> void:
	await _step(actor)
	var dmg := _foe_damage(t, 1.0)
	_hit_enemy(t, dmg, &"na_cut")
	await _say("%s attacks! %s takes %d damage." % [GameState.member(actor).display_name, foes[t].label, dmg])
	await _weapon_effect(t, dmg)


func _weapon_effect(t: int, dmg: int) -> void:
	var w := _weapon(actor)
	if w == null or w.effect in [&"", &"bane", &"first"]:
		return
	if _rng.randf() >= w.chance * (CASIMIR_EFFECT_BONUS if actor == &"casimir" else 1.0):
		return
	var f: Dictionary = foes[t]
	var who := GameState.member(actor).display_name
	if w.effect == &"drain":
		var heal := maxi(1, int(dmg / 4.0))
		GameState.set_member_hp(actor, GameState.get_hp(actor) + heal)
		_refresh()
		await _say("%s's %s drains %d HP!" % [who, w.display_name, heal])
	elif w.effect == &"extra":
		_extra_turn = true
	elif WEAPON_STATUS.has(w.effect) and f.hp > 0:
		f.status[w.effect] = WEAPON_STATUS[w.effect][0]
		_sfx("battle/" + STATUS_SFX[w.effect])
		_refresh()
		await _say(WEAPON_STATUS[w.effect][1] % f.label + _note(w.effect))


func _doodle_skills() -> Array[SkillData]:
	return GameState.skills_for(actor).filter(func(s: SkillData) -> bool: return not s.doodle.is_empty())


func _doodle_mult(score: float, seconds: float) -> float:
	var m := lerpf(0.8, 1.2, clampf((score - FIZZLE) / (1.0 - FIZZLE), 0.0, 1.0))
	return m * (FAST_BONUS if seconds < FAST_TIME else 1.0)


func _open_doodle() -> void:
	var skills := _doodle_skills()
	var t := -1
	if skills.any(func(s: SkillData) -> bool: return s.kind in ["damage", "status"] and not s.hits_all):
		t = await _choose_target()
		if t < 0:
			_show_main_menu()
			return
	state = State.PLAYER_TURN
	_menu = "doodle"
	_disarm_commands()
	get_viewport().gui_release_focus()
	_page = DoodlePage.new()
	add_child(_page)
	_page.setup(skills, GameState.get_mp(actor), 1 if GameState.full_set(actor) == &"felt_wizard" else 0)
	# The SkrapBook stirs in the fight against its thief: the ink turns gold.
	_page.golden = foes.any(func(f: Dictionary) -> bool: return f.data.id == &"zephyrion")
	_message.text = "Draw a skill! (Esc: back)"
	var chain: Array[Dictionary] = []
	var mp_left := GameState.get_mp(actor)
	var end_note := ""
	while true:
		var r: Dictionary = await _page.finished
		if r.is_empty():
			_page.close()
			_page = null
			_show_main_menu()
			return
		if r.has("cast") or r.has("timeout"):
			break
		var s: SkillData = null
		for k in skills:
			if k.id == r.id:
				s = k
		if r.score < FIZZLE:
			_sfx("ui/denied")
			if chain.is_empty():
				_message.text = "Fizzle... (closest: %s %d%%) Try again!" % [s.display_name, int(r.score * 100)]
				continue
			end_note = "Fizzle! The chain ends."
			break
		if _mp_cost(s) > mp_left:
			_sfx("ui/denied")
			if chain.is_empty():
				_message.text = "Not enough MP for %s! Try another." % s.display_name
				continue
			end_note = "Not enough MP for %s! The chain ends." % s.display_name
			break
		mp_left -= _mp_cost(s)
		chain.append({"skill": s, "score": r.score, "fast": r.seconds < FAST_TIME,
			"mult": _doodle_mult(r.score, r.seconds) * LINK_BONUS[chain.size()]})
		if chain.size() >= CHAIN_MAX:
			break
		_page.links = chain.size()
		_page.set_mp(mp_left)
		_page.start_timer()
		_message.text = "Link %d! Draw another before the ink runs out, or Esc to cast." % chain.size()
	_page.close()
	_page = null
	state = State.ACTION_RESOLUTION
	if end_note != "":
		await _say(end_note, 0.8)
	for k in chain.size():
		if _living().is_empty():
			break
		var link: Dictionary = chain[k]
		var s: SkillData = link.skill
		var bonus := "" if k == 0 else "  Link %d: +%d%%" % [k + 1, roundi((LINK_BONUS[k] - 1.0) * 100.0)]
		await _say("%s! %d%%%s%s" % [s.display_name, int(link.score * 100), " Fast!" if link.fast else "", bonus], 0.6)
		_combo = ""
		if k > 0:
			_combo = COMBOS.get("%s>%s" % [chain[k - 1].skill.id, s.id], "")
		if _combo != "":
			_shake()
			await _rage_banner({"font": "", "color": COMBO_COLOR, "line": _combo + "!"})
		var target := t if t >= 0 and foes[t].hp > 0 else (_living()[0] if s.kind in ["damage", "status"] else -1)
		await _use_skill(s, target, link.mult)
		_combo = ""
	_end_action()


func _use_skill(s: SkillData, t: int, mult := 1.0) -> void:
	var who := GameState.member(actor).display_name
	GameState.set_member_mp(actor, GameState.get_mp(actor) - _mp_cost(s))
	_refresh()
	await _step(actor)
	var power := s.power * mult
	if _combo in ["Clean Slate", "Bandage Party"]:
		power *= COMBO_BOOST
	match s.kind:
		"damage":
			if s.hits_all:
				var total := 0
				for i in _living():
					var woke: bool = _combo == "Rude Awakening" and foes[i].status.has(&"sleep")
					var d := _foe_damage(i, power * (2.0 if woke else 1.0))
					total += d
					_hit_enemy(i, d, s.effect)
				await _say("%s uses %s! It hits every enemy for %d damage in total." % [who, s.display_name, total])
			else:
				var dmg := _foe_damage(t, power)
				_hit_enemy(t, dmg, s.effect)
				await _say("%s uses %s! %s takes %d damage." % [who, s.display_name, foes[t].label, dmg])
				if s.status != &"" and foes[t].hp > 0:
					await _inflict(t, s)
				if _combo == "Ink Storm" and foes[t].hp > 0 and foes[t].status.has(&"poison"):
					foes[t].status[&"def_down"] = 3
					_sfx("battle/" + STATUS_SFX[&"def_down"])
					_refresh()
					await _say("The ink seeps in! %s's Defense drops!" % foes[t].label + _note(&"def_down"))
		"status":
			_play_fx(s.effect, _enemy_center(t))
			await _inflict(t, s, "%s uses %s! " % [who, s.display_name])
		"heal" when s.hits_all:
			var parts: Array[String] = []
			for id in _alive():
				var before := GameState.get_hp(id)
				GameState.set_member_hp(id, before + int(power))
				_heal_threat(id, GameState.get_hp(id) - before)
				_play_fx(s.effect, _center_of(id))
				parts.append("%s +%d" % [GameState.member(id).display_name, GameState.get_hp(id) - before])
			_sfx("battle/patch_up")
			_refresh()
			await _say("%s uses %s! The party recovers HP (%s)." % [who, s.display_name, ", ".join(PackedStringArray(parts))])
		"heal":
			var target := _most_hurt()
			var before := GameState.get_hp(target)
			GameState.set_member_hp(target, before + int(power))
			_heal_threat(target, GameState.get_hp(target) - before)
			_play_fx(s.effect, _center_of(target))
			_refresh()
			await _say("%s uses %s! %s recovers %d HP." % [who, s.display_name, GameState.member(target).display_name, GameState.get_hp(target) - before])
		"shield":
			shield_up = true
			for f in foes:
				f.threat.add(actor, ThreatTable.TAUNT)
			_play_fx(s.effect, _center_of(actor))
			await _say("%s raises his Tin Shield to protect Demari!" % who)
		"buff":
			for id in _alive():
				_play_fx(s.effect, _center_of(id))
			if s.status == &"def_up":
				guard_turns = s.turns
				_sfx("battle/def_buff")
				_refresh()
				await _say("%s gives a Royal Salute! The party's Defense rises." % who + _note(&"def_up"))
			else:
				buff_turns = s.turns
				_sfx("battle/march_order")
				_refresh()
				await _say("%s calls a March Order! The party's Attack rises." % who + _note(&"atk_up"))
		"steal":
			await _steal(t, s)
		"inspect":
			await _inspect(t, s)
		"charge":
			charging = true
			charge_target = t
			_play_fx(&"sp_windup", _center_of(actor))
			await _say("%s starts winding his key..." % who)


func _steal(t: int, s: SkillData) -> void:
	var f: Dictionary = foes[t]
	var who := GameState.member(actor).display_name
	var item := GameState.item(f.data.steal_item)
	_play_fx(s.effect, _enemy_center(t))
	if item == null or f.stolen:
		await _say("%s has nothing left to steal." % f.label)
	elif _rng.randf() < f.data.steal_chance + _steal_bonus():
		f.stolen = true
		GameState.add_item(item.id)
		GameState.atlas_entry(f.data).steal = true
		_sfx("ui/use_item")
		await _say("%s swipes a %s from %s!" % [who, item.display_name, f.label])
	else:
		await _say("%s tries to steal from %s, but misses!" % [who, f.label])


func _steal_bonus() -> float:
	var gloves := GameState.gear_effect(actor, &"steal")
	return gloves.chance if gloves else 0.0


func _inspect(t: int, s: SkillData) -> void:
	var f: Dictionary = foes[t]
	var e: EnemyData = f.data
	GameState.atlas_entry(e).inspected = true
	_play_fx(s.effect, _enemy_center(t))
	await _say("%s: HP %d/%d  ATK %d  DEF %d  SPD %d" % [f.label, f.hp, e.max_hp, e.attack, e.defense, e.speed], STEP_TIME * 2)
	await _say("Its notebook page is filled in!")


## " (what it does)" for a status, or "" when there is nothing to explain.
func _note(status: StringName) -> String:
	return " (%s)" % STATUS_INFO[status] if STATUS_INFO.has(status) else ""


func _inflict(t: int, s: SkillData, lead := "") -> void:
	var f: Dictionary = foes[t]
	if s.status == &"sleep" and BOSS_MUSIC.has(f.data.id):
		await _say("%s%s won't fall asleep!" % [lead, f.label])
		return
	f.status[s.status] = s.turns
	_sfx("battle/" + STATUS_SFX[s.status])
	_refresh()
	var text: String = {&"poison": "%s is poisoned!", &"sleep": "%s falls asleep!", &"def_down": "%s's Defense drops!"}[s.status]
	await _say(lead + text % f.label + _note(s.status))


func _foe_status_turn(i: int) -> bool:
	var f: Dictionary = foes[i]
	if f.status.has(&"sleep"):
		f.status[&"sleep"] -= 1
		if f.status[&"sleep"] <= 0:
			f.status.erase(&"sleep")
			_refresh()
			await _say("%s wakes up!" % f.label)
		else:
			await _say("%s is fast asleep." % f.label)
			return false
	return true


func _foe_status_end(i: int) -> void:
	var f: Dictionary = foes[i]
	for hurt: StringName in [&"poison", &"burn"]:
		if f.hp > 0 and f.status.has(hurt):
			var dmg := maxi(2, int(f.data.max_hp / 10.0))
			f.hp = maxi(f.hp - dmg, 0)
			_flash(f.sprite)
			_sfx("battle/poison")
			_refresh()
			await _say("%s takes %d %s damage." % [f.label, dmg, hurt])
			if f.hp <= 0:
				var t := create_tween()
				t.tween_property(f.sprite, "modulate:a", 0.0, 0.6)
				f.name.modulate = Color(0.5, 0.5, 0.5)
	for k: StringName in [&"poison", &"def_down", &"burn", &"slow", &"def_up"]:
		if f.status.has(k):
			f.status[k] -= 1
			if f.status[k] <= 0:
				f.status.erase(k)
	_refresh()


func _phoenix_check() -> void:
	if _feather_used or not GameState.has_key_item(&"phoenix_feather"):
		return
	for id in GameState.party:
		if GameState.get_hp(id) <= 0:
			_feather_used = true
			GameState.set_member_hp(id, GameState.member(id).max_hp / 2)
			_play_fx(&"sp_magic_burst_green", _center_of(id))
			_refresh()
			await _say("The Phoenix Feather glows! %s is back on their feet!" % GameState.member(id).display_name)
			return


func _unleash_charge() -> void:
	charging = false
	var s: SkillData = null
	for k in GameState.SKILLS:
		if k.kind == "charge":
			s = k
	var t := charge_target if foes[charge_target].hp > 0 else _living()[0]
	await _step(&"casimir")
	actor = &"casimir"
	var dmg := _foe_damage(t, s.power)
	_hit_enemy(t, dmg, s.effect)
	await _say("Casimir unleashes the Wind-Up Charge! %s takes %d damage." % [foes[t].label, dmg])


func _most_hurt() -> StringName:
	var best: StringName = actor
	var best_ratio := 2.0
	for id in _alive():
		var r := float(GameState.get_hp(id)) / GameState.member(id).max_hp
		if r < best_ratio:
			best_ratio = r
			best = id
	return best


func _try_run() -> void:
	if _rng.randf() < RUN_CHANCE:
		await _say("%s got away safely!" % GameState.member(actor).display_name)
		GameState.unlock(&"battle")
		SceneManager.return_from_battle()
	else:
		await _say("Couldn't get away!")
		_end_action()


func _foe_act(i: int) -> void:
	state = State.ENEMY_TURN
	actor = &""
	_foe_turn = i
	_skill_panel.hide()
	_refresh()
	_moves_left[i] = _move_count(i)
	_sync_turns()
	if await _foe_status_turn(i):
		await _foe_attacks(i)
		var done := 1
		while done < _move_count(i) and foes[i].hp > 0 and not _alive().is_empty() and not foes[i].get("winding", false):
			_moves_left[i] = _move_count(i) - done
			_sync_turns()
			await _say("%s moves again!" % foes[i].label)
			await _foe_attacks(i)
			done += 1
		_moves_left[i] = 0
	await _phoenix_check()
	await _foe_status_end(i)
	_foe_turn = -1


func _end_round() -> void:
	if _alive().is_empty():
		_defeat()
		return
	for id in _alive():
		var st: Dictionary = _hero_status.get(id, {})
		if st.has(&"burn"):
			var burn := mini(maxi(2, int(GameState.member(id).max_hp / 12.0)), GameState.get_hp(id) - 1)
			if burn > 0:
				GameState.set_member_hp(id, GameState.get_hp(id) - burn)
				_flash(_sprites[id])
				_refresh()
				await _say("%s takes %d burn damage." % [GameState.member(id).display_name, burn])
		for k: StringName in st.keys():
			if k != &"stun":
				st[k] -= 1
				if st[k] <= 0:
					st.erase(k)
	_bonus = {}
	_moves_left = {}
	for id in _alive():
		var regen := GameState.gear_effect(id, &"regen")
		if regen:
			GameState.set_member_hp(id, GameState.get_hp(id) + int(regen.chance))
	for f in foes:
		f.threat.decay()
	if buff_turns > 0:
		buff_turns -= 1
	if guard_turns > 0:
		guard_turns -= 1
	_refresh()
	_begin_round()


func _foe_attacks(i: int) -> void:
	var f: Dictionary = foes[i]
	var rage: Dictionary = BOSS_RAGE.get(f.data.id, {})
	if not rage.is_empty() and not f.raging and f.hp * 2 <= f.data.max_hp:
		await _enrage(i, rage)
	await _windup(i)
	if f.get("winding", false):
		f.winding = false
		await _special(i, rage)
		return
	if f.raging:
		f.rage_turns += 1
		if f.rage_turns % RAGE_SPECIAL_EVERY == 1:
			if rage.has("warn"):
				f.winding = true
				_shake()
				await _say(rage.warn % f.label)
				return
			await _special(i, rage)
			return
	var rules: Array[AIRule] = []
	rules.assign(f.data.ai_rules.filter(func(r: AIRule) -> bool: return not (r.self_effect == &"heal" and f.get("healed", -1) == int(f.raging))))
	var rule := AIRule.choose(rules, _ai_context(i), _rng)
	f.turns += 1
	if rule and rule.self_effect != &"":
		await _self_move(i, rule)
		return
	var targets := _rule_targets(i, rule)
	var power := rule.power if rule else 1.0
	var fx: StringName = rule.effect if rule else (&"na_rock" if f.data.id == &"zephyrion" else &"na_claw")
	var blocked := false
	if targets == [&"demari"] and shield_up and GameState.get_hp(&"casimir") > 0:
		targets = [&"casimir"]
		shield_up = false
		blocked = true
	await _mark_targets(targets, "%s uses %s!" % [f.label, rule.move_name] if rule else "%s attacks!" % f.label)
	_enemy_anim(i, &"cast")
	await _throw(i, targets)
	if rule and rule.hits > 1:
		var parts: Array[String] = []
		for h in rule.hits:
			var alive := _alive()
			if alive.is_empty():
				break
			var id: StringName = targets[0] if targets[0] in alive and rule.pick != AIRule.Pick.RANDOM else alive[_rng.randi_range(0, alive.size() - 1)]
			parts.append("%s takes %d" % [GameState.member(id).display_name, _hit_member(i, id, fx, power)])
			if id not in targets:
				targets.append(id)
			await get_tree().create_timer(0.15).timeout
		await _say("%s uses %s! %s damage." % [f.label, rule.move_name, ", ".join(PackedStringArray(parts))])
	elif targets.size() > 1:
		var parts: Array[String] = []
		for id in targets:
			parts.append("%s takes %d" % [GameState.member(id).display_name, _hit_member(i, id, fx, power)])
		await _say("%s uses %s! %s damage." % [f.label, rule.move_name, ", ".join(PackedStringArray(parts))])
	else:
		var target := targets[0]
		var dmg := _hit_member(i, target, fx, power)
		var tname := GameState.member(target).display_name
		if blocked:
			await _say("Casimir blocks the hit for Demari! He takes %d damage." % dmg)
		elif rule:
			await _say("%s uses %s! %s takes %d damage." % [f.label, rule.move_name, tname, dmg])
		else:
			await _say("%s attacks! %s takes %d damage." % [f.label, tname, dmg])
	if rule and rule.status != &"":
		for id in targets:
			if GameState.get_hp(id) > 0:
				if not _hero_status.has(id):
					_hero_status[id] = {}
				_hero_status[id][rule.status] = rule.status_turns
				_refresh()
				await _say(HERO_STATUS_TEXT.get(rule.status, "%s is hurt!") % GameState.member(id).display_name + _note(rule.status))
	for id in targets:
		if GameState.get_hp(id) <= 0:
			await _say("%s is knocked out!" % GameState.member(id).display_name)


## A boss move on itself: a shield (Defense up) or a heal (once per half of its HP).
func _self_move(i: int, rule: AIRule) -> void:
	var f: Dictionary = foes[i]
	_message.text = "%s uses %s!" % [f.label, rule.move_name]
	_enemy_anim(i, &"cast")
	if rule.self_effect == &"heal":
		var amount := mini(roundi(f.data.max_hp * HEAL_SHARE), f.data.max_hp - f.hp)
		f.hp += amount
		f.healed = int(f.raging)
		_play_fx(&"sp_symbol_up", _enemy_center(i))
		_refresh()
		await _say("%s uses %s! It patches itself up and gets back %d HP." % [f.label, rule.move_name, amount])
	else:
		f.status[&"def_up"] = rule.status_turns + 1
		_play_fx(&"sp_symbol_shield", _enemy_center(i))
		_refresh()
		await _say("%s uses %s! Its Defense rises!" % [f.label, rule.move_name])


func _ai_context(i: int) -> Dictionary:
	var f: Dictionary = foes[i]
	return {
		"self_hp_percent": int(f.hp * 100.0 / f.data.max_hp),
		"member_hp_percents": _alive().map(func(id: StringName) -> int: return int(GameState.get_hp(id) * 100.0 / GameState.member(id).max_hp)),
		"turns": f.turns,
		"rng": _rng,
		"ally_down": foes.any(func(o: Dictionary) -> bool: return o.hp <= 0),
		"party_buffed": buff_turns > 0 or guard_turns > 0,
	}


func _rule_targets(i: int, rule: AIRule) -> Array[StringName]:
	var alive := _alive()
	if rule == null:
		return [_threat_target(i)]
	match rule.pick:
		AIRule.Pick.ALL:
			return alive
		AIRule.Pick.RANDOM:
			return [alive[_rng.randi_range(0, alive.size() - 1)]]
		AIRule.Pick.LOWEST_HP:
			var low := alive[0]
			for id in alive:
				if GameState.get_hp(id) * GameState.member(low).max_hp < GameState.get_hp(low) * GameState.member(id).max_hp:
					low = id
			return [low]
	return [_threat_target(i)]


func _threat_target(i: int) -> StringName:
	var alive := _alive()
	var top: StringName = foes[i].threat.top(alive)
	return top if top != &"" else alive[_rng.randi_range(0, alive.size() - 1)]


func _threat_share(id: StringName) -> float:
	var alive := _alive()
	var best := 0.0
	for f in foes:
		if f.hp > 0:
			best = maxf(best, f.threat.share(id, alive))
	return best


func _heal_threat(target: StringName, amount: int) -> void:
	if amount <= 0 or actor == &"":
		return
	for f in foes:
		if f.hp > 0:
			f.threat.add_healing(actor, target, amount, GameState.member(target).max_hp)


func _foe_attack_power(i: int) -> int:
	var f: Dictionary = foes[i]
	return int(f.data.attack * RAGE_ATTACK) if f.raging else f.data.attack


func _hit_member(i: int, target: StringName, fx: StringName, power := 1.0) -> int:
	var dmg := _damage(roundi(_foe_attack_power(i) * power), GameState.member(target).defense)
	if _hero_status.get(target, {}).has(&"def_down"):
		dmg = int(dmg * HERO_DEF_DOWN)
	if guarding.get(target, false):
		dmg = maxi(1, int(dmg / 2.0))
	if guard_turns > 0:
		dmg = maxi(1, int(dmg * DEF_UP))
	if GameState.has_key_item(&"star_medal"):
		dmg = maxi(1, int(dmg * 0.85))
	if GameState.full_set(target) == &"bottle_cap" and _rng.randf() < BOTTLE_CAP_BLOCK:
		dmg = 0
	GameState.set_member_hp(target, GameState.get_hp(target) - dmg)
	_play_fx(fx, _center_of(target))
	_flash(_sprites[target])
	_refresh()
	return dmg


func _enrage(i: int, rage: Dictionary) -> void:
	var f: Dictionary = foes[i]
	f.raging = true
	_rage_look(i)
	if f.sprite.sprite_frames.has_animation(&"hover"):
		f.rest = &"hover"
	_enemy_anim(i, &"rage")
	_shake()
	if music:
		music.volume_db = -3.0
	if rage.get("sparks", false):
		var sparks := CPUParticles2D.new()
		sparks.amount = 24
		sparks.lifetime = 0.6
		sparks.direction = Vector2.UP
		sparks.spread = 50.0
		sparks.gravity = Vector2(0, 120)
		sparks.initial_velocity_min = 40.0
		sparks.initial_velocity_max = 90.0
		sparks.scale_amount_min = 1.5
		sparks.scale_amount_max = 3.0
		sparks.color = Color(1.0, 0.8, 0.25)
		sparks.position = Vector2(20, -40)
		f.sprite.add_child(sparks)
	_message.text = "%s is enraged! Its Attack rises!" % f.label
	await _rage_banner(rage)
	for q: Array in rage.quips:
		if q[0] in _alive():
			await _say("%s: %s" % [GameState.member(q[0]).display_name, q[1]], QUIP_TIME)


func _rage_banner(rage: Dictionary) -> void:
	var banner := RichTextLabel.new()
	banner.bbcode_enabled = true
	banner.fit_content = true
	banner.scroll_active = false
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.size = Vector2(size.x, 0)
	banner.position = Vector2(0, size.y * 0.3)
	var font_path := BOSS_FONTS % rage.font
	if ResourceLoader.exists(font_path):
		banner.add_theme_font_override("normal_font", load(font_path))
	banner.add_theme_font_size_override("normal_font_size", 32)
	banner.add_theme_color_override("default_color", rage.color)
	banner.add_theme_color_override("font_outline_color", Color.BLACK)
	banner.add_theme_constant_override("outline_size", 8)
	banner.text = "[center][shake rate=25.0 level=12]%s[/shake][/center]" % rage.line
	add_child(banner)
	await get_tree().create_timer(QUIP_TIME * 1.5).timeout
	var t := create_tween()
	t.tween_property(banner, "modulate:a", 0.0, 0.3)
	await t.finished
	banner.queue_free()


func _special(i: int, rage: Dictionary) -> void:
	var f: Dictionary = foes[i]
	var target: StringName = &"" if rage.both else _threat_target(i)
	await _mark_targets(_alive() if rage.both else [target], "%s uses %s!" % [f.label, rage.special])
	_enemy_anim(i, &"smash")
	_shake()
	var hit: Array[StringName] = []
	var parts: Array[String] = []
	if rage.both:
		for id in _alive():
			hit.append(id)
			parts.append("%s takes %d" % [GameState.member(id).display_name, _hit_member(i, id, &"na_claw", _special_power(id))])
		await _say("%s uses %s! %s damage." % [f.label, rage.special, ", ".join(PackedStringArray(parts))])
	else:
		hit.append(target)
		var braced: bool = guarding.get(target, false)
		var power: float = rage.get("power", 1.0) * _special_power(target) * (0.5 if braced else 1.0)
		var dmg := _hit_member(i, target, &"na_claw", power)
		var tname := GameState.member(target).display_name
		if braced:
			await _say("%s uses %s! %s braced for it and takes only %d damage." % [f.label, rage.special, tname, dmg])
		else:
			await _say("%s uses %s! %s takes %d damage!" % [f.label, rage.special, tname, dmg])
	for id in hit:
		if GameState.get_hp(id) <= 0:
			await _say("%s is knocked out!" % GameState.member(id).display_name)


func _special_power(id: StringName) -> float:
	return 0.5 if GameState.full_set(id) == &"kiln_fired_clay" else 1.0


func _windup(i: int) -> void:
	var spr: AnimatedSprite2D = foes[i].sprite
	var axis := "position:y" if _front else "position:x"
	var start: float = spr.position.y if _front else spr.position.x
	var t := create_tween()
	t.tween_property(spr, "self_modulate", Color(2, 2, 2), 0.08)
	t.parallel().tween_property(spr, axis, start + (FOE_STEP if _front else -FOE_STEP), 0.12)
	t.tween_property(spr, "self_modulate", Color.WHITE, 0.1)
	t.parallel().tween_property(spr, axis, start, 0.12)
	await t.finished


func _mark_targets(targets: Array, text: String) -> void:
	_message.text = text
	var marks: Array[Polygon2D] = []
	for id: StringName in targets:
		var spot := _above(id)
		if spot.is_finite():
			var m := _make_arrow(TARGET_ARROW_COLOR)
			m.position = spot
			m.show()
			marks.append(m)
	await get_tree().create_timer(TARGET_MARK_TIME).timeout
	for m in marks:
		m.queue_free()


func _shake() -> void:
	var t := create_tween()
	for k in 8:
		t.tween_property(self, "position", Vector2(randf_range(-5, 5), randf_range(-4, 4)), 0.04)
	t.tween_property(self, "position", Vector2.ZERO, 0.04)


func _damage(attack: int, defense: int) -> int:
	return maxi(1, attack - int(defense / 2.0) + _rng.randi_range(-1, 1))


func _victory() -> void:
	if state == State.VICTORY:
		return
	state = State.VICTORY
	actor = &""
	for id in GameState.party:
		if GameState.get_hp(id) <= 0:
			GameState.set_member_hp(id, 1)
	if GameState.pending_battle.get("rush", false):
		_rush_won()
		return
	var total := 0
	var coins := 0
	var found: Array[String] = []
	_pages.clear()
	for f in foes:
		total += f.data.exp_reward
		coins += f.data.buttons_reward
		var entry := GameState.atlas_entry(f.data)
		entry.defeated += 1
		for id: StringName in f.data.drops:
			if _rng.randf() < f.data.drops[id] and GameState.item(id) != null:
				GameState.add_item(id)
				found.append(GameState.item(id).display_name)
				if id not in entry.drops:
					entry.drops.append(id)
		GameState.mark_defeated(GameState.pending_battle.get("encounter_id", ""), f.data.id)
		for drop: StringName in GameState.BOSS_DROPS.get(f.data.id, []):
			if GameState.give_key_item(drop):
				var info: Array = GameState.KEY_ITEMS[drop]
				_pages.append(["Key item!", "You got the %s!\n%s" % [info[0], info[1]]])
	if GameState.party_has_set(&"bounty_hunter"):
		total = roundi(total * BOUNTY_BONUS)
		coins = roundi(coins * BOUNTY_BONUS)
	coins = roundi(coins * (1.0 + GameState.party_gear_total(&"buttons")))
	GameState.add_buttons(coins)
	var up := GameState.add_exp(total)
	if not up.is_empty():
		_pages.append(["Level up!", _level_up_text(up)])
	_refresh()
	var who: String = "%s was defeated." % foes[0].label if foes.size() == 1 else "All enemies were defeated."
	_sfx("ui/buttons_coin")
	var loot := "" if found.is_empty() else "\nFound: %s." % ", ".join(PackedStringArray(found))
	_show_result("Victory!", "%s\nThe party gained %d EXP and %d Buttons.%s" % [who, total, coins, loot], ["Continue"])


## A Boss Rush win: no EXP or loot, just on to the next boss (or the trophy after the last one).
func _rush_won() -> void:
	GameState.rush.step += 1
	var total := GameState.RUSH_BOSSES.size()
	_sfx("ui/buttons_coin")
	if GameState.rush.step >= total:
		GameState.set_flag(&"boss_rush_champion")
		var text := "All four bosses beaten back to back!\nTitle earned: Boss Rush Champion"
		if GameState.give_key_item(&"boss_rush_trophy"):
			text += "\nYou got the Boss Rush Trophy!"
		_show_result("Boss Rush Champion!", text, ["Continue"])
		return
	var next: EnemyData = load("res://data/enemies/%s.tres" % GameState.RUSH_BOSSES[GameState.rush.step])
	var text := "%s is down! Boss %d of %d beaten." % [foes[0].label, GameState.rush.step, total]
	if GameState.rush.step == total / 2:
		text += "\nHP and MP refill for the second half."
	_show_result("Victory!", text + "\nNext up: %s." % next.display_name, ["Next boss"])


func _level_up_text(up: Dictionary) -> String:
	var lines: Array[String] = ["The party reached level %d! HP and MP are fully restored." % up.to]
	for id: StringName in up.gains:
		var g: Array = up.gains[id]
		lines.append("%s  HP+%d MP+%d ATK+%d DEF+%d SPD+%d" % [GameState.member(id).display_name, g[0], g[1], g[2], g[3], g[4]])
	if not up.skills.is_empty():
		lines.append("New skills learned: %s" % ", ".join(PackedStringArray(up.skills.map(func(s: SkillData) -> String: return s.display_name))))
	else:
		lines.append("Keep leveling up to learn new skills (see Skills in the menu).")
	return "\n".join(PackedStringArray(lines))


func _defeat() -> void:
	state = State.DEFEAT
	actor = &""
	if GameState.pending_battle.get("rush", false):
		_show_result("Defeat...", "The Boss Rush ends here.\nNo penalty: everyone is healed and goes back.", ["Leave Boss Rush"])
		return
	_show_result("Defeat...", "The party has fallen.", ["Retry battle", "Go back to where you were", "Return to village"])


func _show_result(title: String, text: String, choices: Array[String]) -> void:
	_skill_panel.hide()
	_set_commands([0, 1, 2, 3, 4])
	_disarm_commands()
	_result_title.text = title
	_result_text.text = text
	_result_choices.set_choices(choices)
	_result.show()
	_result_choices.focus_first()


func _on_result_choice(index: int) -> void:
	if _menu == "doodle_help":
		_result.hide()
		_result.custom_minimum_size.x = 280
		_open_doodle()
		return
	if state == State.VICTORY and not _pages.is_empty():
		var page: Array = _pages.pop_front()
		if page[0] == "Level up!":
			_sfx("battle/level_up")
			_result.custom_minimum_size.x = 470
		_show_result(page[0], page[1], ["Continue"])
		return
	GameState.unlock(&"battle")
	if GameState.pending_battle.get("rush", false):
		if state == State.VICTORY and GameState.rush.step < GameState.RUSH_BOSSES.size():
			SceneManager.next_rush_fight()
		else:
			SceneManager.end_rush()
	elif state == State.VICTORY:
		SceneManager.return_from_battle()
	elif index == 0:
		SceneManager.retry_battle()
	elif index == 1:
		GameState.restore_party()
		SceneManager.return_from_battle()
	else:
		GameState.restore_party()
		SceneManager.change_to(SceneManager.VILLAGE_SCENE, "FromField")


func _say(text: String, time := STEP_TIME) -> void:
	_message.text = text
	var shown := 0.0
	var total := maxf(time, minf(READ_BASE + text.length() * READ_PER_CHAR, READ_MAX))
	var tree := get_tree()
	while shown < total:
		await tree.process_frame
		if not is_inside_tree():
			return
		shown += get_process_delta_time()
		if shown > SKIP_AFTER and Input.is_action_just_pressed("ui_accept"):
			break


## Floats a damage (red) or heal (green) number for every HP change since the last refresh:
## over each fighter, or under the hero's card when the party is hidden.
func _pop_hp_changes() -> void:
	for i in foes.size():
		var change := _hp_change("f:%d" % i, foes[i].hp)
		if change != 0:
			_pop_number(change, (%Stage as Node2D).to_global(_enemy_center(i)) - global_position, self)
	for id: StringName in GameState.party:
		var change := _hp_change("p:" + id, GameState.get_hp(id))
		if change == 0:
			continue
		var at := _center_of(id) if _sprites.has(id) else Vector2.INF
		var card: Control = _cards.get("p:" + id)
		if at.is_finite():
			_pop_number(change, (%Stage as Node2D).to_global(at) - global_position, self)
		elif card:
			_pop_number(change, Vector2(card.size.x * 0.5, card.size.y + 24), card)
		if card and change < 0:
			_flash(card)


func _hp_change(key: String, hp: int) -> int:
	var before: int = _last_hp.get(key, hp)
	_last_hp[key] = hp
	return hp - before


func _pop_number(change: int, at: Vector2, parent: Control) -> void:
	var l := Label.new()
	l.text = str(change) if change < 0 else "+%d" % change
	l.add_theme_font_override("font", HUD_FONT)
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", DAMAGE_COLOR if change < 0 else HEAL_COLOR)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.z_index = 50
	l.size = Vector2(60, 20)
	parent.add_child(l)
	l.position = at - Vector2(30, 20)
	var t := l.create_tween()
	t.tween_property(l, "position:y", l.position.y - 18, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.6)
	t.tween_property(l, "modulate:a", 0.0, 0.4)
	t.tween_callback(l.queue_free)


func _step(id: StringName) -> void:
	var spr: AnimatedSprite2D = _sprites[id]
	var axis := "position:y" if _front else "position:x"
	var start: float = spr.position.y if _front else spr.position.x
	spr.play(&"Walking_Up" if _front else &"Walking_Right")
	var t := create_tween()
	t.tween_property(spr, axis, start + (-STEP_FORWARD if _front else STEP_FORWARD), 0.15)
	t.tween_property(spr, axis, start, 0.15)
	await t.finished
	spr.stop()
	spr.frame = 0


func _center_of(id: StringName) -> Vector2:
	var spr: AnimatedSprite2D = _sprites[id]
	if not spr.visible:
		return Vector2.INF  # hidden fighter: effects aimed here are skipped
	var h := spr.sprite_frames.get_frame_texture(spr.animation, 0).get_height() * spr.scale.y
	return spr.position + Vector2(0, -h * 0.45)


## Enraged look: tint + pulsing outline from the shader, and glowing eyes that follow the eyes frame by frame.
func _rage_look(i: int) -> void:
	var f: Dictionary = foes[i]
	var look: Dictionary = RAGE_LOOK.get(f.data.id, {})
	if look.is_empty() or f.has("eye_nodes"):
		return
	var spr: AnimatedSprite2D = f.sprite
	var m := ShaderMaterial.new()
	m.shader = RAGE_SHADER
	m.set_shader_parameter("rage_color", look.color)
	m.set_shader_parameter("width", 3.0 / spr.scale.x)  # about 3 screen pixels, whatever the frame size
	spr.material = m
	if _eyes.is_empty() and ResourceLoader.exists(EYES_PATH):
		_eyes = (load(EYES_PATH) as JSON).data
	var spots: Dictionary = _eyes.get(String(f.data.id), {})
	var first: Array = spots.get("idle", [[]])[0]
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var nodes: Array[Sprite2D] = []
	for n in first.size():
		var halo := Sprite2D.new()
		halo.texture = EYE_GLOW
		halo.material = add
		halo.modulate = look.color.lightened(0.25)
		halo.scale = Vector2.ONE * float(spots.get("r", 4)) * 7.0 / EYE_GLOW.get_width()
		var core := Sprite2D.new()
		core.texture = EYE_GLOW
		core.material = add
		core.scale = Vector2.ONE * 0.45
		halo.add_child(core)
		spr.add_child(halo)
		var blink := halo.create_tween().set_loops()
		blink.tween_property(halo, "self_modulate:a", 0.65, randf_range(0.25, 0.45))
		blink.tween_property(halo, "self_modulate:a", 1.0, randf_range(0.25, 0.45))
		nodes.append(halo)
	f.eye_nodes = nodes
	f.eye_spots = spots
	spr.frame_changed.connect(_place_eyes.bind(i))
	spr.animation_changed.connect(_place_eyes.bind(i))
	_place_eyes(i)


func _place_eyes(i: int) -> void:
	var f: Dictionary = foes[i]
	var spr: AnimatedSprite2D = f.sprite
	var frames: Array = f.eye_spots.get(String(spr.animation), [])
	var spots: Array = frames[spr.frame] if spr.frame < frames.size() else []
	var tex := spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
	for n in f.eye_nodes.size():
		var eye: Sprite2D = f.eye_nodes[n]
		eye.visible = n < spots.size() and f.hp > 0 and tex != null
		if eye.visible:
			# Frames are centred and lifted by half their height so they stand on their spot.
			eye.position = Vector2(spots[n][0] - tex.get_width() / 2.0, spots[n][1] - tex.get_height())


## A boss throws its projectile at each target before the hit lands.
func _throw(i: int, targets: Array) -> void:
	var look: Dictionary = RAGE_LOOK.get(foes[i].data.id, {})
	if look.is_empty() or not ResourceLoader.exists(SHOT_PATH % look.shot):
		return
	var from := _enemy_center(i)
	var tex: Texture2D = load(SHOT_PATH % look.shot)
	var last: Tween
	for id: StringName in targets:
		var to := _center_of(id)
		if not to.is_finite() or not from.is_finite():
			continue
		var shot := Sprite2D.new()
		shot.texture = tex
		shot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		shot.scale = Vector2.ONE * SHOT_SIZE / tex.get_width()
		shot.position = from
		shot.rotation = (to - from).angle() - look.aim
		%Stage.add_child(shot)
		var lift: float = SHOT_ARC if look.arc else 0.0
		last = create_tween()
		last.tween_method(func(k: float) -> void: shot.position = from.lerp(to, k) + Vector2(0, -4.0 * lift * k * (1.0 - k)), 0.0, 1.0, SHOT_TIME)
		last.tween_callback(shot.queue_free)
	if last:
		await last.finished


func _enemy_center(i: int) -> Vector2:
	var spr: AnimatedSprite2D = foes[i].sprite
	var tex := spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
	return spr.position + Vector2(0, -tex.get_height() * spr.scale.y * 0.5)


func _play_fx(id: StringName, at: Vector2) -> void:
	var path := FX_PATH % id
	if id == &"" or not at.is_finite() or not ResourceLoader.exists(path):
		return
	var sf: SpriteFrames = load(path)
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = sf
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex := sf.get_frame_texture(&"default", 0)
	var k := FX_SIZE / maxf(tex.get_width(), tex.get_height())
	fx.scale = Vector2(k, k)
	fx.position = at
	%Stage.add_child(fx)
	fx.animation_finished.connect(fx.queue_free)
	fx.play(&"default")


func _flash(node: CanvasItem) -> void:
	var t := create_tween()
	t.tween_property(node, "self_modulate", Color(1, 0.4, 0.4), 0.08)
	t.tween_property(node, "self_modulate", Color.WHITE, 0.15)
