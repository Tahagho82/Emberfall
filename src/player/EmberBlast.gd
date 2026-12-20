class_name EmberBlast
extends Area2D

## Ranged Ember Blast spell projectile piercing enemies once and shattering CrackedWalls.

var direction_x: float = 1.0
var speed: float = 760.0
var _lifetime: float = 1.6
var _detonating: bool = false

@onready var visuals: Node2D = $Visuals
@onready var hitbox: Hitbox = $Hitbox


func setup(dir_x: float) -> void:
	direction_x = 1.0 if dir_x >= 0.0 else -1.0
	speed = GameConfig.ember_blast_speed
	_lifetime = GameConfig.ember_blast_lifetime
	if visuals != null:
		visuals.scale.x = direction_x
	if hitbox != null:
		hitbox.damage = GameConfig.ember_blast_damage
		hitbox.attack_direction = Vector2(direction_x, 0.0)
		hitbox.knockback_vector = Vector2(direction_x * GameConfig.horizontal_recoil_velocity * 1.4, 0.0)
		hitbox.is_projectile = true


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitorable = false
	body_entered.connect(_on_body_entered)
	if hitbox != null:
		hitbox.hit_confirmed.connect(_on_hit_confirmed)


func _physics_process(delta: float) -> void:
	if _detonating:
		return
	global_position.x += direction_x * speed * delta
	_lifetime -= delta
	if _lifetime <= 0.0:
		_detonate()


func _on_body_entered(_body: Node2D) -> void:
	if _detonating:
		return
	call_deferred("_detonate")


func _on_hit_confirmed(_hurtbox: Hurtbox) -> void:
	GameJuice.apply_hitstop(GameConfig.hitstop_duration * 0.85)
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 0.75, 0.1)


func _detonate() -> void:
	if _detonating:
		return
	_detonating = true
	if hitbox != null:
		hitbox.set_deferred("monitoring", false)
	_spawn_burst()
	queue_free()


func _spawn_burst() -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent == null:
		return
	var sparks: CPUParticles2D = CPUParticles2D.new()
	sparks.global_position = global_position
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.amount = 14
	sparks.lifetime = 0.28
	sparks.direction = Vector2(-direction_x, 0.0)
	sparks.spread = 110.0
	sparks.initial_velocity_min = 90.0
	sparks.initial_velocity_max = 240.0
	sparks.gravity = Vector2(0.0, 120.0)
	sparks.scale_amount_min = 3.0
	sparks.scale_amount_max = 6.0
	sparks.color = Color(1.0, 0.62, 0.18, 0.96)
	spawn_parent.add_child(sparks)
	sparks.emitting = true
	sparks.finished.connect(sparks.queue_free)
