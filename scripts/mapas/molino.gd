extends Mapa
# "Molino": un molino de piedra de tres pisos y la harinera, cada uno en su peñón, con un barranco mortal en el medio.
# Se cruza por el puente, por la carga de la grúa, o por la cinta que baja del techo del molino.
const PIEDRA := Color(0.76, 0.72, 0.64)
const TIERRA := Color(0.6, 0.45, 0.32)
const PASTO := Color(0.46, 0.6, 0.28)
const TEJA := Color(0.72, 0.33, 0.2)
const MADERA := Color(0.52, 0.36, 0.21)
const BLANCO := Color(0.94, 0.92, 0.86)
const METAL := Color(0.5, 0.55, 0.58)
const AMARILLO := Color(0.92, 0.68, 0.15)
const V := T.VIDRIO
var _aspas: Node3D

func armar() -> void:
	con_auto = false
	zona = Rect2(-28, -10, 53, 20)
	centro = Vector3(-2, 3, 0)
	vista = Vector3(25, 15, 5)
	lado_zona = 80.0
	cielo = Color(0.98, 0.8, 0.58)
	ambiente = Color(0.82, 0.8, 0.84)
	fuerza_ambiente = 0.78
	sol_color = Color(1.0, 0.86, 0.66)
	sol_giro = Vector3(-42, 50, 0)
	adorno(Vector3(0, -18.2, 0), Vector3(150, 0.2, 130), PASTO.darkened(0.25))
	adorno(Vector3(-3, -18.05, 0), Vector3(6, 0.1, 130), Color(0.32, 0.62, 0.78)) # el arroyo, allá abajo
	for k in 10:
		var g := TAU * k / 10.0
		adorno(Vector3(cos(g) * 64, -13, sin(g) * 58), Vector3(40, 12 + 5 * (k % 3), 14), PASTO.darkened(0.18), false, Vector3(0, 90.0 - rad_to_deg(g), 0))
	_penon(-27, -7)
	_penon(1, 24)
	_molino()
	_harinera()
	_cruces()
	_cosas()

func _penon(x0: float, x1: float) -> void:
	piso(x0, -9, x1, 9, 0, PASTO, [], 0.6)
	var c := (x0 + x1) * 0.5
	bloque(Vector3(c, -6, 0), Vector3(x1 - x0 - 0.8, 5.4, 17.2), TIERRA)
	bloque(Vector3(c, -12, 0), Vector3(x1 - x0 - 2.4, 6, 15.6), TIERRA.darkened(0.12))
	bloque(Vector3(c, -18.2, 0), Vector3(x1 - x0 - 0.4, 6.2, 17.6), TIERRA.darkened(0.22))

func _molino() -> void: # x -21..-12, z -4,5..4,5, pisos a 0, 4,5 y 9
	adorno(Vector3(-16.5, 0.02, 0), Vector3(8.6, 0.03, 8.4), PIEDRA.darkened(0.25))
	var hueco := Rect2(-20.6, -4.1, 2.4, 2.2)
	for y in [0.0, 4.5]:
		for s in [-1.0, 1.0]:
			muro(Vector2(-21, 4.3 * s), Vector2(-12, 4.3 * s), y, 4.15, PIEDRA, [[3.4, 2.6, 0, 3.0, -1]], 0.4)
		muro(Vector2(-12.2, -4.5), Vector2(-12.2, 4.5), y, 4.15, PIEDRA, [[3.2, 2.6, 0, 3.0, -1]], 0.4)
		muro(Vector2(-20.8, -4.5), Vector2(-20.8, 4.5), y, 4.15, PIEDRA, [[3.4, 2.2, 1.0, 2.8, V]], 0.4)
		escalera(Vector3(-19.4, y, -1.4), 4.5, Vector3.FORWARD)
	piso(-24, -6.4, -10.8, 6.4, 4.5, MADERA, [hueco], 0.3) # el balcón da toda la vuelta
	piso(-17, 6.4, -6.4, 8.6, 4.5, MADERA, [], 0.3) # y sigue en el muelle de la carga
	rampa(Vector3(-26.6, 0, 7.5), Vector3(-17, 4.5, 7.5), 2.0, MADERA)
	for x in [-23.7, -11.1]:
		for z in [-6.1, 6.1]:
			bloque(Vector3(x, 0, z), Vector3(0.4, 4.2, 0.4), MADERA.darkened(0.2))
	bloque(Vector3(-7.4, 0, 8.3), Vector3(0.4, 4.2, 0.4), MADERA.darkened(0.2))
	piso(-21.3, -4.8, -11.7, 4.8, 9.0, PIEDRA.lightened(0.1), [hueco], 0.35)
	piso(-15.4, -8.2, -11.7, -4.8, 9.0, MADERA, [], 0.3) # de acá sale la cinta
	bloque(Vector3(-15.0, 4.5, -6.1), Vector3(0.4, 4.2, 0.4), MADERA.darkened(0.2))
	tronco(Vector3(-15.4, 9, 1.4), 2.2, 2.2, 1.6, PIEDRA, PIEDRA, 12)
	tronco(Vector3(-15.4, 10.6, 1.4), 2.8, 0.3, 3.2, TEJA, TEJA, 12)
	bloque(Vector3(-15.6, 0, 1.6), Vector3(2.0, 0.9, 2.0), PIEDRA.darkened(0.2)) # la muela
	bloque(Vector3(-14.4, 4.5, -2.6), Vector3(2.0, 1.1, 1.4), BLANCO)
	lampara(Vector3(-15, 3.6, 0), Color(1.0, 0.82, 0.5), 11, 2.2)
	lampara(Vector3(-15, 8.0, 0), Color(1.0, 0.82, 0.5), 11, 2.0)
	_aspas = Node3D.new()
	_aspas.position = Vector3(-9.6, 8.2, 0)
	_aspas.rotation.y = PI * 0.5
	var n := Node3D.new()
	Modelo.caja(n, Vector3(0.7, 0.7, 2.6), Vector3(0, 0, -1.2), MADERA.darkened(0.3))
	for k in 4:
		var b := Vector3(0, 0, 90.0 * k)
		var d := Vector3.UP.rotated(Vector3.BACK, PI * 0.5 * k)
		var l := Vector3.RIGHT.rotated(Vector3.BACK, PI * 0.5 * k)
		Modelo.caja(n, Vector3(0.22, 5.6, 0.16), d * 2.8, MADERA, b)
		Modelo.caja(n, Vector3(1.3, 4.0, 0.06), d * 3.5 + l * 0.7, BLANCO, b)
	var m := MeshInstance3D.new()
	m.mesh = Rompibles._fundir(n)
	m.material_override = Util.material_unido()
	_aspas.add_child(m)
	add_child(_aspas)

func _process(delta: float) -> void:
	_aspas.rotation.z += delta * 0.7

func _harinera() -> void: # x 1..23: depósito a 0, terraza y oficina a 4,5, techo a 9 con los silos
	var subida := Rect2(8.4, 5.1, 9.6, 2.8)
	adorno(Vector3(12, 0.02, 0), Vector3(21.8, 0.03, 15.8), MADERA.lightened(0.25)) # piso de tablas
	piso(0.7, -8.4, 23.4, 8.4, 4.5, TEJA.lightened(0.1), [subida], 0.35)
	rampa(Vector3(18, 0, 6.5), Vector3(8.4, 4.5, 6.5), 2.6, MADERA)
	for s in [-1.0, 1.0]:
		muro(Vector2(1, 8.0 * s), Vector2(23, 8.0 * s), 0, 4.15, PIEDRA, [[2, 4, 0.9, 3.0, V], [9, 4, 0.9, 3.0, V], [16.5, 4, 0.9, 3.0, V]], 0.3)
	muro(Vector2(1.15, -8), Vector2(1.15, 8), 0, 4.15, PIEDRA, [[1.0, 4.0, 0.9, 3.0, V], [6.6, 2.8, 0, 3.1, -1], [11, 4.0, 0.9, 3.0, V]], 0.3)
	muro(Vector2(22.85, -8), Vector2(22.85, 8), 0, 4.15, PIEDRA, [[2, 3, 0.9, 3.0, V], [8.6, 2.8, 0, 3.0, -1]], 0.3)
	muro(Vector2(11, -7.8), Vector2(11, 4.8), 0, 4.15, BLANCO, [[1.4, 2.6, 0, 3.0, T.TABIQUE], [8.2, 2.6, 0, 3.0, -1]], 0.25)
	for p in [Vector3(6, 0, -4.8), Vector3(6, 0, 4.2), Vector3(17, 0, -4)]: # tolvas
		bloque(p, Vector3(2.4, 1.2, 1.6), METAL)
		tronco(p + Vector3.UP * 3.1, 0.35, 1.1, 1.0, METAL, METAL, 8)
	lampara(Vector3(6, 3.6, 0), Color(1.0, 0.85, 0.6), 12, 2.0)
	lampara(Vector3(17, 3.6, 0), Color(1.0, 0.85, 0.6), 12, 2.0)
	# Segundo cuerpo
	piso(10.7, -8.4, 23.4, 3.4, 9.0, TEJA, [], 0.35)
	muro(Vector2(11, -8.0), Vector2(23, -8.0), 4.5, 4.15, BLANCO, [[4, 4, 0.9, 3.0, V]], 0.3)
	muro(Vector2(11, 3.1), Vector2(23, 3.1), 4.5, 4.15, BLANCO, [[1.4, 2.8, 0, 3.0, -1], [6.6, 4, 0.9, 3.0, V]], 0.3)
	muro(Vector2(11.15, -8), Vector2(11.15, 3.2), 4.5, 4.15, BLANCO, [[1.2, 3, 0.9, 3.0, V], [6, 2.8, 0, 3.0, -1]], 0.3)
	muro(Vector2(22.85, -8), Vector2(22.85, 3.2), 4.5, 4.15, BLANCO, [[3.6, 4, 0.9, 3.0, V]], 0.3)
	bloque(Vector3(17, 4.5, -3), Vector3(2.8, 0.85, 1.4), MADERA)
	lampara(Vector3(17, 8.0, -2.5), Color(1.0, 0.85, 0.6), 12, 2.0)
	escalera(Vector3(10.0, 4.5, -6.6), 4.5, Vector3.RIGHT)
	cartel("HARINA LA PELUSA", Vector3(17, 7.95, 3.32), 0.0, TEJA.darkened(0.2), 90)
	for x in [15.6, 20.4]:
		tronco(Vector3(x, 9, -5.4), 1.7, 1.7, 3.2, METAL, METAL.lightened(0.15), 12)
	escalera(Vector3(22.5, 9, -5.4), 3.2, Vector3.LEFT)
	recorridos.append([Vector3(16.8, 12.2, -5.4), Vector3(19.3, 12.2, -5.4)])
	saltos([Vector3(13, 9, 0.4), Vector3(13.0, 10.6, -2.2)], MADERA, 9.0, 1.8)
	recorridos.append([Vector3(13.0, 10.6, -2.2), Vector3(15.0, 12.2, -4.8)])

func _cruces() -> void:
	piso(-7, -1.3, 1, 1.3, 0, MADERA, [], 0.3)
	baranda(Vector3(-7, 0, 1.25), Vector3(1, 0, 1.25), MADERA.darkened(0.2))
	rampa(Vector3(0.7, 4.5, -7.1), Vector3(-11.7, 9.0, -7.1), 2.0, METAL) # la cinta de las bolsas
	for x in [-8.4, -5.4, -2.2]:
		bloque_t(Vector3(1.1, 0.4, 0.8), Transform3D(Basis(Vector3.BACK, -atan2(4.5, 12.4)), Vector3(x, 4.5 + (0.7 - x) * 4.5 / 12.4 + 0.2, -7.6)), BLANCO)
	bloque(Vector3(4.4, 4.5, 7.4), Vector3(0.9, 10.0, 0.9), AMARILLO) # la grúa
	bloque(Vector3(1.4, 14.5, 7.4), Vector3(11, 0.7, 0.9), AMARILLO)
	bloque(Vector3(6.2, 13.4, 7.4), Vector3(1.6, 1.1, 1.4), METAL.darkened(0.3))
	colgado(Vector3(-2.8, 2.9, 7.4), Vector3(2.4, 1.6, 2.4), 14.5)

func _cosas() -> void:
	cajas([Vector3(-25.6, 0, -7.6), Vector3(-24.3, 0, -7.6), Vector3(-25, 1.2, -7.6), Vector3(-13.6, 0, 3.2), Vector3(9.6, 0, -7), Vector3(21.6, 0, -7), Vector3(2, 4.5, 2), Vector3(21.8, 9, 2)])
	barriles([Vector3(-22.6, 0, 3), Vector3(-8, 0, -7.8), Vector3(3, 0, 7), Vector3(21.6, 0, 3.4), Vector3(-23, 4.5, -5.4), Vector3(8, 4.5, -7), Vector3(-12.6, 9, -4)])
	baldes([Vector3(-9, 0, 4), Vector3(9.4, 0, 2), Vector3(12.6, 4.5, -6.6), Vector3(-13.4, 4.5, 2.8)])
	fuegos([Vector3(-26, 0, -4)])
	pesadas([Vector3(-24, 0, 0.6)])
	for p in [Vector3(-9.4, 0, 6.6), Vector3(20, 0, 0.6), Vector3(5, 4.5, -2.4)]: # bolsas de harina
		bloque(p, Vector3(2.6, 0.7, 1.5), BLANCO.darkened(0.08))
		bloque(p + Vector3.UP * 0.7, Vector3(1.9, 0.6, 1.4), BLANCO)
	apariciones = [Vector3(-25, 0.2, 4), Vector3(-16, 0.2, -7), Vector3(-9, 0.2, -3), Vector3(-18, 0.2, 2.4), Vector3(-22.6, 4.7, 0), Vector3(-12, 4.7, 5.4), Vector3(-19.6, 9.2, 3), Vector3(3.4, 0.2, -3), Vector3(4, 0.2, 2), Vector3(13, 0.2, -1), Vector3(20, 0.2, -4), Vector3(3, 4.7, -5), Vector3(20, 4.7, 5.8), Vector3(14, 4.7, -1), Vector3(18.4, 9.2, 0)]
	objetos = [[Armas.BAZOOCA, Vector3(20.4, 12.2, -5.4)], [Armas.RIFLE, Vector3(-19.8, 9, 0.6)], [Armas.LANZAGRANADAS, Vector3(13, 9, 2.4)], [Armas.ESCOPETA, Vector3(-17.4, 0, 0)], [Armas.SUBFUSIL, Vector3(14, 0, 3)], [Armas.SUBFUSIL, Vector3(-8, 4.5, 7.4)],
		[Objetos.BOTIQUIN, Vector3(-22.8, 0, -3)], [Objetos.BOTIQUIN, Vector3(4, 0, -7)], [Objetos.BOTIQUIN, Vector3(20.6, 4.5, -6)], [Objetos.MUNICION, Vector3(-17, 4.5, 2)], [Objetos.MUNICION, Vector3(14, 0, -6.6)], [Objetos.CHALECO, Vector3(-14, 9, -6.4)]]
