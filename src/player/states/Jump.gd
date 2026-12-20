class_name PlayerJumpState
extends PlayerState

## Rising phase of a jump with variable jump height via early release cut.

var _jump_cut_applied: bool = false


func enter() -> void:
	_jump_cut_applied = false
	if player != null:
		player.play_anim("jump")


func physics_update(delta: float) -> void:
	if player == null:
		return

	if Input.is_action_just_pressed("dash") and player.can_dash():
		transitioned.emit(self, "Dash")
		return

	if player.has_buffered_jump() and player.can_wall_jump() and not player.can_jump():
		player.perform_wall_jump()
		_jump_cut_applied = false
		return

	if player.has_buffered_jump() and player.can_double_jump():
		player.perform_double_jump()
		_jump_cut_applied = false
		return

	player.apply_horizontal_movement(delta, false)

	if not _jump_cut_applied and player.velocity.y < 0.0 and not Input.is_action_pressed("jump") and player._hover_timer <= 0.0:
		player.velocity.y *= GameConfig.jump_cut_multiplier
		_jump_cut_applied = true

	player.apply_gravity(delta, GameConfig.gravity_up)
	player.move_and_slide()

	if player.is_on_floor():
		if player.has_buffered_jump():
			player.perform_jump()
			_jump_cut_applied = false
			return
		if absf(player.get_move_input()) > 0.0:
			transitioned.emit(self, "Run")
		else:
			transitioned.emit(self, "Idle")
		return

	if player.velocity.y >= 0.0:
		transitioned.emit(self, "Fall")
