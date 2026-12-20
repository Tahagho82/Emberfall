class_name ScenePortal
extends Area2D

## Glowing doorway portal that transitions to target_scene_path when the Player enters.

@export_file("*.tscn") var target_scene_path: String = ""

var _transitioning: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _transitioning or target_scene_path.is_empty():
		return
	if body is Player:
		_transitioning = true
		get_tree().call_deferred("change_scene_to_file", target_scene_path)
