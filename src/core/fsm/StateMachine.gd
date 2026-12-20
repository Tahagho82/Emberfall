class_name StateMachine
extends Node

## Manages child State nodes and executes safe state transitions.

@export var initial_state: State

var current_state: State
var states: Dictionary = {}


func _ready() -> void:
	for child: Node in get_children():
		if child is State:
			var state: State = child as State
			states[state.name.to_lower()] = state
			state.transitioned.connect(_on_state_transitioned)

	if initial_state != null:
		current_state = initial_state
		current_state.enter()
	else:
		push_warning("StateMachine on '%s' has no initial_state assigned." % get_parent().name)


func _process(delta: float) -> void:
	if current_state != null:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)


func force_transition(new_state_name: String) -> void:
	var key: String = new_state_name.to_lower()
	var new_state: State = states.get(key) as State
	if new_state == null:
		push_warning("StateMachine: Target state '%s' not found." % new_state_name)
		return

	if current_state != null:
		current_state.exit()

	current_state = new_state
	current_state.enter()


func _on_state_transitioned(state: State, new_state_name: String) -> void:
	if state != current_state:
		return

	force_transition(new_state_name)
