extends Mapa
# Campaña 6, "La fábrica": entrada, dos naves con las cuatro máquinas y la sala del Coloso, hacia -z.
const PISO := Color(0.36, 0.36, 0.4)
const PARED := Color(0.44, 0.42, 0.46)
const HIERRO := Color(0.3, 0.32, 0.37)
const AVISO := Color(0.95, 0.7, 0.14)
const CALOR := Color(1.0, 0.45, 0.15)

func armar() -> void:
	zona = Rect2(-34, -84, 68, 146)
	con_auto = false
	lejos = 125.0
	lado_zona = 50.0
	cielo = Color(0.12, 0.08, 0.09)
	ambiente = Color(0.85, 0.72, 0.72)
	fuerza_ambiente = 0.62
	sol_color = Color(1.0, 0.75, 0.55)
	sol_fuerza = 0.6
	apariciones = [Vector3(0, 0.1, 56), Vector3(-8, 0.1, 50), Vector3(8, 0.1, 50), Vector3(-20, 0.1, 10), Vector3(20, 0.1, 10), Vector3(0, 0.1, -46)]
	piso(-34, -84, 34, 62, 0, PISO)
	for l in [-1.0, 1.0]:
		muro(Vector2(34 * l, -84), Vector2(34 * l, 62), 0, 9, PARED)
	muro(Vector2(-34, 62), Vector2(34, 62), 0, 5, PARED)
	muro(Vector2(-34, -84), Vector2(34, -84), 0, 12, PARED)
	ciudad(130, -4, Color(0.14, 0.08, 0.09), Color(1.0, 0.5, 0.2))
	_entrada()
	_naves()
	_sala()
	maquinas = [
		{"tipo": "prensa", "nombre": "Prensa", "pos": Vector3(-20, 0, 14), "tam": Vector3(5, 5, 4), "vida": 420},
		{"tipo": "generador", "nombre": "Generador", "pos": Vector3(20, 0, 14), "tam": Vector3(4, 6, 4), "vida": 420},
		{"tipo": "veneno", "nombre": "Mezcladora", "pos": Vector3(-20, 0, -18), "tam": Vector3(5, 5.4, 5), "vida": 420},
		{"tipo": "prensa", "nombre": "Prensa", "pos": Vector3(20, 0, -18), "tam": Vector3(5, 5, 4), "vida": 420}]

func _entrada() -> void:
	muro(Vector2(-34, 30), Vector2(34, 30), 0, 9, PARED, [[30, 8, 0, 4.4, -1]])
	porton("fabrica", Vector3(0, 0, 30), Vector3(8, 4.4, 0.5))
	cartel("INDUSTRIAS RISA S.A.", Vector3(0, 6.4, 30.4), 0, CALOR, 190)
	for l in [-1.0, 1.0]:
		bloque(Vector3(17 * l, 0, 34), Vector3(9, 3, 6), HIERRO)
		bloque(Vector3(24 * l, 0, 48), Vector3(5, 2.6, 10), Color(0.5, 0.3, 0.22))
		bloque(Vector3(8 * l, 0, 44), Vector3(4, 1.2, 1.4), HIERRO)
		tronco(Vector3(28 * l, 0, 24), 2.4, 1.7, 22, Color(0.4, 0.3, 0.3), Color(0.2, 0.16, 0.16), 10)
		llamas.append(Vector3(28 * l, 22, 24))
	lampara(Vector3(0, 6, 46), Color(1, 0.8, 0.6), 22, 2.4)
	cajas([Vector3(-13, 0, 53), Vector3(-14.3, 0, 53), Vector3(13, 0, 54), Vector3(3, 0, 38), Vector3(-3, 0, 37)])
	barriles([Vector3(-18, 0, 44), Vector3(18, 0, 40), Vector3(5, 0, 34)])
	objetos.append_array([[Armas.RIFLE, Vector3(-10, 0, 40)], [Objetos.MUNICION, Vector3(12, 0, 46)], [Objetos.BOTIQUIN, Vector3(-28, 0, 56)], [Armas.LANZAGRANADAS, Vector3(28, 0, 56)]])

func _naves() -> void:
	muro(Vector2(-34, -2), Vector2(34, -2), 0, 7, PARED, [[12, 7, 0, 4, -1], [49, 7, 0, 4, -1]])
	muro(Vector2(0, -2), Vector2(0, 30), 0, 3.4, PARED.darkened(0.1), [[12, 6, 0, 3.4, -1]], 0.4)
	muro(Vector2(0, -36), Vector2(0, -2), 0, 3.4, PARED.darkened(0.1), [[14, 6, 0, 3.4, -1]], 0.4)
	muro(Vector2(-34, -36), Vector2(34, -36), 0, 12, PARED, [[29, 10, 0, 7, -1]])
	porton("sala", Vector3(0, 0, -36), Vector3(10, 7, 0.6))
	for l in [-1.0, 1.0]:
		for z in [6.0, -26.0]: # cintas con robots a medio hacer
			bloque(Vector3(17 * l, 0, z), Vector3(18, 0.9, 2), HIERRO)
			for k in 5:
				var p := Vector3((9.5 + k * 3.6) * l, 0.9, z)
				adorno(p + Vector3(0, 0.35, 0), Vector3(0.6, 0.5, 0.4), Color(0.68, 0.71, 0.76))
				adorno(p + Vector3(0, 0.75, 0), Vector3(0.3, 0.26, 0.3), Color(0.68, 0.71, 0.76))
				adorno(p + Vector3(0, 0.76, 0.16), Vector3(0.22, 0.06, 0.03), CALOR, true)
		trampa(6 * l - 2, 20, 6 * l + 2, 23, 0, 4.0, 1.5, 0.8 + l)
		trampa(17 * l - 3, -10, 17 * l + 3, -7.4, 0, 4.4, 1.6, 1.5 + l)
		lampara(Vector3(16 * l, 6, 16), Color(1, 0.75, 0.5), 20, 2.4)
		lampara(Vector3(16 * l, 6, -18), Color(0.6, 1.0, 0.5) if l < 0 else Color(1, 0.6, 0.4), 20, 2.4)
		for z in [24.0, -32.0]:
			bloque(Vector3(29 * l, 0, z), Vector3(3, 1.6, 3), HIERRO)
		for z in [27.0, 0.5, -34.0]:
			adorno(Vector3(17 * l, 7.6, z), Vector3(33, 0.5, 0.5), AVISO)
	barriles([Vector3(-30, 0, 4), Vector3(30, 0, 9), Vector3(-6, 0, -30), Vector3(7, 0, -6)])
	cajas([Vector3(-9, 0, 26), Vector3(10, 0, 26), Vector3(-30, 0, -10), Vector3(30, 0, -12), Vector3(8, 0, -32)])
	objetos.append_array([[Objetos.MUNICION, Vector3(-30, 0, 20)], [Objetos.MUNICION, Vector3(30, 0, 20)], [Armas.BAZOOCA, Vector3(3, 0, 3)], [Armas.LANZAGRANADAS, Vector3(-4, 0, -6)], [Objetos.BOTIQUIN, Vector3(-10, 0, 9.5)], [Objetos.BOTIQUIN, Vector3(27, 0, -22)], [Objetos.MUNICION, Vector3(-28, 0, -22)], [Armas.LASER, Vector3(4, 0, -32)], [Objetos.CHALECO, Vector3(-29, 0, -28)]])

func _sala() -> void:
	adorno(Vector3(0, 0.02, -60), Vector3(66, 0.03, 47), PISO.darkened(0.2))
	for p in [[-16, -50], [16, -50], [-16, -70], [16, -70]]: # columnas para cubrirse del láser
		bloque(Vector3(p[0], 0, p[1]), Vector3(3.4, 9, 3.4), PARED.lightened(0.05))
		for k in 3:
			adorno(Vector3(p[0], 0.5 + k * 0.7, p[1]), Vector3(3.5, 0.3, 3.5), AVISO if k % 2 == 0 else Color(0.14, 0.14, 0.16))
	for l in [-1.0, 1.0]:
		bloque(Vector3(27 * l, 0, -60), Vector3(3, 2, 8), HIERRO)
		adorno(Vector3(33.6 * l, 5, -60), Vector3(0.3, 5, 26), CALOR, true)
		for z in [-52.0, -68.0]:
			adorno(Vector3(33.4 * l, 5, z), Vector3(0.5, 6, 1.2), HIERRO)
	bloque(Vector3(0, 0, -81), Vector3(20, 8, 5), HIERRO)
	adorno(Vector3(0, 4, -78.4), Vector3(9, 6, 0.2), Color(0.08, 0.08, 0.1))
	cartel("PROYECTO COLOSO", Vector3(0, 9.2, -78.2), 0, CALOR, 180)
	lampara(Vector3(-14, 8, -60), CALOR, 24, 2.8)
	lampara(Vector3(14, 8, -60), Color(1, 0.8, 0.65), 24, 2.6)
	lampara(Vector3(0, 7, -42), Color(1, 0.9, 0.8), 16, 2.0)
	objetos.append_array([[Objetos.BOTIQUIN, Vector3(-30, 0, -45)], [Objetos.BOTIQUIN, Vector3(30, 0, -75)], [Objetos.MUNICION, Vector3(30, 0, -45)], [Objetos.MUNICION, Vector3(-30, 0, -75)], [Armas.BAZOOCA, Vector3(-30, 0, -60)], [Armas.LASER, Vector3(31, 0, -60)], [Objetos.CHALECO, Vector3(0, 0, -40)], [Objetos.MUNICION, Vector3(0, 0, -74)]])
