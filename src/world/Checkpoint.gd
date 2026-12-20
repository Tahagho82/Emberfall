class_name Checkpoint
extends Node2D

## Ash Brazier checkpoint that ignites with glowing ember flame & particles when the Player passes it.

signal activated(checkpoint: Checkpoint)

var is_active: bool = false

@onready var trigger_area: Area2D = $TriggerArea
@onready var flame: Node2D = $Flame
@onready var embers: CPUParticles2D = $EmberParticles


func _ready() -> void:
	if trigger_area != null:
		trigger_area.body_entered.connect(_on_body_entered)
	_update_visuals()


func activate() -> void:
	if is_active:
		return
	is_active = true
	_update_visuals()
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
		activate()
