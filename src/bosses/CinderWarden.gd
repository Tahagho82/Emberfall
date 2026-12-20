class_name CinderWarden
extends CharacterBody2D

## First Boss: The Cinder Warden — hyper-armor FSM boss with 3 telegraphed attacks and Phase 2 escalation.

signal boss_defeated()
signal phase2_started()

const SHOCKWAVE_SCENE: PackedScene = preload("res://src/bosses/hazards/Shockwave.tscn")
const EMBER_PILLAR_SCENE: PackedScene = preload("res://src/bosses/hazards/EmberPillar.tscn")

@export var arena_left_x: float = 520.0
@export var arena_right_x: float = 1720.0
@export var arena_floor_y: float = 600.0

var hazards_container: Node2D
var facing_direction: int = -1
var is_phase2: bool = false
var phase_shift_pending: bool = false
var is_dead: bool = false
var last_attack_name: String = ""
var same_attack_streak: int = 0

var _flash_tween: Tween
var _shader_mat: ShaderMaterial
var _pulse_time: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var visual_root: Node2D = $VisualRoot
@onready var sprite: Sprite2D = $VisualRoot/Sprite2D
@onready var anim_player: AnimationPlayer = $VisualRoot/AnimationPlayer
@onready var weapon_pivot: Node2D = $VisualRoot/WeaponPivot
@onready var sword_sprite: Sprite2D = $VisualRoot/WeaponPivot/SwordSprite
@onready var health_component: HealthComponent = $HealthComponent
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	_rng.randomize()
	if sprite != null:
		if sprite.texture == null:
			sprite.texture = ProceduralSprites.create_cinder_warden_texture()
		if sprite.material is ShaderMaterial:
			_shader_mat = sprite.material as ShaderMaterial
	if sword_sprite != null and sword_sprite.texture == null:
		sword_sprite.texture = ProceduralSprites.create_warden_sword_texture()
	if health_component != null:
		health_component.max_hp = GameConfig.boss_max_hp
		health_component.reset_health()
		health_component.health_changed.connect(_on_health_changed)
		health_component.died.connect(_on_died)
	if hurtbox != null:
		hurtbox.damaged.connect(_on_hurtbox_damaged)
	set_facing(facing_direction)
	play_anim("dormant")


func _process(delta: float) -> void:
	if is_phase2 and not is_dead and sprite != null:
		_pulse_time += delta
		var pulse: float = 1.08 + 0.14 * sin(_pulse_time * 12.0)
		sprite.modulate = Color(pulse, pulse * 0.88, pulse * 0.78, 1.0)


func activate() -> void:
	if is_dead:
		return
	if state_machine != null and state_machine.current_state != null:
		if state_machine.current_state.name.to_lower() == "dormant":
			state_machine.force_transition("Intro")


func reset_boss(spawn_pos: Vector2) -> void:
	global_position = spawn_pos
	velocity = Vector2.ZERO
	is_phase2 = false
	phase_shift_pending = false
	is_dead = false
	last_attack_name = ""
	same_attack_streak = 0
	_pulse_time = 0.0

	if health_component != null:
		health_component.max_hp = GameConfig.boss_max_hp
		health_component.reset_health()
	if body_collision != null:
		body_collision.set_deferred("disabled", false)
	if hitbox != null:
		hitbox.set_deferred("monitoring", false)
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", false)
	if visual_root != null:
		visual_root.visible = true
		visual_root.scale = Vector2.ONE
	if sprite != null:
		sprite.modulate = Color.WHITE
	set_flash_amount(Color.WHITE, 0.0)
	if weapon_pivot != null:
		weapon_pivot.rotation = 0.0
	set_facing(-1)

	if state_machine != null:
		state_machine.force_transition("Dormant")


func set_facing(direction: int) -> void:
	if direction == 0:
		return
	facing_direction = 1 if direction > 0 else -1
	if sprite != null:
		sprite.flip_h = facing_direction < 0
	if weapon_pivot != null:
		weapon_pivot.position.x = float(facing_direction) * 20.0
		weapon_pivot.scale.x = float(facing_direction)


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


func face_player() -> void:
	var target: Player = get_target_player()
	if target == null:
		return
	set_facing(1 if target.global_position.x >= global_position.x else -1)


func get_target_player() -> Player:
	var target: Player = get_tree().get_first_node_in_group("player") as Player
	if target == null or target.is_dead:
		return null
	return target


func get_recover_time() -> float:
	return GameConfig.boss_recover_time_p2 if is_phase2 else GameConfig.boss_recover_time_p1


func get_telegraph_duration(base_duration: float) -> float:
	if is_phase2:
		return base_duration * GameConfig.boss_phase2_telegraph_scale
	return base_duration


func get_shockwave_speed() -> float:
	return GameConfig.boss_shockwave_speed_p2 if is_phase2 else GameConfig.boss_shockwave_speed


func get_pillar_count() -> int:
	return GameConfig.boss_pillar_count_p2 if is_phase2 else GameConfig.boss_pillar_count_p1


func pick_next_attack() -> String:
	var candidates: Array[String] = ["DashSlash", "LeapSlam", "EmberPillars"]
	if same_attack_streak >= 2 and candidates.has(last_attack_name):
		candidates.erase(last_attack_name)

	var chosen: String = candidates[_rng.randi_range(0, candidates.size() - 1)]
	if chosen == last_attack_name:
		same_attack_streak += 1
	else:
		last_attack_name = chosen
		same_attack_streak = 1
	return chosen


func set_combat_active(hitbox_on: bool, hurtbox_on: bool) -> void:
	if hitbox != null:
		hitbox.set_deferred("monitoring", hitbox_on)
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", hurtbox_on)


func spawn_shockwaves() -> void:
	var target_parent: Node = hazards_container if hazards_container != null else get_parent()
	if target_parent == null:
		return
	var wave_speed: float = get_shockwave_speed()
	for dir_x: float in [-1.0, 1.0]:
		var wave: BossShockwave = SHOCKWAVE_SCENE.instantiate() as BossShockwave
		wave.global_position = Vector2(global_position.x + dir_x * 32.0, arena_floor_y)
		target_parent.add_child(wave)
		wave.setup(dir_x, wave_speed, arena_left_x + 20.0, arena_right_x - 20.0)


func spawn_ember_pillars() -> void:
	var target_parent: Node = hazards_container if hazards_container != null else get_parent()
	if target_parent == null:
		return

	var count: int = get_pillar_count()
	var margin: float = 76.0
	var min_x: float = arena_left_x + margin
	var max_x: float = arena_right_x - margin
	var positions: Array[float] = []

	var target: Player = get_target_player()
	var player_x: float = clampf(target.global_position.x, min_x, max_x) if target != null else (min_x + max_x) * 0.5
	positions.append(player_x)

	var attempts: int = 0
	while positions.size() < count and attempts < 40:
		attempts += 1
		var candidate_x: float = _rng.randf_range(min_x, max_x)
		var too_close: bool = false
		for existing_x: float in positions:
			if absf(candidate_x - existing_x) < 175.0:
				too_close = true
				break
		if not too_close:
			positions.append(candidate_x)

	var step: float = (max_x - min_x) / float(maxi(1, count))
	var fallback_idx: int = 0
	while positions.size() < count:
		positions.append(clampf(min_x + (float(fallback_idx) + 0.5) * step, min_x, max_x))
		fallback_idx += 1

	var telegraph: float = get_telegraph_duration(GameConfig.boss_pillar_telegraph)
	for x_pos: float in positions:
		var pillar: BossEmberPillar = EMBER_PILLAR_SCENE.instantiate() as BossEmberPillar
		pillar.global_position = Vector2(x_pos, arena_floor_y)
		target_parent.add_child(pillar)
		pillar.setup(telegraph)


func spawn_ember_burst(amount: int, speed_max: float) -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent == null:
		return
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.global_position = global_position + Vector2(0.0, -56.0)
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = amount
	particles.lifetime = 0.65
	particles.spread = 180.0
	particles.initial_velocity_min = 90.0
	particles.initial_velocity_max = speed_max
	particles.gravity = Vector2(0.0, 220.0)
	particles.scale_amount_min = 4.0
	particles.scale_amount_max = 8.0
	particles.color = Color(1.0, 0.52, 0.14, 0.98)
	spawn_parent.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func _on_hurtbox_damaged(incoming_hitbox: Hitbox) -> void:
	if is_dead or incoming_hitbox == null or health_component == null:
		return
	# Hyper-armor: brief shader flash only, never interrupts attack animations.
	trigger_flash(Color.WHITE, 0.09)
	health_component.take_damage(incoming_hitbox.damage, incoming_hitbox.global_position)


func _on_health_changed(current_hp: int, max_hp: int) -> void:
	if is_phase2 or phase_shift_pending or is_dead or max_hp <= 0:
		return
	var ratio: float = float(current_hp) / float(max_hp)
	if current_hp > 0 and ratio <= GameConfig.boss_phase2_hp_ratio:
		phase_shift_pending = true


func _on_died() -> void:
	if is_dead:
		return
	is_dead = true
	if state_machine != null:
		state_machine.force_transition("Defeated")
