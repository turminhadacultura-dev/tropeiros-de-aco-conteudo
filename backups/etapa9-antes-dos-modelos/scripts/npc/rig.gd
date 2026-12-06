class_name Rig
extends Node3D
## Base dos personagens montados por peças (primitivas low-poly).
## Tudo é projetado no "espaço do corpo" (y para cima, -Z para frente) e
## convertido para o espaço local de cada articulação (pivô).

static var _mats := {}

var phase := 0.0
var _quarter := 0


static func mat(c: Color, rough: float = 0.85, emissive: float = 0.0) -> StandardMaterial3D:
	var key := c.to_html() + str(rough) + str(emissive)
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if emissive > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emissive
	_mats[key] = m
	return m


static func capsule(r: float, h: float, c: Color) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = maxf(h, r * 2.0)
	m.radial_segments = 10
	m.rings = 3
	m.material = mat(c)
	return m


static func cyl(rt: float, rb: float, h: float, c: Color, seg: int = 10) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = rt
	m.bottom_radius = rb
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	m.material = mat(c)
	return m


static func sphere(r: float, h: float, c: Color, seg: int = 12) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = seg
	m.rings = maxi(seg / 2, 4)
	m.material = mat(c)
	return m


static func box(size: Vector3, c: Color) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	m.material = mat(c)
	return m


## Transformação no espaço do corpo com o eixo Y da peça apontando para `dir`.
static func along(center: Vector3, dir: Vector3) -> Transform3D:
	return Transform3D(Basis(Quaternion(Vector3.UP, dir.normalized())), center)


## Cria um pivô. `parent_xf` e `xf` estão no espaço do corpo.
func piv(parent: Node3D, parent_xf: Transform3D, xf: Transform3D) -> Node3D:
	var n := Node3D.new()
	n.transform = parent_xf.affine_inverse() * xf
	parent.add_child(n)
	return n


func part(parent: Node3D, parent_xf: Transform3D, mesh: Mesh, xf: Transform3D, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = (parent_xf.affine_inverse() * xf).scaled_local(scl)
	parent.add_child(mi)
	return mi


## Avança o ciclo de passada pela distância percorrida. Devolve true a cada
## quarto de ciclo (para sons de passo).
func advance(dist: float, stride: float) -> bool:
	phase += dist / stride * TAU
	var q := int(floor(phase / (PI * 0.5)))
	if q != _quarter:
		_quarter = q
		return true
	return false
