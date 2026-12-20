class_name BossPhaseShiftState
extends CinderWardenState

## Triggered once at <= 50% HP: 1.0s invulnerable roar activating Phase 2 timings & visuals.

var _timer: float = 0.0


func enter() -> void:
	if boss == null:
		return
	boss.phase_shift_pending = false
	boss.is_phase2 = true
	boss.velocity = Vector2.ZERO
	boss.set_combat_active(false, false)
	boss.play_anim("phase_shift")
	boss.trigger_flash(Color(1.0, 0.55, 0.16, 1.0), GameConfig.boss_phase_shift_duration * 0.8)
	boss.phase2_started.emit()
	boss.spawn_ember_burst(36, 310.0)
	AudioManager.play_boss_roar()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 1.9, 0.55)
	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = -1.45
	_timer = GameConfig.boss_phase_shift_duration


func exit() -> void:
	if boss == null:
		return
	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = 0.0
	boss.set_combat_active(true, true)


func physics_update(delta: float) -> void:
	if boss == null:
		return
	_timer -= delta
	if _timer <= 0.0:
		transitioned.emit(self, "Decide")
