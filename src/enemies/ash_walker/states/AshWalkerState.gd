class_name AshWalkerState
extends State

## Base FSM state for AshWalker holding a typed owner reference.

var enemy: AshWalker


func _ready() -> void:
	enemy = owner as AshWalker
	if enemy == null:
		push_warning("AshWalkerState '%s' could not resolve owning AshWalker node." % name)
