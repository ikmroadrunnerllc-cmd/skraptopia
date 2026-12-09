class_name OverworldEnemy
extends Area2D

@export var data: EnemyData
@export var encounter_id: String = ""
@export var group_pool: Array[EnemyData] = []
@export var look: Texture2D
@export var look_scale: float = 1.0
@export var breathe: bool = false
@export var look_frames: int = 1
@export var rustle: bool = false
@export var respawn_seconds: float = 0.0

## Random encounters show a little clay blob instead of a bush.
const ENCOUNTER_LOOK: Texture2D = preload("res://assets/characters/clay_enemies/encounter_blob.png")
const ENCOUNTER_FRAMES := 6
const ENCOUNTER_SCALE := 0.6

@onready var _sprite: Sprite2D = $Sprite2D

var _triggered: bool = true
var _anim_time: float = 0.0
var _animated: bool = false


func _ready() -> void:
	if GameState.is_defeated(encounter_id):
		if respawn_seconds <= 0.0:
			queue_free()
			return
		var wait := respawn_seconds - GameState.seconds_since_defeat(encounter_id)
		if wait > 0.0:
			hide()
			await get_tree().create_timer(wait).timeout
		GameState.forget_defeat(encounter_id)
		show()
	if rustle:
		look = ENCOUNTER_LOOK
		look_frames = ENCOUNTER_FRAMES
		look_scale = ENCOUNTER_SCALE
	if data and GameState.BOSS_LOOKS.has(data.id):
		# Area bosses share one map look with their cutscenes; a slow breath keeps the still picture alive.
		var boss := GameState.boss_look(data.id)
		_sprite.texture = boss.texture
		_sprite.scale = boss.scale
		_sprite.offset = boss.offset
		_sprite.material = boss.material
		boss.free()
		_start_breathing()
	elif look:
		_sprite.texture = look
		_sprite.scale = Vector2.ONE * look_scale
		_sprite.offset.y = -look.get_height() * 0.5 + 8.0 / look_scale
		if look_frames > 1:
			_sprite.hframes = look_frames
			_animated = true
		if breathe:
			_start_breathing()
	elif data and data.sprite_sheet:
		_sprite.texture = data.sprite_sheet
		_sprite.hframes = data.hframes
		_sprite.vframes = data.vframes
		_animated = true
	else:
		_sprite.hide()
		$Placeholder.show()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	while SceneManager.busy:
		await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	_triggered = get_overlapping_bodies().any(func(b: Node) -> bool: return b.is_in_group("player"))


func _process(delta: float) -> void:
	if not _animated:
		return
	_anim_time += delta
	_sprite.frame = int(_anim_time * 6.0) % _sprite.hframes


## A slow chest rise and a one-pixel bob, so a still picture looks alive.
func _start_breathing() -> void:
	var rest := _sprite.scale
	var t := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_sprite, "scale", Vector2(rest.x * 1.015, rest.y * 1.035), 0.9)
	t.parallel().tween_property(_sprite, "position:y", -1.0, 0.9)
	t.tween_property(_sprite, "scale", rest, 0.9)
	t.parallel().tween_property(_sprite, "position:y", 0.0, 0.9)


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player") and visible:
		_triggered = false


func _on_body_entered(body: Node) -> void:
	if _triggered or not visible or SceneManager.busy or not body.is_in_group("player"):
		return
	_triggered = true
	set_deferred("monitoring", false)
	var group: Array = [data]
	if not group_pool.is_empty():
		for i in randi_range(0, 2):
			group.append(group_pool.pick_random())
	SceneManager.start_battle(group, encounter_id)
