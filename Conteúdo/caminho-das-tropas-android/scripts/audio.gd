class_name Ambience
extends Node
## Áudio procedural: os grilos à noite (em trechos, um laço pronto) e as
## amostras geradas uma vez para os passos e o estalar da fogueira.
## O vento contínuo saiu (decisão do usuário, 12/12/2026).

const RATE := 22050.0
## A pasta dos efeitos gravados (os que substituem o som sintetizado).
const EFEITOS := "res://audio/efeitos/"


## Um efeito gravado de `audio/efeitos/` (o nome sem o `.ogg`), ou `null`
## se o arquivo não estiver lá — aí quem chamou usa o som sintetizado.
## Os sons contínuos (água, chuva) vêm com `loop=true` no `.import`.
static func efeito(nome: String) -> AudioStream:
	var path := EFEITOS + nome + ".ogg"
	if not ResourceLoader.exists(path):
		return _sintetizado(nome)
	return load(path) as AudioStream


## Sons da mula feitos por código (16/12/2026) enquanto não há gravação:
## se o `.ogg` aparecer em `audio/efeitos/`, ele passa na frente.
static var _sinte: Dictionary = {}

static func _sintetizado(nome: String) -> AudioStream:
	if not ["relincho_mula", "mula_bufo", "mula_bebendo"].has(nome):
		return null
	if not _sinte.has(nome):
		match nome:
			"relincho_mula": _sinte[nome] = make_relincho()
			"mula_bufo": _sinte[nome] = make_bufo()
			_: _sinte[nome] = make_bebendo()
	return _sinte[nome] as AudioStream


## Relincho: um grito que sobe, estala e cai em tremor, com a voz rouca
## (harmônicos de dente de serra, vibrato e ruído de sopro).
static func make_relincho() -> AudioStreamWAV:
	var dur := 1.3
	var n := int(dur * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var ph := 0.0
	var lp := 0.0
	for k in n:
		var t := float(k) / RATE
		var u := t / dur
		var f: float
		if u < 0.2:
			f = lerpf(520.0, 1000.0, u / 0.2)
		elif u < 0.45:
			f = lerpf(1000.0, 880.0, (u - 0.2) / 0.25)
		else:
			f = lerpf(880.0, 330.0, pow((u - 0.45) / 0.55, 0.8))
		f *= 1.0 + sin(t * 38.0) * (0.02 + 0.05 * u) + (rng.randf() - 0.5) * 0.02
		ph += TAU * f / RATE
		var v := 0.0
		for h in range(1, 9):
			v += sin(ph * h) / float(h)
		lp += ((rng.randf() * 2.0 - 1.0) - lp) * 0.35
		var env := minf(t * 25.0, 1.0) * pow(1.0 - u, 0.7)
		env *= 0.75 + 0.25 * sin(t * 24.0)
		s[k] = (v * 0.28 + lp * 0.25) * env
	return _wav(s, false)


## Bufo: um sopro curto de narinas, com um ronco grave no começo.
static func make_bufo() -> AudioStreamWAV:
	var n := int(0.55 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var lp := 0.0
	for k in n:
		var t := float(k) / RATE
		var u := t / 0.55
		lp += ((rng.randf() * 2.0 - 1.0) - lp) * lerpf(0.5, 0.12, u)
		var env := minf(t * 60.0, 1.0) * pow(1.0 - u, 1.8)
		var ronco := sin(TAU * 95.0 * t) * exp(-t * 8.0) * 0.5
		s[k] = (lp * 0.9 + ronco) * env * 0.7
	return _wav(s, false)


## Bebendo: três goles, cada um um borbulhar que sobe e um engolir grave.
static func make_bebendo() -> AudioStreamWAV:
	var dur := 1.8
	var n := int(dur * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var lp := 0.0
	for k in n:
		var t := float(k) / RATE
		var v := 0.0
		for g in 3:
			var t0 := 0.1 + g * 0.55
			var d := t - t0
			if d < 0.0 or d > 0.45:
				continue
			var env := sin(PI * d / 0.45)
			var f := 260.0 + 700.0 * d + sin(d * 60.0) * 90.0
			v += sin(TAU * f * d) * env * 0.25
			lp += ((rng.randf() * 2.0 - 1.0) - lp) * 0.2
			v += lp * env * 0.4
			if d > 0.3:
				v += sin(TAU * 110.0 * d) * exp(-(d - 0.3) * 30.0) * 0.35
		s[k] = v * 0.7
	return _wav(s, false)


## Chamado gravado de animal, com reserva procedural quando o arquivo falta.
static func chamado(nome: String, reserva: AudioStream) -> AudioStream:
	var gravado := efeito(nome)
	return gravado if gravado != null else reserva

var night := 0.0          # 0 = dia, 1 = noite (vem do ciclo do dia)
var master := 1.0

## Os grilos cantam em trechos (decisão do usuário, 12/12/2026: sem o vento,
## "apenas os grilos, e em momentos apenas"): um trecho de canto, depois um
## tempo quieto. Só à noite. O canto é um laço pronto (AudioStreamWAV), e não
## mais um gerador em tempo real: o gerador derrubava o jogo no Android.
const GRILO_CANTO := Vector2(8.0, 20.0)     # segundos cantando (mín., máx.)
const GRILO_SILENCIO := Vector2(15.0, 45.0)  # segundos quietos (mín., máx.)
const GRILO_DB := -8.0

var _player: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()
var _cantando := false
var _timer := 0.0
var _ganho := 0.0


func _ready() -> void:
	_rng.randomize()
	_player = AudioStreamPlayer.new()
	_player.bus = "Efeitos"
	_player.stream = make_crickets_loop(_rng.randi())
	_player.volume_db = -80.0
	add_child(_player)
	_timer = _rng.randf_range(3.0, 10.0)


func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_cantando = not _cantando
		var faixa := GRILO_CANTO if _cantando else GRILO_SILENCIO
		_timer = _rng.randf_range(faixa.x, faixa.y)
	var alvo := (1.0 if _cantando else 0.0) * clampf((night - 0.3) / 0.4, 0.0, 1.0) * master
	_ganho = move_toward(_ganho, alvo, delta / 2.5)   # entra e sai em ~2,5 s
	if _ganho <= 0.001:
		if _player.playing:
			_player.stop()
		return
	if not _player.playing:
		_player.play()
	_player.volume_db = GRILO_DB + linear_to_db(_ganho)


## O canto de três grilos (as mesmas frequências e o mesmo ritmo do antigo
## sintetizador), num laço de 6 s que emenda sem estalo (ritmos inteiros).
static func make_crickets_loop(seed_value: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var dur := 6.0
	var n := int(RATE * dur)
	var grilos: Array[Vector3] = []
	for k in 3:
		# ritmo em ciclos por laço inteiro, para o laço emendar certinho
		var ritmo := float(rng.randi_range(4, 7)) / dur
		grilos.append(Vector3(roundf(rng.randf_range(4200.0, 5200.0) * dur) / dur, rng.randf(), ritmo))
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := i / RATE
		var s := 0.0
		for c in grilos:
			var fase := fmod(t * c.z + c.y, 1.0)
			if fase < 0.3 and sin(t * TAU * 28.0 + c.y * TAU) > 0.2:
				var env := sin(PI * fase / 0.3)   # sem estalo no começo e no fim do trinado
				s += sin(t * TAU * c.x) * 0.16 * env
		out[i] = s
	return _wav(out, true)


# ---------------------------------------------------------------- amostras

## Quadros de folga depois do fim: o mixer do Godot lê alguns quadros além da
## posição (interpolação). Sem folga, um laço que vai até o último quadro lê
## fora da memória — no PC passa, no Android derruba o jogo (SIGSEGV na thread
## AudioTrack, achado em 12/12/2026). A folga repete o começo (laço) ou é silêncio.
const FOLGA := 64

static func _wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var n := samples.size()
	var bytes := PackedByteArray()
	bytes.resize((n + FOLGA) * 2)
	for k in n + FOLGA:
		var v := 0.0
		if k < n:
			v = samples[k]
		elif loop and n > 0:
			v = samples[(k - n) % n]
		bytes.encode_s16(k * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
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


# ---------------------------------------------------------------- sons dos desafios

## Vento no capim: chiado que cresce e diminui, com um assobio leve (loop de 6 s).
static func make_wind_loop(seed_value: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var n := int(6.0 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var b1 := 0.0
	var b2 := 0.0
	var ph := 0.0
	for k in n:
		var t := float(k) / n
		var swell := 0.35 + 0.65 * pow(sin(PI * t), 2.0) * (0.8 + 0.2 * sin(TAU * t * 3.0))
		var w := rng.randf() * 2.0 - 1.0
		b1 = (b1 + 0.05 * w) / 1.05
		b2 = (b2 + 0.25 * w) / 1.25
		ph += TAU * (620.0 + 90.0 * sin(TAU * t * 2.0)) / RATE
		s[k] = (b1 * 3.0 + b2 * 0.35 + sin(ph) * 0.05 * swell) * swell * 0.9
	return _fade_loop(s)


## Grilo: trinados curtos e agudos (loop de 3 s).
static func make_cricket_loop() -> AudioStreamWAV:
	var n := int(3.0 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for k in n:
		var t := float(k) / RATE
		var cyc := fmod(t, 0.75)
		if cyc < 0.32:
			var pulse := sin(TAU * 30.0 * cyc)
			if pulse > 0.0:
				s[k] = sin(TAU * 4600.0 * t) * pulse * 0.45
	return _fade_loop(s)


## Gralha-azul: chamados fortes "gué-gué", com pausas (loop de 5 s).
static func make_bird_loop() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var n := int(5.0 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var calls := [0.3, 0.62, 0.94, 2.6, 2.92]
	for c in calls:
		var start := int(float(c) * RATE)
		var dur := int(0.22 * RATE)
		var ph := 0.0
		for k in dur:
			var u := float(k) / dur
			var f := lerpf(1500.0, 980.0, u) + sin(u * 90.0) * 60.0
			ph += TAU * f / RATE
			var env := sin(PI * u) * (1.0 - u * 0.4)
			var v := sin(ph) * 0.6 + sin(ph * 2.0) * 0.25 + sin(ph * 3.0) * 0.12
			v += (rng.randf() * 2.0 - 1.0) * 0.15
			if start + k < n:
				s[start + k] += v * env * 0.5
	return _fade_loop(s)


## "Plim" de achado: duas notas de sininho subindo.
static func make_chime() -> AudioStreamWAV:
	var n := int(1.1 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var notes := [[0.0, 1318.5], [0.12, 1975.5]]
	for nt in notes:
		var na: Array = nt
		var t0 := float(na[0])
		var f := float(na[1])
		for k in n:
			var t := float(k) / RATE - t0
			if t < 0.0:
				continue
			var e := exp(-t * 5.0) * minf(t * 400.0, 1.0)
			s[k] += (sin(TAU * f * t) + sin(TAU * f * 2.01 * t) * 0.3) * e * 0.3
	return _wav(s, false)


## O ar ficou leve (Fase 4): um sino de cristal, agudo e limpo.
static func make_grav_leve() -> AudioStreamWAV:
	var n := int(1.6 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var notes := [[0.0, 1046.5], [0.1, 1567.98], [0.22, 2093.0]]
	for nt in notes:
		var na: Array = nt
		var t0 := float(na[0])
		var f := float(na[1])
		for k in n:
			var t := float(k) / RATE - t0
			if t < 0.0:
				continue
			var e := exp(-t * 3.2) * minf(t * 500.0, 1.0)
			s[k] += (sin(TAU * f * t) + sin(TAU * f * 2.0 * t) * 0.25) * e * 0.22
	return _wav(s, false)


## O ar ficou pesado (Fase 4): um baque fundo, que abafa o resto.
static func make_grav_pesada() -> AudioStreamWAV:
	var n := int(0.9 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for k in n:
		var t := float(k) / RATE
		var f := lerpf(110.0, 46.0, minf(t / 0.5, 1.0))
		var e := exp(-t * 4.5) * minf(t * 300.0, 1.0)
		s[k] += sin(TAU * f * t) * e * 0.4
	return _wav(s, false)


## Fanfarra curta de medalha: arpejo maior.
static func make_fanfare() -> AudioStreamWAV:
	var n := int(1.8 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var notes := [[0.0, 523.25], [0.14, 659.25], [0.28, 783.99], [0.42, 1046.5], [0.42, 783.99]]
	for nt in notes:
		var na: Array = nt
		var t0 := float(na[0])
		var f := float(na[1])
		for k in n:
			var t := float(k) / RATE - t0
			if t < 0.0:
				continue
			var e := exp(-t * 2.2) * minf(t * 300.0, 1.0)
			s[k] += (sin(TAU * f * t) * 0.7 + sin(TAU * f * 2.0 * t) * 0.2 + sin(TAU * f * 3.0 * t) * 0.08) * e * 0.22
	return _wav(s, false)


static func _fade_loop(s: PackedFloat32Array) -> AudioStreamWAV:
	var n := s.size()
	for k in 600:
		var f := float(k) / 600.0
		s[k] *= f
		s[n - 1 - k] *= f
	return _wav(s, true)


# ---------------------------------------------------------------- fauna e perigos

## Garça: grasnado rouco e grave, "craaak".
static func make_heron_call() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var n := int(0.55 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	for k in n:
		var u := float(k) / n
		var f := lerpf(330.0, 210.0, u) + sin(u * 70.0) * 18.0
		ph += f / RATE
		var saw := fmod(ph, 1.0) * 2.0 - 1.0
		var env := minf(u * 25.0, 1.0) * pow(1.0 - u, 1.4)
		s[k] = (saw * 0.55 + (rng.randf() * 2.0 - 1.0) * 0.35) * env * 0.6
	return _wav(s, false)


## Curucaca: "cu-ru-ca-CÁ" metálico e anasalado, repetido (bem alto, ouve-se de longe).
static func make_curucaca_call() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var n := int(1.9 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var notes := [[0.0, 0.13, 820.0], [0.17, 0.13, 900.0], [0.34, 0.13, 860.0], [0.52, 0.26, 1050.0],
		[0.95, 0.13, 830.0], [1.12, 0.13, 910.0], [1.29, 0.13, 870.0], [1.47, 0.28, 1080.0]]
	for nt in notes:
		var na: Array = nt
		var start := int(float(na[0]) * RATE)
		var dur := int(float(na[1]) * RATE)
		var f0 := float(na[2])
		var ph := 0.0
		for k in dur:
			var u := float(k) / dur
			var f := f0 * (1.0 + 0.12 * sin(PI * u)) - u * 120.0
			ph += TAU * f / RATE
			var v := sin(ph) * 0.4 + sin(ph * 2.0) * 0.35 + sin(ph * 3.0) * 0.25 + sin(ph * 5.0) * 0.12
			v += (rng.randf() * 2.0 - 1.0) * 0.12
			var env := sin(PI * minf(u * 1.3, 1.0)) * (1.0 - u * 0.3)
			if start + k < n:
				s[start + k] += v * env * 0.45
	return _wav(s, false)


## Quero-quero: "quéro-quéro" agudo e estridente.
static func make_queroquero_call() -> AudioStreamWAV:
	var n := int(0.95 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var notes := [[0.0, 0.11, 2600.0, 3300.0], [0.13, 0.16, 3200.0, 2300.0], [0.45, 0.11, 2650.0, 3350.0], [0.58, 0.18, 3250.0, 2250.0]]
	for nt in notes:
		var na: Array = nt
		var start := int(float(na[0]) * RATE)
		var dur := int(float(na[1]) * RATE)
		var ph := 0.0
		for k in dur:
			var u := float(k) / dur
			var f := lerpf(float(na[2]), float(na[3]), u) + sin(u * 160.0) * 120.0
			ph += TAU * f / RATE
			var env := sin(PI * u)
			if start + k < n:
				s[start + k] += (sin(ph) * 0.8 + sin(ph * 2.0) * 0.15) * env * 0.4
	return _wav(s, false)


## Jararaca: chiado de ar (sopro) com batidas do rabo no capim seco.
static func make_hiss() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 53
	var n := int(1.4 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var prev := 0.0
	for k in n:
		var u := float(k) / n
		var w := rng.randf() * 2.0 - 1.0
		var hp := w - prev
		prev = w
		var env := minf(u * 6.0, 1.0) * (1.0 - smoothstep(0.7, 1.0, u))
		var rattle := 0.0
		if fmod(u * 1.4 * 22.0, 1.0) < 0.12:
			rattle = (rng.randf() * 2.0 - 1.0) * 0.5
		s[k] = (hp * 0.35 + rattle * 0.4) * env
	return _wav(s, false)


## Marimbondos: zumbido grave e áspero de muitos insetos (loop de 2 s).
static func make_buzz_loop() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 61
	var n := int(2.0 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var voices: Array[Vector3] = []
	for v in 7:
		voices.append(Vector3(rng.randf_range(180.0, 260.0), rng.randf(), rng.randf_range(2.0, 7.0)))
	for k in n:
		var t := float(k) / RATE
		var v := 0.0
		for vo in voices:
			var f := vo.x + sin(t * vo.z + vo.y * 9.0) * 14.0
			var saw := fmod(t * f + vo.y, 1.0) * 2.0 - 1.0
			v += saw * (0.6 + 0.4 * sin(t * vo.z * 1.7 + vo.y * 5.0))
		s[k] = v * 0.07
	return _fade_loop(s)


## Pancada (quando o jogador se machuca): baque grave e curto.
static func make_hurt() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	var n := int(0.35 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for k in n:
		var u := float(k) / n
		var t := float(k) / RATE
		lp += ((rng.randf() * 2.0 - 1.0) - lp) * 0.08
		s[k] = (sin(TAU * lerpf(140.0, 60.0, u) * t) * 0.8 + lp * 0.9) * pow(1.0 - u, 2.5) * 0.8
	return _wav(s, false)


## Esturro da onça-pintada: uma série de grunhidos roucos e graves, "uh... uh-uh-uh".
static func make_esturro() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1871
	var starts := [0.0, 0.62, 1.0, 1.36, 1.7, 2.02]
	var n := int(2.5 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	for k in n:
		var t := float(k) / RATE
		lp += ((rng.randf() * 2.0 - 1.0) - lp) * 0.05
		lp2 += (lp - lp2) * 0.3
		var v := 0.0
		for i in starts.size():
			var u: float = (t - float(starts[i])) / 0.3
			if u < 0.0 or u > 1.0:
				continue
			var env := sin(u * PI) * pow(1.0 - u * 0.5, 2.0) * (1.0 if i == 0 else 0.85 - i * 0.06)
			var f := lerpf(95.0, 70.0, u) + (12.0 if i == 0 else 0.0)
			# Inspiração e expiração alternadas: o som serrilhado da onça.
			var saw := fmod(t * f, 1.0) * 2.0 - 1.0
			v += (saw * 0.55 + sin(TAU * f * 2.0 * t) * 0.2 + lp2 * 2.4) * env
		s[k] = clampf(v * 0.75, -1.0, 1.0)
	return _wav(s, false)


## Assobio do Corvo: longo, grave e descendente, com um trinado no fim. Bem
## diferente do assobio alegre de chamar a mula.
static func make_corvo_whistle() -> AudioStreamWAV:
	var n := int(1.9 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	for k in n:
		var t := float(k) / RATE
		var f: float
		var env: float
		if t < 0.55:
			var u := t / 0.55
			f = lerpf(1150.0, 1350.0, u)
			env = sin(PI * u) * 0.9
		elif t < 0.68:
			f = 1350.0
			env = 0.0
		else:
			var u := (t - 0.68) / 1.22
			f = lerpf(1500.0, 820.0, u * u) + sin(t * 34.0) * 40.0 * u
			env = sin(PI * minf(u * 1.6, 1.0) * 0.5 + (0.0 if u < 0.62 else 0.0)) * (1.0 - u * u)
		ph += TAU * f / RATE
		s[k] = (sin(ph) + sin(ph * 2.0) * 0.12) * env * 0.4
	return _wav(s, false)


# ------------------------------------------------------- sons do salto temporal

## Relógio acelerado: os tiques apertam até virarem um rumor. É o som do
## tempo se espremendo antes do salto (roteiro §7.1).
static func make_clock_rush() -> AudioStreamWAV:
	var n := int(3.2 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var t_at := 0.0
	while t_at < 2.9:
		var at := int(t_at * RATE)
		var comp := int(160 * RATE / 22050.0)
		for k in comp:
			if at + k >= n:
				break
			var e := pow(1.0 - float(k) / comp, 3.0)
			var v := (rng.randf() * 2.0 - 1.0) * 0.55 + sin(float(k) / RATE * TAU * 2400.0) * 0.45
			s[at + k] += v * e * 0.42
		# O intervalo entre os tiques encurta: o relógio corre.
		t_at += lerpf(0.26, 0.035, t_at / 2.9)
	return _wav(s, false)


## Apito de trem a vapor: duas notas batendo juntas, com o sopro do vapor na
## entrada. É a era do trilho do outro lado do salto.
static func make_train_whistle() -> AudioStreamWAV:
	var n := int(1.9 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var ph1 := 0.0
	var ph2 := 0.0
	var sopro := 0.0
	for k in n:
		var t := float(k) / RATE
		var f := 760.0
		if t < 0.14:
			f = lerpf(660.0, 760.0, t / 0.14)
		var env: float
		if t < 0.10:
			env = t / 0.10
		elif t < 1.30:
			env = 1.0
		else:
			env = maxf(1.0 - (t - 1.30) / 0.55, 0.0)
		ph1 += TAU * f / RATE
		ph2 += TAU * f * 1.503 / RATE
		var v := sin(ph1) * 0.55 + sin(ph2) * 0.32
		# O sopro do vapor: ruído filtrado que some com a nota.
		sopro = (sopro + 0.28 * (rng.randf() * 2.0 - 1.0)) / 1.28
		v += sopro * 1.4 * clampf(1.0 - t / 0.9, 0.0, 1.0)
		s[k] = clampf(v * env * 0.30, -1.0, 1.0)
	return _wav(s, false)


## O resfolegar da locomotiva (loop de 1 s): quatro baforadas de vapor por
## volta da roda, o ronco grave da caldeira e o "tac-tac" das rodas nas juntas
## do trilho.
static func make_chuff_loop() -> AudioStreamWAV:
	var n := int(1.0 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var lp := 0.0
	var lp2 := 0.0
	var ph := 0.0
	for k in n:
		var t := float(k) / RATE
		# Baforadas: ruído com ataque rápido e queda de ~0,1 s, a cada 0,25 s.
		var tb := fmod(t, 0.25)
		var forca := 1.0 if int(t / 0.25) % 2 == 0 else 0.75
		var env := minf(tb / 0.008, 1.0) * exp(-tb / 0.07) * forca
		var w := rng.randf() * 2.0 - 1.0
		lp = (lp + 0.35 * w) / 1.35
		lp2 = (lp2 + 0.08 * w) / 1.08
		var v := (lp * 1.1 + lp2 * 1.8) * env
		# Ronco grave da caldeira.
		ph += TAU * 46.0 / RATE
		v += sin(ph) * 0.12 + sin(ph * 2.03) * 0.05
		# Tac-tac das rodas nas juntas (duas batidas por volta).
		for tj: float in [0.12, 0.2, 0.62, 0.7]:
			var dj := t - tj
			if dj >= 0.0 and dj < 0.03:
				v += sin(TAU * 900.0 * dj) * exp(-dj / 0.006) * 0.35
		s[k] = clampf(v * 0.5, -1.0, 1.0)
	return _wav(s, true)
