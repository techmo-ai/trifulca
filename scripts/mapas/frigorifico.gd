extends Mapa
# Campaña 2, "El frigorífico": playa de carga, cámara fría, sala de corte y el matadero, hacia -z.
const PISO := Color(0.5, 0.54, 0.58)
const PARED := Color(0.72, 0.78, 0.8)
const AZULEJO := Color(0.86, 0.9, 0.9)
const SANGRE := Color(0.5, 0.06, 0.07)
const HIELO := Color(0.62, 0.86, 0.96)
const M := T.TABIQUE
const V := T.VIDRIO

func armar() -> void:
	zona = Rect2(-24, -66, 48, 122)
	con_auto = false
	lejos = 100.0
	lado_zona = 42.0
	cielo = Color(0.06, 0.09, 0.14)
	ambiente = Color(0.66, 0.76, 0.86)
	fuerza_ambiente = 0.5
	sol_color = Color(0.8, 0.9, 1.0)
	sol_fuerza = 0.55
	apariciones = [Vector3(0, 0.1, 50), Vector3(-10, 0.1, 40), Vector3(10, 0.1, 40), Vector3(0, 0.1, 10), Vector3(0, 0.1, -16), Vector3(0, 0.1, -40)]
	piso(-24, -66, 24, 56, 0, PISO)
	for l in [-1.0, 1.0]:
		muro(Vector2(24 * l, -66), Vector2(24 * l, 56), 0, 7, PARED)
	muro(Vector2(-24, 56), Vector2(24, 56), 0, 4, PARED.darkened(0.4))
	muro(Vector2(-24, -66), Vector2(24, -66), 0, 7, PARED)
	ciudad(110, -4, Color(0.08, 0.1, 0.16), Color(0.8, 0.8, 0.6))
	parapetos([[8.5, 47.5], [2.5, 46], [-10.5, 45], [-3.5, 49.5], [2.5, 37.5], [-5, 37.5], [3, 17], [-10.5, 11], [9.5, 18], [-7, 17.5], [-8.5, -10.5], [9, -11], [6.5, -19.5], [-9, -19.5]], PARED.darkened(0.3))
	_playa()
	_camara_fria()
	_corte()
	_matadero()

func _res(x: float, z: float) -> void: # media res colgada: se puede tirar
	colgado(Vector3(x, 1.5, z), Vector3(1.0, 2.6, 0.7), 6.6)

func _playa() -> void:
	muro(Vector2(-24, 28), Vector2(24, 28), 0, 7, PARED, [[4, 5, 1.2, 4.2, -1], [21, 6, 0, 3.6, -1], [39, 5, 1.2, 4.2, -1]])
	porton("playa", Vector3(0, 0, 28), Vector3(6, 3.6, 0.5))
	cartel("FRIGORÍFICO DON BETO", Vector3(0, 5.4, 28.3), 0, Color(1, 0.4, 0.35), 160)
	for x in [-17.5, 17.5]: # camiones contra el andén
		bloque(Vector3(x, 0.5, 33), Vector3(3.4, 3.4, 8), AZULEJO)
		bloque(Vector3(x, 0.3, 38.8), Vector3(3.2, 2.6, 2.6), Color(0.75, 0.2, 0.18))
		adorno(Vector3(x, 2.0, 40.15), Vector3(2.6, 0.9, 0.1), Color(0.5, 0.75, 0.9), true)
		for z in [30.5, 38.5]:
			adorno(Vector3(x, 0.45, z), Vector3(3.6, 0.9, 0.9), Color(0.12, 0.12, 0.14))
	bloque(Vector3(-6, 0, 42), Vector3(3, 1.05, 3), Color(0.55, 0.4, 0.25))
	bloque(Vector3(8, 0, 38), Vector3(5, 1.4, 1.4), Color(0.55, 0.4, 0.25))
	lampara(Vector3(0, 6, 40), Color(1, 0.85, 0.6), 20, 2.6)
	lampara(Vector3(-16, 5.4, 48), Color(0.6, 0.8, 1), 14, 2.2)
	cajas([Vector3(-10, 0, 35), Vector3(-11.3, 0, 35), Vector3(-10.6, 1.2, 35), Vector3(12, 0, 46), Vector3(13.3, 0, 46), Vector3(2, 0, 34), Vector3(20, 0, 50)])
	barriles([Vector3(-20, 0, 44), Vector3(12, 0, 33), Vector3(21, 0, 44)])
	objetos.append_array([[Armas.ESCOPETA, Vector3(-6, 1.05, 42)], [Objetos.MUNICION, Vector3(10, 0, 50)], [Armas.HACHA, Vector3(21, 0, 31)], [Objetos.BOTIQUIN, Vector3(-21, 0, 31)]])

func _camara_fria() -> void:
	muro(Vector2(-24, 2), Vector2(24, 2), 0, 7, HIELO.darkened(0.25), [[21, 6, 0, 3.6, -1], [3, 4, 0.6, 2.8, V], [40, 4, 0.6, 2.8, V]])
	porton("fria", Vector3(0, 0, 2), Vector3(6, 3.6, 0.5), Color(0.3, 0.55, 0.7))
	adorno(Vector3(0, 0.02, 15), Vector3(46, 0.03, 25), HIELO.darkened(0.12))
	for z in [23.0, 17.0, 11.0, 6.0]:
		adorno(Vector3(0, 6.7, z), Vector3(44, 0.25, 0.25), Color(0.35, 0.38, 0.42))
		for x in [-18, -11, -4.5, 4.5, 11, 18]:
			if int(x + z) % 3:
				_res(x, z)
	for p in [[-14, 14], [14, 14], [-7, 20], [7, 8]]:
		bloque(Vector3(p[0], 0, p[1]), Vector3(2.4, 2.2, 1.2), HIELO)
	for x in [-23.4, 23.4]: # carámbanos
		for k in 8:
			adorno(Vector3(x, 5.8, 4 + k * 3), Vector3(0.3, 1.2 + 0.4 * (k % 3), 0.3), HIELO.lightened(0.4))
	lampara(Vector3(-13, 5.8, 15), Color(0.5, 0.85, 1), 18, 2.6)
	lampara(Vector3(13, 5.8, 15), Color(0.5, 0.85, 1), 18, 2.6)
	objetos.append_array([[Armas.RIFLE, Vector3(-21, 0, 5)], [Objetos.MUNICION, Vector3(21, 0, 24)], [Objetos.BOTIQUIN, Vector3(21, 0, 5)], [Objetos.CHALECO, Vector3(-21, 0, 24)]])

func _corte() -> void:
	muro(Vector2(-24, -26), Vector2(24, -26), 0, 7, AZULEJO, [[20.5, 7, 0, 4.2, -1]])
	porton("corte", Vector3(0, 0, -26), Vector3(7, 4.2, 0.5))
	for x in [-13.0, 13.0]: # cintas con mercadería
		bloque(Vector3(x, 0, -12), Vector3(2.2, 1.0, 20), Color(0.3, 0.32, 0.36))
		for k in 7:
			adorno(Vector3(x, 1.15, -20 + k * 2.8), Vector3(1.0, 0.35, 1.2), Color(0.75, 0.3, 0.3))
	for p in [[-5, -8], [5, -8], [-5, -17], [5, -17]]:
		bloque(Vector3(p[0], 0, p[1]), Vector3(3.2, 0.95, 1.6), AZULEJO)
		adorno(Vector3(p[0], 0.97, p[1]), Vector3(1.6, 0.03, 0.9), SANGRE)
	muro(Vector2(-24, -4), Vector2(-16, -4), 0, 3.4, AZULEJO, [[3, 2.6, 0, 2.7, M]], 0.3)
	muro(Vector2(16, -4), Vector2(24, -4), 0, 3.4, AZULEJO, [[3, 2.6, 0, 2.7, M]], 0.3)
	# Cajones del cargamento secreto: armas y frascos verdes
	for k in 4:
		bloque(Vector3(-20.5, 0, -8 - k * 3.4), Vector3(2.4, 1.3, 2.2), Color(0.3, 0.36, 0.26))
		adorno(Vector3(-19.25, 0.7, -8 - k * 3.4), Vector3(0.05, 0.6, 0.6), Color(0.85, 0.2, 0.15))
		bloque(Vector3(20.5, 0, -8 - k * 3.4), Vector3(2.4, 1.0, 2.2), Color(0.2, 0.24, 0.22))
		for q in 3:
			adorno(Vector3(19.8 + q * 0.6, 1.25, -8 - k * 3.4), Vector3(0.24, 0.5, 0.24), Color(0.45, 1.0, 0.3), true)
	lampara(Vector3(0, 6, -12), Color(1, 0.95, 0.85), 20, 2.6)
	lampara(Vector3(19, 4, -14), Color(0.4, 1.0, 0.35), 14, 2.6)
	lampara(Vector3(-19, 4, -14), Color(1, 0.5, 0.4), 14, 2.2)
	barriles([Vector3(-9, 0, -23), Vector3(9, 0, -23), Vector3(9, 0, -3)])
	objetos.append_array([[Armas.LANZAGRANADAS, Vector3(-17, 0, -23)], [Objetos.MUNICION, Vector3(17, 0, -23)], [Objetos.BOTIQUIN, Vector3(-21, 0, -1)], [Armas.HACHA, Vector3(5, 0.95, -17)], [Objetos.CHALECO, Vector3(21, 0, -1)]])

func _matadero() -> void:
	adorno(Vector3(0, 0.02, -46), Vector3(46, 0.03, 38), AZULEJO.darkened(0.25))
	for p in [[-12, -36], [12, -36], [-12, -56], [12, -56], [0, -46]]: # columnas: contra ellas se estrella
		bloque(Vector3(p[0], 0, p[1]), Vector3(2.6, 7, 2.6), PARED.darkened(0.1))
		for k in 3:
			adorno(Vector3(p[0], 0.4 + k * 0.55, p[1]), Vector3(2.66, 0.24, 2.66), Color(0.95, 0.75, 0.2) if k % 2 == 0 else Color(0.15, 0.15, 0.17))
	for k in 9:
		adorno(Vector3(-17 + k * 4.3, 0.04, -44 + 9 * sin(k * 2.1)), Vector3(1.4 + k % 3, 0.02, 1.0 + k % 2), SANGRE, false, Vector3(0, k, 0))
	for x in [-20, -7, 7, 20]:
		_res(x, -62)
		_res(x, -30)
	cartel("MATADERO", Vector3(0, 5.6, -26.4), PI, Color(1, 0.3, 0.25), 170)
	lampara(Vector3(-12, 6, -46), Color(1, 0.45, 0.35), 20, 2.8)
	lampara(Vector3(12, 6, -46), Color(1, 0.85, 0.7), 20, 2.6)
	objetos.append_array([[Objetos.BOTIQUIN, Vector3(-21, 0, -40)], [Objetos.BOTIQUIN, Vector3(21, 0, -52)], [Objetos.MUNICION, Vector3(21, 0, -38)], [Objetos.MUNICION, Vector3(-21, 0, -54)], [Armas.MINIGUN, Vector3(0, 0, -63)], [Armas.LANZAGRANADAS, Vector3(-21, 0, -63)]])
