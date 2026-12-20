class_name Hitbox
extends Area2D

## Reusable damage-dealing volume that hits each Hurtbox at most once per swing.

signal hit_confirmed(hurtbox: Hurtbox)

@export var damage: int = 1

var knockback_vector: Vector2 = Vector2.ZERO
var attack_direction: Vector2 = Vector2.RIGHT
var _hit_targets: Array[Hurtbox] = []


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	monitoring = false
	monitorable = false


func begin_swing(new_damage: int, new_direction: Vector2, new_knockback: Vector2) -> void:
	damage = new_damage
	attack_direction = new_direction
	knockback_vector = new_knockback
	_hit_targets.clear()
	monitoring = true


func end_swing() -> void:
	monitoring = false
	_hit_targets.clear()


func _on_area_entered(area: Area2D) -> void:
	if not monitoring:
		return
	var hurtbox: Hurtbox = area as Hurtbox
	if hurtbox == null:
		return
	if _hit_targets.has(hurtbox):
		return
	_hit_targets.append(hurtbox)
	hurtbox.receive_hit(self)
	hit_confirmed.emit(hurtbox)
