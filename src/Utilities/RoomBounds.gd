extends Control

@onready var collision: CollisionShape2D = $Area2D/CollisionShape2D


func _ready() -> void:
	var shape := collision.shape as RectangleShape2D
	shape.size = size
	collision.position = size / 2.0


func _on_Area2D_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var player_camera = body.get_node_or_null("Camera2D")
		if player_camera:
			player_camera.update_limits(get_rect())
