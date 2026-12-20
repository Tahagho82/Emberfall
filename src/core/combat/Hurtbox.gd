class_name Hurtbox
extends Area2D

## Reusable damage-receiving volume for enemies, bosses, dummies, and pogo targets.

signal damaged(hitbox: Hitbox)

@export var is_pogoable: bool = true


func receive_hit(hitbox: Hitbox) -> void:
	damaged.emit(hitbox)
