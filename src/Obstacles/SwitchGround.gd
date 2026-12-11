extends TileMapLayer

@export var is_active: bool = false


func _ready() -> void:
	_apply_state()


func switch() -> void:
	is_active = not is_active
	_apply_state()


func _apply_state() -> void:
	collision_enabled = is_active
	modulate.a = 1.0 if is_active else 0.25
