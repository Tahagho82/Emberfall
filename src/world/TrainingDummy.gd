extends StaticBody2D

## Pogoable training dummy that flashes white and wobbles briefly when struck.

var _hit_tween: Tween

@onready var visuals: Node2D = $Visuals
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	if hurtbox != null:
		hurtbox.damaged.connect(_on_damaged)


func _on_damaged(hitbox: Hitbox) -> void:
	if visuals == null:
		return

	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()

	var wobble_dir: float = signf(hitbox.attack_direction.x) if hitbox != null else 1.0
	if is_zero_approx(wobble_dir):
		wobble_dir = 1.0

	visuals.modulate = Color(2.6, 2.6, 2.6, 1.0)
	visuals.rotation = wobble_dir * 0.22
	visuals.scale = Vector2(0.88, 1.12)

	_hit_tween = create_tween()
	_hit_tween.set_parallel(true)
	_hit_tween.tween_property(visuals, "modulate", Color.WHITE, 0.12)
	_hit_tween.tween_property(visuals, "rotation", -wobble_dir * 0.09, 0.06)
	_hit_tween.tween_property(visuals, "scale", Vector2.ONE, 0.12)
	_hit_tween.chain().tween_property(visuals, "rotation", 0.0, 0.10)
