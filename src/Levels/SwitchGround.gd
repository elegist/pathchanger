extends TileMap

export var is_active: bool

func _ready() -> void:
	if is_active:
		set_collision_layer_bit(3, true)
		modulate.a = 1.0
	else:
		set_collision_layer_bit(3, false)
		modulate.a = 0.25

func switch():
	is_active = !is_active
	if is_active:
		set_collision_layer_bit(3, true)
		modulate.a = 1.0
	else:
		set_collision_layer_bit(3, false)
		modulate.a = 0.25
