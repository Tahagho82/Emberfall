class_name PlayerRunState
extends PlayerState

## Grounded horizontal movement.


func enter() -> void:
	if player != null:
		player.play_anim("run")


func physics_update(delta: float) -> void:
	if player == null:
		return

	if Input.is_action_just_pressed("dash") and player.can_dash():
		transitioned.emit(self, "Dash")
		return

	if Input.is_action_pressed("heal") and player.is_on_floor() and player.can_heal():
		transitioned.emit(self, "Heal")
		return

	if player.has_buffered_jump() and player.can_jump():
		player.perform_jump()
		transitioned.emit(self, "Jump")
		return

	player.apply_horizontal_movement(delta, true)
	player.apply_gravity(delta, GameConfig.gravity_down)
	player.move_and_slide()

	if not player.is_on_floor():
		transitioned.emit(self, "Fall")
		return

	if absf(player.get_move_input()) <= 0.0 and is_zero_approx(player.velocity.x):
		transitioned.emit(self, "Idle")
