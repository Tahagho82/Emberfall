extends RoomBase

## Boss Arena controller for The Cinder Warden: gate lock, camera framing, hazards cleanup, save flag & rematch.

const COURTYARD_PATH: String = "res://src/world/rooms/CitadelCourtyard.tscn"
const BOSS_SPAWN_POS: Vector2 = Vector2(1440.0, 600.0)
const REMATCH_PLAYER_POS: Vector2 = Vector2(680.0, 600.0)

var _fight_active: bool = false
var _boss_defeated: bool = false
var _checkpoint_pos: Vector2 = Vector2(240.0, 600.0)

@onready var player: Player = $Player
@onready var boss: CinderWarden = $CinderWarden
@onready var checkpoint: Checkpoint = $Checkpoints/AshBrazier
@onready var ember_gate: StaticBody2D = $Geometry/EmberGate
@onready var gate_visual: Node2D = $Geometry/EmberGate/Visuals
@onready var arena_trigger: Area2D = $ArenaTrigger
@onready var hazards_container: Node2D = $Hazards
@onready var boss_hud: CanvasLayer = $BossHUD
@onready var fade_rect: ColorRect = $FadeOverlay/FadeRect
@onready var victory_ui: CanvasLayer = $VictoryUI
@onready var rematch_button: Button = $VictoryUI/Root/Panel/RematchButton
@onready var back_button: Button = $VictoryUI/Root/Panel/BackButton


func _ready() -> void:
	super._ready()

	if player != null:
		_checkpoint_pos = player.global_position

	if boss != null:
		boss.hazards_container = hazards_container
		boss.boss_defeated.connect(_on_boss_defeated)
		boss.phase2_started.connect(_on_boss_phase2_started)
		if boss.health_component != null:
			boss.health_component.health_changed.connect(_on_boss_health_changed)

	if arena_trigger != null:
		arena_trigger.body_entered.connect(_on_arena_trigger_entered)

	if rematch_button != null:
		rematch_button.pressed.connect(_on_rematch_pressed)
	if back_button != null:
		back_button.pressed.connect(_on_back_pressed)

	if fade_rect != null:
		fade_rect.modulate.a = 0.0
	if victory_ui != null:
		victory_ui.visible = false

	_set_gate_closed(false)


func _input(event: InputEvent) -> void:
	# Support direct screen touch on Victory UI buttons while emulate_mouse_from_touch = false.
	if victory_ui == null or not victory_ui.visible:
		return
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		var touch_pos: Vector2 = (event as InputEventScreenTouch).position
		if rematch_button != null and rematch_button.get_global_rect().has_point(touch_pos):
			_on_rematch_pressed()
		elif back_button != null and back_button.get_global_rect().has_point(touch_pos):
			_on_back_pressed()


func clear_hazards() -> void:
	if hazards_container == null:
		return
	for child: Node in hazards_container.get_children():
		child.queue_free()


func _set_gate_closed(closed: bool) -> void:
	if ember_gate != null:
		ember_gate.set_deferred("collision_layer", 1 if closed else 0)
	if gate_visual != null:
		gate_visual.visible = closed


func _set_arena_camera_limits(locked: bool) -> void:
	if player == null or player.camera == null:
		return
	if locked:
		player.camera.limit_left = 480
		player.camera.limit_right = 1760
		player.camera.limit_top = 40
		player.camera.limit_bottom = 760
	else:
		player.camera.limit_left = -10000000
		player.camera.limit_right = 10000000
		player.camera.limit_top = -10000000
		player.camera.limit_bottom = 10000000


func _start_boss_fight() -> void:
	_fight_active = true
	_boss_defeated = false
	_set_gate_closed(true)
	_set_arena_camera_limits(true)
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 1.1, 0.2)

	if boss != null and boss.health_component != null and boss_hud != null:
		boss_hud.call("show_boss_bar", "THE CINDER WARDEN", boss.health_component.current_hp, boss.health_component.max_hp)
	if boss != null:
		boss.activate()


func _on_checkpoint_activated(cp: Checkpoint) -> void:
	super._on_checkpoint_activated(cp)
	_checkpoint_pos = cp.global_position


func _on_arena_trigger_entered(body: Node2D) -> void:
	if _fight_active or _boss_defeated:
		return
	if body is Player:
		_start_boss_fight()


func _on_boss_health_changed(current_hp: int, max_hp: int) -> void:
	if boss_hud != null and _fight_active:
		boss_hud.call("set_health", current_hp, max_hp)


func _on_boss_phase2_started() -> void:
	if boss_hud != null:
		boss_hud.call("set_phase2", true)


func _on_boss_defeated() -> void:
	_fight_active = false
	_boss_defeated = true
	SaveManager.set_flag("cinder_warden_defeated", true)
	SaveManager.save_game()
	clear_hazards()
	_set_gate_closed(false)
	_set_arena_camera_limits(false)
	if boss_hud != null:
		boss_hud.call("hide_boss_bar")
	if victory_ui != null:
		victory_ui.visible = true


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

	_fight_active = false
	clear_hazards()
	_set_gate_closed(false)
	_set_arena_camera_limits(false)
	if boss_hud != null:
		boss_hud.call("hide_boss_bar")
	if boss != null and not _boss_defeated:
		boss.reset_boss(BOSS_SPAWN_POS)
	if player != null:
		player.respawn_at(_checkpoint_pos)

	if fade_rect != null:
		var fade_in: Tween = create_tween()
		fade_in.set_ignore_time_scale(true)
		fade_in.tween_property(fade_rect, "modulate:a", 0.0, half_delay)
		await fade_in.finished
	else:
		await get_tree().create_timer(half_delay, true, false, true).timeout

	_is_respawning = false


func _on_rematch_pressed() -> void:
	AudioManager.play_ui_click()
	if victory_ui != null:
		victory_ui.visible = false
	clear_hazards()
	if player != null:
		player.respawn_at(REMATCH_PLAYER_POS)
	if boss != null:
		boss.reset_boss(BOSS_SPAWN_POS)
	_boss_defeated = false
	_start_boss_fight()


func _on_back_pressed() -> void:
	AudioManager.play_ui_click()
	if player != null:
		var hp: int = player.health_component.current_hp if player.health_component != null else GameConfig.player_max_hp
		SaveManager.prepare_room_transition("from_boss", hp, player.current_ember)
	SceneTransition.change_scene(COURTYARD_PATH)
