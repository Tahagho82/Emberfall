class_name Hurtbox
extends Area2D

## Reusable damage-receiving volume for Player, enemies, bosses, dummies, and pogo targets.

signal damaged(hitbox: Hitbox)

@export var is_pogoable: bool = true
@export var grants_ember: bool = false


func receive_hit(hitbox: Hitbox) -> void:
	damaged.emit(hitbox)
