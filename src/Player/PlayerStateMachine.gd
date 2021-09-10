extends StateMachine

func _ready() -> void:
	add_state("idle")
	add_state("run")
	add_state("jump")
	add_state("fall")
	call_deferred("set_state", states.idle)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		if [states.idle, states.run].has(state) || !parent.coyote_timer.is_stopped():
			parent.coyote_timer.stop() 
			parent.jump()
		else:
			parent.buffer_timer.start()
	
	if state == states.jump:
		if event.is_action_released("jump") && parent.velocity.y < parent.get_jump_velocity() / 4:
			parent.velocity.y = parent.get_jump_velocity() / 4

func state_logic(delta: float) -> void:
	parent.handle_move_input(delta)
	parent.apply_gravity(delta)
	parent.apply_movement(delta)

func get_transition(_delta: float):
	match state:
		states.idle:
			if !parent.is_on_floor():
				if parent.velocity.y < 0:
					return states.jump
				elif parent.velocity.y > 0:
					return states.fall
			elif abs(parent.velocity.x) >= 8:
				return states.run
		states.run:
			if !parent.is_on_floor():
				if parent.velocity.y < 0:
					return states.jump
				elif parent.velocity.y > 0:
					return states.fall
			elif abs(parent.velocity.x) < 8:
				return states.idle
		states.jump:
			if parent.is_on_floor():
				return states.idle
			elif parent.velocity.y >= 0:
				return states.fall
		states.fall:
			if parent.is_on_floor():
				return states.idle
			elif parent.velocity.y < 0:
				return states.jump
	return null

func enter_state(new_state, _old_state):
	match new_state:
		states.idle:
			parent.animation_player.play("idle")
		states.run:
			parent.animation_player.play("run")
		states.jump:
			parent.animation_player.play("jump")
		states.fall:
			parent.animation_player.play("fall")
			if _old_state != states.jump:
				parent.coyote_timer.start()

func exit_state(_old_state, _new_state):
	pass
