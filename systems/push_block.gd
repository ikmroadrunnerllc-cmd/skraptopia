class_name PushBlock
extends Signpost

signal pushed

const TILE := 16.0

@export var reset_stone: bool = false

var start := Vector2.ZERO


func _ready() -> void:
	super()
	start = position


func interact(player: Node2D) -> void:
	if reset_stone:
		await _ask_reset()
		return
	var d := global_position - player.global_position
	var step := Vector2(signf(d.x), 0.0) if absf(d.x) > absf(d.y) else Vector2(0.0, signf(d.y))
	if step == Vector2.ZERO or test_move(global_transform, step * TILE):
		return
	GameState.lock(&"push")
	var t := create_tween()
	t.tween_property(self, "position", position + step * TILE, 0.15)
	await t.finished
	GameState.unlock(&"push")
	pushed.emit()


func _ask_reset() -> void:
	var ask := DialogueData.new()
	ask.lines.append("Put the blocks back where they started?")
	ask.choices.append("Yes")
	ask.choices.append("No")
	if await Dialogue.play(ask) == 0:
		get_parent().reset()
