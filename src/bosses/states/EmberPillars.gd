class_name BossEmberPillarsState
extends CinderWardenState

## Attack 3: Slams hilt down to summon vertical telegraphing ember pillars across the arena.

var _timer: float = 0.0
var _pillars_spawned: bool = false


func enter() -> void:
	if boss == null:
		return
	_pillars_spawned = false
	_timer = 0.22
	boss.velocity = Vector2.ZERO
	boss.face_player()
	boss.set_combat_active(true, true)
	boss.play_anim("ember_pillars")

	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = -1.65 * float(boss.facing_direction)


func exit() -> void:
	if boss != null and boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = 0.0


func physics_update(delta: float) -> void:
	if boss == null:
		return

	_timer -= delta
	if not _pillars_spawned and _timer <= 0.0:
		_pillars_spawned = true
		if boss.weapon_pivot != null:
			boss.weapon_pivot.rotation = 1.65
		boss.spawn_ember_pillars()
		GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 0.9, 0.16)
		_timer = boss.get_telegraph_duration(GameConfig.boss_pillar_telegraph) + GameConfig.boss_pillar_active_duration
	elif _pillars_spawned and _timer <= 0.0:
		transitioned.emit(self, "Decide")
