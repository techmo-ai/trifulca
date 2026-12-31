extends Mapa
# "Andamios": un galpón donde están construyendo un mate gigante. Andamios de tres niveles lo rodean,
# y en un costado hay un taller de dos pisos.
const PARED := Color(0.55, 0.42, 0.36)
const PISO := Color(0.55, 0.54, 0.5)
const TABLA := Color(0.7, 0.54, 0.32)
const METAL := Color(0.62, 0.64, 0.7)
const MATE := Color(0.52, 0.24, 0.14)
const VERDE := Color(0.45, 0.62, 0.25)
const AZUL := Color(0.22, 0.4, 0.6)
const AMARILLO := Color(0.92, 0.72, 0.18)

func armar() -> void:
	con_auto = false
	zona = Rect2(-23, -18, 58, 36)
	centro = Vector3(5, 0, 0)
	vista = Vector3(20, 13, 4)
	lado_zona = 80.0
	cielo = Color(0.75, 0.82, 0.88)
	ambiente = Color(0.8, 0.77, 0.74)
	fuerza_ambiente = 0.8
	sol_giro = Vector3(-60, 20, 0)
	piso(-23, -18, 35, 18, 0, PISO, [], 1.0)
	# El galpón: paredes altas con ventanales, cabriadas y sin techo, para que entre el sol
	for s in [-1.0, 1.0]:
		bloque(Vector3(6, 0, 18.3 * s), Vector3(58, 9, 0.6), PARED)
		bloque_t(Vector3(58, 12, 0.6), Transform3D(Basis.IDENTITY, Vector3(6, 15, 18.3 * s)), PARED, false)
		for k in 8:
			adorno(Vector3(-19 + 7.2 * k, 6.4, 17.96 * s), Vector3(4.4, 2.6, 0.1), Color(0.72, 0.9, 1.0), true)
			for q in 3:
				adorno(Vector3(-20.2 + 7.2 * k + 1.2 * q, 6.4, 17.9 * s), Vector3(0.12, 2.6, 0.1), METAL.darkened(0.4))
	for x in [-23.3, 35.3]:
		bloque(Vector3(x, 0, 0), Vector3(0.6, 9, 37.2), PARED)
		bloque_t(Vector3(0.6, 12, 37.2), Transform3D(Basis.IDENTITY, Vector3(x, 15, 0)), PARED, false)
	for x in [-14.0, 0.0, 14.0]:
		bloque(Vector3(x, 15, 0), Vector3(0.7, 0.7, 36.6), AZUL)
		for s in [-1.0, 1.0]:
			bloque(Vector3(x, 0, 17.6 * s), Vector3(0.7, 15, 0.7), AZUL)
	_mate()
	_andamios()
	_taller()
	_cosas()

func _mate() -> void:
	tronco(Vector3.ZERO, 3.2, 4.4, 3.4, MATE, MATE, 14)
	tronco(Vector3(0, 3.4, 0), 4.4, 3.7, 3.4, MATE.lightened(0.05), VERDE, 14)
	tronco(Vector3(0, 6.8, 0), 3.9, 3.9, 0.7, Color(0.8, 0.82, 0.86), VERDE, 14)
	bloque_t(Vector3(0.45, 6.5, 0.45), Transform3D(Basis(Vector3.BACK, -0.35), Vector3(1.6, 9.6, 0)), Color(0.8, 0.82, 0.86)) # bombilla
	cartel("PRÓXIMAMENTE", Vector3(0, 4.6, 4.75), 0.0, AMARILLO, 110)

func _andamios() -> void:
	# Primer anillo, a 3 m: los cuatro lados, con rampa
	piso(-8.4, -8.4, 8.4, 8.4, 3.0, TABLA, [Rect2(-5.4, -5.4, 10.8, 10.8)], 0.2)
	for x in [-8.2, -2.8, 2.8, 8.2]:
		for z in [-8.2, -5.5, 5.5, 8.2]:
			bloque(Vector3(x, 0, z), Vector3(0.16, 2.8, 0.16), METAL)
	for s in [-1.0, 1.0]:
		for k in 3:
			for g in [-1.0, 1.0]:
				adorno(Vector3(-5.5 + 5.5 * k, 1.4, 8.2 * s), Vector3(6.0, 0.08, 0.08), METAL.darkened(0.15), false, Vector3(0, 0, 0.47 * g))
	rampa(Vector3(-15.4, 0, 7.0), Vector3(-8.4, 3.0, 7.0), 2.6, TABLA)
	# Segundo nivel, a 6 m: norte y este; tercero, a 9 m: el puente al borde del mate
	piso(-8.4, -8.4, 8.4, -5.6, 6.0, TABLA, [], 0.2)
	piso(5.6, -5.6, 8.4, 8.4, 6.0, TABLA, [], 0.2)
	for p in [Vector3(-8.2, 3, -8.2), Vector3(0, 3, -8.2), Vector3(8.2, 3, -8.2), Vector3(-8.2, 3, -5.8), Vector3(8.2, 3, 0), Vector3(8.2, 3, 8.2), Vector3(5.8, 3, 8.2)]:
		bloque(p, Vector3(0.16, 2.8, 0.16), METAL)
	escalera(Vector3(-9.0, 3.0, -7.0), 3.0, Vector3.RIGHT)
	piso(-10.4, -8.4, -8.4, -5.6, 3.0, TABLA, [], 0.2)
	bloque(Vector3(-10.2, 0, -8.2), Vector3(0.16, 2.8, 0.16), METAL)
	bloque(Vector3(-10.2, 0, -5.8), Vector3(0.16, 2.8, 0.16), METAL)
	recorridos.append([Vector3(6.4, 6.0, 0), Vector3(3.2, 7.5, 0.6)])
	# Torres sueltas, unidas a saltos con el anillo
	andamio(Vector3(-16, 0, -8), Vector2(4, 3), 6.0, 2, METAL, TABLA)
	escalera(Vector3(-16, 0, -5.9), 6.0, Vector3.FORWARD)
	recorridos.append([Vector3(-14.2, 6.0, -8), Vector3(-9.6, 3.0, -7.6)])
	andamio(Vector3(13.5, 0, -7), Vector2(4, 3), 6.0, 2, METAL, TABLA)
	recorridos.append([Vector3(8.0, 6.0, -7), Vector3(12, 6.0, -7)])
	andamio(Vector3(0, 0, 13.6), Vector2(4, 3), 4.5, 1, METAL, TABLA)
	recorridos.append([Vector3(0, 3.0, 8.0), Vector3(0, 4.5, 12.6)])
	bloque(Vector3(7, 15, -1), Vector3(14, 0.5, 0.5), AZUL)
	bloque(Vector3(-18, 15, -8), Vector3(8, 0.5, 0.5), AZUL)
	bloque(Vector3(2, 15, 7), Vector3(4.6, 0.5, 0.5), AZUL)
	for p in [Vector3(0, 4.4, -11.9), Vector3(11.9, 4.4, -1), Vector3(-20.6, 4.4, -8), Vector3(2.6, 5.1, 7.0)]:
		colgado(p, Vector3(2.0, 1.6, 2.0), 15)

func _taller() -> void: # x 20..34, todo el ancho
	muro(Vector2(20, -17.8), Vector2(20, 17.8), 0, 3.9, AZUL, [[3, 4, 0, 3.2, -1], [11, 4, 1.0, 3.0, T.VIDRIO], [20.6, 4, 1.0, 3.0, T.VIDRIO], [28.6, 4, 0, 3.2, -1]])
	piso(19.6, -18, 35, 18, 4.2, TABLA.darkened(0.12), [Rect2(23, 12.4, 9.6, 3.4)], 0.3)
	rampa(Vector3(32.6, 0, 14.1), Vector3(23, 4.2, 14.1), 3.0, METAL)
	muro(Vector2(20, -17.8), Vector2(20, 17.8), 4.2, 3.4, AZUL.lightened(0.1), [[2, 5, 0.9, 2.8, T.VIDRIO], [9.8, 4, 0, 3.4, -1], [16, 5, 0.9, 2.8, T.VIDRIO], [24, 6, 0.9, 2.8, T.VIDRIO]])
	recorridos.append([Vector3(15.2, 6.0, -7), Vector3(20.6, 4.2, -6.4)])
	muro(Vector2(20, 2), Vector2(35, 2), 0, 3.9, PARED, [[6, 4, 0, 3.2, T.TABIQUE]], 0.3)
	for x in [23.5, 28.0]:
		bloque(Vector3(x, 0, -9), Vector3(2.6, 0.95, 1.2), TABLA)
		bloque(Vector3(x + 2, 4.2, 3), Vector3(2.6, 0.95, 1.2), TABLA)
	for z in [-14.0, 7.0]:
		lampara(Vector3(28, 3.5, z), Color(1.0, 0.9, 0.7), 13, 2.0)

func _cosas() -> void:
	vehiculos = [[Auto.Clase.ELEVADOR, Vector3(15, 0.04, 2), 0.0, Vector3.UP * 4.2]]
	piso(16.6, 0.4, 19.6, 3.6, 4.2, METAL, [], 0.25) # del elevador al taller
	bloque(Vector3(17, 0, 2), Vector3(0.3, 3.95, 0.3), METAL)
	muro(Vector2(17, 3.6), Vector2(19.6, 3.6), 4.2, 1.0, METAL, [], 0.15)
	cajas([Vector3(-20, 0, -14), Vector3(-21.3, 0, -14), Vector3(-20.6, 1.2, -14), Vector3(-6, 0, 12), Vector3(17, 0, -14), Vector3(24, 0, 7), Vector3(-16.6, 6.0, -8.4), Vector3(32, 4.2, -8), Vector3(8, 0, -14)])
	barriles([Vector3(-21, 0, 8), Vector3(9.8, 0, 9.8), Vector3(33, 0, -15), Vector3(-7, 3.0, 6.6), Vector3(7.4, 6.0, 6.6), Vector3(24, 4.2, -14)])
	baldes([Vector3(-12, 0, -3), Vector3(6.6, 3.0, -7), Vector3(22, 0, -2), Vector3(10.5, 0, 3)])
	fuegos([Vector3(-21, 0, 16), Vector3(33, 0, 4)])
	pesadas([Vector3(-19, 0, 0)])
	for p in [Vector3(-10, 0, 14), Vector3(10, 0, -11.5), Vector3(-19, 0, -4.5)]: # bolsas de yerba
		bloque(p, Vector3(2.6, 1.2, 1.4), VERDE)
	apariciones = [Vector3(-21, 0.2, -10), Vector3(-20, 0.2, 13), Vector3(15, 0.2, 15), Vector3(15, 0.2, -11.5), Vector3(-2, 0.2, -15), Vector3(32, 0.2, -4), Vector3(23, 0.2, 10), Vector3(31, 4.4, -13), Vector3(23, 4.4, 6), Vector3(-6.8, 3.2, 0)]
	objetos = [[Armas.BAZOOCA, Vector3(0, 6.0, -7)], [Armas.RIFLE, Vector3(-15, 6.0, -7.6)], [Armas.LANZAGRANADAS, Vector3(7, 6.0, 4)], [Armas.ESCOPETA, Vector3(30, 0, -13)], [Armas.SUBFUSIL, Vector3(-6.8, 3.0, -3)], [Armas.HACHA, Vector3(-18, 0, 7)], [Armas.BATE, Vector3(5, 0, 11.5)], [Armas.BATE, Vector3(12, 0, -2.5)], [Armas.ESPADA, Vector3(-9, 0, -14)], [Armas.SUBFUSIL, Vector3(30, 4.2, 9.5)], [Armas.HACHA, Vector3(27, 0, 5)],
		[Objetos.BOTIQUIN, Vector3(6, 3.0, 7)], [Objetos.BOTIQUIN, Vector3(22, 0, -15)], [Objetos.BOTIQUIN, Vector3(-20, 0, 4)], [Objetos.MUNICION, Vector3(12, 0, 8)], [Objetos.MUNICION, Vector3(-12, 0, -13)], [Objetos.MUNICION, Vector3(32, 4.2, 1)], [Objetos.CHALECO, Vector3(7, 6.0, -1.5)]]
