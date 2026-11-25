class_name EquipmentData
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export_enum("weapon", "head", "body", "feet", "accessory") var slot: String = "weapon"
@export var users: Array[StringName] = []
@export var stats: Dictionary[String, int] = {}
@export var effect: StringName = &""
@export var chance: float = 0.0
@export var bane: StringName = &""
@export var set_id: StringName = &""
@export var price: int = 0
@export var unlock_flag: StringName = &""
@export var icon: Texture2D
@export var tint: Color = Color.WHITE


func fits(member: StringName) -> bool:
	return users.is_empty() or member in users
