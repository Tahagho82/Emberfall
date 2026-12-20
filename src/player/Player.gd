class_name Player
extends CharacterBody2D

## Player controller delegating movement behavior to child FSM states.
## All input reads exclusively from InputMap actions.

var facing_direction: int = 1
var is_invulnerable: bool = false

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var air_dashes_remaining: int = 0
var wall_coyote_timer: float = 0.0
var wall_jump_lock_timer: float = 0.0
var last_wall_normal_x: float = 0.0
var dash_direction_override: int = 0
var recoil_timer: float = 0.0

var _shake_intensity: float = 0.0
var _shake_duration: float = 0.0
var _shake_timer: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var visuals: Node2D = $Visuals
@onready var camera: Camera2D = $Camera2D
@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	_rng.randomize()
	air_dashes_remaining = GameConfig.max_air_dashes
	if camera != null:
		camera.position_smoothing_speed = GameConfig.camera_smoothing_speed
	GameJuice.camera_shake_requested.connect(_on_camera_shake_requested)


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

	if is_on_floor():
		coyote_timer = GameConfig.coyote_time
		wall_coyote_timer = 0.0
		reset_air_dashes()
	else:
		if coyote_timer > 0.0:
			coyote_timer = maxf(0.0, coyote_timer - delta)

		if is_on_wall_only():
			var wall_normal_x: float = get_wall_normal().x
			if not is_zero_approx(wall_normal_x):
				last_wall_normal_x = wall_normal_x
			wall_coyote_timer = GameConfig.wall_coyote_time
			reset_air_dashes()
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


func apply_pogo_bounce() -> void:
	velocity.y = GameConfig.pogo_bounce_velocity
	reset_air_dashes()
	coyote_timer = 0.0
	jump_buffer_timer = 0.0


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
	velocity.y = minf(velocity.y + gravity_strength * delta, GameConfig.max_fall_speed)


func set_facing(direction: int) -> void:
	if direction == 0 or direction == facing_direction:
		return
	facing_direction = direction
	if visuals != null:
		visuals.scale.x = float(facing_direction)
