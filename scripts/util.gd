class_name Util
# Piezas low poly compartidas: un material por color, luz por vértice.
static var _materiales := {}
static var _cajas := {}

static func material(color: Color, sin_luz := false) -> StandardMaterial3D:
	var clave := [color, sin_luz]
	if not _materiales.has(clave):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if sin_luz else BaseMaterial3D.SHADING_MODE_PER_VERTEX
		_materiales[clave] = m
	return _materiales[clave]

static func caja(padre: Node3D, tam: Vector3, pos: Vector3, color: Color, sin_luz := false) -> MeshInstance3D:
	if not _cajas.has(tam):
		var malla := BoxMesh.new()
		malla.size = tam
		_cajas[tam] = malla
	var nodo := MeshInstance3D.new()
	nodo.mesh = _cajas[tam]
	nodo.material_override = material(color, sin_luz)
	nodo.position = pos
	padre.add_child(nodo)
	return nodo

static func sombra(padre: Node3D, tam: Vector2) -> MeshInstance3D:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.55))
	g.set_color(1, Color(0, 0, 0, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var malla := PlaneMesh.new()
	malla.size = tam
	var nodo := MeshInstance3D.new()
	nodo.mesh = malla
	nodo.material_override = m
	padre.add_child(nodo)
	return nodo
