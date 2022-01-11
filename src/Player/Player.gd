extends KinematicBody2D

var velocity: Vector2 = Vector2.ZERO

signal grounded_update(is_grounded)
signal died

export var initial_spawn_position: Vector2

#bools
var is_alive: bool = true
var is_grounded: bool
var is_jumping: bool = false
var is_switching: bool = false
var can_move: bool = true
var can_drop: bool = false

#movement
export var acceleration: float = 512.0
export var max_speed: float = 96.0
export var ground_friction: float = 0.5
export var air_resistance: float = 0.2

#slope
var snap_direction = Vector2.DOWN
var snap_length = 8
var snap_vector = snap_direction * snap_length

#jump
export var jump_height: float = 40.0
export var jump_time_to_peak: float = 0.4
export var jump_time_to_fall: float = 0.3

#gamefeel
export (PackedScene) var particles_dust

#references
onready var sprite = $Sprite
onready var animation_player = $AnimationPlayer
onready var camera = $Camera2D
onready var coyote_timer = $CoyoteTimer
onready var buffer_timer = $BufferTimer
onready var platform_detector = $PlatformDetector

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
	
	velocity.y = move_and_slide_with_snap(velocity, snap_vector, Vector2.UP, true).y
	
	if is_on_floor() && snap_vector == Vector2.ZERO:
		snap_vector = snap_direction * snap_length
	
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
	if is_on_floor():
		snap_vector = Vector2.ZERO
		velocity.y = get_jump_velocity()
		is_jumping = true

func drop_through() -> void:
	if can_drop:
		set_collision_mask_bit(1, false)

func slide(floor_normal_x: float, floor_angle: float, delta: float) -> void:
	var slide_direction = sign(floor_normal_x)
	var slide_speed = floor_angle + 16
	
	velocity.x += slide_direction * acceleration * slide_speed * delta
	
	print(velocity.x)
	
	pass

func die() -> void:
	is_alive = false
	emit_signal("died")

func get_gravity() -> float:
	var jump_gravity: float = ((-2.0 * jump_height) / (pow(jump_time_to_peak, 2))) * -1.0
	var fall_gravity: float = ((-2.0 * jump_height) / (pow(jump_time_to_fall, 2))) * -1.0
	
	return jump_gravity if velocity.y < 0.0 else fall_gravity

func get_jump_velocity() -> float:
	return ((2.0 * jump_height) / (jump_time_to_peak)) * -1.0

func get_move_direction() -> float:
	return round(Input.get_action_strength("right") - Input.get_action_strength("left"))

func _on_GroundTypeDetector_body_entered(body: Node) -> void:
	if body.is_in_group("drop_through"):
		can_drop = true

func _on_GroundTypeDetector_body_exited(body: Node) -> void:
	if body.is_in_group("drop_through"):
		can_drop = false
		set_collision_mask_bit(1, true)
