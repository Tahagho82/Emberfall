class_name HealthComponent
extends Node

## Reusable health container for Player, Enemies, and Bosses.

signal health_changed(current_hp: int, max_hp: int)
signal damaged(amount: int, source_position: Vector2)
signal died()

@export var max_hp: int = 3

var current_hp: int = 3


func _ready() -> void:
	current_hp = max_hp


func take_damage(amount: int, source_position: Vector2) -> void:
	if amount <= 0 or current_hp <= 0:
		return

	current_hp = maxi(0, current_hp - amount)
	health_changed.emit(current_hp, max_hp)
	damaged.emit(amount, source_position)

	if current_hp <= 0:
		died.emit()


func heal(amount: int) -> void:
	if amount <= 0 or current_hp <= 0:
		return

	var previous_hp: int = current_hp
	current_hp = mini(max_hp, current_hp + amount)
	if current_hp != previous_hp:
		health_changed.emit(current_hp, max_hp)


func reset_health() -> void:
	current_hp = max_hp
	health_changed.emit(current_hp, max_hp)
