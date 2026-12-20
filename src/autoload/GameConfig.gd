extends Node

## Centralized physics, movement, camera, and platform configuration for Emberfall.
## All entity scripts must read tuning values from here instead of hardcoding numbers.

@export_group("Movement")
@export var move_speed: float = 320.0
@export var ground_accel: float = 3200.0
@export var ground_friction: float = 3800.0
@export var air_accel: float = 2400.0
@export var air_friction: float = 1200.0

@export_group("Jump & Gravity")
@export var jump_velocity: float = -580.0
@export var jump_cut_multiplier: float = 0.45
@export var gravity_up: float = 1450.0
@export var gravity_down: float = 2100.0
@export var max_fall_speed: float = 820.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

@export_group("Dash")
@export var dash_speed: float = 780.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.35
@export var max_air_dashes: int = 1
@export var dash_ghost_count: int = 4
@export var dash_ghost_fade_time: float = 0.18

@export_group("Wall Mechanics")
@export var wall_slide_max_speed: float = 130.0
@export var wall_jump_velocity_x: float = 360.0
@export var wall_jump_velocity_y: float = -540.0
@export var wall_jump_lock_time: float = 0.12
@export var wall_coyote_time: float = 0.10

@export_group("Combat")
@export var attack_damage: int = 1
@export var attack_duration: float = 0.14
@export var attack_cooldown: float = 0.24
@export var pogo_bounce_velocity: float = -520.0
@export var horizontal_recoil_velocity: float = 160.0
@export var horizontal_recoil_time: float = 0.08
@export var hitstop_duration: float = 0.055
@export var camera_shake_intensity: float = 6.0
@export var camera_shake_duration: float = 0.12

@export_group("Camera")
@export var camera_smoothing_speed: float = 8.0

@export_group("Controls")
@export var force_touch_controls: bool = false
