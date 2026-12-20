class_name PlayerFallState
extends PlayerState

## Airborne descent supporting coyote-time jumps and zero-delay jump buffering on landing.


func enter() -> void:
	if player != null:
		player.play_anim("fall")


func physics_update(delta: float) -> void:
	if player == null:
		return

	if Input.is_action_just_pressed("dash") and player.can_dash():
		transitioned.emit(self, "Dash")
		return

	if player.has_buffered_jump():
		if player.can_jump():
			player.perform_jump()
			transitioned.emit(self, "Jump")
			return
		if player.can_wall_jump():
			player.perform_wall_jump()
			transitioned.emit(self, "Jump")
			return
		if player.can_double_jump():
			player.perform_double_jump()
			transitioned.emit(self, "Jump")
			return

	player.apply_horizontal_movement(delta, false)
	var gravity_strength: float = GameConfig.gravity_up if player.velocity.y < 0.0 else GameConfig.gravity_down
	player.apply_gravity(delta, gravity_strength)
	player.move_and_slide()

	if player.is_on_floor():
		if player.has_buffered_jump():
			player.perform_jump()
			transitioned.emit(self, "Jump")
			return
		if absf(player.get_move_input()) > 0.0:
			transitioned.emit(self, "Run")
		else:
			transitioned.emit(self, "Idle")
		return

	if player.velocity.y > 0.0 and player.is_pressing_toward_wall():
		transitioned.emit(self, "WallSlide")
