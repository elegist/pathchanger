extends KinematicBody2D

var velocity: Vector2 = Vector2.ZERO

signal grounded_update(is_grounded)

#bools
var is_grounded: bool
var is_jumping: bool = false
var can_drop: bool = false

#movement
export var acceleration: float = 512.0
export var max_speed: float = 96.0
export var ground_friction: float = 0.5
export var air_resistance: float = 0.2

#jump
export var jump_height: float = 40.0
export var jump_time_to_peak: float = 0.4
export var jump_time_to_fall: float = 0.3

#references
onready var sprite = $Sprite
onready var animation_player = $AnimationPlayer
onready var camera = $Camera2D
onready var coyote_timer = $CoyoteTimer
onready var buffer_timer = $BufferTimer
onready var camera_limits_tween = $CameraLimitsTween

func apply_gravity(delta: float) ->void:
	velocity.y += get_gravity() * delta
	if is_jumping && velocity.y >= 0:
		is_jumping = false

func apply_movement(_delta: float) -> void:
	if is_on_floor():
		if get_move_direction() == 0:
			velocity.x = lerp(velocity.x, 0, ground_friction)
	else:
		if get_move_direction() == 0:
			velocity.x = lerp(velocity.x, 0, air_resistance)
	
	velocity = move_and_slide(velocity, Vector2.UP)
	if is_on_floor() && !buffer_timer.is_stopped():
		buffer_timer.stop()
		jump()
	
	#camera
	var was_grounded = is_grounded
	is_grounded = is_on_floor()
	
	if was_grounded == null || is_grounded != was_grounded:
		emit_signal("grounded_update", is_grounded)

func handle_move_input(delta: float) -> void:
	if get_move_direction() != 0:
		velocity.x += get_move_direction() * acceleration * delta
		velocity.x = clamp(velocity.x, -max_speed, max_speed)
	
	if get_move_direction() != 0:
		sprite.flip_h = get_move_direction() < 0

func jump() -> void:
	velocity.y = get_jump_velocity()
	is_jumping = true

func drop_through() -> void:
	if can_drop:
		set_collision_mask_bit(1, false)

func die() -> void:
	print("DED")

func get_gravity() -> float:
	var jump_gravity: float = ((-2.0 * jump_height) / (pow(jump_time_to_peak, 2))) * -1.0
	var fall_gravity: float = ((-2.0 * jump_height) / (pow(jump_time_to_fall, 2))) * -1.0
	
	return jump_gravity if velocity.y < 0.0 else fall_gravity

func get_jump_velocity() -> float:
	return ((2.0 * jump_height) / (jump_time_to_peak)) * -1.0

func get_move_direction() -> float:
	return round(Input.get_action_strength("right") - Input.get_action_strength("left"))

func update_camera_limits(top_left: Position2D, bottom_right: Position2D) -> void:
	var scroll_duration = 0.9
	var trans_type = Tween.TRANS_QUINT
	var ease_type = Tween.EASE_IN_OUT
	
	camera_limits_tween.interpolate_property(camera, "limit_left", camera.limit_left, top_left.position.x, scroll_duration, trans_type, ease_type)
	camera_limits_tween.interpolate_property(camera, "limit_top", camera.limit_top, top_left.position.y, scroll_duration, trans_type, ease_type)
	camera_limits_tween.interpolate_property(camera, "limit_right", camera.limit_right, bottom_right.position.x, scroll_duration, trans_type, ease_type)
	camera_limits_tween.interpolate_property(camera, "limit_bottom", camera.limit_bottom, bottom_right.position.y, scroll_duration, trans_type, ease_type)
	camera_limits_tween.start()

func _on_GroundTypeDetector_body_entered(body: Node) -> void:
	if body.is_in_group("drop_through"):
		can_drop = true

func _on_GroundTypeDetector_body_exited(body: Node) -> void:
	if body.is_in_group("drop_through"):
		can_drop = false
		set_collision_mask_bit(1, true)
