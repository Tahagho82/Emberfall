extends Node2D

## Pogoable ember spike/crystal with brief bright flash feedback when struck.

var _flash_tween: Tween

@onready var visuals: Node2D = $Visuals
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	if hurtbox != null:
		hurtbox.damaged.connect(_on_damaged)


func _on_damaged(_hitbox: Hitbox) -> void:
	if visuals == null:
		return

	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()

	visuals.modulate = Color(2.5, 2.2, 1.8, 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(visuals, "modulate", Color.WHITE, 0.14)
