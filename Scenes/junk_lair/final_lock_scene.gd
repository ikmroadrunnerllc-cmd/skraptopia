extends Node

## The Letter Lock: blocks A, B and C slide on the ice tile by tile, turn on arrow tiles, sink in the water hole,
## and lock into the clay door only in A-B-C order. Heavy D rides a wind-up cart up the track into the last slot.

signal run_done(result: String)

const SPLASH := preload("res://assets/items/creek/splash.png")
const SPLASH_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const THUNK_SOUND := preload("res://assets/audio/game/sfx/battle/enemy_hit.wav")
const WIND_SOUND := preload("res://assets/audio/game/sfx/battle/wind_up_charge.wav")
const CHIME_SOUND := preload("res://assets/audio/game/sfx/ui/confirm.wav")
const DENIED_SOUND := preload("res://assets/audio/game/sfx/ui/denied.wav")
const TAP_SOUND := preload("res://assets/audio/game/sfx/ui/hover.wav")
const SLIDE_SPEED := 110.0
const CART_SPEED := 55.0
const LETTERS := "ABC"
const INTRO_LINES := [
	["Casimir", "A door with a lock made of letters. How very... educational."],
	["Asmara", "Then spell it for him. A, B, C, D. Quickly."],
]

var cells: Array[Vector2i] = []
var locked := 0
var switch_up := false
var busy := false
var _level: Node2D
var _lock: Dictionary
var _rocks := {}
var _time := 0.0
var _said := {}


func _ready() -> void:
	_level = get_parent() as Node2D
	_lock = _level.get_meta("lock")
	for r: Vector2i in _lock.rocks:
		_rocks[r] = true
	cells.assign(_lock.starts)
	for i in 3:
		var b := _block(i)
		(b.get_node("Sprite2D") as CanvasItem).show()
		(b as UsePoint).used.connect(_on_push.bind(i))
	(_level.get_node("BlockD") as UsePoint).used.connect(func() -> void: _say_once("heavy", "", "Block D won't budge. Still far too heavy."))
	(_level.get_node("Lever") as UsePoint).used.connect(flip_switch)
	(_level.get_node("Crank") as UsePoint).used.connect(wind)
	(_level.get_node("SecretE") as UsePoint).used.connect(_on_secret_e)
	(_level.get_node("ResetStone") as UsePoint).used.connect(_ask_reset)
	_show_switch()
	if GameState.has_flag(&"den_open"):
		_show_solved()
		return
	_pop_blocks_out()
	if not GameState.has_flag(&"lock_seen"):
		_intro.call_deferred()


func _process(delta: float) -> void:
	_time += delta
	var shine := _level.get_node_or_null("Hole/Water/Shine") as Node2D
	if shine:
		shine.position = Vector2(-2, -2) + Vector2(cos(_time * 2.0), sin(_time * 2.0)) * 1.5


func _block(i: int) -> Node2D:
	return _level.get_node("Blocks/Block" + LETTERS[i]) as Node2D


func _foot(c: Vector2i) -> Vector2:
	var f: Vector2i = _lock.field + c
	return Vector2(f.x * 16 + 8, f.y * 16 + 16)


## The heart of the puzzle, shared with the solver: where a pushed block ends up.
## Returns {"path": cells passed, "end": final cell, "result": moved / lock / bounce / sink / none}.
func slide(i: int, dir: Vector2i) -> Dictionary:
	var at := cells[i]
	var path: Array[Vector2i] = []
	var d := dir
	for _step in 60:
		var n := at + d
		if n.y == -1 and _lock.slots.has(n.x):
			if _lock.slots[n.x] == i and i == locked:
				path.append(n)
				return {"path": path, "end": n, "result": "lock"}
			return {"path": path, "end": at, "result": "bounce"}
		if n.x < 0 or n.y < 0 or n.x >= _lock.size.x or n.y >= _lock.size.y or _rocks.has(n) or _occupied(n, i):
			break
		at = n
		path.append(at)
		if at in _lock.holes:
			return {"path": path, "end": at, "result": "sink"}
		if _lock.arrows.has(at):
			d = _lock.arrows[at]
	return {"path": path, "end": at, "result": "moved" if not path.is_empty() else "none"}


func _occupied(c: Vector2i, except: int) -> bool:
	for j in range(locked, 3):
		if j != except and cells[j] == c:
			return true
	return false


func _on_push(i: int) -> void:
	var player := _level.get_node_or_null("player") as Node2D
	if player == null:
		return
	var d := _block(i).global_position - player.global_position
	var dir := Vector2i(int(signf(d.x)), 0) if absf(d.x) > absf(d.y) else Vector2i(0, int(signf(d.y)))
	await push(i, dir)


## Pushes block `i` one way and plays the slide; the playtest calls this too.
func push(i: int, dir: Vector2i) -> String:
	if busy or i < locked or GameState.has_flag(&"den_open") or dir == Vector2i.ZERO:
		return "none"
	var s := slide(i, dir)
	if s.result == "none":
		return "none"
	busy = true
	GameState.lock(&"push")
	var b := _block(i)
	var from := cells[i]
	await _move(b, s.path)
	match s.result:
		"moved":
			cells[i] = s.end
			_puff(b.position)
		"lock":
			cells[i] = s.end
			locked += 1
			await _lock_in(i)
		"bounce":
			_sound(DENIED_SOUND, -2.0)
			_shake(0.2, 2.0)
			_wobble(_level.get_node("DoorLeft") as Control)
			_wobble(_level.get_node("DoorRight") as Control)
			var back: Array[Vector2i] = s.path.duplicate()
			back.reverse()
			back.append(from)
			await _move(b, back)
			cells[i] = from
		"sink":
			_splash(b.position)
			var t := create_tween()
			t.tween_property(b, "scale", Vector2(0.2, 0.2), 0.25)
			await t.finished
			b.position = _foot(from)
			var up := create_tween()
			up.tween_property(b, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
			await up.finished
			cells[i] = from
	GameState.unlock(&"push")
	if s.result == "bounce":
		await _say_once("bounce", "", "Clunk! The lock spits the block back out. The letters go in order.")
	elif s.result == "sink":
		await _say_once("sink", "", "Splash! The block sinks... and bobs back up where it started.")
	busy = false
	return s.result


func _move(b: Node2D, path: Array) -> void:
	if path.is_empty():
		return
	_sound(TAP_SOUND, -8.0, 0.6)
	var t := create_tween()
	var at := b.position
	for c: Vector2i in path:
		var p := _foot(c)
		t.tween_property(b, "position", p, at.distance_to(p) / SLIDE_SPEED)
		if _lock.arrows.has(c):
			t.tween_callback(_arrow_flash.bind(c))
		at = p
	await t.finished


func _arrow_flash(c: Vector2i) -> void:
	var a := _level.get_node_or_null("Arrow%d_%d" % [c.x, c.y]) as Node2D
	if a == null:
		return
	_sound(THUNK_SOUND, -10.0, 1.8)
	var t := create_tween()
	t.tween_property(a, "scale", Vector2(1.4, 1.4), 0.08)
	t.tween_property(a, "scale", Vector2.ONE, 0.12)


func _lock_in(i: int) -> void:
	_sound(THUNK_SOUND, -2.0, 0.7)
	_sound(CHIME_SOUND, -2.0, 0.8 + i * 0.15)
	_shake(0.15, 2.0)
	_glow(i)
	_squint(i)
	await get_tree().create_timer(0.3).timeout


func _glow(i: int) -> void:
	var ghost := _level.get_node("Slot%s/Letter" % "ABCD"[i]) as CanvasItem
	ghost.modulate = Color(1.4, 1.3, 0.8, 1.0)


func _squint(i: int) -> void:
	var eyes := _level.get_node("Eyes").get_children()
	for k in range(i * 2, mini(i * 2 + 2, eyes.size())):
		var t := create_tween()
		t.tween_property(eyes[k], "scale:y", 0.25, 0.15)


# --- Heavy D, the cart and the switch ---

func flip_switch() -> void:
	if busy or GameState.has_flag(&"den_open"):
		return
	switch_up = not switch_up
	_sound(THUNK_SOUND, -6.0, 0.7)
	_show_switch()


func _show_switch() -> void:
	(_level.get_node("Lever/Handle") as Node2D).rotation = 0.5 if switch_up else -0.5
	(_level.get_node("Spur") as CanvasItem).modulate = Color(1, 1, 1, 0.45) if switch_up else Color.WHITE
	(_level.get_node("Track") as CanvasItem).modulate = Color.WHITE if switch_up else Color(1, 1, 1, 0.7)


func wind() -> String:
	if busy or GameState.has_flag(&"den_open"):
		return "none"
	busy = true
	GameState.lock(&"cutscene")
	var cart := _level.get_node("BlockD") as Node2D
	var home := cart.position
	_sound(WIND_SOUND, -4.0, 1.3)
	var crank := _level.get_node("Crank/Handle") as Node2D
	var spin := create_tween()
	spin.tween_property(crank, "rotation", TAU, 0.5)
	await spin.finished
	crank.rotation = 0.0
	var cam := _ride(cart)
	var sw: Vector2i = _lock.switch
	var route: Array[Vector2] = [_cell_foot(sw)]
	var result := ""
	if not switch_up:
		route.append(_cell_foot(_lock.bumper))
		result = "bumper"
	else:
		route.append(_cell_foot(_lock.d_slot + Vector2i.DOWN))
		result = "early" if locked < 3 else "slot"
	await _roll(cart, route)
	match result:
		"bumper":
			_sound(THUNK_SOUND, 0.0, 0.8)
			_shake(0.2, 3.0)
			await _say("", "BONK! The cart hits the bumper and rolls back.")
		"early":
			_sound(DENIED_SOUND)
			_wobble(_level.get_node("DoorRight") as Control)
			await _say("", "The lock rattles. D goes last.")
	if result != "slot":
		route.reverse()
		route.pop_front()
		route.append(home)
		await _roll(cart, route)
		await _cam_home(cam)
		busy = false
		GameState.unlock(&"cutscene")
		run_done.emit(result)
		return result
	# D hops off the cart into its slot, then the whole lock opens
	var sprite := cart.get_node("Sprite2D") as Node2D
	var from := sprite.global_position
	var to := _cell_foot(_lock.d_slot) + Vector2(0, -8)
	var hop := create_tween()
	hop.tween_method(func(k: float) -> void: sprite.global_position = from.lerp(to, k) + Vector2(0, -14 * sin(k * PI)), 0.0, 1.0, 0.45)
	await hop.finished
	_sound(THUNK_SOUND, -2.0, 0.6)
	await _open_door(cam)
	busy = false
	GameState.unlock(&"cutscene")
	run_done.emit(result)
	return result


func _cell_foot(c: Vector2i) -> Vector2:
	return Vector2(c.x * 16 + 8, c.y * 16 + 16)


func _roll(cart: Node2D, points: Array[Vector2]) -> void:
	var t := create_tween()
	var at := cart.position
	for p in points:
		t.tween_property(cart, "position", p, maxf(at.distance_to(p) / CART_SPEED, 0.05))
		at = p
	await t.finished


func _open_door(cam: Camera2D) -> void:
	if cam:
		var pan := create_tween()
		pan.tween_property(cam, "global_position", Vector2(21 * 16, 6 * 16), 0.6).set_trans(Tween.TRANS_SINE)
		await pan.finished
	for i in 4:
		_glow(i)
		_sound(CHIME_SOUND, -2.0, 0.8 + i * 0.15)
		await get_tree().create_timer(0.3).timeout
	var shut := create_tween().set_parallel()
	for e in _level.get_node("Eyes").get_children():
		shut.tween_property(e, "scale:y", 0.05, 0.2)
	await shut.finished
	_sound(THUNK_SOUND, 2.0, 0.5)
	_shake(0.8, 4.0)
	var center := _level.get_node("DoorCenter") as Control
	var open := create_tween()
	open.tween_property(center, "position:y", center.position.y - 40.0, 0.9).set_trans(Tween.TRANS_SINE)
	open.parallel().tween_property(center, "modulate:a", 0.0, 0.9)
	await open.finished
	center.hide()
	GameState.set_flag(&"den_open")
	await _say("", "A... B... C... D! The clay door groans open.")
	await _cam_home(cam)


func _show_solved() -> void:
	locked = 3
	for i in 3:
		var c := Vector2i(_lock.slots.keys()[i], -1)
		cells[i] = c
		_block(i).position = _foot(c)
		_glow(i)
	_glow(3)
	var cart := _level.get_node("BlockD") as Node2D
	cart.position = _cell_foot(_lock.d_slot + Vector2i.DOWN)
	(cart.get_node("Sprite2D") as Node2D).global_position = _cell_foot(_lock.d_slot) + Vector2(0, -8)
	for e in _level.get_node("Eyes").get_children():
		(e as Node2D).scale.y = 0.05
	(_level.get_node("DoorCenter") as CanvasItem).hide()


# --- First visit, the blocks hopping out, the secret E ---

func _pop_blocks_out() -> void:
	for i in 3:
		var b := _block(i)
		var land := b.position
		b.position = land + Vector2(0, -20)
		b.scale = Vector2(0.3, 0.3)
		var t := create_tween()
		t.tween_interval(0.25 + i * 0.2)
		t.tween_callback(_sound.bind(WIND_SOUND, -10.0, 2.0))
		t.tween_property(b, "position", land, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(b, "scale", Vector2.ONE, 0.3)


func _intro() -> void:
	await _wait_ready()
	GameState.set_flag(&"lock_seen")
	GameState.lock(&"cutscene")
	var eyes := _level.get_node("Eyes").get_children()
	for e in eyes:
		(e as Node2D).scale.y = 0.05
	var cam := _pan_cam(Vector2(21 * 16, 7 * 16))
	await get_tree().create_timer(0.8).timeout
	for e in eyes:
		var t := create_tween()
		t.tween_property(e, "scale:y", 1.0, 0.12)
		await get_tree().create_timer(0.08).timeout
	await get_tree().create_timer(0.4).timeout
	for line in INTRO_LINES:
		await _say(line[0], line[1])
	await _cam_home(cam)
	GameState.unlock(&"cutscene")


func _on_secret_e() -> void:
	if busy:
		return
	if GameState.has_flag(&"secret_e"):
		await _say("Demari", "An E? Sorry, buddy. Wrong puzzle.")
		return
	GameState.set_flag(&"secret_e")
	await _say("Demari", "An E? Sorry, buddy. Wrong puzzle.")
	GameState.add_item(&"juice_box")
	_sound(CHIME_SOUND)
	await _say("", "Something was frozen under the E. You found a Juice Box!")


func _ask_reset() -> void:
	if busy or GameState.has_flag(&"den_open"):
		return
	var ask := DialogueData.new()
	ask.lines.append("Put the blocks back where they started?")
	ask.choices.append("Yes")
	ask.choices.append("No")
	if await Dialogue.play(ask) == 0:
		reset()


## Puts A, B and C (the ones not locked in yet) back where they started.
func reset() -> void:
	if busy:
		return
	for i in range(locked, 3):
		cells[i] = _lock.starts[i]
		_block(i).position = _foot(cells[i])


# --- Camera, sound, little effects ---

func _pan_cam(to: Vector2) -> Camera2D:
	var player_cam := get_viewport().get_camera_2d()
	var cam := Camera2D.new()
	_level.add_child(cam)
	if player_cam:
		cam.zoom = player_cam.zoom
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			cam.set_limit(side, player_cam.get_limit(side))
		cam.global_position = player_cam.get_screen_center_position()
	cam.make_current()
	var pan := create_tween()
	pan.tween_property(cam, "global_position", to, 0.7).set_trans(Tween.TRANS_SINE)
	return cam


func _ride(cart: Node2D) -> Camera2D:
	var cam := _pan_cam(cart.global_position)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 4.0
	var follow := func() -> void:
		if is_instance_valid(cam) and cam.has_meta("follow"):
			cam.global_position = cart.global_position
	cam.set_meta("follow", true)
	get_tree().process_frame.connect(follow)
	cam.tree_exiting.connect(func() -> void: get_tree().process_frame.disconnect(follow))
	return cam


func _cam_home(cam: Camera2D) -> void:
	if cam == null:
		return
	cam.remove_meta("follow")
	cam.position_smoothing_enabled = false
	var player := _level.get_node_or_null("player") as Node2D
	var player_cam := player.get_node_or_null("Camera2D") as Camera2D if player else null
	if player_cam:
		var t := create_tween()
		t.tween_property(cam, "global_position", player_cam.get_screen_center_position(), 0.6).set_trans(Tween.TRANS_SINE)
		await t.finished
		player_cam.make_current()
	cam.queue_free()


func _say_once(key: String, speaker: String, text: String) -> void:
	if _said.has(key):
		return
	_said[key] = true
	await _say(speaker, text)


func _say(speaker: String, text: String) -> void:
	var d := DialogueData.new()
	d.speaker = speaker
	d.lines.append(text)
	await Dialogue.play(d)
	while Dialogue.is_active():
		await get_tree().process_frame


func _wait_ready() -> void:
	while Dialogue.is_active() or SceneManager.busy:
		await get_tree().process_frame


func _sound(stream: AudioStream, db := 0.0, pitch := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.pitch_scale = pitch
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _shake(seconds: float, power: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var t := create_tween()
	t.tween_method(func(k: float) -> void: cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * power * (1.0 - k), 0.0, 1.0, seconds)
	t.tween_callback(func() -> void: cam.offset = Vector2.ZERO)


func _wobble(n: CanvasItem) -> void:
	var home: Vector2 = n.position
	var t := create_tween()
	for k in 3:
		t.tween_property(n, "position", home + Vector2(2, 0), 0.04)
		t.tween_property(n, "position", home - Vector2(2, 0), 0.04)
	t.tween_property(n, "position", home, 0.04)


func _puff(at: Vector2) -> void:
	for k in 4:
		var p := Polygon2D.new()
		p.polygon = PackedVector2Array([Vector2(-1.5, -1.5), Vector2(1.5, -1.5), Vector2(1.5, 1.5), Vector2(-1.5, 1.5)])
		p.color = Color(0.92, 0.96, 1.0)
		p.position = at + Vector2(0, -2)
		p.z_index = 5
		_level.add_child(p)
		var t := p.create_tween().set_parallel()
		t.tween_property(p, "position", p.position + Vector2(randf_range(-8, 8), randf_range(-6, 0)), 0.35)
		t.tween_property(p, "modulate:a", 0.0, 0.35)
		t.chain().tween_callback(p.queue_free)


func _splash(at: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = SPLASH
	s.hframes = 12
	s.position = at + Vector2(0, -10)
	s.z_index = 5
	_level.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "frame", 11, 0.5)
	t.tween_callback(s.queue_free)
	_sound(SPLASH_SOUND)
