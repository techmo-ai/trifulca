extends Mapa
# Campaña 7, "Pueblo enfermo": la calle, la plaza con el camión de gas, el hospital y su patio.
const CALLE := Color(0.29, 0.31, 0.32)
const VEREDA := Color(0.5, 0.54, 0.5)
const PASTO := Color(0.3, 0.42, 0.28)
const LADRILLO := Color(0.5, 0.36, 0.32)
const HOSPITAL := Color(0.78, 0.84, 0.82)
const V := T.VIDRIO
const M := T.TABIQUE

func armar() -> void:
	zona = Rect2(-42, -80, 84, 144)
	con_auto = false
	lejos = 110.0
	lado_zona = 46.0
	cielo = Color(0.2, 0.27, 0.2)
	ambiente = Color(0.62, 0.8, 0.62)
	fuerza_ambiente = 0.72
	sol_color = Color(0.75, 0.95, 0.65)
	sol_fuerza = 0.7
	sol_giro = Vector3(-42, 25, 0)
	apariciones = [Vector3(0, 0.1, 57), Vector3(-3, 0.1, 54), Vector3(3, 0.1, 54), Vector3(-10, 0.1, 10), Vector3(10, 0.1, 10), Vector3(0, 0.1, -60)]
	piso(-42, -80, 42, 64, 0, PASTO)
	adorno(Vector3(0, 0.02, 21), Vector3(10, 0.03, 86), CALLE)
	for k in 13:
		adorno(Vector3(0, 0.045, 60 - k * 5.4), Vector3(0.25, 0.02, 2.4), Color(0.85, 0.82, 0.5))
	for l in [-1.0, 1.0]:
		adorno(Vector3(6.2 * l, 0.06, 33), Vector3(2.4, 0.12, 60), VEREDA)
		muro(Vector2(42 * l, -80), Vector2(42 * l, 64), 0, 4.5, LADRILLO)
	muro(Vector2(-42, 64), Vector2(42, 64), 0, 4.5, LADRILLO)
	muro(Vector2(-42, -80), Vector2(42, -80), 0, 4.5, LADRILLO)
	ciudad(120, -30, Color(0.1, 0.15, 0.12), Color(0.55, 0.8, 0.4))
	# Cartel de entrada
	for x in [-6.5, 6.5]:
		bloque(Vector3(x, 0, 47), Vector3(0.5, 6.0, 0.5), Color(0.6, 0.58, 0.5))
	adorno(Vector3(0, 6.4, 47), Vector3(14, 2.6, 0.3), Color(0.95, 0.85, 0.5))
	cartel("PUEBLO ALEGRE", Vector3(0, 6.85, 47.35), 0, Color(0.5, 0.2, 0.2), 170)
	cartel("un lugar para sonreír", Vector3(0, 5.55, 47.35), 0, Color(0.5, 0.2, 0.2), 70)
	# Barricada que cierra la calle
	muro(Vector2(-42, 34), Vector2(42, 34), 0, 3.6, LADRILLO, [[37, 10, 0, 3.6, -1]])
	porton("calle", Vector3(0, 0, 34), Vector3(10, 3.4, 0.6), Color(0.55, 0.4, 0.25))
	_local(-23, 50, 14, 9, Color(0.72, 0.6, 0.42), 1.0, "PANADERÍA")
	_local(23, 50, 14, 9, Color(0.5, 0.62, 0.72), -1.0, "PELUQUERÍA")
	_local(-24, 20, 15, 11, Color(0.82, 0.86, 0.8), 1.0, "FARMACIA")
	_escuela(Vector3(25, 0, 14))
	_plaza()
	_hospital()
	for p in [[-13, 40], [13, 40], [-33, 36.5], [34, 58], [-36, 6], [14, 28], [-14, 4], [36, -12], [-36, -14]]: # árboles secos
		bloque(Vector3(p[0], 0, p[1]), Vector3(0.6, 3.2, 0.6), Color(0.27, 0.24, 0.22))
		for k in 4:
			adorno(Vector3(p[0], 3.6 + k * 0.25, p[1]) + Vector3(cos(k * 1.6), 0, sin(k * 1.6)) * 0.8, Vector3(2.0, 0.16, 0.16), Color(0.27, 0.24, 0.22), false, Vector3(0, -k * 1.6, 0.6))
	for p in [[-8.5, 53, 0.3, Color(0.4, 0.5, 0.6)], [8, 27, -0.4, Color(0.7, 0.6, 0.3)], [-12, -3, 1.2, Color(0.6, 0.3, 0.3)]]: # autos abandonados
		bloque(Vector3(p[0], 0.25, p[1]), Vector3(1.9, 0.8, 4.2), p[3], p[2])
		bloque(Vector3(p[0], 1.05, p[1]), Vector3(1.6, 0.6, 2.0), Color(0.16, 0.2, 0.2), p[2])
	for p in [[0, 52], [0, 24]]:
		lampara(Vector3(p[0], 5.5, p[1]), Color(0.8, 1.0, 0.6), 20, 2.2)
	barriles([Vector3(-10, 0, 57), Vector3(11, 0, 44), Vector3(-9, 0, 30), Vector3(12, 0, 6), Vector3(-16, 0, -14)])
	cajas([Vector3(9, 0, 58), Vector3(-9.6, 0, 43), Vector3(-9.6, 1.2, 43), Vector3(9.5, 0, 22), Vector3(-34, 0, 30), Vector3(15, 0, -16)])
	objetos = [[Armas.ESCOPETA, Vector3(-4, 0, 58)], [Armas.BATE, Vector3(4, 0, 58)], [Objetos.MUNICION, Vector3(-22, 0, 50)], [Objetos.BOTIQUIN, Vector3(22, 0, 50)], [Armas.SUBFUSIL, Vector3(24, 0, 51.5)],
		[Objetos.BOTIQUIN, Vector3(-28, 0, 22)], [Armas.LANZALLAMAS, Vector3(-9, 0, -2)], [Objetos.MUNICION, Vector3(12, 0, 0)], [Armas.HACHA, Vector3(34.6, 0, 11)], [Objetos.CHALECO, Vector3(33, 0, 19)], [Objetos.BOTIQUIN, Vector3(9, 0, -17)], [Armas.MOTOSIERRA, Vector3(-36, 0, 14)],
		[Objetos.MUNICION, Vector3(-13, 0, -28)], [Objetos.BOTIQUIN, Vector3(13, 0, -28)], [Armas.MINIGUN, Vector3(0, 0, -42)], [Armas.ESCOPETA, Vector3(-13, 0, -40)], [Objetos.CHALECO, Vector3(13, 0, -40)],
		[Objetos.MUNICION, Vector3(-30, 0, -56)], [Objetos.MUNICION, Vector3(30, 0, -56)], [Objetos.BOTIQUIN, Vector3(-30, 0, -74)], [Objetos.BOTIQUIN, Vector3(30, 0, -74)], [Armas.BAZOOCA, Vector3(0, 0, -76)], [Armas.LANZAGRANADAS, Vector3(-36, 0, -66)], [Armas.RIFLE, Vector3(36, 0, -66)]]
	maquinas = []
	for p in [Vector3(-24, 0, -60), Vector3(24, 0, -60), Vector3(0, 0, -73)]:
		maquinas.append({"tipo": "veneno", "nombre": "tanque de gas", "pos": p, "tam": Vector3(3, 3.6, 3), "vida": 220, "tapada": true})

# Negocio de un ambiente, con vidriera a la calle.
func _local(x: float, z: float, ancho: float, largo: float, color: Color, dir: float, nombre: String) -> void:
	var o := ancho * 0.5
	var a := largo * 0.5
	var frente := x + o * dir
	muro(Vector2(frente, z - a), Vector2(frente, z + a), 0, 3.6, color, [[0.8, largo * 0.3, 0.7, 2.5, V], [largo * 0.5 - 1.2, 2.4, 0, 2.7, -1], [largo * 0.7 - 0.6, largo * 0.3, 0.7, 2.5, V]], 0.35)
	muro(Vector2(x - o * dir, z - a), Vector2(x - o * dir, z + a), 0, 3.6, color, [[largo * 0.5 - 1.1, 2.2, 0, 2.7, M]], 0.35)
	for s in [-1.0, 1.0]:
		muro(Vector2(x - o, z + a * s), Vector2(x + o, z + a * s), 0, 3.6, color, [[ancho * 0.4, 3, 0.9, 2.5, V]], 0.35)
	adorno(Vector3(x, 0.03, z), Vector3(ancho - 0.4, 0.04, largo - 0.4), Color(0.62, 0.62, 0.55))
	bloque(Vector3(x, 3.6, z), Vector3(ancho + 0.6, 0.3, largo + 0.6), color.darkened(0.35))
	adorno(Vector3(frente + 0.7 * dir, 2.95, z), Vector3(1.4, 0.15, largo - 1.0), Color(0.75, 0.25, 0.22) if dir > 0 else Color(0.25, 0.45, 0.7), false, Vector3(0, 0, -0.25 * dir))
	cartel(nombre, Vector3(frente + 0.25 * dir, 3.35, z), PI * 0.5 * dir, Color(1, 1, 0.8), 110)
	for s in [-1.0, 1.0]:
		bloque(Vector3(x - 2.4 * dir, 0, z + (a - 1.2) * s), Vector3(5.0, 1.7, 0.7), Color(0.55, 0.42, 0.3))
	lampara(Vector3(x, 3.2, z), Color(0.8, 1.0, 0.7), 12, 2.2)

func _escuela(p: Vector3) -> void:
	var color := Color(0.85, 0.72, 0.42)
	muro(Vector2(p.x - 11, p.z - 9), Vector2(p.x - 11, p.z + 9), 0, 4.2, color, [[1.2, 4, 0.9, 2.8, V], [7.6, 2.8, 0, 2.9, -1], [12.6, 4, 0.9, 2.8, V]])
	muro(Vector2(p.x + 11, p.z - 9), Vector2(p.x + 11, p.z + 9), 0, 4.2, color, [[7.6, 2.6, 0, 2.9, M]])
	muro(Vector2(p.x - 11, p.z - 9), Vector2(p.x + 11, p.z - 9), 0, 4.2, color, [[3, 3.4, 0.9, 2.8, V], [9.6, 2.8, 0, 2.9, -1], [15, 3.4, 0.9, 2.8, V]])
	muro(Vector2(p.x - 11, p.z + 9), Vector2(p.x + 11, p.z + 9), 0, 4.2, color, [[3, 3.4, 0.9, 2.8, V], [15, 3.4, 0.9, 2.8, V]])
	muro(Vector2(p.x + 2, p.z - 9), Vector2(p.x + 2, p.z + 9), 0, 4.2, color.lightened(0.2), [[4, 2.6, 0, 2.9, -1], [12, 2.6, 0, 2.9, M]], 0.25)
	adorno(p + Vector3(0, 0.03, 0), Vector3(21.6, 0.04, 17.6), Color(0.55, 0.45, 0.35))
	for s in [-1.0, 1.0]:
		bloque(p + Vector3(0, 4.2, 6.4 * s), Vector3(23, 0.3, 6.0), color.darkened(0.4))
	adorno(p + Vector3(-11.3, 3.5, 0), Vector3(0.1, 1.0, 9), Color(0.25, 0.4, 0.3))
	cartel("ESCUELA N.º 7", p + Vector3(-11.4, 3.5, 0), -PI * 0.5, Color(1, 1, 0.85), 120)
	for a in 3: # pupitres
		for b in 2:
			bloque(p + Vector3(5 + b * 3, 0, -5.4 + a * 4.6), Vector3(1.2, 0.75, 0.7), Color(0.7, 0.5, 0.3))
	adorno(p + Vector3(10.7, 1.8, 0.5), Vector3(0.1, 1.5, 5), Color(0.14, 0.3, 0.22))
	lampara(p + Vector3(-5, 3.6, 0), Color(0.9, 1.0, 0.7), 14, 2.2)
	lampara(p + Vector3(6, 3.6, 0), Color(0.9, 1.0, 0.7), 14, 2.2)

func _plaza() -> void:
	adorno(Vector3(0, 0.05, -9), Vector3(28, 0.06, 20), VEREDA.lightened(0.1))
	# El camión cisterna, chocado contra la fuente
	bloque(Vector3(0, 0.5, -10), Vector3(2.6, 2.6, 7.5), Color(0.5, 0.85, 0.25), 0.35)
	bloque(Vector3(-2.0, 0.3, -4.6), Vector3(2.5, 2.4, 2.4), Color(0.82, 0.2, 0.16), 0.35)
	adorno(Vector3(0, 3.15, -10), Vector3(1.0, 0.12, 6), Color(0.16, 0.17, 0.2), false, Vector3(0, 0.35, 0))
	cartel("GAS DE LA RISA", Vector3(1.7, 2.0, -10.6), PI * 0.5 + 0.35, Color(0.2, 0.1, 0.3), 80)
	for k in 8:
		var g := TAU * k / 8.0
		bloque(Vector3(-5 + cos(g) * 2.8, 0, -1 + sin(g) * 2.8), Vector3(2.3, 0.7, 0.5), Color(0.7, 0.7, 0.66), -g + PI * 0.5)
	adorno(Vector3(-5, 0.3, -1), Vector3(4.6, 0.3, 4.6), Color(0.45, 0.8, 0.3))
	for p in [[10, -4, 0.0], [10, -13, 0.0], [-13, -9, 0.0]]:
		bloque(Vector3(p[0], 0, p[1]), Vector3(0.7, 0.5, 2.6), Color(0.5, 0.36, 0.24))
	lampara(Vector3(0, 5, -9), Color(0.6, 1.0, 0.35), 20, 2.6)

func _hospital() -> void:
	muro(Vector2(-42, -22), Vector2(42, -22), 0, 5.4, HOSPITAL, [[6, 4, 1.0, 3.0, V], [16, 4, 1.0, 3.0, V], [38, 8, 0, 4, -1], [62, 4, 1.0, 3.0, V], [74, 4, 1.0, 3.0, V]])
	porton("hospital", Vector3(0, 0, -22), Vector3(8, 3.9, 0.5), Color(0.4, 0.6, 0.62))
	adorno(Vector3(0, 4.9, -21.7), Vector3(14, 1.0, 0.1), Color(0.9, 0.95, 0.95), true)
	cartel("HOSPITAL", Vector3(0, 4.9, -21.55), 0, Color(0.85, 0.15, 0.15), 150)
	adorno(Vector3(0, 0.03, -35), Vector3(83, 0.04, 25.4), Color(0.72, 0.76, 0.76))
	muro(Vector2(-42, -48), Vector2(42, -48), 0, 5.4, HOSPITAL, [[8, 5, 1.0, 3.0, V], [38, 8, 0, 4, -1], [70, 5, 1.0, 3.0, V]])
	porton("patio", Vector3(0, 0, -48), Vector3(8, 3.9, 0.5), Color(0.4, 0.6, 0.62))
	for l in [-1.0, 1.0]:
		muro(Vector2(17 * l, -48), Vector2(17 * l, -22), 0, 4.4, HOSPITAL.darkened(0.08), [[3, 3, 0, 3, -1], [12, 4, 1.0, 2.6, V], [19.5, 3, 0, 3, -1]], 0.3)
		for k in 4: # camillas
			bloque(Vector3((22 + 5 * k) * l, 0, -27), Vector3(1.1, 0.8, 2.4), Color(0.92, 0.94, 0.95))
			bloque(Vector3((22 + 5 * k) * l, 0, -42), Vector3(1.1, 0.8, 2.4), Color(0.92, 0.94, 0.95))
		bloque(Vector3(30 * l, 5.4, -35), Vector3(24, 0.3, 26), HOSPITAL.darkened(0.35))
		lampara(Vector3(29 * l, 3.8, -35), Color(0.8, 1.0, 0.95), 17, 2.4)
	# Laboratorio en el medio
	for p in [Vector3(-4.4, 0, -35), Vector3(4.4, 0, -35)]:
		bloque(p, Vector3(1.1, 1.0, 5), Color(0.55, 0.62, 0.66))
		for k in 5:
			adorno(p + Vector3(0, 1.25, -2 + k), Vector3(0.24, 0.5, 0.24), [Color(0.4, 1, 0.5), Color(0.4, 0.7, 1), Color(1, 0.5, 0.8)][k % 3], true)
	adorno(Vector3(0, 0.06, -35), Vector3(6.4, 0.03, 6.4), Color(0.45, 0.9, 0.95), true)
	lampara(Vector3(0, 4.4, -35), Color(0.8, 1.0, 1.0), 18, 3.0)
	# Patio de ambulancias
	adorno(Vector3(0, 0.03, -64), Vector3(83, 0.04, 31), CALLE)
	for p in [[-13, -56, 0.5], [14, -70, -0.7]]:
		bloque(Vector3(p[0], 0.3, p[1]), Vector3(2.3, 2.2, 5.2), Color(0.95, 0.95, 0.93), p[2])
		adorno(Vector3(p[0], 1.5, p[1]), Vector3(2.36, 0.35, 5.26), Color(0.85, 0.15, 0.15), false, Vector3(0, p[2], 0))
	for p in [[-34, -52], [34, -76], [-14, -74], [14, -54]]:
		bloque(Vector3(p[0], 0, p[1]), Vector3(1.2, 5, 1.2), Color(0.55, 0.58, 0.56))
	lampara(Vector3(-22, 5, -64), Color(0.6, 1.0, 0.4), 22, 2.6)
	lampara(Vector3(22, 5, -64), Color(0.6, 1.0, 0.4), 22, 2.6)
	barriles([Vector3(-32, 0, -70), Vector3(33, 0, -58), Vector3(8, 0, -77), Vector3(-8, 0, -52)])
