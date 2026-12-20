class_name PlayerHurtState
extends PlayerState

## Brief damage knockback/lock state paired with hurt invulnerability and blinking.

var _lock_timer: float = 0.0


func enter() -> void:
	if player == null:
		return

	var knock_dir_x: float = 1.0 if player.global_position.x >= player.last_damage_source_pos.x else -1.0
	player.velocity = Vector2(
		knock_dir_x * GameConfig.player_hurt_knockback.x,
		GameConfig.player_hurt_knockback.y
	)
	player.start_hurt_invulnerability()
	player.play_anim("hurt")
	player.trigger_flash(Color.WHITE, 0.12)
	_lock_timer = GameConfig.player_hurt_lock_time

	GameJuice.apply_hitstop(GameConfig.hitstop_duration)
	GameJuice.request_camera_shake(
		GameConfig.camera_shake_intensity * 1.25,
		GameConfig.camera_shake_duration * 1.2
	)


func physics_update(delta: float) -> void:
	if player == null:
		return

	_lock_timer -= delta

	player.velocity.x = move_toward(player.velocity.x, 0.0, GameConfig.air_friction * delta)
	player.apply_gravity(delta, GameConfig.gravity_down)
	player.move_and_slide()

	if _lock_timer <= 0.0:
		if player.is_on_floor():
			if absf(player.get_move_input()) > 0.0:
				transitioned.emit(self, "Run")
			else:
				transitioned.emit(self, "Idle")
		else:
			transitioned.emit(self, "Fall")
