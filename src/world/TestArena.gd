extends Node2D

## TestArena coordinator managing checkpoints, respawn fade loop, and enemy resetting.

const ASH_WALKER_SCENE: PackedScene = preload("res://src/enemies/ash_walker/AshWalker.tscn")
const CINDER_WISP_SCENE: PackedScene = preload("res://src/enemies/cinder_wisp/CinderWisp.tscn")

var _active_checkpoint_pos: Vector2 = Vector2(220.0, 600.0)
var _active_checkpoint: Checkpoint
var _is_respawning: bool = false

@onready var player: Player = $Player
@onready var enemies_container: Node2D = $Enemies
@onready var enemy_spawns: Node2D = $EnemySpawns
@onready var checkpoints_container: Node2D = $Checkpoints
@onready var fade_rect: ColorRect = $FadeOverlay/FadeRect


func _ready() -> void:
	if player != null:
		_active_checkpoint_pos = player.global_position
		player.player_died.connect(_on_player_died)

	if checkpoints_container != null:
		for child: Node in checkpoints_container.get_children():
			var cp: Checkpoint = child as Checkpoint
			if cp != null:
				cp.activated.connect(_on_checkpoint_activated)

	if fade_rect != null:
		fade_rect.modulate.a = 0.0

	reset_enemies()


func reset_enemies() -> void:
	if enemies_container == null or enemy_spawns == null:
		return

	for child: Node in enemies_container.get_children():
		child.queue_free()

	for marker: Node in enemy_spawns.get_children():
		var spawn_node: Marker2D = marker as Marker2D
		if spawn_node == null:
			continue

		var enemy_instance: Node2D = null
		if spawn_node.name.begins_with("AshWalker"):
			enemy_instance = ASH_WALKER_SCENE.instantiate() as Node2D
		elif spawn_node.name.begins_with("CinderWisp"):
			enemy_instance = CINDER_WISP_SCENE.instantiate() as Node2D

		if enemy_instance != null:
			enemy_instance.global_position = spawn_node.global_position
			enemies_container.add_child(enemy_instance)


func _on_checkpoint_activated(checkpoint: Checkpoint) -> void:
	if _active_checkpoint != null and _active_checkpoint != checkpoint:
		_active_checkpoint.deactivate()
	_active_checkpoint = checkpoint
	_active_checkpoint_pos = checkpoint.global_position + Vector2(36.0, 0.0)


func _on_player_died() -> void:
	if _is_respawning:
		return
	_is_respawning = true
	_run_respawn_sequence()


func _run_respawn_sequence() -> void:
	var half_delay: float = GameConfig.respawn_delay * 0.5

	if fade_rect != null:
		var fade_out: Tween = create_tween()
		fade_out.set_ignore_time_scale(true)
		fade_out.tween_property(fade_rect, "modulate:a", 1.0, half_delay)
		await fade_out.finished
	else:
		await get_tree().create_timer(half_delay, true, false, true).timeout

	if player != null:
		player.respawn_at(_active_checkpoint_pos)
	reset_enemies()

	if fade_rect != null:
		var fade_in: Tween = create_tween()
		fade_in.set_ignore_time_scale(true)
		fade_in.tween_property(fade_rect, "modulate:a", 0.0, half_delay)
		await fade_in.finished
	else:
		await get_tree().create_timer(half_delay, true, false, true).timeout

	_is_respawning = false
