extends StateMachine

var _animation_paused_by_camera := false


func _ready() -> void:
	add_state("idle")
	add_state("run")
	add_state("jump")
	add_state("fall")
	add_state("duck")
	add_state("slide")
	add_state("switch")
	add_state("dead")
	_setup.call_deferred()


func _setup() -> void:
	parent.animation_player.animation_finished.connect(_on_animation_finished)
	set_state(states.idle)


func _input(event: InputEvent) -> void:
	if state == null:
		return

	if event.is_action_pressed("jump"):
		if state == states.duck:
			parent.drop_through()
		else:
			var coyote_jump: bool = not parent.coyote_timer.is_stopped()
			if state in [states.idle, states.run] or coyote_jump:
				parent.coyote_timer.stop()
				parent.jump(coyote_jump)
			else:
				parent.buffer_timer.start()

	if state in [states.jump, states.switch]:
		if event.is_action_released("jump") and parent.velocity.y < parent.get_jump_velocity() / 4:
			parent.velocity.y = parent.get_jump_velocity() / 4

	if event.is_action_pressed("switch"):
		parent.is_switching = true


func state_logic(delta: float) -> void:
	if Input.is_action_just_pressed("debug_reset"):
		get_tree().reload_current_scene()
		return

	var anim: AnimationPlayer = parent.animation_player

	if not parent.can_move:
		if anim.is_playing() and anim.current_animation != "switch":
			anim.pause()
			_animation_paused_by_camera = true
		return

	if _animation_paused_by_camera:
		anim.play()
		_animation_paused_by_camera = false

	if state in [states.duck, states.slide]:
		parent.velocity.x = lerpf(parent.velocity.x, 0.0, 0.05)
	else:
		parent.handle_move_input(delta)
	parent.apply_gravity(delta)
	parent.apply_movement(delta)

	if state == states.slide:
		parent.slide(parent.get_floor_normal().x, parent.get_floor_angle(), delta)


func get_transition(_delta: float):
	match state:
		states.idle:
			if not parent.is_alive:
				return states.dead
			if parent.is_switching:
				return states.switch
			else:
				if not parent.is_on_floor():
					if parent.velocity.y < 0:
						return states.jump
					elif parent.velocity.y > 0:
						return states.fall
				elif abs(parent.velocity.x) >= 8:
					return states.run
				elif Input.is_action_pressed("down"):
					return states.duck
		states.run:
			if not parent.is_alive:
				return states.dead
			if parent.is_switching:
				return states.switch
			else:
				if not parent.is_on_floor():
					if parent.velocity.y < 0:
						return states.jump
					elif parent.velocity.y > 0:
						return states.fall
				elif abs(parent.velocity.x) < 8:
					return states.idle
				elif Input.is_action_pressed("down"):
					return states.duck
		states.jump:
			if not parent.is_alive:
				return states.dead
			if parent.is_switching:
				return states.switch
			else:
				if parent.is_on_floor():
					return states.idle
				elif parent.velocity.y >= 0:
					return states.fall
		states.fall:
			if not parent.is_alive:
				return states.dead
			if parent.is_switching:
				return states.switch
			else:
				if parent.is_on_floor():
					return states.idle
				elif parent.velocity.y < 0:
					return states.jump
		states.duck:
			if not parent.is_alive:
				return states.dead
			if parent.get_floor_angle() != 0:
				return states.slide
			if Input.is_action_just_released("down"):
				if not parent.is_on_floor():
					return states.fall
				elif abs(parent.velocity.x) < 8:
					return states.idle
				elif abs(parent.velocity.x) >= 8:
					return states.run
		states.slide:
			if not parent.is_alive:
				return states.dead
			if parent.get_floor_angle() == 0:
				if Input.is_action_pressed("down"):
					return states.duck
				else:
					if not parent.is_on_floor():
						return states.fall
					elif abs(parent.velocity.x) < 8:
						return states.idle
					elif abs(parent.velocity.x) >= 8:
						return states.run
			else:
				if Input.is_action_just_released("down"):
					if not parent.is_on_floor():
						return states.fall
					elif abs(parent.velocity.x) < 8:
						return states.idle
					elif abs(parent.velocity.x) >= 8:
						return states.run
		states.switch:
			if not parent.is_alive:
				return states.dead
			if not parent.is_switching:
				if not parent.is_on_floor():
					if parent.velocity.y < 0:
						return states.jump
					elif parent.velocity.y > 0:
						return states.fall
				else:
					if abs(parent.velocity.x) < 8:
						return states.idle
					elif abs(parent.velocity.x) >= 8:
						return states.run
	return null


func enter_state(new_state, old_state) -> void:
	match new_state:
		states.idle:
			parent.animation_player.play("idle")
		states.run:
			parent.animation_player.play("run")
			_spawn_dust()
		states.jump:
			parent.animation_player.play("jump")
			_spawn_dust()
		states.fall:
			parent.animation_player.play("fall")
			if old_state != states.jump:
				parent.coyote_timer.start()
		states.duck:
			parent.animation_player.play("duck")
		states.slide:
			pass
		states.switch:
			parent.animation_player.play("switch")
			get_tree().call_group("switch_object", "switch")
		states.dead:
			parent.can_move = false


func exit_state(_old_state, _new_state) -> void:
	pass


func _spawn_dust() -> void:
	var dust: GPUParticles2D = parent.particles_dust.instantiate()
	dust.emitting = true
	parent.add_child(dust)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"switch":
		parent.is_switching = false
