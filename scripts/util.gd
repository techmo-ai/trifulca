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
	nodo.visibility_range_end = 60.0 # más lejos no se nota, y cada una es una orden de dibujo
	padre.add_child(nodo)
	return nodo

# Une en una sola malla las cajas hijas directas (con luz) de un nodo.
# Muchas piezas quietas entre sí pasan a costar una sola orden de dibujo.
static var _material_unido: StandardMaterial3D

static func material_unido() -> StandardMaterial3D:
	if _material_unido == null:
		_material_unido = StandardMaterial3D.new()
		_material_unido.vertex_color_use_as_albedo = true
		_material_unido.vertex_color_is_srgb = true
		_material_unido.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	return _material_unido

static func unir(padre: Node3D, piezas: Array[MeshInstance3D] = []) -> void:
	if piezas.is_empty():
		for h in padre.get_children():
			if h is MeshInstance3D and h.mesh is BoxMesh:
				piezas.append(h)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var usadas: Array[MeshInstance3D] = []
	for pieza in piezas:
		var m: StandardMaterial3D = pieza.material_override
		if m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			continue
		var t := pieza.transform
		var n := pieza.get_parent() as Node3D
		while n != padre:
			t = n.transform * t
			n = n.get_parent() as Node3D
		var datos := pieza.mesh.surface_get_arrays(0)
		var normales: PackedVector3Array = datos[Mesh.ARRAY_NORMAL]
		var puntos: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
		var orden: Variant = datos[Mesh.ARRAY_INDEX]
		for i in (range(puntos.size()) if orden == null else orden):
			st.set_color(m.albedo_color)
			st.set_normal((t.basis * normales[i]).normalized())
			st.add_vertex(t * puntos[i])
		usadas.append(pieza)
	if usadas.is_empty():
		return
	st.index()
	var unida := MeshInstance3D.new()
	unida.mesh = st.commit()
	unida.material_override = material_unido()
	padre.add_child(unida)
	for pieza in usadas:
		pieza.queue_free()
