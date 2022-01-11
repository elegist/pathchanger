extends StateMachine

func _ready() -> void:
	add_state("idle")
	add_state("run")
	add_state("jump")
	add_state("fall")
	add_state("duck")
	add_state("slide")
	add_state("switch")
	add_state("dead")
	call_deferred("set_state", states.idle)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		if state == states.duck:
			parent.drop_through()
		else:
			if [states.idle, states.run].has(state) || !parent.coyote_timer.is_stopped():
				parent.coyote_timer.stop() 
				parent.jump()
			else:
				parent.buffer_timer.start()
	
	if [states.jump, states.switch].has(state):
		if event.is_action_released("jump") && parent.velocity.y < parent.get_jump_velocity() / 4:
			parent.velocity.y = parent.get_jump_velocity() / 4
	
	if event.is_action_pressed("switch"):
		parent.is_switching = true

func state_logic(delta: float) -> void:
	if Input.is_action_just_pressed("debug_reset"):
		assert(get_tree().reload_current_scene() == OK)
	
	if !parent.can_move:
		if !parent.animation_player.current_animation == "switch":
			parent.animation_player.stop(false)
	
	if parent.can_move:
		parent.animation_player.play(parent.animation_player.current_animation)
		
		if ![states.duck, states.slide].has(state):
			parent.handle_move_input(delta)
		else:
			parent.velocity.x = lerp(parent.velocity.x, 0, 0.05)
		parent.apply_gravity(delta)
		parent.apply_movement(delta)
		
		if state == states.slide:
			parent.slide(parent.get_floor_normal().x, parent.get_floor_angle(), delta)
		
		if state == states.switch:
			yield(parent.animation_player, "animation_finished")
			parent.is_switching = false

func get_transition(_delta: float):
	match state:
		states.idle:
			if !parent.is_alive:
				return states.dead
			if parent.is_switching:
				return states.switch
			else:
				if !parent.is_on_floor():
					if parent.velocity.y < 0:
						return states.jump
					elif parent.velocity.y > 0:
						return states.fall
				elif abs(parent.velocity.x) >= 8:
					return states.run
				elif Input.is_action_pressed("down"):
					return states.duck
		states.run:
			if !parent.is_alive:
				return states.dead
			if parent.is_switching:
				return states.switch
			else:
				if !parent.is_on_floor():
					if parent.velocity.y < 0:
						return states.jump
					elif parent.velocity.y > 0:
						return states.fall
				elif abs(parent.velocity.x) < 8:
					return states.idle
				elif Input.is_action_pressed("down"):
					return states.duck
		states.jump:
			if !parent.is_alive:
				return states.dead
			if parent.is_switching:
				return states.switch
			else:
				if parent.is_on_floor():
					return states.idle
				elif parent.velocity.y >= 0:
					return states.fall
		states.fall:
			if !parent.is_alive:
				return states.dead
			if parent.is_switching:
				return states.switch
			else:
				if parent.is_on_floor():
					return states.idle
				elif parent.velocity.y < 0:
					return states.jump
		states.duck:
			if !parent.is_alive:
				return states.dead
			if parent.get_floor_angle() != 0:
				return states.slide
			if Input.is_action_just_released("down"):
				if !parent.is_on_floor():
					return states.fall
				elif abs(parent.velocity.x) < 8:
					return states.idle
				elif abs(parent.velocity.x) >= 8:
					return states.run
		states.slide:
			if !parent.is_alive:
				return states.dead
			if parent.get_floor_angle() == 0:
				if Input.is_action_pressed("down"):
					return states.duck
				else:
					if !parent.is_on_floor():
						return states.fall
					elif abs(parent.velocity.x) < 8:
						return states.idle
					elif abs(parent.velocity.x) >= 8:
						return states.run
			else:
				if Input.is_action_just_released("down"):
					if !parent.is_on_floor():
						return states.fall
					elif abs(parent.velocity.x) < 8:
						return states.idle
					elif abs(parent.velocity.x) >= 8:
						return states.run
		states.switch:
			if !parent.is_alive:
				return states.dead
			if !parent.is_switching:
				if !parent.is_on_floor():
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

func enter_state(new_state, old_state):
	match new_state:
		states.idle:
			parent.animation_player.play("idle")
		states.run:
			parent.animation_player.play("run")
			var dust = parent.particles_dust.instance()
			dust.emitting = true
			parent.add_child(dust)
		states.jump:
			parent.animation_player.play("jump")
			var dust = parent.particles_dust.instance()
			dust.emitting = true
			parent.add_child(dust)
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

func exit_state(_old_state, _new_state):
	pass
