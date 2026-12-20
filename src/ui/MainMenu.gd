extends Control

## Citadel of Ash Main Menu supporting mouse, keyboard/gamepad focus, and direct screen touch.

const TEST_ARENA_PATH: String = "res://src/world/TestArena.tscn"
const BOSS_ARENA_PATH: String = "res://src/world/BossArena.tscn"

var _is_touch_device: bool = false

@onready var play_button: Button = $MenuBox/PlayButton
@onready var boss_rush_button: Button = $MenuBox/BossRushButton
@onready var sound_button: Button = $MenuBox/SoundButton
@onready var quit_button: Button = $MenuBox/QuitButton
@onready var controls_legend: Label = $ControlsLegend


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	_is_touch_device = DisplayServer.is_touchscreen_available()

	if play_button != null:
		play_button.pressed.connect(_on_play_pressed)
		play_button.grab_focus()
	if boss_rush_button != null:
		boss_rush_button.pressed.connect(_on_boss_rush_pressed)
	if sound_button != null:
		sound_button.pressed.connect(_on_sound_pressed)
	if quit_button != null:
		quit_button.pressed.connect(_on_quit_pressed)

	AudioManager.mute_changed.connect(_on_mute_changed)
	_update_sound_label()
	_update_legend_visibility()


func _process(_delta: float) -> void:
	_update_legend_visibility()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		var touch_pos: Vector2 = (event as InputEventScreenTouch).position
		if play_button != null and play_button.get_global_rect().has_point(touch_pos):
			_on_play_pressed()
		elif boss_rush_button != null and boss_rush_button.get_global_rect().has_point(touch_pos):
			_on_boss_rush_pressed()
		elif sound_button != null and sound_button.get_global_rect().has_point(touch_pos):
			_on_sound_pressed()
		elif quit_button != null and quit_button.get_global_rect().has_point(touch_pos):
			_on_quit_pressed()


func _update_sound_label() -> void:
	if sound_button != null:
		sound_button.text = "SOUND: OFF" if AudioManager.is_muted else "SOUND: ON"


func _update_legend_visibility() -> void:
	if controls_legend != null:
		controls_legend.visible = not (_is_touch_device or GameConfig.force_touch_controls)


func _on_mute_changed(_muted: bool) -> void:
	_update_sound_label()


func _on_play_pressed() -> void:
	AudioManager.play_ui_click()
	SceneTransition.change_scene(TEST_ARENA_PATH)


func _on_boss_rush_pressed() -> void:
	AudioManager.play_ui_click()
	SceneTransition.change_scene(BOSS_ARENA_PATH)


func _on_sound_pressed() -> void:
	var muted: bool = AudioManager.toggle_mute()
	if not muted:
		AudioManager.play_ui_click()


func _on_quit_pressed() -> void:
	AudioManager.play_ui_click()
	get_tree().quit()
