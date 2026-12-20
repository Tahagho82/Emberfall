class_name BossLeapSlamState
extends CinderWardenState

## Attack 2: Crouch telegraph -> leap above Player -> slam down spawning 2 floor shockwaves.

enum Phase {
	TELEGRAPH,
	LEAP,
	SLAM,
	RECOVER,
}

var _phase: Phase = Phase.TELEGRAPH
var _timer: float = 0.0
var _start_x: float = 0.0
var _target_x: float = 0.0
var _leap_elapsed: float = 0.0


func enter() -> void:
	if boss == null:
		return
	_phase = Phase.TELEGRAPH
	_timer = boss.get_telegraph_duration(GameConfig.boss_leap_telegraph)
	boss.velocity = Vector2.ZERO
	boss.face_player()
	boss.set_combat_active(true, true)

	if boss.visuals != null:
		boss.visuals.scale = Vector2(float(boss.facing_direction) * 1.15, 0.82)
	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = -1.75


func exit() -> void:
	if boss == null:
		return
	boss.global_position.y = boss.arena_floor_y
	if boss.visuals != null:
		boss.visuals.scale = Vector2(float(boss.facing_direction), 1.0)
	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = 0.0


func physics_update(delta: float) -> void:
	if boss == null:
		return

	match _phase:
		Phase.TELEGRAPH:
			_timer -= delta
			if _timer <= 0.0:
				_phase = Phase.LEAP
				_leap_elapsed = 0.0
				_start_x = boss.global_position.x
				var target: Player = boss.get_target_player()
				var desired_x: float = target.global_position.x if target != null else _start_x
				_target_x = clampf(desired_x, boss.arena_left_x + 64.0, boss.arena_right_x - 64.0)
				if boss.visuals != null:
					boss.visuals.scale = Vector2(float(boss.facing_direction) * 0.92, 1.12)
		Phase.LEAP:
			_leap_elapsed += delta
			var t: float = clampf(_leap_elapsed / GameConfig.boss_leap_duration, 0.0, 1.0)
			boss.global_position.x = lerpf(_start_x, _target_x, t)
			boss.global_position.y = boss.arena_floor_y - sin(t * PI * 0.5) * GameConfig.boss_leap_height
			if t >= 1.0:
				_phase = Phase.SLAM
				if boss.weapon_pivot != null:
					boss.weapon_pivot.rotation = 1.6
		Phase.SLAM:
			boss.global_position.y += GameConfig.boss_slam_speed * delta
			if boss.global_position.y >= boss.arena_floor_y:
				boss.global_position.y = boss.arena_floor_y
				if boss.visuals != null:
					boss.visuals.scale = Vector2(float(boss.facing_direction) * 1.18, 0.85)
				GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 1.6, 0.25)
				boss.spawn_shockwaves()
				boss.spawn_ember_burst(16, 210.0)
				_phase = Phase.RECOVER
				_timer = 0.24
		Phase.RECOVER:
			_timer -= delta
			if _timer <= 0.0:
				transitioned.emit(self, "Decide")
