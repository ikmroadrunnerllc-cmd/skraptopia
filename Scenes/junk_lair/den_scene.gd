extends Node

const PAGE_LOOK := preload("res://assets/items/toys/toyset_32.png")
const THRONE_ROOM := "res://Scenes/castle/throne_room.tscn"
const BOSS_SPOT := Vector2(312, 256)
const BLINK_SOUND := preload("res://assets/audio/game/sfx/ui/confirm.wav")
const FLARE_SOUND := preload("res://assets/audio/ninja_adventure/Sounds/Elemental/Fire2.wav")
const SPLAT_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const CRUMBLE_SOUND := preload("res://assets/audio/game/sfx/battle/zephyrion_crumble.wav")
const DIM := Color(0.3, 0.26, 0.32)
const LIT := Color(0.6, 0.54, 0.58)
const CARPET_HALF := 24.0
const TALK := [
	["Zephyrion", "You followed me through all that junk? Fine. Let's talk business."],
	["Zephyrion", "Yalboa pays in gold. Your princess pays in \"thank yous\"."],
	["Zephyrion", "I'm a lump of dirt clay in a kingdom of toys. Nobody hires clay."],
	["Zephyrion", "I take the jobs I get."],
	["Asmara", "You could have come to the castle."],
	["Zephyrion", "And stood in line behind the tin soldiers? No thanks, Your Highness."],
	["Zephyrion", "The book stays with me. Come and get it."],
]
const LAST_WORDS := [
	["Zephyrion", "You think I wanted this? Clay doesn't pay rent, kid..."],
]
const REVERSAL := [
	["", "Zephyrion crumbles into a pile of dirt."],
	["", "The SkrapBook drops into the dust... and Demari's notebook starts to glow."],
	["", "The notebook's pages tear free and fly into the SkrapBook!"],
	["Asmara", "It... opened for you. Nobody has ever been able to open it."],
	["Demari", "It feels like it remembers everything. Every page we wrote."],
	["Casimir", "Well! I suppose it's found its owner."],
	["Asmara", "Come. Back to the castle. There's something I need to do."],
]

var _level: Node2D
var _drips_on := false
var _drip_in := 1.5
var _hit := false
var _time := 0.0
var _player_cam: Camera2D
var _pan_cam: Camera2D


func _ready() -> void:
	_level = get_parent() as Node2D
	var boss := _level.get_node_or_null("Boss") as CanvasItem
	if GameState.has_flag(&"skrapbook_recovered"):
		_set_lit(true)
		_hide_book()
		return
	if GameState.is_defeated("boss_zephyrion"):
		_set_lit(true)
		_after_win.call_deferred()
	elif not GameState.has_flag(&"den_talk"):
		_set_lit(false)
		if boss:
			boss.modulate.a = 0.0
			boss.process_mode = Node.PROCESS_MODE_DISABLED
		_drips_on = true
		(_level.get_node("IntroZone") as Area2D).body_entered.connect(_on_intro_zone)
	else:
		_set_lit(true)
		_drips_on = true


func _process(delta: float) -> void:
	_time += delta
	var lamps := _level.get_node_or_null("Lamps")
	if lamps:
		for l in lamps.get_children():
			var f := l.get_node("Flame") as Node2D
			f.scale = Vector2(1.0, 1.0 + 0.15 * sin(_time * 9.0 + l.get_index()))
	var pages := _level.get_node_or_null("Pedestal/Pages")
	if pages:
		for p in pages.get_children():
			var k := p.get_index()
			(p as Node2D).position.y = -26.0 - (k % 2) * 6.0 + sin(_time * 1.6 + k * 2.0) * 2.0
	if not _drips_on or GameState.is_locked():
		return
	_drip_in -= delta
	if _drip_in <= 0.0:
		_drip_in = randf_range(1.2, 2.2)
		_drip()


func _set_lit(lit: bool) -> void:
	(_level.get_node("Dark") as CanvasModulate).color = LIT if lit else DIM


func _hide_book() -> void:
	var stand := _level.get_node_or_null("Pedestal") as Node2D
	if stand:
		for n in ["Book", "Light", "Pages"]:
			(stand.get_node(n) as CanvasItem).visible = false


func _on_intro_zone(body: Node) -> void:
	if not body.is_in_group("player") or GameState.has_flag(&"den_talk") or GameState.is_locked():
		return
	_intro()


# Halfway up the carpet: the camera glides up, three eyes open in the dark, the lamps flare
# and Zephyrion is there
func _intro() -> void:
	GameState.lock(&"cutscene")
	await _pan_to(BOSS_SPOT + Vector2(0, -24))
	var eyes := _level.get_node("Eyes") as Node2D
	for e in eyes.get_children():
		_sfx(BLINK_SOUND, -6.0, 0.6)
		var t := create_tween()
		t.tween_property(e, "scale:y", 1.0, 0.18)
		await get_tree().create_timer(0.45).timeout
	await get_tree().create_timer(0.4).timeout
	_sfx(FLARE_SOUND, -4.0, 0.8)
	var boss := _level.get_node("Boss") as CanvasItem
	var flare := create_tween().set_parallel()
	flare.tween_property(_level.get_node("Dark"), "color", LIT, 0.5)
	flare.tween_property(boss, "modulate:a", 1.0, 0.5)
	flare.tween_property(eyes, "modulate:a", 0.0, 0.6)
	for l in _level.get_node("Lamps").get_children():
		var light := l.get_node("Light") as PointLight2D
		var pulse := create_tween()
		pulse.tween_property(light, "energy", 1.8, 0.2)
		pulse.tween_property(light, "energy", 0.9, 0.6)
	await flare.finished
	for line in TALK:
		await _say(line[0], line[1])
	GameState.set_flag(&"den_talk")
	await _pan_back()
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	eyes.visible = false
	eyes.modulate.a = 1.0
	GameState.unlock(&"cutscene")


# Clay drips beside the carpet, near the player: a shadow grows, a blob falls and splats.
# A hit puts you back on the carpet, no HP lost.
func _drip() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		return
	var side := -1.0 if randf() < 0.5 else 1.0
	var x := BOSS_SPOT.x + side * randf_range(CARPET_HALF + 10.0, CARPET_HALF + 90.0)
	if absf(player.global_position.x - BOSS_SPOT.x) > CARPET_HALF and randf() < 0.6:
		x = player.global_position.x + randf_range(-20.0, 20.0)
	if absf(x - BOSS_SPOT.x) < CARPET_HALF + 8.0:
		return
	var y := clampf(player.global_position.y + randf_range(-40.0, 30.0), 13.0 * 16.0, 21.0 * 16.0)
	var at := Vector2(clampf(x, 48.0, 592.0), y)
	var shadow := Polygon2D.new()
	shadow.polygon = _ellipse(7.0, 3.0)
	shadow.color = Color(0.05, 0.03, 0.03, 0.55)
	shadow.position = at
	shadow.scale = Vector2(0.2, 0.2)
	shadow.z_index = -1
	_level.add_child(shadow)
	var drop := Polygon2D.new()
	drop.polygon = PackedVector2Array([Vector2(0, -5), Vector2(3.5, 1), Vector2(0, 4), Vector2(-3.5, 1)])
	drop.color = Color(0.55, 0.38, 0.28)
	drop.position = at + Vector2(0, -90)
	drop.z_index = 5
	drop.visible = false
	_level.add_child(drop)
	var t := create_tween()
	t.tween_property(shadow, "scale", Vector2.ONE, 0.8)
	t.tween_callback(drop.show)
	t.tween_property(drop, "position", at, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await t.finished
	shadow.queue_free()
	_sfx(SPLAT_SOUND, -10.0, randf_range(0.7, 0.9))
	var splat := drop.create_tween()
	splat.tween_property(drop, "scale", Vector2(3.0, 0.5), 0.08)
	splat.tween_property(drop, "modulate:a", 0.0, 1.2)
	splat.tween_callback(drop.queue_free)
	if is_instance_valid(player) and player.global_position.distance_to(at) < 11.0 and not GameState.is_locked():
		_splatted(player)


func _splatted(player: Node2D) -> void:
	if _hit:
		return
	_hit = true
	GameState.lock(&"splat")
	_shake(0.18, 2.5)
	var spr := player.get_node_or_null("AnimatedSprite2D") as CanvasItem
	if spr:
		var t := create_tween()
		for k in 3:
			t.tween_property(spr, "modulate", Color(0.75, 0.5, 0.35), 0.07)
			t.tween_property(spr, "modulate", Color.WHITE, 0.07)
		await t.finished
	player.global_position.x = BOSS_SPOT.x
	await get_tree().create_timer(0.15).timeout
	GameState.unlock(&"splat")
	_hit = false


func _after_win() -> void:
	var zephyrion := Sprite2D.new()
	zephyrion.texture = preload("res://assets/characters/clay_enemies/zephyrion/overworld_idle.png")
	zephyrion.hframes = 6
	zephyrion.offset.y = -zephyrion.texture.get_height() * 0.5
	zephyrion.position = BOSS_SPOT
	_level.add_child(zephyrion)
	var eyes := _level.get_node("Eyes") as Node2D
	for e in eyes.get_children():
		(e as Node2D).scale.y = 1.0
	await _wait_ready()
	GameState.lock(&"cutscene")
	for line in LAST_WORDS:
		await _say(line[0], line[1])
	for k in range(2, -1, -1):
		_sfx(BLINK_SOUND, -8.0, 0.45)
		create_tween().tween_property(eyes.get_child(k), "scale:y", 0.0, 0.2)
		await get_tree().create_timer(0.35).timeout
	eyes.visible = false
	_sfx(CRUMBLE_SOUND, -3.0, 1.0)
	_shake(0.6, 4.0)
	_dust(BOSS_SPOT + Vector2(0, -20))
	var t := create_tween().set_parallel()
	t.tween_property(zephyrion, "scale:y", 0.0, 0.8)
	t.tween_property(zephyrion, "modulate", Color(0.45, 0.3, 0.2), 0.8)
	await t.finished
	zephyrion.queue_free()
	var pile := Polygon2D.new()
	pile.polygon = _ellipse(16.0, 6.0)
	pile.color = Color(0.4, 0.28, 0.18)
	pile.position = BOSS_SPOT + Vector2(0, -2)
	pile.z_index = -1
	_level.add_child(pile)
	await _say(REVERSAL[0][0], REVERSAL[0][1])
	# The SkrapBook floats down from its pedestal into the dust
	var book := _level.get_node("Pedestal/Book") as Sprite2D
	var drift := create_tween().set_parallel()
	drift.tween_property(book, "global_position", BOSS_SPOT + Vector2(0, -10), 0.9).set_trans(Tween.TRANS_SINE)
	for n in ["Light", "Pages"]:
		drift.tween_property(_level.get_node("Pedestal/" + n), "modulate:a", 0.0, 0.6)
	await drift.finished
	await _say(REVERSAL[1][0], REVERSAL[1][1])
	await _pages_fly(book.global_position)
	for i in range(2, REVERSAL.size()):
		await _say(REVERSAL[i][0], REVERSAL[i][1])
	GameState.give_key_item(&"skrapbook")
	await _say("", "You got the SkrapBook!")
	GameState.set_flag(&"skrapbook_recovered")
	QuestManager.complete(&"skrapbook")
	GameState.unlock(&"cutscene")
	SceneManager.change_to(THRONE_ROOM, "FromTown")


func _dust(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.z_index = 5
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = 40
	p.lifetime = 1.1
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(12, 24)
	p.direction = Vector2.UP
	p.spread = 80.0
	p.gravity = Vector2(0, 120)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 70.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.5
	p.color = Color(0.5, 0.35, 0.24)
	_level.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _pages_fly(to: Vector2) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var from := player.global_position if player else to + Vector2(0, 80)
	var page_tex := AtlasTexture.new()
	page_tex.atlas = PAGE_LOOK
	page_tex.region = Rect2(3 * 32, 0, 32, 32)
	var t := create_tween().set_parallel()
	for i in 6:
		var page := Sprite2D.new()
		page.texture = page_tex
		page.scale = Vector2(0.3, 0.3)
		page.position = from + Vector2(randf_range(-8, 8), randf_range(-12, 0))
		page.rotation = randf_range(-0.6, 0.6)
		page.z_index = 5
		_level.add_child(page)
		t.tween_property(page, "position", to, 0.5 + i * 0.1).set_trans(Tween.TRANS_SINE)
		t.tween_property(page, "rotation", page.rotation + TAU, 0.5 + i * 0.1)
		t.tween_property(page, "modulate:a", 0.0, 0.2).set_delay(0.45 + i * 0.1)
	await t.finished


func _ellipse(rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 16:
		pts.append(Vector2(cos(TAU * k / 16.0) * rx, sin(TAU * k / 16.0) * ry))
	return pts


func _pan_to(world: Vector2) -> void:
	_player_cam = get_viewport().get_camera_2d()
	if _player_cam == null:
		return
	_pan_cam = Camera2D.new()
	_pan_cam.zoom = _player_cam.zoom
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_pan_cam.set_limit(side, _player_cam.get_limit(side))
	_level.add_child(_pan_cam)
	_pan_cam.global_position = _player_cam.get_screen_center_position()
	_pan_cam.make_current()
	var t := create_tween()
	t.tween_property(_pan_cam, "global_position", world, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished


func _pan_back() -> void:
	if _pan_cam == null:
		return
	var t := create_tween()
	t.tween_property(_pan_cam, "global_position", _player_cam.get_screen_center_position(), 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_player_cam.make_current()
	_pan_cam.queue_free()
	_pan_cam = null


func _shake(duration: float, amount: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if not cam:
		return
	var t := create_tween()
	var steps := maxi(2, int(duration / 0.05))
	for i in steps:
		t.tween_property(cam, "offset", Vector2(randf_range(-amount, amount), randf_range(-amount, amount)), 0.05)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.04)


func _sfx(stream: AudioStream, db: float, pitch: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _wait_ready() -> void:
	while SceneManager.busy:
		await get_tree().process_frame


func _say(speaker: String, text: String) -> void:
	var d := DialogueData.new()
	d.speaker = speaker
	d.lines.append(text)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame
