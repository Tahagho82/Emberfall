extends CanvasLayer

## Pause Menu operating while get_tree().paused = true (mouse, keyboard/gamepad, and screen touch).

const MAIN_MENU_PATH: String = "res://src/ui/MainMenu.tscn"

var _is_paused: bool = false

@onready var resume_button: Button = $Root/Panel/Buttons/ResumeButton
@onready var restart_button: Button = $Root/Panel/Buttons/RestartButton
@onready var sound_button: Button = $Root/Panel/Buttons/SoundButton
@onready var main_menu_button: Button = $Root/Panel/Buttons/MainMenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	if resume_button != null:
		resume_button.pressed.connect(_on_resume_pressed)
	if restart_button != null:
		restart_button.pressed.connect(_on_restart_pressed)
	if sound_button != null:
		sound_button.pressed.connect(_on_sound_pressed)
	if main_menu_button != null:
		main_menu_button.pressed.connect(_on_main_menu_pressed)

	AudioManager.mute_changed.connect(_on_mute_changed)
	_update_sound_label()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if SceneTransition.is_transitioning():
			return
		toggle_pause()
		get_viewport().set_input_as_handled()
		return

	if not _is_paused:
		return

	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		var touch_pos: Vector2 = (event as InputEventScreenTouch).position
		if resume_button != null and resume_button.get_global_rect().has_point(touch_pos):
			_on_resume_pressed()
		elif restart_button != null and restart_button.get_global_rect().has_point(touch_pos):
			_on_restart_pressed()
		elif sound_button != null and sound_button.get_global_rect().has_point(touch_pos):
			_on_sound_pressed()
		elif main_menu_button != null and main_menu_button.get_global_rect().has_point(touch_pos):
			_on_main_menu_pressed()


func toggle_pause() -> void:
	set_paused(not _is_paused)


func set_paused(paused_state: bool) -> void:
	_is_paused = paused_state
	visible = _is_paused
	get_tree().paused = _is_paused
	if _is_paused and resume_button != null:
		resume_button.grab_focus()


func _update_sound_label() -> void:
	if sound_button != null:
		sound_button.text = "SOUND: OFF" if AudioManager.is_muted else "SOUND: ON"


func _on_mute_changed(_muted: bool) -> void:
	_update_sound_label()


func _on_resume_pressed() -> void:
	AudioManager.play_ui_click()
	set_paused(false)


func _on_restart_pressed() -> void:
	AudioManager.play_ui_click()
	var current_path: String = ""
	if get_tree().current_scene != null:
		current_path = get_tree().current_scene.scene_file_path
	set_paused(false)
	if not current_path.is_empty():
		SceneTransition.change_scene(current_path)


func _on_sound_pressed() -> void:
	var muted: bool = AudioManager.toggle_mute()
	if not muted:
		AudioManager.play_ui_click()


func _on_main_menu_pressed() -> void:
	AudioManager.play_ui_click()
	set_paused(false)
	SceneTransition.change_scene(MAIN_MENU_PATH)
