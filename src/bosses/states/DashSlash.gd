class_name BossDashSlashState
extends CinderWardenState

## Attack 1: Pull back & flash bright orange, then dash-slash across the arena floor.

enum Phase {
	TELEGRAPH,
	DASH,
	RECOVER,
}

var _phase: Phase = Phase.TELEGRAPH
var _timer: float = 0.0
var _dash_dir: float = -1.0


func enter() -> void:
	if boss == null:
		return
	_phase = Phase.TELEGRAPH
	_timer = boss.get_telegraph_duration(GameConfig.boss_dash_telegraph)
	boss.velocity = Vector2.ZERO
	boss.face_player()
	_dash_dir = float(boss.facing_direction)
	boss.set_combat_active(true, true)

	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = -1.55
	if boss.visuals != null:
		boss.visuals.modulate = Color(1.9, 1.05, 0.55, 1.0)


func exit() -> void:
	if boss == null:
		return
	boss.velocity.x = 0.0
	if boss.visuals != null:
		boss.visuals.modulate = Color.WHITE
	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = 0.0


func physics_update(delta: float) -> void:
	if boss == null:
		return

	_timer -= delta
	match _phase:
		Phase.TELEGRAPH:
			boss.global_position.x = clampf(
				boss.global_position.x - _dash_dir * 45.0 * delta,
				boss.arena_left_x + 48.0,
				boss.arena_right_x - 48.0
			)
			if _timer <= 0.0:
				_phase = Phase.DASH
				_timer = GameConfig.boss_dash_duration
				if boss.visuals != null:
					boss.visuals.modulate = Color.WHITE
				if boss.weapon_pivot != null:
					boss.weapon_pivot.rotation = 1.48
				GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 0.7, 0.12)
		Phase.DASH:
			var next_x: float = boss.global_position.x + _dash_dir * GameConfig.boss_dash_speed * delta
			var min_x: float = boss.arena_left_x + 48.0
			var max_x: float = boss.arena_right_x - 48.0
			if next_x <= min_x or next_x >= max_x or _timer <= 0.0:
				boss.global_position.x = clampf(next_x, min_x, max_x)
				_phase = Phase.RECOVER
				_timer = 0.16
			else:
				boss.global_position.x = next_x
		Phase.RECOVER:
			if _timer <= 0.0:
				transitioned.emit(self, "Decide")
