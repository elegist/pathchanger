extends Area2D
class_name RoomSetup

onready var top_left = $CameraLimits/TopLeft
onready var bottom_right = $CameraLimits/BottomRight

func _on_RoomSetup_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.update_camera_limits(top_left, bottom_right)
