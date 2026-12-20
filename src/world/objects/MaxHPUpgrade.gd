class_name MaxHPUpgrade
extends Area2D

## Permanent Max HP vessel upgrade relic (+1 Max HP, full heal, auto-save).

@export var flag_name: String = "max_hp_upgrade_1_collected"
@export var notification_text: String = "EMBER VESSEL FOUND — MAX HP INCREASED"

var _collected: bool = false
var _bob_time: float = 0.0
var _base_y: float = -30.0

@onready var visuals: Node2D = $Visuals


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false

	if not flag_name.is_empty() and SaveManager.get_flag(flag_name):
		queue_free()
		return

	_base_y = visuals.position.y if visuals != null else -30.0
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _collected or visuals == null:
		return
	_bob_time += delta
	visuals.position.y = _base_y + sin(_bob_time * 3.0) * 6.0


func _on_body_entered(body: Node2D) -> void:
	if _collected or not (body is Player):
		return
	_collected = true

	var player: Player = body as Player
	if not flag_name.is_empty():
		SaveManager.set_flag(flag_name, true)
	SaveManager.player_max_hp += 1

	if player.health_component != null:
		player.health_component.max_hp = SaveManager.player_max_hp
		player.health_component.reset_health()
	player.spawn_heal_burst()
	SaveManager.save_game()

	AudioManager.play_ability_unlock()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity, 0.24)
	_spawn_banner()

	if visuals != null:
		visuals.visible = false
	set_deferred("monitoring", false)
	queue_free()


func _spawn_banner() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 28
	var label: Label = Label.new()
	label.text = notification_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 96.0
	label.offset_bottom = 136.0
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38, 1.0))
	label.modulate.a = 0.0
	layer.add_child(label)

	var host: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	host.add_child(layer)

	var tween: Tween = layer.create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.25)
	tween.tween_interval(2.2)
	tween.tween_property(label, "modulate:a", 0.0, 0.45)
	tween.tween_callback(layer.queue_free)
