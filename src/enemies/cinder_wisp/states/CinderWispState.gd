class_name CinderWispState
extends State

## Base FSM state for CinderWisp holding a typed owner reference.

var enemy: CinderWisp


func _ready() -> void:
	enemy = owner as CinderWisp
	if enemy == null:
		push_warning("CinderWispState '%s' could not resolve owning CinderWisp node." % name)
