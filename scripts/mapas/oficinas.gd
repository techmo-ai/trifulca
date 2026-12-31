extends Mapa
# "Oficinas": dos torres separadas por un vacío mortal. La alta tiene un departamento con ventanal en su piso más
# bajo; la petisa, oficinas, un ascensor y claraboyas que se rompen. Se cruza por tres alturas: la pasarela, la caja
# colgada (o un salto justo) y el cartel de arriba.
const PARED := Color(0.8, 0.8, 0.8)
const AZUL := Color(0.2, 0.42, 0.6)
const ALFOMBRA := Color(0.34, 0.47, 0.5)
const PARQUET := Color(0.66, 0.47, 0.3)
const LOSA := Color(0.62, 0.63, 0.65)
const LADRILLO := Color(0.66, 0.36, 0.28)
const MADERA := Color(0.55, 0.38, 0.24)
const NARANJA := Color(0.92, 0.5, 0.18)
const VERDE := Color(0.3, 0.56, 0.3)
const V := T.VIDRIO

func armar() -> void:
	con_auto = false
	zona = Rect2(-27, -10, 49, 20)
	centro = Vector3(-3, 3, 0)
	vista = Vector3(23, 15, 5)
	lado_zona = 80.0
	cielo = Color(0.98, 0.72, 0.5)
	ambiente = Color(0.78, 0.76, 0.85)
	fuerza_ambiente = 0.78
	sol_giro = Vector3(-48, 30, 0)
	ciudad(62, -42, Color(0.42, 0.38, 0.52), Color(1.0, 0.85, 0.5))
	adorno(Vector3(0, -18.2, 0), Vector3(130, 0.2, 110), Color(0.3, 0.28, 0.34))
	for k in 14: # la calle, allá abajo
		adorno(Vector3(-9, -18.0, -45 + 7 * k), Vector3(0.4, 0.05, 3.0), Color(0.95, 0.85, 0.5))
	_fachada(-25, -12, LADRILLO)
	_fachada(-6, 20, AZUL.darkened(0.1))
	_alta()
	_petisa()
	_cartel()
	_grua()
	_cosas()

func _fachada(x0: float, x1: float, color: Color) -> void: # del piso más bajo hasta la calle
	bloque(Vector3((x0 + x1) * 0.5, -18, 0), Vector3(x1 - x0, 17.4, 16), color)
	for f in 4:
		var y := -3.6 - 3.9 * f
		for s in [-1.0, 1.0]:
			adorno(Vector3((x0 + x1) * 0.5, y, 8.03 * s), Vector3(x1 - x0 - 1.6, 1.7, 0.1), Color(1, 0.86, 0.5) if f % 2 else Color(0.35, 0.45, 0.62), true)
			adorno(Vector3(x0 - 0.03 if s < 0 else x1 + 0.03, y, 0), Vector3(0.1, 1.7, 13.4), Color(0.35, 0.45, 0.62) if f % 2 else Color(1, 0.86, 0.5), true)

func _alta() -> void: # x -25..-12, z -8..8, pisos a 0, 4,5 y 9
	piso(-25, -8, -12, 8, 0, PARQUET, [], 0.6)
	var subida := Rect2(-24.8, -3, 2.9, 9.5)
	piso(-25, -8, -12, 8, 4.5, ALFOMBRA, [subida], 0.35)
	piso(-25.3, -8.3, -11.7, 8.3, 9.0, LOSA, [subida], 0.35)
	for y in [0.0, 4.5]:
		rampa(Vector3(-23.4, y, 6.5), Vector3(-23.4, y + 4.5, -3), 2.7, LOSA.darkened(0.1))
		for s in [-1.0, 1.0]:
			muro(Vector2(-25, 7.85 * s), Vector2(-12, 7.85 * s), y, 4.15, LADRILLO, [[5.2, 5.6, 0.9, 3.1, V]], 0.3)
		muro(Vector2(-24.85, -8), Vector2(-24.85, 8), y, 4.15, LADRILLO, [[0.8, 3, 1.0, 3.0, V]], 0.3)
	# Escalera y departamento, separados por una pared con dos puertas
	muro(Vector2(-21.7, -8), Vector2(-21.7, 8), 0, 4.15, PARED, [[1.6, 2.4, 0, 3.0, T.TABIQUE], [12.6, 2.4, 0, 3.0, -1]], 0.25)
	baranda(Vector3(-21.7, 4.5, -2.6), Vector3(-21.7, 4.5, 6.0), NARANJA)
	baranda(Vector3(-21.7, 9, -2.6), Vector3(-21.7, 9, 6.4), NARANJA)
	# El ventanal: de piso a techo contra el vacío. En el medio, la salida a la pasarela
	muro(Vector2(-12.15, -8), Vector2(-12.15, 8), 0, 4.15, LADRILLO, [[0.6, 2.6, 0.0, 3.2, V], [3.6, 2.6, 0, 3.1, -1], [6.8, 4.0, 0.0, 3.2, V], [11.2, 4.0, 0.0, 3.2, V]], 0.3)
	muro(Vector2(-12.15, -8), Vector2(-12.15, 8), 4.5, 4.15, LADRILLO, [[0.6, 2.4, 0.8, 3.0, V], [3.4, 3.2, 0, 3.1, -1], [7.6, 3.4, 0.8, 3.0, V], [12, 2.8, 0, 3.1, -1]], 0.3)
	piso(-12, -6.4, -10.6, -0.4, 4.5, LOSA, [], 0.3) # balcones
	piso(-12, 3.6, -10.8, 7.4, 4.5, LOSA, [], 0.3)
	# Muebles
	bloque(Vector3(-16.4, 0, 5.8), Vector3(3.4, 0.55, 1.3), VERDE) # sillón
	bloque(Vector3(-16.4, 0.55, 6.3), Vector3(3.4, 0.6, 0.4), VERDE.darkened(0.12))
	bloque(Vector3(-16.4, 0, 1.6), Vector3(2.0, 0.7, 0.6), MADERA)
	adorno(Vector3(-16.4, 1.35, 1.6), Vector3(1.9, 1.1, 0.1), Color(0.12, 0.14, 0.18))
	bloque(Vector3(-19.6, 0, -6.6), Vector3(3.6, 1.0, 1.0), PARED.darkened(0.12)) # cocina
	bloque(Vector3(-15.4, 0, -5.8), Vector3(1.8, 0.85, 1.4), MADERA) # mesa
	adorno(Vector3(-17, 0.02, 3.8), Vector3(4.4, 0.03, 2.8), NARANJA.lightened(0.1))
	bloque(Vector3(-16.4, 4.5, 5.6), Vector3(2.4, 0.6, 3.0), PARED.lightened(0.1)) # cama
	bloque(Vector3(-16.4, 4.5, 7.2), Vector3(2.4, 1.2, 0.3), MADERA)
	bloque(Vector3(-19.4, 4.5, 0.6), Vector3(0.7, 2.4, 2.6), MADERA)
	bloque(Vector3(-15.6, 4.5, -5.9), Vector3(2.2, 0.8, 1.0), MADERA)
	lampara(Vector3(-16.8, 3.6, 1.5), Color(1.0, 0.86, 0.66), 12, 2.2)
	lampara(Vector3(-17, 8.1, 0), Color(1.0, 0.86, 0.66), 12, 2.0)
	# Terraza alta: casilla y tanque, con las tarimas para trepar
	bloque(Vector3(-14.4, 9, 5.6), Vector3(3.6, 2.8, 3.6), LADRILLO)
	tronco(Vector3(-13.6, 11.8, 6.4), 0.8, 0.8, 1.6, LOSA, LOSA.lightened(0.15), 10)
	saltos([Vector3(-18.6, 9, 4.0), Vector3(-17.9, 10.4, 5.6)], MADERA, 9.0, 1.7)
	recorridos.append([Vector3(-17.9, 10.4, 5.6), Vector3(-16.0, 11.8, 4.2)])
	escalera(Vector3(-13.4, 9, 3.2), 2.8, Vector3.BACK)
	bloque(Vector3(-19.2, 9, -5.6), Vector3(2.4, 1.3, 1.6), LOSA.lightened(0.2))
	muro(Vector2(-25.1, -8.1), Vector2(-11.9, -8.1), 9, 0.7, LADRILLO, [], 0.3)
	muro(Vector2(-25.1, 8.1), Vector2(-11.9, 8.1), 9, 0.7, LADRILLO, [], 0.3)
	muro(Vector2(-25.1, -8.1), Vector2(-25.1, 8.1), 9, 0.7, LADRILLO, [], 0.3)

func _petisa() -> void: # x -6..20, z -8..8, oficinas a 0 y techo a 4,5
	piso(-6, -8, 20, 8, 0, ALFOMBRA, [], 0.6)
	var luces := [Rect2(-0.6, -4.6, 6.2, 3.2), Rect2(-0.6, 2.4, 6.2, 3.2), Rect2(8.4, 2.4, 5.0, 3.2)]
	var huecos: Array = luces + [Rect2(16.3, -1.7, 3.4, 3.4), Rect2(4.4, -7.7, 9.6, 2.7)]
	piso(-6.3, -8.3, 20.3, 8.3, 4.5, LOSA, huecos, 0.35)
	for r: Rect2 in luces: # claraboyas: se camina encima, y se rompen
		var n := 2
		for k in n:
			pieza(V, Vector3(r.position.x + r.size.x * (k + 0.5) / n, 4.36, r.get_center().y), Vector3(r.size.x / n - 0.06, 0.12, r.size.y - 0.04))
	rampa(Vector3(4.5, 0, -6.35), Vector3(14, 4.5, -6.35), 2.5, LOSA.darkened(0.1))
	for s in [-1.0, 1.0]:
		muro(Vector2(-6, 7.85 * s), Vector2(20, 7.85 * s), 0, 4.15, PARED, [[1.5, 5.4, 0.9, 3.1, V], [10, 5.4, 0.9, 3.1, V], [18.5, 5.4, 0.9, 3.1, V]], 0.3)
		adorno(Vector3(7, 4.3, 8.36 * s), Vector3(26.6, 0.5, 0.1), NARANJA)
	muro(Vector2(-5.85, -8), Vector2(-5.85, 8), 0, 4.15, PARED, [[0.8, 2.4, 0.9, 3.1, V], [3.6, 2.6, 0, 3.1, -1], [7.4, 6.6, 0.9, 3.1, V]], 0.3)
	muro(Vector2(19.85, -8), Vector2(19.85, 8), 0, 4.15, PARED, [[2, 3.6, 0.9, 3.1, V], [10.4, 4, 0.9, 3.1, V]], 0.3)
	# Sala de reuniones vidriada y puestos con mamparas
	muro(Vector2(9.5, 1.4), Vector2(9.5, 7.8), 0, 3.0, AZUL, [[0.6, 2.2, 0, 2.8, -1], [3.2, 2.6, 0.4, 2.8, V]], 0.2)
	bloque(Vector3(12.4, 0, 5.4), Vector3(3.4, 0.8, 1.4), MADERA)
	for z in [-3.4, 3.4]:
		for x in [-2.2, 2.6]:
			_escritorio(Vector3(x, 0, z))
		pieza(T.TABIQUE, Vector3(0.2, 0, z), Vector3(0.2, 1.5, 2.6))
	bloque(Vector3(15.0, 0, 5.8), Vector3(0.9, 1.9, 0.9), NARANJA) # máquina de café
	bloque(Vector3(9.8, 0, -2.4), Vector3(2.6, 1.1, 0.9), NARANJA)
	for x in [16.2, 19.8]: # guías del ascensor
		adorno(Vector3(x, 2.3, -1.9), Vector3(0.2, 4.6, 0.2), NARANJA)
	lampara(Vector3(1, 3.6, 0), Color(1.0, 0.95, 0.85), 13, 2.0)
	lampara(Vector3(12, 3.6, 0), Color(1.0, 0.95, 0.85), 13, 2.0)
	# Techo: aires y borde bajo; del lado del vacío no hay nada
	bloque(Vector3(-3.6, 4.5, 5.6), Vector3(2.4, 1.3, 1.6), LOSA.lightened(0.2))
	bloque(Vector3(7.0, 4.5, 0.2), Vector3(1.6, 1.3, 2.4), LOSA.lightened(0.2))
	bloque(Vector3(17.6, 4.5, 5.8), Vector3(2.6, 1.4, 2.0), PARED)
	muro(Vector2(-6, 8.1), Vector2(20.2, 8.1), 4.5, 0.7, AZUL, [], 0.3)
	muro(Vector2(20.1, -8.1), Vector2(20.1, 8.1), 4.5, 0.7, AZUL, [], 0.3)

func _escritorio(p: Vector3) -> void:
	bloque(p, Vector3(1.8, 0.85, 0.9), MADERA)
	adorno(p + Vector3.UP * 1.12, Vector3(0.7, 0.5, 0.08), Color(0.15, 0.17, 0.2))

# El cartel: se sube por la escalera del fondo, se corre por arriba y por el tablón se llega a la terraza alta.
func _cartel() -> void:
	for x in [-4.6, 1.6, 13.4]:
		bloque(Vector3(x, 4.5, -8.0), Vector3(0.4, 4.2, 0.4), AZUL.darkened(0.35))
	bloque(Vector3(4.6, 5.5, -8.0), Vector3(19.4, 3.2, 0.25), Color(0.98, 0.95, 0.86))
	piso(-5.4, -8.7, 15.4, -7.0, 9.0, NARANJA, [], 0.3)
	cartel("MATES DON PEPE", Vector3(4.6, 7.5, -7.84), 0.0, Color(0.85, 0.25, 0.15), 170)
	cartel("EL QUE CEBA GANA", Vector3(4.6, 6.1, -7.84), 0.0, AZUL, 90)
	escalera(Vector3(16.0, 4.5, -7.85), 4.5, Vector3.LEFT)
	piso(-11.8, -8.3, -5.4, -7.2, 9.0, MADERA, [], 0.2)

func _grua() -> void:
	bloque(Vector3(-13.4, 9, -3), Vector3(0.7, 6.4, 0.7), NARANJA)
	bloque(Vector3(-4.4, 15.4, -3), Vector3(20, 0.6, 0.6), NARANJA)
	bloque(Vector3(-14.4, 14.4, -3), Vector3(1.4, 1.0, 1.4), LOSA.darkened(0.4))
	colgado(Vector3(-8.2, 2.9, -3), Vector3(2.0, 1.6, 2.4), 15.4) # sobre la pasarela: también sirve para cruzar
	colgado(Vector3(2.5, 7.4, -3), Vector3(2.2, 1.6, 2.2), 15.4) # sobre la claraboya, a un salto del cartel

func _cosas() -> void:
	piso(-12, -3.9, -6, -2.3, 0, LOSA, [], 0.25) # la pasarela
	vehiculos = [[Auto.Clase.ELEVADOR, Vector3(18, 0.04, 0), 0.0, Vector3.UP * 4.5]]
	cajas([Vector3(-13.4, 0, -0.4), Vector3(-20.4, 4.5, -6.6), Vector3(-13.4, 4.5, 1.6), Vector3(-4.6, 0, 6.6), Vector3(6.4, 0, 6.6), Vector3(7.7, 0, 6.6), Vector3(18.6, 0, -6.6), Vector3(18.6, 0, 6.6), Vector3(-1.8, 4.5, 0.4), Vector3(-1.8, 5.7, 0.4), Vector3(14.6, 4.5, 6.8), Vector3(-20, 9, 1.6)])
	barriles([Vector3(-13.2, 9, 1.0), Vector3(15.2, 0, -3.4), Vector3(14.9, 4.5, 0.6), Vector3(-24, 0, -7), Vector3(-4.8, 4.5, 2.4)])
	baldes([Vector3(-18.6, 0, -1.4), Vector3(5.6, 0, 0.4), Vector3(-14, 4.5, -2)])
	apariciones = [Vector3(-13.6, 0.2, 6.6), Vector3(-19.8, 0.2, -4.6), Vector3(-14, 4.7, -7), Vector3(-19.6, 4.7, 5.6), Vector3(-23.4, 9.2, -6), Vector3(-15.6, 9.2, -6.4), Vector3(-4.2, 0.2, 0.6), Vector3(12.6, 0.2, 2.6), Vector3(15.6, 0.2, -6.6), Vector3(18.4, 4.7, -4.4), Vector3(-4.4, 4.7, -1.4)]
	objetos = [[Armas.BAZOOCA, Vector3(-15.6, 11.8, 4.4)], [Armas.RIFLE, Vector3(5, 9.0, -7.8)], [Armas.LANZAGRANADAS, Vector3(-17, 9, -2)], [Armas.ESCOPETA, Vector3(-19.8, 0, 3.6)], [Armas.SUBFUSIL, Vector3(12.4, 0, -1.0)], [Armas.HACHA, Vector3(7.4, 0, 3.0)], [Armas.BATE, Vector3(-18, 4.5, 3.4)], [Armas.ESPADA, Vector3(6.8, 4.5, 6.6)], [Armas.BATE, Vector3(-3.8, 0, -6.6)], [Armas.PISTOLA, Vector3(11, 4.5, 1.0)],
		[Objetos.BOTIQUIN, Vector3(-17.4, 0, -4.2)], [Objetos.BOTIQUIN, Vector3(17.4, 0, 3.6)], [Objetos.MUNICION, Vector3(2.4, 0, -0.4)], [Objetos.MUNICION, Vector3(-14, 4.5, -4.4)], [Objetos.CHALECO, Vector3(-3.4, 4.5, 3.6)]]
