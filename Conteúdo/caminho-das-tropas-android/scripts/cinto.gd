extends CanvasLayer

signal usar
signal alternar
var botao := Button.new()
var troca := Button.new()
var marca := Label.new()
var tempos := {}
var atual := "laco"
var icone := preload("res://scripts/icone_boco.gd").new("laco")
var recarga: float:
	get: return tempos.get(atual, 0.0)
	set(valor): tempos[atual] = valor
var alvo: Node3D
var espera := 0.0

func _ready() -> void:
	layer = 5
	var linha := HBoxContainer.new()
	add_child(linha)
	linha.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	linha.offset_left = -118
	linha.offset_right = 118
	linha.offset_top = -102
	linha.offset_bottom = -34
	linha.add_child(troca)
	troca.add_child(icone)
	icone.position = Vector2(2, 10)
	troca.custom_minimum_size = Vector2(52, 68)
	troca.pressed.connect(alternar.emit)
	linha.add_child(botao)
	botao.custom_minimum_size = Vector2(180, 68)
	botao.pressed.connect(usar.emit)
	add_child(marca)
	marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marca.text = "◇"
	marca.add_theme_font_size_override("font_size", 36)
	marca.add_theme_color_override("font_color", Color("ffdb91"))
	marca.add_theme_constant_override("outline_size", 4)
	hide()


static func aceita(tipo: String, deslocamento: Vector3, frente: Vector3, ferramenta := "laco") -> bool:
	var laco: Dictionary = Inventario.premios.laco.efeito
	if ferramenta == "caco":
		if tipo != "vigia":
			return false
	elif ferramenta != "laco" or tipo not in laco.alvos:
		return false
	var efeito: Dictionary = Inventario.premios[ferramenta].efeito
	return deslocamento.length() <= efeito.alcance and frente.dot(deslocamento.normalized()) >= laco.cone


func buscar(cam: Camera3D, perigos: Perigos) -> Node3D:
	var candidatos := cam.get_tree().get_nodes_in_group("alvo_laco")
	if perigos != null and perigos.process_mode != Node.PROCESS_MODE_DISABLED:
		for v in perigos.vigias:
			if v.active:
				candidatos.append(v.n)
	var melhor: Node3D
	var nota := -1.0
	var frente := -cam.global_basis.z
	for n: Node3D in candidatos:
		if not n.is_visible_in_tree() or (n.is_in_group("alvo_laco") and not n.has_method("receber_laco")):
			continue
		var tipo := str(n.get_meta("tipo_laco", "") if n.is_in_group("alvo_laco") else "vigia")
		var ponto := n.global_position + (Vector3.UP if tipo == "vigia" else Vector3.ZERO)
		var d := ponto - cam.global_position
		if not aceita(tipo, d, frente, atual) or frente.dot(d.normalized()) <= nota:
			continue
		var raio := PhysicsRayQueryParameters3D.create(cam.global_position, ponto)
		if cam.get_parent() is CollisionObject3D:
			raio.exclude = [cam.get_parent().get_rid()]
		var hit := cam.get_world_3d().direct_space_state.intersect_ray(raio)
		if not hit.is_empty() and hit.collider != n and not n.is_ancestor_of(hit.collider):
			continue
		melhor = n
		nota = frente.dot(d.normalized())
	return melhor


func atualizar(dt: float, cam: Camera3D, perigos: Perigos, id := "laco", luta := false) -> void:
	if atual != id:
		atual = id
		icone.item = id
		icone.queue_redraw()
		espera = 0
	for k in tempos:
		tempos[k] = maxf(0, tempos[k] - dt)
	espera -= dt
	if espera <= 0:
		espera = 0.1
		alvo = buscar(cam, perigos) if not luta and atual in ["laco","caco"] and recarga == 0 else null
		var nome := str({"laco":"Laço","caco":"Caco","pederneira":"Pederneira","garra":"Garra","ampulheta":"Ampulheta"}.get(atual, atual))
		botao.text = "%s · %.1f s" % [nome, recarga] if recarga > 0 else "Usar [U] · " + nome
		botao.disabled = recarga > 0
	marca.visible = is_instance_valid(alvo)
	if marca.visible:
		var p := alvo.global_position + (Vector3.ZERO if alvo.is_in_group("alvo_laco") else Vector3.UP)
		marca.visible = not cam.is_position_behind(p)
		if marca.visible:
			marca.position = cam.unproject_position(p) - marca.size * 0.5


func puxar(jogador: Player, perigos: Perigos, mundo: WorldGen) -> String:
	if recarga > 0:
		return ""
	alvo = buscar(jogador.camera, perigos)
	if alvo == null:
		return "Mire no losango para lançar o laço."
	if alvo.has_method("receber_laco"):
		alvo.call("receber_laco", jogador.global_position)
	elif not alvo.is_in_group("alvo_laco"):
		var p := alvo.global_position.move_toward(jogador.global_position, maxf(0, alvo.global_position.distance_to(jogador.global_position) - 2.0))
		p.y = mundo.height_at(p.x, p.z)
		var tracao := alvo.create_tween()
		tracao.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tracao.tween_property(alvo, "global_position", p, 0.32)
	else:
		return "O laço não pegou."
	recarga = Inventario.premios.laco.efeito.recarga
	espera = 0
	return "Laço preso!"
