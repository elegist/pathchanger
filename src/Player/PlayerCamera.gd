extends Camera2D

export var look_ahead_factor: float = 0.3
export var scroll_duration = 1.0
var trans_type = Tween.TRANS_QUINT
var ease_type = Tween.EASE_IN_OUT

var facing = 0
onready var previous_camera_position = get_camera_position()

onready var shift_tween = $ShiftTween
onready var limit_tween = $LimitTween

func _process(_delta: float) -> void:
	check_facing()
	previous_camera_position = get_camera_position()
	

func check_facing() -> void:
	var new_facing = sign(get_camera_position().x - previous_camera_position.x)
	if new_facing != 0 && facing != new_facing:
		facing = new_facing
		var target_offset = get_viewport_rect().size.x * look_ahead_factor * facing
		position.x = lerp(position.x, target_offset, 0.5)

func update_limits(top_left: Position2D, bottom_right: Position2D) -> void:
	limit_tween.interpolate_property(self, "limit_left", limit_left, top_left.position.x, scroll_duration, trans_type, ease_type)
	limit_tween.interpolate_property(self, "limit_top", limit_top, top_left.position.y, scroll_duration, trans_type, ease_type)
	limit_tween.interpolate_property(self, "limit_right", limit_right, bottom_right.position.x, scroll_duration, trans_type, ease_type)
	limit_tween.interpolate_property(self, "limit_bottom", limit_bottom, bottom_right.position.y, scroll_duration, trans_type, ease_type)
	limit_tween.start()
	owner.can_move = false

func _on_Player_grounded_update(is_grounded) -> void:
	drag_margin_v_enabled = !is_grounded

func _on_LimitTween_tween_all_completed() -> void:
	owner.can_move = true
