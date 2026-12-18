class_name Ferrovia
extends Node3D
## A estrada de ferro da Fase 2 (Caminho dos Trilhos, 1901): o trilho foi
## assentado em cima do antigo Caminho de Viamão (decisão do usuário, 07/12/2026).
## Monta o leito de brita, os dormentes e os trilhos de bitola métrica ao longo
## da trilha, a ponte de ferro (treliça) sobre o vau, a boca de túnel nas duas
## pontas (é de lá que o trem sai e para lá que ele volta) e a sucata a vapor
## largada na beira da linha.
##
## A linha (`pts`/`cum`) é a trilha inteira mais um trecho reto de `EXT` metros
## além de cada ponta: o trem nasce e some dentro dos túneis.

const EXT := 85.0            # trecho reto além de cada ponta da trilha
const TUNEL := 45.0          # do fim da linha até a boca do túnel
const BITOLA := 1.42         # a bitola do trem modelado no Blender (as rodas a ±0,71 m); era 1,0 (métrica)
const LEITO_Y := 0.12        # topo da brita acima do chão
const DORMENTE_PASSO := 0.7
const CHUNK := 40            # pontos da linha por pedaço de malha
const PONTE_FOLGA := 1.8     # a ponte começa onde o chão passa desta altura sobre a água

const BRITA := Color(0.34, 0.33, 0.32)
const BRITA_ESCURA := Color(0.25, 0.24, 0.23)
const DORMENTE := Color(0.27, 0.19, 0.13)
const TRILHO := Color(0.22, 0.2, 0.19)
const TRILHO_TOPO := Color(0.52, 0.52, 0.53)
const FERRO := Color(0.2, 0.21, 0.23)
const PEDRA := Color(0.42, 0.4, 0.37)
const PEDRA_ESCURA := Color(0.36, 0.35, 0.32)
const FERRUGEM := Color(0.45, 0.22, 0.1)
const FERRUGEM_ESCURA := Color(0.28, 0.14, 0.07)
const LATAO := Color(0.66, 0.5, 0.22)

# Modelos do Blender (feitos pelo GPT, Etapa 39). Sem eles, ficam as peças por código.
const M_TUNEL := "cenario/tunel_boca"
const M_PONTE := "cenario/ponte_ferro"
const M_SUCATA := "cenario/sucata_vapor"
const M_ENGRENAGEM := "objetos/engrenagem_latao"
## Escalas dos modelos para a bitola de 1,42 m e para o trem de 11 m caberem.
const TUNEL_ESC := 1.35      # vão de 3,0 x 4,2 m no Blender vira 4,1 x 5,6 m
const PONTE_ESC_X := 1.35    # a bitola do modelo (1,06 m) vira 1,42 m
const PONTE_ESC_Y := 1.7     # a treliça sobe 4,2 m acima dos trilhos (o trem passa por dentro)
const PONTE_VAO := 11.86     # comprimento de um módulo da ponte no Blender (a treliça)
const PONTE_TRILHO_Z := 2.01 # altura do topo dos trilhos no modelo da ponte

var world: WorldGen
## A linha do trem: pontos (altura do topo do trilho) e distância acumulada.
var pts := PackedVector3Array()
var cum := PackedFloat32Array()
## Trecho da ponte na linha (índices); -1 quando a fase não tem vau.
var ponte_ini := -1
var ponte_fim := -1
## Onde fica a sucata (para os testes e para as capturas).
var sucata_pos := PackedVector3Array()

var _body: StaticBody3D


# ---------------------------------------------------------------- linha

## Monta a linha a partir da trilha. Chamar antes do terreno e da vegetação:
## abre o leito nos trechos além das pontas (tira a mata de cima).
static func linha_de(w: WorldGen) -> Dictionary:
	var raw := PackedVector3Array()
	var n := w.trail.size()
	var d0 := -w.trail_direction(0)
	var d1 := w.trail_direction(n - 1)
	var passos := int(EXT / 2.0)
	for q in range(passos, 0, -1):
		raw.append(w.trail[0] + d0 * (q * 2.0))
	for k in n:
		raw.append(w.trail[k])
	for q in range(1, passos + 1):
		raw.append(w.trail[n - 1] + d1 * (q * 2.0))
	# O leito à vista: sem os trechos de dentro dos túneis (lá o chão fica como está).
	var dentro := int((EXT - TUNEL) / 2.0)
	var fora := raw.slice(dentro, raw.size() - dentro)
	return {"raw": raw, "fora": fora, "trail_off": passos}


func montar(w: WorldGen, mat: Material) -> void:
	world = w
	_body = StaticBody3D.new()
	add_child(_body)
	var info := linha_de(w)
	var raw: PackedVector3Array = info["raw"]
	# Altura: o chão debaixo, suavizado (a brita não acompanha cada calombo).
	var hs := PackedFloat32Array()
	hs.resize(raw.size())
	for i in raw.size():
		var x := clampf(raw[i].x, -WorldGen.HALF_X + 1.0, WorldGen.HALF_X - 1.0)
		var z := clampf(raw[i].z, -WorldGen.HALF_Z + 1.0, WorldGen.HALF_Z - 1.0)
		hs[i] = w.height_at(x, z)
	var sm := hs.duplicate()
	for i in raw.size():
		var acc := 0.0
		var cnt := 0
		for o in range(-2, 3):
			acc += hs[clampi(i + o, 0, raw.size() - 1)]
			cnt += 1
		sm[i] = maxf(acc / cnt, hs[i] - 0.08)
	_achar_ponte(raw, sm, w.water_level)
	if ponte_ini >= 0:
		var a := sm[ponte_ini]
		var b := sm[ponte_fim]
		for i in range(ponte_ini, ponte_fim + 1):
			var f := float(i - ponte_ini) / float(ponte_fim - ponte_ini)
			sm[i] = maxf(lerpf(a, b, f), w.water_level + PONTE_FOLGA)
	pts.resize(raw.size())
	cum.resize(raw.size())
	var acc_d := 0.0
	for i in raw.size():
		pts[i] = Vector3(raw[i].x, sm[i] + LEITO_Y + 0.2, raw[i].z)
		if i > 0:
			acc_d += Vector2(raw[i].x - raw[i - 1].x, raw[i].z - raw[i - 1].z).length()
		cum[i] = acc_d
	# Dentro dos túneis a linha segue reta na altura da boca (o trem entra no
	# morro, não sobe a encosta por cima).
	var y_sul := ponto(boca(true)).y
	var y_norte := ponto(boca(false)).y
	for i in pts.size():
		if cum[i] < boca(true):
			pts[i].y = y_sul
		elif cum[i] > boca(false):
			pts[i].y = y_norte
	_malha_da_linha(mat)
	if ponte_ini >= 0:
		_ponte(mat)
	_tunel(boca(true), mat)
	_tunel(boca(false), mat)


## A ponte: onde a linha desce perto da água, ela passa por cima, de um barranco
## seco (PONTE_FOLGA acima da água) ao outro.
func _achar_ponte(raw: PackedVector3Array, hs: PackedFloat32Array, agua: float) -> void:
	var baixo := -1
	for i in raw.size():
		if hs[i] < agua + 0.4:
			baixo = i
			break
	if baixo < 0:
		return
	var a := baixo
	while a > 0 and hs[a] < agua + PONTE_FOLGA and baixo - a < 60:
		a -= 1
	var b := baixo
	while b < raw.size() - 1 and (hs[b] < agua + PONTE_FOLGA or b - baixo < 4) and b - baixo < 90:
		b += 1
	ponte_ini = a
	ponte_fim = b


func total() -> float:
	return cum[cum.size() - 1]


## A distância na linha onde fica a boca do túnel (sul ou norte).
func boca(sul: bool) -> float:
	return EXT - TUNEL if sul else total() - (EXT - TUNEL)


## Ponto da linha (topo do trilho) a uma distância s.
func ponto(s: float) -> Vector3:
	s = clampf(s, 0.0, total())
	var lo := 0
	var hi := cum.size() - 1
	while hi - lo > 1:
		var mid := (lo + hi) >> 1
		if cum[mid] < s:
			lo = mid
		else:
			hi = mid
	var seg := cum[hi] - cum[lo]
	var f := 0.0 if seg < 0.0001 else (s - cum[lo]) / seg
	return pts[lo].lerp(pts[hi], f)


## Direção da linha (no plano) a uma distância s, no sentido de s crescente.
func direcao(s: float) -> Vector3:
	var d := ponto(s + 2.0) - ponto(s - 2.0)
	d.y = 0.0
	return d.normalized() if d.length() > 0.001 else Vector3.FORWARD


## Distância na linha do ponto mais perto de p (busca em volta de um palpite).
func s_perto(p: Vector3, palpite: int = -1) -> Dictionary:
	var ini := 0
	var fim := pts.size() - 1
	if palpite >= 0:
		ini = maxi(palpite - 40, 0)
		fim = mini(palpite + 40, pts.size() - 1)
	var best := ini
	var bd := INF
	for i in range(ini, fim + 1):
		var d := Vector2(pts[i].x - p.x, pts[i].z - p.z).length_squared()
		if d < bd:
			bd = d
			best = i
	return {"i": best, "s": cum[best], "dist": sqrt(bd)}


## Distância na linha que corresponde a um ponto da trilha (índice k).
func s_da_trilha(k: int) -> float:
	return cum[clampi(k + int(EXT / 2.0), 0, cum.size() - 1)]


static func base_ao_longo(d: Vector3) -> Basis:
	var z := d.normalized()
	var x := Vector3.UP.cross(z)
	if x.length() < 0.001:
		x = Vector3.RIGHT
	x = x.normalized()
	return Basis(x, z.cross(x), z)


# ---------------------------------------------------------------- malha

func _malha_da_linha(mat: Material) -> void:
	var n := pts.size()
	var i0 := 0
	while i0 < n - 1:
		var i1 := mini(i0 + CHUNK, n - 1)
		var b := MeshBuf.new()
		_leito(b, i0, i1)
		_dormentes(b, cum[i0], cum[i1])
		_trilhos(b, i0, i1)
		var mi := MeshInstance3D.new()
		mi.mesh = b.to_mesh(mat)
		mi.visibility_range_end = 700.0
		mi.visibility_range_end_margin = 60.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		add_child(mi)
		i0 = i1


func _lado(i: int) -> Vector3:
	var a := pts[clampi(i - 1, 0, pts.size() - 1)]
	var b := pts[clampi(i + 1, 0, pts.size() - 1)]
	var d := b - a
	d.y = 0.0
	d = d.normalized()
	return Vector3(-d.z, 0.0, d.x)


## Esse ponto da linha está dentro de um túnel? (lá não tem brita nem trilho à vista)
func _no_tunel(i: int) -> bool:
	return cum[i] < boca(true) - 1.0 or cum[i] > boca(false) + 1.0


## A ponte usa o modelo do Blender (módulos de treliça) em vez da treliça por código?
func _ponte_de_modelo() -> bool:
	return ponte_ini >= 0 and Modelos.tem(M_PONTE)


func _na_ponte(i: int) -> bool:
	return ponte_ini >= 0 and i > ponte_ini and i < ponte_fim


## Brita: um aterro de seção trapezoidal (fora da ponte).
func _leito(b: MeshBuf, i0: int, i1: int) -> void:
	var perfil := [Vector2(-2.1, -0.45), Vector2(-1.35, 0.0), Vector2(1.35, 0.0), Vector2(2.1, -0.45)]
	var cores := [BRITA_ESCURA, BRITA, BRITA, BRITA_ESCURA]
	var prev := -1
	for i in range(i0, i1 + 1):
		if _na_ponte(i) or _no_tunel(i):
			prev = -1
			continue
		var lado := _lado(i)
		var topo := pts[i] - Vector3(0, 0.2, 0)
		var base := b.v.size()
		for q in perfil.size():
			var pf: Vector2 = perfil[q]
			var nor := Vector3.UP
			if q == 0:
				nor = (Vector3.UP - lado * 0.6).normalized()
			elif q == 3:
				nor = (Vector3.UP + lado * 0.6).normalized()
			b.add(topo + lado * pf.x + Vector3(0, pf.y, 0), nor, cores[q], Vector2(pf.x, cum[i] * 0.2))
		if prev >= 0:
			for q in perfil.size() - 1:
				var a := prev + q
				var c := base + q
				b.tri(a, c + 1, a + 1)
				b.tri(a, c, c + 1)
		prev = base


func _dormentes(b: MeshBuf, s0: float, s1: float) -> void:
	s0 = maxf(s0, boca(true) - 1.0)
	s1 = minf(s1, boca(false) + 1.0)
	var s := ceilf(s0 / DORMENTE_PASSO) * DORMENTE_PASSO
	while s < s1:
		if _ponte_de_modelo() and s > cum[ponte_ini] and s < cum[ponte_fim]:
			s += DORMENTE_PASSO   # a ponte do Blender já traz os seus dormentes e trilhos
			continue
		var p := ponto(s)
		var d := direcao(s)
		var bs := base_ao_longo(d)
		var tom := 0.85 + 0.15 * sin(s * 12.9898)
		Props.box(b, p - Vector3(0, 0.12, 0), Vector3(1.0, 0.06, 0.11), DORMENTE * tom, bs)
		s += DORMENTE_PASSO


func _trilhos(b: MeshBuf, i0: int, i1: int) -> void:
	for i in range(i0, i1):
		if _no_tunel(i) or _no_tunel(i + 1):
			continue
		if _ponte_de_modelo() and i >= ponte_ini and i + 1 <= ponte_fim:
			continue
		var a := pts[i]
		var c := pts[i + 1]
		var d := c - a
		var ln := d.length()
		if ln < 0.01:
			continue
		var bs := base_ao_longo(d)
		var meio := (a + c) * 0.5
		for sd in [-1.0, 1.0]:
			var off: Vector3 = bs.x * (BITOLA * 0.5 * sd)
			Props.box(b, meio + off - Vector3(0, 0.04, 0), Vector3(0.045, 0.05, ln * 0.5 + 0.02), TRILHO, bs)
			Props.box(b, meio + off + Vector3(0, 0.015, 0), Vector3(0.035, 0.015, ln * 0.5 + 0.02), TRILHO_TOPO, bs)


# ---------------------------------------------------------------- ponte

## Ponte de treliça de ferro (engenharia belga, como a da Paranaguá–Curitiba):
## duas vigas de treliça dos lados, travessas por cima, pilares de pedra e um
## tabuleiro de tábuas onde dá para andar.
func _ponte(mat: Material) -> void:
	var b := MeshBuf.new()
	var s0 := cum[ponte_ini]
	var s1 := cum[ponte_fim]
	var meia := 2.15
	var alto := 5.2
	var modelo := _ponte_de_modelo()
	# Tabuleiro (com colisão: dá para atravessar a pé).
	var s := s0
	while s < s1:
		var sn := minf(s + 3.0, s1)
		var a := ponto(s)
		var c := ponto(sn)
		var d := c - a
		var bs := base_ao_longo(d)
		var meio := (a + c) * 0.5 - Vector3(0, 0.27, 0)
		var half := Vector3(meia - 0.1, 0.08, d.length() * 0.5 + 0.05)
		if not modelo:   # com o modelo, só a colisão: o tabuleiro vem do Blender
			Props.box(b, meio, half, DORMENTE, bs)
			Props.box(b, meio - Vector3(0, 0.3, 0), Vector3(meia, 0.22, half.z), FERRO, bs)
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = half * 2.0
		cs.shape = sh
		cs.transform = Transform3D(bs, meio)
		_body.add_child(cs)
		s = sn
	# As duas treliças: banzo de baixo, banzo de cima, montantes e diagonais.
	var passo := 4.0
	var nseg := maxi(int(round((s1 - s0) / passo)), 1)
	passo = (s1 - s0) / nseg
	if modelo:
		_ponte_modulos(s0, s1)
	for sd in ([] if modelo else [-1.0, 1.0]):
		var prev_b := Vector3.ZERO
		var prev_t := Vector3.ZERO
		for q in nseg + 1:
			var sq := s0 + q * passo
			var p := ponto(sq) - Vector3(0, 0.3, 0)
			var lado := base_ao_longo(direcao(sq)).x
			var pb: Vector3 = p + lado * (meia * sd)
			var pt: Vector3 = pb + Vector3(0, alto, 0)
			_viga(b, pb, pt, 0.11, FERRO)
			if q > 0:
				_viga(b, prev_b, pb, 0.14, FERRO)
				_viga(b, prev_t, pt, 0.14, FERRO)
				if q % 2 == 1:
					_viga(b, prev_b, pt, 0.08, FERRO)
				else:
					_viga(b, prev_t, pb, 0.08, FERRO)
				# Rebites de latão nos nós de cima.
				Props.box(b, pt, Vector3(0.17, 0.17, 0.17), LATAO * 0.7, Basis())
			prev_b = pb
			prev_t = pt
	# Travessas por cima (o trem passa por dentro da treliça).
	for q in (0 if modelo else nseg + 1):
		var sq := s0 + q * passo
		var p := ponto(sq) - Vector3(0, 0.3, 0)
		var lado := base_ao_longo(direcao(sq)).x
		_viga(b, p - lado * meia + Vector3(0, alto, 0), p + lado * meia + Vector3(0, alto, 0), 0.09, FERRO)
	# Pilares de pedra nas pontas e no meio, descendo até o leito.
	for f in [0.0, 0.5, 1.0]:
		var sq := lerpf(s0, s1, f)
		var p := ponto(sq)
		var chao := world.height_at(p.x, p.z)
		var topo := p.y - 0.85
		if topo - chao < 0.3:
			continue
		var bs := base_ao_longo(direcao(sq))
		var meio := Vector3(p.x, (topo + chao - 1.0) * 0.5, p.z)
		Props.box(b, meio, Vector3(meia + 0.5, (topo - chao + 1.0) * 0.5, 0.9), PEDRA if f != 0.5 else PEDRA_ESCURA, bs)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(mat)
	add_child(mi)


## A ponte do Blender, em módulos de treliça ao longo da linha (a linha é reta entre as pontas da ponte).
func _ponte_modulos(s0: float, s1: float) -> void:
	var n := maxi(int(round((s1 - s0) / PONTE_VAO)), 1)
	var passo := (s1 - s0) / n
	for q in n:
		var a := ponto(s0 + q * passo)
		var c := ponto(s0 + (q + 1) * passo)
		var d := c - a
		var bs := base_ao_longo(d)
		var base := Basis(bs.x * PONTE_ESC_X, bs.y * PONTE_ESC_Y, bs.z * (d.length() / PONTE_VAO))
		var mod := Modelos.criar(M_PONTE)
		if mod == null:
			return
		add_child(mod)
		mod.transform = Transform3D(base, (a + c) * 0.5 - bs.y * (PONTE_TRILHO_Z * PONTE_ESC_Y))


func _viga(b: MeshBuf, a: Vector3, c: Vector3, r: float, col: Color) -> void:
	var d := c - a
	if d.length() < 0.01:
		return
	Props.box(b, (a + c) * 0.5, Vector3(r, r, d.length() * 0.5 + r), col, base_ao_longo(d))


# ---------------------------------------------------------------- túneis

## Boca de túnel de pedra numa coxilha: o trem sai dela e volta para ela.
## O morro cobre o túnel inteiro até o fim da linha.
func _tunel(s_boca: float, mat: Material) -> void:
	var sul := s_boca < total() * 0.5
	var p := ponto(s_boca)
	var fora := direcao(s_boca) * (-1.0 if sul else 1.0)   # para dentro do túnel
	var bs := base_ao_longo(fora)
	var b := MeshBuf.new()
	var chao := p.y - 0.45
	# Fachada de pedra com o vão escuro: o modelo do Blender (a frente olha para fora do túnel), ou a de código.
	var fachada := Modelos.criar(M_TUNEL)
	if fachada != null:
		add_child(fachada)
		fachada.transform = Transform3D(bs.scaled_local(Vector3.ONE * TUNEL_ESC), p - Vector3(0, 0.25, 0))
	else:
		for sd in [-1.0, 1.0]:
			Props.box(b, p + bs.x * (3.4 * sd) + Vector3(0, 3.6 - (p.y - chao), 0.0), Vector3(1.6, 4.2, 0.8), PEDRA, bs)
		Props.box(b, p + Vector3(0, 6.6 - (p.y - chao), 0) , Vector3(5.0, 1.3, 0.8), PEDRA, bs)
		Props.box(b, p + Vector3(0, 7.95 - (p.y - chao), 0), Vector3(5.4, 0.15, 0.9), PEDRA_ESCURA, bs)
	# O túnel por dentro: escuro, até o fim da linha.
	var fundo := EXT - TUNEL + 4.0
	var dentro := p + fora * (fundo * 0.5)
	Props.box(b, dentro + Vector3(0, 2.6, 0), Vector3(1.9, 2.75, fundo * 0.5), Color(0.02, 0.02, 0.02), bs)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(mat)
	add_child(mi)
	# O morro por cima (cor de campo).
	var mb := MeshBuf.new()
	Props.ell(mb, p + fora * (fundo * 0.6 + 1.0) + Vector3(0, 1.0, 0), Vector3(15.0, 10.5, fundo * 0.6), Color(0.34, 0.38, 0.22), bs, 9, 16)
	var morro := MeshInstance3D.new()
	morro.mesh = mb.to_mesh(mat)
	add_child(morro)
	# Colisão: o jogador não entra no túnel.
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(8.0, 9.0, fundo)
	cs.shape = sh
	cs.transform = Transform3D(bs, dentro + Vector3(0, 3.0, 0))
	_body.add_child(cs)


# ---------------------------------------------------------------- sucata

## Sucata a vapor largada na beira da linha: caldeiras velhas, rodas, pilhas de
## trilho, um vagão tombado, engrenagens. Longe dos pousos, das tocas e do vau.
func espalhar_sucata(quantas: int, seed_value: int, mat: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var tentativas := 0
	var tipos := ["caldeira", "rodas", "trilhos", "vagao", "engrenagem"]
	while sucata_pos.size() < quantas and tentativas < quantas * 30:
		tentativas += 1
		var s := rng.randf_range(EXT + 40.0, total() - EXT - 40.0)
		var lado := 1.0 if rng.randf() < 0.5 else -1.0
		var p := ponto(s)
		var d := direcao(s)
		var c := p + Vector3(-d.z, 0, d.x) * lado * rng.randf_range(6.5, 15.0)
		if not world.in_bounds(c.x, c.z, 20.0):
			continue
		c.y = world.height_at(c.x, c.z)
		if c.y < world.water_level + 0.8:
			continue
		if world.normal_at(c.x, c.z).y < 0.9:
			continue
		if _perto_de(c, world.pouso_points, 26.0) or _perto_de(c, world.site_points, 40.0) \
				or _perto_de(c, world.site_gate, 18.0) or _perto_de(c, sucata_pos, 45.0):
			continue
		if ponte_ini >= 0 and absf(s - (cum[ponte_ini] + cum[ponte_fim]) * 0.5) < 50.0:
			continue
		var tipo: String = tipos[sucata_pos.size() % tipos.size()]
		var no := _sucata(tipo, rng.randi(), mat)
		add_child(no)
		no.global_position = c - Vector3(0, 0.08, 0)
		no.rotation.y = rng.randf() * TAU
		sucata_pos.append(c)


func _perto_de(c: Vector3, lista: PackedVector3Array, r: float) -> bool:
	for q in lista:
		if Vector2(q.x - c.x, q.z - c.z).length() < r:
			return true
	return false


func _sucata(tipo: String, sd: int, mat: Material) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var b := MeshBuf.new()
	var raio := 1.0
	var ferr := FERRUGEM.lerp(FERRUGEM_ESCURA, rng.randf())
	var feita := _sucata_de_modelo(tipo)
	if feita != null:
		return feita
	match tipo:
		"caldeira":
			# Caldeira deitada, meio enterrada, com a chaminé torta.
			Props.tube(b, PackedVector3Array([Vector3(0, 0.55, -1.7), Vector3(0, 0.55, 1.7)]), 0.75, ferr, 12)
			Props.ell(b, Vector3(0, 0.55, 1.7), Vector3(0.75, 0.75, 0.15), FERRUGEM_ESCURA)
			Props.tube(b, PackedVector3Array([Vector3(0, 1.1, 1.0), Vector3(0.25, 2.1, 1.25)]), 0.22, FERRUGEM_ESCURA, 8)
			for z in [-1.0, 0.0, 1.0]:
				Props.tube(b, PackedVector3Array([Vector3(0, 0.55, z - 0.05), Vector3(0, 0.55, z + 0.05)]), 0.79, LATAO * 0.55, 12)
			raio = 1.8
		"rodas":
			# Par de rodas no eixo, uma caída.
			_roda(b, Vector3(-0.55, 0.62, 0), Basis(), 0.62, ferr)
			_roda(b, Vector3(0.55, 0.62, 0), Basis(), 0.62, ferr)
			Props.tube(b, PackedVector3Array([Vector3(-0.6, 0.62, 0), Vector3(0.6, 0.62, 0)]), 0.08, FERRUGEM_ESCURA, 6)
			_roda(b, Vector3(1.9, 0.08, 0.9), Basis(Vector3.FORWARD, PI * 0.5), 0.62, FERRUGEM_ESCURA)
			raio = 1.3
		"trilhos":
			# Pilha de trilhos e dormentes velhos.
			for q in 5:
				var y := 0.08 + q * 0.13
				var bs := Basis(Vector3.UP, rng.randf_range(-0.12, 0.12))
				if q % 2 == 0:
					Props.box(b, Vector3(0, y, 0), Vector3(0.9, 0.06, 0.11), DORMENTE * 0.8, bs)
					Props.box(b, Vector3(0, y, 0.6), Vector3(0.9, 0.06, 0.11), DORMENTE * 0.8, bs)
				else:
					for x in [-0.45, 0.0, 0.45]:
						Props.box(b, Vector3(x, y, 0.3), Vector3(0.05, 0.06, 2.4), ferr, bs)
			raio = 1.5
		"vagao":
			# Vagão de carga tombado de lado, sem uma parede.
			var tomb := Basis(Vector3.FORWARD, PI * 0.5 - 0.08)
			Props.box(b, Vector3(0.0, 1.2, 0), Vector3(1.2, 0.08, 3.0), FERRUGEM_ESCURA, tomb)
			Props.box(b, Vector3(-1.1, 1.15, 0), Vector3(0.08, 1.15, 3.0), Color(0.36, 0.2, 0.13), Basis())
			Props.box(b, Vector3(-0.05, 2.35, 0), Vector3(1.05, 0.08, 3.0), Color(0.33, 0.18, 0.12), Basis())
			Props.box(b, Vector3(-0.05, 1.2, 2.95), Vector3(1.05, 1.15, 0.07), Color(0.36, 0.2, 0.13), Basis())
			_roda(b, Vector3(0.95, 0.6, -2.0), Basis(Vector3.FORWARD, PI * 0.5), 0.45, ferr)
			_roda(b, Vector3(0.95, 0.6, 2.0), Basis(Vector3.FORWARD, PI * 0.5), 0.45, ferr)
			raio = 3.2
		_:
			# Engrenagem grande encostada numa pedra.
			var bs := Basis(Vector3.RIGHT, -0.35)
			_roda(b, Vector3(0, 0.95, 0), bs, 0.9, ferr)
			for q in 14:
				var a := TAU * q / 14.0
				var off := bs * Vector3(0, cos(a) * 1.02, sin(a) * 1.02)
				Props.box(b, Vector3(0, 0.95, 0) + off, Vector3(0.09, 0.13, 0.13), ferr, bs * Basis(Vector3.RIGHT, a))
			Props.ell(b, Vector3(0, 0.25, 0.65), Vector3(0.7, 0.45, 0.55), PEDRA_ESCURA)
			raio = 1.1
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(mat)
	mi.visibility_range_end = 260.0
	root.add_child(mi)
	# Colisão simples: um cilindro do tamanho da peça.
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = raio * 0.8
	sh.height = 1.6
	cs.shape = sh
	cs.position = Vector3(0, 0.8, 0)
	body.add_child(cs)
	root.add_child(body)
	return root


## A caldeira e a engrenagem da sucata vêm do Blender; os outros tipos continuam por código.
func _sucata_de_modelo(tipo: String) -> Node3D:
	var nome := ""
	var esc := 1.0
	var raio := 1.8
	match tipo:
		"caldeira":
			nome = M_SUCATA
			esc = 1.4
		"engrenagem":
			nome = M_ENGRENAGEM
			esc = 3.0
			raio = 1.1
		_:
			return null
	var mod := Modelos.criar(nome)
	if mod == null:
		return null
	mod.scale = Vector3.ONE * esc
	var root := Node3D.new()
	root.add_child(mod)
	# Colisão simples: um cilindro do tamanho da peça.
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = raio * 0.8
	sh.height = 1.6
	cs.shape = sh
	cs.position = Vector3(0, 0.8, 0)
	body.add_child(cs)
	root.add_child(body)
	return root


## Roda de ferro (disco com aro) no plano YZ da base dada.
func _roda(b: MeshBuf, c: Vector3, bs: Basis, r: float, col: Color) -> void:
	var eixo := bs.x
	Props.tube(b, PackedVector3Array([c - eixo * 0.06, c + eixo * 0.06]), r, col, 16)
	Props.tube(b, PackedVector3Array([c - eixo * 0.1, c + eixo * 0.1]), r * 0.22, col * 0.7, 8)
