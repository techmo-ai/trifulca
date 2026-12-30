class_name Modelo
# Formas low poly con caras planas, hechas por anillos: sirven para ropa, cabezas y armas.
static var _mats := {}

# anillos: [altura, radio_x, radio_z, corrimiento_z]. Cierra las dos puntas.
static func torno(anillos: Array, lados := 8) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var filas := []
	for a in anillos:
		var fila: Array[Vector3] = []
		for i in lados:
			var g := TAU * (i + 0.5) / lados
			fila.append(Vector3(sin(g) * a[1], a[0], cos(g) * a[2] + (a[3] if a.size() > 3 else 0.0)))
		filas.append(fila)
	for f in filas.size() - 1:
		for i in lados:
			var j := (i + 1) % lados
			_cara(st, filas[f][i], filas[f + 1][i], filas[f + 1][j])
			_cara(st, filas[f][i], filas[f + 1][j], filas[f][j])
	for i in range(1, lados - 1):
		_cara(st, filas[0][0], filas[0][i], filas[0][i + 1])
		_cara(st, filas[-1][0], filas[-1][i + 1], filas[-1][i])
	return st.commit()

static func _cara(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var n := (c - a).cross(b - a)
	if n.length() < 0.0000001:
		return
	for v in [a, b, c]:
		st.set_normal(n.normalized())
		st.add_vertex(v)

static func material(color: Color, borde := 0.0) -> StandardMaterial3D:
	var k := [color, borde]
	if not _mats.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.9
		if borde > 0.0:
			var b := StandardMaterial3D.new()
			b.albedo_color = Color(0.07, 0.06, 0.1)
			b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			b.cull_mode = BaseMaterial3D.CULL_FRONT
			b.grow = true
			b.grow_amount = borde
			m.next_pass = b
		_mats[k] = m
	return _mats[k]

static func poner(padre: Node3D, malla: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO, borde := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.material_override = material(color, borde)
	n.position = pos
	n.rotation_degrees = rot
	padre.add_child(n)
	return n

static func caja(padre: Node3D, tam: Vector3, pos: Vector3, color: Color, rot := Vector3.ZERO, borde := 0.0) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = tam
	return poner(padre, b, pos, color, rot, borde)

# Tubo a lo largo de Z, de z0 (adelante, negativo) a z1.
static func tubo(padre: Node3D, r0: float, r1: float, z0: float, z1: float, y: float, color: Color, lados := 8, borde := 0.0) -> MeshInstance3D:
	return poner(padre, torno([[0.0, r1, r1], [z1 - z0, r0, r0]], lados), Vector3(0, y, z1), color, Vector3(-90, 0, 0), borde)

# Armas: apuntan a -Z, con el origen en la empuñadura.
static func arma(tipo: String, borde := 0.0) -> Node3D:
	var n := Node3D.new()
	var metal := Color(0.23, 0.25, 0.3)
	var claro := Color(0.5, 0.53, 0.58)
	var goma := Color(0.12, 0.12, 0.14)
	var madera := Color(0.62, 0.36, 0.17)
	match tipo:
		"pistola":
			caja(n, Vector3(0.05, 0.15, 0.075), Vector3(0, -0.03, 0.01), madera, Vector3(-14, 0, 0), borde)
			caja(n, Vector3(0.055, 0.045, 0.25), Vector3(0, 0.065, -0.07), metal, Vector3.ZERO, borde)
			caja(n, Vector3(0.062, 0.05, 0.27), Vector3(0, 0.11, -0.075), claro, Vector3.ZERO, borde)
			for z in [0.0, 0.02, 0.04]:
				caja(n, Vector3(0.066, 0.036, 0.008), Vector3(0, 0.11, z), metal)
			tubo(n, 0.016, 0.016, -0.235, -0.2, 0.11, goma)
			caja(n, Vector3(0.012, 0.025, 0.016), Vector3(0, 0.146, -0.195), goma)
			caja(n, Vector3(0.04, 0.02, 0.016), Vector3(0, 0.143, 0.045), goma)
			caja(n, Vector3(0.018, 0.012, 0.085), Vector3(0, -0.005, -0.075), metal)
			caja(n, Vector3(0.018, 0.05, 0.012), Vector3(0, 0.018, -0.115), metal)
		"subfusil":
			caja(n, Vector3(0.05, 0.15, 0.07), Vector3(0, -0.03, 0.01), goma, Vector3(-12, 0, 0), borde)
			caja(n, Vector3(0.075, 0.1, 0.36), Vector3(0, 0.095, -0.1), Color(0.72, 0.5, 0.16), Vector3.ZERO, borde)
			tubo(n, 0.034, 0.034, -0.45, -0.28, 0.1, metal, 8, borde)
			for z in [-0.32, -0.37, -0.42]:
				tubo(n, 0.041, 0.041, z - 0.01, z + 0.01, 0.1, goma)
			caja(n, Vector3(0.05, 0.27, 0.07), Vector3(0, -0.08, -0.19), metal, Vector3(8, 0, 0), borde)
			caja(n, Vector3(0.054, 0.03, 0.078), Vector3(0, -0.215, -0.21), goma, Vector3(8, 0, 0))
			for y in [0.06, 0.13]:
				caja(n, Vector3(0.02, 0.018, 0.2), Vector3(0, y, 0.17), claro)
			caja(n, Vector3(0.045, 0.15, 0.025), Vector3(0, 0.08, 0.27), goma, Vector3.ZERO, borde)
			caja(n, Vector3(0.03, 0.03, 0.05), Vector3(0, 0.16, 0.02), goma)
			caja(n, Vector3(0.012, 0.045, 0.014), Vector3(0, 0.15, -0.42), goma)
		"rifle":
			caja(n, Vector3(0.05, 0.14, 0.07), Vector3(0, -0.03, 0.02), madera, Vector3(-18, 0, 0), borde)
			caja(n, Vector3(0.07, 0.1, 0.34), Vector3(0, 0.085, -0.1), metal, Vector3.ZERO, borde)
			caja(n, Vector3(0.082, 0.085, 0.26), Vector3(0, 0.08, -0.38), madera, Vector3.ZERO, borde)
			for z in [-0.31, -0.38, -0.45]:
				caja(n, Vector3(0.086, 0.02, 0.035), Vector3(0, 0.095, z), Color(0.4, 0.22, 0.1))
			tubo(n, 0.02, 0.02, -0.78, -0.5, 0.095, metal, 8, borde)
			tubo(n, 0.034, 0.034, -0.85, -0.76, 0.095, goma, 8, borde)
			caja(n, Vector3(0.045, 0.13, 0.085), Vector3(0, -0.02, -0.17), goma, Vector3(10, 0, 0), borde)
			caja(n, Vector3(0.045, 0.1, 0.085), Vector3(0, -0.12, -0.2), goma, Vector3(26, 0, 0), borde)
			poner(n, torno([[0.0, 0.035, 0.05], [0.3, 0.036, 0.085, 0.03]], 8), Vector3(0, 0.07, 0.06), madera, Vector3(90, 0, 0), borde)
			caja(n, Vector3(0.065, 0.17, 0.025), Vector3(0, 0.04, 0.37), goma)
			tubo(n, 0.03, 0.026, -0.2, 0.03, 0.18, goma, 8, borde)
			tubo(n, 0.024, 0.024, -0.205, -0.2, 0.18, Color(0.3, 0.75, 0.8))
			for z in [-0.14, -0.03]:
				caja(n, Vector3(0.02, 0.04, 0.03), Vector3(0, 0.145, z), metal)
		"bate":
			poner(n, torno([[-0.16, 0.034, 0.034], [-0.13, 0.034, 0.034], [-0.12, 0.02, 0.02], [0.2, 0.024, 0.024], [0.48, 0.048, 0.048], [0.72, 0.052, 0.052], [0.76, 0.036, 0.036]], 9), Vector3.ZERO, madera.lightened(0.15), Vector3(-90, 0, 0), borde)
			for z in [0.06, 0.0, -0.06, -0.12]:
				tubo(n, 0.028, 0.028, z - 0.022, z + 0.022, 0.0, Color(0.15, 0.5, 0.55))
			for z in [-0.52, -0.6]:
				tubo(n, 0.055, 0.055, z - 0.012, z + 0.012, 0.0, claro)
	return n

static func triangulos(n: Node) -> int:
	var t := 0
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		t += m.mesh.get_faces().size() / 3
	return t
