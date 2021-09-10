extends KinematicBody2D

var velocity: Vector2 = Vector2.ZERO

signal grounded_update(is_grounded)

#bools
var is_grounded: bool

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

func _physics_process(delta: float) -> void:
	velocity.y += get_gravity() * delta
	
	if get_move_direction() != 0:
		velocity.x += get_move_direction() * acceleration * delta
		velocity.x = clamp(velocity.x, -max_speed, max_speed)
	
	if is_on_floor():
		if get_move_direction() == 0:
			velocity.x = lerp(velocity.x, 0, ground_friction)
		if Input.is_action_just_pressed("jump"):
			velocity.y = get_jump_velocity()
	else:
		if get_move_direction() == 0:
			velocity.x = lerp(velocity.x, 0, air_resistance)
		if Input.is_action_just_released("jump") && velocity.y < get_jump_velocity() / 4:
			velocity.y = get_jump_velocity() / 4
	
	velocity = move_and_slide(velocity, Vector2.UP)
	
	#animations
	if get_move_direction() != 0:
		sprite.flip_h = get_move_direction() < 0
	
	if !is_on_floor():
		if velocity.y < 0:
			animation_player.play("jump")
		elif velocity.y > 0:
			animation_player.play("fall")
	else:
		if get_move_direction() != 0:
			animation_player.play("run")
		elif Input.is_action_pressed("down"):
			animation_player.play("duck")
		else:
			animation_player.play("idle")
	
	#camera
	var was_grounded = is_grounded
	is_grounded = is_on_floor()
	
	if was_grounded == null || is_grounded != was_grounded:
		emit_signal("grounded_update", is_grounded)

func get_gravity() -> float:
	var jump_gravity: float = ((-2.0 * jump_height) / (pow(jump_time_to_peak, 2))) * -1.0
	var fall_gravity: float = ((-2.0 * jump_height) / (pow(jump_time_to_fall, 2))) * -1.0
	
	return jump_gravity if velocity.y < 0.0 else fall_gravity

func get_jump_velocity() -> float:
	return ((2.0 * jump_height) / (jump_time_to_peak)) * -1.0

func get_move_direction() -> float:
	return round(Input.get_action_strength("right") - Input.get_action_strength("left"))
