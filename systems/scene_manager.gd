extends CanvasLayer

const BATTLE_SCENE := "res://Scenes/battle/battle.tscn"
const VILLAGE_SCENE := "res://Scenes/main.tscn"

var busy: bool = false
var _fade: ColorRect
var _arrow: Polygon2D
var _banner: Label

## The lair rooms: a Casimir hint the first time in, then a glowing arrow over where to go next.
const LAIR_HINTS := {
	"ScrapPath": "This tunnel goes on and on. Follow the lamps to the next room!",
	"BlockHub": "",
	"WingA": "Slide the block onto the goal. Ice won't let it stop halfway!",
	"WingB": "Hot floor, same trick. Slide it home.",
	"WingC": "Last wing. Let's show off a little.",
	"FinalRoom": "",
}


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)
	_banner = Label.new()
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.position = Vector2(-160, 24)
	_banner.size = Vector2(320, 24)
	_banner.add_theme_color_override("font_color", Color(1, 0.86, 0.5))
	_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	_banner.add_theme_constant_override("outline_size", 6)
	_banner.add_theme_font_size_override("font_size", 18)
	_banner.modulate.a = 0.0
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner)
	GameState.flag_set.connect(func(_id: StringName) -> void: _point_arrow())


const TEST_BOSSES := {
	KEY_F1: ["iron_jaws", 49, 36],
	KEY_F2: ["kilnoxx", 73, 50],
	KEY_F3: ["captain_crackjack", 58, 40],
	KEY_F4: ["zephyrion", 41, 24],
	KEY_F7: ["mecha_orc_knight", 0, 0],
}
const TEST_MONSTERS: Array[String] = [
	"clay_sludge", "pipe_spider", "paper_dactyl", "mecha_orc_knight", "mecha_orc_lancer",
	"magma_sludge", "frost_spider", "ink_dactyl", "gold_orc_knight",
]


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event is InputEventKey or not event.pressed or event.echo:
		return
	if GameState.is_locked() or get_tree().get_first_node_in_group("player") == null:
		return
	var key: Key = event.keycode
	if TEST_BOSSES.has(key) or key == KEY_F6:
		var test: Array = TEST_BOSSES.get(key, ["", 0, 0])
		_set_test_stats(test[1], test[2])
		GameState.restore_party()
	if TEST_BOSSES.has(key):
		var id: String = TEST_BOSSES[key][0]
		start_battle(load("res://data/enemies/%s.tres" % id), "test_" + id)
	elif key == KEY_F6:
		var group: Array = []
		for i in randi_range(1, 3):
			group.append(load("res://data/enemies/%s.tres" % TEST_MONSTERS.pick_random()))
		start_battle(group, "test_group")
	elif key == KEY_F8:
		for e in GameState.CATALOG.items:
			GameState.give_gear(e.id, 2 if e.slot == "accessory" else 1)
	else:
		return
	get_viewport().set_input_as_handled()


func _set_test_stats(attack: int, defense: int) -> void:
	GameState.refresh_stats()
	if attack <= 0:
		return
	for id in GameState.party:
		GameState.member(id).attack = attack
		GameState.member(id).defense = defense


func change_to(scene_path: String, spawn: String = "", position: Variant = null) -> void:
	if busy:
		return
	busy = true
	GameState.lock(&"transition")
	Dialogue.abort()
	await _fade_to(1.0)
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await get_tree().process_frame
	_place_player(spawn, position)
	await _fade_to(0.0)
	busy = false
	GameState.unlock(&"transition")
	_lair_guide()


## In a lair room: the room's name, the first-visit hint and the arrow.
func _lair_guide() -> void:
	var scene := get_tree().current_scene
	if scene == null or not LAIR_HINTS.has(String(scene.name)):
		return
	_banner.text = GameState.place_name()
	var t := create_tween()
	t.tween_property(_banner, "modulate:a", 1.0, 0.4)
	t.tween_interval(1.8)
	t.tween_property(_banner, "modulate:a", 0.0, 0.6)
	_point_arrow()
	var seen := StringName("hint_" + String(scene.name).to_snake_case())
	if GameState.has_flag(seen) or LAIR_HINTS[String(scene.name)] == "":
		return
	await get_tree().create_timer(0.6).timeout
	while busy or GameState.is_locked():
		await get_tree().process_frame
	if get_tree().current_scene != scene:
		return
	GameState.set_flag(seen)
	GameState.lock(&"cutscene")
	var d := DialogueData.new()
	d.speaker = "Casimir"
	d.lines.append(LAIR_HINTS[String(scene.name)])
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame
	GameState.unlock(&"cutscene")


## Which node the arrow floats over in each lair room, by progress.
func _lair_target(room: String) -> String:
	match room:
		"ScrapPath":
			return "ExitHub"
		"BlockHub":
			for k in "abc":
				if GameState.has_flag(StringName("wing_%s_done" % k)):
					continue
				return ("ExitWing" if GameState.has_flag(StringName("socket_" + k)) else "Socket") + k.to_upper()
			return "ExitFinal"
		"WingA", "WingB", "WingC":
			return "ExitHub" if GameState.has_flag(StringName("chest_wing_" + room.right(1).to_lower())) else "Chest"
		"FinalRoom":
			return "ExitDen" if GameState.has_flag(&"den_open") else "DoorCenter"
	return ""


func _point_arrow() -> void:
	var scene := get_tree().current_scene
	if scene == null or not LAIR_HINTS.has(String(scene.name)):
		return
	var target := scene.get_node_or_null(_lair_target(String(scene.name))) as CanvasItem
	if _arrow == null or not is_instance_valid(_arrow) or _arrow.get_parent() != scene:
		_arrow = Polygon2D.new()
		_arrow.name = "GuideArrow"
		_arrow.polygon = PackedVector2Array([Vector2(-7, -10), Vector2(7, -10), Vector2(0, 0)])
		_arrow.color = Color(1, 0.86, 0.35)
		_arrow.z_index = 20
		scene.add_child(_arrow)
		var bob := _arrow.create_tween().set_loops()
		bob.tween_property(_arrow, "offset:y", -5.0, 0.4)
		bob.tween_property(_arrow, "offset:y", 0.0, 0.4)
	_arrow.visible = target != null
	if target == null:
		return
	# Exits sit on the room's edge: float the arrow a little inside the room.
	var at: Vector2 = target.global_position if target is Node2D else (target as Control).global_position + (target as Control).size / 2.0
	var limits: Variant = scene.get_meta("camera_limits", null)
	var middle: Vector2 = (limits as Rect2i).get_center() if limits is Rect2i else at
	_arrow.global_position = at + (middle - at).normalized() * 28.0 + Vector2(0, -12)


## The quest log's step for the lair (empty outside it).
func lair_step() -> String:
	if not GameState.has_flag(&"tavern_seen") or GameState.has_flag(&"skrapbook_recovered"):
		return ""
	var sockets := 0
	var wings := 0
	for k in "abc":
		var done := GameState.has_flag(StringName("wing_%s_done" % k))
		sockets += int(done or GameState.has_flag(StringName("socket_" + k)))
		wings += int(done)
	if sockets < 3:
		return "Put the letter blocks into the hub sockets (%d/3)." % sockets
	if wings < 3:
		return "Solve the ice wings (%d/3)." % wings
	if not GameState.has_flag(&"den_open"):
		return "The D door is open! Solve the Letter Vault."
	return "Find Zephyrion in his den."


## `can_run` false makes a story fight that can't be escaped (bosses also block it through their data).
func start_battle(enemies: Variant, encounter_id: String, backdrop: String = "woods", can_run := true) -> void:
	var list: Array = (enemies if enemies is Array else [enemies]).filter(func(e: Variant) -> bool: return e is EnemyData)
	if busy or list.is_empty():
		return
	var scene := get_tree().current_scene
	var player := get_tree().get_first_node_in_group("player") as Node2D
	GameState.pending_battle = {
		"enemies": list,
		"encounter_id": encounter_id,
		"return_scene": scene.scene_file_path,
		"return_position": player.global_position if player else Vector2.ZERO,
		"start_hp": GameState.hp,
		"start_casimir_hp": GameState.casimir_hp,
		"start_asmara_hp": GameState.asmara_hp,
		"backdrop": backdrop,
		"can_run": can_run,
	}
	change_to(BATTLE_SCENE)


## Boss Rush: all four bosses back to back from wherever the menu was opened.
func start_rush() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	GameState.restore_party()
	GameState.rush = {"step": 0, "scene": get_tree().current_scene.scene_file_path, "position": player.global_position if player else Vector2.ZERO}
	_rush_fight()


## Called after each rush win: HP and MP refill halfway, then the next boss.
func next_rush_fight() -> void:
	if GameState.rush.step == GameState.RUSH_BOSSES.size() / 2:
		GameState.restore_party()
	_rush_fight()


func end_rush() -> void:
	GameState.rush = {}
	GameState.restore_party()
	return_from_battle()


## Starts the boss for the current rush step, boosted: more HP, harder hits, faster.
func _rush_fight() -> void:
	var id: StringName = GameState.RUSH_BOSSES[GameState.rush.step]
	var e: EnemyData = load("res://data/enemies/%s.tres" % id).duplicate()
	e.max_hp = roundi(e.max_hp * GameState.RUSH_HP)
	e.attack = roundi(e.attack * GameState.RUSH_ATTACK)
	e.speed += GameState.RUSH_SPEED
	e.exp_reward = 0
	e.buttons_reward = 0
	start_battle(e, "boss_rush", "woods", false)
	GameState.pending_battle.merge({"return_scene": GameState.rush.scene, "return_position": GameState.rush.position, "rush": true}, true)


## Played once, back in the area, after the last of the three blocks is won back.
const ALL_BLOCKS_TALK := [
	["Casimir", "That's all three blocks!"],
	["Demari", "The back alley in Block Town. Let's go!"],
]

## Presentation run: after each story stop, go straight on: castle, Iron Jaws, then the tavern.
const PRESENT_ROUTE := [
	["boss_iron_jaws", "res://Scenes/boss_areas/sunken_cove.tscn"],
]
## Presentation: the two area bosses that are skipped, with their encounter and their drops.
const PRESENT_SKIPPED := [
	["boss_kilnoxx", &"kilnoxx"],
	["boss_captain_crackjack", &"captain_crackjack"],
]
const PRESENTATION_BLOCKS_TALK := [
	["Casimir", "Look who dropped these by the water! The other two blocks!"],
	["Casimir", "Kilnoxx and Captain CrackJack must have heard Iron Jaws lost. They ran off without them!"],
	["Demari", "Then the back alley is open. Let's go!"],
]


func present_next() -> void:
	if not GameState.presenting():
		return
	await get_tree().create_timer(0.6).timeout
	while busy or GameState.is_locked():
		await get_tree().process_frame
	if not GameState.has_flag(&"quest_skrapbook"):
		change_to(GameState.PRESENTATION_START, GameState.PRESENTATION_START_SPAWN)
		return
	for stop: Array in PRESENT_ROUTE:
		if not GameState.is_defeated(stop[0]):
			change_to(stop[1], "Arrive")
			return
	if not GameState.is_defeated(PRESENT_SKIPPED[0][0]):
		await _present_skip_bosses()
	change_to(GameState.PRESENTATION_SCENE, GameState.PRESENTATION_SPAWN)


## Presentation: the other two bosses count as beaten and their blocks and drops are handed over.
func _present_skip_bosses() -> void:
	GameState.lock(&"cutscene")
	for line: Array in PRESENTATION_BLOCKS_TALK:
		var d := DialogueData.new()
		d.speaker = line[0]
		d.lines.append(line[1])
		await Dialogue.play(d)
		while Dialogue.is_active():
			await get_tree().process_frame
	for skip: Array in PRESENT_SKIPPED:
		GameState.mark_defeated(skip[0], skip[1])
		for drop: StringName in GameState.BOSS_DROPS[skip[1]]:
			GameState.give_key_item(drop)
	GameState.set_flag(&"alley_open")
	GameState.unlock(&"cutscene")


func return_from_battle() -> void:
	var b := GameState.pending_battle
	change_to(b.get("return_scene", VILLAGE_SCENE), "", b.get("return_position", null))
	if GameState.has_flag(&"blocks_recovered") and not GameState.has_flag(&"alley_told") and not b.get("rush", false):
		_all_blocks_talk()


func _all_blocks_talk() -> void:
	# Let the area's own after-win scene start (and finish) first.
	await get_tree().create_timer(0.8).timeout
	while busy or GameState.is_locked():
		await get_tree().process_frame
	GameState.set_flag(&"alley_told")
	GameState.lock(&"cutscene")
	for line: Array in ALL_BLOCKS_TALK:
		var d := DialogueData.new()
		d.speaker = line[0]
		d.lines.append(line[1])
		await Dialogue.play(d)
		while Dialogue.is_active():
			await get_tree().process_frame
	GameState.unlock(&"cutscene")


func retry_battle() -> void:
	GameState.set_hp(GameState.pending_battle.get("start_hp", GameState.member(&"demari").max_hp))
	GameState.set_member_hp(&"casimir", GameState.pending_battle.get("start_casimir_hp", GameState.member(&"casimir").max_hp))
	GameState.set_member_hp(&"asmara", GameState.pending_battle.get("start_asmara_hp", GameState.member(&"asmara").max_hp))
	change_to(BATTLE_SCENE)


func _place_player(spawn: String, position: Variant) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	if position is Vector2:
		player.global_position = position
		return
	for marker: Node in get_tree().get_nodes_in_group("spawn"):
		if marker.name == spawn and marker is Node2D:
			player.global_position = (marker as Node2D).global_position
			return


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, 0.25)
	await tween.finished
