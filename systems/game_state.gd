extends Node

signal stats_changed
signal enemy_defeated(enemy_id: StringName)
signal flag_set(id: StringName)
signal gear_received(names: Array[String])

const HERO: CharacterData = preload("res://data/characters/hero.tres")
const CASIMIR: CharacterData = preload("res://data/characters/casimir.tres")
const ASMARA: CharacterData = preload("res://data/characters/asmara.tres")
const SETTINGS_PATH := "user://settings.cfg"
const SAVE_PATH := "user://save.dat"
const SKILLS: Array[SkillData] = [
	preload("res://data/skills/scribble_strike.tres"),
	preload("res://data/skills/patch_up.tres"),
	preload("res://data/skills/eraser_blast.tres"),
	preload("res://data/skills/tin_shield.tres"),
	preload("res://data/skills/march_order.tres"),
	preload("res://data/skills/wind_up_charge.tres"),
	preload("res://data/skills/ink_splash.tres"),
	preload("res://data/skills/lullaby_doodle.tres"),
	preload("res://data/skills/group_patch.tres"),
	preload("res://data/skills/dent_strike.tres"),
	preload("res://data/skills/cannon_volley.tres"),
	preload("res://data/skills/royal_salute.tres"),
	preload("res://data/skills/royal_mend.tres"),
	preload("res://data/skills/spark_wand.tres"),
	preload("res://data/skills/crown_light.tres"),
	preload("res://data/skills/steal.tres"),
	preload("res://data/skills/inspect.tres"),
]
## About 1.6x the old curve, so the party levels up slower.
const EXP_TABLE: Array[int] = [0, 0, 32, 80, 160, 272, 416, 608, 848, 1152, 1520]
const MAX_LEVEL := 10
const ITEMS: Array[ItemData] = [
	preload("res://data/items/glue_stick.tres"),
	preload("res://data/items/juice_box.tres"),
	preload("res://data/items/bandage_tape.tres"),
]
const KEY_ITEMS := {
	&"steel_fang": ["Steel Fang", "The party deals 15% more damage.", "res://assets/ui/kyrise/necklace_03e.png"],
	&"phoenix_feather": ["Phoenix Feather", "Once per battle, revives the first knocked-out ally at half HP.", "res://assets/items/ninja_adventure/Resource/feather.png"],
	&"star_medal": ["Star Medal", "The party takes 15% less damage.", "res://assets/ui/kyrise/necklace_02d.png"],
	&"block_a": ["Block A", "A wooden letter block. The Giant Pipe Spider was guarding it.", "res://assets/items/toys/toyset_32.png"],
	&"block_b": ["Block B", "A wooden letter block, still warm from the kiln.", "res://assets/items/toys/toyset_32.png"],
	&"skrapbook": ["SkrapBook", "A Sacred Item. It keeps its owner's memories safe, and it opened for Demari.", "res://assets/items/ninja_adventure/Object/Book.png"],
	&"needle_badge": ["Needle Badge", "Dropped by the thief. A badge shaped like a sewing needle: Yalboa's mark.", "res://assets/items/lair/needle_badge.png"],
	&"block_c": ["Block C", "A wooden letter block with a parade ribbon tied on.", "res://assets/items/toys/toyset_32.png"],
	&"new_spring": ["New Spring", "A shiny wind-up spring for Bobber. Fresh from the Clay Bank.", "res://assets/items/creek/new_spring.png"],
	&"tin_oil_can": ["Tin Oil Can", "Bobber's oil can, from his old tackle box. Good for rusty springs.", "res://assets/items/ninja_adventure/Object/Gourd.png"],
	&"boss_rush_trophy": ["Boss Rush Trophy", "A gold cup with four little gems. Proof Demari beat all four bosses back to back.", "res://assets/items/boss_rush_trophy.png"],
}
## Boss Rush order (the final boss last) and the encounters that unlock it.
const RUSH_BOSSES: Array[StringName] = [&"iron_jaws", &"kilnoxx", &"captain_crackjack", &"zephyrion"]
const RUSH_HP := 1.5
const RUSH_ATTACK := 1.25
const RUSH_SPEED := 2
## Presentation run: the woods tutorial, the castle theft, then one puzzle and the boss in each area
## (creek bridge > Giant Pipe Spider, Kiln Yard vents > Giant Magma Sludge, parade floats > Giant Mecha Orc Knight), then the Block Town alley puzzle, the tavern,
## the lair (blocks in the wall, all three ice wings) and Zephyrion.
const PRESENTATION_START := "res://Scenes/castle/throne_room.tscn"
const PRESENTATION_START_SPAWN := "FromTown"
const PRESENTATION_SCENE := "res://Scenes/block_town/block_town.tscn"
const PRESENTATION_SPAWN := "FromRoadCarpet"
const PRESENTATION_LEVEL := 8
const PRESENTATION_FLAGS: Array[StringName] = [
	&"alley_told",
	&"bank_dammed", &"clay_boat_docked", &"clay_chain_seen", &"clay_dam_seen",
	&"oil_box_seen", &"oil_pit_drained", &"oil_valve_open", &"spring_found", &"oil_can_found",
	&"kiln_maze_seen", &"kiln_gate_1", &"kiln_gate_2", &"kiln_maze_open", &"pip_yard_seen", &"yard_burned_seen",
	&"yard_crates_down", &"yard_toot",
	&"switch_yard_seen", &"whistle_found",
]
## Shown before the castle scene, so the audience knows where the party and its skills came from.
const PRESENTATION_CATCH_UP: Array[String] = [
	"Presentation: the walk to the castle is skipped.",
	"On the road, Demari and Casimir fought side by side and grew to level 8.",
	"Demari learned to cast skills by drawing them on a notebook page.",
	"Casimir learned his soldier drills: Dent Strike, March Order, Wind-Up Charge and more.",
]
## How each area boss looks on the map: [picture, scale]. Colours come from its enemy data.
const BOSS_LOOKS := {
	&"iron_jaws": [preload("res://assets/characters/clay_enemies/pipe_spider/idle/01.png"), 0.105],
	&"kilnoxx": [preload("res://assets/characters/clay_enemies/clay_sludge/idle/01.png"), 0.1],
	&"captain_crackjack": [preload("res://assets/characters/clay_enemies/mecha_orc_knight/idle/01.png"), 0.11],
}
const BOSS_DROPS := {
	&"iron_jaws": [&"steel_fang", &"block_a"],
	&"kilnoxx": [&"phoenix_feather", &"block_b"],
	&"captain_crackjack": [&"star_medal", &"block_c"],
}
const STATS: Array[String] = ["max_hp", "max_mp", "attack", "defense", "speed"]
const CATALOG: EquipmentCatalog = preload("res://data/equipment/catalog.tres")
## Gear that is no longer in the game: Asmara's (she stays at the castle) and the Sticky Gloves (no more stealing).
const RETIRED_GEAR: Array[StringName] = [&"twig_wand", &"crayon_staff", &"star_scepter", &"felt_wizard_head", &"felt_wizard_body", &"felt_wizard_feet", &"sticky_gloves"]
const FLAG_GEAR := {
	&"bridge_down": [&"ice_blade", &"fishbowl_diver_head", &"fishbowl_diver_body", &"fishbowl_diver_feet"],
	&"kiln_cooled": [&"flame_blade", &"kiln_fired_clay_head", &"kiln_fired_clay_body", &"kiln_fired_clay_feet"],
	&"platform_open": [&"candy_cane_saber", &"parade_captain_head", &"parade_captain_body", &"parade_captain_feet"],
	&"alley_open": [&"royal_guard_head", &"royal_guard_body", &"royal_guard_feet"],
	&"chest_wing_a": [&"vine_sword", &"bounty_hunter_head", &"bounty_hunter_body", &"bounty_hunter_feet"],
	&"chest_wing_b": [&"lightning_sword", &"dragon_scale_head", &"dragon_scale_body", &"dragon_scale_feet"],
	&"chest_wing_c": [&"jeweled_sword"],
	&"skrapbook_recovered": [&"feather_blade"],
	&"lemonade_done": [&"lemon_slice_sword"],
	&"creek_chest": [&"bottle_cap_head"],
}
const PLACES := {
	"res://Scenes/main.tscn": "Toy Box Hamlet",
	"res://Scenes/woods/playroom_woods.tscn": "Playroom Woods",
	"res://Scenes/road_carpet/road_carpet.tscn": "Carpet Road",
	"res://Scenes/block_town/block_town.tscn": "Block Town",
	"res://Scenes/castle/throne_room.tscn": "Throne Room",
	"res://Scenes/boss_areas/clay_bank_creek.tscn": "Clay-Bank Creek",
	"res://Scenes/boss_areas/sunken_cove.tscn": "The Sunken Cove",
	"res://Scenes/boss_areas/clay_bank.tscn": "The Clay Bank",
	"res://Scenes/boss_areas/oil_pit.tscn": "The Oil Pit",
	"res://Scenes/boss_areas/kiln_yard.tscn": "The Kiln Yard",
	"res://Scenes/boss_areas/kiln_heart.tscn": "The Kiln Heart",
	"res://Scenes/boss_areas/parade_line.tscn": "The Parade Line",
	"res://Scenes/junk_lair/scrap_path.tscn": "Scrap Path",
	"res://Scenes/junk_lair/block_hub.tscn": "Block Hub",
	"res://Scenes/junk_lair/wing_a.tscn": "Ice Wing A",
	"res://Scenes/junk_lair/wing_b.tscn": "Ice Wing B",
	"res://Scenes/junk_lair/wing_c.tscn": "Ice Wing C",
	"res://Scenes/junk_lair/final_room.tscn": "Letter Vault",
	"res://Scenes/junk_lair/den.tscn": "Zephyrion's Den",
	"res://Scenes/boss_areas/parade_depot.tscn": "The Parade Depot",
}
const EQUIP_SLOTS: Array[StringName] = [&"weapon", &"head", &"body", &"feet", &"acc1", &"acc2"]
const SET_BONUS := {
	&"cardboard": {"text": "+5 HP", "add": {"max_hp": 5}},
	&"tin_soldier": {"text": "+10% DEF", "mult": {"defense": 0.1}},
	&"felt_wizard": {"text": "Skills cost 1 less MP"},
	&"bottle_cap": {"text": "15% chance to block a hit"},
	&"fishbowl_diver": {"text": "+3 SPD", "add": {"speed": 3}},
	&"kiln_fired_clay": {"text": "Boss specials do half damage"},
	&"parade_captain": {"text": "The party acts first on turn 1"},
	&"royal_guard": {"text": "+4 DEF, +10 HP", "add": {"defense": 4, "max_hp": 10}},
	&"bounty_hunter": {"text": "+25% Buttons and EXP"},
	&"dragon_scale": {"text": "+15% ATK, +10% DEF", "mult": {"attack": 0.15, "defense": 0.1}},
}
const GROWTH: Array[String] = ["hp_growth", "mp_growth", "attack_growth", "defense_growth", "speed_growth"]

## True while a game is being set up off screen, so quest and reward pop-ups stay hidden.
var quiet_setup := false
var party: Array[StringName] = [&"demari", &"casimir", &"asmara"]
var hp: int = HERO.max_hp
var mp: int = HERO.max_mp
var casimir_hp: int = CASIMIR.max_hp
var casimir_mp: int = CASIMIR.max_mp
var asmara_hp: int = ASMARA.max_hp
var asmara_mp: int = ASMARA.max_mp
var exp: int = 0
var level: int = HERO.level
var defeated_encounters: Dictionary = {}
var pending_battle: Dictionary = {}
## While a Boss Rush runs: {"step": fights won so far, "scene", "position"} to come back to. Empty otherwise.
var rush: Dictionary = {}
var _locks: Dictionary = {}
## Overall sound volume in percent (music and effects together).
var sound_volume: int = 100
var show_party_in_battle: bool = true
## Changed control rows from the Controls page (see Controls); empty means all defaults.
var controls: Dictionary = {}
var buttons: int = 0
var inventory: Dictionary = {}
var key_items: Array[StringName] = []
var flags: Dictionary = {}
var atlas: Dictionary = {}
var _base: Dictionary = {}
var equipped: Dictionary = {}
var gear_bag: Dictionary = {}
var _gear_index: Dictionary = {}
var play_time: float = 0.0


func _process(delta: float) -> void:
	if not _locks.has(&"menu"):
		play_time += delta


func place_name() -> String:
	var scene := get_tree().current_scene
	if scene == null:
		return ""
	return PLACES.get(scene.scene_file_path, scene.name.capitalize())


func play_time_text() -> String:
	var t := int(play_time)
	return "%d:%02d" % [t / 3600, (t / 60) % 60]


func _ready() -> void:
	for m: CharacterData in [HERO, CASIMIR, ASMARA]:
		_base[m.id] = STATS.map(func(s: String) -> int: return m.get(s))
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		sound_volume = cfg.get_value("audio", "volume", 100)
		show_party_in_battle = cfg.get_value("battle", "show_party", true)
		controls = cfg.get_value("input", "controls", {})
		Controls.apply(controls)
		if cfg.get_value("display", "fullscreen", false):
			SetFullscreen.call_deferred(true)
	_apply_volume()


func IsFullscreen() -> bool:
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]


## Switch between fullscreen and a window, and remember the choice.
func SetFullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("display", "fullscreen", on)
	cfg.save(SETTINGS_PATH)


func set_sound_volume(percent: int) -> void:
	sound_volume = clampi(percent, 0, 100)
	_apply_volume()
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("audio", "volume", sound_volume)
	cfg.save(SETTINGS_PATH)


func _apply_volume() -> void:
	AudioServer.set_bus_mute(0, sound_volume == 0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(sound_volume, 1) / 100.0))


func set_show_party_in_battle(on: bool) -> void:
	show_party_in_battle = on
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("battle", "show_party", on)
	cfg.save(SETTINGS_PATH)


func set_controls(binds: Dictionary) -> void:
	controls = binds
	Controls.apply(binds)
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("input", "controls", binds)
	cfg.save(SETTINGS_PATH)


func lock(reason: StringName) -> void:
	_locks[reason] = true


func unlock(reason: StringName) -> void:
	_locks.erase(reason)


func is_locked() -> bool:
	return not _locks.is_empty()


func set_hp(value: int) -> void:
	hp = clampi(value, 0, member(&"demari").max_hp)
	stats_changed.emit()


func member(id: StringName) -> CharacterData:
	match id:
		&"casimir":
			return CASIMIR
		&"asmara":
			return ASMARA
	return HERO


func get_hp(id: StringName) -> int:
	match id:
		&"casimir":
			return casimir_hp
		&"asmara":
			return asmara_hp
	return hp


func get_mp(id: StringName) -> int:
	match id:
		&"casimir":
			return casimir_mp
		&"asmara":
			return asmara_mp
	return mp


func set_member_hp(id: StringName, value: int) -> void:
	var v := clampi(value, 0, member(id).max_hp)
	match id:
		&"casimir":
			casimir_hp = v
		&"asmara":
			asmara_hp = v
		_:
			hp = v
	stats_changed.emit()


func set_member_mp(id: StringName, value: int) -> void:
	var v := clampi(value, 0, member(id).max_mp)
	match id:
		&"casimir":
			casimir_mp = v
		&"asmara":
			asmara_mp = v
		_:
			mp = v
	stats_changed.emit()


func skills_for(id: StringName) -> Array[SkillData]:
	var out: Array[SkillData] = []
	for s in SKILLS:
		if s.user == id and s.unlock_level <= level:
			out.append(s)
	return out


func new_game() -> void:
	party = [&"demari"]
	flags.clear()
	atlas.clear()
	defeated_encounters.clear()
	pending_battle = {}
	rush = {}
	inventory.clear()
	key_items.clear()
	equipped.clear()
	gear_bag.clear()
	play_time = 0.0
	buttons = 0
	exp = 0
	set_level(1)
	restore_party()
	set_member_hp(&"casimir", CASIMIR.max_hp)
	set_member_mp(&"casimir", CASIMIR.max_mp)
	set_member_hp(&"asmara", ASMARA.max_hp)
	set_member_mp(&"asmara", ASMARA.max_mp)


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(scene_path: String, at: Vector2) -> bool:
	if presenting():
		return true   # a presentation run never overwrites the real save
	var book := {}
	for id: StringName in atlas:
		var e: Dictionary = atlas[id].duplicate()
		var path := (e["data"] as Resource).resource_path
		e["data"] = path if path.begins_with("res://") and not "::" in path else "res://data/enemies/%s.tres" % id
		book[id] = e
	var data := {
		"scene": scene_path,
		"position": at,
		"party": Array(party),
		"level": level,
		"exp": exp,
		"buttons": buttons,
		"hp": {&"demari": [hp, mp], &"casimir": [casimir_hp, casimir_mp], &"asmara": [asmara_hp, asmara_mp]},
		"inventory": inventory.duplicate(),
		"equipped": equipped.duplicate(true),
		"gear": gear_bag.duplicate(),
		"play_time": play_time,
		"key_items": Array(key_items),
		"flags": flags.keys(),
		"atlas": book,
		"defeated": defeated_encounters.keys(),
		"quests": QuestManager.to_save(),
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_var(data)
	return true


## Restores everything from the save file. Returns where to put the player, or {} if there is no usable save.
func load_game() -> Dictionary:
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var data: Variant = f.get_var()
	if not data is Dictionary or not data.has("scene"):
		return {}
	party.assign(data.party)
	party.erase(&"asmara")   # older saves: she stays at the castle now
	exp = data.exp
	buttons = data.buttons
	inventory = data.inventory.duplicate()
	key_items.assign(data.key_items)
	flags.clear()
	for id: StringName in data.flags:
		flags[id] = true
	atlas.clear()
	for id: StringName in data.atlas:
		var e: Dictionary = data.atlas[id].duplicate()
		if not ResourceLoader.exists(e["data"]):
			continue
		e["data"] = load(e["data"])
		atlas[id] = e
	defeated_encounters.clear()
	for id: String in data.defeated:
		defeated_encounters[id] = 0
	pending_battle = {}
	rush = {}
	equipped = data.get("equipped", {}).duplicate(true)
	gear_bag = data.get("gear", {}).duplicate()
	play_time = data.get("play_time", 0.0)
	set_level(data.level)
	for id: StringName in data.hp:
		set_member_hp(id, data.hp[id][0])
		set_member_mp(id, data.hp[id][1])
	QuestManager.load_save(data.quests)
	stats_changed.emit()
	return {"scene": data.scene, "position": data.position}


func set_flag(id: StringName) -> void:
	if flags.has(id):
		return
	flags[id] = true
	flag_set.emit(id)
	if FLAG_GEAR.has(id):
		var names: Array[String] = []
		for g: StringName in FLAG_GEAR[id]:
			give_gear(g)
			var e := equipment(g)
			var label := e.display_name if e.set_id == &"" else e.display_name.rsplit(" ", true, 1)[0] + " set"
			if label not in names:
				names.append(label)
		gear_received.emit(names)


func has_flag(id: StringName) -> bool:
	return flags.has(id)


## A fresh game cut down to the finale: the three blocks are back and only Zephyrion is left.
func new_presentation() -> void:
	quiet_setup = true
	new_game()
	set_flag(&"presentation")
	set_level(PRESENTATION_LEVEL)
	for id: StringName in PRESENTATION_FLAGS:
		set_flag(id)
	for item: ItemData in ITEMS:
		add_item(item.id, 5)
	add_buttons(400)
	restore_party()
	quiet_setup = false


func presenting() -> bool:
	return flags.has(&"presentation")


func join_party(id: StringName) -> void:
	if id not in party:
		party.append(id)
		set_member_hp(id, member(id).max_hp)
		set_member_mp(id, member(id).max_mp)


## A map sprite of an area boss, feet at the node's position.
func boss_look(id: StringName) -> Sprite2D:
	var look: Array = BOSS_LOOKS[id]
	var spr := Sprite2D.new()
	spr.texture = look[0]
	spr.scale = Vector2.ONE * float(look[1])
	spr.offset.y = -spr.texture.get_height() * 0.5 + 8.0 / float(look[1])
	var e: EnemyData = load("res://data/enemies/%s.tres" % id)
	if e.hue_shift != 0.0:
		var m := ShaderMaterial.new()
		m.shader = preload("res://resources/shaders/palette_shift.gdshader")
		m.set_shader_parameter("hue_shift", e.hue_shift)
		spr.material = m
	return spr


func restore_party() -> void:
	for id in party:
		set_member_hp(id, member(id).max_hp)
		set_member_mp(id, member(id).max_mp)


func add_exp(amount: int) -> Dictionary:
	exp += maxi(amount, 0)
	var from := level
	var to := level
	while to < MAX_LEVEL and exp >= EXP_TABLE[to + 1]:
		to += 1
	if to == from:
		stats_changed.emit()
		return {}
	var before := {}
	for id in party:
		before[id] = STATS.map(func(s: String) -> int: return member(id).get(s))
	set_level(to)
	var gains := {}
	for id in party:
		var m := member(id)
		gains[id] = []
		for k in STATS.size():
			gains[id].append(m.get(STATS[k]) - before[id][k])
	restore_party()
	var learned: Array[SkillData] = []
	for s in SKILLS:
		if s.unlock_level > from and s.unlock_level <= to:
			learned.append(s)
	return {"from": from, "to": to, "gains": gains, "skills": learned}


func exp_to_next() -> int:
	return 0 if level >= MAX_LEVEL else EXP_TABLE[level + 1] - exp


func set_level(value: int) -> void:
	level = clampi(value, 1, MAX_LEVEL)
	refresh_stats()


func refresh_stats() -> void:
	for m: CharacterData in [HERO, CASIMIR, ASMARA]:
		var values := stats_with(m.id, equipped.get(m.id, {}))
		for k in STATS.size():
			m.set(STATS[k], values[STATS[k]])
	for id: StringName in [&"demari", &"casimir", &"asmara"]:
		set_member_hp(id, get_hp(id))
		set_member_mp(id, get_mp(id))


func add_buttons(amount: int) -> void:
	buttons = maxi(buttons + amount, 0)
	stats_changed.emit()


func add_item(id: StringName, count := 1) -> void:
	inventory[id] = inventory.get(id, 0) + count
	if inventory[id] <= 0:
		inventory.erase(id)
	stats_changed.emit()


func item(id: StringName) -> ItemData:
	for i in ITEMS:
		if i.id == id:
			return i
	return null


func buy(id: StringName) -> bool:
	var i := item(id)
	if i == null or buttons < i.price:
		return false
	add_buttons(-i.price)
	add_item(id)
	return true


func use_item(id: StringName, target: StringName) -> String:
	var i := item(id)
	if i == null or inventory.get(id, 0) <= 0:
		return ""
	var m := member(target)
	var hp0 := get_hp(target)
	var mp0 := get_mp(target)
	if i.full_heal:
		set_member_hp(target, m.max_hp)
	set_member_hp(target, get_hp(target) + i.heal_hp)
	set_member_mp(target, get_mp(target) + i.heal_mp)
	add_item(id, -1)
	var parts: Array[String] = []
	if get_hp(target) > hp0:
		parts.append("%d HP" % (get_hp(target) - hp0))
	if get_mp(target) > mp0:
		parts.append("%d MP" % (get_mp(target) - mp0))
	if parts.is_empty():
		return "%s uses the %s. Nothing happens." % [m.display_name, i.display_name]
	return "%s uses the %s and recovers %s." % [m.display_name, i.display_name, " and ".join(PackedStringArray(parts))]


func has_key_item(id: StringName) -> bool:
	return id in key_items


func give_key_item(id: StringName) -> bool:
	if id in key_items:
		return false
	key_items.append(id)
	stats_changed.emit()
	set_flag(id)
	return true


func mark_defeated(encounter_id: String, enemy_id: StringName) -> void:
	if encounter_id != "":
		defeated_encounters[encounter_id] = Time.get_ticks_msec()
	enemy_defeated.emit(enemy_id)


func rush_unlocked() -> bool:
	return RUSH_BOSSES.all(func(id: StringName) -> bool: return is_defeated("boss_%s" % id))


func is_defeated(encounter_id: String) -> bool:
	return defeated_encounters.has(encounter_id)


func seconds_since_defeat(encounter_id: String) -> float:
	return (Time.get_ticks_msec() - int(defeated_encounters.get(encounter_id, 0))) / 1000.0


func forget_defeat(encounter_id: String) -> void:
	defeated_encounters.erase(encounter_id)


func atlas_entry(e: EnemyData) -> Dictionary:
	if not atlas.has(e.id):
		atlas[e.id] = {"data": e, "defeated": 0, "drops": [], "steal": false, "inspected": false}
	return atlas[e.id]


func equipment(id: StringName) -> EquipmentData:
	if _gear_index.is_empty():
		for e in CATALOG.items:
			_gear_index[e.id] = e
	return _gear_index.get(id)


func gear_for_sale() -> Array[EquipmentData]:
	var out: Array[EquipmentData] = []
	for e in CATALOG.items:
		if e.price > 0 and e.id not in RETIRED_GEAR and (e.unlock_flag == &"" or has_flag(e.unlock_flag)):
			out.append(e)
	return out


func buy_gear(id: StringName) -> bool:
	var e := equipment(id)
	if e == null or e.price <= 0 or buttons < e.price or (e.unlock_flag != &"" and not has_flag(e.unlock_flag)):
		return false
	add_buttons(-e.price)
	give_gear(id)
	return true


func slot_kind(slot: StringName) -> String:
	return "accessory" if slot in [&"acc1", &"acc2"] else String(slot)


func give_gear(id: StringName, count := 1) -> void:
	gear_bag[id] = gear_bag.get(id, 0) + count
	if gear_bag[id] <= 0:
		gear_bag.erase(id)
	stats_changed.emit()


func equip(who: StringName, slot: StringName, id: StringName) -> bool:
	var e := equipment(id)
	if e == null or gear_bag.get(id, 0) <= 0 or not e.fits(who) or e.slot != slot_kind(slot):
		return false
	unequip(who, slot)
	give_gear(id, -1)
	if not equipped.has(who):
		equipped[who] = {}
	equipped[who][slot] = id
	refresh_stats()
	return true


func unequip(who: StringName, slot: StringName) -> void:
	var worn: Dictionary = equipped.get(who, {})
	if not worn.has(slot):
		return
	give_gear(worn[slot])
	worn.erase(slot)
	refresh_stats()


func stats_with(who: StringName, worn: Dictionary) -> Dictionary:
	var m := member(who)
	var pieces := _pieces(worn)
	var bonus: Dictionary = SET_BONUS.get(_set_of(pieces), {})
	var out := {}
	for k in STATS.size():
		var value: int = _base[who][k] + m.get(GROWTH[k]) * (level - 1)
		for e in pieces:
			value += e.stats.get(STATS[k], 0)
		value += bonus.get("add", {}).get(STATS[k], 0)
		out[STATS[k]] = roundi(value * (1.0 + bonus.get("mult", {}).get(STATS[k], 0.0)))
	return out


func _pieces(worn: Dictionary) -> Array[EquipmentData]:
	var out: Array[EquipmentData] = []
	for slot: StringName in EQUIP_SLOTS:
		if worn.has(slot):
			var e := equipment(worn[slot])
			if e:
				out.append(e)
	return out


func gear_on(who: StringName) -> Array[EquipmentData]:
	return _pieces(equipped.get(who, {}))


func full_set(who: StringName) -> StringName:
	return _set_of(gear_on(who))


func _set_of(pieces: Array[EquipmentData]) -> StringName:
	var counts := {}
	for e in pieces:
		if e.set_id != &"":
			counts[e.set_id] = counts.get(e.set_id, 0) + 1
	for id: StringName in counts:
		if counts[id] >= 3:
			return id
	return &""


func party_has_set(set_id: StringName) -> bool:
	return party.any(func(id: StringName) -> bool: return full_set(id) == set_id)


func gear_effect(who: StringName, effect: StringName) -> EquipmentData:
	for e in gear_on(who):
		if e.effect == effect:
			return e
	return null


func party_gear_total(effect: StringName) -> float:
	var total := 0.0
	for id in party:
		for e in gear_on(id):
			if e.effect == effect:
				total += e.chance
	return total
