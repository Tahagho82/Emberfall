class_name CrackedWall
extends StaticBody2D

## Destructible stone wall breakable ONLY by an EmberBlast projectile (sword slashes rattle it).

@export var flag_name: String = ""
@export var wall_size: Vector2 = Vector2(44.0, 160.0)

var _broken: bool = false
var _rattle_tween: Tween

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hurtbox_shape: CollisionShape2D = $Hurtbox/CollisionShape2D
@onready var visual_root: Node2D = $VisualRoot
@onready var body_rect: ColorRect = $VisualRoot/Body
@onready var crack1: ColorRect = $VisualRoot/Crack1
@onready var crack2: ColorRect = $VisualRoot/Crack2
@onready var crack3: ColorRect = $VisualRoot/Crack3


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0

	if not flag_name.is_empty() and SaveManager.get_flag(flag_name):
		queue_free()
		return

	_apply_size()
	if hurtbox != null:
		hurtbox.damaged.connect(_on_damaged)


func _apply_size() -> void:
	var half_w: float = wall_size.x * 0.5
	var h: float = wall_size.y

	if collision_shape != null:
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = wall_size
		collision_shape.shape = shape
		collision_shape.position = Vector2(0.0, -h * 0.5)

	if hurtbox != null:
		hurtbox.position = Vector2(0.0, -h * 0.5)
	if hurtbox_shape != null:
		var hb_shape: RectangleShape2D = RectangleShape2D.new()
		hb_shape.size = wall_size + Vector2(14.0, 8.0)
		hurtbox_shape.shape = hb_shape

	if body_rect != null:
		body_rect.offset_left = -half_w
		body_rect.offset_right = half_w
		body_rect.offset_top = -h
		body_rect.offset_bottom = 0.0

	if crack1 != null:
		crack1.offset_top = -h * 0.78
		crack1.offset_bottom = -h * 0.72
	if crack2 != null:
		crack2.offset_top = -h * 0.5
		crack2.offset_bottom = -h * 0.44
	if crack3 != null:
		crack3.offset_top = -h * 0.25
		crack3.offset_bottom = -h * 0.19


func _on_damaged(incoming_hitbox: Hitbox) -> void:
	if _broken:
		return

	if incoming_hitbox != null and incoming_hitbox.is_projectile:
		_shatter()
	else:
		_rattle()


func _rattle() -> void:
	if visual_root == null:
		return
	if _rattle_tween != null and _rattle_tween.is_valid():
		_rattle_tween.kill()
	visual_root.modulate = Color(1.9, 1.5, 1.2, 1.0)
	visual_root.position.x = 5.0
	_rattle_tween = create_tween()
	_rattle_tween.set_parallel(true)
	_rattle_tween.tween_property(visual_root, "modulate", Color.WHITE, 0.12)
	_rattle_tween.tween_property(visual_root, "position:x", -4.0, 0.04)
	_rattle_tween.chain().tween_property(visual_root, "position:x", 0.0, 0.05)


func _shatter() -> void:
	_broken = true
	if not flag_name.is_empty():
		SaveManager.set_flag(flag_name, true)
	SaveManager.save_game()

	AudioManager.play_wall_break()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 1.4, 0.26)
	_spawn_debris()

	collision_layer = 0
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", false)
	if visual_root != null:
		visual_root.visible = false
	queue_free()


func _spawn_debris() -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent == null:
		return
	var debris: CPUParticles2D = CPUParticles2D.new()
	debris.global_position = global_position + Vector2(0.0, -wall_size.y * 0.5)
	debris.one_shot = true
	debris.explosiveness = 1.0
	debris.amount = 26
	debris.lifetime = 0.6
	debris.spread = 180.0
	debris.initial_velocity_min = 90.0
	debris.initial_velocity_max = 260.0
	debris.gravity = Vector2(0.0, 420.0)
	debris.scale_amount_min = 4.0
	debris.scale_amount_max = 8.0
	debris.color = Color(1.0, 0.5, 0.16, 0.96)
	spawn_parent.add_child(debris)
	debris.emitting = true
	debris.finished.connect(debris.queue_free)
