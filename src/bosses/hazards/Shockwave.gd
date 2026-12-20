class_name BossShockwave
extends Node2D

## Low geometric ember shockwave traveling along the boss arena floor.

var direction_x: float = 1.0
var speed: float = 420.0
var arena_left_x: float = 520.0
var arena_right_x: float = 1720.0
var _lifetime: float = 2.0

@onready var visuals: Node2D = $Visuals


func setup(dir_x: float, move_speed: float, min_x: float, max_x: float) -> void:
	direction_x = 1.0 if dir_x >= 0.0 else -1.0
	speed = move_speed
	arena_left_x = min_x
	arena_right_x = max_x
	_lifetime = GameConfig.boss_shockwave_lifetime
	if visuals != null:
		visuals.scale.x = direction_x


func _physics_process(delta: float) -> void:
	global_position.x += direction_x * speed * delta
	_lifetime -= delta

	if global_position.x <= arena_left_x or global_position.x >= arena_right_x or _lifetime <= 0.0:
		queue_free()
