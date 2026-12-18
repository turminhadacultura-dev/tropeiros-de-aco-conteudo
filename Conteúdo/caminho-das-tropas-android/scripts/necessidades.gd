class_name Necessidades
extends RefCounted

var dados: Dictionary

func _init(bolsa: Inventario) -> void:
	dados = bolsa.dados
	dados.merge({"fome": 1.0, "sede": 1.0, "frio": 1.0})

## Segundos de fome/sede/frio zerados entre uma perda de vida e outra.
const DRENO := 40.0
var _dreno_t := 0.0

## `fase` e `fogo` só importam para o frio: na geada (Fase 9) sem o poncho o
## calor cai (14 min até zero); perto do fogo ou fora da geada ele volta.
func passar(segundos: float, correndo: bool, fase := 0, fogo := false) -> void:
	var tempo := segundos * (1.25 if correndo else 1.0)
	dados.fome = maxf(0.0, dados.fome - tempo / 900.0)
	dados.sede = maxf(0.0, dados.sede - tempo / 720.0)
	if fogo:
		dados.frio = minf(1.0, dados.frio + segundos / 25.0)
	elif frio(fase):
		dados.frio = maxf(0.0, dados.frio - tempo / 840.0 * (1.0 - float(Inventario.premios.manta.efeito.reducao) if dados.bolsa.get("manta", 0) else 1.0))
	else:
		dados.frio = minf(1.0, dados.frio + segundos / 90.0)

func fraco() -> bool:
	return dados.fome <= 0 or dados.sede <= 0 or dados.frio <= 0

## Verdadeiro uma vez a cada `DRENO` segundos em que algum medidor está zerado:
## quem chama tira 1 de vida (sem deixar morrer: o `main` para em 1).
func dreno(segundos: float) -> bool:
	if not fraco():
		_dreno_t = 0.0
		return false
	_dreno_t += segundos
	if _dreno_t < DRENO:
		return false
	_dreno_t = 0.0
	return true

func frio(fase: int) -> bool:
	return fase == 9 and dados.equipado.get("roupa") != "inverno"

func ritmo(fase: int) -> float:
	return (0.82 if fraco() else 1.0) * (0.88 if frio(fase) else 1.0)
