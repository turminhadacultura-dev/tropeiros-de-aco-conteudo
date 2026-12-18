class_name Fase
extends RefCounted
## As fases do jogo. `data/fases.json` é a fonte da verdade: quem decide
## "como é a fase 4" é o arquivo, e não um if de nome de fase espalhado
## pelo código (Documento do Jogo §11). A fase que o jogo está mostrando
## agora é a `atual` — hoje a 1 (Caminho de Viamão), a única jogável.

const CAMINHO := "res://data/fases.json"

## O vocabulário da pista quando a fase não traz o dela (a era dos tropeiros:
## a fita vermelha na beira da trilha e a marca de facão no mourão).
const PISTAS_PADRAO := {
	"entrada": "fita",
	"entrada_nome": "uma fita vermelha na beira da trilha",
	"entrada_curta": "a fita vermelha",
	"entrada_chave": "fita",
	"rastro": "marca_facao",
	"rastro_nome": "as marcas de facão nos mourões",
	"rastro_curto": "as marcas de facão",
	"vau_antes": "antes do vau do Iapó",
	"vau_depois": "depois do vau do Iapó",
}

## Para onde o salto temporal está levando (0 = nenhum salto pendente).
## Vive na classe, e não no `Main`, porque o salto recria a cena: o destino
## precisa sobreviver à recriação (é a cena nova que já acorda na era nova).
static var salto_para := 0

var lista: Array = []
var id_atual := 1
## A fase atual em cache (o `atual()` é chamado muitas vezes por quadro).
var _atual_cache: Dictionary = {}


func _init(p_atual: int = 1) -> void:
	id_atual = p_atual
	var f := FileAccess.open(CAMINHO, FileAccess.READ)
	if f == null:
		push_error("Fase: não achei %s" % CAMINHO)
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Array:
		lista = parsed as Array
	else:
		push_error("Fase: %s não é uma lista de fases" % CAMINHO)


## Troca a fase que o jogo está mostrando (para o menu de fases, no futuro).
func definir(id: int) -> void:
	id_atual = id
	_atual_cache = {}


## A fase existe no arquivo? (o salto para a Fase 11 não tem para onde ir)
func existe(id: int) -> bool:
	return not fase(id).is_empty()


## O ano de uma era (o contador temporal do salto). O ano da fase 2 é 1901:
## a virada do século, a era do trilho.
func ano_da(id: int) -> int:
	var d := fase(id)
	return int(d.get("ano", d.get("semente", 0)))


## A frase do Chico ao deixar esta fase (roteiro §7.1). Sem frase escrita,
## o salto mostra uma frase genérica.
func frase_salto(id: int) -> String:
	var d := fase(id)
	return str(d.get("frase_salto", ""))


## O título e a época de uma fase (a tela do salto mostra os dois).
func titulo_da(id: int) -> String:
	return str(fase(id).get("titulo", ""))


func epoca_da(id: int) -> String:
	return str(fase(id).get("epoca", ""))


## A fase de um número (1..10).
func fase(id: int) -> Dictionary:
	for e in lista:
		var d := e as Dictionary
		if int(d.get("id", 0)) == id:
			return d
	return {}


## O desafio da era da fase (a mecânica própria da época que tempera os
## desafios das tocas). Vazio quando a fase não tem: {"tipo", "tocas"}.
func desafio_era(id: int) -> Dictionary:
	return fase(id).get("desafio_era", {}) as Dictionary


## O vocabulário da pista da fase: como a era chama a marca da entrada da
## picada e o rastro que leva ao esconderijo. Vem de `data/fases.json`
## ("pistas"); sem isso, vale o da era dos tropeiros (a fita vermelha e a
## marca de facão), que é o que a Fase 1 e a Fase 2 falam.
func pistas(id: int) -> Dictionary:
	var d := fase(id).get("pistas", {}) as Dictionary
	if d.is_empty():
		return PISTAS_PADRAO
	return d


## Para onde o salto temporal leva ao fim desta fase (0 = a jornada acaba
## aqui). Vem de `data/fases.json` ("proxima"): a Fase 1 vai para a 2, a
## Fase 2 para a 3, a 3 para a 4.
func proxima_da(id: int) -> int:
	return int(fase(id).get("proxima", 0))


## A fase já tem conteúdo para o jogador? (cenário, história e desafios
## prontos). Uma fase que ainda não está pronta não é destino de salto: o
## jogo para a jornada nela, em vez de levar o jogador a um mundo vazio.
func pronta(id: int) -> bool:
	return bool(fase(id).get("pronta", false))


## A fase que o jogo está mostrando agora.
func atual() -> Dictionary:
	if _atual_cache.is_empty():
		_atual_cache = fase(id_atual)
	return _atual_cache


## O arquivo de fases carregou? Se não (o `fases.json` sumiu ou está
## corrompido), o jogo segue no visual antigo, como estava antes da Etapa 13.
func carregada() -> bool:
	return not lista.is_empty()


## "#RRGGBB" (ou "#RRGGBBAA") em cor.
static func cor(hex: String, padrao: Color = Color.WHITE) -> Color:
	var h := hex.strip_edges()
	if not h.begins_with("#"):
		return padrao
	return Color.from_string(h, padrao)


## Uma cor da paleta da fase (ou a cor padrão, se a fase não trouxer).
## A cor pode ser "#RRGGBB" ou uma lista com três números (0..1).
## O hex é uma cor de tela (sRGB) e fica como está: é o que o Godot espera de
## uma cor de tela (`fog_light_color`, `light_color`, uniforme `source_color`).
func cor_paleta(chave: String, padrao: Color = Color.WHITE) -> Color:
	var p := atual().get("paleta", {}) as Dictionary
	var v: Variant = p.get(chave, "")
	if v is Array:
		var a := v as Array
		if a.size() >= 3:
			return Color(float(a[0]), float(a[1]), float(a[2]), 1.0)
		return padrao
	return cor(str(v), padrao)


## A cor da paleta no espaço *linear* (o em que o shader multiplica).
## O hex (sRGB) vira linear; a lista `[r, g, b]` já são os números crus do
## shader e entram como estão (é assim que a Fase 1 guarda os valores antigos).
func cor_linear(chave: String, padrao: Color = Color.WHITE) -> Color:
	var p := atual().get("paleta", {}) as Dictionary
	var v: Variant = p.get(chave, "")
	if v is Array:
		var a := v as Array
		if a.size() >= 3:
			return Color(float(a[0]), float(a[1]), float(a[2]), 1.0)
		return padrao
	var h := str(v).strip_edges()
	if not h.begins_with("#") or (h.length() != 7 and h.length() != 9):
		return padrao
	return cor(h, padrao).srgb_to_linear()


## A cor da paleta como número cru, para os shaders que usam `vec3` sem
## `source_color` (o céu, o capim).
func cor_crua(chave: String, padrao: Color = Color.WHITE) -> Vector3:
	var c := cor_linear(chave, padrao)
	return Vector3(c.r, c.g, c.b)


## A cor da paleta como tinta de cor: o branco não muda nada e qualquer outra
## cor muda o tom sem apagar o brilho (divide pelo próprio brilho).
## A tinta é um *multiplicador* e mora no espaço linear, que é onde o shader
## multiplica: por isso a árvore e o capim da mesma fase ficam com o mesmo tom.
func tint(chave: String) -> Color:
	return _tinta(cor_linear(chave, Color.WHITE))


## A tinta do capim da fase (se a fase não trouxer a sua, usa a da folhagem).
func tint_capim() -> Color:
	var p := atual().get("paleta", {}) as Dictionary
	if str(p.get("capim", "")) == "":
		return tint("folhagem")
	return _tinta(cor_linear("capim", Color.WHITE))


## A tinta do capim como número cru (para o shader do chão).
func tint_capim_crua() -> Vector3:
	var t := tint_capim()
	return Vector3(t.r, t.g, t.b)


## Normaliza uma cor para virar tinta: o branco (e o cinza) ficam como estão.
func _tinta(c: Color) -> Color:
	if c.r >= 0.999 and c.g >= 0.999 and c.b >= 0.999:
		return Color.WHITE
	var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
	if lum <= 0.001:
		return Color.WHITE
	return Color(c.r / lum, c.g / lum, c.b / lum)


## O clima da fase (nuvens, neblina, chuva, neve, vento).
func clima_bool(chave: String) -> bool:
	var c := atual().get("clima", {}) as Dictionary
	return bool(c.get(chave, false))


## A densidade da fase (arvores, arbustos, grama, mata, vale, agua).
func densidade(chave: String, padrao: float = 1.0) -> float:
	var d := atual().get("densidade", {}) as Dictionary
	return float(d.get(chave, padrao))


## Um número de um bloco da fase (clima, densidade).
func num(bloco: String, chave: String, padrao: float) -> float:
	var b := atual().get(bloco, {}) as Dictionary
	return float(b.get(chave, padrao))


## A trilha da fase é de grama pisada (o Peabiru), e não terra batida.
func trilha_grama() -> bool:
	return str(atual().get("trilha", "")) == "grama"


## O destino que a bússola mostra: o lugar para onde a trilha leva na era
## desta fase. Vem do arquivo da fase ("destino"); sem isso, Jaguariaíva.
func destino_da(id: int) -> String:
	return str(fase(id).get("destino", "Jaguariaíva"))


## A fase tem esta peça de cenário? (os props são os contenidos da era).
func tem_prop(nome: String) -> bool:
	var ps: Array = atual().get("props", [])
	return ps.has(nome)


## O que o gerador de mundo precisa saber desta fase.
func mundo() -> Dictionary:
	return {
		"forma": str(atual().get("terreno", {}).get("forma", "vale")),
		"mata": densidade("mata", 1.0),
		"vale": densidade("vale", 1.0),
		"agua": densidade("agua", 0.0),
	}


## Uma linha para o diário: em que fase o Chico está.
func linha() -> String:
	var d := atual()
	return "Fase %d de %d · %s · %s" % [id_atual, maxi(lista.size(), 1), str(d.get("titulo", "")), str(d.get("epoca", ""))]
