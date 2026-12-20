class_name AshWalkerTelegraphState
extends AshWalkerState

## Brief bright-orange windup before lunging toward the Player.

var _timer: float = 0.0
var _pulse: float = 0.0


func enter() -> void:
	if enemy == null:
		return
	_timer = GameConfig.ash_walker_telegraph_time
	_pulse = 0.0
	enemy.velocity.x = 0.0
	enemy.play_anim("telegraph")

	var target: Player = enemy.get_target_player()
	if target != null:
		enemy.set_facing(1 if target.global_position.x >= enemy.global_position.x else -1)


func exit() -> void:
	if enemy != null:
		enemy.set_flash_amount(Color.WHITE, 0.0)


func physics_update(delta: float) -> void:
	if enemy == null:
		return

	_timer -= delta
	_pulse += delta
	var flash: float = 0.45 + 0.45 * absf(sin(_pulse * 24.0))
	enemy.set_flash_amount(Color(1.0, 0.45, 0.1, 1.0), flash)

	enemy.velocity.x = 0.0
	enemy.apply_gravity(delta)
	enemy.move_and_slide()

	if _timer <= 0.0:
		transitioned.emit(self, "Lunge")
