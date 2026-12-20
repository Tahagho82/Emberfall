class_name EmberSealPickup
extends Area2D

## Floating key relic that unlocks the Citadel Gate, notifies the player, and auto-saves.

@export var flag_name: String = "ember_seal_collected"
@export var notification_text: String = "EMBER SEAL ACQUIRED — CITADEL GATE UNLOCKED"

var _collected: bool = false
var _bob_time: float = 0.0
var _base_y: float = 0.0

@onready var visuals: Node2D = $Visuals


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false

	if not flag_name.is_empty() and SaveManager.get_flag(flag_name):
		queue_free()
		return

	_base_y = visuals.position.y if visuals != null else -32.0
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _collected or visuals == null:
		return
	_bob_time += delta
	visuals.position.y = _base_y + sin(_bob_time * 3.0) * 8.0


func _on_body_entered(body: Node2D) -> void:
	if _collected or not (body is Player):
		return
	_collected = true

	if not flag_name.is_empty():
		SaveManager.set_flag(flag_name, true)
	SaveManager.save_game()

	AudioManager.play_heal()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 0.9, 0.22)
	_spawn_burst_and_banner()

	if visuals != null:
		visuals.visible = false
	set_deferred("monitoring", false)
	queue_free()


func _spawn_burst_and_banner() -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent == null:
		return

	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.global_position = global_position + Vector2(0.0, -32.0)
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 28
	particles.lifetime = 0.7
	particles.spread = 180.0
	particles.initial_velocity_min = 70.0
	particles.initial_velocity_max = 200.0
	particles.gravity = Vector2(0.0, -40.0)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.color = Color(1.0, 0.76, 0.34, 1.0)
	spawn_parent.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)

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
	tween.tween_interval(2.0)
	tween.tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(layer.queue_free)
