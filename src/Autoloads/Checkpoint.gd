extends Node

var current_checkpoint_position := Vector2(32, 132)

func update_checkpoint(new_checkpoint_position: Vector2) -> void:
	current_checkpoint_position = new_checkpoint_position
