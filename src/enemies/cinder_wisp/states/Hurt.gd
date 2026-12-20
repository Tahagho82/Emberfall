class_name CinderWispHurtState
extends CinderWispState

## Brief white flash and knockback away from the hit source.

var _timer: float = 0.0


func enter() -> void:
	if enemy == null:
		return
	_timer = GameConfig.cinder_wisp_hurt_time
	var push_dir: Vector2 = (enemy.global_position - enemy.last_damage_source_pos).normalized()
	if push_dir.is_zero_approx():
		push_dir = Vector2.RIGHT
	enemy.velocity = push_dir * GameConfig.cinder_wisp_knockback_speed
	enemy.play_anim("hurt")
	enemy.trigger_flash(Color.WHITE, GameConfig.cinder_wisp_hurt_time)


func exit() -> void:
	pass


func physics_update(delta: float) -> void:
	if enemy == null:
		return
	_timer -= delta
	enemy.velocity = enemy.velocity.move_toward(Vector2.ZERO, GameConfig.cinder_wisp_knockback_speed * 4.0 * delta)
	enemy.move_and_slide()

	if _timer <= 0.0:
		if enemy.is_player_in_aggro(1.35):
			transitioned.emit(self, "Chase")
		else:
			transitioned.emit(self, "Hover")
