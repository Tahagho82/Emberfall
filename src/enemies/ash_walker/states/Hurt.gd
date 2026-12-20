class_name AshWalkerHurtState
extends AshWalkerState

## Brief white flash and knockback on hit.

var _timer: float = 0.0


func enter() -> void:
	if enemy == null:
		return
	_timer = GameConfig.ash_walker_hurt_time
	var push_dir: float = 1.0 if enemy.global_position.x >= enemy.last_damage_source_pos.x else -1.0
	enemy.velocity.x = push_dir * GameConfig.ash_walker_knockback_x
	if enemy.visuals != null:
		enemy.visuals.modulate = Color(2.6, 2.6, 2.6, 1.0)


func exit() -> void:
	if enemy != null and enemy.visuals != null:
		enemy.visuals.modulate = Color.WHITE


func physics_update(delta: float) -> void:
	if enemy == null:
		return
	_timer -= delta
	enemy.velocity.x = move_toward(enemy.velocity.x, 0.0, GameConfig.air_friction * delta)
	enemy.apply_gravity(delta)
	enemy.move_and_slide()

	if _timer <= 0.0:
		transitioned.emit(self, "Patrol")
