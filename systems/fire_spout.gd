class_name FireSpout
extends Node2D
## A vent in a kiln wall that spits a fireball down its lane on a steady beat. The mouth glows just
## before each shot. A fireball stops at the first solid thing it meets (wall, urn, gate); if that
## is the player, player_hit is emitted.

signal player_hit

const FIREBALL := preload("res://assets/effects/ninja_adventure/Projectile/Fireball.png")
const PUFF := preload("res://assets/effects/ninja_adventure/Particle/Fire.png")
const WHOOSH := preload("res://assets/audio/ninja_adventure/Sounds/Elemental/Fireball.wav")
const WARN_TIME := 0.5
const HOT := Color(2.4, 1.6, 0.7)

@export var dir := Vector2i.RIGHT
@export var period := 2.6
@export var offset := 0.0
@export var speed := 90.0

var active := true
var _clock := 0.0
var _shape := CircleShape2D.new()


func _ready() -> void:
	_clock = offset
	_shape.radius = 5.0


func _process(delta: float) -> void:
	if not active or GameState.is_locked():
		return
	var before := fposmod(_clock, period)
	_clock += delta
	var now := fposmod(_clock, period)
	var mouth := get_node_or_null("Mouth") as CanvasItem
	if mouth:
		mouth.modulate = Color.WHITE.lerp(HOT, clampf((now - (period - WARN_TIME)) / WARN_TIME, 0.0, 1.0))
	if now < before:
		_fire()


## Puts the vent out for good (the maze is solved).
func stop() -> void:
	active = false
	var mouth := get_node_or_null("Mouth") as CanvasItem
	if mouth:
		create_tween().tween_property(mouth, "modulate", Color(0.35, 0.3, 0.3), 0.6)


func _fire() -> void:
	var ball := Sprite2D.new()
	ball.texture = FIREBALL
	ball.hframes = 4
	# The picture's flame trails down-left, so it points up-right by default
	ball.rotation = Vector2(dir).angle() + PI / 4.0
	ball.z_index = 4
	_layer().add_child(ball)
	ball.global_position = global_position + Vector2(dir) * 16.0
	var p := AudioStreamPlayer.new()
	p.stream = WHOOSH
	p.volume_db = -12.0
	p.pitch_scale = randf_range(0.9, 1.1)
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	_fly(ball)


func _fly(ball: Sprite2D) -> void:
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = _shape
	q.collide_with_areas = false
	var t := 0.0
	while is_instance_valid(ball) and is_inside_tree():
		await get_tree().physics_frame
		if not is_instance_valid(ball):
			return
		if not is_inside_tree():
			ball.queue_free()
			return
		var d := get_physics_process_delta_time()
		if not GameState.is_locked():
			ball.position += Vector2(dir) * speed * d
			t += d
		ball.frame = int(t * 12.0) % 4
		q.transform = Transform2D(0.0, ball.global_position)
		var hits := get_world_2d().direct_space_state.intersect_shape(q, 8)
		if hits.is_empty():
			continue
		for h in hits:
			if (h.collider as Node).is_in_group("player"):
				player_hit.emit()
				break
		_puff(ball.global_position)
		ball.queue_free()
		return


## Fireballs and puffs go on the level itself, not among the vents.
func _layer() -> Node:
	return owner if owner else get_parent().get_parent()


func _puff(at: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = PUFF
	s.hframes = 8
	s.z_index = 4
	_layer().add_child(s)
	s.global_position = at
	var t := s.create_tween()
	t.tween_property(s, "frame", 7, 0.35)
	t.tween_callback(s.queue_free)
