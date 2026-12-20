extends Node

## Persistent Metroidvania world state & JSON Save/Load manager (Windows & Android compatible).

signal flag_changed(key: String, value: bool)
signal ability_unlocked(ability_flag: String)

const SAVE_PATH: String = "user://emberfall_save.json"
const DEFAULT_CHECKPOINT_SCENE: String = "res://src/world/rooms/CitadelCourtyard.tscn"
const DEFAULT_CHECKPOINT_SPAWN_ID: String = "start_brazier"

var last_checkpoint_scene: String = DEFAULT_CHECKPOINT_SCENE
var last_checkpoint_spawn_id: String = DEFAULT_CHECKPOINT_SPAWN_ID
var visited_rooms: Array[String] = []
var world_flags: Dictionary = {}
var player_max_hp: int = 5

# Transient transition state (not written to JSON).
var pending_spawn_id: String = ""
var carry_player_stats: bool = false
var carried_hp: int = 5
var carried_ember: float = 0.0


func _ready() -> void:
	_init_defaults()
	if has_save_file():
		load_game()


func _init_defaults() -> void:
	last_checkpoint_scene = DEFAULT_CHECKPOINT_SCENE
	last_checkpoint_spawn_id = DEFAULT_CHECKPOINT_SPAWN_ID
	visited_rooms.clear()
	world_flags = {
		"courtyard_shortcut_open": false,
		"ember_seal_collected": false,
		"cinder_warden_defeated": false,
		"ability_double_jump": false,
		"ability_ember_blast": false,
		"spire_cracked_wall_broken": false,
		"crypts_secret_wall_broken": false,
		"max_hp_upgrade_1_collected": false,
	}
	player_max_hp = GameConfig.player_max_hp
	pending_spawn_id = ""
	carry_player_stats = false
	carried_hp = player_max_hp
	carried_ember = 0.0


func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> bool:
	var data: Dictionary = {
		"last_checkpoint_scene": last_checkpoint_scene,
		"last_checkpoint_spawn_id": last_checkpoint_spawn_id,
		"visited_rooms": visited_rooms,
		"world_flags": world_flags,
		"player_max_hp": player_max_hp,
	}
	var json_text: String = JSON.stringify(data, "\t")
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveManager: Could not open save file for writing: %s" % SAVE_PATH)
		return false
	file.store_string(json_text)
	file.close()
	return true


func load_game() -> bool:
	if not has_save_file():
		return false

	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var raw_text: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		push_warning("SaveManager: Save file JSON is invalid; ignoring.")
		return false

	var data: Dictionary = parsed as Dictionary
	_init_defaults()

	if data.has("last_checkpoint_scene") and data["last_checkpoint_scene"] is String:
		var saved_scene: String = str(data["last_checkpoint_scene"])
		if not saved_scene.is_empty():
			last_checkpoint_scene = saved_scene

	if data.has("last_checkpoint_spawn_id") and data["last_checkpoint_spawn_id"] is String:
		last_checkpoint_spawn_id = str(data["last_checkpoint_spawn_id"])

	if data.has("visited_rooms") and data["visited_rooms"] is Array:
		for entry: Variant in data["visited_rooms"] as Array:
			var room_id: String = str(entry)
			if not room_id.is_empty() and not visited_rooms.has(room_id):
				visited_rooms.append(room_id)

	if data.has("world_flags") and data["world_flags"] is Dictionary:
		var saved_flags: Dictionary = data["world_flags"] as Dictionary
		for key: Variant in saved_flags.keys():
			world_flags[str(key)] = bool(saved_flags[key])

	if data.has("player_max_hp"):
		player_max_hp = maxi(1, int(data["player_max_hp"]))

	return true


func reset_save() -> void:
	_init_defaults()
	if has_save_file():
		var abs_path: String = ProjectSettings.globalize_path(SAVE_PATH)
		DirAccess.remove_absolute(abs_path)


func set_flag(key: String, value: bool) -> void:
	var prev: bool = get_flag(key)
	world_flags[key] = value
	if prev != value:
		flag_changed.emit(key, value)
		if value and key.begins_with("ability_"):
			ability_unlocked.emit(key)


func get_flag(key: String) -> bool:
	return bool(world_flags.get(key, false))


func mark_room_visited(room_id: String) -> void:
	if room_id.is_empty():
		return
	if not visited_rooms.has(room_id):
		visited_rooms.append(room_id)


func set_checkpoint(scene_path: String, spawn_id: String) -> void:
	if not scene_path.is_empty():
		last_checkpoint_scene = scene_path
	if not spawn_id.is_empty():
		last_checkpoint_spawn_id = spawn_id
	save_game()


func prepare_room_transition(target_spawn_id: String, current_hp: int, current_ember: float) -> void:
	pending_spawn_id = target_spawn_id
	carry_player_stats = true
	carried_hp = current_hp
	carried_ember = current_ember


func prepare_checkpoint_respawn() -> void:
	pending_spawn_id = last_checkpoint_spawn_id
	carry_player_stats = false
