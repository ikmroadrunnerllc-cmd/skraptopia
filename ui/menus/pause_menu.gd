extends Control

const COMMANDS: Array[String] = ["Items", "Skills", "Equip", "Status", "Notebook", "Quests", "Settings", "Restart", "Close"]
enum Cmd { ITEMS, SKILLS, EQUIP, STATUS, NOTEBOOK, QUESTS, SETTINGS, RESTART, CLOSE, BOSS_RUSH }
const FRAMES_PATH := "res://assets/characters/party/%s/%s_frames.tres"
const SLOT_NAMES := {&"weapon": "Weapon", &"head": "Head", &"body": "Body", &"feet": "Feet", &"acc1": "Acc 1", &"acc2": "Acc 2"}
const SLOT_ICONS := {
	&"weapon": "res://assets/ui/ninja_adventure/Skill Icon/Items & Weapon/KunaiDisabled.png",
	&"head": "res://assets/ui/ninja_adventure/Skill Icon/Items & Weapon/HelmetDisabled.png",
	&"body": "res://assets/ui/ninja_adventure/Skill Icon/Items & Weapon/ArmorDisabled.png",
	&"feet": "res://assets/ui/ninja_adventure/Skill Icon/Items & Weapon/BootDisabled.png",
	&"acc1": "res://assets/ui/ninja_adventure/Skill Icon/Items & Weapon/RingDisabled.png",
	&"acc2": "res://assets/ui/ninja_adventure/Skill Icon/Items & Weapon/AmuletDisabled.png",
}
const COMPARE := [["attack", "ATK"], ["defense", "DEF"], ["speed", "SPD"], ["max_hp", "HP"], ["max_mp", "MP"]]
const UP_COLOR := "#7ee08a"
const DOWN_COLOR := "#ff7a7a"
const ICON_SIZE := 16
## Seconds the Controls page waits for a controller button before keeping the old one.
const PAD_WAIT := 3.0

@onready var _list: ChoiceList = %MenuList
@onready var _info_panel: PanelContainer = %InfoPanel
@onready var _info: Label = %InfoText
@onready var _party_list: VBoxContainer = %PartyList
@onready var _menu_panel: PanelContainer = %MenuPanel
@onready var _equip_view: VBoxContainer = %EquipView
@onready var _equip_header: RichTextLabel = %EquipHeader
@onready var _slot_list: ChoiceList = %SlotList
@onready var _gear_list: ChoiceList = %GearList
@onready var _equip_footer: Label = %EquipFooter

var _open: bool = false
var _in_submenu: bool = false
var _mode: String = ""
var _bag: Array[StringName] = []
var _pick: StringName = &""
var _monsters: Array[StringName] = []
var _last_command: int = 0
var _hero: int = 0
var _slot: int = 0
var _choices: Array[StringName] = []
## Controls page: the row waiting for a new key or button (-1 when not waiting), and which of the two.
var _capture_row: int = -1
var _capture_kind: String = ""
var _capture_left: float = 0.0


func _ready() -> void:
	hide()
	_list.chosen.connect(_on_chosen)
	_slot_list.chosen.connect(_on_slot_chosen)
	_gear_list.chosen.connect(_on_gear_chosen)


func is_open() -> bool:
	return _open


func _process(delta: float) -> void:
	if _open:
		%TimeLabel.text = "Time %s" % GameState.play_time_text()
	if _capture_row >= 0 and _capture_kind == "pad":
		_capture_left -= delta
		if _capture_left <= 0.0:
			_end_capture()


func _input(event: InputEvent) -> void:
	if _capture_row >= 0:
		_capture(event)
		return
	if not _open or _mode != "equip_slot" or event.is_echo():
		return
	var step := 0
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ControllerLeftMovement") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_LEFT_SHOULDER):
		step = -1
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("ControllerRightMovement") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_RIGHT_SHOULDER):
		step = 1
	if step != 0:
		get_viewport().set_input_as_handled()
		_hero = (_hero + step + GameState.party.size()) % GameState.party.size()
		_show_slots(_slot)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if not _open:
		if event.is_action_pressed("menu") and _can_open():
			get_viewport().set_input_as_handled()
			_open_menu()
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		if _mode == "equip_gear":
			_show_slots(_slot)
		elif _in_submenu:
			_back_to_list()
		else:
			_close_menu()


func _can_open() -> bool:
	return not GameState.is_locked() and get_tree().get_first_node_in_group("player") != null


func _open_menu() -> void:
	_open = true
	GameState.lock(&"menu")
	show()
	_back_to_list()


func _show_left(which: Control) -> void:
	for c: Control in [_party_list, _info, _equip_view]:
		c.visible = c == which


func _back_to_list() -> void:
	_in_submenu = false
	_mode = ""
	_menu_panel.show()
	_menu_panel.modulate = Color.WHITE
	_refresh_party()
	_refresh_bar()
	_show_left(_party_list)
	_list.set_choices(_commands())
	(_list.get_child(_last_command) as Button).grab_focus()


## The Boss Rush row shows up at the bottom once all four bosses are beaten.
func _commands() -> Array[String]:
	var out := COMMANDS.duplicate()
	if GameState.rush_unlocked():
		out.append("Boss Rush")
	return out


func _close_menu() -> void:
	_open = false
	_list.disarm()
	hide()
	await get_tree().create_timer(0.15).timeout
	if not _open:
		GameState.unlock(&"menu")


func _refresh_bar() -> void:
	%PlaceLabel.text = GameState.place_name()
	%TimeLabel.text = "Time %s" % GameState.play_time_text()
	%ButtonsLabel.text = "Buttons %d" % GameState.buttons


func _face(id: StringName) -> Texture2D:
	var sf: SpriteFrames = load(FRAMES_PATH % [id, id])
	var tex: AtlasTexture = sf.get_frame_texture(&"Walking_Down", 0)
	var r := tex.region
	var side := minf(r.size.x, 20.0)
	var out := AtlasTexture.new()
	out.atlas = tex.atlas
	out.region = Rect2(r.position.x + (r.size.x - side) / 2.0, r.position.y + (2.0 if r.size.y > r.size.x else 0.0), side, side)
	return out


func _refresh_party() -> void:
	for c in _party_list.get_children():
		_party_list.remove_child(c)
		c.queue_free()
	for id in GameState.party:
		var m := GameState.member(id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var face := TextureRect.new()
		face.texture = _face(id)
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(40, 40)
		row.add_child(face)
		var name_label := Label.new()
		name_label.text = "%s\nLv %d" % [m.display_name, GameState.level]
		name_label.custom_minimum_size.x = 96
		row.add_child(name_label)
		var bars := VBoxContainer.new()
		bars.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bars.add_theme_constant_override("separation", 0)
		for pair in [["HP", &"HPBar", GameState.get_hp(id), m.max_hp], ["MP", &"MPBar", GameState.get_mp(id), m.max_mp]]:
			var bar := StatBar.new()
			bar.label_text = pair[0]
			bar.bar_variation = pair[1]
			bars.add_child(bar)
			bar.set_values(pair[2], pair[3])
		row.add_child(bars)
		_party_list.add_child(row)


func _focus_hooks(list: ChoiceList, callback: Callable) -> void:
	for i in list.get_child_count():
		var b := list.get_child(i) as Button
		b.focus_entered.connect(callback.bind(i))


func _sub_page(mode: String) -> void:
	_in_submenu = true
	_mode = mode
	_menu_panel.modulate = Color(0.6, 0.6, 0.6)


func _on_chosen(index: int) -> void:
	match _mode:
		"restart":
			if index == 0:
				_restart()
			else:
				_back_to_list()
			return
		"rush":
			if index == 0:
				await _close_menu()
				SceneManager.start_rush()
			else:
				_back_to_list()
			return
		"notebook":
			if index >= _monsters.size():
				_back_to_list()
			else:
				_info.text = _page_text(GameState.atlas[_monsters[index]])
				_list.set_choices(_notebook_names())
				(_list.get_child(index) as Button).grab_focus()
			return
		"bag":
			if index >= _bag.size():
				_back_to_list()
				return
			_pick = _bag[index]
			_show_targets()
			return
		"target":
			if index < GameState.party.size():
				var text := GameState.use_item(_pick, GameState.party[index])
				_show_bag()
				_info.text = text
			else:
				_show_bag()
			return
		"settings":
			if index == 0:
				# Each press turns the sound down a step; from off it goes back to full.
				GameState.set_sound_volume(100 if GameState.sound_volume == 0 else GameState.sound_volume - 25)
			elif index == 1:
				GameState.set_show_party_in_battle(not GameState.show_party_in_battle)
			elif index == 2:
				GameState.SetFullscreen(not GameState.IsFullscreen())
			elif index == 3:
				_show_controls()
				return
			else:
				_back_to_list()
				return
			_list.set_choices(_settings_items())
			(_list.get_child(index) as Button).grab_focus()
			return
		"controls":
			if index < Controls.ROWS.size():
				_start_capture(index, "key")
			elif index == Controls.ROWS.size():
				GameState.set_controls({})
				_show_controls(index)
				_info.text = "All controls are back to the defaults."
			else:
				_open_settings(2)
			return
	_last_command = index
	match index:
		Cmd.ITEMS:
			_show_bag()
		Cmd.SKILLS:
			_show_info(_skills_text())
		Cmd.EQUIP:
			_hero = 0
			_show_slots(0)
		Cmd.STATUS:
			_show_info(_status_text())
		Cmd.NOTEBOOK:
			_show_notebook()
		Cmd.QUESTS:
			_show_info(_quest_text())
		Cmd.SETTINGS:
			_open_settings()
		Cmd.RESTART:
			_sub_page("restart")
			_menu_panel.modulate = Color.WHITE
			_info.text = "Are you sure? Anything since your last shrine save will be lost." if GameState.has_save() else "Are you sure? There is no save yet, so the game starts over."
			_show_left(_info)
			_list.set_choices(["Yes", "No"])
			_list.focus_first()
		Cmd.CLOSE:
			_close_menu()
		Cmd.BOSS_RUSH:
			_sub_page("rush")
			_menu_panel.modulate = Color.WHITE
			_info.text = "Boss Rush: the Giant Pipe Spider, Giant Magma Sludge, Giant Mecha Orc Knight and Zephyrion, back to back, and every one of them overpowered.\n\nHP and MP refill after the second boss. Losing costs nothing.\n\nStart the Boss Rush?"
			_show_left(_info)
			_list.set_choices(["Yes", "No"])
			_list.focus_first()


func _open_settings(focus := 0) -> void:
	_sub_page("settings")
	_menu_panel.modulate = Color.WHITE
	_info.text = "Sound: press to turn the volume down a step (100%, 75%, 50%, 25%, off).\n\nParty in battle: show the heroes on the battlefield, or only their cards.\n\nFullscreen: fill the whole screen, or play in a window.\n\nControls: change the keys and controller buttons."
	_show_left(_info)
	_list.set_choices(_settings_items())
	(_list.get_child(focus) as Button).grab_focus()


func _settings_items() -> Array[String]:
	return [
		"Sound: %s" % ("Off" if GameState.sound_volume == 0 else "%d%%" % GameState.sound_volume),
		"Party in battle: %s" % ("On" if GameState.show_party_in_battle else "Off"),
		"Fullscreen: %s" % ("On" if GameState.IsFullscreen() else "Off"),
		"Controls",
		"Back",
	]


func _show_controls(focus := 0) -> void:
	_sub_page("controls")
	_menu_panel.modulate = Color.WHITE
	if _capture_row < 0:
		_info.text = "Pick an action, then press its new key, then its new controller button (or wait to keep the old one).\n\nA key that's already used swaps with the other action."
	_show_left(_info)
	_list.set_choices(_controls_items())
	(_list.get_child(focus) as Button).grab_focus()


func _controls_items() -> Array[String]:
	var items: Array[String] = []
	for i in Controls.ROWS.size():
		items.append("%s: %s / %s" % [Controls.ROWS[i][0], Controls.key_name(Controls.value(GameState.controls, i, "key")), Controls.pad_name(Controls.value(GameState.controls, i, "pad"))])
	items.append("Reset to default")
	items.append("Back")
	return items


func _start_capture(row: int, kind: String) -> void:
	_capture_row = row
	_capture_kind = kind
	_capture_left = PAD_WAIT
	_info.text = ("Press a key for %s..." if kind == "key" else "Press a controller button for %s...\n\n(Wait a moment to keep the old one.)") % Controls.ROWS[row][0]


## Takes the next key (then button) press as the new binding for the waiting row.
func _capture(event: InputEvent) -> void:
	if event.is_echo() or not event.is_pressed():
		return
	var code := -1
	if _capture_kind == "key" and event is InputEventKey:
		code = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	elif _capture_kind == "pad" and event is InputEventJoypadButton:
		code = event.button_index
	if code < 0:
		return
	get_viewport().set_input_as_handled()
	GameState.set_controls(Controls.rebind(GameState.controls, _capture_row, _capture_kind, code))
	if _capture_kind == "key":
		_start_capture(_capture_row, "pad")
		_list.set_choices(_controls_items())
	else:
		_end_capture()


func _end_capture() -> void:
	var row := _capture_row
	_capture_row = -1
	_show_controls(row)


func _show_bag() -> void:
	_sub_page("bag")
	_menu_panel.modulate = Color.WHITE
	_bag.clear()
	var names: Array[String] = []
	for i in GameState.ITEMS:
		if GameState.inventory.get(i.id, 0) > 0:
			_bag.append(i.id)
			names.append("%s  x%d" % [i.display_name, GameState.inventory[i.id]])
	names.append("Back")
	var keys: Array[String] = []
	for k in GameState.key_items:
		keys.append("%s: %s" % [GameState.KEY_ITEMS[k][0], GameState.KEY_ITEMS[k][1]])
	var bag_text := "%s\n\nKey items\n%s" % ["Pick an item to use it." if not _bag.is_empty() else "The bag is empty.", "\n".join(PackedStringArray(keys)) if not keys.is_empty() else "None yet."]
	_info.text = bag_text
	_show_left(_info)
	_list.set_choices(names)
	_focus_hooks(_list, func(i: int) -> void:
		_info.text = "%s\n%s" % [GameState.item(_bag[i]).display_name, GameState.item(_bag[i]).description] if i < _bag.size() else bag_text)
	for n in _bag.size():
		(_list.get_child(n) as Button).icon = GameState.item(_bag[n]).icon
		(_list.get_child(n) as Button).expand_icon = false
	_list.focus_first()


func _show_targets() -> void:
	_mode = "target"
	var names: Array[String] = []
	for id in GameState.party:
		var m := GameState.member(id)
		names.append("%s  %d/%d HP" % [m.display_name, GameState.get_hp(id), m.max_hp])
	names.append("Back")
	_info.text = "%s\n%s\n\nUse it on who?" % [GameState.item(_pick).display_name, GameState.item(_pick).description]
	_list.set_choices(names)
	_list.focus_first()


func _restart() -> void:
	await _close_menu()
	var spot := GameState.load_game()
	if spot.is_empty():
		SceneManager.change_to("res://ui/title/title_screen.tscn")
	else:
		SceneManager.change_to(spot.scene, "", spot.position)


func _show_info(text: String) -> void:
	_sub_page("info")
	_info.text = text
	_show_left(_info)
	_list.set_choices(_commands())
	_list.disarm()
	(_list.get_child(_last_command) as Button).grab_focus()


func _skills_text() -> String:
	var out := ""
	for id in GameState.party:
		var skills := GameState.skills_for(id)
		var names: Array[String] = []
		for s in skills:
			names.append("%s (%d MP)" % [s.display_name, maxi(0, s.mp_cost - (1 if GameState.full_set(id) == &"felt_wizard" else 0))])
		var locked: Array[String] = []
		for s in GameState.SKILLS:
			if s.user == id and s.unlock_level > GameState.level:
				locked.append("Lv %d: ???" % s.unlock_level)
		var next := "" if locked.is_empty() else "\nComing up: %s" % ", ".join(PackedStringArray(locked))
		out += "%s\n%s%s\n\n" % [GameState.member(id).display_name, ", ".join(PackedStringArray(names)) if not names.is_empty() else "No skills yet.", next]
	return ("Leveling up teaches new skills. Demari's skills are drawn: in battle, pick Skills and copy a shape on the page.\n\n" + out).strip_edges()


func _status_text() -> String:
	var out := ""
	for id in GameState.party:
		var m := GameState.member(id)
		var set_id := GameState.full_set(id)
		var bonus: String = "  Set: %s" % GameState.SET_BONUS[set_id].text if set_id != &"" else ""
		out += "%s  HP %d/%d  MP %d/%d\nATK %d  DEF %d  SPD %d%s\n\n" % [m.display_name, GameState.get_hp(id), m.max_hp, GameState.get_mp(id), m.max_mp, m.attack, m.defense, m.speed, bonus]
	out += "Level %d   EXP %d   Next %d" % [GameState.level, GameState.exp, GameState.exp_to_next()]
	if GameState.has_flag(&"boss_rush_champion"):
		out += "\nTitle: Boss Rush Champion"
	return out


func _quest_text() -> String:
	var quests := QuestManager.get_known_quests()
	if quests.is_empty():
		return "No quests yet.\n\nTalk to the villagers."
	var out := ""
	for q in quests:
		var state := QuestManager.get_state(q.id)
		var status := "%s %d/%d" % ["Found" if not q.required_flags.is_empty() else "Defeated", QuestManager.get_progress(q.id), q.required_count]
		if state == QuestManager.State.READY_TO_TURN_IN:
			status = "Return to the quest giver"
		elif state == QuestManager.State.COMPLETED:
			status = "Complete"
			if q.id == &"three_blocks" and not GameState.has_flag(&"alley_open"):
				status += "\nNext: open the back alley in Block Town."
		out += "%s\n%s\n%s\n\n" % [q.title, q.description, status]
	var step := SceneManager.lair_step()
	if step != "":
		out += "Zephyrion's Lair\n%s\n\n" % step
	return out.strip_edges()


func _notebook_names() -> Array[String]:
	var names: Array[String] = []
	for id in _monsters:
		names.append(GameState.atlas[id].data.display_name)
	names.append("Back")
	return names


func _show_notebook() -> void:
	if not GameState.has_flag(&"notebook"):
		_show_info("You don't have a notebook yet.")
		return
	_sub_page("notebook")
	_menu_panel.modulate = Color.WHITE
	_monsters.assign(GameState.atlas.keys())
	_info.text = "Monsters met: %d\n\nPick one to read its page." % _monsters.size() if not _monsters.is_empty() else "No monsters yet.\n\nPages fill in as you meet them."
	_show_left(_info)
	_list.set_choices(_notebook_names())
	_list.focus_first()


func _page_text(entry: Dictionary) -> String:
	var e: EnemyData = entry.data
	var full: bool = entry.defeated > 0
	var lines: Array[String] = [e.display_name, e.description, "", "Defeated: %d" % entry.defeated]
	lines.append("HP %d  ATK %d  DEF %d  SPD %d" % [e.max_hp, e.attack, e.defense, e.speed] if full else "Stats: ???  (beat one to learn more)")
	var drops: Array[String] = []
	for id: StringName in e.drops:
		if full or id in entry.drops:
			drops.append(GameState.item(id).display_name)
		else:
			drops.append("???")
	lines.append("Drops: %s" % (", ".join(PackedStringArray(drops)) if not drops.is_empty() else "nothing"))
	return "\n".join(PackedStringArray(lines))


func _who() -> StringName:
	return GameState.party[_hero]


func _worn(slot: StringName) -> EquipmentData:
	return GameState.equipment(GameState.equipped.get(_who(), {}).get(slot, &""))


func _show_slots(focus: int) -> void:
	_in_submenu = true
	_mode = "equip_slot"
	_menu_panel.hide()
	_show_left(_equip_view)
	var names: Array[String] = []
	for slot: StringName in GameState.EQUIP_SLOTS:
		var e := _worn(slot)
		names.append("%s: %s" % [SLOT_NAMES[slot], e.display_name if e else "-"])
	_slot_list.set_choices(names)
	for i in GameState.EQUIP_SLOTS.size():
		var slot: StringName = GameState.EQUIP_SLOTS[i]
		var e := _worn(slot)
		_set_icon(_slot_list.get_child(i) as Button, e.icon if e else load(SLOT_ICONS[slot]), e.tint if e else Color(1, 1, 1, 0.5))
	_focus_hooks(_slot_list, _preview_slot)
	_gear_list.set_choices([])
	_gear_list.disarm()
	(_slot_list.get_child(focus) as Button).grab_focus()
	_preview_slot(focus)


func _set_icon(b: Button, tex: Texture2D, tint: Color) -> void:
	if tex == null:
		return
	var img := tex.get_image()
	img.resize(ICON_SIZE, ICON_SIZE, Image.INTERPOLATE_NEAREST)
	b.icon = ImageTexture.create_from_image(img)
	b.add_theme_color_override("icon_normal_color", tint)
	b.add_theme_color_override("icon_focus_color", tint)
	b.add_theme_color_override("icon_hover_color", tint)


func _fitting(slot: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for e in GameState.CATALOG.items:
		if GameState.gear_bag.get(e.id, 0) > 0 and e.fits(_who()) and e.slot == GameState.slot_kind(slot):
			out.append(e.id)
	return out


func _preview_slot(index: int) -> void:
	_slot = index
	var slot: StringName = GameState.EQUIP_SLOTS[index]
	var fit := _fitting(slot)
	var lines: Array[String] = []
	for id in fit:
		lines.append("%s  x%d" % [GameState.equipment(id).display_name, GameState.gear_bag[id]])
	if lines.is_empty():
		lines.push_back("Nothing to equip")
		_gear_list.set_choices(lines, [0])
	else:
		_gear_list.set_choices(lines)
	_gear_list.disarm()
	for b in _gear_list.get_children():
		(b as Button).focus_mode = Control.FOCUS_NONE
	for n in fit.size():
		var e := GameState.equipment(fit[n])
		_set_icon(_gear_list.get_child(n) as Button, e.icon, e.tint)
	_equip_header.text = _header_text({})
	var worn := _worn(slot)
	_equip_footer.text = _footer_text(worn)


func _on_slot_chosen(index: int) -> void:
	_slot = index
	var slot: StringName = GameState.EQUIP_SLOTS[index]
	_choices = _fitting(slot)
	var lines: Array[String] = []
	for id in _choices:
		lines.append("%s  x%d" % [GameState.equipment(id).display_name, GameState.gear_bag[id]])
	if _worn(slot):
		lines.append("Remove")
	lines.append("Back")
	_mode = "equip_gear"
	_slot_list.disarm()
	_gear_list.set_choices(lines)
	for n in _choices.size():
		var e := GameState.equipment(_choices[n])
		_set_icon(_gear_list.get_child(n) as Button, e.icon, e.tint)
	_focus_hooks(_gear_list, _preview_gear)
	_gear_list.focus_first()
	_preview_gear(0)


func _preview_gear(index: int) -> void:
	var slot: StringName = GameState.EQUIP_SLOTS[_slot]
	if index < _choices.size():
		var e := GameState.equipment(_choices[index])
		_equip_header.text = _header_text(_stats_with(slot, e))
		_equip_footer.text = _footer_text(e)
	elif index == _choices.size() and _worn(slot):
		_equip_header.text = _header_text(_stats_with(slot, null))
		_equip_footer.text = "Take it off."
	else:
		_equip_header.text = _header_text({})
		_equip_footer.text = ""


func _on_gear_chosen(index: int) -> void:
	var slot: StringName = GameState.EQUIP_SLOTS[_slot]
	if index < _choices.size():
		GameState.equip(_who(), slot, _choices[index])
		_sfx("ui/use_item")
	elif index == _choices.size() and _worn(slot):
		GameState.unequip(_who(), slot)
	_show_slots(_slot)


func _sfx(id: String) -> void:
	var path := "res://assets/audio/game/sfx/%s.wav" % id
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _stats_with(slot: StringName, piece: EquipmentData) -> Dictionary:
	var worn: Dictionary = GameState.equipped.get(_who(), {}).duplicate()
	if piece:
		worn[slot] = piece.id
	else:
		worn.erase(slot)
	return GameState.stats_with(_who(), worn)


func _header_text(after: Dictionary) -> String:
	var m := GameState.member(_who())
	var parts: Array[String] = []
	for pair in COMPARE:
		var now: int = m.get(pair[0])
		var text := "%s %d" % [pair[1], now]
		if after.has(pair[0]) and after[pair[0]] != now:
			var up: bool = after[pair[0]] > now
			text += " [color=%s]%s%d[/color]" % [UP_COLOR if up else DOWN_COLOR, "▲" if up else "▼", after[pair[0]]]
		parts.append(text)
	var arrows := "<  %s  >" % m.display_name if GameState.party.size() > 1 else m.display_name
	return "%s    %s" % [arrows, "   ".join(PackedStringArray(parts))]


func _footer_text(e: EquipmentData) -> String:
	var lines: Array[String] = []
	if e:
		lines.append(e.description)
	var counts := {}
	for g in GameState.gear_on(_who()):
		if g.set_id != &"":
			counts[g.set_id] = counts.get(g.set_id, 0) + 1
	for id: StringName in counts:
		var label := String(id).capitalize()
		lines.append("Set: %s %d/3 (%s)%s" % [label, counts[id], GameState.SET_BONUS[id].text, "  complete!" if counts[id] >= 3 else ""])
	return "\n".join(PackedStringArray(lines))
