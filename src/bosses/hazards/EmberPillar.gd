class_name BossEmberPillar
extends Node2D

## Vertical ember pillar with a telegraph warning line, active eruption Hitbox, and clean fade-out.

enum Phase {
	TELEGRAPH,
	ACTIVE,
	FADE,
}

var _phase: Phase = Phase.TELEGRAPH
var _timer: float = 0.0
var _telegraph_duration: float = 0.55

@onready var warning_line: ColorRect = $WarningLine
@onready var warning_base: ColorRect = $WarningBase
@onready var pillar_visual: Node2D = $PillarVisual
@onready var hitbox: Hitbox = $Hitbox


func setup(telegraph_duration: float) -> void:
	_telegraph_duration = maxf(0.15, telegraph_duration)
	_timer = _telegraph_duration
	_phase = Phase.TELEGRAPH


func _ready() -> void:
	if hitbox != null:
		hitbox.monitoring = false
	if pillar_visual != null:
		pillar_visual.visible = false
	if warning_line != null:
		warning_line.visible = true
	if warning_base != null:
		warning_base.visible = true


func _physics_process(delta: float) -> void:
	_timer -= delta

	match _phase:
		Phase.TELEGRAPH:
			var progress: float = 1.0 - clampf(_timer / _telegraph_duration, 0.0, 1.0)
			var pulse: float = 0.45 + 0.55 * absf(sin(progress * 18.0))
			if warning_line != null:
				warning_line.modulate.a = 0.3 + progress * 0.65 * pulse
			if warning_base != null:
				warning_base.modulate.a = 0.4 + progress * 0.6
			if _timer <= 0.0:
				_enter_active()
		Phase.ACTIVE:
			if _timer <= 0.0:
				_enter_fade()
		Phase.FADE:
			var ratio: float = clampf(_timer / maxf(0.01, GameConfig.boss_pillar_fade_duration), 0.0, 1.0)
			if pillar_visual != null:
				pillar_visual.modulate.a = ratio
			if _timer <= 0.0:
				queue_free()


func _enter_active() -> void:
	_phase = Phase.ACTIVE
	_timer = GameConfig.boss_pillar_active_duration
	if warning_line != null:
		warning_line.visible = false
	if warning_base != null:
		warning_base.visible = false
	if pillar_visual != null:
		pillar_visual.visible = true
		pillar_visual.modulate.a = 1.0
	if hitbox != null:
		hitbox.monitoring = true
	GameJuice.request_camera_shake(GameConfig.camera_shake_intensity * 0.85, 0.10)


func _enter_fade() -> void:
	_phase = Phase.FADE
	_timer = GameConfig.boss_pillar_fade_duration
	if hitbox != null:
		hitbox.monitoring = false
