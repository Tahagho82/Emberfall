extends Node

## Global game-feel utilities: hitstop freeze frames and camera shake signals.

signal camera_shake_requested(intensity: float, duration: float)

var _hitstop_id: int = 0


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func apply_hitstop(duration: float) -> void:
	if duration <= 0.0:
		return

	_hitstop_id += 1
	var request_id: int = _hitstop_id
	Engine.time_scale = 0.05

	var timer: SceneTreeTimer = get_tree().create_timer(duration, true, false, true)
	timer.timeout.connect(_on_hitstop_timeout.bind(request_id))


func request_camera_shake(intensity: float, duration: float) -> void:
	camera_shake_requested.emit(intensity, duration)


func _on_hitstop_timeout(request_id: int) -> void:
	if request_id != _hitstop_id:
		return
	Engine.time_scale = 1.0
