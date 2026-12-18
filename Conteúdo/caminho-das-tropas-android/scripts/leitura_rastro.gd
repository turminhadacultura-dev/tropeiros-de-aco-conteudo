extends RefCounted
## Só lê sinais próximos. Não conhece a posição do esconderijo.
var entradas: Array[Vector3] = []
var rastros: Array[PackedVector3Array] = []
var pista := -1
var ultima := -1
var na_picada := false
var perdeu := false
var engano := false

func observar(i: int, pos: Vector3, falsos: Array[Vector3]) -> void:
	if pista != i:
		pista = i
		ultima = -1
		na_picada = false
		perdeu = false
		engano = false
	if i < 0:
		return
	engano = false
	var perto := pos.distance_squared_to(entradas[i]) <= 3.0 * 3.0
	var sinais := rastros[i]
	if perto:
		ultima = -1
		na_picada = true
		perdeu = false
		return
	for falso in falsos:
		if pos.distance_squared_to(falso) <= 3.0 * 3.0:
			engano = true
			na_picada = false
			ultima = -1
			perdeu = false
			return
	var menor := INF
	for j in sinais.size():
		var d := pos.distance_squared_to(sinais[j])
		menor = minf(menor, d)
		if d <= 4.0 * 4.0:
			ultima = j
			na_picada = true
	if na_picada:
		var distancia := minf(menor, pos.distance_squared_to(entradas[i]))
		perdeu = distancia > 17.0 * 17.0
		if distancia > 32.0 * 32.0:
			na_picada = false
			ultima = -1
			perdeu = false
