class_name RoomBase
extends Node2D

## Base controller for interconnected Metroidvania rooms handling spawns, stat carry-over, checkpoints, and death respawn.

@export var room_id: String = ""
@export var room_display_name: String = ""

var _is_respawning: bool = false

@onready var room_player: Player = get_node_or_null("Player") as Player


func _ready() -> void:
	if not room_id.is_empty():
		SaveManager.mark_room_visited(room_id)

	_connect_checkpoints()
	_apply_player_spawn_and_stats()

	if room_player != null and not room_player.player_died.is_connected(_on_player_died):
		room_player.player_died.connect(_on_player_died)


func _apply_player_spawn_and_stats() -> void:
	if room_player == null:
		return

	var desired_spawn: String = SaveManager.pending_spawn_id
	if not desired_spawn.is_empty():
		var marker: SpawnPoint = _find_spawn_point(desired_spawn)
		if marker != null:
			room_player.global_position = marker.global_position
			room_player.set_facing(marker.facing_dir)

	if SaveManager.carry_player_stats:
		if room_player.health_component != null:
			var max_hp: int = room_player.health_component.max_hp
			room_player.health_component.current_hp = clampi(SaveManager.carried_hp, 1, max_hp)
			room_player.health_component.health_changed.emit(room_player.health_component.current_hp, max_hp)
		room_player.current_ember = clampf(SaveManager.carried_ember, 0.0, GameConfig.max_ember)
		room_player.ember_changed.emit(room_player.current_ember, GameConfig.max_ember)

	SaveManager.pending_spawn_id = ""
	SaveManager.carry_player_stats = false


func _find_spawn_point(spawn_id: String) -> SpawnPoint:
	var container: Node = get_node_or_null("SpawnPoints")
	if container != null:
		for child: Node in container.get_children():
			var sp: SpawnPoint = child as SpawnPoint
			if sp != null and sp.spawn_id == spawn_id:
				return sp
	for child: Node in get_children():
		var sp: SpawnPoint = child as SpawnPoint
		if sp != null and sp.spawn_id == spawn_id:
			return sp
	return null


func _connect_checkpoints() -> void:
	var cps: Array[Checkpoint] = []
	var container: Node = get_node_or_null("Checkpoints")
	if container != null:
		for child: Node in container.get_children():
			var cp: Checkpoint = child as Checkpoint
			if cp != null:
				cps.append(cp)
	for child: Node in get_children():
		var cp: Checkpoint = child as Checkpoint
		if cp != null and not cps.has(cp):
			cps.append(cp)

	for cp: Checkpoint in cps:
		if not cp.activated.is_connected(_on_checkpoint_activated):
			cp.activated.connect(_on_checkpoint_activated)
		if (
			SaveManager.last_checkpoint_scene == scene_file_path
			and SaveManager.last_checkpoint_spawn_id == cp.checkpoint_id
		):
			cp.set_lit_silent(true)


func _on_checkpoint_activated(cp: Checkpoint) -> void:
	if cp == null:
		return
	var target_scene: String = scene_file_path if not scene_file_path.is_empty() else SaveManager.DEFAULT_CHECKPOINT_SCENE
	SaveManager.set_checkpoint(target_scene, cp.checkpoint_id)


func _on_player_died() -> void:
	if _is_respawning:
		return
	_is_respawning = true
	await get_tree().create_timer(GameConfig.respawn_delay * 0.6, true, false, true).timeout
	SaveManager.prepare_checkpoint_respawn()
	SceneTransition.change_scene(SaveManager.last_checkpoint_scene)
