class_name CinderWisp
extends CharacterBody2D

## Flying ember-core enemy using modular FSM, HealthComponent, Hitbox, and Hurtbox.

var anchor_position: Vector2 = Vector2.ZERO
var last_damage_source_pos: Vector2 = Vector2.ZERO
var is_dead: bool = false

@onready var visuals: Node2D = $Visuals
@onready var health_component: HealthComponent = $HealthComponent
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	anchor_position = global_position
	if health_component != null:
		health_component.max_hp = GameConfig.cinder_wisp_hp
		health_component.reset_health()
		health_component.died.connect(_on_died)
	if hurtbox != null:
		hurtbox.damaged.connect(_on_hurtbox_damaged)


func get_target_player() -> Player:
	var target: Player = get_tree().get_first_node_in_group("player") as Player
	if target == null or target.is_dead:
		return null
	return target


func get_player_center(target: Player) -> Vector2:
	return target.global_position + Vector2(0.0, -24.0)


func is_player_in_aggro(range_multiplier: float = 1.0) -> bool:
	var target: Player = get_target_player()
	if target == null:
		return false
	return global_position.distance_to(get_player_center(target)) <= GameConfig.cinder_wisp_aggro_radius * range_multiplier


func spawn_death_burst() -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent == null:
		return
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.global_position = global_position
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 18
	particles.lifetime = 0.4
	particles.spread = 180.0
	particles.initial_velocity_min = 80.0
	particles.initial_velocity_max = 200.0
	particles.gravity = Vector2(0.0, -40.0)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.color = Color(1.0, 0.55, 0.16, 0.95)
	spawn_parent.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func _on_hurtbox_damaged(incoming_hitbox: Hitbox) -> void:
	if is_dead or incoming_hitbox == null or health_component == null:
		return
	last_damage_source_pos = incoming_hitbox.global_position
	health_component.take_damage(incoming_hitbox.damage, last_damage_source_pos)
	if not is_dead and health_component.current_hp > 0 and state_machine != null:
		state_machine.force_transition("Hurt")


func _on_died() -> void:
	if is_dead:
		return
	is_dead = true
	if state_machine != null:
		state_machine.force_transition("Dead")
