extends Camera2D

@export var look_ahead_factor: float = 0.3
@export var scroll_duration: float = 1.0
var trans_type := Tween.TRANS_QUINT
var ease_type := Tween.EASE_IN_OUT

var facing: float = 0.0
var _limit_tween: Tween

@onready var previous_camera_position: Vector2 = get_target_position()


func _process(_delta: float) -> void:
	check_facing()
	previous_camera_position = get_target_position()


func check_facing() -> void:
	var new_facing := signf(get_target_position().x - previous_camera_position.x)
	if new_facing != 0.0 and facing != new_facing:
		facing = new_facing
		var target_offset := get_viewport_rect().size.x * look_ahead_factor * facing
		position.x = lerpf(position.x, target_offset, 0.5)


# Godot 4 removed the Tween node; a SceneTreeTween replaces the old LimitTween child.
func update_limits(rect: Rect2) -> void:
	if _limit_tween and _limit_tween.is_valid():
		_limit_tween.kill()
	_limit_tween = create_tween().set_parallel().set_trans(trans_type).set_ease(ease_type)
	_limit_tween.tween_property(self, "limit_left", int(rect.position.x), scroll_duration)
	_limit_tween.tween_property(self, "limit_top", int(rect.position.y), scroll_duration)
	_limit_tween.tween_property(self, "limit_right", int(rect.end.x), scroll_duration)
	_limit_tween.tween_property(self, "limit_bottom", int(rect.end.y), scroll_duration)
	_limit_tween.finished.connect(_on_limit_tween_finished)
	owner.can_move = false


func _on_Player_grounded_update(is_grounded: bool) -> void:
	drag_vertical_enabled = not is_grounded


func _on_limit_tween_finished() -> void:
	owner.can_move = true
