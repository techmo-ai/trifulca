extends Mapa
# Campaña 3, "Barrio en llamas": dos calles con casas prendidas fuego y la plaza de la estación de servicio.
const CALLE := Color(0.3, 0.29, 0.32)
const VEREDA := Color(0.56, 0.52, 0.5)
const PASTO := Color(0.34, 0.4, 0.24)
const V := T.VIDRIO
const M := T.TABIQUE
var casas: Array[Vector3] = [] # donde espera cada vecino

func armar() -> void:
	zona = Rect2(-44, -62, 88, 116)
	con_auto = false
	lejos = 120.0
	lado_zona = 48.0
	cielo = Color(0.3, 0.13, 0.1)
	ambiente = Color(0.85, 0.62, 0.55)
	fuerza_ambiente = 0.72
	sol_color = Color(1.0, 0.6, 0.35)
	sol_fuerza = 0.9
	sol_giro = Vector3(-38, 50, 0)
	apariciones = [Vector3(0, 0.1, 48), Vector3(-3, 0.1, 44), Vector3(3, 0.1, 44), Vector3(-20, 0.1, 18), Vector3(20, 0.1, 18), Vector3(0, 0.1, -30)]
	parapetos([[15.5, 29.5], [8.5, 27.5], [16, 22], [26.5, 21.5], [9, 3.5], [-9.5, -1.5], [-4, 3], [3.5, -5]], VEREDA.darkened(0.2))
	vehiculos = [[Auto.Clase.BICI, Vector3(5, 0.3, 46), 0.0]]
	piso(-44, -62, 44, 54, 0, PASTO)
	adorno(Vector3(0, 0.02, 3), Vector3(9, 0.03, 102), CALLE)
	adorno(Vector3(0, 0.025, 18), Vector3(88, 0.03, 9), CALLE)
	for k in 17:
		adorno(Vector3(0, 0.045, 50 - k * 6), Vector3(0.25, 0.02, 2.4), Color(0.9, 0.8, 0.4))
	for l in [-1.0, 1.0]:
		for t in [[24.0, 52.0], [-18.0, 12.0]]:
			adorno(Vector3(5.6 * l, 0.06, (t[0] + t[1]) * 0.5), Vector3(2.2, 0.12, t[1] - t[0]), VEREDA)
		muro(Vector2(44 * l, -62), Vector2(44 * l, 54), 0, 4, Color(0.5, 0.36, 0.3))
	muro(Vector2(-44, 54), Vector2(44, 54), 0, 4, Color(0.5, 0.36, 0.3))
	muro(Vector2(-44, -62), Vector2(44, -62), 0, 4, Color(0.5, 0.36, 0.3))
	ciudad(130, -4, Color(0.2, 0.09, 0.08), Color(1.0, 0.6, 0.25))
	_casa(-20, 38, Color(0.75, 0.6, 0.45), 1.0)
	_casa(20, 38, Color(0.55, 0.65, 0.7), -1.0)
	_casa(-24, 0, Color(0.72, 0.5, 0.48), 1.0)
	_casa(24, 0, Color(0.62, 0.68, 0.5), -1.0)
	for p in [[-34, 28], [34, 28], [-12, 6], [36, -12], [-36, -14], [12, 27]]: # árboles
		bloque(Vector3(p[0], 0, p[1]), Vector3(0.7, 2.6, 0.7), Color(0.35, 0.24, 0.18))
		tronco(Vector3(p[0], 2.3, p[1]), 2.2, 0.7, 2.6, Color(0.36, 0.34, 0.16), Color(0.75, 0.35, 0.12), 7)
	for p in [[-8, 31, 0.4, Color(0.7, 0.2, 0.2)], [9, 8, -0.5, Color(0.25, 0.4, 0.6)], [-30, 16, 1.4, Color(0.5, 0.5, 0.52)], [7.5, -8, 0.2, Color(0.75, 0.6, 0.2)]]: # autos quemados
		bloque(Vector3(p[0], 0.25, p[1]), Vector3(1.9, 0.8, 4.2), p[3].darkened(0.45), p[2])
		bloque(Vector3(p[0], 1.05, p[1]), Vector3(1.6, 0.6, 2.0), Color(0.14, 0.13, 0.14), p[2])
	lampara(Vector3(0, 5.5, 34), Color(1, 0.6, 0.3), 20, 2.4)
	lampara(Vector3(0, 5.5, 4), Color(1, 0.55, 0.25), 20, 2.4)
	llamas.append_array([Vector3(-8, 1.8, 31), Vector3(9, 1.8, 8), Vector3(-34, 4.6, 28), Vector3(36, 4.6, -12), Vector3(-12, 4.6, 6), Vector3(-7, 4.0, -57.5), Vector3(7, 4.0, -57.5)])
	_plaza()
	fuegos([Vector3(-7, 0, 22), Vector3(7.5, 0, 14), Vector3(-34, 0, 20), Vector3(33, 0, 15), Vector3(-7.6, 0, -4), Vector3(8, 0, 40)])
	barriles([Vector3(-10, 0, 26), Vector3(11, 0, 11), Vector3(30, 0, 24), Vector3(-37, 0, 10), Vector3(10, 0, -13)])
	cajas([Vector3(-9, 0, 46), Vector3(-10.3, 0, 46), Vector3(38, 0, 20), Vector3(-39, 0, 22), Vector3(-39, 1.2, 22), Vector3(12, 0, -2)])
	objetos = [[Armas.ESCOPETA, Vector3(-6, 0, 48)], [Objetos.MUNICION, Vector3(10, 0, 20)], [Objetos.BOTIQUIN, Vector3(-10, 0, 14)], [Armas.RIFLE, Vector3(38, 0, 14)], [Objetos.MUNICION, Vector3(-38, 0, 14)], [Objetos.BOTIQUIN, Vector3(12, 0, -10)], [Objetos.CHALECO, Vector3(-14, 0, -14)], [Armas.SUBFUSIL, Vector3(-10.4, 0, 35)], [Armas.MOTOSIERRA, Vector3(-38, 0, 46)],
		[Objetos.BOTIQUIN, Vector3(-30, 0, -26)], [Objetos.BOTIQUIN, Vector3(30, 0, -50)], [Objetos.MUNICION, Vector3(30, 0, -26)], [Objetos.MUNICION, Vector3(-30, 0, -52)], [Armas.BAZOOCA, Vector3(0, 0, -53)], [Objetos.CHALECO, Vector3(-38, 0, -40)], [Armas.LANZAGRANADAS, Vector3(38, 0, -40)]]

# Casa de dos ambientes, abierta hacia la calle. dir: 1 si la calle está hacia +x.
func _casa(x: float, z: float, color: Color, dir: float) -> void:
	var o := 7.5
	var frente := x + o * dir
	var fondo := x - o * dir
	var a := func(p: float) -> float: return p
	muro(Vector2(frente, z - 6), Vector2(frente, z + 6), 0, 3.6, color, [[1.2, 2.6, 0.9, 2.5, V], [4.9, 2.4, 0, 2.7, -1], [8.4, 2.6, 0.9, 2.5, V]], 0.35)
	muro(Vector2(fondo, z - 6), Vector2(fondo, z + 6), 0, 3.6, color, [[2, 2.6, 0.9, 2.5, V], [7.5, 2.2, 0, 2.7, M]], 0.35)
	muro(Vector2(x - o, z - 6), Vector2(x + o, z - 6), 0, 3.6, color, [[5, 3, 0.9, 2.5, V]], 0.35)
	muro(Vector2(x - o, z + 6), Vector2(x + o, z + 6), 0, 3.6, color, [[7, 3, 0.9, 2.5, V]], 0.35)
	muro(Vector2(x - dir, z - 6), Vector2(x - dir, z + 6), 0, 3.6, color.lightened(0.15), [[7.4, 2.6, 0, 2.7, -1]], 0.25)
	adorno(Vector3(x, 0.03, z), Vector3(14.6, 0.04, 11.6), Color(0.45, 0.32, 0.22))
	for l in [-1.0, 1.0]: # techo a dos aguas, sin tapar todo
		adorno(Vector3(x, 4.6, z + 3.3 * l), Vector3(16.4, 0.3, 7.4), Color(0.45, 0.2, 0.16), false, Vector3(0.33 * l, 0, 0))
	bloque(Vector3(x + 3 * dir, 0, z - 4.4), Vector3(3, 0.8, 1.2), Color(0.4, 0.5, 0.55))
	bloque(Vector3(x - 4.5 * dir, 0, z - 4.2), Vector3(2.2, 0.7, 2.6), Color(0.7, 0.68, 0.6))
	# Fuego que sale del piso cada tanto: hay que pasar entre llamarada y llamarada
	trampa(x + 1.5 * dir - 1.2, z - 1.0, x + 1.5 * dir + 1.2, z + 5.4, 0, 4.0, 1.7, absf(x) * 0.1)
	fuegos([Vector3(x + 5.8 * dir, 0, z + 4.6), Vector3(x - 5.8 * dir, 0, z + 5.0)])
	lampara(Vector3(x, 3.2, z), Color(1, 0.5, 0.2), 13, 2.8)
	for q in [Vector3(-4, 4.7, 2), Vector3(3, 4.7, -2.4), Vector3(0, 5.6, 0)]:
		llamas.append(Vector3(x, 0, z) + q)
	casas.append(Vector3(x - 4.6 * dir, 0.1, z - 0.6))

func _plaza() -> void:
	muro(Vector2(-44, -20), Vector2(44, -20), 0, 4, Color(0.5, 0.36, 0.3), [[39, 10, 0, 4, -1]])
	porton("plaza", Vector3(0, 0, -20), Vector3(10, 3.8, 0.5))
	adorno(Vector3(0, 0.03, -41), Vector3(86, 0.04, 40), CALLE.lightened(0.06))
	# Estación de servicio
	for x in [-9.0, 9.0]:
		for z in [-37.0, -46.0]:
			bloque(Vector3(x, 0, z), Vector3(0.9, 5.2, 0.9), Color(0.9, 0.88, 0.82))
	bloque(Vector3(0, 5.2, -41.5), Vector3(22, 0.8, 13), Color(0.85, 0.25, 0.18))
	adorno(Vector3(0, 5.6, -34.9), Vector3(22.1, 0.35, 0.1), Color(1, 0.85, 0.4), true)
	cartel("NAFTA  LA CHISPA", Vector3(0, 7.0, -35.2), 0, Color(1, 0.8, 0.3), 150)
	for x in [-5.0, 5.0]:
		bloque(Vector3(x, 0, -41.5), Vector3(1.0, 1.8, 2.0), Color(0.9, 0.88, 0.82))
		adorno(Vector3(x, 1.3, -40.45), Vector3(0.7, 0.5, 0.05), Color(0.5, 1.0, 0.6), true)
	bloque(Vector3(0, 0, -57.5), Vector3(18, 3.6, 5), Color(0.8, 0.76, 0.7))
	adorno(Vector3(0, 1.7, -54.95), Vector3(9, 1.6, 0.1), Color(1, 0.85, 0.5), true)
	for p in [[-26, -36], [26, -36], [-26, -48], [26, -48]]:
		bloque(Vector3(p[0], 0, p[1]), Vector3(5, 1.3, 1.2), Color(0.6, 0.56, 0.52))
	barriles([Vector3(-15, 0, -30), Vector3(15, 0, -52), Vector3(-15, 0, -52), Vector3(16, 0, -30), Vector3(34, 0, -33), Vector3(-34, 0, -50)])
	tanques([Vector3(-20, 0, -57), Vector3(20, 0, -57)])
	lampara(Vector3(0, 4.6, -41), Color(1, 0.9, 0.7), 20, 2.8)
	lampara(Vector3(-28, 5, -42), Color(1, 0.5, 0.2), 18, 2.4)
	lampara(Vector3(28, 5, -42), Color(1, 0.5, 0.2), 18, 2.4)
