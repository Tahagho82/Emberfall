class_name CombatController
extends Node2D

## Independent 4-directional melee combat controller attached to Player.
## Supports running/jumping while slashing, pogo bounces, horizontal recoil, and impact feedback.

const EMBER_BLAST_SCENE: PackedScene = preload("res://src/player/EmberBlast.tscn")

var player: Player
var _attack_active: bool = false
var _attack_timer: float = 0.0
var _attack_cooldown_timer: float = 0.0
var _cast_cooldown_timer: float = 0.0
var _current_attack_direction: Vector2 = Vector2.RIGHT
var _recoil_applied_this_swing: bool = false

@onready var pivot: Node2D = $Pivot
@onready var hitbox: Hitbox = $Pivot/Hitbox
@onready var slash_sprite: Sprite2D = $Pivot/SlashSprite
@onready var slash_anim: AnimationPlayer = $Pivot/SlashAnim


func _ready() -> void:
	player = owner as Player
	if player == null:
		push_warning("CombatController could not resolve owning Player node.")

	if slash_sprite != null:
		if slash_sprite.texture == null:
			slash_sprite.texture = ProceduralSprites.create_slash_texture()
		slash_sprite.visible = false

	if hitbox != null:
		hitbox.hit_confirmed.connect(_on_hitbox_hit_confirmed)


func _physics_process(delta: float) -> void:
	if player == null:
		return

	if _attack_cooldown_timer > 0.0:
		_attack_cooldown_timer = maxf(0.0, _attack_cooldown_timer - delta)

	if _cast_cooldown_timer > 0.0:
		_cast_cooldown_timer = maxf(0.0, _cast_cooldown_timer - delta)

	if Input.is_action_just_pressed("cast") and _can_cast():
		_cast_ember_blast()

	if _attack_active:
		if player.is_dashing() or player.is_hurt() or player.is_dead:
			_end_attack()
			return

		_attack_timer = maxf(0.0, _attack_timer - delta)
		if slash_sprite != null and GameConfig.attack_duration > 0.0:
			slash_sprite.modulate.a = _attack_timer / GameConfig.attack_duration

		if _attack_timer <= 0.0:
			_end_attack()
		return

	if Input.is_action_just_pressed("attack") and _can_attack():
		_start_attack()


func _can_attack() -> bool:
	return (
		not player.is_dashing()
		and not player.is_healing()
		and not player.is_hurt()
		and not player.is_dead
		and not _attack_active
		and _attack_cooldown_timer <= 0.0
	)


func _can_cast() -> bool:
	return (
		not player.is_dashing()
		and not player.is_healing()
		and not player.is_hurt()
		and not player.is_dead
		and _cast_cooldown_timer <= 0.0
		and SaveManager.get_flag("ability_ember_blast")
		and player.current_ember >= GameConfig.ember_blast_cost
	)


func _cast_ember_blast() -> void:
	if not player.spend_ember(GameConfig.ember_blast_cost):
		return
	_cast_cooldown_timer = GameConfig.ember_blast_cooldown

	var spawn_parent: Node = player.get_parent()
	if spawn_parent != null:
		var blast: EmberBlast = EMBER_BLAST_SCENE.instantiate() as EmberBlast
		blast.global_position = player.global_position + Vector2(float(player.facing_direction) * 28.0, -24.0)
		spawn_parent.add_child(blast)
		blast.setup(float(player.facing_direction))

	player.apply_ember_blast_recoil()
	player.trigger_flash(Color(1.0, 0.58, 0.18, 1.0), 0.12)
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 0.85, 0.12)
	AudioManager.play_ember_blast()


func _determine_attack_direction() -> Vector2:
	if Input.is_action_pressed("look_up"):
		return Vector2.UP
	if Input.is_action_pressed("look_down") and not player.is_on_floor():
		return Vector2.DOWN
	return Vector2(float(player.facing_direction), 0.0)


func _start_attack() -> void:
	_current_attack_direction = _determine_attack_direction()
	_attack_active = true
	_attack_timer = GameConfig.attack_duration
	_attack_cooldown_timer = GameConfig.attack_cooldown
	_recoil_applied_this_swing = false

	if pivot != null:
		pivot.rotation = _current_attack_direction.angle()

	if slash_sprite != null:
		slash_sprite.visible = true
		slash_sprite.modulate.a = 1.0
	if slash_anim != null and slash_anim.has_animation("slash"):
		slash_anim.speed_scale = 0.14 / maxf(0.01, GameConfig.attack_duration)
		slash_anim.stop()
		slash_anim.play("slash")

	if _current_attack_direction == Vector2.UP:
		player.play_anim("attack_up")
	elif _current_attack_direction == Vector2.DOWN:
		player.play_anim("attack_down")
	else:
		player.play_anim("attack_side")

	if hitbox != null:
		var knockback: Vector2 = _current_attack_direction * GameConfig.horizontal_recoil_velocity
		hitbox.begin_swing(GameConfig.attack_damage, _current_attack_direction, knockback)
	AudioManager.play_slash()


func _end_attack() -> void:
	_attack_active = false
	_attack_timer = 0.0

	if slash_sprite != null:
		slash_sprite.visible = false
		slash_sprite.modulate.a = 1.0
	if slash_anim != null:
		slash_anim.stop()

	if hitbox != null:
		hitbox.end_swing()


func _on_hitbox_hit_confirmed(hurtbox: Hurtbox) -> void:
	GameJuice.apply_hitstop(GameConfig.hitstop_duration)
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity, GameConfig.camera_shake_duration)

	var impact_pos: Vector2 = global_position + _current_attack_direction * 42.0
	if hurtbox != null:
		impact_pos = global_position.lerp(hurtbox.global_position, 0.65)
		if hurtbox.grants_ember:
			player.add_ember(GameConfig.ember_per_hit)
	_spawn_impact_sparks(impact_pos)

	if _current_attack_direction == Vector2.DOWN and hurtbox != null and hurtbox.is_pogoable:
		player.apply_pogo_bounce()
		AudioManager.play_pogo()
	else:
		AudioManager.play_hit()
		if absf(_current_attack_direction.x) > 0.5 and not _recoil_applied_this_swing:
			player.apply_horizontal_recoil(-signf(_current_attack_direction.x))
			_recoil_applied_this_swing = true


func _spawn_impact_sparks(world_pos: Vector2) -> void:
	var spawn_parent: Node = player.get_parent() if player != null else get_tree().current_scene
	if spawn_parent == null:
		return

	var sparks: CPUParticles2D = CPUParticles2D.new()
	sparks.global_position = world_pos
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.amount = 10
	sparks.lifetime = 0.22
	sparks.direction = -_current_attack_direction
	sparks.spread = 85.0
	sparks.initial_velocity_min = 160.0
	sparks.initial_velocity_max = 320.0
	sparks.gravity = Vector2(0.0, 260.0)
	sparks.scale_amount_min = 3.0
	sparks.scale_amount_max = 6.0

	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color(1.0, 0.96, 0.85, 1.0))
	gradient.add_point(0.35, Color(1.0, 0.45, 0.1, 1.0))
	gradient.set_color(gradient.get_point_count() - 1, Color(1.0, 0.35, 0.05, 0.0))
	sparks.color_ramp = gradient

	spawn_parent.add_child(sparks)
	sparks.emitting = true
	sparks.finished.connect(sparks.queue_free)
