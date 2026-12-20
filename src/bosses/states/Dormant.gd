class_name BossDormantState
extends CinderWardenState

## Idle dormant pose before the Player enters the boss arena.


func enter() -> void:
	if boss == null:
		return
	boss.velocity = Vector2.ZERO
	boss.set_combat_active(false, false)
	boss.play_anim("dormant")
	if boss.weapon_pivot != null:
		boss.weapon_pivot.rotation = 0.25
