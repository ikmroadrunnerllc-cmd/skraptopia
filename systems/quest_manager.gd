extends Node

signal quest_started(quest: QuestData)
signal quest_progressed(quest: QuestData, count: int)
signal quest_ready(quest: QuestData)
signal quest_completed(quest: QuestData)

enum State { NOT_STARTED, ACTIVE, READY_TO_TURN_IN, COMPLETED }

var _defs: Dictionary = {}
var _states: Dictionary = {}
var _progress: Dictionary = {}


func _ready() -> void:
	GameState.enemy_defeated.connect(_on_enemy_defeated)
	GameState.flag_set.connect(func(_id: StringName) -> void: _check_flags())


func to_save() -> Dictionary:
	var defs := {}
	for id: StringName in _defs:
		defs[id] = (_defs[id] as QuestData).resource_path
	return {"defs": defs, "states": _states.duplicate(), "progress": _progress.duplicate()}


func load_save(data: Dictionary) -> void:
	_defs.clear()
	for id: StringName in data.defs:
		_defs[id] = load(data.defs[id])
	_states = data.states.duplicate()
	_progress = data.progress.duplicate()


func get_state(id: StringName) -> State:
	return _states.get(id, State.NOT_STARTED)


func get_progress(id: StringName) -> int:
	return _progress.get(id, 0)


func get_known_quests() -> Array[QuestData]:
	var out: Array[QuestData] = []
	for id: StringName in _defs:
		out.append(_defs[id])
	return out


func accept(quest: QuestData) -> void:
	if quest == null or get_state(quest.id) != State.NOT_STARTED:
		return
	_defs[quest.id] = quest
	_states[quest.id] = State.ACTIVE
	_progress[quest.id] = 0
	quest_started.emit(quest)
	_check_flags()


func complete(id: StringName) -> void:
	if get_state(id) != State.READY_TO_TURN_IN:
		return
	_states[id] = State.COMPLETED
	var quest: QuestData = _defs[id]
	GameState.add_exp(quest.reward_exp)
	GameState.add_buttons(quest.reward_buttons)
	quest_completed.emit(quest)
	if quest.completion_flag != &"":
		GameState.set_flag(quest.completion_flag)


func _on_enemy_defeated(enemy_id: StringName) -> void:
	for id: StringName in _defs:
		var quest: QuestData = _defs[id]
		if get_state(id) != State.ACTIVE or quest.target_enemy_id != enemy_id:
			continue
		_progress[id] = mini(get_progress(id) + 1, quest.required_count)
		quest_progressed.emit(quest, _progress[id])
		if _progress[id] >= quest.required_count:
			_set_ready(id)


func _check_flags() -> void:
	for id: StringName in _defs.keys():
		var quest: QuestData = _defs[id]
		if get_state(id) != State.ACTIVE or quest.required_flags.is_empty():
			continue
		var count := quest.required_flags.filter(func(f: StringName) -> bool: return GameState.has_flag(f)).size()
		if count != get_progress(id):
			_progress[id] = count
			quest_progressed.emit(quest, count)
		if count >= quest.required_flags.size():
			_set_ready(id)


func _set_ready(id: StringName) -> void:
	var quest: QuestData = _defs[id]
	_states[id] = State.READY_TO_TURN_IN
	quest_ready.emit(quest)
	if quest.auto_complete:
		complete(id)
