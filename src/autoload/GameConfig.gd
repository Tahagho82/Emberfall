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

@export_group("Player Health & Hurt")
@export var player_max_hp: int = 5
@export var player_invulnerability_time: float = 1.2
@export var player_hurt_knockback: Vector2 = Vector2(260.0, -240.0)
@export var player_hurt_lock_time: float = 0.22
@export var player_hurt_blink_interval: float = 0.08
@export var respawn_delay: float = 0.5

@export_group("Ember & Heal")
@export var max_ember: float = 100.0
@export var ember_per_hit: float = 18.0
@export var heal_ember_cost: float = 33.0
@export var heal_channel_time: float = 0.85
@export var heal_amount: int = 1

@export_group("Enemies")
@export var ash_walker_hp: int = 3
@export var ash_walker_speed: float = 100.0
@export var ash_walker_lunge_speed: float = 280.0
@export var ash_walker_detect_range_x: float = 220.0
@export var ash_walker_detect_range_y: float = 72.0
@export var ash_walker_telegraph_time: float = 0.35
@export var ash_walker_lunge_duration: float = 0.38
@export var ash_walker_attack_cooldown: float = 0.8
@export var ash_walker_knockback_x: float = 220.0
@export var ash_walker_hurt_time: float = 0.16
@export var cinder_wisp_hp: int = 2
@export var cinder_wisp_speed: float = 135.0
@export var cinder_wisp_aggro_radius: float = 280.0
@export var cinder_wisp_bob_amplitude: float = 18.0
@export var cinder_wisp_bob_speed: float = 2.6
@export var cinder_wisp_knockback_speed: float = 240.0
@export var cinder_wisp_hurt_time: float = 0.18

@export_group("Boss — The Cinder Warden")
@export var boss_max_hp: int = 28
@export var boss_phase2_hp_ratio: float = 0.5
@export var boss_recover_time_p1: float = 0.95
@export var boss_recover_time_p2: float = 0.65
@export var boss_phase2_telegraph_scale: float = 0.85
@export var boss_dash_telegraph: float = 0.45
@export var boss_dash_speed: float = 720.0
@export var boss_dash_duration: float = 0.55
@export var boss_leap_telegraph: float = 0.40
@export var boss_leap_duration: float = 0.55
@export var boss_leap_height: float = 280.0
@export var boss_slam_speed: float = 980.0
@export var boss_shockwave_speed: float = 420.0
@export var boss_shockwave_speed_p2: float = 520.0
@export var boss_shockwave_lifetime: float = 2.0
@export var boss_pillar_telegraph: float = 0.55
@export var boss_pillar_active_duration: float = 0.38
@export var boss_pillar_fade_duration: float = 0.25
@export var boss_pillar_count_p1: int = 3
@export var boss_pillar_count_p2: int = 4
@export var boss_intro_duration: float = 1.0
@export var boss_phase_shift_duration: float = 1.0
@export var boss_defeat_hitstop: float = 0.25

@export_group("Unlockable Abilities")
@export var double_jump_velocity: float = -520.0
@export var max_air_jumps: int = 1
@export var ember_blast_cost: float = 33.0
@export var ember_blast_speed: float = 760.0
@export var ember_blast_damage: int = 3
@export var ember_blast_cooldown: float = 0.45
@export var ember_blast_recoil: float = 180.0
@export var ember_blast_hover_time: float = 0.08
@export var ember_blast_lifetime: float = 1.6

@export_group("Camera")
@export var camera_smoothing_speed: float = 8.0

@export_group("Controls")
@export var force_touch_controls: bool = false
