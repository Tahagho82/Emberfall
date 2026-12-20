class_name PlayerState
extends State

## Base class for Player FSM states with a typed reference to the owning Player.

var player: Player


func _ready() -> void:
	player = owner as Player
	if player == null:
		push_warning("PlayerState '%s' could not resolve owning Player node." % name)
