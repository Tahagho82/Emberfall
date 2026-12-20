extends CanvasLayer

## Cross-platform Android Touch HUD bound directly to InputMap actions.
## Automatically shown on touch devices or when GameConfig.force_touch_controls is true.

const IDLE_ALPHA: float = 0.65
const PRESSED_ALPHA: float = 1.0

var _is_touch_device: bool = false

@onready var move_left_button: TouchScreenButton = $Root/BottomLeft/MoveLeftButton
@onready var move_right_button: TouchScreenButton = $Root/BottomLeft/MoveRightButton
@onready var look_up_button: TouchScreenButton = $Root/BottomLeft/LookUpButton
@onready var look_down_button: TouchScreenButton = $Root/BottomLeft/LookDownButton
@onready var cast_button: TouchScreenButton = $Root/BottomRight/CastButton
@onready var heal_button: TouchScreenButton = $Root/BottomRight/HealButton
@onready var attack_button: TouchScreenButton = $Root/BottomRight/AttackButton
@onready var dash_button: TouchScreenButton = $Root/BottomRight/DashButton
@onready var jump_button: TouchScreenButton = $Root/BottomRight/JumpButton
@onready var map_button: TouchScreenButton = $Root/TopRight/MapButton
@onready var pause_button: TouchScreenButton = $Root/TopRight/PauseButton


func _ready() -> void:
	_is_touch_device = DisplayServer.is_touchscreen_available()
	_bind_feedback(move_left_button)
	_bind_feedback(move_right_button)
	_bind_feedback(look_up_button)
	_bind_feedback(look_down_button)
	_bind_feedback(cast_button)
	_bind_feedback(heal_button)
	_bind_feedback(attack_button)
	_bind_feedback(dash_button)
	_bind_feedback(jump_button)
	_bind_feedback(map_button)
	_bind_feedback(pause_button)
	SaveManager.ability_unlocked.connect(_on_ability_unlocked)
	_update_cast_visibility()
	_update_visibility()


func _process(_delta: float) -> void:
	_update_visibility()
	_update_cast_visibility()


func _update_cast_visibility() -> void:
	if cast_button != null:
		cast_button.visible = SaveManager.get_flag("ability_ember_blast")


func _on_ability_unlocked(_flag: String) -> void:
	_update_cast_visibility()


func _update_visibility() -> void:
	var should_show: bool = _is_touch_device or GameConfig.force_touch_controls
	if visible != should_show:
		visible = should_show


func _bind_feedback(button: TouchScreenButton) -> void:
	if button == null:
		return
	button.modulate.a = IDLE_ALPHA
	button.pressed.connect(_on_button_pressed.bind(button))
	button.released.connect(_on_button_released.bind(button))


func _on_button_pressed(button: TouchScreenButton) -> void:
	button.modulate.a = PRESSED_ALPHA


func _on_button_released(button: TouchScreenButton) -> void:
	button.modulate.a = IDLE_ALPHA
