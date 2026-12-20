class_name CinderWardenState
extends State

## Base FSM state for The Cinder Warden holding a typed boss reference.

var boss: CinderWarden


func _ready() -> void:
	boss = owner as CinderWarden
	if boss == null:
		push_warning("CinderWardenState '%s' could not resolve owning CinderWarden node." % name)
