class_name Chapa
# Formas de los vehículos: perfiles de costado estirados a lo ancho, todo unido en una malla. El frente mira a -Z.
static var _mallas := {}

static func malla(tipo: String) -> MeshInstance3D:
	if not _mallas.has(tipo):
		var n := Node3D.new()
		match tipo:
			"auto": _auto(n)
			"militar": _militar(n)
			"bici": _bici(n)
			"helicoptero": _helicoptero(n)
			"rotor": _hacer_rotor(n)
			"rueda": _rueda(n)
			"paracaidas": _paracaidas(n)
			"moto de agua": _moto_agua(n)
			"lancha": _lancha(n)
			"yate": _yate(n)
			"yate grande": _yate_grande(n)
			"torreta": _torreta(n)
			"buggy": _buggy(n)
			"camion": _camion(n)
			"halcon": _halcon(n)
			"platillo": _platillo(n)
			"madre": _madre(n)
			"moto gp 0", "moto gp 1", "moto gp 2", "moto gp 3", "moto gp 4": _moto_gp(n, [Color(0.93, 0.28, 0.12), Color(0.12, 0.4, 0.86), Color(0.98, 0.76, 0.1), Color(0.16, 0.66, 0.36), Color(0.6, 0.26, 0.74)][int(tipo.right(1))])
			"orugas": _orugas(n)
			"excavadora": _excavadora(n)
			"pala": _pala(n)
			"demoledora": _demoledora(n)
			"bola": _bola(n)
			"aplanadora": _aplanadora(n)
			"rodillo": _rodillo(n)
		_mallas[tipo] = Rompibles._fundir(n)
	var m := MeshInstance3D.new()
	m.mesh = _mallas[tipo]
	m.material_override = Util.material_unido()
	return m

# puntos: [z, y, medio ancho] recorriendo el contorno visto de costado.
static func perfil(n: Node3D, puntos: Array, color: Color, x := 0.0) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var contorno := PackedVector2Array()
	var medio := Vector3.ZERO
	for p in puntos:
		contorno.append(Vector2(p[0], p[1]))
		medio += Vector3(x, p[1], p[0]) / puntos.size()
	var en := func(i: int, s: float) -> Vector3:
		var p: Array = puntos[i % puntos.size()]
		return Vector3(x + p[2] * s, p[1], p[0])
	var tri := Geometry2D.triangulate_polygon(contorno)
	var cara := func(a: Vector3, b: Vector3, c: Vector3, hacia: Vector3) -> void:
		var normal := (c - a).cross(b - a)
		if normal.length() < 0.000001:
			return
		var l := [a, b, c] if normal.dot(hacia) > 0.0 else [a, c, b]
		normal = normal.normalized() * signf(normal.dot(hacia))
		for v in l:
			st.set_normal(normal)
			st.add_vertex(v)
	for i in range(0, tri.size(), 3):
		for s in [-1.0, 1.0]:
			cara.call(en.call(tri[i], s), en.call(tri[i + 1], s), en.call(tri[i + 2], s), Vector3(s, 0, 0))
	var area := 0.0
	for i in contorno.size():
		area += contorno[i].cross(contorno[(i + 1) % contorno.size()])
	for i in puntos.size():
		var a: Vector3 = en.call(i, -1.0)
		var b: Vector3 = en.call(i + 1, -1.0)
		var d := b - a
		var afuera := Vector3(0, -d.z, d.y) * signf(area) # hacia afuera del contorno
		cara.call(a, b, en.call(i + 1, 1.0), afuera)
		cara.call(a, en.call(i + 1, 1.0), en.call(i, 1.0), afuera)
	_poner(n, st.commit(), color)

static func _poner(n: Node3D, m: Mesh, color: Color, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	var h := MeshInstance3D.new()
	h.mesh = m
	h.material_override = Util.material(color)
	h.position = pos
	h.rotation = rot
	n.add_child(h)
	return h

static func _c(n: Node3D, tam: Vector3, pos: Vector3, color: Color, rot := Vector3.ZERO) -> void:
	Util.caja(n, tam, pos, color).rotation = rot

static func _barra(n: Node3D, a: Vector3, b: Vector3, r: float, color: Color, lados := 5) -> void:
	var d := b - a
	var h := _poner(n, Modelo.torno([[0.0, r, r], [d.length(), r, r]], lados), color, a)
	h.basis = Basis(Quaternion(Vector3.UP, d.normalized())) if absf(d.normalized().y) < 0.999 else Basis.IDENTITY
	if d.y < -0.999 * d.length():
		h.position = b

# Mide 1 de radio y 1 de ancho: cada vehículo la estira.
static func _rueda(n: Node3D) -> void:
	var goma := Color(0.1, 0.1, 0.11)
	var de_lado := Vector3(0, 0, PI / 2)
	_poner(n, Modelo.torno([[-0.48, 0.86, 0.86], [-0.36, 1.0, 1.0], [0.36, 1.0, 1.0], [0.48, 0.86, 0.86]], 12), goma, Vector3.ZERO, de_lado)
	_poner(n, Modelo.torno([[-0.52, 0.6, 0.6], [0.52, 0.6, 0.6]], 10), Color(0.68, 0.7, 0.74), Vector3.ZERO, de_lado)
	_poner(n, Modelo.torno([[-0.55, 0.2, 0.2], [0.55, 0.2, 0.2]], 6), Color(0.3, 0.31, 0.34), Vector3.ZERO, de_lado)
	for k in 5: # rayos: se nota que gira
		var g := TAU * k / 5.0
		_c(n, Vector3(1.08, 0.36, 0.14), Vector3(0, cos(g) * 0.4, sin(g) * 0.4), Color(0.3, 0.31, 0.34), Vector3(g, 0, 0))

# Cupé deportiva de los 70, con franjas.
static func _auto(n: Node3D) -> void:
	var pintura := Color(0.86, 0.24, 0.14)
	var oscuro := Color(0.1, 0.1, 0.12)
	var vidrio := Color(0.2, 0.28, 0.36)
	var cromo := Color(0.78, 0.8, 0.84)
	perfil(n, [[-2.12, 0.44, 0.84], [-2.18, 0.66, 0.88], [-2.05, 0.8, 0.88], [-0.85, 0.96, 0.92], [1.45, 0.98, 0.94], [2.08, 0.92, 0.88], [2.16, 0.7, 0.88], [2.06, 0.42, 0.84], [1.78, 0.34, 0.86], [-1.8, 0.34, 0.86]], pintura)
	perfil(n, [[-0.92, 0.95, 0.82], [-0.18, 1.4, 0.68], [0.78, 1.42, 0.68], [1.72, 0.97, 0.8]], vidrio)
	perfil(n, [[-0.24, 1.38, 0.71], [-0.14, 1.45, 0.67], [0.76, 1.47, 0.67], [0.86, 1.4, 0.71]], pintura)
	for s in [-1.0, 1.0]:
		perfil(n, [[0.66, 0.95, 0.02], [0.52, 1.42, 0.02], [0.8, 1.42, 0.02], [1.16, 0.95, 0.02]], pintura, 0.755 * s) # parante
		perfil(n, [[-1.0, 0.95, 0.025], [-0.22, 1.42, 0.02], [-0.13, 1.42, 0.02], [-0.86, 0.95, 0.025]], pintura, 0.75 * s)
		_c(n, Vector3(0.24, 0.015, 1.24), Vector3(0.22 * s, 0.885, -1.5), Color(0.95, 0.93, 0.86), Vector3(-0.132, 0, 0)) # franjas
		_c(n, Vector3(0.24, 0.015, 0.92), Vector3(0.22 * s, 1.47, 0.32), Color(0.95, 0.93, 0.86))
		for z in [-1.32, 1.3]: # guardabarros
			_poner(n, Modelo.torno([[-0.08, 0.47, 0.47], [0.05, 0.45, 0.45]], 12), oscuro, Vector3(0.9 * s, 0.38, z), Vector3(0, 0, PI / 2))
			perfil(n, [[z - 0.52, 0.42, 0.06], [z - 0.44, 0.74, 0.07], [z - 0.2, 0.92, 0.07], [z + 0.2, 0.92, 0.07], [z + 0.44, 0.74, 0.07], [z + 0.52, 0.42, 0.06], [z + 0.44, 0.42, 0.05], [z + 0.36, 0.66, 0.05], [z + 0.16, 0.81, 0.05], [z - 0.16, 0.81, 0.05], [z - 0.36, 0.66, 0.05], [z - 0.44, 0.42, 0.05]], pintura.darkened(0.12), 0.93 * s)
		_c(n, Vector3(0.012, 0.42, 0.015), Vector3(0.945 * s, 0.72, -0.62), pintura.darkened(0.45))
		_c(n, Vector3(0.012, 0.42, 0.015), Vector3(0.945 * s, 0.72, 0.6), pintura.darkened(0.45))
		_c(n, Vector3(0.03, 0.035, 0.16), Vector3(0.95 * s, 0.84, 0.4), cromo)
		_c(n, Vector3(0.05, 0.09, 1.7), Vector3(0.92 * s, 0.38, 0.0), oscuro)
		_c(n, Vector3(0.18, 0.1, 0.1), Vector3(0.94 * s, 1.04, -0.62), pintura.darkened(0.2)) # espejo
		for x in [0.42, 0.68]: # faros dobles
			_poner(n, Modelo.torno([[0.0, 0.11, 0.11], [0.05, 0.1, 0.1]], 8), Color(1, 0.96, 0.75), Vector3(x * s, 0.67, -2.17), Vector3(-PI / 2, 0, 0))
		_c(n, Vector3(0.46, 0.12, 0.05), Vector3(0.56 * s, 0.76, 2.13), Color(0.95, 0.12, 0.1))
		_poner(n, Modelo.torno([[0.0, 0.05, 0.05], [0.16, 0.05, 0.05]], 6), cromo, Vector3(0.5 * s, 0.36, 2.05), Vector3(PI / 2, 0, 0))
	_c(n, Vector3(1.66, 0.24, 0.06), Vector3(0, 0.67, -2.14), oscuro)
	for k in 5:
		_c(n, Vector3(0.5, 0.012, 0.03), Vector3(0, 0.59 + k * 0.04, -2.18), cromo.darkened(0.2))
	_c(n, Vector3(1.78, 0.12, 0.14), Vector3(0, 0.47, -2.2), cromo)
	_c(n, Vector3(1.78, 0.12, 0.14), Vector3(0, 0.5, 2.18), cromo)
	_c(n, Vector3(0.44, 0.16, 0.03), Vector3(0, 0.62, 2.18), Color(0.92, 0.92, 0.88))
	_c(n, Vector3(0.7, 0.07, 0.5), Vector3(0, 0.95, -1.2), pintura.darkened(0.25), Vector3(-0.13, 0, 0)) # toma de aire
	perfil(n, [[1.72, 0.94, 0.86], [1.98, 1.12, 0.86], [2.1, 1.12, 0.86], [2.02, 0.92, 0.86]], pintura.darkened(0.1)) # alerón

# Todoterreno militar con lona y rueda de auxilio.
static func _militar(n: Node3D) -> void:
	var verde := Color(0.36, 0.41, 0.24)
	var hondo := verde.darkened(0.3)
	var negro := Color(0.12, 0.13, 0.12)
	var lona := Color(0.5, 0.47, 0.32)
	perfil(n, [[-2.0, 0.5, 0.78], [-2.0, 1.04, 0.78], [-0.75, 1.14, 0.84], [2.0, 1.14, 0.88], [2.04, 0.5, 0.88], [1.8, 0.42, 0.84], [-1.8, 0.42, 0.78]], verde)
	perfil(n, [[-0.72, 1.12, 0.84], [-0.52, 1.7, 0.8], [-0.44, 1.7, 0.8], [-0.62, 1.12, 0.84]], Color(0.2, 0.27, 0.3))
	perfil(n, [[-0.5, 1.66, 0.86], [-0.4, 1.84, 0.8], [1.9, 1.86, 0.82], [2.04, 1.64, 0.88], [2.04, 1.12, 0.89], [0.72, 1.12, 0.89], [0.62, 1.64, 0.88]], lona)
	for z in [0.4, 1.1, 1.8]:
		_c(n, Vector3(1.72, 0.03, 0.06), Vector3(0, 1.86, z), lona.darkened(0.25))
	for s in [-1.0, 1.0]:
		for z in [-1.35, 1.3]:
			perfil(n, [[z - 0.68, 0.62, 0.17], [z - 0.52, 1.0, 0.17], [z + 0.52, 1.0, 0.17], [z + 0.68, 0.62, 0.17], [z + 0.6, 0.6, 0.17], [z + 0.46, 0.92, 0.17], [z - 0.46, 0.92, 0.17], [z - 0.6, 0.6, 0.17]], hondo, 0.95 * s)
			_poner(n, Modelo.torno([[-0.12, 0.5, 0.5], [0.04, 0.48, 0.48]], 12), negro, Vector3(0.8 * s, 0.42, z), Vector3(0, 0, PI / 2))
		_c(n, Vector3(0.2, 0.06, 1.3), Vector3(0.95 * s, 0.5, 0), hondo)
		_c(n, Vector3(0.02, 0.5, 0.02), Vector3(0.895 * s, 0.85, -0.5), hondo)
		_c(n, Vector3(0.02, 0.5, 0.02), Vector3(0.895 * s, 0.85, 0.55), hondo)
		_poner(n, Modelo.torno([[0.0, 0.15, 0.15], [0.08, 0.13, 0.13]], 8), Color(1, 0.95, 0.75), Vector3(0.52 * s, 0.84, -2.0), Vector3(-PI / 2, 0, 0))
		_c(n, Vector3(0.16, 0.1, 0.04), Vector3(0.76 * s, 0.86, 2.05), Color(0.9, 0.12, 0.1))
		_c(n, Vector3(0.26, 0.5, 0.36), Vector3(0.78 * s, 1.02, 2.12), Color(0.42, 0.46, 0.28)) # bidones
		_c(n, Vector3(0.012, 0.2, 0.44), Vector3(0.9 * s, 0.86, 0.95), Color(0.92, 0.9, 0.8)) # número
		_c(n, Vector3(0.016, 0.12, 0.09), Vector3(0.9 * s, 0.86, 0.85), verde)
		_c(n, Vector3(0.016, 0.12, 0.09), Vector3(0.9 * s, 0.86, 1.05), verde)
		_barra(n, Vector3(0.5 * s, 0.5, -2.1), Vector3(0.5 * s, 1.0, -2.1), 0.035, negro)
	for k in 7:
		_c(n, Vector3(0.06, 0.32, 0.03), Vector3(-0.27 + k * 0.09, 0.8, -2.01), negro)
	_c(n, Vector3(1.8, 0.16, 0.14), Vector3(0, 0.55, -2.08), negro)
	_c(n, Vector3(1.8, 0.14, 0.12), Vector3(0, 0.55, 2.08), negro)
	_poner(n, Modelo.torno([[-0.13, 0.36, 0.36], [0.13, 0.36, 0.36]], 12), negro, Vector3(0, 1.1, 2.2), Vector3(PI / 2, 0, 0))
	_poner(n, Modelo.torno([[-0.15, 0.2, 0.2], [0.15, 0.2, 0.2]], 8), verde, Vector3(0, 1.1, 2.2), Vector3(PI / 2, 0, 0))
	_barra(n, Vector3(-0.8, 1.1, 1.9), Vector3(-0.8, 2.9, 2.0), 0.012, negro, 4)

static func _bici(n: Node3D) -> void:
	var c := Color(0.14, 0.62, 0.78)
	var gris := Color(0.72, 0.74, 0.78)
	var negro := Color(0.12, 0.12, 0.13)
	var caja := Vector3(0, 0.33, 0.08)
	var asiento := Vector3(0, 0.78, 0.26)
	var frente := Vector3(0, 0.76, -0.34)
	_barra(n, caja, asiento, 0.026, c)
	_barra(n, caja, frente, 0.032, c)
	_barra(n, asiento + Vector3(0, -0.06, -0.02), frente, 0.026, c)
	for s in [-0.05, 0.05]:
		_barra(n, caja + Vector3(s, 0, 0), Vector3(s, 0.35, 0.55), 0.016, c)
		_barra(n, asiento + Vector3(0, -0.06, 0), Vector3(s, 0.35, 0.55), 0.016, c)
		_barra(n, frente + Vector3(s, -0.05, 0), Vector3(s, 0.35, -0.55), 0.02, gris)
	_barra(n, frente + Vector3(0, -0.08, -0.02), frente + Vector3(0, 0.24, 0.07), 0.02, gris)
	_barra(n, Vector3(-0.28, 1.02, -0.24), Vector3(0.28, 1.02, -0.24), 0.017, gris)
	for s in [-1.0, 1.0]:
		_barra(n, Vector3(0.2 * s, 1.02, -0.24), Vector3(0.31 * s, 1.02, -0.22), 0.026, negro)
		_barra(n, caja + Vector3(0.06 * s, 0, 0), caja + Vector3(0.07 * s, -0.14 * s, 0.09 * s), 0.014, gris)
		_c(n, Vector3(0.1, 0.03, 0.09), caja + Vector3(0.12 * s, -0.14 * s, 0.09 * s), negro)
	_barra(n, asiento, asiento + Vector3(0, 0.1, 0.03), 0.018, gris)
	perfil(n, [[0.1, 0.9, 0.025], [0.12, 0.94, 0.03], [0.42, 0.95, 0.09], [0.42, 0.9, 0.08]], negro)
	_poner(n, Modelo.torno([[-0.01, 0.1, 0.1], [0.01, 0.1, 0.1]], 10), gris, caja + Vector3(0.05, 0, 0), Vector3(0, 0, PI / 2))
	for z in [-0.55, 0.55]:
		_c(n, Vector3(0.07, 0.015, 0.4), Vector3(0, 0.73, z), c.darkened(0.2))

static func _helicoptero(n: Node3D) -> void:
	var verde := Color(0.3, 0.36, 0.25)
	var hondo := verde.darkened(0.28)
	var vidrio := Color(0.32, 0.5, 0.58)
	var negro := Color(0.13, 0.14, 0.14)
	perfil(n, [[-2.35, 0.75, 0.42], [-2.2, 0.52, 0.6], [-1.3, 0.38, 0.86], [1.2, 0.4, 0.88], [1.9, 0.9, 0.6], [1.9, 1.8, 0.5], [1.2, 2.12, 0.7], [-0.7, 2.12, 0.74], [-1.5, 1.72, 0.72], [-2.2, 1.1, 0.52]], verde)
	perfil(n, [[-2.24, 1.06, 0.545], [-1.53, 1.72, 0.735], [-0.86, 2.06, 0.75], [-0.72, 1.34, 0.86], [-1.5, 1.0, 0.8]], vidrio)
	_c(n, Vector3(0.05, 0.05, 1.5), Vector3(0, 1.72, -1.5), verde, Vector3(-0.62, 0, 0))
	perfil(n, [[1.7, 1.12, 0.36], [1.7, 1.78, 0.36], [5.0, 1.72, 0.13], [5.0, 1.46, 0.13]], verde)
	perfil(n, [[4.6, 1.6, 0.05], [5.15, 2.75, 0.05], [5.5, 2.75, 0.05], [5.2, 1.4, 0.05]], hondo)
	perfil(n, [[4.4, 1.62, 0.75], [4.4, 1.68, 0.75], [4.8, 1.68, 0.7], [4.8, 1.62, 0.7]], hondo)
	perfil(n, [[-0.7, 2.1, 0.42], [-0.45, 2.45, 0.34], [1.0, 2.45, 0.34], [1.7, 2.0, 0.3]], hondo)
	_barra(n, Vector3(0, 2.4, 0), Vector3(0, 2.8, 0), 0.08, negro, 6)
	for s in [-1.0, 1.0]:
		_c(n, Vector3(0.03, 1.1, 1.2), Vector3(0.87 * s, 1.16, 0.25), hondo) # puerta
		_c(n, Vector3(0.035, 0.4, 0.8), Vector3(0.87 * s, 1.45, 0.2), vidrio)
		_c(n, Vector3(0.036, 0.1, 0.5), Vector3(0.75 * s, 1.3, 1.45), Color(0.92, 0.9, 0.8))
		_barra(n, Vector3(0.95 * s, 0.06, -1.7), Vector3(0.95 * s, 0.06, 1.4), 0.05, negro)
		_barra(n, Vector3(0.95 * s, 0.06, -1.7), Vector3(0.95 * s, 0.2, -1.95), 0.05, negro)
		for z in [-0.95, 0.75]:
			_barra(n, Vector3(0.95 * s, 0.06, z), Vector3(0.6 * s, 0.5, z), 0.04, negro)
		_c(n, Vector3(0.7, 0.07, 0.45), Vector3(1.1 * s, 0.95, 0.35), hondo) # alas cortas con tubos
		_poner(n, Modelo.torno([[-0.45, 0.13, 0.13], [0.45, 0.13, 0.13]], 7), negro, Vector3(1.35 * s, 0.8, 0.3), Vector3(PI / 2, 0, 0))
		_poner(n, Modelo.torno([[0.0, 0.11, 0.11], [0.4, 0.13, 0.13]], 7), negro, Vector3(0.36 * s, 2.25, 1.2), Vector3(PI / 2, 0, 0))
	for k in 5: # minigun bajo la trompa
		var g := TAU * k / 5.0
		_barra(n, Vector3(cos(g) * 0.06, 0.35 + sin(g) * 0.06, -1.9), Vector3(cos(g) * 0.06, 0.35 + sin(g) * 0.06, -2.75), 0.022, Color(0.5, 0.52, 0.56), 5)
	_poner(n, Modelo.torno([[-0.2, 0.14, 0.14], [0.2, 0.14, 0.14]], 8), negro, Vector3(0, 0.36, -1.8), Vector3(PI / 2, 0, 0))
	for k in 2:
		_c(n, Vector3(0.03, 1.3, 0.12), Vector3(0.14, 2.35, 5.3), negro, Vector3(k * PI / 2, 0, 0))

# Casco visto de arriba, estirado para arriba. Más angosto abajo. puntos: [x, z] de un solo lado, de la proa a la popa.
static func _casco(n: Node3D, lado: Array, y0: float, y1: float, color: Color, fondo: float, tapa: Color) -> void:
	var c := lado.duplicate()
	for k in range(lado.size() - 1, -1, -1):
		if lado[k][0] > 0.001:
			c.append([-lado[k][0], lado[k][1]])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var medio := Vector3(0, y1, (lado[0][1] + lado[-1][1]) * 0.5)
	for k in c.size():
		var a := Vector3(c[k][0], y1, c[k][1])
		var b := Vector3(c[(k + 1) % c.size()][0], y1, c[(k + 1) % c.size()][1])
		var a0 := Vector3(a.x * fondo, y0, lerpf(medio.z, a.z, 0.94))
		var b0 := Vector3(b.x * fondo, y0, lerpf(medio.z, b.z, 0.94))
		for t in [[a, b0, b], [a, a0, b0]]:
			var normal: Vector3 = (t[2] - t[0]).cross(t[1] - t[0]).normalized()
			if normal.dot((a + b) * 0.5 - medio) < 0.0:
				normal = -normal
				t = [t[0], t[2], t[1]]
			for v in t:
				st.set_normal(normal)
				st.add_vertex(v)
	_poner(n, st.commit(), color)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in c.size():
		for v in [medio, Vector3(c[k][0], y1, c[k][1]), Vector3(c[(k + 1) % c.size()][0], y1, c[(k + 1) % c.size()][1])]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	_poner(n, st.commit(), tapa)

static func _silla(n: Node3D, pos: Vector3, color: Color) -> void:
	_c(n, Vector3(0.52, 0.16, 0.5), pos + Vector3(0, -0.13, 0.02), color)
	_c(n, Vector3(0.52, 0.55, 0.12), pos + Vector3(0, 0.2, 0.3), color, Vector3(0.12, 0, 0))

static func _moto_agua(n: Node3D) -> void:
	var c := Color(0.96, 0.78, 0.12)
	var negro := Color(0.13, 0.13, 0.15)
	_casco(n, [[0.0, -1.55], [0.3, -1.2], [0.46, -0.5], [0.46, 1.2]], -0.25, 0.32, c, 0.5, c.lightened(0.25))
	perfil(n, [[-1.2, 0.3, 0.22], [-0.55, 0.78, 0.2], [-0.2, 0.8, 0.18], [0.0, 0.5, 0.2], [0.0, 0.3, 0.24]], c)
	perfil(n, [[-0.05, 0.3, 0.2], [0.0, 0.7, 0.18], [0.5, 0.72, 0.2], [1.0, 0.8, 0.18], [1.05, 0.3, 0.22]], negro)
	_c(n, Vector3(0.3, 0.2, 0.04), Vector3(0, 0.86, -0.42), Color(0.3, 0.45, 0.55), Vector3(-0.6, 0, 0))
	_barra(n, Vector3(-0.32, 1.02, -0.22), Vector3(0.32, 1.02, -0.22), 0.025, negro)
	_barra(n, Vector3(0, 0.7, -0.35), Vector3(0, 1.02, -0.22), 0.035, negro)
	for s in [-1.0, 1.0]:
		_c(n, Vector3(0.02, 0.1, 1.2), Vector3(0.44 * s, 0.2, 0.3), Color(0.86, 0.2, 0.2))

static func _lancha(n: Node3D) -> void:
	var rojo := Color(0.86, 0.2, 0.16)
	var blanco := Color(0.94, 0.94, 0.92)
	var negro := Color(0.13, 0.13, 0.15)
	_casco(n, [[0.0, -3.5], [0.5, -2.75], [0.92, -1.7], [1.05, -0.6], [1.05, 2.6]], -0.45, 0.42, rojo, 0.55, Color(0.72, 0.5, 0.3))
	perfil(n, [[-2.9, 0.4, 0.3], [-1.6, 0.66, 0.82], [-0.75, 0.74, 0.92], [-0.75, 0.4, 0.98]], blanco)
	perfil(n, [[-0.95, 0.72, 0.84], [-0.55, 1.22, 0.72], [-0.5, 1.22, 0.72], [-0.82, 0.72, 0.84]], Color(0.3, 0.48, 0.56))
	for s in [-1.0, 1.0]:
		_c(n, Vector3(0.12, 0.3, 3.4), Vector3(1.0 * s, 0.55, 0.95), blanco)
		_c(n, Vector3(0.02, 0.12, 3.2), Vector3(1.055 * s, 0.24, 0.9), blanco)
		_silla(n, Vector3(0.42 * s, 0.72, 0.1), blanco)
	_c(n, Vector3(1.6, 0.22, 0.5), Vector3(0, 0.62, 1.78), blanco)
	_c(n, Vector3(1.6, 0.5, 0.12), Vector3(0, 0.9, 2.08), blanco)
	_poner(n, Modelo.torno([[0.0, 0.17, 0.17], [0.03, 0.17, 0.17]], 10), negro, Vector3(0.42, 1.12, -0.42), Vector3(1.2, 0, 0))
	for s in [-0.4, 0.4]: # motores
		_c(n, Vector3(0.36, 0.55, 0.42), Vector3(s, 0.72, 2.75), negro)
		_c(n, Vector3(0.14, 0.7, 0.2), Vector3(s, 0.1, 2.8), Color(0.5, 0.52, 0.56))

static func _cubiertas(n: Node3D, clase: int) -> void:
	for c in Barco.DATOS[clase].cajas.slice(1): # el casco se dibuja con forma
		_c(n, c[0], c[1], c[2], Vector3(c[3], 0, 0))

static func _barandas(n: Node3D, puntos: Array) -> void:
	for k in puntos.size() - 1:
		_barra(n, puntos[k] + Vector3.UP * 0.75, puntos[k + 1] + Vector3.UP * 0.75, 0.03, Color(0.8, 0.82, 0.86), 4)
		_barra(n, puntos[k], puntos[k] + Vector3.UP * 0.75, 0.025, Color(0.8, 0.82, 0.86), 4)

static func _yate(n: Node3D) -> void:
	_casco(n, [[0.0, -6.7], [0.9, -5.7], [1.55, -4.2], [1.8, -2.2], [1.8, 4.4]], -0.7, 0.9, Barco.BLANCO, 0.6, Barco.MADERA)
	_cubiertas(n, Auto.Clase.YATE)
	_c(n, Vector3(2.54, 0.6, 2.9), Vector3(0, 1.95, 0.0), Barco.VIDRIO)
	_c(n, Vector3(2.2, 0.62, 0.05), Vector3(0, 1.95, -1.82), Barco.VIDRIO)
	_c(n, Vector3(2.8, 0.12, 4.2), Vector3(0, 2.62, 0.1), Barco.AZUL)
	for s in [-1.0, 1.0]:
		_c(n, Vector3(0.02, 0.16, 8.0), Vector3(1.79 * s, 0.5, 0.2), Barco.AZUL)
		_barandas(n, [Vector3(1.7 * s, 0.9, 4.2), Vector3(1.7 * s, 0.9, 2.0), Vector3(1.7 * s, 0.9, 0.0), Vector3(1.7 * s, 0.9, -2.2), Vector3(1.45 * s, 0.9, -4.2), Vector3(0.8 * s, 0.9, -5.7), Vector3(0, 0.9, -6.5)])
	_barra(n, Vector3(0, 2.6, 1.6), Vector3(0, 4.4, 1.9), 0.04, Barco.GRIS)

static func _yate_grande(n: Node3D) -> void:
	_casco(n, [[0.0, -14.2], [1.7, -12.4], [3.0, -9.6], [3.5, -6.0], [3.5, 8.6]], -1.0, 1.7, Barco.BLANCO, 0.62, Barco.MADERA)
	_cubiertas(n, Auto.Clase.YATE_GRANDE)
	for s in [-1.0, 1.0]:
		_c(n, Vector3(0.24, 0.9, 5.8), Vector3(2.4 * s, 3.1, -0.8), Barco.VIDRIO)
		_c(n, Vector3(1.0, 0.9, 0.24), Vector3(1.75 * s, 3.1, -4.7), Barco.VIDRIO)
		_c(n, Vector3(0.03, 0.3, 14.0), Vector3(3.45 * s, 1.0, 1.0), Barco.AZUL)
		for z in [-4.0, -1.0, 2.0, 5.0]: # ojos de buey
			_poner(n, Modelo.torno([[-0.05, 0.24, 0.24], [0.05, 0.24, 0.24]], 8), Barco.VIDRIO, Vector3(3.3 * s, 0.55, z), Vector3(0, 0, PI / 2))
		_barandas(n, [Vector3(3.4 * s, 1.7, 8.4), Vector3(3.4 * s, 1.7, 5.4), Vector3(3.4 * s, 1.7, 1.6), Vector3(3.4 * s, 1.7, -2.2), Vector3(3.4 * s, 1.7, -6.0), Vector3(2.9 * s, 1.7, -9.6), Vector3(1.6 * s, 1.7, -12.4), Vector3(0, 1.7, -14.0)])
		_barandas(n, [Vector3(2.4 * s, 4.4, -4.6), Vector3(2.4 * s, 4.4, -1.0), Vector3(2.4 * s, 4.4, 1.6)])
	_barandas(n, [Vector3(-2.4, 4.4, -4.6), Vector3(0, 4.4, -4.6), Vector3(2.4, 4.4, -4.6)])
	_c(n, Vector3(1.6, 0.8, 1.2), Vector3(0, 4.8, -3.6), Barco.AZUL)
	_barra(n, Vector3(0, 5.2, -3.6), Vector3(0, 7.6, -3.2), 0.07, Barco.GRIS)
	_c(n, Vector3(1.6, 0.12, 0.3), Vector3(0, 7.0, -3.3), Barco.GRIS)
	_c(n, Vector3(4.0, 0.03, 6.6), Vector3(0, 1.72, -0.8), Color(0.5, 0.16, 0.18)) # alfombra

# Ametralladora con escudo, sobre un pie. Gira entera.
static func _buggy(n: Node3D) -> void:
	var arena := Color(0.78, 0.6, 0.3)
	var negro := Color(0.13, 0.13, 0.14)
	var gris := Color(0.42, 0.44, 0.48)
	perfil(n, [[-1.85, 0.5, 0.55], [-1.7, 0.86, 0.6], [-0.7, 1.12, 0.78], [0.85, 1.14, 0.8], [1.8, 1.0, 0.74], [1.85, 0.46, 0.7], [1.5, 0.34, 0.7], [-1.4, 0.34, 0.6]], arena)
	perfil(n, [[-0.74, 1.1, 0.66], [-0.3, 1.62, 0.56], [0.74, 1.64, 0.58], [0.95, 1.12, 0.7]], Color(0.16, 0.2, 0.25))
	perfil(n, [[-0.36, 1.58, 0.6], [-0.28, 1.7, 0.58], [0.74, 1.72, 0.6], [0.82, 1.58, 0.62]], arena.darkened(0.2))
	for s in [-1.0, 1.0]:
		_barra(n, Vector3(0.6 * s, 1.1, -0.85), Vector3(0.6 * s, 1.72, -0.25), 0.05, negro)
		_barra(n, Vector3(0.6 * s, 1.72, -0.25), Vector3(0.62 * s, 1.74, 0.8), 0.05, negro)
		_barra(n, Vector3(0.62 * s, 1.74, 0.8), Vector3(0.7 * s, 1.0, 1.7), 0.05, negro)
		_barra(n, Vector3(0.86 * s, 0.6, -0.8), Vector3(0.9 * s, 0.6, 0.75), 0.07, negro)
		_barra(n, Vector3(0.45 * s, 0.6, -1.35), Vector3(0.95 * s, 0.48, -1.35), 0.05, gris)
		_barra(n, Vector3(0.6 * s, 0.7, 1.3), Vector3(0.95 * s, 0.5, 1.3), 0.06, gris)
		_poner(n, Modelo.torno([[0.0, 0.13, 0.13], [0.09, 0.11, 0.11]], 8), Color(1, 0.94, 0.7), Vector3(0.34 * s, 0.82, -1.76), Vector3(-PI / 2, 0, 0))
		_c(n, Vector3(0.2, 0.1, 0.04), Vector3(0.5 * s, 0.8, 1.86), Color(0.92, 0.12, 0.1))
		_poner(n, Modelo.torno([[0.0, 0.07, 0.07], [0.5, 0.08, 0.08]], 7), gris, Vector3(0.34 * s, 0.75, 1.6), Vector3(0.9, 0, 0))
	_barra(n, Vector3(-0.6, 0.55, -1.95), Vector3(0.6, 0.55, -1.95), 0.06, negro)
	_barra(n, Vector3(-0.5, 0.95, -1.85), Vector3(0.5, 0.95, -1.85), 0.05, negro)
	for k in 3:
		_c(n, Vector3(0.16, 0.012, 0.8), Vector3(-0.25 + 0.25 * k, 1.045, -1.2), Color(0.85, 0.25, 0.15) if k != 1 else negro, Vector3(-0.25, 0, 0))

# Tractor con pala de topadora, cabina blindada y acoplado con púas.
static func _camion(n: Node3D) -> void:
	var hierro := Color(0.34, 0.36, 0.4)
	var oscuro := Color(0.18, 0.19, 0.22)
	var oxido := Color(0.52, 0.28, 0.18)
	var aviso := Color(0.95, 0.7, 0.12)
	_c(n, Vector3(3.6, 0.7, 12.4), Vector3(0, 1.3, 0), oscuro)
	perfil(n, [[-6.4, 1.2, 1.7], [-6.3, 2.6, 1.7], [-5.0, 2.9, 1.8], [-4.3, 4.0, 1.75], [-2.4, 4.1, 1.75], [-2.4, 1.2, 1.9]], hierro)
	_c(n, Vector3(3.0, 0.4, 0.12), Vector3(0, 3.45, -4.72), Color(1.0, 0.25, 0.15), Vector3(-0.55, 0, 0)) # visor rojo
	_c(n, Vector3(4.6, 2.2, 0.35), Vector3(0, 1.4, -7.0), aviso, Vector3(0.12, 0, 0)) # pala
	for k in 6:
		_c(n, Vector3(0.38, 2.24, 0.4), Vector3(-1.95 + k * 0.78, 1.4, -7.03), oscuro, Vector3(0.12, 0, 0.35))
	perfil(n, [[-1.9, 1.5, 1.95], [-1.9, 3.7, 1.95], [6.3, 3.7, 1.95], [6.3, 1.5, 1.95]], oxido)
	for s in [-1.0, 1.0]:
		for k in 6:
			_c(n, Vector3(0.12, 2.3, 0.35), Vector3(1.97 * s, 2.6, -1.4 + k * 1.45), hierro)
			_poner(n, Modelo.torno([[0.0, 0.2, 0.2], [0.75, 0.01, 0.01]], 5), hierro.lightened(0.25), Vector3(2.0 * s, 1.75, -0.7 + k * 1.3), Vector3(0, 0, -PI / 2 * s))
		_poner(n, Modelo.torno([[0.0, 0.2, 0.2], [2.0, 0.22, 0.22]], 8), oscuro, Vector3(1.55 * s, 3.4, -2.2))
		_poner(n, Modelo.torno([[0.0, 0.28, 0.28], [0.12, 0.24, 0.24]], 8), Color(1, 0.9, 0.6), Vector3(1.2 * s, 2.25, -6.35), Vector3(-PI / 2, 0, 0))
		for z in [-4.6, 4.4]:
			_c(n, Vector3(0.9, 0.35, 2.4), Vector3(1.8 * s, 1.95, z), hierro)

static func _torreta(n: Node3D) -> void:
	var negro := Color(0.15, 0.16, 0.17)
	_barra(n, Vector3(0, 0, 0), Vector3(0, 0.85, 0), 0.07, Barco.GRIS, 6)
	_c(n, Vector3(0.2, 0.22, 0.7), Vector3(0, 0.95, 0.0), negro)
	_barra(n, Vector3(0, 0.98, -0.3), Vector3(0, 0.98, -1.35), 0.045, negro, 6)
	_c(n, Vector3(0.2, 0.2, 0.26), Vector3(0.22, 0.92, 0.0), Color(0.36, 0.41, 0.24))
	for s in [-1.0, 1.0]:
		_c(n, Vector3(0.34, 0.6, 0.04), Vector3(0.28 * s, 1.0, -0.42), Barco.GRIS, Vector3(0, 0.35 * s, 0))
		_barra(n, Vector3(0.08 * s, 0.95, 0.35), Vector3(0.15 * s, 0.95, 0.45), 0.03, negro)

static func _platillo(n: Node3D) -> void:
	var gris := Color(0.72, 0.75, 0.86)
	var luz := Color(0.4, 1.0, 0.85)
	_poner(n, Modelo.torno([[0.1, 0.9, 0.9], [0.45, 2.4, 2.4], [0.7, 2.9, 2.9], [0.95, 2.3, 2.3], [1.25, 1.1, 1.1]], 12), gris)
	_poner(n, Modelo.torno([[1.2, 1.15, 1.15], [1.7, 0.95, 0.95], [2.05, 0.4, 0.4]], 10), Color(0.7, 0.5, 0.95))
	_poner(n, Modelo.torno([[0.64, 2.94, 2.94], [0.76, 2.94, 2.94]], 12), Color(0.3, 0.28, 0.45))
	for k in 8:
		var g := TAU * k / 8.0
		_c(n, Vector3(0.36, 0.2, 0.36), Vector3(cos(g) * 2.45, 0.92, sin(g) * 2.45), luz, Vector3(0, -g, 0))
	for k in 3:
		var g := TAU * k / 3.0
		_barra(n, Vector3(cos(g) * 1.6, 0.3, sin(g) * 1.6), Vector3(cos(g) * 2.0, -0.4, sin(g) * 2.0), 0.08, gris.darkened(0.4))

static func _madre(n: Node3D) -> void:
	var gris := Color(0.5, 0.52, 0.68)
	var oscuro := Color(0.2, 0.2, 0.34)
	var luz := Color(0.4, 1.0, 0.85)
	_poner(n, Modelo.torno([[0.0, 5.0, 5.0], [1.0, 13.0, 13.0], [2.2, 17.0, 17.0], [3.2, 15.0, 15.0], [4.6, 8.0, 8.0], [5.2, 7.0, 7.0]], 18), gris)
	_poner(n, Modelo.torno([[5.1, 6.6, 6.6], [7.4, 5.0, 5.0], [9.0, 2.0, 2.0]], 12), Color(0.55, 0.35, 0.8))
	_poner(n, Modelo.torno([[2.0, 17.1, 17.1], [2.45, 17.1, 17.1]], 18), oscuro)
	_poner(n, Modelo.torno([[-0.5, 3.6, 3.6], [0.1, 5.2, 5.2]], 14), oscuro)
	for k in 18:
		var g := TAU * k / 18.0
		_c(n, Vector3(1.3, 0.5, 0.5), Vector3(cos(g) * 14.6, 3.35, sin(g) * 14.6), luz if k % 2 else Color(1.0, 0.5, 0.85), Vector3(0, -g, 0))
		if k % 3 == 0:
			_c(n, Vector3(11.0, 0.25, 0.5), Vector3(cos(g) * 9.5, 0.72, sin(g) * 9.5), oscuro, Vector3(0, -g, 0.12))
			_c(n, Vector3(1.0, 0.4, 1.0), Vector3(cos(g) * 7.4, 0.2, sin(g) * 7.4), luz, Vector3(0, -g, 0))

# Helicóptero de La Almirante: más grande, negro y dorado.
static func _halcon(n: Node3D) -> void:
	var negro := Color(0.13, 0.15, 0.22)
	var oro := Color(0.92, 0.74, 0.25)
	var rojo := Color(0.8, 0.14, 0.12)
	perfil(n, [[-3.6, 0.75, 0.3], [-3.0, 0.4, 0.7], [-1.4, 0.2, 1.0], [1.6, 0.3, 1.0], [2.6, 0.9, 0.6], [2.6, 1.9, 0.5], [1.6, 2.4, 0.8], [-1.0, 2.4, 0.86], [-2.2, 1.9, 0.8], [-3.2, 1.15, 0.5]], negro)
	perfil(n, [[-3.24, 1.12, 0.52], [-2.24, 1.88, 0.82], [-1.3, 2.3, 0.87], [-1.1, 1.4, 1.0], [-2.2, 1.0, 0.9]], Color(0.75, 0.25, 0.2))
	perfil(n, [[2.4, 1.1, 0.3], [2.4, 1.85, 0.3], [6.4, 1.95, 0.12], [6.4, 1.6, 0.12]], negro)
	perfil(n, [[5.7, 1.8, 0.07], [6.2, 3.4, 0.07], [6.9, 3.4, 0.07], [6.6, 1.7, 0.07]], rojo)
	_c(n, Vector3(2.6, 0.08, 0.7), Vector3(0, 1.8, 5.9), oro)
	_barra(n, Vector3(0, 2.4, 0), Vector3(0, 2.8, 0), 0.12, negro, 6)
	for s in [-1.0, 1.0]:
		_c(n, Vector3(0.04, 0.16, 4.2), Vector3(1.01 * s, 1.0, 0.0), oro)
		_c(n, Vector3(1.1, 0.1, 0.9), Vector3(1.35 * s, 0.9, 0.2), negro.lightened(0.12))
		_barra(n, Vector3(1.0 * s, 0.0, -2.2), Vector3(1.0 * s, 0.0, 2.0), 0.07, oro)
		_c(n, Vector3(0.5, 0.5, 0.03), Vector3(0.0, 1.25, 0.0) + Vector3(1.02 * s, 0.2, 1.2), rojo, Vector3(0, PI / 2, PI / 4))
		_barra(n, Vector3(0.3 * s, 0.3, -2.4), Vector3(0.3 * s, 0.3, -3.9), 0.06, Color(0.5, 0.52, 0.56))

static func _hacer_rotor(n: Node3D) -> void:
	var negro := Color(0.12, 0.13, 0.13)
	_poner(n, Modelo.torno([[-0.08, 0.2, 0.2], [0.1, 0.14, 0.14]], 8), negro)
	for k in 4:
		var g := TAU * k / 4.0
		_c(n, Vector3(0.26, 0.035, 3.7), Basis(Vector3.UP, g) * Vector3(0, 0, -1.9), negro, Vector3(0, g, 0))
		_c(n, Vector3(0.27, 0.037, 0.3), Basis(Vector3.UP, g) * Vector3(0, 0, -3.55), Color(0.95, 0.75, 0.15), Vector3(0, g, 0))

static func _paracaidas(n: Node3D) -> void:
	var gajos := 10
	for k in gajos:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var anillos := [[0.0, 3.9], [1.0, 3.7], [1.75, 3.1], [2.0, 2.5]]
		for r in anillos.size() - 1:
			var p := []
			for g in [k, k + 1]:
				var a: float = TAU * g / gajos
				for c in [anillos[r], anillos[r + 1]]:
					p.append(Vector3(cos(a) * c[0], c[1], sin(a) * c[0]))
			for t in [[0, 1, 3], [0, 3, 2], [0, 3, 1], [0, 2, 3]]: # se ve de los dos lados
				var normal: Vector3 = (p[t[2]] - p[t[0]]).cross(p[t[1]] - p[t[0]])
				if normal.length() < 0.0001:
					continue
				for v in t:
					st.set_normal(normal.normalized())
					st.add_vertex(p[v])
		_poner(n, st.commit(), Color(0.92, 0.9, 0.82) if k % 2 else Color(0.9, 0.42, 0.14))
		var a := TAU * k / gajos
		_barra(n, Vector3(0.2 * signf(cos(a) + 0.01), 1.35, 0), Vector3(cos(a) * 2.0, 2.5, sin(a) * 2.0), 0.01, Color(0.85, 0.85, 0.8), 3)

# Moto de carrera: carenado en cuña, colín levantado y escape. El dibujo es propio.
static func _moto_gp(n: Node3D, c: Color) -> void:
	var blanco := Color(0.95, 0.94, 0.9)
	var negro := Color(0.11, 0.11, 0.13)
	var gris := Color(0.6, 0.62, 0.67)
	perfil(n, [[-0.92, 0.7, 0.1], [-0.78, 0.92, 0.17], [-0.42, 0.98, 0.2], [-0.2, 0.86, 0.17], [0.1, 0.62, 0.17], [0.2, 0.3, 0.13], [-0.3, 0.22, 0.13], [-0.55, 0.4, 0.17]], c)
	perfil(n, [[-0.8, 0.9, 0.12], [-0.5, 1.14, 0.09], [-0.36, 1.1, 0.12], [-0.4, 0.97, 0.16]], Color(0.25, 0.32, 0.4)) # parabrisas
	perfil(n, [[-0.3, 0.86, 0.15], [-0.18, 1.0, 0.16], [0.14, 0.98, 0.15], [0.26, 0.8, 0.12], [0.0, 0.7, 0.14]], blanco) # tanque
	perfil(n, [[0.12, 0.78, 0.12], [0.2, 0.84, 0.14], [0.55, 0.88, 0.14], [0.95, 1.08, 0.07], [0.98, 1.02, 0.07], [0.6, 0.76, 0.12]], c)
	perfil(n, [[0.2, 0.85, 0.12], [0.52, 0.9, 0.12], [0.5, 0.87, 0.12]], negro)
	for s in [-1.0, 1.0]:
		_c(n, Vector3(0.012, 0.2, 0.34), Vector3(0.172 * s, 0.66, -0.28), blanco, Vector3(0.35, 0, 0)) # número
		_c(n, Vector3(0.014, 0.12, 0.05), Vector3(0.18 * s, 0.66, -0.28), negro, Vector3(0.35, 0, 0))
		_barra(n, Vector3(0.1 * s, 0.32, 0.72), Vector3(0.12 * s, 0.42, 0.08), 0.035, gris) # basculante
		_barra(n, Vector3(0.11 * s, 0.32, -0.72), Vector3(0.12 * s, 0.86, -0.46), 0.032, gris)
		_barra(n, Vector3(0.12 * s, 0.92, -0.42), Vector3(0.34 * s, 0.9, -0.36), 0.022, negro)
		_barra(n, Vector3(0.1 * s, 0.38, 0.28), Vector3(0.24 * s, 0.38, 0.3), 0.02, negro)
		_c(n, Vector3(0.1, 0.05, 0.02), Vector3(0.07 * s, 0.8, -0.9), Color(1, 0.96, 0.75), Vector3(-0.6, 0, 0))
		_c(n, Vector3(0.24, 0.015, 0.14), Vector3(0.2 * s, 0.56, -0.72), negro, Vector3(0.1, 0, -0.25 * s)) # alerón
	_c(n, Vector3(0.24, 0.34, 0.44), Vector3(0, 0.42, 0.0), gris.darkened(0.35))
	_barra(n, Vector3(0.17, 0.4, 0.1), Vector3(0.2, 0.6, 0.86), 0.05, gris, 7)
	_c(n, Vector3(0.1, 0.03, 0.02), Vector3(0, 1.03, 0.99), Color(0.95, 0.1, 0.08))

# --- Obra ---
const AMARILLO := Color(0.96, 0.7, 0.1)
const HIERRO := Color(0.2, 0.21, 0.24)

static func _orugas(n: Node3D) -> void:
	for s in [-1.0, 1.0]:
		perfil(n, [[-2.1, 0.5, 0.32], [-1.8, 0.92, 0.32], [1.8, 0.92, 0.32], [2.1, 0.5, 0.32], [1.75, 0.02, 0.32], [-1.75, 0.02, 0.32]], HIERRO, 1.15 * s)
		for k in 9:
			_c(n, Vector3(0.7, 0.05, 0.2), Vector3(1.15 * s, 0.95, -1.72 + k * 0.43), HIERRO.lightened(0.18))
		for z in [-1.55, -0.75, 0.0, 0.75, 1.55]:
			_poner(n, Modelo.torno([[-0.36, 0.3, 0.3], [0.36, 0.3, 0.3]], 9), HIERRO.lightened(0.25), Vector3(1.15 * s, 0.45, z), Vector3(0, 0, PI / 2))
			_poner(n, Modelo.torno([[-0.38, 0.12, 0.12], [0.38, 0.12, 0.12]], 6), AMARILLO, Vector3(1.15 * s, 0.45, z), Vector3(0, 0, PI / 2))
	_c(n, Vector3(1.8, 0.45, 2.4), Vector3(0, 0.6, 0), HIERRO.lightened(0.08))
	_poner(n, Modelo.torno([[0.0, 0.9, 0.9], [0.24, 0.9, 0.9]], 14), HIERRO, Vector3(0, 0.8, 0.2))

# Cabina con vidrios, motor atrás y contrapeso. Es la parte que gira.
static func _cabina_obra(n: Node3D, ancho: float, color: Color) -> void:
	_c(n, Vector3(ancho, 0.3, 3.0), Vector3(0, 0.2, 0.3), color.darkened(0.25))
	perfil(n, [[0.0, 0.3, ancho * 0.5], [0.0, 1.25, ancho * 0.5], [1.5, 1.35, ancho * 0.5], [1.95, 1.1, ancho * 0.5], [1.95, 0.25, ancho * 0.5]], color)
	_c(n, Vector3(ancho * 0.96, 0.62, 0.3), Vector3(0, 0.62, 2.0), HIERRO) # contrapeso
	for k in 5:
		_c(n, Vector3(0.03, 0.5, 0.12), Vector3(ancho * 0.5, 0.8, 0.45 + k * 0.24), HIERRO)
	var x := -ancho * 0.5 + 0.55
	perfil(n, [[-1.15, 0.35, 0.52], [-1.2, 1.0, 0.52], [-0.95, 1.95, 0.48], [0.1, 1.95, 0.48], [0.15, 0.35, 0.52]], Color(0.22, 0.32, 0.4), x)
	_c(n, Vector3(1.12, 0.1, 1.3), Vector3(x, 2.0, -0.4), color)
	for s in [-0.5, 0.5]:
		_barra(n, Vector3(x + s, 0.35, -1.18), Vector3(x + s, 1.0, -1.22), 0.05, color)
		_barra(n, Vector3(x + s, 1.0, -1.22), Vector3(x + s, 1.98, -0.96), 0.05, color)
		_barra(n, Vector3(x + s, 0.35, 0.1), Vector3(x + s, 1.98, 0.08), 0.05, color)
	_c(n, Vector3(1.1, 0.4, 0.08), Vector3(x, 0.42, -1.2), color)
	_c(n, Vector3(0.2, 0.14, 0.14), Vector3(x, 2.12, -0.3), Color(1.0, 0.45, 0.08)) # baliza
	_poner(n, Modelo.torno([[0.0, 0.07, 0.07], [0.6, 0.07, 0.07]], 7), HIERRO, Vector3(ancho * 0.3, 1.3, 1.3))

static func _excavadora(n: Node3D) -> void:
	_cabina_obra(n, 2.5, AMARILLO)
	# Pluma quebrada, con sus pistones
	perfil(n, [[-0.7, 0.35, 0.17], [-0.9, 1.0, 0.17], [-2.1, 3.3, 0.16], [-2.5, 3.5, 0.16], [-3.95, 2.85, 0.13], [-3.95, 2.55, 0.13], [-2.5, 2.95, 0.16], [-1.35, 0.4, 0.17]], AMARILLO, 0.35)
	_barra(n, Vector3(0.12, 0.5, -1.3), Vector3(0.12, 2.0, -1.75), 0.08, HIERRO, 7)
	_barra(n, Vector3(0.58, 0.5, -1.3), Vector3(0.58, 2.0, -1.75), 0.08, HIERRO, 7)
	_barra(n, Vector3(0.35, 3.45, -2.1), Vector3(0.35, 3.15, -3.5), 0.07, Color(0.75, 0.77, 0.8), 7)

# Brazo con el balde, colgando de su punta (el origen).
static func _pala(n: Node3D) -> void:
	perfil(n, [[-0.16, 0.35, 0.12], [0.16, 0.35, 0.12], [0.2, 0.0, 0.13], [0.1, -2.9, 0.1], [-0.12, -2.9, 0.1], [-0.2, 0.0, 0.13]], AMARILLO)
	perfil(n, [[-0.25, -2.75, 0.55], [0.35, -2.7, 0.55], [0.75, -3.2, 0.55], [0.55, -3.75, 0.55], [-0.35, -3.85, 0.55], [0.1, -3.4, 0.55]], HIERRO.lightened(0.15))
	for k in 5: # dientes
		_c(n, Vector3(0.12, 0.1, 0.34), Vector3(-0.44 + k * 0.22, -3.86, -0.45), Color(0.8, 0.8, 0.82), Vector3(0.2, 0, 0))

static func _demoledora(n: Node3D) -> void:
	var c := Color(0.86, 0.33, 0.14)
	_cabina_obra(n, 2.7, c)
	var a := Vector3(0, 0.6, -0.9)
	var b := Pesada.PLUMA - Vector3(0, 1.0, 0.2)
	for s in [-1.0, 1.0]: # pluma de reticulado
		for y in [0.0, 0.55]:
			_barra(n, a + Vector3(0.4 * s, y, 0), b + Vector3(0.12 * s, y * 0.3, 0), 0.05, c)
		for k in 7:
			var p := a.lerp(b, k / 7.0) + Vector3(lerpf(0.4, 0.12, k / 7.0) * s, 0, 0)
			var q := a.lerp(b, (k + 1) / 7.0) + Vector3(lerpf(0.4, 0.12, (k + 1) / 7.0) * s, lerpf(0.55, 0.16, (k + 1) / 7.0), 0)
			_barra(n, p, q, 0.03, c.darkened(0.15), 4)
	for k in 6:
		var p := a.lerp(b, k / 6.0)
		_barra(n, p - Vector3(lerpf(0.4, 0.12, k / 6.0), 0, 0), p + Vector3(lerpf(0.4, 0.12, k / 6.0), 0, 0), 0.03, c.darkened(0.15), 4)
	_barra(n, b + Vector3(0, 0.1, 0), Vector3(0, 1.9, 1.7), 0.03, HIERRO, 4) # tensor
	_barra(n, Vector3(0, 0.7, 1.7), Vector3(0, 1.95, 1.7), 0.08, c)

static func _bola(n: Node3D) -> void:
	var l := Pesada.CABLE
	_barra(n, Vector3.ZERO, Vector3(0, -l + 0.6, 0), 0.045, HIERRO, 5)
	_poner(n, Modelo.torno([[-0.78, 0.2, 0.2], [-0.62, 0.5, 0.5], [-0.3, 0.74, 0.74], [0.1, 0.78, 0.78], [0.45, 0.62, 0.62], [0.72, 0.28, 0.28], [0.9, 0.12, 0.12]], 14), HIERRO.lightened(0.12), Vector3(0, -l, 0))

static func _aplanadora(n: Node3D) -> void:
	perfil(n, [[-0.7, 0.75, 0.95], [-0.7, 1.55, 0.95], [2.2, 1.6, 1.0], [2.45, 1.3, 1.0], [2.4, 0.6, 1.0], [0.2, 0.55, 0.95]], AMARILLO)
	for s in [-1.0, 1.0]: # horquilla del rodillo
		_c(n, Vector3(0.12, 0.3, 2.3), Vector3(1.24 * s, 0.95, -1.5), AMARILLO.darkened(0.15))
		_c(n, Vector3(0.4, 0.3, 0.2), Vector3(1.05 * s, 0.95, -0.55), AMARILLO.darkened(0.15))
		_poner(n, Modelo.torno([[-0.26, 0.76, 0.76], [0.26, 0.76, 0.76]], 14), HIERRO, Vector3(1.02 * s, 0.76, 1.6), Vector3(0, 0, PI / 2))
		_poner(n, Modelo.torno([[-0.28, 0.36, 0.36], [0.28, 0.36, 0.36]], 9), AMARILLO, Vector3(1.02 * s, 0.76, 1.6), Vector3(0, 0, PI / 2))
		for z in [-0.35, 1.45]:
			_barra(n, Vector3(0.85 * s, 1.5, z), Vector3(0.85 * s, 2.75, z), 0.05, HIERRO)
		for k in 4: # franjas de aviso
			_c(n, Vector3(0.02, 0.24, 0.16), Vector3(1.0 * s, 1.05, 0.55 + k * 0.42), HIERRO, Vector3(0.6, 0, 0))
	_c(n, Vector3(2.1, 0.12, 2.3), Vector3(0, 2.8, 0.55), AMARILLO)
	_c(n, Vector3(2.7, 0.3, 0.2), Vector3(0, 0.95, -2.75), AMARILLO.darkened(0.15))
	_silla(n, Vector3(0, 1.75, 0.8), HIERRO)
	_barra(n, Vector3(0, 1.5, -0.4), Vector3(0, 2.05, -0.1), 0.05, HIERRO)
	_c(n, Vector3(0.2, 0.14, 0.14), Vector3(0, 2.93, 0.4), Color(1.0, 0.45, 0.08))
	_c(n, Vector3(1.7, 0.35, 0.05), Vector3(0, 1.1, 2.45), HIERRO)

static func _rodillo(n: Node3D) -> void:
	_poner(n, Modelo.torno([[-1.15, 0.8, 0.8], [-1.12, 0.85, 0.85], [1.12, 0.85, 0.85], [1.15, 0.8, 0.8]], 20), Color(0.6, 0.62, 0.66), Vector3.ZERO, Vector3(0, 0, PI / 2))
	for k in 6: # marcas: se nota que gira
		var g := TAU * k / 6.0
		_c(n, Vector3(2.2, 0.04, 0.14), Vector3(0, cos(g) * 0.84, sin(g) * 0.84), Color(0.42, 0.42, 0.45), Vector3(g, 0, 0))
