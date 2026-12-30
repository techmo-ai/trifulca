extends Mapa
# "Base militar": de día y grande, con helicópteros y una cúpula que marca hasta dónde se vuela.
const PASTO := Color(0.42, 0.55, 0.27)
const PISO := Color(0.47, 0.47, 0.44)
const ASFALTO := Color(0.27, 0.28, 0.3)
const VERDE := Color(0.33, 0.4, 0.25)
const ARENA := Color(0.72, 0.62, 0.42)
const CHAPA := Color(0.5, 0.56, 0.58)
const BLANCO := Color(0.9, 0.9, 0.86)
const AVISO := Color(0.9, 0.68, 0.12)
const V := T.VIDRIO
const M := T.TABIQUE

func armar() -> void:
	zona = Rect2(-64, -52, 128, 104)
	centro = Vector3(0, 0, 0)
	vista = Vector3(72, 40, 2)
	lado_zona = 100.0
	baldosa = 9.0
	lejos = 340.0
	con_auto = false
	cielo = Color(0.47, 0.73, 0.93)
	ambiente = Color(0.8, 0.88, 1.0)
	fuerza_ambiente = 0.55
	sol_color = Color(1.0, 0.96, 0.86)
	sol_fuerza = 0.8
	sol_giro = Vector3(-55, 32, 0)
	poner_cupula(Vector3(0, -20, 0), 100.0)
	vehiculos = [[Auto.Clase.MILITAR, Vector3(-40, 0.3, 15), -PI / 2], [Auto.Clase.MILITAR, Vector3(40, 0.3, 15), PI / 2],
		[Auto.Clase.HELICOPTERO, Vector3(-22, 0.1, 21), 0.0], [Auto.Clase.HELICOPTERO, Vector3(22, 0.1, 21), 0.0], [Auto.Clase.HELICOPTERO, Vector3(0, 0.1, -42), PI],
		[Auto.Clase.BICI, Vector3(-14, 0.3, -28), 0.0], [Auto.Clase.BICI, Vector3(14, 0.3, -28), 0.0]]
	apariciones = [Vector3(-58, 0.2, 20), Vector3(58, 0.2, 20), Vector3(-44, 0.2, -10), Vector3(44, 0.2, -10), Vector3(-26, 0.2, -34), Vector3(26, 0.2, -34),
		Vector3(-40, 0.2, 38), Vector3(40, 0.2, 38), Vector3(-10, 0.2, 14), Vector3(10, 0.2, -12), Vector3(-50, 0.2, -46), Vector3(58, 0.2, -26)]
	_afuera()
	# Pisos: base de cemento, pista y helipuertos
	piso(-100, -100, 100, 100, 0, PASTO, [Rect2(-64, -52, 128, 104)], 1.0)
	piso(-64, -52, 64, 52, 0, PISO, [], 1.0)
	adorno(Vector3(0, 0.01, 38), Vector3(126, 0.02, 17), ASFALTO)
	for k in 14:
		adorno(Vector3(-58.5 + k * 9, 0.03, 38), Vector3(4.5, 0.02, 0.5), BLANCO)
	for h in [Vector3(-22, 0, 21), Vector3(22, 0, 21), Vector3(0, 0, -42)]:
		adorno(h + Vector3.UP * 0.01, Vector3(11, 0.02, 11), ASFALTO)
		for s in [-1, 1]:
			adorno(h + Vector3(5.3 * s, 0.03, 0), Vector3(0.35, 0.02, 11), AVISO)
			adorno(h + Vector3(0, 0.03, 5.3 * s), Vector3(11, 0.02, 0.35), AVISO)
			adorno(h + Vector3(1.4 * s, 0.03, 0), Vector3(0.6, 0.02, 5), BLANCO)
		adorno(h + Vector3.UP * 0.03, Vector3(2.4, 0.02, 0.6), BLANCO)
	# Cerco bajo: se trepa. Un portón en cada lado.
	for s in [-1, 1]:
		muro(Vector2(-64, 52 * s), Vector2(64, 52 * s), 0, 1.4, PISO.darkened(0.2), [[24, 10, 0, 1.4, -1], [94, 10, 0, 1.4, -1]], 0.6)
		muro(Vector2(64 * s, -52), Vector2(64 * s, 52), 0, 1.4, PISO.darkened(0.2), [[47, 10, 0, 1.4, -1], [82, 14, 0, 1.4, -1]], 0.6)
	_torre()
	for s in [-1, 1]:
		_hangar(s)
		_cuartel(26.0 * s)
		_mangrullo(Vector3(59 * s, 0, 27), s)
		_mangrullo(Vector3(59 * s, 0, -46), s)
		# De techo en techo hasta la torre de control
		var camino := [Vector3(36 * s, 7.5, 4)]
		for k in 5:
			camino.append(Vector3((29.6 - 5.2 * k) * s, 8.3 + 0.8 * k, 4))
		saltos(camino, AVISO)
		recorridos.append([camino[-1], Vector3(2.5 * s, 12, 4)])
		recorridos.append([Vector3(33 * s, 0, -21), Vector3(36 * s, 1.9, -18.9), Vector3(39.6 * s, 3.8, -18.9), Vector3(43.2 * s, 5.7, -18.9), Vector3(43.2 * s, 7.5, -15.8)])
	_comando()
	_avion()
	# Depósito de combustible, al noreste
	for x in [44, 49, 54]:
		bloque(Vector3(x, 0, -44), Vector3(3.6, 4.2, 3.6), BLANCO, 0.0)
		adorno(Vector3(x, 3.2, -44), Vector3(3.7, 0.4, 3.7), Color(0.75, 0.2, 0.15))
	bloque(Vector3(49, 4.2, -44), Vector3(14, 0.3, 1.4), CHAPA.darkened(0.2))
	bloque(Vector3(40.4, 0, -44), Vector3(2.4, 2.2, 2.4), VERDE)
	tanques([Vector3(45, 0, -38), Vector3(50, 0, -38)])
	# Búnker de municiones, al noroeste
	bloque(Vector3(-50, 0, -38.2), Vector3(12, 3, 0.8), ARENA.darkened(0.15))
	muro(Vector2(-55.7, -46), Vector2(-55.7, -38), 0, 3, ARENA.darkened(0.15), [[3, 2.6, 0, 2.5, -1]], 0.7)
	muro(Vector2(-44.3, -46), Vector2(-44.3, -38), 0, 3, ARENA.darkened(0.15), [[3, 2.6, 0, 2.5, -1]], 0.7)
	piso(-56.5, -46.5, -43.5, -37.5, 3.5, ARENA.darkened(0.25))
	bloque(Vector3(-41.6, 0, -40), Vector3(2.6, 1.8, 2.6), VERDE)
	# Bolsas de arena: cubiertas bajas repartidas
	for b in [[-12, 24, 0], [12, 24, 0], [-32, 27, 0], [32, 27, 0], [-30, -14, 1], [30, -14, 1], [-20, -8, 0], [20, -8, 0], [-34, -44, 1], [34, -44, 1], [-9, -32, 1], [9, -32, 1], [-52, 30, 0], [52, 30, 0], [-20, 47, 0], [22, 47, 0]]:
		var tam := Vector3(4.5, 0.55, 1.1) if b[2] == 0 else Vector3(1.1, 0.55, 4.5)
		bloque(Vector3(b[0], 0, b[1]), tam, ARENA)
		bloque(Vector3(b[0], 0.55, b[1]), tam * Vector3(0.86, 1, 0.86), ARENA.lightened(0.08))
	# Contenedores: escalones para llegar a los techos
	for s in [-1, 1]:
		for c in [[36, 1.9], [39.6, 3.8], [43.2, 5.7]]:
			bloque(Vector3(c[0] * s, 0, -18.9), Vector3(3.4, c[1], 3), VERDE if c[1] != 3.8 else ARENA)
		bloque(Vector3(16.6 * s, 0, -36), Vector3(2.4, 2, 3), VERDE)
		bloque(Vector3(8 * s, 0, 27.5), Vector3(6, 2.4, 2.4), VERDE)
	cajas([Vector3(-36, 0, -12), Vector3(-37.3, 0, -12), Vector3(-36.6, 1.2, -12), Vector3(36, 0, -12), Vector3(37.3, 0, -12), Vector3(36.6, 1.2, -12), Vector3(-52, 0, -13), Vector3(52, 0, -13), Vector3(-52, 0, 4), Vector3(52, 0, 4), Vector3(-28, 0, 10), Vector3(28, 0, 10),
		Vector3(-47, 0, -44), Vector3(-48.3, 0, -44), Vector3(-47.6, 1.2, -44), Vector3(-53, 0, -40), Vector3(-15, 0, 33), Vector3(16, 0, 44), Vector3(-6, 0, -12), Vector3(7, 0, -28), Vector3(-60, 0, -5), Vector3(60, 0, 0), Vector3(-30, 0, -27), Vector3(30, 0, -27), Vector3(24, 0, 33), Vector3(-46, 0, 47), Vector3(46, 0, 47)])
	barriles([Vector3(-35, 0, 6), Vector3(35, 0, 6), Vector3(-28, 0, 16), Vector3(28, 0, 16), Vector3(-29, 0, 25), Vector3(15, 0, 25), Vector3(-7, 0, -37), Vector3(41, 0, -40), Vector3(56, 0, -40), Vector3(53, 0, -48), Vector3(-37, 0, -36), Vector3(17, 0, -40), Vector3(-6, 0, 10), Vector3(6, 0, -3), Vector3(-12, 0, 44), Vector3(34, 0, 33), Vector3(-58, 0, -30), Vector3(-53, 0, -8), Vector3(53, 0, -8)])
	fuegos([Vector3(-17, 0, -14), Vector3(18, 0, 12), Vector3(-55, 0, 42), Vector3(56, 0, 44)])
	pesadas([Vector3(-14, 0, 0), Vector3(14, 0, -2), Vector3(-36, 0, 30), Vector3(37, 0, -30)])
	objetos = [[Armas.BAZOOCA, Vector3(0, 12, 5)], [Armas.BAZOOCA, Vector3(-46, 7.5, -4)], [Armas.BAZOOCA, Vector3(46, 7.5, -4)], [Armas.BAZOOCA, Vector3(-48, 0, -41)], [Armas.BAZOOCA, Vector3(0, 0, 32)], [Armas.BAZOOCA, Vector3(49, 0, -41)],
		[Armas.MINIGUN, Vector3(0, 4.5, -19)], [Armas.LANZAGRANADAS, Vector3(-52, 0, -42)], [Armas.LANZAGRANADAS, Vector3(44, 0, -4)],
		[Armas.RIFLE, Vector3(-59, 6, 27)], [Armas.RIFLE, Vector3(59, 6, -46)], [Armas.RIFLE, Vector3(-44, 0, -4)], [Armas.RIFLE, Vector3(26, 0, -36)], [Armas.SUBFUSIL, Vector3(-26, 0, -36)], [Armas.SUBFUSIL, Vector3(12, 0, 8)], [Armas.SUBFUSIL, Vector3(-34, 0, 35)],
		[Armas.ESCOPETA, Vector3(0, 0, -21)], [Armas.ESCOPETA, Vector3(42, 0, 24)], [Armas.HACHA, Vector3(48, 0, 5)], [Armas.HACHA, Vector3(-12, 0, -20)], [Armas.BATE, Vector3(-48, 0, 5)], [Armas.PISTOLA, Vector3(20, 0, 2)],
		[Objetos.MUNICION, Vector3(-46, 0, -40)], [Objetos.MUNICION, Vector3(3, 12, 2)], [Objetos.MUNICION, Vector3(40, 7.5, 0)], [Objetos.MUNICION, Vector3(-40, 7.5, 0)], [Objetos.MUNICION, Vector3(-20, 0, 6)], [Objetos.MUNICION, Vector3(32, 0, -20)], [Objetos.MUNICION, Vector3(4, 0, 46)], [Objetos.MUNICION, Vector3(-59, 6, -46)], [Objetos.MUNICION, Vector3(59, 6, 27)],
		[Objetos.BOTIQUIN, Vector3(-30, 0, -34)], [Objetos.BOTIQUIN, Vector3(30, 0, -34)], [Objetos.BOTIQUIN, Vector3(-3, 0, -21)], [Objetos.BOTIQUIN, Vector3(-52, 0, 0)], [Objetos.BOTIQUIN, Vector3(52, 0, 0)], [Objetos.BOTIQUIN, Vector3(0, 0, 16)], [Objetos.BOTIQUIN, Vector3(-3, 12, 2)]]

# Lo que se ve detrás de la cúpula, y pasto con piedras y árboles hasta el borde.
func _afuera() -> void:
	dibujo(Vector3(760, 0.4, 760), Transform3D(Basis.IDENTITY, Vector3(0, -0.8, 0)), PASTO.darkened(0.12), true)
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for k in 26:
		var g := TAU * k / 26.0
		var d := r.randf_range(165, 215)
		var alto := r.randf_range(26, 62)
		var t := Transform3D(Basis(Vector3.UP, -g + PI / 2 + r.randf_range(-0.4, 0.4)) * Basis(Vector3.BACK, PI / 4), Vector3(cos(g) * d, -4, sin(g) * d))
		dibujo(Vector3(alto, alto, 22), t, Color(0.36, 0.47, 0.42).lerp(cielo, r.randf_range(0.15, 0.5)), true)
	for k in 14: # nubes, por encima de la cúpula
		var g := TAU * k / 14.0 + r.randf() * 0.3
		var c := Vector3(cos(g), 0, sin(g)) * r.randf_range(60, 190) + Vector3.UP * r.randf_range(95, 125)
		for n in 3:
			dibujo(Vector3(r.randf_range(14, 26), r.randf_range(3, 6), r.randf_range(9, 15)), Transform3D(Basis(Vector3.UP, r.randf()), c + Vector3(n * 10 - 10, r.randf_range(-1.5, 1.5), r.randf_range(-4, 4))), Color(0.97, 0.98, 1.0).darkened(n * 0.03), true)
	for k in 34:
		var g := TAU * k / 34.0
		var p := Vector3(cos(g), 0, sin(g)) * r.randf_range(84, 92)
		if absf(p.x) < 68 and absf(p.z) < 56:
			continue
		if k % 4 == 0:
			bloque(p, Vector3(3, r.randf_range(1.2, 2.0), 2.4), Color(0.5, 0.5, 0.48), r.randf() * 3.0)
		else:
			var alto := r.randf_range(4.5, 7.0)
			bloque(p, Vector3(0.5, alto * 0.5, 0.5), Color(0.38, 0.27, 0.18))
			for n in 3:
				adorno(p + Vector3.UP * alto * (0.45 + n * 0.22), Vector3(3.4 - n * 0.9, alto * 0.24, 3.4 - n * 0.9), Color(0.22, 0.4, 0.2).lightened(n * 0.05), false, Vector3(0, g + n, 0))

func _torre() -> void:
	bloque(Vector3(0, 0, 4), Vector3(9, 11.5, 9), BLANCO.darkened(0.1))
	bloque(Vector3(0, 11.5, 4), Vector3(9, 0.5, 9), CHAPA.darkened(0.3))
	for y in [3.0, 6.5]:
		for s in [-1, 1]:
			adorno(Vector3(4.52 * s, y, 4), Vector3(0.06, 1.2, 6), Color(0.2, 0.3, 0.38))
	adorno(Vector3(0, 9.6, 4), Vector3(9.1, 0.8, 9.1), Color(0.75, 0.2, 0.15))
	for z in [-0.35, 8.35]:
		muro(Vector2(-4.5, z), Vector2(4.5, z), 12, 3, CHAPA, [[0.4, 2.6, 0.9, 2.5, V], [3.4, 2.2, 0, 2.6, -1], [6, 2.6, 0.9, 2.5, V]], 0.3)
	for s in [-1, 1]:
		muro(Vector2(4.35 * s, -0.5), Vector2(4.35 * s, 8.5), 12, 3, CHAPA, [[0.4, 2.4, 0.9, 2.5, V], [3.1, 2.8, 0, 2.6, -1], [6.2, 2.4, 0.9, 2.5, V]], 0.3)
	piso(-5.5, -1.5, 5.5, 9.5, 15.5, VERDE)
	bloque(Vector3(0, 15.5, 4), Vector3(0.4, 6, 0.4), Color(0.75, 0.2, 0.15))
	escalera(Vector3(0, 0, 9.15), 12, Vector3.FORWARD)
	cartel("TORRE", Vector3(0, 9.6, -0.65), PI, BLANCO, 120)

func _hangar(s: int) -> void:
	var a := 33.0 * s
	var b := 55.0 * s
	var x0 := minf(a, b)
	muro(Vector2(x0, -17), Vector2(x0 + 22, -17), 0, 7, CHAPA, [[9, 4, 3.4, 5.4, V]])
	muro(Vector2(x0, 9), Vector2(x0 + 22, 9), 0, 7, CHAPA, [[4.5, 13, 0, 5.4, -1]])
	muro(Vector2(a, -17), Vector2(a, 9), 0, 7, CHAPA, [[4, 3, 0, 2.8, M], [13, 6, 1.1, 3.2, V]])
	muro(Vector2(b, -17), Vector2(b, 9), 0, 7, CHAPA, [[5, 6, 1.1, 3.2, V], [20, 3, 0, 2.8, -1]])
	piso(x0 - 0.3, -17.3, x0 + 22.3, 9.3, 7.5, VERDE, [Rect2(x0 + 7, -14, 8, 5)])
	pieza(V, Vector3(x0 + 11, 7.3, -11.5), Vector3(8, 0.18, 5))
	for k in 4:
		adorno(Vector3(x0 + 11, 6.9, -14 + k * 7), Vector3(22, 0.35, 0.35), CHAPA.darkened(0.3))
	adorno(Vector3(x0 + 11, 6.2, 9.25), Vector3(13, 1.2, 0.08), VERDE.darkened(0.2))
	cartel("HANGAR %s" % ("A" if s < 0 else "B"), Vector3(x0 + 11, 6.2, 9.35), 0, BLANCO, 110)
	escalera(Vector3(b + 0.95 * s, 0, -2), 7.5, Vector3(-s, 0, 0))
	pieza(T.ESTANTE, Vector3(x0 + 11, 0, -15.5), Vector3(8, 3.6, 1.2))
	for z in [-12.0, 6.0]:
		bloque(Vector3(x0 + 18 if s > 0 else x0 + 4, 7.5, z), Vector3(3, 1.4, 2), CHAPA.darkened(0.15))

func _cuartel(x: float) -> void:
	for z in [-39, -30]:
		muro(Vector2(x - 8, z), Vector2(x + 8, z), 0, 3.5, VERDE, [[2, 3, 1.0, 2.6, V], [6.7, 2.6, 0, 2.6, -1], [11, 3, 1.0, 2.6, V]], 0.35)
	for l in [-8, 8]:
		muro(Vector2(x + l, -39), Vector2(x + l, -30), 0, 3.5, VERDE, [[3, 3, 0, 2.6, M]], 0.35)
	piso(x - 8.4, -39.4, x + 8.4, -29.6, 4, VERDE.darkened(0.2))
	for k in 2:
		bloque(Vector3(x - 5.5 + 11 * k, 0, -37.6), Vector3(3, 0.6, 1.4), ARENA)
	bloque(Vector3(x, 4, -34.5), Vector3(2.4, 1.2, 2.4), CHAPA)

func _comando() -> void:
	for z in [-23, -15]:
		muro(Vector2(-7, z), Vector2(7, z), 0, 4, ARENA, [[1.2, 3.2, 1.0, 2.7, V], [5.7, 2.6, 0, 2.7, -1], [9.6, 3.2, 1.0, 2.7, V]], 0.35)
	for l in [-7, 7]:
		muro(Vector2(l, -23), Vector2(l, -15), 0, 4, ARENA, [[2.5, 3, 0, 2.6, T.LADRILLO]], 0.35)
	piso(-7.4, -23.4, 7.4, -14.6, 4.5, ARENA.darkened(0.2))
	escalera(Vector3(-5.8, 0, -13.95), 4.5, Vector3.FORWARD)
	bloque(Vector3(9.2, 0, -17), Vector3(2.4, 2.4, 2.4), VERDE)
	# Radar
	bloque(Vector3(4, 4.5, -20), Vector3(0.7, 3, 0.7), BLANCO)
	adorno(Vector3(4, 8, -19.4), Vector3(4.2, 2.6, 0.25), BLANCO, false, Vector3(-0.35, 0.4, 0))
	adorno(Vector3(4.3, 8.3, -18.3), Vector3(0.12, 0.12, 2.0), AVISO, false, Vector3(-0.35, 0.4, 0))
	cartel("COMANDO", Vector3(0, 3.4, -14.75), 0, Color(0.2, 0.22, 0.16), 90)

func _mangrullo(p: Vector3, s: int) -> void:
	for x in [-1.7, 1.7]:
		for z in [-1.7, 1.7]:
			bloque(p + Vector3(x, 0, z), Vector3(0.35, 8.6, 0.35), Color(0.45, 0.33, 0.22))
	bloque(p + Vector3.UP * 5.7, Vector3(4, 0.3, 4), Color(0.52, 0.39, 0.26))
	bloque(p + Vector3.UP * 8.6, Vector3(4.6, 0.25, 4.6), VERDE)
	bloque(p + Vector3(1.9 * s, 6, 0), Vector3(0.15, 0.9, 4), ARENA)
	for z in [-1.9, 1.9]:
		bloque(p + Vector3(0, 6, z), Vector3(4, 0.9, 0.15), ARENA)
	escalera(p + Vector3(-2.65 * s, 0, 0), 6, Vector3(s, 0, 0))

# Avión de carga detenido en la pista: se sube por el ala.
func _avion() -> void:
	var o := Vector3(0, 0, 38)
	bloque(o + Vector3(0, 0.9, 0), Vector3(20, 3.2, 3.4), CHAPA.lightened(0.15))
	bloque(o + Vector3(-11, 1.1, 0), Vector3(2.4, 2.4, 2.8), CHAPA.lightened(0.05))
	adorno(o + Vector3(-9.2, 3.3, 0), Vector3(1.9, 0.9, 3.5), Color(0.2, 0.3, 0.4))
	adorno(o + Vector3(0, 2.4, 0), Vector3(20.05, 0.35, 3.46), VERDE)
	for s in [-1, 1]:
		bloque(o + Vector3(-1.5, 2.9, 5.7 * s), Vector3(4.4, 0.35, 8), CHAPA)
		bloque(o + Vector3(-2.2, 1.6, 5 * s), Vector3(3.6, 1.3, 1.3), VERDE)
		adorno(o + Vector3(-4.15, 2.2, 5 * s), Vector3(0.1, 3.0, 0.3), ASFALTO)
		bloque(o + Vector3(8.6, 3.7, 3 * s), Vector3(2.2, 0.3, 3.4), CHAPA)
		bloque(o + Vector3(2, 0, 1.3 * s), Vector3(1.4, 0.9, 0.5), ASFALTO)
	bloque(o + Vector3(9, 4.1, 0), Vector3(2.2, 3.2, 0.4), VERDE)
	bloque(o + Vector3(-7, 0, 0), Vector3(1.0, 0.9, 0.5), ASFALTO)
