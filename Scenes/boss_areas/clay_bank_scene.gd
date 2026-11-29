extends Node

const SHALLOWS_LAYER := 2


func _ready() -> void:
	var player := get_parent().get_node_or_null("player") as CollisionObject2D
	if player:
		player.set_collision_mask_value(SHALLOWS_LAYER, true)
