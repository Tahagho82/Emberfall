class_name Player
extends CharacterBody2D

## Player controller delegating movement behavior to child FSM states.
## All input reads exclusively from InputMap actions.

signal ember_changed(current: float, max_val: float)
signal player_died()

var facing_direction: int = 1
var is_invulnerable: bool = false
var is_dead: bool = false
var current_ember: float = 0.0
var last_damage_source_pos: Vector2 = Vector2.ZERO

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var air_dashes_remaining: int = 0
var air_jumps_remaining: int = 0
var wall_coyote_timer: float = 0.0
var wall_jump_lock_timer: float = 0.0
var last_wall_normal_x: float = 0.0
var dash_direction_override: int = 0
var recoil_timer: float = 0.0
var invulnerability_timer: float = 0.0
var _hover_timer: float = 0.0

var _dash_invulnerable: bool = false
var _blink_timer: float = 0.0
var _shake_intensity: float = 0.0
var _shake_duration: float = 0.0
var _shake_timer: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var visual_root: Node2D = $VisualRoot
@onready var sprite: Sprite2D = $VisualRoot/Sprite2D
@onready var anim_player: AnimationPlayer = $VisualRoot/AnimationPlayer
@onready var camera: Camera2D = $Camera2D
@onready var state_machine: StateMachine = $StateMachine
@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var heal_aura: Polygon2D = $HealAura

var _flash_tween: Tween
var _shader_mat: ShaderMaterial


func _ready() -> void:
	add_to_group("player")
	_rng.randomize()
	air_dashes_remaining = GameConfig.max_air_dashes
	air_jumps_remaining = GameConfig.max_air_jumps
	if sprite != null:
		if sprite.texture == null:
			sprite.texture = ProceduralSprites.create_player_texture()
		sprite.flip_h = facing_direction < 0
		if sprite.material is ShaderMaterial:
			_shader_mat = sprite.material as ShaderMaterial
	if camera != null:
		camera.position_smoothing_speed = GameConfig.camera_smoothing_speed
	if heal_aura != null:
		heal_aura.visible = false
	if health_component != null:
		health_component.max_hp = SaveManager.player_max_hp
		health_component.reset_health()
		health_component.died.connect(_on_died)
	if hurtbox != null:
		hurtbox.damaged.connect(_on_hurtbox_damaged)
	GameJuice.camera_shake_requested.connect(_on_camera_shake_requested)
	ember_changed.emit(current_ember, GameConfig.max_ember)
	play_anim("idle")


func _process(delta: float) -> void:
	if camera == null:
		return

	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)
		if _shake_duration > 0.0:
			var ratio: float = _shake_timer / _shake_duration
			var amplitude: float = _shake_intensity * ratio
			camera.offset = Vector2(
				_rng.randf_range(-amplitude, amplitude),
				_rng.randf_range(-amplitude, amplitude)
			)
	elif camera.offset != Vector2.ZERO:
		camera.offset = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_update_timers(delta)


func _update_timers(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = GameConfig.jump_buffer_time
	elif jump_buffer_timer > 0.0:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)

	if wall_jump_lock_timer > 0.0:
		wall_jump_lock_timer = maxf(0.0, wall_jump_lock_timer - delta)

	if recoil_timer > 0.0:
		recoil_timer = maxf(0.0, recoil_timer - delta)

	if _hover_timer > 0.0:
		_hover_timer = maxf(0.0, _hover_timer - delta)

	if invulnerability_timer > 0.0:
		invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
		_blink_timer += delta
		if _blink_timer >= GameConfig.player_hurt_blink_interval and visual_root != null:
			_blink_timer = 0.0
			visual_root.modulate.a = 0.35 if visual_root.modulate.a > 0.5 else 1.0
		if invulnerability_timer <= 0.0 and visual_root != null:
			visual_root.modulate.a = 1.0
		_sync_invulnerability()

	if is_on_floor():
		coyote_timer = GameConfig.coyote_time
		wall_coyote_timer = 0.0
		reset_air_dashes()
		reset_air_jumps()
	else:
		if coyote_timer > 0.0:
			coyote_timer = maxf(0.0, coyote_timer - delta)

		if is_on_wall_only():
			var wall_normal_x: float = get_wall_normal().x
			if not is_zero_approx(wall_normal_x):
				last_wall_normal_x = wall_normal_x
			wall_coyote_timer = GameConfig.wall_coyote_time
			reset_air_dashes()
			reset_air_jumps()
		elif wall_coyote_timer > 0.0:
			wall_coyote_timer = maxf(0.0, wall_coyote_timer - delta)


func get_move_input() -> float:
	return Input.get_axis("move_left", "move_right")


func has_buffered_jump() -> bool:
	return jump_buffer_timer > 0.0


func can_jump() -> bool:
	return coyote_timer > 0.0


func perform_jump() -> void:
	velocity.y = GameConfig.jump_velocity
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	AudioManager.play_jump()


func can_dash() -> bool:
	if dash_cooldown_timer > 0.0:
		return false
	if is_on_floor():
		return true
	return air_dashes_remaining > 0


func is_dashing() -> bool:
	if state_machine == null or state_machine.current_state == null:
		return false
	return state_machine.current_state.name.to_lower() == "dash"


func is_healing() -> bool:
	if state_machine == null or state_machine.current_state == null:
		return false
	return state_machine.current_state.name.to_lower() == "heal"


func is_hurt() -> bool:
	if state_machine == null or state_machine.current_state == null:
		return false
	return state_machine.current_state.name.to_lower() == "hurt"


func set_dash_invulnerable(active: bool) -> void:
	_dash_invulnerable = active
	_sync_invulnerability()


func start_hurt_invulnerability() -> void:
	invulnerability_timer = GameConfig.player_invulnerability_time
	_blink_timer = 0.0
	_sync_invulnerability()


func _sync_invulnerability() -> void:
	is_invulnerable = _dash_invulnerable or invulnerability_timer > 0.0


func add_ember(amount: float) -> void:
	if amount <= 0.0 or is_dead:
		return
	current_ember = minf(GameConfig.max_ember, current_ember + amount)
	ember_changed.emit(current_ember, GameConfig.max_ember)


func can_heal() -> bool:
	if health_component == null or is_dead:
		return false
	return current_ember >= GameConfig.heal_ember_cost and health_component.current_hp < health_component.max_hp


func complete_heal() -> void:
	if not can_heal():
		return
	current_ember = maxf(0.0, current_ember - GameConfig.heal_ember_cost)
	ember_changed.emit(current_ember, GameConfig.max_ember)
	health_component.heal(GameConfig.heal_amount)
	AudioManager.play_heal()
	trigger_flash(Color(1.0, 0.72, 0.32, 1.0), 0.22)
	spawn_heal_burst()


func spawn_heal_burst() -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent == null:
		return
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.global_position = global_position + Vector2(0.0, -24.0)
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 16
	particles.lifetime = 0.35
	particles.spread = 180.0
	particles.initial_velocity_min = 60.0
	particles.initial_velocity_max = 150.0
	particles.gravity = Vector2(0.0, -90.0)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.color = Color(1.0, 0.55, 0.18, 0.95)
	spawn_parent.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func respawn_at(spawn_pos: Vector2) -> void:
	global_position = spawn_pos
	velocity = Vector2.ZERO
	is_dead = false
	_dash_invulnerable = false
	invulnerability_timer = 0.0
	_blink_timer = 0.0
	_sync_invulnerability()

	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	dash_cooldown_timer = 0.0
	wall_coyote_timer = 0.0
	wall_jump_lock_timer = 0.0
	recoil_timer = 0.0
	_hover_timer = 0.0
	dash_direction_override = 0
	reset_air_dashes()
	reset_air_jumps()

	current_ember = 0.0
	ember_changed.emit(current_ember, GameConfig.max_ember)

	if health_component != null:
		health_component.max_hp = SaveManager.player_max_hp
		health_component.reset_health()
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", true)
	if visual_root != null:
		visual_root.visible = true
		visual_root.modulate = Color.WHITE
	if _shader_mat != null:
		_shader_mat.set_shader_parameter("flash_amount", 0.0)
	if heal_aura != null:
		heal_aura.visible = false
	if state_machine != null:
		state_machine.force_transition("Idle")
	play_anim("idle")


func _on_hurtbox_damaged(hitbox: Hitbox) -> void:
	if is_dead or is_invulnerable or hitbox == null or health_component == null:
		return

	last_damage_source_pos = hitbox.global_position
	health_component.take_damage(hitbox.damage, last_damage_source_pos)
	AudioManager.play_hurt()

	if health_component.current_hp > 0 and state_machine != null:
		state_machine.force_transition("Hurt")


func _on_died() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	_dash_invulnerable = false
	invulnerability_timer = 0.0
	_sync_invulnerability()
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", false)
	if heal_aura != null:
		heal_aura.visible = false
	if visual_root != null:
		visual_root.visible = false
	spawn_heal_burst()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 1.5, GameConfig.camera_shake_duration * 1.5)
	player_died.emit()


func apply_pogo_bounce() -> void:
	velocity.y = GameConfig.pogo_bounce_velocity
	reset_air_dashes()
	reset_air_jumps()
	coyote_timer = 0.0
	jump_buffer_timer = 0.0


func reset_air_jumps() -> void:
	air_jumps_remaining = GameConfig.max_air_jumps


func can_double_jump() -> bool:
	return (
		not is_on_floor()
		and coyote_timer <= 0.0
		and not can_wall_jump()
		and SaveManager.get_flag("ability_double_jump")
		and air_jumps_remaining > 0
	)


func perform_double_jump() -> void:
	air_jumps_remaining = maxi(0, air_jumps_remaining - 1)
	velocity.y = GameConfig.double_jump_velocity
	jump_buffer_timer = 0.0
	AudioManager.play_double_jump()
	spawn_double_jump_wings()
	play_anim("double_jump")


func spawn_double_jump_wings() -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent == null:
		return
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.global_position = global_position + Vector2(0.0, -4.0)
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 16
	particles.lifetime = 0.3
	particles.direction = Vector2(0.0, 1.0)
	particles.spread = 80.0
	particles.initial_velocity_min = 70.0
	particles.initial_velocity_max = 170.0
	particles.gravity = Vector2(0.0, -60.0)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.color = Color(1.0, 0.62, 0.2, 0.95)
	spawn_parent.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func spend_ember(amount: float) -> bool:
	if current_ember < amount:
		return false
	current_ember = maxf(0.0, current_ember - amount)
	ember_changed.emit(current_ember, GameConfig.max_ember)
	return true


func apply_ember_blast_recoil() -> void:
	velocity.x = -float(facing_direction) * GameConfig.ember_blast_recoil
	recoil_timer = 0.09
	if not is_on_floor():
		velocity.y = 0.0
		_hover_timer = GameConfig.ember_blast_hover_time


func apply_horizontal_recoil(direction_x: float) -> void:
	velocity.x = direction_x * GameConfig.horizontal_recoil_velocity
	recoil_timer = GameConfig.horizontal_recoil_time


func _on_camera_shake_requested(intensity: float, duration: float) -> void:
	if duration <= 0.0 or intensity <= 0.0:
		return
	_shake_intensity = maxf(_shake_intensity, intensity) if _shake_timer > 0.0 else intensity
	_shake_duration = duration
	_shake_timer = duration


func reset_air_dashes() -> void:
	air_dashes_remaining = GameConfig.max_air_dashes


func consume_air_dash_if_airborne() -> void:
	if not is_on_floor():
		air_dashes_remaining = maxi(0, air_dashes_remaining - 1)


func start_dash_cooldown() -> void:
	dash_cooldown_timer = GameConfig.dash_cooldown


func can_wall_jump() -> bool:
	return not is_on_floor() and wall_coyote_timer > 0.0 and not is_zero_approx(last_wall_normal_x)


func perform_wall_jump() -> void:
	var push_dir: float = signf(last_wall_normal_x)
	velocity.x = push_dir * GameConfig.wall_jump_velocity_x
	velocity.y = GameConfig.wall_jump_velocity_y
	set_facing(1 if push_dir > 0.0 else -1)
	wall_jump_lock_timer = GameConfig.wall_jump_lock_time
	wall_coyote_timer = 0.0
	jump_buffer_timer = 0.0
	coyote_timer = 0.0
	reset_air_dashes()
	reset_air_jumps()
	AudioManager.play_jump()


func is_pressing_toward_wall() -> bool:
	if not is_on_wall_only():
		return false
	var input_axis: float = get_move_input()
	if is_zero_approx(input_axis):
		return false
	var wall_normal_x: float = get_wall_normal().x
	if is_zero_approx(wall_normal_x):
		return false
	return signf(input_axis) == -signf(wall_normal_x)


func spawn_dash_ghost() -> void:
	var parent_node: Node = get_parent()
	if parent_node == null:
		return

	var ghost: ColorRect = ColorRect.new()
	ghost.size = Vector2(28.0, 48.0)
	ghost.global_position = global_position + Vector2(-14.0, -48.0)
	ghost.color = Color(1.0, 0.416, 0.102, 0.65)
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.z_index = z_index - 1
	parent_node.add_child(ghost)

	var tween: Tween = ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, GameConfig.dash_ghost_fade_time)
	tween.tween_callback(ghost.queue_free)


func apply_horizontal_movement(delta: float, on_ground: bool) -> void:
	if recoil_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, GameConfig.air_friction * delta)
		return

	if not on_ground and wall_jump_lock_timer > 0.0:
		return

	var input_axis: float = get_move_input()
	var target_speed: float = input_axis * GameConfig.move_speed

	if absf(input_axis) > 0.0:
		var accel: float = GameConfig.ground_accel if on_ground else GameConfig.air_accel
		if velocity.x != 0.0 and signf(input_axis) != signf(velocity.x):
			var turn_decel: float = GameConfig.ground_friction if on_ground else GameConfig.air_accel
			accel = maxf(accel, turn_decel)
		velocity.x = move_toward(velocity.x, target_speed, accel * delta)
		set_facing(1 if input_axis > 0.0 else -1)
	else:
		var friction: float = GameConfig.ground_friction if on_ground else GameConfig.air_friction
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)


func apply_gravity(delta: float, gravity_strength: float) -> void:
	if _hover_timer > 0.0:
		velocity.y = 0.0
		return
	velocity.y = minf(velocity.y + gravity_strength * delta, GameConfig.max_fall_speed)


func set_facing(direction: int) -> void:
	if direction == 0 or direction == facing_direction:
		return
	facing_direction = direction
	if sprite != null:
		sprite.flip_h = facing_direction < 0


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
