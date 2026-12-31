extends Mapa
# "Andamios": en lo alto de la ciudad, dos obras separadas por un vacío mortal. En una levantan un mate gigante,
# rodeado de andamios; la otra es un edificio a medio hacer, con taller abajo y pisos abiertos arriba.
const LOSA := Color(0.6, 0.59, 0.56)
const TABLA := Color(0.72, 0.55, 0.32)
const METAL := Color(0.62, 0.64, 0.7)
const MATE := Color(0.52, 0.24, 0.14)
const VERDE := Color(0.45, 0.62, 0.25)
const AZUL := Color(0.22, 0.4, 0.6)
const AMARILLO := Color(0.92, 0.72, 0.18)
const LADRILLO := Color(0.7, 0.4, 0.3)
const V := T.VIDRIO
const M := Vector3(-13, 0, 0) # el mate

func armar() -> void:
	con_auto = false
	zona = Rect2(-28, -10, 53, 20)
	centro = Vector3(-2, 3, 0)
	vista = Vector3(25, 15, 5)
	lado_zona = 80.0
	cielo = Color(0.62, 0.82, 0.95)
	ambiente = Color(0.8, 0.8, 0.84)
	fuerza_ambiente = 0.8
	sol_giro = Vector3(-55, 30, 0)
	ciudad(62, -42, Color(0.5, 0.56, 0.68), Color(0.85, 0.93, 1.0))
	adorno(Vector3(0, -18.2, 0), Vector3(130, 0.2, 110), Color(0.38, 0.4, 0.44))
	for k in 14:
		adorno(Vector3(-1, -18.0, -45 + 7 * k), Vector3(0.4, 0.05, 3.0), Color(0.95, 0.9, 0.7))
	_edificio(-27, -5, LADRILLO)
	_edificio(3, 24, LOSA.darkened(0.12))
	_mate()
	_andamios()
	_obra()
	_cruces()
	_cosas()

func _edificio(x0: float, x1: float, color: Color) -> void: # de la losa para abajo
	bloque(Vector3((x0 + x1) * 0.5, -18, 0), Vector3(x1 - x0, 17.5, 16), color)
	piso(x0, -8, x1, 8, 0, LOSA, [], 0.5)
	for f in 4:
		var y := -3.6 - 3.9 * f
		for s in [-1.0, 1.0]:
			for k in 5:
				adorno(Vector3(lerpf(x0, x1, (k + 0.5) / 5), y, 8.03 * s), Vector3(2.4, 1.8, 0.1), Color(0.4, 0.55, 0.7))
			adorno(Vector3(x0 - 0.03 if s < 0 else x1 + 0.03, y, 0), Vector3(0.1, 1.8, 12.5), Color(0.4, 0.55, 0.7))

func _mate() -> void:
	tronco(M, 2.4, 3.4, 3.0, MATE, MATE, 14)
	tronco(M + Vector3.UP * 3.0, 3.4, 2.9, 3.0, MATE.lightened(0.05), VERDE, 14)
	tronco(M + Vector3.UP * 6.0, 3.1, 3.1, 1.2, Color(0.8, 0.82, 0.86), VERDE, 14)
	bloque_t(Vector3(0.45, 6.5, 0.45), Transform3D(Basis(Vector3.BACK, -0.35), M + Vector3(0.4, 9.8, -1.4)), Color(0.8, 0.82, 0.86)) # bombilla
	cartel("PRÓXIMAMENTE", M + Vector3(0, 4.1, 3.6), 0.0, AMARILLO, 80)

func _andamios() -> void: # x -19,6..-6,4: vuelta completa a 3 m, media vuelta a 6
	piso(-19.6, -6.6, -6.4, 6.6, 3.0, TABLA, [Rect2(-17, -4.0, 8, 8)], 0.2)
	piso(-19.6, -6.6, -6.4, -4.0, 6.0, TABLA, [], 0.2)
	piso(-9.0, -4.0, -6.4, 6.6, 6.0, TABLA, [], 0.2)
	for x in [-19.4, -13.0, -6.6]:
		for z in [-6.4, 6.4]:
			bloque(Vector3(x, 0, z), Vector3(0.16, 2.8, 0.16), METAL)
			if z < 0 or x > -7:
				bloque(Vector3(x, 3, z), Vector3(0.16, 2.8, 0.16), METAL)
	for s in [-1.0, 1.0]:
		for k in 2:
			for g in [-1.0, 1.0]:
				adorno(Vector3(-16.2 + 6.4 * k, 1.4, 6.5 * s), Vector3(6.8, 0.08, 0.08), METAL.darkened(0.15), false, Vector3(0, 0, 24.0 * g))
	rampa(Vector3(-26.6, 0, 5.3), Vector3(-19.6, 3.0, 5.3), 2.4, TABLA)
	escalera(Vector3(-20.2, 3.0, -5.4), 3.0, Vector3.RIGHT)
	piso(-21.6, -6.6, -19.6, -4.0, 3.0, TABLA, [], 0.2)
	for z in [-6.4, -4.2]:
		bloque(Vector3(-21.4, 0, z), Vector3(0.16, 2.8, 0.16), METAL)
	escalera(Vector3(-22.2, 0, -5.3), 3.0, Vector3.RIGHT)
	piso(-10.2, -1.2, -9.0, 1.2, 6.0, TABLA, [], 0.2)
	escalera(Vector3(-9.45, 6.0, 0), 1.2, Vector3.LEFT)
	recorridos.append([Vector3(-8.0, 6.0, 0.9), Vector3(-11.4, 7.2, 1.0)]) # arriba del mate
	baranda(Vector3(-19.5, 6.0, -6.5), Vector3(-6.5, 6.0, -6.5), AMARILLO)

func _obra() -> void: # x 3..24: taller a 0, piso abierto a 4,5 y media losa a 9
	var subida := Rect2(12.6, 5.0, 9.6, 2.8)
	piso(2.7, -8.3, 24.3, 8.3, 4.5, LOSA, [subida, Rect2(20.4, -7.6, 3.4, 3.4)], 0.35)
	rampa(Vector3(22.2, 0, 6.4), Vector3(12.6, 4.5, 6.4), 2.6, METAL)
	for s in [-1.0, 1.0]:
		muro(Vector2(3, 7.85 * s), Vector2(24, 7.85 * s), 0, 4.15, LADRILLO, [[2, 4.5, 0.9, 3.1, V], [9, 4.5, 0.9, 3.1, V], [16, 3.6, 0.9, 3.1, V]], 0.3)
	muro(Vector2(3.15, -8), Vector2(3.15, 8), 0, 4.15, LADRILLO, [[1.0, 4.4, 0.9, 3.1, V], [6.6, 2.8, 0, 3.1, -1], [10.6, 4.4, 0.9, 3.1, V]], 0.3)
	muro(Vector2(23.85, -8), Vector2(23.85, 8), 0, 4.15, LADRILLO, [[5, 5, 0.9, 3.1, V]], 0.3)
	muro(Vector2(12.2, -7.7), Vector2(12.2, 4.8), 0, 4.15, AZUL, [[1.4, 2.6, 0, 3.0, -1], [7.8, 2.6, 0, 3.0, T.TABIQUE]], 0.25)
	for z in [-4.6, 4.4]:
		bloque(Vector3(7.6, 0, z), Vector3(3.4, 0.95, 1.3), TABLA)
	bloque(Vector3(17, 0, 0.6), Vector3(3.4, 0.95, 1.3), TABLA)
	lampara(Vector3(7.6, 3.6, 0), Color(1.0, 0.9, 0.7), 12, 2.0)
	lampara(Vector3(17.5, 3.6, 0), Color(1.0, 0.9, 0.7), 12, 2.0)
	# Arriba: columnas, una pared a medio levantar y la losa del fondo
	piso(9.4, -8.3, 24.3, 0.6, 9.0, LOSA, [Rect2(20.4, -7.6, 3.4, 3.4)], 0.35)
	for x in [3.3, 9.8, 16.6, 23.8]:
		for z in [-7.8, 0.1, 7.8]:
			bloque(Vector3(x, 4.5, z), Vector3(0.45, 4.15 if z < 5 and x > 9 else 5.4, 0.45), LOSA.darkened(0.15))
	muro(Vector2(9.8, 0.1), Vector2(23.8, 0.1), 4.5, 2.4, LADRILLO, [[2.0, 3.0, 0, 2.4, T.LADRILLO], [8.0, 2.8, 0, 2.4, -1]], 0.3)
	muro(Vector2(16.6, -7.8), Vector2(16.6, 0.1), 4.5, 4.15, LADRILLO, [[2.6, 2.6, 0, 3.0, -1]], 0.3)
	bloque(Vector3(6.5, 9.2, -7.8), Vector3(6.6, 0.5, 0.5), AZUL) # vigas sin losa
	bloque(Vector3(6.5, 9.2, 0.1), Vector3(6.6, 0.5, 0.5), AZUL)
	escalera(Vector3(8.7, 4.5, -4), 4.5, Vector3.RIGHT)
	bloque(Vector3(13.4, 9, -6.0), Vector3(2.6, 1.3, 1.6), VERDE) # bolsas de yerba
	bloque(Vector3(6.4, 4.5, 6.0), Vector3(2.6, 1.2, 1.4), VERDE)
	muro(Vector2(9.4, -8.1), Vector2(24.2, -8.1), 9, 0.7, LADRILLO, [], 0.3)
	muro(Vector2(24.1, -8.1), Vector2(24.1, 0.6), 9, 0.7, LADRILLO, [], 0.3)

func _cruces() -> void:
	piso(-5, -1.2, 3, 1.2, 0, TABLA, [], 0.25)
	rampa(Vector3(2.7, 4.5, -5.3), Vector3(-6.4, 6.0, -5.3), 1.9, TABLA)
	# La grúa torre: el brazo pasa por encima de las dos obras
	bloque(Vector3(-24.6, 0, -1.6), Vector3(1.0, 15.4, 1.0), AMARILLO)
	bloque(Vector3(-5.6, 15.4, -1.6), Vector3(41, 0.7, 0.7), AMARILLO)
	bloque(Vector3(-26.0, 14.0, -1.6), Vector3(1.6, 1.4, 1.6), LOSA.darkened(0.4))
	bloque(Vector3(-1.7, 15.4, 2.0), Vector3(0.6, 0.6, 7.2), AMARILLO)
	colgado(Vector3(-1.7, 2.9, 4.8), Vector3(2.6, 1.6, 2.4), 15.4) # entre las dos obras
	colgado(Vector3(5.6, 7.4, -1.6), Vector3(2.2, 1.6, 2.2), 15.4) # a un salto de la losa de arriba

func _cosas() -> void:
	vehiculos = [[Auto.Clase.ELEVADOR, Vector3(22.1, 0.04, -5.9), 0.0, Vector3.UP * 9.0]]
	cajas([Vector3(-25.6, 0, -6.8), Vector3(-24.3, 0, -6.8), Vector3(-25, 1.2, -6.8), Vector3(-6, 0, 7.2), Vector3(5, 0, -6.8), Vector3(14, 0, -6.8), Vector3(22.8, 4.5, 3), Vector3(18.6, 4.5, -6.8), Vector3(18, 9, -1)])
	barriles([Vector3(-6, 0, -7), Vector3(-7.2, 6, 5.8), Vector3(13.4, 0, 3.4), Vector3(4.4, 4.5, 2.4), Vector3(11, 9, -1), Vector3(-18.6, 3, 5.8)])
	baldes([Vector3(-22, 0, 2.4), Vector3(-7.4, 3, -5.8), Vector3(10.6, 0, 1), Vector3(12, 4.5, 3.4)])
	fuegos([Vector3(-26, 0, 7.2)])
	pesadas([Vector3(-22.6, 0, -2.8)])
	apariciones = [Vector3(-25.4, 0.2, 2), Vector3(-20.8, 0.2, 0), Vector3(-6.2, 0.2, 3), Vector3(-13, 0.2, -7.3), Vector3(-13, 3.2, 5.4), Vector3(-8, 3.2, 0), Vector3(-13, 6.2, -5.4), Vector3(5, 0.2, -2), Vector3(9.6, 0.2, 6.6), Vector3(16, 0.2, -3), Vector3(22.4, 0.2, 2), Vector3(5, 4.7, -3.4), Vector3(13, 4.7, -4), Vector3(19, 4.7, 2.6), Vector3(16, 9.2, -4)]
	objetos = [[Armas.BAZOOCA, Vector3(-13.4, 7.2, 1.2)], [Armas.RIFLE, Vector3(18.4, 9, -4.4)], [Armas.LANZAGRANADAS, Vector3(-7.6, 6, 3)], [Armas.ESCOPETA, Vector3(18.6, 0, -4)], [Armas.SUBFUSIL, Vector3(-18.6, 3, -1)], [Armas.SUBFUSIL, Vector3(8, 4.5, 3)],
		[Objetos.BOTIQUIN, Vector3(-18, 0, 7.2)], [Objetos.BOTIQUIN, Vector3(9, 0, 1.6)], [Objetos.BOTIQUIN, Vector3(12, 9, -3)], [Objetos.MUNICION, Vector3(-24, 0, -5)], [Objetos.MUNICION, Vector3(14.6, 4.5, -2)], [Objetos.CHALECO, Vector3(20.6, 0, -1)]]
