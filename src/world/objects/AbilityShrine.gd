class_name AbilityShrine
extends Area2D

## Obsidian & ember monolith granting a persistent unlockable ability on entry or look_up.

@export var ability_flag: String = ""
@export var ability_title: String = "ABILITY ACQUIRED"
@export var ability_hint: String = ""

var _claimed: bool = false
var _bob_time: float = 0.0
var _base_y: float = -72.0

@onready var orb: Node2D = $Orb
@onready var aura_particles: CPUParticles2D = $AuraParticles


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false

	if orb != null:
		_base_y = orb.position.y

	if not ability_flag.is_empty() and SaveManager.get_flag(ability_flag):
		_claimed = true
		_apply_claimed_visuals()
	else:
		body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _claimed or orb == null:
		return
	_bob_time += delta
	orb.position.y = _base_y + sin(_bob_time * 3.0) * 6.0


func unlock(player: Player) -> void:
	if _claimed or ability_flag.is_empty():
		return
	_claimed = true
	_apply_claimed_visuals()

	SaveManager.set_flag(ability_flag, true)
	SaveManager.save_game()

	if player != null:
		player.spawn_heal_burst()

	AudioManager.play_ability_unlock()
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 1.1, 0.28)
	_spawn_burst_and_banner()


func _apply_claimed_visuals() -> void:
	if orb != null:
		orb.modulate = Color(0.32, 0.3, 0.36, 0.45)
	if aura_particles != null:
		aura_particles.emitting = false


func _on_body_entered(body: Node2D) -> void:
	if _claimed or not (body is Player):
		return
	unlock(body as Player)


func _spawn_burst_and_banner() -> void:
	var spawn_parent: Node = get_parent()
	if spawn_parent != null:
		var burst: CPUParticles2D = CPUParticles2D.new()
		burst.global_position = global_position + Vector2(0.0, -72.0)
		burst.one_shot = true
		burst.explosiveness = 1.0
		burst.amount = 32
		burst.lifetime = 0.75
		burst.spread = 180.0
		burst.initial_velocity_min = 80.0
		burst.initial_velocity_max = 220.0
		burst.gravity = Vector2(0.0, -30.0)
		burst.scale_amount_min = 3.0
		burst.scale_amount_max = 6.0
		burst.color = Color(1.0, 0.68, 0.26, 1.0)
		spawn_parent.add_child(burst)
		burst.emitting = true
		burst.finished.connect(burst.queue_free)

	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 28
	var panel: ColorRect = ColorRect.new()
	panel.color = Color(0.06, 0.052, 0.072, 0.9)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -280.0
	panel.offset_top = -120.0
	panel.offset_right = 280.0
	panel.offset_bottom = -20.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var top_bar: ColorRect = ColorRect.new()
	top_bar.color = Color(1.0, 0.48, 0.14, 0.98)
	top_bar.offset_right = 560.0
	top_bar.offset_bottom = 3.0
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(top_bar)

	var title_lbl: Label = Label.new()
	title_lbl.text = ability_title
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.offset_top = 18.0
	title_lbl.offset_right = 560.0
	title_lbl.offset_bottom = 52.0
	title_lbl.add_theme_font_size_override("font_size", 24)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.34, 1.0))
	panel.add_child(title_lbl)

	var hint_lbl: Label = Label.new()
	hint_lbl.text = ability_hint
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.offset_top = 56.0
	hint_lbl.offset_right = 560.0
	hint_lbl.offset_bottom = 86.0
	hint_lbl.add_theme_font_size_override("font_size", 16)
	hint_lbl.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82, 0.92))
	panel.add_child(hint_lbl)

	panel.modulate.a = 0.0
	layer.add_child(panel)

	var host: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	host.add_child(layer)

	var tween: Tween = layer.create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.25)
	tween.tween_interval(2.4)
	tween.tween_property(panel, "modulate:a", 0.0, 0.45)
	tween.tween_callback(layer.queue_free)
