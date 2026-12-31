extends Mapa
# "Puente ácido": un puente largo y angosto sobre un lago de ácido, con cargas colgadas que se cortan a tiros.
# En una punta, un edificio abierto abajo y vidriado arriba, con elevador; en la otra, una terraza con tanques.
# Por el costado de los vidrios hay un camino alto de tarimas, para cruzarse con los del puente.
const HORMIGON := Color(0.44, 0.45, 0.47)
const OXIDO := Color(0.58, 0.32, 0.2)
const ACERO := Color(0.46, 0.52, 0.56)
const AMARILLO := Color(0.9, 0.72, 0.16)
const NOCHE := Color(0.17, 0.2, 0.25)
const V := T.VIDRIO

func armar() -> void:
	con_auto = false
	zona = Rect2(-42, -15, 84, 30)
	vista = Vector3(30, 13, 2)
	cielo = Color(0.11, 0.13, 0.2)
	ambiente = Color(0.66, 0.76, 0.74)
	fuerza_ambiente = 0.75
	sol_color = Color(0.85, 1.0, 0.85)
	sol_fuerza = 0.6
	sol_giro = Vector3(-55, 25, 0)
	piso(-42, -15, 42, 15, -8, NOCHE, [], 0.6)
	acido(-42, -15, 42, 15, -3.6, -9)
	for s in [-1.0, 1.0]:
		bloque(Vector3(0, -8, 15.4 * s), Vector3(86, 26, 0.8), NOCHE)
		bloque(Vector3(42.4 * s, -8, 0), Vector3(0.8, 26, 31), NOCHE)
		for k in 11: # ventanas y caños del fondo
			adorno(Vector3(-37.5 + 7.5 * k, 11.5, 14.95 * s), Vector3(4.2, 2.2, 0.1), Color(0.7, 0.95, 0.55) if k % 3 else Color(0.22, 0.3, 0.3), true)
			adorno(Vector3(-41 + 8.2 * k, 3.0, 14.8 * s), Vector3(0.6, 14, 0.5), OXIDO if k % 2 else ACERO.darkened(0.3))
		adorno(Vector3(0, 8.6, 14.7 * s), Vector3(83, 0.7, 0.7), ACERO.darkened(0.2))
	_edificio()
	_puente()
	_terraza()
	_alto()
	_cosas()

func _edificio() -> void: # x -40..-23, z -9..9
	piso(-41, -9, -23, 9, 0, HORMIGON, [], 1.0)
	for x in [-39.5, -31.5, -23.7]: # abajo no hay paredes, solo columnas
		for z in [-8.2, 6.0]:
			bloque(Vector3(x, 0, z), Vector3(0.8, 4.6, 0.8), OXIDO)
			adorno(Vector3(x, -4.5, z), Vector3(1.4, 7, 1.4), HORMIGON.darkened(0.25))
	piso(-41, -9, -23, 6.6, 5.0, HORMIGON.lightened(0.08), [Rect2(-40.2, -1.6, 3.2, 3.2)], 0.4)
	var c := Color(0.3, 0.4, 0.46)
	muro(Vector2(-23.2, -9), Vector2(-23.2, 6.6), 5, 4.2, c, [[1.0, 4.4, 0.7, 3.4, V], [6.4, 2.6, 0, 3.0, -1], [10.4, 3.6, 0, 3.0, -1]])
	muro(Vector2(-41, -8.8), Vector2(-23, -8.8), 5, 4.2, c, [[2, 6, 0.7, 3.4, V], [10, 6, 0.7, 3.4, V]])
	muro(Vector2(-41, 6.4), Vector2(-23, 6.4), 5, 4.2, c, [[2, 5, 0.7, 3.4, V], [9, 2.4, 0, 3.0, -1], [12.6, 4, 0.7, 3.4, V]])
	muro(Vector2(-40.8, -9), Vector2(-40.8, 6.6), 5, 4.2, c)
	muro(Vector2(-33, -9), Vector2(-33, -3), 5, 4.2, c.lightened(0.1), [[2, 2.4, 0, 3.0, T.TABIQUE]], 0.3)
	piso(-41.4, -9.4, -22.8, 7.0, 9.6, OXIDO.darkened(0.2), [], 0.4)
	escalera(Vector3(-30.8, 0, 7.25), 5.0, Vector3.FORWARD) # la otra subida, por afuera
	adorno(Vector3(-38.6, 5.02, -1.75), Vector3(3.3, 0.05, 0.25), AMARILLO)
	adorno(Vector3(-38.6, 5.02, 1.75), Vector3(3.3, 0.05, 0.25), AMARILLO)
	for z in [-1.68, 1.68]: # guías del elevador
		adorno(Vector3(-40.3, 4.4, z), Vector3(0.2, 9, 0.12), AMARILLO.darkened(0.2))
	bloque(Vector3(-28, 0, -5.5), Vector3(3, 1.2, 1.4), ACERO)
	bloque(Vector3(-27, 5, 4.8), Vector3(3.2, 1.1, 1.2), ACERO)
	lampara(Vector3(-31, 3.8, 0), Color(1.0, 0.7, 0.4), 13, 2.4)
	lampara(Vector3(-29, 8.4, -2), Color(0.6, 0.9, 1.0), 14, 2.4)
	cartel("NO CORTAR LOS CABLES", Vector3(-22.9, 8.6, -1.2), PI * 0.5, AMARILLO, 110)

func _puente() -> void:
	piso(-23, -1.6, 21, 1.6, 0, ACERO, [], 0.3)
	for k in 11:
		var x := -21.0 + 4.0 * k
		for s in [-1.0, 1.0]:
			adorno(Vector3(x, 0.02, 1.42 * s), Vector3(2.0, 0.03, 0.3), AMARILLO)
		adorno(Vector3(x, -0.4, 0), Vector3(0.3, 0.3, 3.2), OXIDO)
	for x in [-12.0, 0.0, 12.0]:
		for s in [-1.0, 1.0]:
			bloque(Vector3(x, -8, 1.2 * s), Vector3(0.6, 7.7, 0.6), OXIDO.darkened(0.2))
	for x in [-16.0, -7.5, 1.0, 9.5, 17.0]: # vigas y cargas
		bloque(Vector3(x, 13, 0), Vector3(0.7, 0.7, 30), AMARILLO.darkened(0.25))
		colgado(Vector3(x, 6.6, 0), Vector3(2.2, 1.7, 2.2), 13)
	for x in [-10, 10]:
		lampara(Vector3(x, 3.4, -3), Color(0.55, 1.0, 0.35), 15, 2.4)

func _terraza() -> void: # x 21..41, z -9..9
	piso(21, -9, 41, 9, 0, HORMIGON, [], 1.0)
	piso(21, -9, 41, 9, 4.0, HORMIGON.lightened(0.08), [Rect2(28.4, 4.6, 9.4, 3.4)], 0.4)
	rampa(Vector3(37.6, 0, 6.3), Vector3(28.4, 4.0, 6.3), 3.0, ACERO)
	for x in [21.7, 31.0, 40.2]:
		for z in [-8.2, 3.6]:
			bloque(Vector3(x, 0, z), Vector3(0.8, 3.6, 0.8), OXIDO)
			adorno(Vector3(x, -4.5, z), Vector3(1.4, 7, 1.4), HORMIGON.darkened(0.25))
	muro(Vector2(31, -9), Vector2(31, 2.6), 0, 3.6, OXIDO, [[2, 3, 0, 2.8, T.LADRILLO], [7, 3, 0, 2.8, -1]])
	piso(31, -9, 41, -1, 8.0, OXIDO.darkened(0.2), [], 0.4) # mirador
	for p in [Vector3(31.4, 4, -8.6), Vector3(40.6, 4, -8.6), Vector3(31.4, 4, -1.4), Vector3(40.6, 4, -1.4)]:
		bloque(p, Vector3(0.5, 3.6, 0.5), AMARILLO)
	escalera(Vector3(36, 4, -0.35), 4.0, Vector3.FORWARD)
	bloque(Vector3(26, 0, -6), Vector3(1.4, 1.3, 3), ACERO)
	bloque(Vector3(24.5, 4, 0.0), Vector3(1.0, 1.1, 3.4), ACERO)
	lampara(Vector3(27, 3.2, 0), Color(1.0, 0.6, 0.35), 13, 2.4)
	lampara(Vector3(33, 7.0, 0), Color(0.6, 0.9, 1.0), 14, 2.4)

# Camino alto de un lado, del edificio a la terraza; del otro, una subida desde el puente.
func _alto() -> void:
	piso(-23, 2.0, -17.4, 5.2, 5.0, ACERO, [], 0.3)
	saltos([Vector3(-18.6, 5.0, 3.8), Vector3(-13.6, 4.7, 5.0), Vector3(-8.4, 5.3, 5.0), Vector3(-3.2, 4.7, 5.0), Vector3(2.0, 5.3, 5.0), Vector3(7.2, 4.7, 5.0), Vector3(12.4, 4.4, 5.0), Vector3(17.6, 4.2, 5.0)], AMARILLO, -8.0, 2.8)
	recorridos.append([Vector3(17.6, 4.2, 5.0), Vector3(22.0, 4.0, 5.0)])
	saltos([Vector3(3.6, 0, -0.9), Vector3(3.6, 1.7, -4.4), Vector3(8.8, 3.0, -5.0), Vector3(14.0, 3.8, -5.0)], OXIDO, -8.0, 2.8)
	recorridos.append([Vector3(14.0, 3.8, -5.0), Vector3(17.6, 4.0, -5.0)])
	piso(16.4, -6.6, 21, -3.4, 4.0, ACERO, [], 0.3)
	saltos([Vector3(-5.5, 0, -0.9), Vector3(-5.5, 1.7, -4.4), Vector3(-10.6, 3.3, -5.0), Vector3(-15.8, 4.6, -5.0)], OXIDO, -8.0, 2.8)
	recorridos.append([Vector3(-15.8, 4.6, -5.0), Vector3(-19.4, 5.0, -1.2)])
	piso(-23, -2.8, -18.4, 0.2, 5.0, ACERO, [], 0.3)

func _cosas() -> void:
	vehiculos = [[Auto.Clase.ELEVADOR, Vector3(-38.6, 0.02, 0), 0.0]]
	tanques([Vector3(38.5, 8.0, -7), Vector3(24, 0, 7), Vector3(-37, 5, -7), Vector3(38, 4, 7.6)])
	barriles([Vector3(-26, 0, 4), Vector3(-34, 0, -7), Vector3(29.5, 0, -7.5), Vector3(39, 0, 0), Vector3(23, 4, -7.5), Vector3(-25, 5, -7.4), Vector3(0, 0, 1.0)])
	cajas([Vector3(-35, 0, 4), Vector3(-36.3, 0, 4), Vector3(-35.6, 1.2, 4), Vector3(34, 0, -5), Vector3(28, 4, -5), Vector3(-29, 5, -6), Vector3(35, 8, -3), Vector3(28, 0, 3)])
	baldes([Vector3(-24.6, 0, -4), Vector3(33, 4, 2), Vector3(-36, 5, 4)])
	fuegos([Vector3(40, 0, 8), Vector3(-35, 0, -4)])
	apariciones = [Vector3(-34, 0.2, 7.6), Vector3(-26, 0.2, 7.6), Vector3(-26, 0.2, -2.6), Vector3(-36, 5.2, 4.8), Vector3(-26, 5.2, -4), Vector3(24, 0.2, 3), Vector3(35, 0.2, 1), Vector3(24, 4.2, 6), Vector3(38, 4.2, 2), Vector3(33, 8.2, -6)]
	objetos = [[Armas.BAZOOCA, Vector3(-1, 0, 0)], [Armas.RIFLE, Vector3(37, 8, -5)], [Armas.RIFLE, Vector3(-35, 5, -5)], [Armas.ESCOPETA, Vector3(-30, 0, 1)], [Armas.ESCOPETA, Vector3(34, 0, 3)], [Armas.SUBFUSIL, Vector3(-28, 5, 1)], [Armas.SUBFUSIL, Vector3(26, 4, -3)], [Armas.LANZAGRANADAS, Vector3(-20.6, 5, -1.2)],
		[Armas.HACHA, Vector3(-28, 0, -7.4)], [Armas.HACHA, Vector3(36, 0, -7)], [Armas.BATE, Vector3(-12, 0, 0)], [Armas.BATE, Vector3(12, 0, 0)], [Armas.ESPADA, Vector3(30, 4, 1)], [Armas.PISTOLA, Vector3(-37, 0, -4)],
		[Objetos.BOTIQUIN, Vector3(-31.5, 5, -7)], [Objetos.BOTIQUIN, Vector3(39, 0, -4)], [Objetos.BOTIQUIN, Vector3(19, 4, -5)], [Objetos.MUNICION, Vector3(-39, 0, 5)], [Objetos.MUNICION, Vector3(27, 0, -1)], [Objetos.MUNICION, Vector3(-20, 5, 3.6)], [Objetos.CHALECO, Vector3(38, 4, -4)]]
