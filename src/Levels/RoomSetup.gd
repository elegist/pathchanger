extends Area2D

onready var top_left = $CameraLimits/TopLeft
onready var bottom_right = $CameraLimits/BottomRight
onready var checkpoint = $Checkpoint/Position

func _on_RoomSetup_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.camera.update_limits(top_left, bottom_right)
		Checkpoint.update_checkpoint(checkpoint.global_position)
