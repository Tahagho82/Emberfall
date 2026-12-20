class_name PlayerDashState
extends PlayerState

## Horizontal zero-gravity dash with invulnerability frames and ember afterimages.

var _dash_timer: float = 0.0
var _dash_direction: int = 1
var _ghost_timer: float = 0.0
var _ghost_interval: float = 0.04
var _ghosts_spawned: int = 0


func enter() -> void:
	if player == null:
		return

	if player.dash_direction_override != 0:
		_dash_direction = player.dash_direction_override
		player.dash_direction_override = 0
	else:
		_dash_direction = player.facing_direction

	player.set_facing(_dash_direction)
	player.set_dash_invulnerable(true)
	player.consume_air_dash_if_airborne()
	player.start_dash_cooldown()
	player.velocity = Vector2(float(_dash_direction) * GameConfig.dash_speed, 0.0)

	_dash_timer = GameConfig.dash_duration
	_ghost_interval = GameConfig.dash_duration / float(maxi(1, GameConfig.dash_ghost_count))
	_ghost_timer = 0.0
	_ghosts_spawned = 0

	if player.visuals != null:
		player.visuals.modulate = Color(1.35, 0.95, 0.78, 1.0)

	player.spawn_dash_ghost()
	_ghosts_spawned += 1
	AudioManager.play_dash()


func exit() -> void:
	if player == null:
		return

	player.set_dash_invulnerable(false)
	player.velocity.x = clampf(player.velocity.x, -GameConfig.move_speed, GameConfig.move_speed)
	if player.visuals != null:
		var keep_alpha: float = player.visuals.modulate.a
		player.visuals.modulate = Color(1.0, 1.0, 1.0, keep_alpha)


func physics_update(delta: float) -> void:
	if player == null:
		return

	_dash_timer -= delta
	_ghost_timer += delta

	if _ghosts_spawned < GameConfig.dash_ghost_count and _ghost_timer >= _ghost_interval:
		_ghost_timer -= _ghost_interval
		player.spawn_dash_ghost()
		_ghosts_spawned += 1

	player.velocity.x = float(_dash_direction) * GameConfig.dash_speed
	player.velocity.y = 0.0
	player.move_and_slide()

	if _dash_timer <= 0.0:
		if player.is_on_floor():
			if absf(player.get_move_input()) > 0.0:
				transitioned.emit(self, "Run")
			else:
				transitioned.emit(self, "Idle")
		else:
			transitioned.emit(self, "Fall")
