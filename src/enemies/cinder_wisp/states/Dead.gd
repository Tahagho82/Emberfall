class_name CinderWispDeadState
extends CinderWispState

## Disables hitbox/hurtbox, plays an ember burst, and frees the wisp.


func enter() -> void:
	if enemy == null:
		return
	enemy.velocity = Vector2.ZERO
	if enemy.hitbox != null:
		enemy.hitbox.set_deferred("monitoring", false)
	if enemy.hurtbox != null:
		enemy.hurtbox.set_deferred("monitorable", false)
	if enemy.visual_root != null:
		enemy.visual_root.visible = false
	enemy.spawn_death_burst()
	enemy.queue_free()
