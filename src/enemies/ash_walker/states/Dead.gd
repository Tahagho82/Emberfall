class_name AshWalkerDeadState
extends AshWalkerState

## Disables collisions/combat, plays an ash/ember death burst, and frees the enemy.


func enter() -> void:
	if enemy == null:
		return
	enemy.velocity = Vector2.ZERO
	if enemy.hitbox != null:
		enemy.hitbox.set_deferred("monitoring", false)
	if enemy.hurtbox != null:
		enemy.hurtbox.set_deferred("monitorable", false)
	if enemy.body_collision != null:
		enemy.body_collision.set_deferred("disabled", true)
	if enemy.visual_root != null:
		enemy.visual_root.visible = false
	enemy.spawn_death_burst()
	enemy.queue_free()
