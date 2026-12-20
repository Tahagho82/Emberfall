class_name BossDefeatedState
extends CinderWardenState

## Dramatic slow-motion defeat hitstop, ember explosion, and boss_defeated signal.


func enter() -> void:
	if boss == null:
		return
	boss.velocity = Vector2.ZERO
	boss.set_combat_active(false, false)
	if boss.body_collision != null:
		boss.body_collision.set_deferred("disabled", true)
	boss.play_anim("defeated")
	if boss.visual_root != null:
		boss.visual_root.visible = false

	GameJuice.apply_hitstop(GameConfig.boss_defeat_hitstop)
	AudioManager.play_boss_roar()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 2.2, 0.6)
	boss.spawn_ember_burst(48, 360.0)
	boss.boss_defeated.emit()
