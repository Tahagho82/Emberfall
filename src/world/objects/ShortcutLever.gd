class_name ShortcutLever
extends Node2D

## Sword-activated lever (non-pogoable) that flips permanently, sets a SaveManager flag, and saves the game.

@export var flag_name: String = "courtyard_shortcut_open"

var _is_activated: bool = false

@onready var arm_pivot: Node2D = $ArmPivot
@onready var orb: ColorRect = $ArmPivot/Orb
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	if hurtbox != null:
		hurtbox.damaged.connect(_on_damaged)

	if not flag_name.is_empty() and SaveManager.get_flag(flag_name):
		_is_activated = true
		_apply_visual_state(true)
	else:
		_apply_visual_state(false)


func _apply_visual_state(unlocked: bool) -> void:
	if arm_pivot != null:
		arm_pivot.rotation = 0.65 if unlocked else -0.65
	if orb != null:
		orb.color = Color(1.0, 0.78, 0.34, 1.0) if unlocked else Color(0.75, 0.32, 0.14, 1.0)


func _on_damaged(_hitbox: Hitbox) -> void:
	if _is_activated:
		return
	_is_activated = true

	AudioManager.play_pogo()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 0.8, 0.16)

	if arm_pivot != null:
		var tween: Tween = create_tween()
		tween.tween_property(arm_pivot, "rotation", 0.65, 0.16)
	if orb != null:
		orb.color = Color(1.0, 0.78, 0.34, 1.0)

	if not flag_name.is_empty():
		SaveManager.set_flag(flag_name, true)
	SaveManager.save_game()
