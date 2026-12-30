extends Mapa
# Campaña 5, "Sin hacer ruido": el Archivo Central, de noche. Patio con contenedores, archivo y playa de salida, hacia -z.
const PISO := Color(0.3, 0.33, 0.36)
const MURO := Color(0.42, 0.46, 0.5)
const VERDE := Color(0.28, 0.36, 0.3)
const V := T.VIDRIO
const M := T.TABIQUE

func armar() -> void:
	zona = Rect2(-32, -72, 64, 132)
	con_auto = false
	lejos = 120.0
	lado_zona = 44.0
	cielo = Color(0.05, 0.08, 0.14)
	ambiente = Color(0.55, 0.68, 0.95)
	fuerza_ambiente = 0.6
	sol_color = Color(0.6, 0.72, 1.0)
	sol_fuerza = 0.55
	apariciones = [Vector3(0, 0.1, 54), Vector3(-4, 0.1, 52), Vector3(4, 0.1, 52), Vector3(-26, 0.1, 30), Vector3(26, 0.1, 30), Vector3(0, 0.1, -40)]
	vehiculos = [[Auto.Clase.BUGGY, Vector3(-6, 0.3, -58), 0.0], [Auto.Clase.MILITAR, Vector3(6, 0.3, -58), 0.0]]
	piso(-32, -72, 32, 60, 0, PISO)
	for l in [-1.0, 1.0]:
		muro(Vector2(32 * l, -72), Vector2(32 * l, 60), 0, 5, MURO)
	muro(Vector2(-32, 60), Vector2(32, 60), 0, 5, MURO)
	muro(Vector2(-32, -72), Vector2(32, -72), 0, 5, MURO, [[24, 16, 0, 4.4, -1]])
	porton("salida", Vector3(0, 0, -72), Vector3(16, 4.4, 0.5))
	ciudad(130, -4, Color(0.06, 0.08, 0.14), Color(0.7, 0.8, 0.6))
	_patio()
	_archivo()
	_playa()

func _torre(x: float, z: float) -> void:
	for a in [-1.0, 1.0]:
		for b in [-1.0, 1.0]:
			bloque(Vector3(x + 1.3 * a, 0, z + 1.3 * b), Vector3(0.3, 6, 0.3), MURO.darkened(0.3))
	adorno(Vector3(x, 6.1, z), Vector3(3.6, 0.3, 3.6), MURO.darkened(0.2))
	adorno(Vector3(x, 8.4, z), Vector3(4, 0.3, 4), VERDE)
	adorno(Vector3(x, 6.9, z + 1.7), Vector3(3.6, 1.2, 0.15), VERDE)
	adorno(Vector3(x, 7.6, z - 1.6), Vector3(0.8, 0.8, 0.5), Color(1, 0.95, 0.7), true)

func _patio() -> void:
	# Contenedores que hacen de pasillos y tapan la vista
	for c in [[-20, 44, 0], [-8, 40, 1], [9, 43, 0], [21, 38, 1], [-24, 32, 1], [-12, 27, 0], [3, 30, 1], [15, 26, 0], [26, 24, 1], [-20, 20, 0], [-4, 19, 0], [8, 17, 1]]:
		var tam := Vector3(7, 2.7, 2.6) if c[2] == 0 else Vector3(2.6, 2.7, 7)
		var color: Color = [Color(0.3, 0.42, 0.5), Color(0.5, 0.3, 0.25), VERDE, Color(0.5, 0.46, 0.3)][absi(int(c[0])) % 4]
		bloque(Vector3(c[0], 0, c[1]), tam, color)
		for k in 6:
			adorno(Vector3(c[0], 1.35, c[1]) + (Vector3(-2.9 + k * 1.16, 0, 0) if c[2] == 0 else Vector3(0, 0, -2.9 + k * 1.16)), Vector3(0.12, 2.5, 2.7) if c[2] == 0 else Vector3(2.7, 2.5, 0.12), color.darkened(0.25))
	_torre(-28, 50)
	_torre(28, 16)
	cajas([Vector3(-14, 0, 36), Vector3(-15.3, 0, 36), Vector3(14, 0, 34), Vector3(20, 0, 30), Vector3(-28, 0, 26), Vector3(2, 0, 40)])
	lampara(Vector3(-16, 5.5, 36), Color(1, 0.85, 0.55), 16, 2.2)
	lampara(Vector3(16, 5.5, 32), Color(1, 0.85, 0.55), 16, 2.2)
	lampara(Vector3(0, 5.5, 20), Color(1, 0.4, 0.3), 13, 2.4)
	objetos.append_array([[Armas.ESPADA, Vector3(3, 0, 52)], [Armas.BALLESTA, Vector3(-24, 0, 27)], [Objetos.MUNICION, Vector3(26, 0, 33)], [Objetos.BOTIQUIN, Vector3(-28, 0, 40)], [Armas.SUBFUSIL, Vector3(28, 0, 44)], [Objetos.CHALECO, Vector3(-2, 0, 24)]])

func _archivo() -> void:
	var pared := Color(0.55, 0.58, 0.62)
	muro(Vector2(-32, 12), Vector2(32, 12), 0, 5, pared, [[29, 6, 0, 3.2, -1], [6, 4, 1, 2.6, V], [16, 4, 1, 2.6, V], [44, 4, 1, 2.6, V], [54, 4, 1, 2.6, V]])
	porton("archivo", Vector3(0, 0, 12), Vector3(6, 3.2, 0.5))
	cartel("ARCHIVO CENTRAL", Vector3(0, 4.1, 12.3), 0, Color(0.9, 0.85, 0.6), 130)
	muro(Vector2(-32, -30), Vector2(32, -30), 0, 5, pared, [[28, 8, 0, 3.6, -1]])
	porton("playa", Vector3(0, 0, -30), Vector3(8, 3.6, 0.5))
	adorno(Vector3(0, 0.02, -9), Vector3(63, 0.03, 41), Color(0.36, 0.34, 0.38))
	for x in [-10.5, 10.5]: # tres naves unidas por puertas
		muro(Vector2(x, -30), Vector2(x, 12), 0, 4, pared.darkened(0.1), [[6, 3, 0, 3, -1], [22, 3, 0.9, 2.4, V], [33, 3, 0, 3, -1]], 0.3)
	for x in [-27, -21, -15, 15, 21, 27]: # estanterías con legajos
		for z in [5, -5, -15, -24]:
			bloque(Vector3(x, 0, z), Vector3(1.2, 2.5, 6), Color(0.32, 0.36, 0.4))
			for k in 5:
				adorno(Vector3(x, 0.5 + (k % 3) * 0.75, z - 2.3 + k * 1.1), Vector3(1.26, 0.5, 0.8), [Color(0.75, 0.65, 0.4), Color(0.55, 0.3, 0.25), Color(0.35, 0.5, 0.6)][k % 3])
	for z in [2, -8]:
		bloque(Vector3(0, 0, z), Vector3(5, 0.9, 1.6), Color(0.45, 0.33, 0.24))
		adorno(Vector3(1, 1.2, z), Vector3(0.7, 0.55, 0.1), Color(0.5, 0.9, 1), true)
	# La mesa con los planos
	bloque(Vector3(0, 0, -21), Vector3(4, 1, 2.4), Color(0.25, 0.28, 0.33))
	adorno(Vector3(0, 1.03, -21), Vector3(3, 0.04, 1.7), Color(0.35, 0.65, 1.0), true)
	for c in [Vector3(0, 4.4, 2), Vector3(0, 4.4, -20), Vector3(-21, 4.4, -8), Vector3(21, 4.4, -8)]:
		lampara(c, Color(0.75, 0.88, 1.0), 16, 2.2)
	objetos.append_array([[Objetos.MUNICION, Vector3(-24, 0, 9)], [Objetos.BOTIQUIN, Vector3(24, 0, 9)], [Armas.RIFLE, Vector3(-24, 0, -28)], [Objetos.BOTIQUIN, Vector3(24, 0, -28)], [Objetos.CHALECO, Vector3(-6, 0, -27)]])

func _playa() -> void:
	for c in [[-20, -40, 0], [20, -40, 0], [-12, -48, 1], [12, -48, 1], [-24, -56, 1], [24, -56, 1]]:
		bloque(Vector3(c[0], 0, c[1]), Vector3(6, 1.3, 1.4) if c[2] == 0 else Vector3(1.4, 1.3, 6), MURO.darkened(0.15))
	_torre(-28, -66)
	_torre(28, -66)
	bloque(Vector3(0, 0, -42), Vector3(3, 2.6, 3), VERDE)
	barriles([Vector3(-16, 0, -36), Vector3(17, 0, -52), Vector3(-28, 0, -48), Vector3(28, 0, -44)])
	cajas([Vector3(-26, 0, -34), Vector3(26, 0, -34), Vector3(8, 0, -38), Vector3(-8, 0, -38)])
	fuegos([Vector3(-18, 0, -62), Vector3(18, 0, -62)])
	lampara(Vector3(-12, 5.5, -52), Color(1, 0.6, 0.4), 20, 2.4)
	lampara(Vector3(12, 5.5, -44), Color(1, 0.85, 0.6), 20, 2.4)
	objetos.append_array([[Armas.LANZAGRANADAS, Vector3(0, 0, -46)], [Objetos.MUNICION, Vector3(-28, 0, -38)], [Objetos.MUNICION, Vector3(28, 0, -38)], [Objetos.BOTIQUIN, Vector3(-20, 0, -44)], [Objetos.BOTIQUIN, Vector3(20, 0, -48)], [Armas.MINIGUN, Vector3(0, 0, -36)]])
