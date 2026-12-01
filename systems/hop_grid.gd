class_name HopGrid
extends Node2D
## Oil you can fall into, with stepping stones over it. Walk on stones and banks; at a stone's edge,
## pressing toward another stone 2-3 tiles away hops there. Sinking stones go under a second after
## you land and come back up later. Bobbers dip under and pop back up on a steady beat. Stones with a
## "flag" stay under the oil until that flag is set. Crates pushed into the oil become stones where
## they go in, and go back to the shore when reset. Falling in puts the player back on the last safe tile.

signal fell
signal hopped
signal crate_landed

const TILE := 16
const PROBE := 6.0
const HOP_TIME := 0.32
const HOP_HEIGHT := 12.0
const SINK_DELAY := 1.0
const SINK_TIME := 0.35
const RISE_DELAY := 3.0
const BOB_PERIOD := 2.8
const BOB_UP := 1.9
const BOB_WARN := 0.45
const UNDER := Color(0.3, 0.28, 0.35, 0.3)
const OIL_SPLASH := Color(0.22, 0.2, 0.26)
const SPLASH := preload("res://assets/items/creek/splash.png")
const SPLASH_SOUND := preload("res://assets/audio/game/sfx/world/splash.wav")
const HOP_SOUND := preload("res://assets/audio/game/sfx/world/step_wood.wav")

@export var oil_rect: Rect2i
@export var walk_rect: Rect2i
@export var dry_cells: Array[Vector2i] = []
@export var causeway: Array[Vector2i] = []
@export var causeway_layer: NodePath
@export var crates: Array[NodePath] = []

var drained := false
var _stones := {}
var _sunk := {}
var _sinking := {}
var _bobbers: Array[Node2D] = []
var _clock := 0.0
var _player: Node2D
var _last_safe := Vector2.ZERO
var _busy := false


func _ready() -> void:
	for s in get_node("Stones").get_children():
		var n := s as Node2D
		var cell: Vector2i = n.get_meta("cell")
		n.set_meta("home", n.position)
		_stones[cell] = n
		if n.has_meta("bob"):
			_bobbers.append(n)
		if n.has_meta("flag") and not GameState.has_flag(n.get_meta("flag")):
			_sunk[cell] = true
			n.position = n.position + Vector2(0, 3)
			n.modulate = UNDER
	GameState.flag_set.connect(_on_flag)
	_player = get_parent().get_node_or_null("player") as Node2D
	if _player:
		_last_safe = _player.global_position
	for p in crates:
		var c := get_node_or_null(p) as PushBlock
		if c:
			c.set_meta("tint", (c.get_node("Sprite2D") as Sprite2D).modulate)
			c.pushed.connect(_on_crate_pushed.bind(c))


func _process(delta: float) -> void:
	_clock += delta
	for n in _bobbers:
		var cell: Vector2i = n.get_meta("cell")
		var home: Vector2 = n.get_meta("home")
		var t := fposmod(_clock + float(n.get_meta("bob")), BOB_PERIOD)
		var under := t >= BOB_UP
		if under and not _sunk.has(cell):
			_sunk[cell] = true
			splash(center(cell), 0.4)
		elif not under and _sunk.has(cell):
			_sunk.erase(cell)
		# Up: a gentle bob, then a wobble just before it dips. Under: sink, wait, rise.
		var dip := 0.0
		var wobble := 0.0
		if under:
			var u := t - BOB_UP
			var left := BOB_PERIOD - t
			dip = minf(1.0, minf(u, left) / 0.18)
		elif t > BOB_UP - BOB_WARN:
			wobble = 1.5 if int(t * 20.0) % 2 == 0 else -1.5
		n.position = home + Vector2(wobble, roundf(sin(_clock * 4.0 + home.x) * 0.6) + dip * 4.0)
		n.modulate = Color.WHITE.lerp(UNDER, dip)


func _on_flag(id: StringName) -> void:
	var order := 0
	for cell: Vector2i in _stones:
		var n := _stones[cell] as Node2D
		if n.get_meta("flag", &"") != id or not _sunk.has(cell):
			continue
		_sunk.erase(cell)
		splash(center(cell), 0.6)
		var t := create_tween()
		t.tween_interval(0.25 * order)
		order += 1
		t.tween_property(n, "position", n.get_meta("home"), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(n, "modulate", Color.WHITE, 0.4)


func _exit_tree() -> void:
	if _busy:
		GameState.unlock(&"hop")


func is_oil(cell: Vector2i) -> bool:
	if not oil_rect.has_point(cell) or cell in dry_cells:
		return false
	if drained and cell in causeway:
		return false
	if _stones.has(cell) and not _sunk.has(cell):
		return false
	return true


func is_stone_up(cell: Vector2i) -> bool:
	return _stones.has(cell) and not _sunk.has(cell)


func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


func center(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * TILE + 8, cell.y * TILE + 11)


func _physics_process(_delta: float) -> void:
	if _busy or not is_instance_valid(_player) or GameState.is_locked():
		return
	var cell := cell_of(_player.global_position)
	if is_oil(cell):
		_fall()
		return
	var dir := _input_dir()
	if dir != Vector2i.ZERO:
		var ahead := cell_of(_player.global_position + Vector2(dir) * PROBE)
		if ahead != cell and is_oil(ahead):
			for d in [2, 3]:
				var target: Vector2i = cell + dir * d
				if _landable(target):
					_hop(target)
					return
	if _stones.has(cell):
		var s := _stones[cell] as Node2D
		if s.get_meta("sinks", false):
			_start_sink(cell)
		elif not s.has_meta("bob"):
			_last_safe = center(cell)
	elif not oil_rect.has_point(cell) or cell in dry_cells or (drained and cell in causeway):
		_last_safe = center(cell)


func _landable(cell: Vector2i) -> bool:
	return walk_rect.has_point(cell) and not is_oil(cell)


func _input_dir() -> Vector2i:
	var v := Input.get_vector("ControllerLeftMovement", "ControllerRightMovement", "ControllerUpMovement", "ControllerDownMovement")
	if v == Vector2.ZERO:
		return Vector2i.ZERO
	if absf(v.x) > absf(v.y):
		return Vector2i(int(signf(v.x)), 0)
	return Vector2i(0, int(signf(v.y)))


func _hop(target: Vector2i) -> void:
	_busy = true
	GameState.lock(&"hop")
	hopped.emit()
	_sound(HOP_SOUND, -2.0, 1.3)
	var from := _player.global_position
	var to := center(target)
	var spr := _player.get_node_or_null("AnimatedSprite2D") as Node2D
	var base_y := spr.position.y if spr else 0.0
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		_player.global_position = from.lerp(to, k)
		if spr:
			spr.position.y = base_y - sin(k * PI) * HOP_HEIGHT, 0.0, 1.0, HOP_TIME)
	await t.finished
	if spr:
		spr.position.y = base_y
	GameState.unlock(&"hop")
	_busy = false


func _fall() -> void:
	_busy = true
	GameState.lock(&"hop")
	fell.emit()
	splash(_player.global_position, 1.0)
	_sound(SPLASH_SOUND, 0.0, 0.6)
	_shake(0.2, 2.5)
	var spr := _player.get_node_or_null("AnimatedSprite2D") as Node2D
	var base_y := spr.position.y if spr else 0.0
	if spr:
		var t := create_tween()
		t.tween_property(spr, "position:y", base_y + 8.0, 0.3)
		t.parallel().tween_property(spr, "modulate", Color(0.2, 0.18, 0.25, 0.0), 0.3)
		await t.finished
	await get_tree().create_timer(0.25).timeout
	_player.global_position = _last_safe
	if spr:
		spr.position.y = base_y
		var back := create_tween()
		back.tween_property(spr, "modulate", Color.WHITE, 0.25)
		await back.finished
	GameState.unlock(&"hop")
	_busy = false


func _start_sink(cell: Vector2i) -> void:
	if _sinking.has(cell) or _sunk.has(cell):
		return
	_sinking[cell] = true
	var s := _stones[cell] as Node2D
	var home: Vector2 = s.get_meta("home")
	var t := create_tween()
	for k in 5:
		t.tween_property(s, "position:x", home.x + (1.5 if k % 2 == 0 else -1.5), SINK_DELAY / 5.0)
	t.tween_property(s, "position", home + Vector2(0, 4), SINK_TIME)
	t.parallel().tween_property(s, "modulate", Color(0.3, 0.28, 0.35, 0.0), SINK_TIME)
	t.tween_callback(func() -> void:
		_sunk[cell] = true
		_sinking.erase(cell)
		splash(center(cell), 0.5)
		_sound(SPLASH_SOUND, -8.0, 0.8))
	t.tween_interval(RISE_DELAY)
	t.tween_property(s, "position", home, 0.4)
	t.parallel().tween_property(s, "modulate", Color.WHITE, 0.4)
	t.tween_callback(func() -> void: _sunk.erase(cell))


func _on_crate_pushed(c: PushBlock) -> void:
	var cell := cell_of(c.global_position + Vector2(0, -8))
	if c.has_meta("cell"):
		# Only a reset moves a sunk crate: it goes back to the shore
		if c.position.distance_to(c.start) < 1.0:
			_unsettle_crate(c)
	elif is_oil(cell):
		_settle_crate(c, cell)


func _settle_crate(c: PushBlock, cell: Vector2i) -> void:
	c.position = Vector2(cell.x * TILE + 8, (cell.y + 1) * TILE)
	_crate_solid(c, false)
	c.z_index = -1
	c.set_meta("cell", cell)
	c.set_meta("home", c.position)
	_stones[cell] = c
	var spr := c.get_node("Sprite2D") as Sprite2D
	var t := create_tween()
	t.tween_property(spr, "position:y", -1.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(spr, "modulate", Color(0.55, 0.45, 0.4), 0.25)
	splash(center(cell), 1.0)
	_sound(SPLASH_SOUND, 0.0, 0.55)
	_shake(0.2, 2.5)
	crate_landed.emit()


func _unsettle_crate(c: PushBlock) -> void:
	_stones.erase(c.get_meta("cell"))
	c.remove_meta("cell")
	_crate_solid(c, true)
	c.z_index = 0
	var spr := c.get_node("Sprite2D") as Sprite2D
	spr.position.y = -8.0
	spr.modulate = c.get_meta("tint", Color.WHITE)


func _crate_solid(c: PushBlock, on: bool) -> void:
	(c.get_node("CollisionShape2D") as CollisionShape2D).set_deferred("disabled", not on)
	(c.get_node("InteractionZone") as Area2D).set_deferred("monitoring", on)
	if not on:
		c.set_prompt_visible(false)
		if is_instance_valid(_player) and _player.has_method("remove_interactable"):
			_player.remove_interactable(c)


func drain(animated: bool) -> void:
	drained = true
	for cell: Vector2i in _stones:
		if cell in causeway:
			(_stones[cell] as Node2D).hide()
	var layer := get_node_or_null(causeway_layer) as CanvasItem
	if layer == null:
		return
	if not animated:
		layer.hide()
		return
	var t := create_tween()
	t.tween_property(layer, "modulate:a", 0.0, 1.6)
	t.tween_callback(layer.hide)
	await t.finished


func splash(at: Vector2, size: float) -> void:
	var s := Sprite2D.new()
	s.texture = SPLASH
	s.hframes = 12
	s.modulate = OIL_SPLASH
	s.scale = Vector2(size, size)
	s.position = at + Vector2(0, -10 * size)
	s.z_index = 5
	get_parent().add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "frame", 11, 0.5)
	t.tween_callback(s.queue_free)


func _sound(stream: AudioStream, db: float, pitch: float) -> void:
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
