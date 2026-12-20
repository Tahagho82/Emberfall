class_name AshWalkerLungeState
extends AshWalkerState

## Charges toward the Player at high speed while respecting walls and platform ledges.

var _timer: float = 0.0


func enter() -> void:
	_timer = GameConfig.ash_walker_lunge_duration
	if enemy != null:
		enemy.play_anim("lunge")


func exit() -> void:
	if enemy != null:
		enemy.attack_cooldown_timer = GameConfig.ash_walker_attack_cooldown


func physics_update(delta: float) -> void:
	if enemy == null:
		return

	_timer -= delta

	if enemy.should_turn_around():
		enemy.velocity.x = 0.0
		enemy.flip_facing()
		transitioned.emit(self, "Patrol")
		return

	enemy.velocity.x = float(enemy.facing_direction) * GameConfig.ash_walker_lunge_speed
	enemy.apply_gravity(delta)
	enemy.move_and_slide()

	if _timer <= 0.0:
		transitioned.emit(self, "Patrol")
