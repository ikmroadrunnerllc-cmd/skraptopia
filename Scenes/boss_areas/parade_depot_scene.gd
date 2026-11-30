extends Node

var _gate: Node2D


func _ready() -> void:
	_gate = get_parent().get_node("YardGate") as Node2D
	QuestManager.quest_started.connect(func(_q: QuestData) -> void: _sync())
	_sync()


func _sync() -> void:
	var open := QuestManager.get_state(&"platform_pass") != QuestManager.State.NOT_STARTED
	_gate.visible = not open
	_gate.process_mode = Node.PROCESS_MODE_DISABLED if open else Node.PROCESS_MODE_INHERIT
