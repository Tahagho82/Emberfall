extends CanvasLayer

## Minimalist Boss HP bar anchored bottom-center, auto-shifting above Android touch controls.

const BAR_WIDTH: float = 520.0
const DESKTOP_BOTTOM_OFFSET: float = -34.0
const TOUCH_BOTTOM_OFFSET: float = -252.0

var _is_touch_device: bool = false
var _fade_tween: Tween
var _bar_tween: Tween
var _is_phase2: bool = false

@onready var root_control: Control = $Root
@onready var container: Control = $Root/Container
@onready var title_label: Label = $Root/Container/TitleLabel
@onready var border_rect: ColorRect = $Root/Container/Bar/Border
@onready var fill_rect: ColorRect = $Root/Container/Bar/Fill


func _ready() -> void:
	_is_touch_device = DisplayServer.is_touchscreen_available()
	visible = false
	if root_control != null:
		root_control.modulate.a = 0.0
	_update_vertical_offset()


func _process(_delta: float) -> void:
	_update_vertical_offset()


func _update_vertical_offset() -> void:
	if container == null:
		return
	var touch_active: bool = _is_touch_device or GameConfig.force_touch_controls
	var target_bottom: float = TOUCH_BOTTOM_OFFSET if touch_active else DESKTOP_BOTTOM_OFFSET
	if not is_equal_approx(container.offset_bottom, target_bottom):
		container.offset_bottom = target_bottom
		container.offset_top = target_bottom - 52.0


func show_boss_bar(boss_name: String, current_hp: int, max_hp: int) -> void:
	_is_phase2 = false
	if title_label != null:
		title_label.text = boss_name
	_apply_phase_colors()
	set_health(current_hp, max_hp, true)
	visible = true

	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.set_ignore_time_scale(true)
	_fade_tween.tween_property(root_control, "modulate:a", 1.0, 0.35)


func hide_boss_bar() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if not visible:
		return
	_fade_tween = create_tween()
	_fade_tween.set_ignore_time_scale(true)
	_fade_tween.tween_property(root_control, "modulate:a", 0.0, 0.3)
	_fade_tween.tween_callback(func() -> void: visible = false)


func set_phase2(active: bool) -> void:
	_is_phase2 = active
	_apply_phase_colors()


func set_health(current_hp: int, max_hp: int, instant: bool = false) -> void:
	if fill_rect == null or max_hp <= 0:
		return
	var ratio: float = clampf(float(current_hp) / float(max_hp), 0.0, 1.0)
	var target_right: float = 2.0 + ratio * (BAR_WIDTH - 4.0)

	if _bar_tween != null and _bar_tween.is_valid():
		_bar_tween.kill()

	if instant:
		fill_rect.offset_right = target_right
	else:
		_bar_tween = create_tween()
		_bar_tween.set_ignore_time_scale(true)
		_bar_tween.tween_property(fill_rect, "offset_right", target_right, 0.14)


func _apply_phase_colors() -> void:
	if fill_rect != null:
		fill_rect.color = Color(1.0, 0.62, 0.18, 1.0) if _is_phase2 else Color(1.0, 0.4, 0.1, 1.0)
	if border_rect != null:
		border_rect.color = Color(1.0, 0.72, 0.32, 0.95) if _is_phase2 else Color(0.5, 0.44, 0.5, 0.9)
