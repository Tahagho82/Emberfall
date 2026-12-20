class_name Checkpoint
extends Node2D

## Ash Brazier checkpoint that ignites with glowing ember flame & particles when the Player passes it.

signal activated(checkpoint: Checkpoint)

@export var checkpoint_id: String = "brazier"

var is_active: bool = false
var _player_inside: Player = null

@onready var trigger_area: Area2D = $TriggerArea
@onready var flame: Node2D = $Flame
@onready var embers: CPUParticles2D = $EmberParticles


func _ready() -> void:
	if trigger_area != null:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
	_update_visuals()


func _physics_process(_delta: float) -> void:
	if _player_inside != null and not _player_inside.is_dead and Input.is_action_just_pressed("look_up"):
		rest_player(_player_inside)


func activate() -> void:
	if is_active:
		return
	is_active = true
	_update_visuals()
	AudioManager.play_heal()
	activated.emit(self)


func set_lit_silent(lit: bool) -> void:
	is_active = lit
	_update_visuals()


func rest_player(player: Player) -> void:
	if player == null:
		return
	if player.health_component != null:
		player.health_component.reset_health()
	player.current_ember = 0.0
	player.ember_changed.emit(player.current_ember, GameConfig.max_ember)
	player.spawn_heal_burst()
	is_active = true
	_update_visuals()
	AudioManager.play_heal()
	activated.emit(self)


func deactivate() -> void:
	is_active = false
	_update_visuals()


func _update_visuals() -> void:
	if flame != null:
		flame.visible = is_active
	if embers != null:
		embers.emitting = is_active


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_inside = body as Player
		activate()


func _on_body_exited(body: Node2D) -> void:
	if body == _player_inside:
		_player_inside = null
