class_name CinderWispHoverState
extends CinderWispState

## Gentle sine-wave bobbing in open air until the Player enters aggro range.

var _time: float = 0.0


func enter() -> void:
	if enemy != null:
		enemy.play_anim("hover")


func physics_update(delta: float) -> void:
	if enemy == null:
		return

	if enemy.is_player_in_aggro(1.0):
		transitioned.emit(self, "Chase")
		return

	_time += delta
	var target_y: float = enemy.anchor_position.y + sin(_time * GameConfig.cinder_wisp_bob_speed) * GameConfig.cinder_wisp_bob_amplitude
	var target_pos: Vector2 = Vector2(enemy.anchor_position.x, target_y)
	var offset: Vector2 = target_pos - enemy.global_position
	enemy.velocity = offset * 4.0
	enemy.move_and_slide()
