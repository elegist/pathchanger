extends CharacterBody2D

signal grounded_update(is_grounded: bool)
signal died

@export var initial_spawn_position: Vector2

#bools
var is_alive: bool = true
var is_grounded: bool = false
var is_jumping: bool = false
var is_switching: bool = false
var can_move: bool = true
var can_drop: bool = false

#movement
@export var acceleration: float = 512.0
@export var max_speed: float = 96.0
@export var ground_friction: float = 0.5
@export var air_resistance: float = 0.2

#jump
@export var jump_height: float = 40.0
@export var jump_time_to_peak: float = 0.4
@export var jump_time_to_fall: float = 0.3

#gamefeel
@export var particles_dust: PackedScene

#references
@onready var sprite: Sprite2D = $Sprite
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var camera: Camera2D = $Camera2D
@onready var coyote_timer: Timer = $CoyoteTimer
@onready var buffer_timer: Timer = $BufferTimer
@onready var platform_detector: RayCast2D = $PlatformDetector


func apply_gravity(delta: float) -> void:
	velocity.y += get_current_gravity() * delta
	if is_jumping and velocity.y >= 0.0:
		is_jumping = false


func apply_movement(_delta: float) -> void:
	if get_move_direction() == 0.0:
		var friction := ground_friction if is_on_floor() else air_resistance
		velocity.x = lerpf(velocity.x, 0.0, friction)

	var intended_x := velocity.x
	move_and_slide()
	velocity.x = intended_x

	if is_on_floor() and not buffer_timer.is_stopped():
		buffer_timer.stop()
		jump()

	#camera
	var was_grounded := is_grounded
	is_grounded = is_on_floor()
	if is_grounded != was_grounded:
		grounded_update.emit(is_grounded)


func handle_move_input(delta: float) -> void:
	var direction := get_move_direction()
	if direction != 0.0:
		velocity.x = clampf(velocity.x + direction * acceleration * delta, -max_speed, max_speed)
		sprite.flip_h = direction < 0.0


func jump(ignore_floor: bool = false) -> void:
	if is_on_floor() or ignore_floor:
		velocity.y = get_jump_velocity()
		is_jumping = true


func drop_through() -> void:
	if can_drop:
		set_collision_mask_value(2, false)


func slide(floor_normal_x: float, floor_angle: float, delta: float) -> void:
	var slide_direction := signf(floor_normal_x)
	var slide_speed := floor_angle + 16.0
	velocity.x += slide_direction * acceleration * slide_speed * delta


func die() -> void:
	is_alive = false
	died.emit()


func get_current_gravity() -> float:
	var jump_gravity := (2.0 * jump_height) / pow(jump_time_to_peak, 2)
	var fall_gravity := (2.0 * jump_height) / pow(jump_time_to_fall, 2)
	return jump_gravity if velocity.y < 0.0 else fall_gravity


func get_jump_velocity() -> float:
	return -(2.0 * jump_height) / jump_time_to_peak


func get_move_direction() -> float:
	return roundf(Input.get_axis("left", "right"))


func _on_GroundTypeDetector_body_entered(body: Node2D) -> void:
	if body.is_in_group("drop_through"):
		can_drop = true


func _on_GroundTypeDetector_body_exited(body: Node2D) -> void:
	if body.is_in_group("drop_through"):
		can_drop = false
		set_collision_mask_value(2, true)
