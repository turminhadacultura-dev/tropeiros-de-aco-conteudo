extends Chefe
## Fases 5–10. Cada arena define a sequência, a área anunciada e a reação
## que abre uma oportunidade. Um acerto consome uma única oportunidade.
var alvos: Array[MeshInstance3D] = []
var _inativo: Material
var arena := preload("res://scripts/pecas_arena.gd").new()
var _especial_cd := 0.0
var _isca := Vector3.ZERO
var _distracao := 0.0
var _madrinha := false
var _luz_ato := 0


func montar_arena(fase: int) -> void:
	get_parent().add_child(arena)
	arena.montar(fase, centro, rumo, world)


func avisos_visiveis(ativos: bool) -> void:
	_perigo.albedo_color.a = 0.5 if ativos else 0.0


func _ruido() -> int:
	if player.crouching or player.velocity.slide(Vector3.UP).length() < 0.25:
		return 0
	var baixo: bool = bolsa != null and bolsa.dados.equipado.get("calçado") == "alpargatas"
	return (3 if player.is_running() else 2) - int(baixo)


func dica_arena() -> String:
	match arena.fase:
		5: return ("Cheia" if _cheia() else "Vazante") + " · solte as toras [Q] ou [E]."
		6: return "Ruído · %s   |   Distraia com pedras [E]." % ["silêncio", "baixo", "médio", "alto"][_ruido()]
		7: return "Reflita a luz na turbina [E]!" if ato == 3 else "Gire um espelho [E] no mergulho ou com o Corvo preso."
		9: return "Acenda o fogo [E]. Atraia a investida ao círculo quente."
	return ""


func _cheia() -> bool:
	return fmod(_relogio, 12.0) < 6.0


func _pode_usar(i: int) -> bool:
	if i < 0 or _especial_cd > 0 or estado not in ["rondando","aviso","travado"]:
		return false
	match arena.fase:
		7: return (estado == "aviso" and ataque in (["mergulho","turbina"] if ato == 3 else ["mergulho"])) or (estado == "travado" and _luz_ato != pontos_restantes())
		9: return true
	return estado != "travado"


func foco(_cam: Vector3, _fwd: Vector3) -> String:
	var i := arena.perto(player.global_position, 2.7)
	if not _pode_usar(i):
		return ""
	match arena.fase:
		5: return "[E] Cortar amarra"
		6: return "[E] Jogar pedra para o outro lado"
		7: return "[E] Virar o espelho para a asa"
		8: return "[E] Cortar o sinal · " + arena.rotulos[i].text
		9: return "[E] Acender com a lenha do chão"
	return ""


func interagir() -> void:
	var i := arena.perto(player.global_position, 2.7)
	if _pode_usar(i):
		_usar_peca(i)


func golpe_cenario(pos: Vector3, frente: Vector3) -> bool:
	if arena.fase != 5:
		return false
	var i := arena.perto(pos, 2.5, frente)
	return _pode_usar(i) and _usar_peca(i)


func _usar_peca(i: int) -> bool:
	var p := arena.pecas[i].global_position
	match arena.fase:
		5:
			var tora := arena.pecas[i]
			arena.usados[i] = true
			arena.rotulos[i].hide()
			var t := tora.create_tween()
			t.tween_property(tora, "global_position", _corpos()[0].global_position, 0.7)
			t.tween_callback(tora.hide)
			_travar()
			_t += 2.0 if _cheia() else 0.0
		6:
			_isca = centro * 2.0 - p
			_distracao = 5.0
			_especial_cd = 6.0
			if estado == "aviso" and ataque != "vigia":
				_preparar(_isca)
				_chamada.global_position = _destino + Vector3.UP * 2.6
			_dizer("guarda")
		7:
			_luz_ato = pontos_restantes()
			if estado != "travado":
				_destino = _chao(centro)
				if ataque == "turbina":
					_corpos()[0].global_position = _destino + Vector3.UP * 1.2
				else:
					_abre(false)
				_travar()
			if ato == 2:
				var outro := (i + 1) % 3
				arena.refletir(i, arena.pecas[outro].global_position + Vector3.UP*1.35)
				arena.refletir(outro, _corpos()[0].global_position)
			else:
				arena.refletir(i, _corpos()[0].global_position)
			_t += 3.0
			if bolsa and bolsa.contar("arreio") > 0:
				_t += 2.0
			_especial_cd = 1.5
		8:
			_cortar_sinal(i)
		9:
			arena.gastar(i)
			arena.acender(p)
	return true


func _cortar_sinal(_i: int) -> void:
	pass


func ferramenta(id: String, alcance: float) -> bool:
	if arena.fase == 9 and id == "pederneira" and bolsa and not arena.quente(player.global_position) and bolsa.remover("lenha"):
		arena.acender(_chao(player.global_position))
		return true
	var i := arena.perto(player.global_position, alcance, player.forward())
	if not _pode_usar(i):
		return false
	if arena.fase == 8 and id == "garra":
		var alvo := arena.pecas[i].global_position
		var dir := (alvo - player.global_position).slide(Vector3.UP)
		player.velocity = dir.limit_length(10.0) * 1.6 + Vector3.UP * 3.0
		return _usar_peca(i)
	if arena.fase == 5 and id in ["caco", "laco"]:
		return _usar_peca(i)
	if arena.fase == 7 and id == "caco" and _usar_peca(i):
		_t += 1.5
		return true
	return false


func _atividade(delta: float) -> void:
	if not arena.visible:
		arena.show()
	_especial_cd = maxf(0, _especial_cd - delta)
	_distracao = maxf(0, _distracao - delta)
	match arena.fase:
		5:
			if ia and not _madrinha and bolsa and bolsa.contar("madrinha") > 0 and _relogio > 3 and estado == "rondando":
				_madrinha = true
				for i in 3:
					if not arena.usados.has(i):
						_usar_peca(i)
						break

var _ordem: Array[String] = []
var _passo := 0
var _antecipou := false
var _resposta := ""
const ATAQUES_DE_CORTE := ["correnteza", "chicote", "luz", "plumas", "turbina", "linha", "nevasca", "fissura", "espelho"]
var _relogio := 0.0
var _mirado: MeshInstance3D
var _origem := Vector3.ZERO
var _destino := Vector3.ZERO
var _largura := 0.0
var _zona := MeshInstance3D.new()
var _chamada := Label3D.new()
var _perigo := Chefe.mat_aviso()
var _seguro := Chefe.mat_aviso()


func configurar(pontos: Array[MeshInstance3D], apagado: Material, ordem: Array[String]) -> void:
	alvos = pontos
	_inativo = apagado
	_ordem = ordem
	_seguro.albedo_color = Color(0.2, 1.0, 0.52, 0.48)
	_zona.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_zona)
	_chamada.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_chamada.no_depth_test = true
	_chamada.font_size = 32
	_chamada.outline_size = 9
	add_child(_chamada)
	recolher()


func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z), p.z)


func _olhar(no: Node3D, p: Vector3) -> void:
	var alvo := Vector3(p.x, no.global_position.y, p.z)
	if no.global_position.distance_squared_to(alvo) > 0.001:
		no.look_at(alvo, Vector3.UP)


func recolher() -> void:
	arena.hide()
	_distracao = 0.0
	global_position = _chao(centro)
	estado = "guarda"
	ataque = ""
	_passo = 0
	_t = 1.8
	_relogio = 0.0
	_retorno = 0.0
	_mirado = null
	_zona.hide()
	_chamada.hide()
	_expor(false)
	_rondar()


func _process(delta: float) -> void:
	if pausado or estado in ["guarda", "vencido"] or not is_instance_valid(player):
		return
	if get_parent() is Combate and (get_parent() as Combate).estado == "fora":
		return
	_atividade(delta)
	_descontar_recargas(delta)
	_relogio += delta
	_t -= delta
	match estado:
		"rondando":
			_rondar()
			if ia and _t <= 0 and recarga[_ordem[_passo]] <= 0:
				var proximo := _ordem[_passo]
				_passo = (_passo + 1) % _ordem.size()
				var alvo := _prever(proximo, player.global_position, player.velocity)
				forcar(proximo, alvo)
				_antecipou = alvo.distance_squared_to(player.global_position) > 0.04
		"aviso":
			if ataque in ["mergulho", "investida_gelo"]:
				_avancar(delta)
			if _t <= 0:
				_zona.hide()
				var atingiu := _atingiu()
				if atingiu:
					var dir := (player.global_position - _origem).slide(Vector3.UP).normalized()
					acertou.emit(ataque, dir * 4.0)
				if _abre(atingiu):
					_travar(atingiu)
				else:
					_retomar()
		"travado":
			if _t <= 0:
				_retomar()


## Só antecipa ataques secundários depois que o jogador acertou um ponto.
## A mira congela ao anunciar. Inverter o passo engana o adversário.
func _prever(a: String, pos: Vector3, velocidade: Vector3) -> Vector3:
	if a not in ATAQUES_DE_CORTE or pontos_restantes() == alvos.size():
		return pos
	return pos + (velocidade.slide(Vector3.UP) * 0.45).limit_length(2.5)


func leitura_luta() -> String:
	if estado == "travado":
		return _contagem(_resposta + "  [Q]")
	if estado == "aviso" and _antecipou:
		return _contagem("Mude de direção")
	return super()


func forcar(a: String, alvo: Vector3) -> void:
	if a == "travado":
		_travar()
		return
	if a == "vitoria":
		derrotar()
		return
	if not recarga.has(a):
		return
	_antecipou = false
	ataque = a
	estado = "aviso"
	_t = _ataque(a, "aviso", 1.5)
	recarga[a] = _ataque(a, "recarga", 5.0)
	_zona.material_override = _perigo
	_preparar(_chao(alvo))
	_chamada.text = dados.ataques[a].nome
	_chamada.modulate = Color("ffb593")
	_chamada.global_position = _destino + Vector3.UP * 2.6
	_chamada.show()


# O mesmo segmento orienta o aviso e a verificação de impacto.
func _marcar(de: Vector3, ate: Vector3, largura: float) -> void:
	_origem = _chao(de)
	_destino = _chao(ate)
	_largura = largura
	var eixo := (_destino - _origem).slide(Vector3.UP)
	if eixo.length_squared() < 0.001:
		var disco := CylinderMesh.new()
		disco.top_radius = largura
		disco.bottom_radius = largura
		disco.height = 0.04
		_zona.mesh = disco
	else:
		var faixa := BoxMesh.new()
		faixa.size = Vector3(largura * 2, 0.04, eixo.length())
		_zona.mesh = faixa
		_zona.rotation.y = atan2(eixo.x, eixo.z)
	_zona.global_position = (_origem + _destino) * 0.5 + Vector3.UP * 0.1
	_zona.show()


func _atingiu() -> bool:
	var eixo := (_destino - _origem).slide(Vector3.UP)
	var d := (player.global_position - _origem).slide(Vector3.UP)
	if eixo.length_squared() < 0.001:
		return d.length() < _largura
	var t := d.dot(eixo) / eixo.length_squared()
	return t >= 0 and t <= 1 and (d - eixo * t).length() < _largura


func _janela(_atingiu_jogador: bool) -> float:
	_resposta = "Acerte o ponto fraco"
	return 6.0


func _travar(atingiu := false) -> void:
	_zona.hide()
	estado = "travado"
	_t = _janela(atingiu)
	_expor(true)
	_chamada.text = "Golpeie agora [Q]"
	_chamada.modulate = Color("ffdb69")
	var menor := INF
	for ponto in alvos:
		var distancia := ponto.global_position.distance_squared_to(player.global_position)
		if ponto.visible and ponto.material_override != _inativo and distancia < menor:
			menor = distancia
			_chamada.global_position = ponto.global_position + Vector3.UP * 1.15
	_chamada.show()
	travou.emit(-1)
	_dizer("travado")


# A marca do golpe continua fixa. O corpo percorre a distância antes do impacto.
var _retorno := 0.0

func _avancar(delta: float) -> void:
	var ator := _corpos()[0]
	var fim := _destino
	if ataque == "mergulho":
		fim.y += 1.2
	var restante := maxf(0.0, _t)
	var antes := minf(.72, restante + delta)
	if restante >= .72 or antes <= 0:
		return
	var passo := 1.0 - restante / antes
	_olhar(ator, fim)
	ator.global_position = ator.global_position.lerp(fim, passo)
	if ataque == "investida_gelo":
		ator.global_position = _chao(ator.global_position)


func _voltar_a_ronda(alvo: Vector3) -> Vector3:
	if _retorno <= _relogio:
		return alvo
	var peso := smoothstep(0.0, .85, _relogio - _retorno + .85)
	return _pouso.lerp(alvo, peso)


var _pouso := Vector3.ZERO

func _retomar() -> void:
	if ataque in ["mergulho", "investida_gelo"]:
		_pouso = _corpos()[0].global_position
		_retorno = _relogio + .85
	estado = "rondando"
	_t = 2.2
	ataque = ""
	_mirado = null
	_chamada.hide()
	_expor(false)


func _expor(aberto: bool) -> void:
	for i in alvos.size():
		var ponto := alvos[i]
		if ponto.material_override == _inativo:
			continue
		ponto.visible = aberto


func vulneravel() -> bool:
	return estado == "travado"


func pontos_restantes() -> int:
	var faltam := 0
	for ponto in alvos:
		if ponto.material_override != _inativo:
			faltam += 1
	return faltam


func alvo_do_golpe(p: Vector3, fwd: Vector3) -> String:
	_mirado = null
	if vulneravel():
		var menor := 2.5
		for ponto in alvos:
			if not ponto.visible or ponto.material_override == _inativo:
				continue
			var altura := ponto.global_position.y - p.y
			var d := (ponto.global_position - p).slide(Vector3.UP)
			if altura < -1.5 or altura > 4.5 or d.length() > menor:
				continue
			if d.length() > 0.55 and d.normalized().dot(fwd.slide(Vector3.UP).normalized()) < 0.35:
				continue
			_mirado = ponto
			menor = d.length()
		if _mirado != null:
			return "ponto_fraco"
	for corpo in _corpos():
		var d := corpo.global_position - p
		if corpo.visible and absf(d.y) < 2.8 and d.length() < 2.4 and d.normalized().dot(fwd) > 0.25:
			return "corpo"
	return ""


func acertar_ponto_fraco() -> int:
	if not vulneravel() or _mirado == null:
		return pontos_restantes()
	_mirado.material_override = _inativo
	_mirado.hide()
	if pontos_restantes() == 0:
		derrotar()
	else:
		_retomar()
	return pontos_restantes()


func derrotar() -> void:
	arena.hide()
	estado = "vencido"
	_zona.hide()
	_chamada.hide()
	_expor(false)
	for ponto in alvos:
		ponto.material_override = _inativo
	_finalizar()


func _rondar() -> void:
	pass

func _preparar(alvo: Vector3) -> void:
	_marcar(alvo, alvo, 3.0)

func _abre(_acertou: bool) -> bool:
	return false

func _corpos() -> Array[Node3D]:
	return []

func _finalizar() -> void:
	pass
