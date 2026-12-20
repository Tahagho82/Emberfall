class_name Hitbox
extends Area2D

## Reusable damage-dealing volume.
## Single-swing mode hits each Hurtbox once per swing; continuous mode hits overlapping Hurtboxes each tick.

signal hit_confirmed(hurtbox: Hurtbox)

@export var damage: int = 1
@export var active_on_ready: bool = false
@export var is_continuous: bool = false
@export var is_projectile: bool = false

var knockback_vector: Vector2 = Vector2.ZERO
var attack_direction: Vector2 = Vector2.RIGHT
var _hit_targets: Array[Hurtbox] = []


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	monitoring = active_on_ready
	monitorable = false


func _physics_process(_delta: float) -> void:
	if not monitoring or not is_continuous:
		return

	for area: Area2D in get_overlapping_areas():
		var hurtbox: Hurtbox = area as Hurtbox
		if hurtbox == null:
			continue
		hurtbox.receive_hit(self)
		hit_confirmed.emit(hurtbox)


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
	if not monitoring or is_continuous:
		return
	var hurtbox: Hurtbox = area as Hurtbox
	if hurtbox == null:
		return
	if _hit_targets.has(hurtbox):
		return
	_hit_targets.append(hurtbox)
	hurtbox.receive_hit(self)
	hit_confirmed.emit(hurtbox)
