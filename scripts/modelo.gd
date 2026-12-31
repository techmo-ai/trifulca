class_name Modelo
# Formas low poly con caras planas, hechas por anillos: sirven para ropa, cabezas y armas.
static var _mats := {}
const CHALECO := Color(0.24, 0.3, 0.36)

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
			caja(n, Vector3(0.007, 0.022, 0.012), Vector3(0, 0.142, -0.2), Color(1, 0.55, 0.1))
			for x in [-0.0135, 0.0135]:
				caja(n, Vector3(0.011, 0.022, 0.014), Vector3(x, 0.143, 0.045), goma)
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
			for x in [-0.017, 0.017]:
				caja(n, Vector3(0.01, 0.036, 0.03), Vector3(x, 0.16, 0.02), goma)
			caja(n, Vector3(0.009, 0.04, 0.012), Vector3(0, 0.153, -0.42), Color(1, 0.55, 0.1))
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
			for x in [-0.016, 0.016]:
				caja(n, Vector3(0.01, 0.042, 0.03), Vector3(x, 0.153, -0.02), goma)
			caja(n, Vector3(0.009, 0.056, 0.012), Vector3(0, 0.139, -0.72), Color(1, 0.55, 0.1))
		"espada":
			poner(n, torno([[0.0, 0.012, 0.045], [0.5, 0.012, 0.062, 0.012], [0.66, 0.01, 0.05, 0.02], [0.8, 0.003, 0.008, 0.05]], 4), Vector3(0, 0, -0.13), claro.lightened(0.25), Vector3(-90, 0, 0), borde)
			caja(n, Vector3(0.05, 0.19, 0.035), Vector3(0, 0, -0.12), Color(0.85, 0.62, 0.2), Vector3.ZERO, borde)
			tubo(n, 0.022, 0.022, -0.11, 0.11, 0.0, Color(0.6, 0.16, 0.18), 8, borde)
			for z in [-0.07, -0.02, 0.03, 0.08]:
				tubo(n, 0.026, 0.026, z - 0.008, z + 0.008, 0.0, goma)
			tubo(n, 0.036, 0.03, 0.1, 0.15, 0.0, Color(0.85, 0.62, 0.2), 6, borde)
		"escopeta":
			poner(n, torno([[0.0, 0.032, 0.045], [0.34, 0.034, 0.085, 0.045]], 8), Vector3(0, 0.06, -0.02), madera, Vector3(90, 0, 0), borde)
			caja(n, Vector3(0.05, 0.13, 0.065), Vector3(0, -0.02, 0.02), madera, Vector3(-24, 0, 0), borde)
			caja(n, Vector3(0.085, 0.11, 0.24), Vector3(0, 0.08, -0.13), claro.darkened(0.15), Vector3.ZERO, borde)
			tubo(n, 0.034, 0.034, -0.74, -0.24, 0.112, metal, 8, borde)
			tubo(n, 0.028, 0.028, -0.62, -0.24, 0.052, metal, 8, borde)
			tubo(n, 0.05, 0.05, -0.54, -0.34, 0.052, madera, 8, borde)
			for z in [-0.38, -0.44, -0.5]:
				tubo(n, 0.054, 0.054, z - 0.008, z + 0.008, 0.052, Color(0.4, 0.22, 0.1))
			for k in 4:
				tubo(n, 0.014, 0.014, -0.02, 0.05, 0.0, Color(0.8, 0.22, 0.18), 6).position = Vector3(0.055, 0.1 , -0.05 - k * 0.04)
			caja(n, Vector3(0.012, 0.03, 0.014), Vector3(0, 0.152, -0.72), Color(1, 0.55, 0.1))
			for x in [-0.018, 0.018]:
				caja(n, Vector3(0.011, 0.04, 0.03), Vector3(x, 0.152, -0.05), goma)
		"bazooca":
			caja(n, Vector3(0.05, 0.16, 0.07), Vector3(0, -0.02, 0.02), goma, Vector3(-12, 0, 0), borde)
			caja(n, Vector3(0.05, 0.15, 0.06), Vector3(0, -0.01, -0.3), goma, Vector3(8, 0, 0), borde)
			tubo(n, 0.082, 0.082, -0.55, 0.45, 0.15, Color(0.3, 0.44, 0.34), 10, borde)
			tubo(n, 0.115, 0.084, -0.68, -0.53, 0.15, Color(0.88, 0.5, 0.16), 10, borde)
			tubo(n, 0.084, 0.13, 0.43, 0.6, 0.15, metal, 10, borde)
			for z in [-0.4, 0.3]:
				tubo(n, 0.09, 0.09, z - 0.025, z + 0.025, 0.15, Color(0.95, 0.8, 0.25), 10)
			caja(n, Vector3(0.03, 0.07, 0.08), Vector3(-0.09, 0.225, -0.2), metal, Vector3.ZERO, borde)
			for x in [-0.118, -0.062]: # marco de la mira, al costado del tubo
				caja(n, Vector3(0.007, 0.066, 0.012), Vector3(x, 0.29, -0.235), goma)
			for y in [0.26, 0.32]:
				caja(n, Vector3(0.063, 0.007, 0.012), Vector3(-0.09, y, -0.235), goma)
			caja(n, Vector3(0.008, 0.1, 0.012), Vector3(-0.09, 0.24, -0.5), Color(1, 0.55, 0.1))
		"minigun":
			caja(n, Vector3(0.05, 0.15, 0.07), Vector3(0, -0.02, 0.04), goma, Vector3(-10, 0, 0), borde)
			caja(n, Vector3(0.15, 0.16, 0.34), Vector3(0, 0.1, -0.02), Color(0.34, 0.38, 0.3), Vector3.ZERO, borde)
			tubo(n, 0.1, 0.1, -0.26, -0.18, 0.1, metal, 10, borde)
			for k in 6:
				var g := TAU * k / 6.0
				tubo(n, 0.02, 0.02, -0.86, -0.24, 0.1 + cos(g) * 0.062, claro, 6).position.x = sin(g) * 0.062
			for z in [-0.5, -0.82]:
				tubo(n, 0.09, 0.09, z - 0.018, z + 0.018, 0.1, metal, 10, borde)
			caja(n, Vector3(0.12, 0.17, 0.2), Vector3(-0.13, 0.02, 0.0), Color(0.42, 0.47, 0.3), Vector3.ZERO, borde)
			for k in 3:
				caja(n, Vector3(0.05, 0.03, 0.05), Vector3(-0.09, 0.14, -0.05 + k * 0.05), Color(0.95, 0.72, 0.2))
			caja(n, Vector3(0.03, 0.03, 0.2), Vector3(0, 0.24, -0.12), goma, Vector3.ZERO, borde)
			for z in [-0.2, -0.04]:
				caja(n, Vector3(0.03, 0.07, 0.03), Vector3(0, 0.2, z), goma)
		"lanzagranadas":
			caja(n, Vector3(0.05, 0.14, 0.07), Vector3(0, -0.03, 0.02), goma, Vector3(-16, 0, 0), borde)
			caja(n, Vector3(0.07, 0.09, 0.2), Vector3(0, 0.07, 0.0), metal, Vector3.ZERO, borde)
			tubo(n, 0.095, 0.095, -0.27, -0.08, 0.07, Color(0.36, 0.42, 0.26), 6, borde)
			for k in 6:
				var g := TAU * k / 6.0
				tubo(n, 0.024, 0.024, -0.278, -0.268, 0.07 + cos(g) * 0.058, goma, 6).position.x = sin(g) * 0.058
			tubo(n, 0.046, 0.046, -0.58, -0.26, 0.11, metal, 8, borde)
			tubo(n, 0.054, 0.054, -0.62, -0.56, 0.11, Color(0.92, 0.55, 0.15), 8, borde)
			caja(n, Vector3(0.045, 0.14, 0.05), Vector3(0, -0.02, -0.34), goma, Vector3(6, 0, 0), borde)
			caja(n, Vector3(0.045, 0.1, 0.22), Vector3(0, 0.05, 0.2), goma, Vector3.ZERO, borde)
			for x in [-0.018, 0.018]:
				caja(n, Vector3(0.011, 0.04, 0.03), Vector3(x, 0.175, -0.05), goma)
			caja(n, Vector3(0.01, 0.036, 0.012), Vector3(0, 0.172, -0.55), Color(1, 0.55, 0.1))
		"lanzallamas":
			caja(n, Vector3(0.05, 0.14, 0.07), Vector3(0, -0.03, 0.02), goma, Vector3(-16, 0, 0), borde)
			caja(n, Vector3(0.08, 0.1, 0.3), Vector3(0, 0.07, -0.05), metal, Vector3.ZERO, borde)
			tubo(n, 0.075, 0.075, -0.12, 0.24, -0.06, Color(0.78, 0.2, 0.14), 8, borde).position.x = 0.09 # garrafa
			tubo(n, 0.079, 0.079, 0.02, 0.07, -0.06, Color(0.95, 0.8, 0.25), 8).position.x = 0.09
			tubo(n, 0.034, 0.034, -0.66, -0.18, 0.09, metal, 7, borde)
			tubo(n, 0.062, 0.05, -0.76, -0.62, 0.09, goma, 8, borde)
			tubo(n, 0.014, 0.014, -0.74, -0.3, 0.025, Color(0.85, 0.65, 0.25), 5)
			caja(n, Vector3(0.05, 0.1, 0.06), Vector3(0, 0.0, -0.32), goma, Vector3.ZERO, borde)
			caja(n, Vector3(0.01, 0.05, 0.012), Vector3(0, 0.175, -0.6), Color(1, 0.55, 0.1))
		"granada":
			poner(n, torno([[-0.1, 0.05, 0.05], [0.02, 0.065, 0.065], [0.09, 0.045, 0.045], [0.13, 0.01, 0.01]], 8), Vector3.ZERO, Color(0.36, 0.42, 0.26), Vector3(-90, 0, 0), borde)
			tubo(n, 0.068, 0.068, -0.04, 0.0, 0.0, Color(0.95, 0.75, 0.2))
		"ballesta":
			caja(n, Vector3(0.045, 0.06, 0.62), Vector3(0, 0.02, -0.12), madera, Vector3.ZERO, borde)
			caja(n, Vector3(0.05, 0.13, 0.05), Vector3(0, -0.05, 0.02), goma, Vector3(-14, 0, 0))
			caja(n, Vector3(0.05, 0.11, 0.1), Vector3(0, 0.0, 0.2), madera)
			for x in [-1.0, 1.0]:
				caja(n, Vector3(0.24, 0.035, 0.04), Vector3(0.12 * x, 0.04, -0.4), claro, Vector3(0, -22 * x, 0), borde)
				caja(n, Vector3(0.012, 0.012, 0.32), Vector3(0.115 * x, 0.045, -0.24), Color(0.9, 0.88, 0.8), Vector3(0, 46 * x, 0))
			tubo(n, 0.012, 0.012, -0.5, -0.05, 0.065, Color(0.85, 0.75, 0.4))
			caja(n, Vector3(0.03, 0.035, 0.1), Vector3(0, 0.1, 0.02), goma)
		"laser":
			var luz := Color(0.35, 0.95, 1.0)
			caja(n, Vector3(0.07, 0.13, 0.5), Vector3(0, 0.03, -0.1), Color(0.86, 0.88, 0.92), Vector3.ZERO, borde)
			caja(n, Vector3(0.05, 0.14, 0.06), Vector3(0, -0.08, 0.05), goma, Vector3(-14, 0, 0))
			caja(n, Vector3(0.06, 0.12, 0.16), Vector3(0, 0.0, 0.22), claro, Vector3.ZERO, borde)
			for k in 4:
				caja(n, Vector3(0.085, 0.02, 0.05), Vector3(0, 0.03, -0.02 - k * 0.09), luz)
			tubo(n, 0.022, 0.03, -0.72, -0.35, 0.04, claro)
			for k in 3:
				tubo(n, 0.05, 0.05, -0.45 - k * 0.1, -0.42 - k * 0.1, 0.04, luz)
			caja(n, Vector3(0.03, 0.04, 0.12), Vector3(0, 0.12, -0.05), goma)
		"motosierra":
			var rojo := Color(0.88, 0.32, 0.1)
			caja(n, Vector3(0.05, 0.05, 0.16), Vector3(0, 0.0, 0.04), goma, Vector3.ZERO, borde)
			caja(n, Vector3(0.14, 0.17, 0.26), Vector3(0, 0.0, -0.15), rojo, Vector3.ZERO, borde)
			caja(n, Vector3(0.15, 0.05, 0.16), Vector3(0, 0.08, -0.13), rojo.darkened(0.35), Vector3.ZERO, borde)
			for x in [-0.07, 0.07]: # manija de adelante
				caja(n, Vector3(0.025, 0.16, 0.025), Vector3(x, 0.13, -0.2), goma)
			caja(n, Vector3(0.17, 0.025, 0.03), Vector3(0, 0.21, -0.2), goma, Vector3.ZERO, borde)
			caja(n, Vector3(0.03, 0.12, 0.72), Vector3(0, -0.02, -0.62), claro, Vector3.ZERO, borde)
			for k in 9:
				for y in [-0.085, 0.045]:
					caja(n, Vector3(0.034, 0.03, 0.035), Vector3(0, y, -0.32 - k * 0.075), goma, Vector3(35, 0, 0))
			tubo(n, 0.02, 0.02, -0.1, 0.0, 0.03, goma).position.x = 0.09
		"gravedad":
			var violeta := Color(0.75, 0.4, 1.0)
			poner(n, torno([[-0.25, 0.05, 0.05], [-0.15, 0.09, 0.09], [0.15, 0.08, 0.08], [0.25, 0.04, 0.04]], 8), Vector3(0, 0.02, -0.05), Color(0.82, 0.84, 0.9), Vector3(90, 0, 0), borde)
			caja(n, Vector3(0.05, 0.14, 0.06), Vector3(0, -0.1, 0.06), goma, Vector3(-14, 0, 0))
			poner(n, torno([[-0.07, 0.02, 0.02], [0.0, 0.085, 0.085], [0.07, 0.02, 0.02]], 8), Vector3(0, 0.02, -0.52), violeta)
			for k in 3: # garras
				var g := TAU * k / 3.0 + 0.5
				caja(n, Vector3(0.03, 0.03, 0.32), Vector3(cos(g) * 0.13, 0.02 + sin(g) * 0.13, -0.44), Color(0.5, 0.52, 0.62))
			for k in 3:
				tubo(n, 0.1, 0.1, -0.2 + k * 0.09, -0.17 + k * 0.09, 0.02, violeta)
		"confeti":
			for k in 4:
				tubo(n, 0.075 + 0.02 * k, 0.095 + 0.02 * k, -0.2 - 0.13 * k, -0.33 - 0.13 * k, 0.03, [Color(0.95, 0.25, 0.3), Color(1.0, 0.85, 0.25), Color(0.3, 0.75, 0.95), Color(0.7, 0.4, 0.95)][k])
			tubo(n, 0.15, 0.17, -0.7, -0.74, 0.03, Color(0.98, 0.96, 0.92))
			tubo(n, 0.07, 0.07, 0.18, -0.2, 0.03, Color(0.55, 0.25, 0.7))
			caja(n, Vector3(0.05, 0.14, 0.06), Vector3(0, -0.1, 0.05), goma, Vector3(-14, 0, 0))
			poner(n, torno([[-0.06, 0.02, 0.02], [0.0, 0.07, 0.07], [0.06, 0.02, 0.02]], 8), Vector3(0, 0.13, 0.05), Color(1.0, 0.2, 0.2))
		"mina":
			poner(n, torno([[0.0, 0.17, 0.17], [0.05, 0.19, 0.19], [0.08, 0.1, 0.1]], 10), Vector3.ZERO, Color(0.25, 0.28, 0.2))
			poner(n, torno([[0.0, 0.07, 0.07], [0.05, 0.05, 0.05]], 8), Vector3(0, 0.08, 0), Color(1.0, 0.2, 0.12))
			for k in 4:
				caja(n, Vector3(0.05, 0.03, 0.05), Vector3(cos(k * PI / 2) * 0.17, 0.04, sin(k * PI / 2) * 0.17), Color(0.95, 0.75, 0.15))
		"mochila":
			caja(n, Vector3(0.12, 0.34, 0.1), Vector3.ZERO, Color(0.3, 0.32, 0.36))
			for x in [-0.12, 0.12]:
				poner(n, torno([[-0.3, 0.1, 0.1], [-0.2, 0.06, 0.06], [-0.18, 0.09, 0.09], [0.16, 0.09, 0.09], [0.28, 0.01, 0.01]], 8), Vector3(x, 0, 0.04), Color(0.9, 0.3, 0.14))
		"molotov":
			poner(n, torno([[-0.11, 0.045, 0.045], [0.03, 0.048, 0.048], [0.08, 0.02, 0.02], [0.15, 0.018, 0.018]], 8), Vector3.ZERO, Color(0.25, 0.5, 0.25), Vector3.ZERO, borde)
			caja(n, Vector3(0.05, 0.09, 0.03), Vector3(0.0, 0.18, 0.01), Color(0.92, 0.88, 0.78), Vector3(0, 0, 14))
			poner(n, torno([[0.0, 0.03, 0.03], [0.05, 0.035, 0.035], [0.13, 0.004, 0.004]], 6), Vector3(0, 0.21, 0), Color(1.0, 0.6, 0.12))
		"hacha":
			tubo(n, 0.024, 0.024, -0.72, 0.16, 0.0, madera.lightened(0.1), 7, borde)
			for z in [0.1, 0.04, -0.02]:
				tubo(n, 0.029, 0.029, z - 0.02, z + 0.02, 0.0, goma)
			caja(n, Vector3(0.05, 0.13, 0.11), Vector3(0, 0, -0.66), Color(0.78, 0.16, 0.13), Vector3.ZERO, borde)
			caja(n, Vector3(0.036, 0.09, 0.16), Vector3(0, -0.1, -0.66), Color(0.78, 0.16, 0.13), Vector3.ZERO, borde)
			caja(n, Vector3(0.018, 0.05, 0.22), Vector3(0, -0.165, -0.66), claro.lightened(0.3), Vector3.ZERO, borde)
			caja(n, Vector3(0.03, 0.12, 0.035), Vector3(0, 0.11, -0.66), claro, Vector3.ZERO, borde)
		"misil":
			poner(n, torno([[-0.28, 0.05, 0.05], [0.0, 0.07, 0.07], [0.12, 0.07, 0.07], [0.27, 0.015, 0.015]], 8), Vector3.ZERO, Color(0.85, 0.24, 0.2), Vector3(-90, 0, 0), borde)
			tubo(n, 0.074, 0.074, -0.06, -0.01, 0.0, Color(0.96, 0.93, 0.85))
			for k in 4:
				var eje := Node3D.new()
				eje.rotation.z = k * PI / 2 + PI / 4
				n.add_child(eje)
				caja(eje, Vector3(0.012, 0.12, 0.13), Vector3(0, 0.09, 0.22), Color(0.95, 0.8, 0.25), Vector3(-20, 0, 0))
			for z in [0.05, 0.09]:
				caja(n, Vector3(0.03, 0.05, 0.02), Vector3(0, 0.055, z), goma)
		"bate":
			poner(n, torno([[-0.16, 0.034, 0.034], [-0.13, 0.034, 0.034], [-0.12, 0.02, 0.02], [0.2, 0.024, 0.024], [0.48, 0.048, 0.048], [0.72, 0.052, 0.052], [0.76, 0.036, 0.036]], 9), Vector3.ZERO, madera.lightened(0.15), Vector3(-90, 0, 0), borde)
			for z in [0.06, 0.0, -0.06, -0.12]:
				tubo(n, 0.028, 0.028, z - 0.022, z + 0.022, 0.0, Color(0.15, 0.5, 0.55))
			for z in [-0.52, -0.6]:
				tubo(n, 0.055, 0.055, z - 0.012, z + 0.012, 0.0, claro)
	return n

# --- Piezas unidas: una sola malla, con el color en cada vértice ---
static var borde_activo := true
static var _unido: StandardMaterial3D
static var _borde: StandardMaterial3D
static var _armas := {}

static func material_unido() -> StandardMaterial3D:
	if _unido == null:
		_unido = StandardMaterial3D.new()
		_unido.vertex_color_use_as_albedo = true
		_unido.vertex_color_is_srgb = true
		_unido.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		_borde = StandardMaterial3D.new()
		_borde.albedo_color = Color(0.07, 0.06, 0.1)
		_borde.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_borde.cull_mode = BaseMaterial3D.CULL_FRONT
		_borde.grow = true
		_borde.grow_amount = 0.012
		poner_borde(borde_activo)
	return _unido

static var _liso: StandardMaterial3D
static func material_liso() -> StandardMaterial3D:
	if _liso == null:
		_liso = material_unido().duplicate()
		_liso.next_pass = null
	return _liso

# El borde negro dibuja cada modelo dos veces: se puede apagar en PCs lentas.
static func poner_borde(si: bool) -> void:
	borde_activo = si
	material_unido().next_pass = _borde if si else null

# Agrega una pieza a st, en el espacio "t". hueso < 0: sin esqueleto.
static func sumar(st: SurfaceTool, pieza: MeshInstance3D, t: Transform3D, hueso := -1) -> void:
	var d := pieza.mesh.surface_get_arrays(0)
	var puntos: PackedVector3Array = d[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = d[Mesh.ARRAY_NORMAL]
	var indices = d[Mesh.ARRAY_INDEX] if d[Mesh.ARRAY_INDEX] != null else range(puntos.size())
	var color: Color = pieza.material_override.albedo_color
	for i in indices:
		st.set_color(color)
		st.set_normal((t.basis * normales[i]).normalized())
		if hueso >= 0:
			st.set_bones(PackedInt32Array([hueso, 0, 0, 0]))
			st.set_weights(PackedFloat32Array([1, 0, 0, 0]))
		st.add_vertex(t * puntos[i])

static func arma_unida(tipo: String, borde := true) -> MeshInstance3D:
	if not _armas.has(tipo):
		var n := _poder(int(tipo.right(1))) if tipo.begins_with("poder") else _botiquin() if tipo == "botiquin" else (_municion() if tipo == "municion" else (_chaleco() if tipo == "chaleco" else arma(tipo)))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for p: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			var t := p.transform
			var padre := p.get_parent() as Node3D
			while padre != n:
				t = padre.transform * t
				padre = padre.get_parent() as Node3D
			sumar(st, p, t)
		st.index()
		_armas[tipo] = st.commit()
		n.free()
	var m := MeshInstance3D.new()
	m.mesh = _armas[tipo]
	m.material_override = material_unido() if borde else material_liso()
	return m

# Arma con los dos antebrazos del personaje, para la vista en primera persona. Una sola malla.
static var _vistas := {}
static func arma_en_mano(tipo: String, estilo: String, apoyo: Vector3) -> Mesh:
	var clave := tipo + estilo
	if _vistas.has(clave):
		return _vistas[clave]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := arma(tipo)
	for p in n.get_children():
		if p is MeshInstance3D and (tipo == "bazooca" or (p.transform * p.mesh.get_aabb()).end.z < 0.2): # sin culata: taparía la mira
			sumar(st, p, p.transform)
	n.free()
	var c := Cuerpo.new(estilo)
	for l in [["_d", Vector3(0.005, -0.03, 0.035), Vector3(-0.45, 0.5, -0.75)], ["_i", apoyo, Vector3(0.55, 0.45, -0.7)]]:
		# El antebrazo va del codo a la mano: su -Y local apunta en esa dirección.
		var y: Vector3 = -l[2].normalized()
		var x := y.cross(Vector3.FORWARD).normalized()
		var base := Basis(x, y, x.cross(y))
		var codo := Transform3D(base, l[1] + y * c.m.ante)
		for nombre in ["codo", "mano"]:
			var t := codo if nombre == "codo" else codo * Transform3D(Basis(), Vector3(0, -c.m.ante, 0))
			for p in c.j[nombre + l[0]].get_children():
				if p is MeshInstance3D:
					sumar(st, p, t * p.transform)
	c.free()
	_vistas[clave] = st.commit()
	return _vistas[clave]

static func _botiquin() -> Node3D:
	var n := Node3D.new()
	caja(n, Vector3(0.42, 0.3, 0.2), Vector3.ZERO, Color(0.95, 0.93, 0.88))
	for z in [-0.105, 0.105]:
		caja(n, Vector3(0.2, 0.065, 0.02), Vector3(0, 0, z), Color(0.2, 0.68, 0.4))
		caja(n, Vector3(0.065, 0.2, 0.02), Vector3(0, 0, z), Color(0.2, 0.68, 0.4))
	caja(n, Vector3(0.16, 0.05, 0.05), Vector3(0, 0.17, 0), Color(0.3, 0.3, 0.33))
	return n

static func _chaleco() -> Node3D:
	var n := Node3D.new()
	poner(n, torno([[-0.2, 0.19, 0.12], [0.0, 0.23, 0.14], [0.16, 0.22, 0.13], [0.24, 0.12, 0.09]], 8), Vector3.ZERO, CHALECO)
	for s in [-1.0, 1.0]:
		caja(n, Vector3(0.12, 0.1, 0.05), Vector3(0.08 * s, -0.08, -0.14), CHALECO.darkened(0.3))
	caja(n, Vector3(0.2, 0.05, 0.02), Vector3(0, 0.08, -0.145), Color(0.95, 0.85, 0.3))
	poner(n, torno([[0.3, 0.19, 0.2], [0.36, 0.17, 0.18], [0.46, 0.11, 0.12], [0.49, 0.02, 0.02]], 9), Vector3.ZERO, CHALECO.darkened(0.12)) # el casco
	return n

# Lo que se agarra para tener un poder: las boleadoras, una pluma y un colmillo, sobre su disco.
static func _poder(cual: int) -> Node3D:
	var n := Node3D.new()
	var tono: Color = [Color(0.95, 0.6, 0.2), Color(0.3, 0.9, 0.65), Color(0.6, 0.35, 0.2), Color(0.45, 0.72, 0.25)][cual - 1]
	poner(n, torno([[-0.3, 0.26, 0.26], [-0.24, 0.26, 0.26]], 10), Vector3.ZERO, tono)
	poner(n, torno([[-0.24, 0.19, 0.19], [-0.22, 0.19, 0.19]], 10), Vector3.ZERO, Color(0.98, 0.96, 0.88))
	match cual:
		1:
			for k in 3:
				var g := TAU * k / 3.0
				var p := Vector3(cos(g) * 0.15, -0.08, sin(g) * 0.15)
				poner(n, torno([[-0.07, 0.03, 0.03], [0.0, 0.075, 0.075], [0.07, 0.03, 0.03]], 7), p, Color(0.35, 0.2, 0.12))
				caja(n, Vector3(0.03, 0.3, 0.03), Vector3(cos(g) * 0.08, 0.1, sin(g) * 0.08), Color(0.9, 0.78, 0.5), Vector3(rad_to_deg(sin(g)) * -0.4, 0, rad_to_deg(cos(g)) * 0.4))
		2:
			for k in 6:
				for s in [-1.0, 1.0]:
					caja(n, Vector3(0.15 - 0.015 * k, 0.05, 0.02), Vector3((0.06 - 0.005 * k) * s, -0.1 + 0.08 * k, 0), tono if k % 2 else Color(0.72, 0.2, 0.6), Vector3(0, 0, 38 * s))
			caja(n, Vector3(0.02, 0.6, 0.03), Vector3(0, 0.08, 0), Color(0.98, 0.96, 0.88))
		3:
			for k in 5:
				poner(n, torno([[0.0, 0.085 - 0.015 * k, 0.085 - 0.015 * k], [0.14, 0.072 - 0.015 * k, 0.072 - 0.015 * k]], 7), Vector3(-0.12 + 0.012 * k * k, -0.2 + 0.115 * k, 0), Color(0.97, 0.93, 0.8), Vector3(0, 0, -6 * k))
		4: # el choclo
			for k in 5:
				poner(n, torno([[0.0, 0.1 - 0.012 * k, 0.1 - 0.012 * k], [0.05, 0.13 - 0.018 * k, 0.13 - 0.018 * k], [0.1, 0.1 - 0.018 * k, 0.1 - 0.018 * k]], 8), Vector3(0, -0.14 + 0.1 * k, 0), Color(1.0, 0.82, 0.2).darkened(0.07 * (k % 2)))
			for s in [-1.0, 1.0]:
				caja(n, Vector3(0.05, 0.4, 0.16), Vector3(0.13 * s, -0.04, 0), tono, Vector3(0, 0, -16 * s))
				caja(n, Vector3(0.16, 0.34, 0.05), Vector3(0, -0.07, 0.13 * s), tono.darkened(0.12), Vector3(16 * s, 0, 0))
	return n

static func _municion() -> Node3D:
	var n := Node3D.new()
	caja(n, Vector3(0.4, 0.24, 0.24), Vector3.ZERO, Color(0.33, 0.4, 0.24))
	caja(n, Vector3(0.42, 0.05, 0.26), Vector3(0, 0.12, 0), Color(0.24, 0.3, 0.18))
	for x in [-0.1, 0.0, 0.1]:
		caja(n, Vector3(0.05, 0.13, 0.27), Vector3(x, -0.01, 0), Color(0.95, 0.72, 0.2))
	return n

static func triangulos(n: Node) -> int:
	var t := 0
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		t += m.mesh.get_faces().size() / 3
	return t
