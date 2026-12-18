extends RefCounted
## Exercita as ações com uma arena temporária. Nenhuma alteração nas flags da campanha.
const Ciclo = preload("res://scripts/chefe_ciclo.gd")

static func exercitar(c: Combate) -> bool:
	var ch := c.chefe
	var p := c.player
	ch.ia = false
	c.estado = "luta"
	ch.comecar()
	ch.avisos_visiveis(false)
	ch.avisos_visiveis(true)
	c._barra.show()
	ch.bolsa = Inventario.new({})
	match c.fase_id:
		1:
			var z := ch as ChefeZeEspora
			p.global_position = z.troncos[0]
			z.interagir()
			p.global_position = z.troncos[1]
			z.interagir()
			if z._outro != 1 or not is_instance_valid(z._linha):
				return false
			z.global_position = (z.troncos[0]+z.troncos[1])*0.5
			z.estado = "investida"
			z._investir(0.0)
			if not z.vulneravel() or z._no != -1:
				return false
			z.interagir()
			p.global_position = z.troncos[2]
			z.interagir()
			return z._outro == 2
		2:
			var cal := ch as ChefeCaldeira
			p.global_position = cal.alavanca_pos + c.rumo * 5
			cal.forcar("arrancada", p.global_position)
			cal.interagir()
			p.camera.look_at(cal.alavanca_pos)
			var chave := cal.chave
			return cal._freio and cal._sinal > 0 and cal.ferramenta("laco", 8) and chave != cal.chave
		3:
			var g := ch as ChefeGuardiao
			var alvo: Vector3 = g.pilares[0].pos
			p.global_position = alvo + c.rumo * 1.7
			g.recarga.soco = 0
			if not g.golpe_cenario(p.global_position, -c.rumo):
				return false
			p.global_position = c.centro
			g._ir_ao_pilar(0.01)
			return g._eco and g.estado in ["indo_pilar","aviso"]
		4:
			var r := ch as ChefeReflexo
			r.ato = 3
			r.ia = true
			r._chamada_salto = 0
			p.gravity_mult = 0.5
			r._process(0.01)
			r.ia = false
			return r._imitar > 0 and r.estado == "pulando"
	var ciclo := ch as Ciclo
	ciclo.arena.show()
	p.global_position = ciclo.arena.pecas[0].global_position
	if c.fase_id == 7:
		ch.ato = 2
		ch.forcar("mergulho",p.global_position)
	if ch.foco(p.global_position,p.forward()).is_empty():
		return false
	ch.interagir()
	match c.fase_id:
		10:
			p.global_position = c.centro
			ciclo._atividade(0.1)
			if not ch.vulneravel() or not ciclo.arena.usados.has(0):
				return false
			for k in 52:
				ciclo._atividade(0.1)
			return ch.ferramenta("ampulheta",0) and not ch.ferramenta("ampulheta",0)
		8:
			if not ch.vulneravel() or not ciclo.arena.usados.has(0):
				return false
			ciclo._retomar()
			p.global_position = ciclo.arena.pecas[2].global_position
			ch.interagir()
			ch.golpe_cenario(p.global_position,p.forward())
			if ciclo.arena.usados.has(2):
				return false
			ch.interagir()
			ciclo._atividade(1.5)
			return ch.golpe_cenario(p.global_position,p.forward()) and ch.vulneravel() and ciclo.arena.usados.has(2)
		5: return ch.vulneravel() and ciclo.arena.usados.has(0)
		6: return ciclo._distracao > 0 and ciclo._ruido() == 0
		7: return ch.vulneravel() and is_instance_valid(ciclo.arena.feixe)
		9:
			ch.ato = 2
			ch.forcar("nevasca",p.global_position)
			ciclo._abre(false)
			if ciclo.arena.quente(p.global_position):
				return false
			ch.interagir()
			ch.forcar("investida_gelo",p.global_position)
			return ciclo.arena.quente(p.global_position) and ciclo._abre(false)
	return false
