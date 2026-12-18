class_name Chefe
extends Node3D
## A base dos chefões (Etapa 18): o que o `Combate` espera de qualquer chefe.
## Cada chefe (o Zé Espora, o Maquinista Caldeira...) herda daqui e decide o
## corpo, os ataques e o ponto fraco. Os dados (vida, ataques, falas, dicas)
## vêm de `data/chefoes.json`.

## O ataque `tipo` pegou o jogador; `empurrao` é a velocidade que ele leva.
signal acertou(tipo: String, empurrao: Vector3)
## O chefe travou (bateu no mourão, no para-choque): o ponto fraco está à mostra.
## `i` é o obstáculo (-1 se não for um dos do Combate).
signal travou(i: int)
signal falou(texto: String)

var world: WorldGen
var player: Player
var centro := Vector3.ZERO
## Da toca para a trilha (a arena olha para quem chega).
var rumo := Vector3.FORWARD
var raio := 15.0
var dados: Dictionary = {}

## Ligado na luta; o autoteste desliga e força os ataques.
var ia := true
## Chico ouviu no pouso como reconhecer o começo dos ataques desta era.
var ato := 1
var bolsa: Inventario
var avisado := false


func montar_arena(_fase: int) -> void:
	pass


func dica_arena() -> String:
	return ""


func golpe_cenario(_pos: Vector3, _frente: Vector3) -> bool:
	return false


func ferramenta(_id: String, _alcance: float) -> bool:
	return false


func avisos_visiveis(ativos: bool) -> void:
	var m := get("_mat_aviso") as StandardMaterial3D
	if m != null:
		m.albedo_color.a = 0.5 if ativos else 0.0

var aviso_mate := 0.0
## Relógio do estado atual. A interface lê o próprio tempo da simulação.
var _t := 0.0
## O jogo está em outra tela (diário, pausa): o chefe espera.
var pausado := false
## guarda, rondando, aviso, <ataques>, <travado>, caindo, vencido
var estado := "guarda"
## Durante o aviso: qual ataque vem.
var ataque := ""
## Quanto falta para cada ataque poder vir de novo (s).
var recarga := {}

var _rng := RandomNumberGenerator.new()


## Monta o corpo. `sounds`: os sons dos bichos de tropa (cascos, sino).
func build(_world: WorldGen, _player: Player, _dados: Dictionary, _sounds: Dictionary) -> void:
	pass


## Volta para o lugar de começo da luta (o jogador fugiu e a luta pausou).
func recolher() -> void:
	pass


## A narração acabou: o chefe sai da guarda.
func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"


## Força um ataque (o autoteste e as capturas). `alvo`: para onde mira.
func forcar(_a: String, _alvo: Vector3) -> void:
	pass


## O que o golpe do jogador (em `p`, olhando `fwd`) acerta: "ponto_fraco",
## "corpo" ou "" (nada).
func alvo_do_golpe(_p: Vector3, _fwd: Vector3) -> String:
	return ""


## O chefe está travado, com o ponto fraco à mostra?
func vulneravel() -> bool:
	return false


## Quantos pontos fracos (fitas, válvulas) ainda faltam.
func pontos_restantes() -> int:
	return 0


## O golpe acertou o ponto fraco. Devolve quantos sobram.
func acertar_ponto_fraco() -> int:
	return 0


## Perdeu: cai, foge, e o que sobrar fica parado na arena.
func derrotar() -> void:
	pass


func dizer_guarda() -> void:
	_dizer("guarda")


## Algo do chefe que o jogador pode usar com [E] (a chave de desvio).
## Devolve o texto do [E], ou "" se não houver nada ao alcance.
func foco(_cam: Vector3, _fwd: Vector3) -> String:
	return ""


func interagir() -> void:
	pass


## O ataque `a` está pronto? (0..1, 1 = pronto), para a barra de recarga.
func pronto(a: String) -> float:
	var rc := _ataque(a, "recarga", 4.0)
	return clampf(1.0 - float(recarga.get(a, 0.0)) / maxf(rc, 0.01), 0.0, 1.0)


func _ataque(a: String, k: String, padrao: float) -> float:
	var ats := dados.get("ataques", {}) as Dictionary
	var valor := float((ats.get(a, {}) as Dictionary).get(k, padrao))
	return valor + minf(0.8, aviso_mate + (0.5 if avisado else 0.0)) if k == "aviso" else valor


const REACOES := {
	"investida": "Atraia a mula ao mourão", "laco": "Agache [C]", "coice": "Saia da garupa",
	"arrancada": "Saia do trilho", "vapor": "Afaste-se da caldeira", "sucata": "Saia dos círculos",
	"tremor": "Pule no impacto", "raizes": "Saia da linha", "pedra": "Saia do círculo",
	"soco": "Afaste-se do pilar", "copia": "Desvie de lado", "estilhaco": "Saia dos círculos",
	"flutuacao": "Afaste-se da sombra", "vigia": "Agache no portão [C]", "reunir": "Entre no círculo verde",
	"pulso": "Salte no impacto", "mergulho": "Saia de perto do cristal", "investida_gelo": "Desvie junto à pedra"
}


func _contagem(texto: String) -> String:
	return "%s  ·  %s s" % [texto, ("%.1f" % (ceilf(maxf(_t, 0.0) * 10.0) / 10.0)).replace(".", ",")]


func leitura_luta() -> String:
	if estado == "aviso":
		return _contagem(str(REACOES.get(ataque, "Saia da área vermelha")))
	if vulneravel():
		return _contagem("Golpeie agora [Q]") if estado in ["tonto", "travado", "atordoado"] else "Golpeie no ar [Q]"
	return ""


func _dizer(tipo: String) -> void:
	var lista := (dados.get("falas", {}) as Dictionary).get(tipo, []) as Array
	if lista.is_empty():
		return
	var t := str(lista[_rng.randi() % lista.size()])
	_falar(t)
	falou.emit(t)


## Mostra a fala (o balão do personagem).
func _falar(_t: String) -> void:
	pass


func _assentar() -> void:
	if world:
		global_position.y = world.height_at(global_position.x, global_position.z)


func _descontar_recargas(delta: float) -> void:
	for k: String in recarga:
		recarga[k] = maxf(float(recarga[k]) - delta, 0.0)


## Um material de aviso: vermelho, translúcido, visto através do chão.
static func mat_aviso() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(0.95, 0.15, 0.08, 0.5)
	return m


## O Tropeiro que monta o chefe sai correndo, a pé, para longe do centro.
## Devolve falso quando ele já sumiu.
func _fugir_a_pe(quem: Tropeiro, delta: float, resta: float) -> bool:
	if quem == null or not quem.visible:
		return false
	var fora := quem.global_position - centro
	fora.y = 0.0
	if fora.length() < 0.1:
		fora = Vector3.FORWARD
	var p := quem.global_position + fora.normalized() * 3.4 * delta
	p.y = world.height_at(p.x, p.z) if world else p.y
	var andou := Vector2(p.x - quem.global_position.x, p.z - quem.global_position.z).length()
	quem.global_position = p
	quem.global_rotation.y = atan2(-fora.x, -fora.z)
	quem.animate(andou, delta, true)
	if resta <= 0.0:
		quem.visible = false
		return false
	return true
