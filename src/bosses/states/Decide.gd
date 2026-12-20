class_name BossDecideState
extends CinderWardenState

## Brief fair recovery window allowing Player to strike or heal before the next attack.

var _timer: float = 0.0


func enter() -> void:
	if boss == null:
		return
	boss.velocity = Vector2.ZERO
	boss.set_combat_active(true, true)
	boss.face_player()
	boss.play_anim("decide")
	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = 0.15
	_timer = boss.get_recover_time()


func physics_update(delta: float) -> void:
	if boss == null:
		return

	if boss.phase_shift_pending:
		transitioned.emit(self, "PhaseShift")
		return

	boss.face_player()
	_timer -= delta
	if _timer <= 0.0:
		transitioned.emit(self, boss.pick_next_attack())
