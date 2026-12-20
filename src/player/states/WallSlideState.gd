class_name PlayerWallSlideState
extends PlayerState

## Controlled descent along a vertical wall with Wall Jump and Dash-away exits.


func enter() -> void:
	if player == null:
		return

	player.velocity.y = minf(player.velocity.y, GameConfig.wall_slide_max_speed)
	var wall_normal_x: float = player.get_wall_normal().x
	if not is_zero_approx(wall_normal_x):
		player.set_facing(-1 if wall_normal_x > 0.0 else 1)
	player.play_anim("wall_slide")


func physics_update(delta: float) -> void:
	if player == null:
		return

	if Input.is_action_just_pressed("dash") and player.can_dash():
		var wall_normal_x: float = player.get_wall_normal().x
		if is_zero_approx(wall_normal_x):
			wall_normal_x = player.last_wall_normal_x
		player.dash_direction_override = 1 if wall_normal_x > 0.0 else -1
		transitioned.emit(self, "Dash")
		return

	if player.has_buffered_jump() and player.can_wall_jump():
		player.perform_wall_jump()
		transitioned.emit(self, "Jump")
		return

	player.apply_horizontal_movement(delta, false)
	player.velocity.y = minf(
		player.velocity.y + GameConfig.gravity_down * delta,
		GameConfig.wall_slide_max_speed
	)
	player.move_and_slide()

	if player.is_on_floor():
		transitioned.emit(self, "Idle")
		return

	if not player.is_on_wall_only() or not player.is_pressing_toward_wall():
		transitioned.emit(self, "Fall")
