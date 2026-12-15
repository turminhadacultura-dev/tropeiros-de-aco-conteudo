class_name EnigmaPedrasCorrenteza
extends Node3D
## Enigma da fenda da Fase 5: repetir o chamado que acalma o redemoinho.

signal resolvido

const SEQUENCIA := [0, 2, 1, 3, 0]
const FREQUENCIAS := [392.0, 493.88, 587.33, 783.99]
const CORES := [Color(0.3, 0.75, 1.0), Color(0.45, 1.0, 0.68), Color(1.0, 0.77, 0.34), Color(0.86, 0.52, 1.0)]
const INTERVALO := 0.78
const DURACAO_LUZ := 0.38

var feito := false
var _pedras: Array[Node3D] = []
var _luzes: Array[OmniLight3D] = []
var _marcadores: Array[MeshInstance3D] = []
var _tons: Array[AudioStreamWAV] = []
var _som: AudioStreamPlayer3D
var _estado := "mostrando"
var _tempo := 0.0
var _tom_atual := -1
var _ativa := -1
var _passo_entrada := 0
var _pisca_t := 0.0


func _ready() -> void:
	for i in CORES.size():
		var pedra := Node3D.new()
		pedra.name = "PedraSinal%d" % (i + 1)
		pedra.position = Vector3(-1.72 + i * 1.15, 0.0, 0.0)
		var base := MeshInstance3D.new()
		var forma := BoxMesh.new()
		forma.size = Vector3(0.86, 0.2, 0.92)
		base.mesh = forma
		base.material_override = Rig.mat(Color(0.25, 0.31, 0.34), 0.92)
		pedra.add_child(base)
		var marca := MeshInstance3D.new()
		var disco := CylinderMesh.new()
		disco.top_radius = 0.18
		disco.bottom_radius = 0.2
		disco.height = 0.035
		marca.mesh = disco
		marca.position.y = 0.13
		var material := StandardMaterial3D.new()
		material.albedo_color = CORES[i].darkened(0.5)
		material.emission_enabled = true
		material.emission = CORES[i]
		material.emission_energy_multiplier = 0.15
		marca.material_override = material
		pedra.add_child(marca)
		var numero := Label3D.new()
		numero.text = str(i + 1)
		numero.font_size = 30
		numero.pixel_size = 0.003
		numero.position = Vector3(0, 0.24, 0.29)
		numero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		pedra.add_child(numero)
		var luz := OmniLight3D.new()
		luz.light_color = CORES[i]
		luz.light_energy = 0.0
		luz.omni_range = 2.2
		luz.position.y = 0.55
		pedra.add_child(luz)
		add_child(pedra)
		_pedras.append(pedra)
		_luzes.append(luz)
		_marcadores.append(marca)
		_tons.append(_criar_tom(float(FREQUENCIAS[i])))
	_som = AudioStreamPlayer3D.new()
	_som.bus = "Efeitos"
	_som.unit_size = 12.0
	_som.max_distance = 30.0
	_som.volume_db = -8.0
	add_child(_som)


func _process(delta: float) -> void:
	_tempo += delta
	if _estado == "mostrando":
		var passo := int(_tempo / INTERVALO)
		if passo >= SEQUENCIA.size():
			_ativar(-1)
			_estado = "entrada"
			_passo_entrada = 0
			return
		var fracao := fposmod(_tempo, INTERVALO)
		if fracao < DURACAO_LUZ:
			var indice := int(SEQUENCIA[passo])
			_ativar(indice)
			if _tom_atual != passo:
				_tocar_tom(indice)
				_tom_atual = passo
		else:
			_ativar(-1)
	elif _estado == "erro" and _tempo >= 0.9:
		_mostrar_sequencia()
	elif _estado == "entrada" and _pisca_t > 0.0:
		_pisca_t = maxf(_pisca_t - delta, 0.0)
		if _pisca_t == 0.0:
			_ativar(-1)


func tocar(i: int) -> void:
	if feito or _estado != "entrada" or i < 0 or i >= CORES.size():
		return
	if i != int(SEQUENCIA[_passo_entrada]):
		_estado = "erro"
		_tempo = 0.0
		_ativar(-1)
		return
	_ativar(i)
	_tocar_tom(i)
	_pisca_t = 0.22
	_passo_entrada += 1
	if _passo_entrada == SEQUENCIA.size():
		feito = true
		_estado = "feito"
		resolvido.emit()


func clicar(tela: Vector2, cam: Camera3D) -> void:
	if _estado != "entrada":
		return
	var melhor := -1
	var distancia := cam.get_viewport().get_visible_rect().size.y * 0.09
	for i in _pedras.size():
		var ponto := _pedras[i].global_position + Vector3(0, 0.18, 0)
		if cam.is_position_behind(ponto):
			continue
		var d := cam.unproject_position(ponto).distance_to(tela)
		if d < distancia:
			distancia = d
			melhor = i
	if melhor >= 0:
		tocar(melhor)


func _mostrar_sequencia() -> void:
	_estado = "mostrando"
	_tempo = 0.0
	_tom_atual = -1
	_passo_entrada = 0


func _ativar(indice: int) -> void:
	if indice == _ativa:
		return
	if _ativa >= 0:
		_luzes[_ativa].light_energy = 0.0
		var anterior := _marcadores[_ativa].material_override as StandardMaterial3D
		anterior.emission_energy_multiplier = 0.15
	_ativa = indice
	if _ativa >= 0:
		_luzes[_ativa].light_energy = 2.2
		var atual := _marcadores[_ativa].material_override as StandardMaterial3D
		atual.emission_energy_multiplier = 2.0


func _tocar_tom(indice: int) -> void:
	_som.stream = _tons[indice]
	_som.play()


static func _criar_tom(frequencia: float) -> AudioStreamWAV:
	var amostras := PackedFloat32Array()
	var taxa := int(Ambience.RATE)
	var quantidade := int(taxa * 0.24)
	amostras.resize(quantidade)
	for i in quantidade:
		var t := float(i) / float(taxa)
		var envelope := sin(PI * float(i) / float(quantidade))
		amostras[i] = sin(TAU * frequencia * t) * envelope * 0.3
	return Ambience._wav(amostras, false)


static func instrucao() -> String:
	return "Ouça e observe o chamado das quatro pedras. Quando a sequência terminar, repita-a para acalmar o redemoinho."


func status_texto() -> String:
	if feito:
		return "O redemoinho se acalma; as pedras não afundam."
	if _estado == "mostrando":
		return "Observe os brilhos e escute a sequência."
	if _estado == "erro":
		return "O redemoinho resiste. Escute o chamado outra vez."
	return "Repita a sequência: %d de %d" % [_passo_entrada, SEQUENCIA.size()]
