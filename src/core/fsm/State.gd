class_name State
extends Node

## Base node for all Finite State Machine states.

signal transitioned(state: State, new_state_name: String)


func enter() -> void:
	pass


func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
