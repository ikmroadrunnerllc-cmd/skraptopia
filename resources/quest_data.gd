class_name QuestData
extends Resource

@export var id: StringName = &""
@export var title: String = ""
@export_multiline var description: String = ""
@export var target_enemy_id: StringName = &""
@export var required_count: int = 1
## Collect quests: progress is how many of these flags are set.
@export var required_flags: Array[StringName] = []
## Finishes as soon as it is ready, with no one to turn it in to.
@export var auto_complete: bool = false
## Set when the quest is completed, so the world can react (a gate opens, rocks rise).
@export var completion_flag: StringName = &""
@export var reward_exp: int = 0
@export var reward_buttons: int = 0
@export var offer_dialogue: DialogueData
@export var accepted_dialogue: DialogueData
@export var declined_dialogue: DialogueData
@export var active_dialogue: DialogueData
@export var ready_dialogue: DialogueData
@export var completed_dialogue: DialogueData
