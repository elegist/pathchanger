extends Control

onready var collision = $Area2D/CollisionShape2D

func _ready() -> void:
	collision.shape.extents.x = get_rect().size.x / 2
	collision.shape.extents.y = get_rect().size.y / 2
	collision.position = collision.shape.extents
	pass

func _on_Area2D_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.get_node_or_null("Camera2D").update_limits(get_rect())
