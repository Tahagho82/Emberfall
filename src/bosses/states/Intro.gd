class_name BossIntroState
extends CinderWardenState

## Brief 1.0s activation roar with ember particles and camera shake.

var _timer: float = 0.0


func enter() -> void:
	if boss == null:
		return
	_timer = GameConfig.boss_intro_duration
	boss.velocity = Vector2.ZERO
	boss.face_player()
	boss.set_combat_active(false, false)
	boss.play_anim("intro")
	boss.spawn_ember_burst(24, 240.0)
	AudioManager.play_boss_roar()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 1.4, 0.45)
	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = -1.2


func exit() -> void:
	if boss != null and boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = 0.0


func physics_update(delta: float) -> void:
	if boss == null:
		return
	_timer -= delta
	if _timer <= 0.0:
		transitioned.emit(self, "Decide")
