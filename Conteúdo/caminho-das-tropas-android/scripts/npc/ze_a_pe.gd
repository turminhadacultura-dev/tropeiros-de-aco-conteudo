class_name ZeAPe
extends Node3D
## O Zé Espora a pé: o modelo do Blender (art/modelos/personagens/ze_espora.glb, sapo com
## esqueleto do Mixamo e 9 animações). Usado pelo chefão da Fase 1 depois que ele cai da mula.
## A fonte do modelo é `Conteúdo/arte/personagens/Ze-Espora/` (as animações: `Conteúdo/arte/animacoes/Chefoes/Ze Espora/`).
##
## Animações do .glb: parado_olhando, andar_de_costas, correr_de_costas, ataque_revez,
## ataque_giro_alto, combo_ataque, impacto, reacao_golpe_direita, morte.
## Tem a mesma `say()` do Tropeiro (o balão de fala), para o chefão falar por ele.

const BUBBLE_Y := 1.9
## As que repetem em laço (as outras tocam uma vez e param no último quadro).
const EM_LACO := ["parado_olhando", "andar_de_costas", "correr_de_costas"]

var bubble: Label3D
var _anim: AnimationPlayer
var _bubble_tw: Tween


## Abre o modelo. Devolve false se o .glb não existe (o chefão fica com o Tropeiro por código).
func build() -> bool:
	var raiz := Modelos.criar("personagens/ze_espora")
	if raiz == null:
		return false
	add_child(raiz)
	_anim = raiz.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim != null:
		for nome in EM_LACO:
			if _anim.has_animation(nome):
				_anim.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.font_size = 44
	bubble.pixel_size = 0.0035
	bubble.outline_size = 14
	bubble.modulate = Color(1.0, 0.95, 0.85)
	bubble.outline_modulate = Color(0.08, 0.05, 0.03, 0.9)
	bubble.position = Vector3(0, BUBBLE_Y, 0)
	bubble.width = 600.0
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.visible = false
	add_child(bubble)
	return true


## Toca uma animação pelo nome (com uma mistura curta com a anterior).
## Devolve a duração em segundos (0 se a animação não existe).
func tocar(nome: String) -> float:
	if _anim == null or not _anim.has_animation(nome):
		return 0.0
	_anim.play(nome, 0.15)
	return _anim.get_animation(nome).length


func say(text: String, seconds: float = 4.5) -> void:
	bubble.text = text
	bubble.visible = true
	bubble.modulate.a = 0.0
	bubble.outline_modulate.a = 0.0
	if _bubble_tw:
		_bubble_tw.kill()
	_bubble_tw = create_tween()
	_bubble_tw.set_parallel(true)
	_bubble_tw.tween_property(bubble, "modulate:a", 1.0, 0.3)
	_bubble_tw.tween_property(bubble, "outline_modulate:a", 0.9, 0.3)
	_bubble_tw.chain().tween_interval(seconds)
	_bubble_tw.chain().tween_property(bubble, "modulate:a", 0.0, 0.6)
	_bubble_tw.parallel().tween_property(bubble, "outline_modulate:a", 0.0, 0.6)
	_bubble_tw.chain().tween_callback(func() -> void: bubble.visible = false)
