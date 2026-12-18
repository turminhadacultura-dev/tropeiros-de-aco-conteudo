class_name Modelos
extends RefCounted
## Encaixe dos modelos feitos no Blender (pasta art/modelos/).
##
## Se o arquivo da peça existe (por exemplo art/modelos/cenario/rancho_casa.glb),
## o jogo usa o modelo; se não existe, continua com a peça feita por código.
## Assim dá para trocar uma coisa de cada vez sem nunca quebrar o jogo.
## A lista de peças, com tamanhos e regras, está em art/modelos/LISTA.md.

const DIR := "res://art/modelos/"
const EXTS := [".glb", ".gltf", ".blend"]

static var _cache := {}


## Caminho do arquivo da peça (sem extensão, ex.: "cenario/rancho_casa"), ou "".
static func caminho(nome: String) -> String:
	if _cache.has(nome):
		return _cache[nome]
	var found := ""
	if OS.get_cmdline_user_args().has("--sem_modelos"):   # para comparar com as peças por código
		_cache[nome] = found
		return found
	for ext: String in EXTS:
		# ResourceLoader.exists também funciona no APK, onde só fica o arquivo importado.
		if ResourceLoader.exists(DIR + nome + ext):
			found = DIR + nome + ext
			break
	_cache[nome] = found
	return found


static func tem(nome: String) -> bool:
	return caminho(nome) != ""


## Cria a peça, ou devolve null se ela ainda não foi feita no Blender.
## Com `colisao`, toda malha vira parede sólida, a não ser que o modelo já traga
## colisão própria (no Blender, objetos com nome terminado em "-col" ou "-colonly").
static func criar(nome: String, colisao: bool = false) -> Node3D:
	var p := caminho(nome)
	if p == "":
		return null
	var cena := load(p) as PackedScene
	if cena == null:
		push_warning("Modelo não abriu: " + p)
		return null
	var n := cena.instantiate() as Node3D
	if n == null:
		push_warning("Modelo sem raiz 3D: " + p)
		return null
	if colisao and n.find_children("*", "CollisionObject3D", true, false).is_empty():
		for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).create_trimesh_collision()
	# O que se vê na vista Frontal do Blender (tecla 1) chega ao Godot virado
	# para +Z; no jogo a frente é −Z. Gira meia volta para a frente bater.
	var root := Node3D.new()
	root.name = nome.get_file()
	n.rotation.y = PI
	root.add_child(n)
	return root


## Como `criar`, mas SEM o giro de meia volta: a frente do Blender (−Y) fica virada para +Z,
## que é o que o enigma da bruaca e o esconderijo da fenda (orientado por `rotation.y`) esperam.
static func criar_sem_giro(nome: String) -> Node3D:
	var p := caminho(nome)
	if p == "":
		return null
	var cena := load(p) as PackedScene
	return cena.instantiate() as Node3D if cena != null else null


## Traz uma peça do modelo (o objeto com esse nome no Blender) para a raiz,
## para o jogo poder mexer nela: a fita que balança, o papel que some quando o
## jogador arranca o bilhete, a luz do lampião, as asas da libélula.
static func peca(raiz: Node3D, nome: String) -> Node3D:
	if raiz == null:
		return null
	var alvo := raiz.find_child(nome, true, false) as Node3D
	if alvo == null:
		return null
	# A transformação da peça em relação à raiz, antes de trocar de pai.
	var xf := Transform3D()
	var n: Node = alvo
	while n != null and n != raiz:
		xf = (n as Node3D).transform * xf
		n = n.get_parent()
	alvo.owner = null
	var pai := alvo.get_parent()
	pai.remove_child(alvo)
	raiz.add_child(alvo)
	alvo.transform = xf
	return alvo


## A transformação de uma peça do modelo em relação à raiz.
static func transformo(raiz: Node3D, nome: String) -> Transform3D:
	var alvo := raiz.find_child(nome, true, false)
	if alvo == null:
		return Transform3D()
	var xf := Transform3D()
	var n: Node = alvo
	while n != null and n != raiz:
		xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf


## A caixa de uma peça do modelo (em coordenadas da raiz).
static func caixa_da_peca(raiz: Node3D, nome: String) -> AABB:
	var alvo := raiz.find_child(nome, true, false)
	if alvo == null:
		return AABB()
	var box := AABB()
	var achou := false
	for node: Node in alvo.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var xf := Transform3D()
		var n: Node = mi
		while n != null and n != raiz:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var aabb := mi.get_aabb()
		for i in 8:
			var c := xf * aabb.get_endpoint(i)
			if not achou:
				box = AABB(c, Vector3.ZERO)
				achou = true
			else:
				box = box.expand(c)
	return box


## A caixa que envolve o modelo, em coordenadas da raiz. Serve para o jogo
## descobrir o tamanho da peça (onde está a frente, a altura do texto) sem
## precisar saber nada do Blender.
static func caixa(raiz: Node3D, y_min := -1.0e9) -> AABB:
	var box := AABB()
	var achou := false
	for node: Node in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var xf := Transform3D()
		var n: Node = mi
		while n != null and n != raiz:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var aabb := mi.get_aabb()
		for i in 8:
			var c := xf * aabb.get_endpoint(i)
			if c.y < y_min:
				continue
			if not achou:
				box = AABB(c, Vector3.ZERO)
				achou = true
			else:
				box = box.expand(c)
	return box
