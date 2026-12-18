extends CanvasLayer

signal partilhar
var oferta := Button.new()

signal escolhido(id: String)
signal fechar
signal abrir
var fundo := ColorRect.new()
var grade := GridContainer.new()
var aviso := Label.new()
var painel := VBoxContainer.new()
var fraqueza := ColorRect.new()
var barras := {}
var resumo := Label.new()

func _ready() -> void:
	layer = 6
	for tela in [fraqueza, fundo]:
		add_child(tela)
		tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tela.hide()
	fraqueza.color = Color(0.36, 0.21, 0.1, 0.12)
	fraqueza.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.color = Color("0b1315de")
	var centro := CenterContainer.new()
	fundo.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 14)
	var moldura := PanelContainer.new()
	var couro := StyleBoxFlat.new()
	couro.bg_color = Color("202b29")
	couro.border_color = Color("aa8150")
	couro.set_border_width_all(2)
	couro.set_corner_radius_all(12)
	couro.set_content_margin_all(24)
	moldura.add_theme_stylebox_override("panel", couro)
	centro.add_child(moldura)
	moldura.add_child(coluna)
	var titulo := Label.new()
	titulo.text = "BOCÓ   /   Provisões e equipamento"
	titulo.add_theme_font_size_override("font_size", 24)
	titulo.modulate = Color("efcb89")
	coluna.add_child(titulo)
	coluna.add_child(resumo)
	grade.columns = 3
	grade.add_theme_constant_override("h_separation", 10)
	grade.add_theme_constant_override("v_separation", 10)
	resumo.modulate = Color("b3d9d0")
	aviso.modulate = Color("ebcf9d")
	for texto in [resumo, aviso]:
		texto.add_theme_font_size_override("font_size", 18)
	var rolagem := ScrollContainer.new()
	rolagem.custom_minimum_size = Vector2(830, 280)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(rolagem)
	rolagem.add_child(grade)
	coluna.add_child(aviso)
	oferta.custom_minimum_size.y = 58
	oferta.add_theme_font_size_override("font_size", 17)
	oferta.modulate = Color("fbd18b")
	oferta.add_theme_color_override("font_disabled_color", Color("efe7cb"))
	oferta.pressed.connect(func(): partilhar.emit())
	coluna.add_child(oferta)
	var voltar := Button.new()
	voltar.text = "Voltar à trilha   [I]"
	voltar.custom_minimum_size.y = 46
	voltar.pressed.connect(func(): fechar.emit())
	coluna.add_child(voltar)
	add_child(painel)
	painel.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	painel.position += Vector2(22, -42)
	for nome in ["Fome", "Sede", "Frio"]:
		var linha := HBoxContainer.new()
		painel.add_child(linha)
		var texto := Label.new()
		texto.text = {"Fome":"Saciedade", "Sede":"Hidratação", "Frio":"Calor"}[nome]
		texto.custom_minimum_size.x = 94
		texto.add_theme_constant_override("outline_size", 5)
		linha.add_child(texto)
		var barra := ProgressBar.new()
		barra.custom_minimum_size = Vector2(96, 10)
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		barra.max_value = 1
		barra.step = 0.001
		barra.show_percentage = false
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("edb969" if nome == "Fome" else ("71cbea" if nome == "Sede" else "d9eef7"))
		barra.add_theme_stylebox_override("fill", estilo)
		linha.add_child(barra)
		barras[nome] = barra
	painel.add_theme_constant_override("separation", 2)
	var tecla := Label.new()
	tecla.text = "[I] Bocó  [B] Beber"
	tecla.add_theme_constant_override("outline_size", 5)
	painel.add_child(tecla)
	if DisplayServer.is_touchscreen_available():
		tecla.hide()
		var abrir_btn := Button.new()
		abrir_btn.text = "Bocó"
		abrir_btn.custom_minimum_size.y = 52
		abrir_btn.pressed.connect(abrir.emit)
		painel.add_child(abrir_btn)
	painel.hide()

func mostrar(b: Inventario, msg: String, no_pouso := false, avisado := false) -> void:
	oferta.visible = no_pouso
	oferta.disabled = avisado or b.contar("charque") == 0
	oferta.text = "Dividir 1 charque no pouso\nReconheça cada ataque do chefe desta fase 0,5 s antes."
	if avisado:
		oferta.text = "Conselho recebido  ·  +0,5 s de aviso na arena desta fase"
	elif oferta.disabled:
		oferta.text = "Sem charque para dividir no pouso."
	fundo.show()
	resumo.text = "Saciedade %d%%     Hidratação %d%%     Calor %d%%     Cantil %d/%d%s" % [100*b.dados.fome, 100*b.dados.sede, 100*b.dados.get("frio", 1.0), b.dados.goles, b.capacidade(), " (crua)" if b.dados.crua and b.dados.goles > 0 else ""]
	aviso.text = msg
	if b.dados.preparo != "":
		aviso.text += "\nArena · " + b.descricao(b.dados.preparo)
	for filho in grade.get_children():
		grade.remove_child(filho)
		filho.queue_free()
	for id in b.itens:
		if not b.contar(id):
			continue
		var item: Dictionary = b.itens[id]
		var botao := Button.new()
		botao.custom_minimum_size = Vector2(258, 84)
		botao.add_theme_font_size_override("font_size", 18)
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("364644")
		estilo.set_corner_radius_all(6)
		botao.add_theme_stylebox_override("normal", estilo)
		var destaque := estilo.duplicate() as StyleBoxFlat
		destaque.bg_color = Color("54645a")
		botao.add_theme_stylebox_override("hover", destaque)
		botao.add_theme_stylebox_override("pressed", destaque)
		var acao := "Equipar"
		if b.dados.equipado.get(item.tipo) == id:
			acao = "Em uso"
			botao.modulate = Color("f7d48b")
		elif b.premios.has(id) and not b.catalogo.has(id) and not b.LUGARES.has(id):
			acao = b.descricao(id) + (" ×%d" % b.contar(id) if item.empilha else "")
		elif item.empilha:
			acao = ("Assar" if id == "pinhao" else "Comer") + "  × %d" % b.contar(id)
		elif id == "cantil":
			acao = "Ferver" if b.dados.crua else "Beber"
		elif id == "madrinha":
			acao = "Na tropa"
		if item.tipo == "comida":
			acao += "   ·   " + _ganho(b.dados.fome, item.efeito)
		elif id == "cantil":
			if b.dados.goles == 0:
				acao = "Vazio"
			elif not b.dados.crua:
				acao += "   ·   " + _ganho(b.dados.sede, item.efeito)
		var linha := HBoxContainer.new()
		linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		botao.add_child(linha)
		linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
		linha.add_theme_constant_override("separation", 12)
		linha.add_child(preload("res://scripts/icone_boco.gd").new(id))
		var textos := VBoxContainer.new()
		textos.mouse_filter = Control.MOUSE_FILTER_IGNORE
		textos.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		linha.add_child(textos)
		for t in [item.nome, acao]:
			var rotulo := Label.new()
			rotulo.text = t
			rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rotulo.add_theme_font_size_override("font_size", 18 if t == item.nome else 15)
			rotulo.modulate = Color("fff0d2") if t == item.nome else Color("aedbd1")
			textos.add_child(rotulo)
		botao.accessibility_name = "%s, %s" % [item.nome, acao]
		botao.pressed.connect(escolhido.emit.bind(id))
		grade.add_child(botao)


## Mostra só a parte aproveitável de cada porção.
func _ganho(atual: float, efeito: float) -> String:
	if atual >= 0.99:
		return "Já está cheio"
	return "+%d%%" % roundi(100.0 * minf(1.0 - atual, efeito))
