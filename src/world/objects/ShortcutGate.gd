class_name ShortcutGate
extends StaticBody2D

## Solid barrier linked to a persistent SaveManager flag. Slides open smoothly when unlocked.

@export var flag_name: String = ""
@export var gate_size: Vector2 = Vector2(36.0, 150.0)
@export var slide_height: float = 150.0
@export var locked_hint_text: String = ""

var _is_open: bool = false
var _slide_tween: Tween

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual_root: Node2D = $VisualRoot
@onready var body_rect: ColorRect = $VisualRoot/Body
@onready var core_strip: ColorRect = $VisualRoot/EmberStrip
@onready var hint_area: Area2D = $HintArea
@onready var hint_label: Label = $HintLabel


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_apply_size()

	if hint_label != null:
		hint_label.text = locked_hint_text
		hint_label.visible = false
	if hint_area != null:
		hint_area.body_entered.connect(_on_hint_entered)
		hint_area.body_exited.connect(_on_hint_exited)

	SaveManager.flag_changed.connect(_on_flag_changed)

	if not flag_name.is_empty() and SaveManager.get_flag(flag_name):
		_open_instant()


func _apply_size() -> void:
	var half_w: float = gate_size.x * 0.5
	var h: float = gate_size.y

	if collision_shape != null:
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = gate_size
		collision_shape.shape = shape
		collision_shape.position = Vector2(0.0, -h * 0.5)

	if body_rect != null:
		body_rect.offset_left = -half_w
		body_rect.offset_right = half_w
		body_rect.offset_top = -h
		body_rect.offset_bottom = 0.0

	if core_strip != null:
		core_strip.offset_left = -4.0
		core_strip.offset_right = 4.0
		core_strip.offset_top = -h
		core_strip.offset_bottom = 0.0

	if hint_label != null:
		hint_label.offset_top = -h - 38.0
		hint_label.offset_bottom = -h - 10.0


func _open_instant() -> void:
	_is_open = true
	collision_layer = 0
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	if visual_root != null:
		visual_root.position.y = -slide_height
		visual_root.visible = false
	if hint_label != null:
		hint_label.visible = false


func _open_animated() -> void:
	if _is_open:
		return
	_is_open = true
	collision_layer = 0
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	if hint_label != null:
		hint_label.visible = false

	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 0.85, 0.22)
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	if visual_root != null:
		_slide_tween = create_tween()
		_slide_tween.tween_property(visual_root, "position:y", -slide_height, 0.45)
		_slide_tween.tween_callback(func() -> void: visual_root.visible = false)


func _on_flag_changed(key: String, value: bool) -> void:
	if key == flag_name and value:
		_open_animated()


func _on_hint_entered(body: Node2D) -> void:
	if _is_open or locked_hint_text.is_empty():
		return
	if body is Player and hint_label != null:
		hint_label.visible = true


func _on_hint_exited(body: Node2D) -> void:
	if body is Player and hint_label != null:
		hint_label.visible = false
