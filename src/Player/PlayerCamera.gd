extends Camera2D

export var look_ahead_factor: float = 0.2

var facing = 0
onready var previous_camera_position = get_camera_position()

onready var shift_tween = $ShiftTween

func _process(_delta: float) -> void:
	check_facing()
	previous_camera_position = get_camera_position()

func check_facing() -> void:
	var new_facing = sign(get_camera_position().x - previous_camera_position.x)
	if new_facing != 0 && facing != new_facing:
		facing = new_facing
		var target_offset = get_viewport_rect().size.x * look_ahead_factor * facing
		position.x = lerp(position.x, target_offset, 0.5)
		

func _on_Player_grounded_update(is_grounded) -> void:
	drag_margin_v_enabled = !is_grounded
