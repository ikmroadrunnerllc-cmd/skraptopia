class_name UsePoint
extends Signpost

signal used


func interact(_player: Node2D) -> void:
	used.emit()
