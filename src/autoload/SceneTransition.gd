extends CanvasLayer

## Smooth full-screen fade transition autoload for changing scenes cleanly.

const FADE_DURATION: float = 0.25

var _is_transitioning: bool = false

@onready var fade_rect: ColorRect = $FadeRect


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	if fade_rect != null:
		fade_rect.modulate.a = 0.0
		fade_rect.visible = false


func is_transitioning() -> bool:
	return _is_transitioning


func change_scene(target_path: String) -> void:
	if _is_transitioning or target_path.is_empty():
		return

	_is_transitioning = true
	get_tree().paused = false
	Engine.time_scale = 1.0

	if fade_rect != null:
		fade_rect.visible = true
		var fade_out: Tween = create_tween()
		fade_out.set_ignore_time_scale(true)
		fade_out.tween_property(fade_rect, "modulate:a", 1.0, FADE_DURATION)
		await fade_out.finished

	var err: Error = get_tree().change_scene_to_file(target_path)
	if err != OK:
		push_warning("SceneTransition: failed to load '%s' (err=%d)" % [target_path, err])

	await get_tree().process_frame

	if fade_rect != null:
		var fade_in: Tween = create_tween()
		fade_in.set_ignore_time_scale(true)
		fade_in.tween_property(fade_rect, "modulate:a", 0.0, FADE_DURATION)
		await fade_in.finished
		fade_rect.visible = false

	_is_transitioning = false
