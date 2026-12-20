class_name AshWalkerPatrolState
extends AshWalkerState

## Walks back and forth turning at walls and platform edges until the Player enters range.


func enter() -> void:
	if enemy != null:
		enemy.play_anim("patrol")


func physics_update(delta: float) -> void:
	if enemy == null:
		return

	if enemy.is_player_in_detect_range():
		transitioned.emit(self, "Telegraph")
		return

	if enemy.should_turn_around():
		enemy.flip_facing()

	enemy.velocity.x = float(enemy.facing_direction) * GameConfig.ash_walker_speed
	enemy.apply_gravity(delta)
	enemy.move_and_slide()
