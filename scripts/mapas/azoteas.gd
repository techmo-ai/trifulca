extends Mapa
# "Azoteas": cuatro edificios de noche unidos por tablones y puentes. Claraboyas de vidrio y caída al vacío.
const GRIS := Color(0.5, 0.52, 0.58)
const CLARO := Color(0.66, 0.67, 0.72)
const AZUL := Color(0.27, 0.31, 0.44)
const OCRE := Color(0.62, 0.45, 0.2)
const LADRILLO := Color(0.46, 0.27, 0.25)
const METAL := Color(0.2, 0.42, 0.44)
const V := T.VIDRIO
const M := T.TABIQUE

func _torre(x0: float, z0: float, x1: float, z1: float, y: float, color: Color) -> void:
	var c := Vector3((x0 + x1) * 0.5, 0, (z0 + z1) * 0.5)
	piso(x0, z0, x1, z1, y, CLARO.darkened(0.25), [], 1.0)
	bloque(Vector3(c.x, -16, c.z), Vector3(x1 - x0, y + 15.0, z1 - z0), color)
	for n in 5: # ventanas de la fachada
		for f in 3:
			var h := y - 3.2 - f * 3.6
			var luz := Color(1, 0.85, 0.45) if (n * 3 + f * 5) % 4 else Color(0.2, 0.24, 0.4)
			var x := lerpf(x0 + 2, x1 - 2, n / 4.0)
			var z := lerpf(z0 + 2, z1 - 2, n / 4.0)
			for s in [[Vector3(x, h, z0 - 0.04), Vector3(1.4, 1.8, 0.1)], [Vector3(x, h, z1 + 0.04), Vector3(1.4, 1.8, 0.1)], [Vector3(x0 - 0.04, h, z), Vector3(0.1, 1.8, 1.4)], [Vector3(x1 + 0.04, h, z), Vector3(0.1, 1.8, 1.4)]]:
				adorno(s[0], s[1], luz, true)

# Borde bajo de la terraza, con pasos abiertos.
func _borde(x0: float, z0: float, x1: float, z1: float, y: float, norte: Array, sur: Array, oeste: Array, este: Array) -> void:
	for l in [[Vector2(x0, z0 + 0.2), Vector2(x1, z0 + 0.2), norte], [Vector2(x0, z1 - 0.2), Vector2(x1, z1 - 0.2), sur], [Vector2(x0 + 0.2, z0), Vector2(x0 + 0.2, z1), oeste], [Vector2(x1 - 0.2, z0), Vector2(x1 - 0.2, z1), este]]:
		var h := []
		for p in l[2]:
			h.append([p[0], p[1], 0.0, 0.8, -1])
		muro(l[0], l[1], y, 0.8, GRIS, h)

func _aire(x: float, z: float, y: float) -> void:
	bloque(Vector3(x, y, z), Vector3(2.4, 1.3, 1.6), CLARO)
	for k in 5:
		adorno(Vector3(x, y + 0.25 + k * 0.2, z + 0.82), Vector3(2.0, 0.07, 0.05), GRIS.darkened(0.4))
	adorno(Vector3(x, y + 1.34, z), Vector3(1.1, 0.08, 1.1), GRIS.darkened(0.5))

func _escritorio(x: float, z: float, y: float) -> void:
	bloque(Vector3(x, y, z), Vector3(1.8, 0.85, 0.8), OCRE.darkened(0.3))
	adorno(Vector3(x, y + 1.1, z), Vector3(0.6, 0.42, 0.08), Color(0.15, 0.16, 0.2))
	adorno(Vector3(x, y + 1.1, z + 0.05), Vector3(0.5, 0.32, 0.02), Color(0.4, 0.9, 1.0), true)

func armar() -> void:
	vehiculos = [[Auto.Clase.BICI, Vector3(-3, 1.3, -28), -PI / 2], [Auto.Clase.COHETE, Vector3(-37, 9.1, 16), 0.0]]
	zona = Rect2(-46, -34, 92, 70)
	vista = Vector3(30, 20, 5)
	con_auto = false
	cielo = Color(0.06, 0.07, 0.16)
	ambiente = Color(0.55, 0.58, 0.8)
	fuerza_ambiente = 0.62
	sol_color = Color(0.65, 0.75, 1.0)
	sol_fuerza = 0.75
	sol_giro = Vector3(-48, 40, 0)
	apariciones = [Vector3(-40, 9.2, -20), Vector3(38, 9.2, -6), Vector3(-20, 5.2, 16), Vector3(12, 5.2, -28), Vector3(-6, 1.2, -28),
		Vector3(26, 9.2, 28), Vector3(40, 5.2, 0), Vector3(-6, 2.2, 31), Vector3(-41, 9.2, 16)]
	ciudad(95, -45, Color(0.09, 0.1, 0.2), Color(1, 0.8, 0.4))
	adorno(Vector3(60, 62, -110), Vector3(14, 14, 0.5), Color(1, 0.98, 0.85), true, Vector3(0, -0.5, 0.78))
	adorno(Vector3(0, -16.2, 0), Vector3(150, 0.2, 130), Color(0.05, 0.05, 0.09), true)
	for k in 12: # autos lejanos en la calle
		adorno(Vector3(-13 + (k % 2) * 32, -15.9, -50 + k * 9), Vector3(0.5, 0.2, 0.3), Color(1, 0.9, 0.6) if k % 3 else Color(1, 0.2, 0.15), true)

	# A: hotel, al oeste. Un piso por dentro (5 m) y terraza (9 m)
	_torre(-44, -24, -16, 20, 5, AZUL)
	piso(-44, -24, -16, 20, 9, GRIS, [Rect2(-37, -13, 5, 5), Rect2(-29, 12.4, 7, 3.2)])
	pieza(V, Vector3(-34.5, 8.8, -10.5), Vector3(5, 0.18, 5))
	rampa(Vector3(-31, 5, 14), Vector3(-22, 9, 14), 3, OCRE)
	muro(Vector2(-44, -23.8), Vector2(-16, -23.8), 5, 3.5, AZUL, [[4, 5, 0.9, 2.9, V], [13, 5, 0.9, 2.9, V]])
	muro(Vector2(-44, 19.8), Vector2(-16, 19.8), 5, 3.5, AZUL, [[3, 7.5, 0.6, 3.0, V], [16, 5, 0.6, 3.0, V]])
	muro(Vector2(-43.8, -24), Vector2(-43.8, 20), 5, 3.5, AZUL, [[8, 5, 0.9, 2.9, V], [28, 5, 0.9, 2.9, V]])
	muro(Vector2(-16.2, -24), Vector2(-16.2, 20), 5, 3.5, AZUL, [[12, 5, 0.9, 2.9, V], [21.6, 2.8, 0, 2.7, -1], [32.5, 2.6, 0, 2.7, -1]])
	muro(Vector2(-30, -24), Vector2(-30, 6), 5, 3.5, AZUL.lightened(0.1), [[4, 2.4, 0, 2.6, M], [14, 2.6, 0, 2.6, -1], [23, 3, 0, 2.8, M]], 0.3)
	muro(Vector2(-44, 6), Vector2(-24, 6), 5, 3.5, AZUL.lightened(0.1), [[4, 2.6, 0, 2.6, -1], [9.5, 3, 0, 2.8, T.LADRILLO]], 0.3)
	_borde(-44, -24, -16, 20, 9, [], [], [[10, 6]], [[4.4, 3.4], [34.6, 3]])
	piso(-16, 7.5, -12.6, 14.5, 5, METAL, [], 0.25)
	baranda(Vector3(-12.7, 5, 7.6), Vector3(-12.7, 5, 14.4))
	escalera(Vector3(-15.5, 5, 12.1), 4, Vector3.LEFT)
	for p in [[-40, -18], [-34, -4], [-24, -16], [-22, 0]]:
		_escritorio(p[0], p[1], 5)
	for p in [[-37, -16.5], [-23, -8], [-36, 13]]:
		lampara(Vector3(p[0], 8.1, p[1]), Color(0.45, 0.6, 1.0), 13, 2.6)
	_aire(-22, -14, 9)
	_aire(-40, 2, 9)
	for x in [-42, -38]: # tanque de agua
		for z in [6, 10]:
			bloque(Vector3(x, 9, z), Vector3(0.35, 4, 0.35), METAL)
	bloque(Vector3(-40, 13, 8), Vector3(5.4, 3.6, 5.4), OCRE.darkened(0.35))
	for y in [13.5, 15.0, 16.2]:
		adorno(Vector3(-40, y, 8), Vector3(5.6, 0.2, 5.6), METAL.darkened(0.3))
	bloque(Vector3(-40, 16.6, 8), Vector3(3.6, 0.8, 3.6), OCRE.darkened(0.5))

	saltos([Vector3(-31, 9, 0), Vector3(-34.5, 10.8, 3), Vector3(-33.5, 12.6, 7), Vector3(-34.6, 14.6, 11)], OCRE, 9.0)
	recorridos.append([Vector3(-34.6, 14.6, 11), Vector3(-38.2, 16.6, 8)])
	# B: imprenta, al centro. Adentro a 1 m, terraza a 5 m
	_torre(-10, -32, 16, 8, 1, LADRILLO)
	piso(-10, -32, 16, 8, 5, GRIS.darkened(0.1), [Rect2(-5, -9, 5, 5), Rect2(6, -21, 5, 5), Rect2(-6, -28, 5, 4), Rect2(3.4, 2.4, 6.6, 3.2)])
	for g in [[-2.5, -6.5, 5, 5], [8.5, -18.5, 5, 5], [-3.5, -26, 5, 4]]:
		pieza(V, Vector3(g[0], 4.8, g[1]), Vector3(g[2], 0.18, g[3]))
	rampa(Vector3(1.4, 1, 4), Vector3(10, 5, 4), 3, METAL)
	muro(Vector2(-10, -31.8), Vector2(16, -31.8), 1, 3.5, LADRILLO, [[3, 5, 0.8, 2.8, V], [16, 5, 0.8, 2.8, V]])
	muro(Vector2(-10, 7.8), Vector2(16, 7.8), 1, 3.5, LADRILLO, [[3.6, 2.8, 0, 2.7, -1], [16, 5, 0.8, 2.8, V]])
	muro(Vector2(-9.8, -32), Vector2(-9.8, 8), 1, 3.5, LADRILLO, [[8, 5, 0.8, 2.8, V], [25, 5, 0.8, 2.8, V]])
	muro(Vector2(15.8, -32), Vector2(15.8, 8), 1, 3.5, LADRILLO, [[14, 5, 0.8, 2.8, V]])
	muro(Vector2(-10, -12), Vector2(16, -12), 1, 3.5, LADRILLO.lightened(0.1), [[2, 2.6, 0, 2.6, -1], [10, 4, 0, 3, T.LADRILLO], [20, 3, 0, 2.8, M]], 0.35)
	_borde(-10, -32, 16, 8, 5, [[8, 8]], [[16.6, 3]], [[12.4, 3.4], [29.8, 3]], [[31.8, 2.8], [6, 6]])
	for p in [[-4, -18], [3, -26], [9, -5]]: # máquinas
		bloque(Vector3(p[0], 1, p[1]), Vector3(3.6, 1.2, 1.7), METAL)
		bloque(Vector3(p[0] - 0.8, 2.2, p[1]), Vector3(1.4, 0.7, 1.4), METAL.darkened(0.3))
		adorno(Vector3(p[0] + 1, 2.25, p[1]), Vector3(1.2, 0.1, 1.2), Color(0.9, 0.88, 0.8))
	for p in [[-4, -20], [10, -26], [6, -8], [-5, 1]]:
		lampara(Vector3(p[0], 4.1, p[1]), Color(1.0, 0.62, 0.25), 13, 2.6)
	_aire(12, -8, 5)
	_aire(-6, -15, 5)

	# C: taller, al este. Adentro a 5 m, terraza a 9 m y altillo a 12 m
	_torre(22, -10, 44, 32, 5, METAL.darkened(0.25))
	piso(22, -10, 44, 32, 9, GRIS, [Rect2(27, -7.6, 7, 3.2), Rect2(28, 11, 5, 5)])
	pieza(V, Vector3(30.5, 8.8, 13.5), Vector3(5, 0.18, 5))
	rampa(Vector3(25, 5, -6), Vector3(34, 9, -6), 3, OCRE)
	muro(Vector2(22, -9.8), Vector2(44, -9.8), 5, 3.5, METAL, [[12, 7.5, 0.8, 2.9, V]])
	muro(Vector2(22, 31.8), Vector2(44, 31.8), 5, 3.5, METAL, [[3, 5, 0.8, 2.9, V], [13, 5, 0.8, 2.9, V]])
	muro(Vector2(22.2, -10), Vector2(22.2, 32), 5, 3.5, METAL, [[9.8, 2.8, 0, 2.7, -1], [18, 7.5, 0.8, 2.9, V], [36.6, 2.8, 0, 2.7, -1]])
	muro(Vector2(43.8, -10), Vector2(43.8, 32), 5, 3.5, METAL, [[6, 5, 0.8, 2.9, V], [26, 5, 0.8, 2.9, V]])
	muro(Vector2(22, 19), Vector2(44, 19), 5, 3.5, METAL.lightened(0.1), [[4, 2.6, 0, 2.6, -1], [11, 3, 0, 2.8, T.LADRILLO], [17, 2.5, 0, 2.6, M]], 0.3)
	_borde(22, -10, 44, 32, 9, [], [[4, 6]], [[8, 5]], [[14, 6]])
	bloque(Vector3(40, 9, 25), Vector3(8, 3, 14), AZUL.lightened(0.05))
	escalera(Vector3(35.5, 9, 24), 3, Vector3.RIGHT)
	for p in [[33, 2], [28, 25], [38, 26], [39, 10]]:
		bloque(Vector3(p[0], 5, p[1]), Vector3(3, 0.95, 1.2), OCRE.darkened(0.2))
	for p in [[30, 3], [33, 13], [30, 26]]:
		lampara(Vector3(p[0], 8.1, p[1]), Color(0.4, 1.0, 0.75), 13, 2.2)
	bloque(Vector3(43.4, 12, 20.5), Vector3(0.4, 4.6, 4), METAL.darkened(0.4))
	cartel("TRIFULCA", Vector3(33, 13.6, 18.4), PI, Color(1, 0.3, 0.45), 200)
	for x in [28.4, 37.6]:
		bloque(Vector3(x, 9, 18.6), Vector3(0.3, 5.6, 0.3), METAL.darkened(0.4))
	bloque(Vector3(33, 12.4, 18.6), Vector3(9.6, 2.3, 0.25), Color(0.12, 0.12, 0.2))

	# D: edificio bajo, al sur
	_torre(-10, 16, 14, 34, 2, OCRE.darkened(0.35))
	_borde(-10, 16, 14, 34, 2, [[3.4, 3.2], [16.6, 3]], [[8, 8]], [], [[10.4, 3.2]])
	bloque(Vector3(2, 2, 27), Vector3(5, 3, 4), LADRILLO)
	escalera(Vector3(2, 2, 24.5), 3, Vector3.BACK)
	lampara(Vector3(-6, 5.4, 24), Color(1.0, 0.45, 0.35), 13, 2.2)
	bloque(Vector3(-6, 2, 24.5), Vector3(0.2, 3.5, 0.2), METAL)

	# Pasos entre edificios
	pieza(M, Vector3(-13, 4.75, -1), Vector3(6.4, 0.25, 2.6)) # tablones: se pueden romper
	pieza(M, Vector3(19, 4.75, 1.2), Vector3(6.4, 0.25, 2.6))
	rampa(Vector3(-16.1, 9, -18), Vector3(-9.9, 5, -18), 3, METAL)
	rampa(Vector3(8, 2, 16.2), Vector3(8, 5, 7.9), 2.8, METAL)
	rampa(Vector3(-5, 2, 16.2), Vector3(-5, 1, 7.7), 2.8, METAL)
	rampa(Vector3(13.8, 2, 28), Vector3(22.1, 5, 28), 2.8, METAL)
	for z in [-19.5, -16.5]:
		baranda(Vector3(-16, 8.6, z), Vector3(-16, 8.6, z))

	# Grúa con carga colgada sobre la imprenta
	bloque(Vector3(19, -16, -22), Vector3(1.5, 36, 1.5), OCRE)
	bloque(Vector3(8, 19, -22), Vector3(26, 0.8, 0.8), OCRE)
	bloque(Vector3(21, 18, -22), Vector3(3, 2.4, 2.4), GRIS.darkened(0.4))
	colgado(Vector3(0, 6.5, -22), Vector3(4, 2.4, 2.4), 19)
	colgado(Vector3(12.5, 7.5, -22), Vector3(2.2, 2.2, 2.2), 19)
	pescante(Vector3(2, 3.5, 21.6), Vector3(2.2, 1.5, 2.2), Vector3(5.5, 2, 21.6))
	pescante(Vector3(-12.6, 7.5, 12.8), Vector3(2.2, 1.5, 2.2), Vector3(-12.6, 5, 16.5))

	cajas([Vector3(-26, 9, -20), Vector3(-26, 10.2, -20), Vector3(-24.6, 9, -20), Vector3(-19, 9, 4), Vector3(-32, 9, 3), Vector3(-38, 5, -9), Vector3(-26, 5, 3), Vector3(-19, 5, -21),
		Vector3(3, 5, -3), Vector3(4.3, 5, -3), Vector3(3.6, 6.2, -3), Vector3(-7, 5, 4), Vector3(13, 5, -29.5), Vector3(-7, 1, -14), Vector3(13, 1, -20), Vector3(0, 1, 5.8),
		Vector3(26, 9, 4), Vector3(27.3, 9, 4), Vector3(41, 9, 5), Vector3(26, 5, 14), Vector3(41, 5, 16), Vector3(-7, 2, 19), Vector3(11, 2, 31), Vector3(38, 12, 28)])
	barriles([Vector3(-20, 9, -21), Vector3(-37, 9, 17), Vector3(-41, 5, 3), Vector3(-19, 5, 18), Vector3(14, 5, -14), Vector3(-8, 5, -30), Vector3(8, 1, -29), Vector3(-8, 1, 6),
		Vector3(24, 9, 14), Vector3(42, 9, -8), Vector3(36, 5, -1), Vector3(41, 5, 29), Vector3(-8, 2, 32), Vector3(6, 2, 20)])
	baldes([Vector3(-30, 9, -3), Vector3(2, 5, -12), Vector3(5, 1, -15), Vector3(30, 9, 8), Vector3(35, 5, 7), Vector3(-2, 2, 22), Vector3(-27, 5, -12)])
	fuegos([Vector3(-18, 9, -8), Vector3(-1, 5, 1), Vector3(35, 9, 16), Vector3(11, 2, 18)])
	pesadas([Vector3(-22, 9, 10), Vector3(9, 5, -1), Vector3(24.5, 9, 29)])
	pieza(T.TANQUE, Vector3(31, 5, 29.5), Vector3(1.5, 2.2, 1.5))

	objetos = [[Armas.BAZOOCA, Vector3(39, 12, 24)], [Armas.RIFLE, Vector3(2, 5, 28)], [Armas.MINIGUN, Vector3(-41, 9, -10)], [Armas.ESCOPETA, Vector3(-37, 5, -20)], [Armas.LANZAGRANADAS, Vector3(4, 1, -16)],
		[Armas.ESPADA, Vector3(-24, 9, 17)], [Armas.ESPADA, Vector3(41, 5, 6)], [Armas.SUBFUSIL, Vector3(4, 5, -13)], [Armas.SUBFUSIL, Vector3(38, 9, 12)], [Armas.SUBFUSIL, Vector3(-40, 5, 10)],
		[Armas.BATE, Vector3(-6, 1, -22)], [Armas.BATE, Vector3(26, 5, 22)], [Armas.HACHA, Vector3(9, 2, 24)], [Armas.PISTOLA, Vector3(-30, 9, 6)], [Armas.LANZALLAMAS, Vector3(25, 9, 0)], [Objetos.CHALECO, Vector3(-19, 5, -3)], [Objetos.CHALECO, Vector3(14, 5, 7)],
		[Objetos.MUNICION, Vector3(-19, 5, -5)], [Objetos.MUNICION, Vector3(14, 5, 5)], [Objetos.MUNICION, Vector3(-3, 1, -9)], [Objetos.MUNICION, Vector3(25, 9, -2)], [Objetos.MUNICION, Vector3(-3, 2, 31)],
		[Objetos.BOTIQUIN, Vector3(-41, 5, 17)], [Objetos.BOTIQUIN, Vector3(12, 1, -9)], [Objetos.BOTIQUIN, Vector3(41, 5, 22)], [Objetos.BOTIQUIN, Vector3(-28, 9, -13)]]
