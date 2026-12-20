class_name AshWalker
extends CharacterBody2D

## Ground patrol/lunge enemy using modular FSM, HealthComponent, Hitbox, and Hurtbox.

var facing_direction: int = 1
var attack_cooldown_timer: float = 0.0
var last_damage_source_pos: Vector2 = Vector2.ZERO
var is_dead: bool = false

var _flash_tween: Tween
var _shader_mat: ShaderMaterial

@onready var visual_root: Node2D = $VisualRoot
@onready var sprite: Sprite2D = $VisualRoot/Sprite2D
@onready var anim_player: AnimationPlayer = $VisualRoot/AnimationPlayer
@onready var wall_ray: RayCast2D = $WallRay
@onready var ledge_ray: RayCast2D = $LedgeRay
@onready var health_component: HealthComponent = $HealthComponent
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	if sprite != null:
		if sprite.texture == null:
			sprite.texture = ProceduralSprites.create_ash_walker_texture()
		if sprite.material is ShaderMaterial:
			_shader_mat = sprite.material as ShaderMaterial
	if health_component != null:
		health_component.max_hp = GameConfig.ash_walker_hp
		health_component.reset_health()
		health_component.died.connect(_on_died)
	if hurtbox != null:
		hurtbox.damaged.connect(_on_hurtbox_damaged)
	set_facing(facing_direction)
	play_anim("patrol")


func _physics_process(delta: float) -> void:
	if attack_cooldown_timer > 0.0:
		attack_cooldown_timer = maxf(0.0, attack_cooldown_timer - delta)


func set_facing(direction: int) -> void:
	if direction == 0:
		return
	facing_direction = 1 if direction > 0 else -1
	if sprite != null:
		sprite.flip_h = facing_direction < 0
	if wall_ray != null:
		wall_ray.target_position = Vector2(float(facing_direction) * 28.0, 0.0)
	if ledge_ray != null:
		ledge_ray.position = Vector2(float(facing_direction) * 20.0, -8.0)


func play_anim(anim_name: String) -> void:
	if anim_player == null or not anim_player.has_animation(anim_name):
		return
	if anim_player.current_animation != anim_name:
		anim_player.play(anim_name)


func trigger_flash(color: Color, duration: float) -> void:
	if _shader_mat == null:
		return
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_shader_mat.set_shader_parameter("flash_color", color)
	_shader_mat.set_shader_parameter("flash_amount", 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_method(
		func(val: float) -> void: _shader_mat.set_shader_parameter("flash_amount", val),
		1.0,
		0.0,
		maxf(0.02, duration)
	)


func set_flash_amount(color: Color, amount: float) -> void:
	if _shader_mat == null:
		return
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_shader_mat.set_shader_parameter("flash_color", color)
	_shader_mat.set_shader_parameter("flash_amount", clampf(amount, 0.0, 1.0))


func flip_facing() -> void:
	set_facing(-facing_direction)


func should_turn_around() -> bool:
	if wall_ray != null and wall_ray.is_colliding():
		return true
	if is_on_floor() and ledge_ray != null and not ledge_ray.is_colliding():
		return true
	return false


func get_target_player() -> Player:
	var target: Player = get_tree().get_first_node_in_group("player") as Player
	if target == null or target.is_dead:
		return null
	return target


func is_player_in_detect_range() -> bool:
	if attack_cooldown_timer > 0.0:
		return false
	var target: Player = get_target_player()
	if target == null:
		return false
	var delta_pos: Vector2 = target.global_position - global_position
	return (
		absf(delta_pos.x) <= GameConfig.ash_walker_detect_range_x
		and absf(delta_pos.y) <= GameConfig.ash_walker_detect_range_y
	)


func apply_gravity(delta: float) -> void:
	velocity.y = minf(velocity.y + GameConfig.gravity_down * delta, GameConfig.max_fall_speed)


func spawn_death_burst() -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent == null:
		return
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.global_position = global_position + Vector2(0.0, -22.0)
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 18
	particles.lifetime = 0.4
	particles.spread = 180.0
	particles.initial_velocity_min = 70.0
	particles.initial_velocity_max = 190.0
	particles.gravity = Vector2(0.0, 280.0)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.color = Color(0.85, 0.35, 0.12, 0.95)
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
