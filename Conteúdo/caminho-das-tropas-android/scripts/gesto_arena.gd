extends SkeletonModifier3D
## Sobrepõe a intenção do golpe à passada original. O Godot restaura a pose base
## depois da avaliação do esqueleto, inclusive quando a animação está parada.
var chefe: Chefe
var fase: int
var ossos := {}
var eixos := {}
var tempo := 0.0
var levantar := 0.0
var baixar := 0.0
var pulso := 0.0
var anterior := ""
var lado := 1.0


func configurar(ch: Chefe, f: int, sinal: float) -> void:
	chefe = ch
	fase = f
	lado = sinal
	var sk := get_skeleton()
	for k in sk.get_bone_count():
		var nome := sk.get_bone_name(k).trim_suffix("_2").to_lower()
		ossos[nome] = k
		eixos[k] = sk.get_bone_global_rest(k).basis.orthonormalized().inverse() * Basis(Vector3.UP, PI)


func _process_modification_with_delta(delta: float) -> void:
	if not is_instance_valid(chefe) or not chefe.player:
		return
	if chefe.player.global_position.distance_squared_to(chefe.centro) > 2704.0:
		return
	var estado := chefe.estado
	if not chefe.pausado:
		tempo += delta
		if anterior == "aviso" and estado != anterior:
			pulso = 1.0
		anterior = estado
		pulso = move_toward(pulso, 0, delta * 3.1)
		var prepara := estado in ["aviso","saque","indo_pilar"]
		levantar = move_toward(levantar, float(prepara), delta * (2.4 if prepara else 6.5))
		var cai := estado in ["travado","atordoado","tonto","caindo","vencido"]
		baixar = move_toward(baixar, float(cai), delta * 2.7)
	var respira := sin(tempo*2.8)*0.04
	var aviso := smoothstep(0,1,levantar)
	var acao := sin(pulso*PI)
	match fase:
		1:
			_pose("nuca",Vector3(respira-.48*aviso-.62*baixar,.22*baixar*sin(tempo*6),0))
			_pose("dorso",Vector3(-.09*aviso,0,.045*sin(tempo*7)*baixar))
		3:
			_pose("tronco",Vector3(.22*aviso-.55*acao-.23*baixar,0,0))
			for s in [-1,1]:
				var sufixo := "_d" if s==1 else "_e"
				_pose("braco"+sufixo,Vector3(2.05*aviso+.48*acao,0,s*(.15+.28*aviso)))
				_pose("antebraco"+sufixo,Vector3(.36*aviso+.22*baixar,0,0))
			_pose("cabeca",Vector3(-.19*aviso-.31*baixar,respira,0))
		4:
			var alto := float(estado=="pulando")
			_pose("tronco",Vector3(-.3*aviso, .29*aviso,0))
			_pose("braco_d",Vector3(.34+1.32*aviso,0,.3+.65*alto))
			_pose("braco_e",Vector3(-.25+.75*aviso,0,-.26-.65*alto))
			_pose("perna_d",Vector3(.58*alto,0,0))
			_pose("canela_d",Vector3(-.92*alto,0,0))
		6:
			_pose("braco_d",Vector3(1.65*aviso+.5*acao,-.34*aviso,.2+.22*aviso))
			_pose("antebraco_d",Vector3(.65*aviso-.46*acao,0,0))
			_pose("tronco",Vector3(-.32*acao-.25*baixar,.57*aviso-.38*acao,0))
			_pose("cabeca",Vector3(respira,-.31*aviso+.25*sin(tempo*2),0))
		7:
			var asa := sin(tempo*(5.2+chefe.ato*.8))
			for s in [-1,1]:
				var sufixo := "_d1" if s==1 else "_e1"
				_pose("asa"+sufixo,Vector3(0,.15*s*aviso,s*(.18*asa+.31*aviso-.44*baixar)))
			_pose("pescoco",Vector3(-.38*aviso-.35*baixar,0,0))
			_pose("cauda",Vector3(.14*asa,0,0))
		8:
			_pose("corpo",Vector3(-.22*baixar, lado*(.28*aviso-.12*acao),0))
			_pose("braco_d",Vector3(1.12*aviso+.42*acao,0,.12*aviso))
			_pose("cotovelo",Vector3(.33*aviso+.42*acao,0,0))
			_pose("revolver",Vector3(1.28*aviso+.65*acao,0,0))
			_pose("cabeca",Vector3(-.17*aviso,-lado*.2*aviso,0))
		9:
			var uivo := chefe.ataque == "nevasca"
			_pose("pescoco",Vector3((.6 if uivo else -.34)*aviso-.45*baixar,0,0))
			_pose("cabeca",Vector3(respira+.24*acao,.12*sin(tempo*3),0))
			_pose("cauda",Vector3(-.31*aviso,.25*sin(tempo*5),0))
			_pose("corpo",Vector3(-.14*aviso,0,0))
		10:
			_pose("braco_d",Vector3(1.64*aviso+.53*acao,0,.3+.38*aviso))
			_pose("braco_e",Vector3(.84*aviso,0,-.24-.87*aviso))
			_pose("tronco",Vector3(-.38*baixar-.26*acao,.24*aviso,0))
			_pose("cabeca",Vector3(.16*aviso-.16*baixar,respira,0))


func _pose(nome: String, angulo: Vector3) -> void:
	if not ossos.has(nome):
		return
	var k: int = ossos[nome]
	var sk := get_skeleton()
	var eixo: Basis = eixos[k]
	var giro := (eixo * Basis.from_euler(angulo) * eixo.inverse()).get_rotation_quaternion()
	sk.set_bone_pose_rotation(k, (sk.get_bone_pose_rotation(k)*giro).normalized())
