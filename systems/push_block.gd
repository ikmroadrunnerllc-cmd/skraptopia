class_name PushBlock
extends Signpost

signal pushed

const TILE := 16.0

@export var reset_stone: bool = false
@export var slide: bool = false
@export var reset_target: NodePath = ^""
@export var reset_question: String = ""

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
	if step == Vector2.ZERO:
		return
	var tiles := 0
	while tiles < 40 and not test_move(global_transform.translated(step * TILE * tiles), step * TILE):
		tiles += 1
		if not slide:
			break
	if tiles == 0:
		return
	GameState.lock(&"push")
	var t := create_tween()
	t.tween_property(self, "position", position + step * TILE * tiles, 0.15 if tiles == 1 else 0.07 * tiles)
	await t.finished
	GameState.unlock(&"push")
	pushed.emit()


func _ask_reset() -> void:
	var ask := DialogueData.new()
	if reset_question != "":
		ask.lines.append(reset_question)
	else:
		ask.lines.append("Put this urn back where it started?" if reset_target != ^"" else "Put the blocks back where they started?")
	ask.choices.append("Yes")
	ask.choices.append("No")
	if await Dialogue.play(ask) == 0:
		if reset_target != ^"":
			var b := get_node(reset_target) as PushBlock
			b.position = b.start
			b.pushed.emit()
		else:
			get_parent().reset()
