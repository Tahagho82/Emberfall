class_name PlayerHealState
extends PlayerState

## Focus/heal channel consuming Ember upon completion; releasing early or taking damage cancels cleanly.

var _channel_timer: float = 0.0
var _pulse_time: float = 0.0


func enter() -> void:
	if player == null:
		return

	_channel_timer = 0.0
	_pulse_time = 0.0
	player.velocity.x = 0.0
	player.play_anim("heal")

	if player.heal_aura != null:
		player.heal_aura.visible = true
		player.heal_aura.scale = Vector2.ONE
		player.heal_aura.modulate.a = 0.45


func exit() -> void:
	if player == null:
		return

	if player.heal_aura != null:
		player.heal_aura.visible = false
		player.heal_aura.scale = Vector2.ONE


func physics_update(delta: float) -> void:
	if player == null:
		return

	if not Input.is_action_pressed("heal") or not player.can_heal():
		transitioned.emit(self, "Idle")
		return

	player.velocity.x = 0.0
	player.apply_gravity(delta, GameConfig.gravity_down)
	player.move_and_slide()

	if not player.is_on_floor():
		transitioned.emit(self, "Fall")
		return

	_channel_timer += delta
	_pulse_time += delta

	if player.heal_aura != null and GameConfig.heal_channel_time > 0.0:
		var progress: float = clampf(_channel_timer / GameConfig.heal_channel_time, 0.0, 1.0)
		var pulse: float = 1.0 + sin(_pulse_time * 18.0) * 0.12
		player.heal_aura.scale = Vector2.ONE * (0.85 + progress * 0.45) * pulse
		player.heal_aura.modulate.a = 0.35 + progress * 0.6

	if _channel_timer >= GameConfig.heal_channel_time:
		player.complete_heal()
		transitioned.emit(self, "Idle")
