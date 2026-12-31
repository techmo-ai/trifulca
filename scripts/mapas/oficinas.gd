extends Mapa
# "Oficinas": edificio alrededor de un patio de luz con techo de vidrio. Dos rampas, un ascensor que pasa por los
# tres niveles y un cartel gigante en la azotea, con pasarela propia.
const PARED := Color(0.78, 0.8, 0.82)
const AZUL := Color(0.2, 0.42, 0.6)
const ALFOMBRA := Color(0.36, 0.46, 0.5)
const LOSA := Color(0.6, 0.62, 0.64)
const MADERA := Color(0.62, 0.45, 0.28)
const NARANJA := Color(0.92, 0.5, 0.18)
const VERDE := Color(0.3, 0.56, 0.3)
const V := T.VIDRIO

func armar() -> void:
	con_auto = false
	zona = Rect2(-28, -21, 56, 42)
	vista = Vector3(30, 17, 3)
	lado_zona = 70.0
	cielo = Color(0.98, 0.72, 0.5)
	ambiente = Color(0.78, 0.76, 0.85)
	fuerza_ambiente = 0.75
	sol_giro = Vector3(-48, 30, 0)
	piso(-28, -21, 28, 21, 0, Color(0.5, 0.5, 0.52), [], 1.0)
	for s in [-1.0, 1.0]: # paredón de la manzana
		bloque(Vector3(0, 0, 21.3 * s), Vector3(57.2, 3.4, 0.6), LOSA.darkened(0.2))
		bloque(Vector3(28.3 * s, 0, 0), Vector3(0.6, 3.4, 42), LOSA.darkened(0.2))
		bloque_t(Vector3(57.2, 16, 0.6), Transform3D(Basis.IDENTITY, Vector3(0, 11.4, 21.3 * s)), LOSA, false)
		bloque_t(Vector3(0.6, 16, 42), Transform3D(Basis.IDENTITY, Vector3(28.3 * s, 11.4, 0)), LOSA, false)
	ciudad(75, -8, Color(0.4, 0.36, 0.5), Color(1.0, 0.85, 0.5))
	_planta(0.0)
	_planta(4.5)
	# Primer piso: balcón alrededor del patio de luz
	adorno(Vector3(0, 0.02, 0), Vector3(39.4, 0.03, 25.4), ALFOMBRA)
	piso(-20, -13, 20, 13, 4.5, ALFOMBRA, [Rect2(-5, -4, 10, 8), Rect2(-18, -11.2, 9.5, 3.2), Rect2(15, -1.7, 3.4, 3.4)], 0.35)
	rampa(Vector3(-18, 0, -9.6), Vector3(-8.5, 4.5, -9.6), 3.0, LOSA)
	baranda(Vector3(-5, 4.5, -4), Vector3(5, 4.5, -4), NARANJA)
	baranda(Vector3(-5, 4.5, 4), Vector3(5, 4.5, 4), NARANJA)
	# Azotea
	piso(-20.4, -13.4, 20.4, 13.4, 9.0, LOSA, [Rect2(-5, -4, 10, 8), Rect2(6.5, 8, 9.5, 3.2), Rect2(15, -1.7, 3.4, 3.4)], 0.35)
	rampa(Vector3(6.5, 4.5, 9.6), Vector3(16, 9.0, 9.6), 3.0, LOSA)
	for x in [-1.7, 1.7]:
		bloque(Vector3(x, 8.7, 0), Vector3(0.3, 0.3, 8), NARANJA)
	for x in [-3.42, 0.0, 3.42]: # el techo de vidrio: se camina, y se rompe
		for z in [-2.0, 2.0]:
			pieza(V, Vector3(x, 8.86, z), Vector3(3.08, 0.12, 3.96))
	_azotea()
	_muebles()
	_cosas()

func _planta(y: float) -> void:
	var c := PARED if y > 0.0 else PARED.darkened(0.1)
	var alto := 4.15
	var puerta := -1 if y == 0.0 else V
	for s in [-1.0, 1.0]:
		muro(Vector2(-20, 13 * s), Vector2(20, 13 * s), y, alto, c, [[2, 5, 0.9, 3.2, V], [9, 5, 0.9, 3.2, V], [17.5, 5, 0, 3.3, puerta], [26, 5, 0.9, 3.2, V], [33, 5, 0.9, 3.2, V]])
		muro(Vector2(20 * s, -13), Vector2(20 * s, 13), y, alto, c, [[2.5, 5, 0.9, 3.2, V], [11, 4, 0, 3.3, puerta], [18.5, 5, 0.9, 3.2, V]])
	adorno(Vector3(0, y + 4.3, 13.3), Vector3(40.8, 0.5, 0.2), AZUL)
	adorno(Vector3(0, y + 4.3, -13.3), Vector3(40.8, 0.5, 0.2), AZUL)
	for x in [-5.4, 5.4]:
		for z in [-4.4, 4.4]:
			bloque(Vector3(x, y, z), Vector3(0.6, alto, 0.6), AZUL)
	for x in [14.8, 18.6]: # guías del ascensor
		adorno(Vector3(x, y + 2.2, 0), Vector3(0.2, 4.5, 0.3), NARANJA)
	for x in [-13.0, 11.0]:
		lampara(Vector3(x, y + 3.7, 1.0), Color(1.0, 0.93, 0.8), 13, 1.8)

func _azotea() -> void:
	# Cartel con pasarela: se sube por la escalera del medio
	for x in [-8.0, 0.0, 8.0]:
		bloque(Vector3(x, 9, -11.6), Vector3(0.45, 3.0, 0.45), AZUL.darkened(0.3))
		adorno(Vector3(x, 13.5, -11.9), Vector3(0.3, 6.0, 0.3), AZUL.darkened(0.3))
	bloque(Vector3(0, 12.0, -11.2), Vector3(19, 0.3, 2.2), LOSA.darkened(0.25))
	escalera(Vector3(0, 9, -9.5), 3.3, Vector3.FORWARD)
	bloque(Vector3(0, 13.4, -12.2), Vector3(18, 4.4, 0.3), Color(0.98, 0.95, 0.86))
	bloque(Vector3(0, 13.2, -12.25), Vector3(18.6, 0.25, 0.45), NARANJA)
	cartel("MATES DON PEPE", Vector3(0, 15.9, -12.0), 0.0, Color(0.85, 0.25, 0.15), 190)
	cartel("EL QUE CEBA GANA", Vector3(0, 14.4, -12.0), 0.0, AZUL, 100)
	# Casilla, tanque y aires: cubiertas
	bloque(Vector3(-15, 9, 7), Vector3(5, 2.8, 4), PARED)
	saltos([Vector3(-9.5, 9.0, 7), Vector3(-10.4, 10.4, 3.6), Vector3(-14.4, 11.8, 2.2)], MADERA, 9.0, 2.2)
	recorridos.append([Vector3(-14.4, 11.8, 2.2), Vector3(-15, 11.8, 5.6)])
	for p in [Vector3(-13, 9, -6), Vector3(10, 9, -6), Vector3(9, 9, 4)]:
		bloque(p, Vector3(2.4, 1.3, 1.6), LOSA.lightened(0.2))
		adorno(p + Vector3(0, 0.7, 0.82), Vector3(1.6, 0.9, 0.06), Color(0.3, 0.32, 0.35))
	escalera(Vector3(-12, 0, 14.0), 9.0, Vector3.FORWARD)

func _escritorio(p: Vector3, giro := 0.0) -> void:
	bloque(p, Vector3(2.0, 0.85, 1.0), MADERA, giro)
	adorno(p + Vector3.UP * 1.12, Vector3(0.7, 0.5, 0.08), Color(0.15, 0.17, 0.2), false, Vector3(0, giro, 0))

func _muebles() -> void:
	# Planta baja: recepción y puestos con mamparas que se rompen
	bloque(Vector3(0, 0, 8.6), Vector3(5, 1.15, 1.1), NARANJA)
	for z in [2.0, 6.5]:
		for x in [-16.0, -11.0]:
			_escritorio(Vector3(x, 0, z))
			pieza(T.TABIQUE, Vector3(x, 0, z + 1.4), Vector3(4.0, 1.5, 0.2))
	for z in [-9.5, -5.5]:
		_escritorio(Vector3(11, 0, z))
		pieza(T.TABIQUE, Vector3(13.4, 0, z), Vector3(0.2, 1.5, 3.0))
	bloque(Vector3(0, 0, 0), Vector3(3.4, 0.6, 3.4), PARED.darkened(0.2)) # cantero del patio
	tronco(Vector3(0, 0.6, 0), 0.25, 0.18, 2.4, MADERA.darkened(0.3), MADERA, 7)
	for k in 3:
		adorno(Vector3(0, 3.0 + 0.6 * k, 0), Vector3(2.8 - 0.7 * k, 0.7, 2.8 - 0.7 * k), VERDE.lightened(0.06 * k), false, Vector3(0, 0.5 * k, 0))
	# Primer piso: sala de reuniones vidriada y puestos
	muro(Vector2(7.5, -5), Vector2(20, -5), 4.5, 3.2, AZUL, [[1.0, 4, 0.3, 3.0, V], [6.5, 2.6, 0, 3.0, -1]], 0.25)
	bloque(Vector3(13, 4.5, -9), Vector3(5, 0.85, 1.8), MADERA)
	for x in [-16.0, -11.0]:
		_escritorio(Vector3(x, 4.5, 3))
		pieza(T.TABIQUE, Vector3(x, 4.5, 4.4), Vector3(4.0, 1.5, 0.2))
	bloque(Vector3(-4, 4.5, 8.5), Vector3(3.4, 0.8, 1.2), NARANJA)

func _cosas() -> void:
	vehiculos = [[Auto.Clase.ELEVADOR, Vector3(16.7, 0.04, 0), 0.0, Vector3.UP * 9.0], [Auto.Clase.BICI, Vector3(-24, 0.3, 17), 0.0]]
	for p in [Vector3(-24, 0, -8), Vector3(24, 0, 8), Vector3(8, 0, 17), Vector3(-6, 0, -17)]: # canteros de la vereda
		bloque(p, Vector3(3, 0.7, 1.4), PARED.darkened(0.25))
		adorno(p + Vector3.UP * 1.0, Vector3(2.7, 0.7, 1.1), VERDE)
	cajas([Vector3(24, 0, -14), Vector3(24, 1.2, -14), Vector3(22.6, 0, -14), Vector3(-24, 0, 4), Vector3(17.5, 4.5, 6), Vector3(-7, 9, -7), Vector3(16, 9, -8)])
	barriles([Vector3(-23, 0, -17), Vector3(16, 0, 18), Vector3(18.6, 9, 4.5), Vector3(-18, 9, -9)])
	baldes([Vector3(-7.5, 0, 0), Vector3(7, 4.5, 1), Vector3(-17, 4.5, 10)])
	fuegos([Vector3(26, 0, 18)])
	apariciones = [Vector3(-25, 0.2, -18), Vector3(25, 0.2, -18), Vector3(-25, 0.2, 18), Vector3(25, 0.2, 18), Vector3(8, 0.2, 5.5), Vector3(-18, 4.7, 8), Vector3(10, 4.7, 2), Vector3(17, 4.7, -11), Vector3(-18, 9.2, 0), Vector3(12, 9.2, -10)]
	objetos = [[Armas.BAZOOCA, Vector3(5, 12.3, -11)], [Armas.RIFLE, Vector3(-17, 9, 11.5)], [Armas.SUBFUSIL, Vector3(-14, 0, -4)], [Armas.ESCOPETA, Vector3(17, 0, -11)], [Armas.HACHA, Vector3(-24, 0, 0)], [Armas.BATE, Vector3(24, 0, 0)], [Armas.ESPADA, Vector3(9, 4.5, -11)], [Armas.RIFLE, Vector3(-6, 4.5, 6.5)], [Armas.BATE, Vector3(5, 0, 17)], [Armas.LANZAGRANADAS, Vector3(8, 9, 0)], [Armas.HACHA, Vector3(2, 0, -17)],
		[Objetos.BOTIQUIN, Vector3(0, 0, -9)], [Objetos.BOTIQUIN, Vector3(18, 4.5, 11)], [Objetos.BOTIQUIN, Vector3(-8, 9, 0)], [Objetos.MUNICION, Vector3(12, 0, 3)], [Objetos.MUNICION, Vector3(-18, 4.5, 0)], [Objetos.MUNICION, Vector3(18, 9, -11)], [Objetos.CHALECO, Vector3(0, 4.5, -10)]]
