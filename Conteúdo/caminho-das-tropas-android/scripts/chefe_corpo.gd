class_name ChefeCorpo
extends Node3D
## O corpo de um chefão feito no Blender (`art/modelos/personagens/<nome>.glb`, vindo do GPT):
## esqueleto com uma animação ("Animation") que roda em laço. Entra no lugar do corpo por código.
## Sem o `.glb`, `novo()` devolve null e o chefão fica com o corpo de antes.
## Fontes: `Conteúdo/arte/Design/08-cenarios-das-fases/faseNN_*/<nome>.blend`.

var _anim: AnimationPlayer


## O modelo `personagens/<nome>` na escala dada, ou null se o .glb não existe.
static func novo(nome: String, escala: float = 1.0) -> ChefeCorpo:
	var raiz := Modelos.criar("personagens/" + nome)
	if raiz == null:
		return null
	var c := ChefeCorpo.new()
	c.name = nome
	raiz.scale = Vector3.ONE * escala
	c.add_child(raiz)
	c._anim = raiz.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if c._anim != null:
		for a in c._anim.get_animation_list():
			if a != "RESET":
				c._anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
				c._anim.play(a)
				break
	return c


## Esconde as malhas feitas por código sob `raiz`, menos as peças de jogo (`manter`: as válvulas, as
## runas, o peito de espelho...) e o que estiver dentro delas. Fica invisível e sem sombra, mas existe.
static func esconder_codigo(raiz: Node, manter: Array = []) -> void:
	for n: Node in raiz.find_children("*", "MeshInstance3D", true, false):
		var guardar := false
		for m: Variant in manter:
			if n == m or (m is Node and (m as Node).is_ancestor_of(n)):
				guardar = true
				break
		if not guardar:
			(n as MeshInstance3D).layers = 0
			(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Compatível com `Tropeiro.animate`: a animação do modelo já roda sozinha.
func animate(_a: float = 0.0, _b: float = 0.0, _c: bool = false) -> void:
	pass
