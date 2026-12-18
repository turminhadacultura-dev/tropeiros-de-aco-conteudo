class_name Inventario
extends RefCounted

static var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/itens.json"))
static var premios: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/recompensas.json"))
var itens := catalogo.duplicate()
const LUGARES := {"capacete":"cabeça", "alpargatas":"calçado"}
var dados: Dictionary

func _init(flags: Dictionary) -> void:
	if not flags.has("inventario"):
		flags["inventario"] = {
			"bolsa": {"rebenque": 1, "cantil": 1, "rapadura": 2, "charque": 1},
			"equipado": {"arma": "rebenque"}, "goles": 4, "coletas": {}
		}
	dados = flags["inventario"]
	dados.merge({"recebidos": {}, "cinto": [], "preparo": "", "selecionada": 0})
	for r in premios.values():
		if not r.implementado or itens.has(r.id):
			continue
		var item: Dictionary = r.duplicate()
		item.tipo = LUGARES.get(r.id, r.tipo)
		item.empilha = r.efeito.has("quantidade") or r.id == "degelo"
		itens[r.id] = item
	dados.merge({"crua": false})  # a água do cantil veio do rio e ainda não foi fervida
	for id in ["botas", "borduna", "facao", "madrinha"]:
		if flags.get("item_" + id, false) and contar(id) == 0:
			adicionar(id)
			equipar(id)
	reconciliar(flags)

func contar(id: String) -> int:
	return int(dados.bolsa.get(id, 0))

func adicionar(id: String, qtd := 1) -> void:
	if itens.has(id) and qtd > 0:
		dados.bolsa[id] = contar(id) + qtd if itens[id].empilha else 1

func remover(id: String, qtd := 1) -> bool:
	if qtd <= 0 or contar(id) < qtd or not itens[id].empilha:
		return false
	dados.bolsa[id] = contar(id) - qtd
	return true

func equipar(id: String) -> bool:
	if contar(id) == 0 or itens[id].tipo not in ["arma", "roupa", "calçado", "cabeça"]:
		return false
	dados.equipado[itens[id].tipo] = id
	return true

func usar(id: String, perto_do_fogo: bool) -> String:
	if contar(id) == 0:
		return ""
	var item: Dictionary = itens[id]
	if equipar(id):
		return "Equipado · " + item.nome
	if id == "pinhao":
		if not perto_do_fogo:
			return "Chegue perto do fogo de uma toca ou pouso."
		remover(id)
		adicionar("assado")
		return "Pinhão assado. Já pode comer."
	if id == "cantil":
		if dados.goles <= 0:
			return "Cantil vazio. Olhe para a água na margem e aperte E."
		if dados.crua:
			if perto_do_fogo:
				dados.crua = false
				return "Água fervida. Já pode beber."
			return "Água do rio, crua. Ferva o cantil no fogo de uma toca ou pouso."
		if dados.sede >= 0.99:
			return "Chico já matou a sede."
		dados.goles -= 1
		dados.sede = minf(1.0, dados.sede + item.efeito)
		return "Restam %d de %d goles." % [dados.goles, capacidade()]
	if id == "curado":
		if dados.fome >= 0.99:
			return "Chico está satisfeito."
		remover(id)
		dados.fome = item.efeito.fome
		return "O charque curado matou a fome."
	if premios.has(id):
		return premios[id].texto_diario
	if item.tipo == "comida":
		if dados.fome >= 0.99:
			return "Chico está satisfeito."
		remover(id)
		dados.fome = minf(1.0, dados.fome + item.efeito)
		return "Chico comeu " + item.nome.to_lower() + "."
	return "A madrinha acompanha a tropa."


## O conselho acompanha o bocó no salvamento. Cada era tem seus próprios sinais.
func recebeu_conselho(fase: int) -> bool:
	return dados.get("conselhos", []).has(fase)


func partilhar_charque(fase: int) -> bool:
	if recebeu_conselho(fase) or not remover("charque"):
		return false
	if not dados.has("conselhos"):
		dados.conselhos = []
	dados.conselhos.append(fase)
	return true


# O recibo sobrevive ao consumo. Presentes originais continuam com o viajante da fenda.
func reconciliar(flags: Dictionary) -> Array[String]:
	var novos: Array[String] = []
	for r in premios.values():
		var id: String = r.id
		if not r.implementado or dados.recebidos.has(id):
			continue
		if catalogo.has(id) or id == "arreio":
			if not flags.get("item_" + id, false):
				continue
		elif id == "ampulheta":
			if not flags.get("item_ampulheta", false) and not flags.get("chefe_4", false):
				continue
		elif not flags.get(r.origem, false):
			continue
		dados.recebidos[id] = true
		adicionar(id, int(r.efeito.get("quantidade", 1)))
		if r.tipo == "ferramenta":
			guardar(id)
		novos.append(r.nome)
	return novos


func guardar(id: String) -> bool:
	if contar(id) == 0 or itens[id].tipo != "ferramenta" or dados.cinto.has(id) or dados.cinto.size() >= 3:
		return false
	dados.cinto.append(id)
	return true


func capacidade() -> int:
	return 4 + contar("couro") * int(premios.couro.efeito.extra)


func preparar(id: String, fase: int, no_fogo: bool) -> String:
	if not no_fogo:
		return "Prepare junto ao fogo do pouso antes da arena."
	if dados.preparo != "":
		return "Já há uma provisão para a próxima luta."
	var custo := int(premios[id].efeito.get("goles", 0))
	if custo > 0 and (dados.crua or dados.goles < custo):
		return "Falta água fervida para o mate."
	if not remover(id):
		return "Sem provisão."
	dados.goles -= custo
	dados.preparo = id
	dados.fase_preparo = fase
	return "Para a arena · " + descricao(id)


func descricao(id: String) -> String:
	var e: Dictionary = premios[id].efeito
	match id:
		"cuia": return "%d gole · +%.1f s de aviso" % [e.goles, e.aviso]
		"fazenda": return "+%d%% corrida · %d s" % [100*e.velocidade, e.segundos]
		"degelo": return "Água, calor e +%d%% vida" % (100*e.vida)
		"curado": return "Saciar a fome"
		"arreio": return "Para a torre"
		"couro": return "+%d goles" % e.extra
		"manta": return "Conserva o calor"
		"laco", "caco", "garra", "pederneira", "ampulheta": return "No cinto" if dados.cinto.has(id) else "Pôr no cinto"
		"insignia": return "Mestre liberado"
	return "Material"
