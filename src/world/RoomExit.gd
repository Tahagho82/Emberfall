class_name RoomExit
extends Area2D

## Doorway trigger that carries Player HP/Ember into the next room at target_spawn_id.

@export_file("*.tscn") var target_scene: String = ""
@export var target_spawn_id: String = ""

var _transitioning: bool = false
var _grace_timer: float = 0.25


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _grace_timer > 0.0:
		_grace_timer = maxf(0.0, _grace_timer - delta)


func _on_body_entered(body: Node2D) -> void:
	if _transitioning or _grace_timer > 0.0 or target_scene.is_empty():
		return
	var player: Player = body as Player
	if player == null or player.is_dead:
		return

	_transitioning = true
	var hp: int = player.health_component.current_hp if player.health_component != null else GameConfig.player_max_hp
	SaveManager.prepare_room_transition(target_spawn_id, hp, player.current_ember)
	SceneTransition.change_scene(target_scene)
