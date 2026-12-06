class_name Ambience
extends Node
## Áudio 100% procedural: vento contínuo em rajadas e grilos à noite
## (sintetizados em tempo real num AudioStreamGenerator), além de amostras
## geradas uma vez para os passos e o estalar da fogueira.

const RATE := 22050.0

var night := 0.0          # 0 = dia, 1 = noite (vem do ciclo do dia)
var master := 1.0

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _t := 0.0
var _b1 := 0.0
var _b2 := 0.0
var _lp := 0.0
var _gust := 0.5
var _gust_target := 0.5
var _gust_timer := 0.0
var _rng := RandomNumberGenerator.new()
var _crickets: Array[Vector3] = []   # (frequência, fase, ritmo)


func _ready() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = RATE
	gen.buffer_length = 0.25
	_player = AudioStreamPlayer.new()
	_player.stream = gen
	_player.volume_db = -8.0
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	for k in 3:
		_crickets.append(Vector3(_rng.randf_range(4200.0, 5200.0), _rng.randf() * 10.0, _rng.randf_range(0.7, 1.1)))


func _process(delta: float) -> void:
	_gust_timer -= delta
	if _gust_timer <= 0.0:
		_gust_timer = _rng.randf_range(2.0, 6.0)
		_gust_target = _rng.randf_range(0.2, 1.0)
	if _playback == null:
		return
	var frames := _playback.get_frames_available()
	var dt := 1.0 / RATE
	for f in frames:
		_t += dt
		_gust = lerpf(_gust, _gust_target, 0.00004)
		var white := _rng.randf() * 2.0 - 1.0
		_b1 = (_b1 + 0.02 * white) / 1.02
		_b2 = (_b2 + 0.06 * white) / 1.06
		var wind := (_b1 * 3.2 + _b2 * 0.8) * (0.25 + _gust * 0.75)
		var s := wind * 0.55 * (1.0 - night * 0.45)
		if night > 0.01:
			var cr := 0.0
			for c in _crickets:
				var chirp_on := fmod(_t * c.z + c.y, 1.0) < 0.3
				if chirp_on and sin(_t * TAU * 28.0 + c.y) > 0.2:
					cr += sin(_t * TAU * c.x) * 0.045
			s += cr * night
		s *= master
		_playback.push_frame(Vector2(s, s))


# ---------------------------------------------------------------- amostras

static func _wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for k in samples.size():
		bytes.encode_s16(k * 2, int(clampf(samples[k], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = int(RATE)
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w


## Passos: ruído filtrado com envelope curto. "grass" é abafado,
## "dirt" tem estalo de cascalho, "water" é um chapinhar mais longo.
static func make_steps(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var out := {"grass": [], "dirt": [], "water": []}
	for kind in out.keys():
		for v in 4:
			var dur := 0.16 if kind != "water" else 0.35
			var n := int(dur * RATE)
			var s := PackedFloat32Array()
			s.resize(n)
			var lp := 0.0
			var cut := 0.18 if kind == "grass" else (0.45 if kind == "dirt" else 0.3)
			for k in n:
				var t := float(k) / n
				var env := pow(1.0 - t, 3.0 if kind != "water" else 1.6) * minf(t * 40.0, 1.0)
				var x := rng.randf() * 2.0 - 1.0
				lp += (x - lp) * cut
				var val := lp
				if kind == "dirt" and rng.randf() < 0.02:
					val += rng.randf_range(-1.0, 1.0)
				if kind == "water":
					val += sin(k * 0.05 * (1.0 + t * 2.0)) * 0.3 * (1.0 - t)
				s[k] = val * env * 0.9
			(out[kind] as Array).append(_wav(s, false))
	return out


## Cincerro da madrinha: parciais inarmônicos de sino de metal com decaimento.
static func make_bell() -> AudioStreamWAV:
	var n := int(0.9 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var f0 := 1180.0
	var partials := [[1.0, 1.0, 5.0], [2.32, 0.6, 7.0], [3.71, 0.4, 9.0], [5.18, 0.25, 12.0], [0.53, 0.3, 4.0]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for k in n:
		var t := float(k) / RATE
		var v := 0.0
		for p in partials:
			var pa: Array = p
			v += sin(TAU * f0 * float(pa[0]) * t) * float(pa[1]) * exp(-t * float(pa[2]))
		if t < 0.01:
			v += (rng.randf() * 2.0 - 1.0) * (1.0 - t / 0.01) * 0.6
		s[k] = v * 0.32 * minf(t * 2000.0, 1.0)
	return _wav(s, false)


## Assobio do tropeiro: duas notas subindo.
static func make_whistle() -> AudioStreamWAV:
	var n := int(0.75 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	for k in n:
		var t := float(k) / RATE
		var f: float
		var env: float
		if t < 0.28:
			f = lerpf(1500.0, 2300.0, t / 0.28)
			env = sin(PI * t / 0.28)
		elif t < 0.36:
			f = 2300.0
			env = 0.0
		else:
			var u := (t - 0.36) / 0.39
			f = lerpf(1700.0, 2800.0, sqrt(u)) + sin(t * 40.0) * 25.0
			env = sin(PI * u)
		ph += TAU * f / RATE
		s[k] = sin(ph) * env * 0.35
	return _wav(s, false)


## Fogueira: chiado grave contínuo e estalos aleatórios, em loop de 4 s.
static func make_crackle(seed_value: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var n := int(4.0 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var b := 0.0
	for k in n:
		var w := rng.randf() * 2.0 - 1.0
		b = (b + 0.03 * w) / 1.03
		s[k] = b * 1.6
	var pops := 70
	for p in pops:
		var at := rng.randi_range(0, n - 1200)
		var amp := rng.randf_range(0.15, 0.7)
		var len_s := rng.randi_range(80, 900)
		for k in len_s:
			var e := pow(1.0 - float(k) / len_s, 4.0)
			s[at + k] += (rng.randf() * 2.0 - 1.0) * amp * e
	# Emenda suave no ponto de loop.
	for k in 400:
		var f := float(k) / 400.0
		s[k] *= f
		s[n - 1 - k] *= f
	return _wav(s, true)
