extends CanvasLayer

## Minimalist fog-of-war map overlay displaying all 4 rooms, connections, checkpoints, and current room.

var _is_open: bool = false

@onready var spire_block: ColorRect = $Root/Panel/SpireBlock
@onready var crypts_block: ColorRect = $Root/Panel/CryptsBlock
@onready var courtyard_block: ColorRect = $Root/Panel/CourtyardBlock
@onready var boss_block: ColorRect = $Root/Panel/BossBlock
@onready var link_spire: ColorRect = $Root/Panel/LinkSpire
@onready var link_crypts_lower: ColorRect = $Root/Panel/LinkCryptsLower
@onready var link_crypts_upper: ColorRect = $Root/Panel/LinkCryptsUpper
@onready var link_boss: ColorRect = $Root/Panel/LinkBoss


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("map"):
		if SceneTransition.is_transitioning():
			return
		toggle_map()
		get_viewport().set_input_as_handled()


func toggle_map() -> void:
	set_open(not _is_open)


func set_open(open_state: bool) -> void:
	_is_open = open_state
	visible = _is_open
	if _is_open:
		_refresh_map()


func _refresh_map() -> void:
	var current_room_id: String = ""
	var current_scene: Node = get_tree().current_scene
	if current_scene != null and current_scene is RoomBase:
		current_room_id = (current_scene as RoomBase).room_id

	var visited_spire: bool = SaveManager.visited_rooms.has("spire")
	var visited_crypts: bool = SaveManager.visited_rooms.has("crypts")
	var visited_courtyard: bool = SaveManager.visited_rooms.has("courtyard")
	var visited_boss: bool = SaveManager.visited_rooms.has("boss_arena")

	_style_room(spire_block, visited_spire, current_room_id == "spire")
	_style_room(crypts_block, visited_crypts, current_room_id == "crypts")
	_style_room(courtyard_block, visited_courtyard, current_room_id == "courtyard")
	_style_room(boss_block, visited_boss, current_room_id == "boss_arena")

	if link_spire != null:
		link_spire.visible = visited_spire and visited_courtyard
	if link_crypts_lower != null:
		link_crypts_lower.visible = visited_crypts and visited_courtyard
	if link_crypts_upper != null:
		link_crypts_upper.visible = visited_crypts and visited_courtyard and SaveManager.get_flag("courtyard_shortcut_open")
	if link_boss != null:
		link_boss.visible = visited_courtyard and visited_boss


func _style_room(block: ColorRect, is_visited: bool, is_current: bool) -> void:
	if block == null:
		return
	block.visible = is_visited
	if not is_visited:
		return
	if is_current:
		block.color = Color(1.0, 0.48, 0.14, 0.96)
	else:
		block.color = Color(0.28, 0.26, 0.32, 0.9)
