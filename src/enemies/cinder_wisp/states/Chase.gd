class_name CinderWispChaseState
extends CinderWispState

## Smoothly steers toward the Player while inside aggro/leash radius.


func enter() -> void:
	if enemy != null:
		enemy.play_anim("chase")


func physics_update(delta: float) -> void:
	if enemy == null:
		return

	var target: Player = enemy.get_target_player()
	if target == null or not enemy.is_player_in_aggro(1.35):
		transitioned.emit(self, "Hover")
		return

	var dir: Vector2 = (enemy.get_player_center(target) - enemy.global_position).normalized()
	var desired_velocity: Vector2 = dir * GameConfig.cinder_wisp_speed
	enemy.velocity = enemy.velocity.move_toward(desired_velocity, GameConfig.cinder_wisp_speed * 4.0 * delta)
	enemy.move_and_slide()
