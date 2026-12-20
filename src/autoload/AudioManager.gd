extends Node

## Procedural AudioManager synthesizing lightweight AudioStreamWAV SFX clips on startup.
## Real .wav/.ogg assets can replace entries in _streams later without changing callers.

signal mute_changed(muted: bool)

const SAMPLE_RATE: int = 22050
const POOL_SIZE: int = 8

var is_muted: bool = false

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player_idx: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 424242
	_build_player_pool()
	_synthesize_all_streams()


func toggle_mute() -> bool:
	is_muted = not is_muted
	mute_changed.emit(is_muted)
	return is_muted


func play_jump() -> void:
	_play_stream("jump", -8.0, _rng.randf_range(0.95, 1.05))


func play_dash() -> void:
	_play_stream("dash", -6.0, _rng.randf_range(0.94, 1.06))


func play_slash() -> void:
	_play_stream("slash", -7.0, _rng.randf_range(0.92, 1.08))


func play_hit() -> void:
	_play_stream("hit", -5.0, _rng.randf_range(0.93, 1.07))


func play_pogo() -> void:
	_play_stream("pogo", -6.0, _rng.randf_range(0.96, 1.04))


func play_hurt() -> void:
	_play_stream("hurt", -4.0, _rng.randf_range(0.95, 1.02))


func play_heal() -> void:
	_play_stream("heal", -6.0, 1.0)


func play_boss_roar() -> void:
	_play_stream("boss_roar", -3.0, _rng.randf_range(0.94, 1.02))


func play_ui_click() -> void:
	_play_stream("ui_click", -9.0, 1.0)


func play_double_jump() -> void:
	_play_stream("double_jump", -6.0, _rng.randf_range(0.95, 1.05))


func play_ember_blast() -> void:
	_play_stream("ember_blast", -4.0, _rng.randf_range(0.94, 1.04))


func play_wall_break() -> void:
	_play_stream("wall_break", -3.0, _rng.randf_range(0.92, 1.02))


func play_ability_unlock() -> void:
	_play_stream("ability_unlock", -5.0, 1.0)


func _build_player_pool() -> void:
	for i: int in range(POOL_SIZE):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % i
		player.bus = &"Master"
		add_child(player)
		_players.append(player)


func _play_stream(key: String, volume_db: float, pitch_scale: float) -> void:
	if is_muted or _players.is_empty():
		return
	var stream: AudioStream = _streams.get(key) as AudioStream
	if stream == null:
		return

	var player: AudioStreamPlayer = _players[_next_player_idx]
	_next_player_idx = (_next_player_idx + 1) % _players.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.play()


func _synthesize_all_streams() -> void:
	_streams["jump"] = _make_sweep(0.11, 200.0, 460.0, 0.45, 0.0)
	_streams["dash"] = _make_noise_burst(0.14, 0.55, 0.45, 140.0, 70.0)
	_streams["slash"] = _make_noise_burst(0.10, 0.5, 0.65, 540.0, 180.0)
	_streams["hit"] = _make_hit_impact(0.09)
	_streams["pogo"] = _make_sweep(0.12, 520.0, 980.0, 0.5, 0.15)
	_streams["hurt"] = _make_hurt_buzz(0.20)
	_streams["heal"] = _make_heal_chime(0.38)
	_streams["boss_roar"] = _make_boss_roar(0.65)
	_streams["ui_click"] = _make_sweep(0.045, 660.0, 880.0, 0.32, 0.0)
	_streams["double_jump"] = _make_sweep(0.15, 310.0, 640.0, 0.45, 0.12)
	_streams["ember_blast"] = _make_noise_burst(0.24, 0.72, 0.55, 290.0, 85.0)
	_streams["wall_break"] = _make_noise_burst(0.32, 0.8, 0.78, 120.0, 42.0)
	_streams["ability_unlock"] = _make_unlock_fanfare(0.55)


func _create_wav(samples: PackedByteArray) -> AudioStreamWAV:
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = samples
	return wav


func _write_sample(bytes: PackedByteArray, index: int, value: float) -> void:
	var clamped: float = clampf(value, -1.0, 1.0)
	var sample_int: int = int(clamped * 32767.0)
	bytes.encode_s16(index * 2, sample_int)


func _make_sweep(duration: float, start_freq: float, end_freq: float, amp: float, square_mix: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(SAMPLE_RATE)))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0

	for i: int in range(count):
		var t: float = float(i) / float(count)
		var freq: float = lerpf(start_freq, end_freq, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var s: float = sin(phase)
		var sq: float = 1.0 if s >= 0.0 else -1.0
		var env: float = (1.0 - t) * (1.0 - t)
		var val: float = lerpf(s, sq, square_mix) * env * amp
		_write_sample(bytes, i, val)

	return _create_wav(bytes)


func _make_noise_burst(duration: float, amp: float, noise_mix: float, start_freq: float, end_freq: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(SAMPLE_RATE)))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0
	var last_noise: float = 0.0

	for i: int in range(count):
		var t: float = float(i) / float(count)
		var freq: float = lerpf(start_freq, end_freq, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var raw_noise: float = _rng.randf_range(-1.0, 1.0)
		last_noise = lerpf(last_noise, raw_noise, 0.35)
		var env: float = sin(t * PI) * (1.0 - t * 0.55)
		var val: float = lerpf(sin(phase), last_noise, noise_mix) * env * amp
		_write_sample(bytes, i, val)

	return _create_wav(bytes)


func _make_hit_impact(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(SAMPLE_RATE)))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0

	for i: int in range(count):
		var t: float = float(i) / float(count)
		var freq: float = lerpf(240.0, 62.0, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var tone: float = 1.0 if sin(phase) >= 0.0 else -1.0
		var noise: float = _rng.randf_range(-1.0, 1.0) * (1.0 - t)
		var env: float = pow(1.0 - t, 1.8)
		_write_sample(bytes, i, (tone * 0.45 + noise * 0.55) * env * 0.65)

	return _create_wav(bytes)


func _make_hurt_buzz(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(SAMPLE_RATE)))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0

	for i: int in range(count):
		var t: float = float(i) / float(count)
		var freq: float = lerpf(220.0, 75.0, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var saw: float = fmod(phase / TAU, 1.0) * 2.0 - 1.0
		var env: float = pow(1.0 - t, 1.3)
		_write_sample(bytes, i, saw * env * 0.55)

	return _create_wav(bytes)


func _make_heal_chime(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(SAMPLE_RATE)))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0

	for i: int in range(count):
		var t: float = float(i) / float(count)
		p1 += TAU * 330.0 / float(SAMPLE_RATE)
		p2 += TAU * 495.0 / float(SAMPLE_RATE)
		p3 += TAU * 660.0 / float(SAMPLE_RATE)
		var env: float = minf(t * 10.0, 1.0) * pow(1.0 - t, 1.5)
		var val: float = (sin(p1) * 0.45 + sin(p2) * 0.35 + sin(p3) * 0.2) * env * 0.5
		_write_sample(bytes, i, val)

	return _create_wav(bytes)


func _make_boss_roar(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(SAMPLE_RATE)))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var p1: float = 0.0
	var p_mod: float = 0.0
	var last_noise: float = 0.0

	for i: int in range(count):
		var t: float = float(i) / float(count)
		var base_freq: float = lerpf(98.0, 48.0, t)
		p_mod += TAU * 18.0 / float(SAMPLE_RATE)
		p1 += TAU * (base_freq + sin(p_mod) * 10.0) / float(SAMPLE_RATE)
		var growl: float = clampf(sin(p1) * 1.8, -1.0, 1.0)
		var raw_noise: float = _rng.randf_range(-1.0, 1.0)
		last_noise = lerpf(last_noise, raw_noise, 0.2)
		var env: float = minf(t * 6.0, 1.0) * pow(1.0 - t, 1.15)
		_write_sample(bytes, i, (growl * 0.6 + last_noise * 0.4) * env * 0.72)

	return _create_wav(bytes)


func _make_unlock_fanfare(duration: float) -> AudioStreamWAV:
	var count: int = maxi(1, int(duration * float(SAMPLE_RATE)))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0
	var overtone: float = 0.0

	for i: int in range(count):
		var t: float = float(i) / float(count)
		var freq: float = 330.0
		if t > 0.62:
			freq = 660.0
		elif t > 0.3:
			freq = 440.0
		phase += TAU * freq / float(SAMPLE_RATE)
		overtone += TAU * (freq * 1.5) / float(SAMPLE_RATE)
		var env: float = minf(t * 14.0, 1.0) * pow(1.0 - t, 1.05)
		var val: float = (sin(phase) * 0.65 + sin(overtone) * 0.35) * env * 0.52
		_write_sample(bytes, i, val)

	return _create_wav(bytes)
