extends Mapa
# "Molino": un molino de piedra con aspas que giran en medio del patio, y la harinera en escalones que lo abraza
# por dos lados. Una grúa sostiene una carga sobre el camino.
const PIEDRA := Color(0.76, 0.72, 0.64)
const TIERRA := Color(0.66, 0.52, 0.34)
const PASTO := Color(0.46, 0.6, 0.28)
const TEJA := Color(0.72, 0.33, 0.2)
const MADERA := Color(0.5, 0.35, 0.2)
const BLANCO := Color(0.94, 0.92, 0.86)
const METAL := Color(0.5, 0.55, 0.58)
const AMARILLO := Color(0.92, 0.68, 0.15)
var _aspas: Node3D

func armar() -> void:
	con_auto = false
	zona = Rect2(-28, -24, 56, 48)
	vista = Vector3(30, 17, 3)
	lado_zona = 80.0
	cielo = Color(0.98, 0.8, 0.58)
	ambiente = Color(0.82, 0.8, 0.84)
	fuerza_ambiente = 0.75
	sol_color = Color(1.0, 0.86, 0.66)
	sol_giro = Vector3(-38, 50, 0)
	piso(-28, -24, 28, 24, 0, PASTO, [], 1.0)
	adorno(Vector3(-6, 0.02, 7), Vector3(42, 0.03, 5), TIERRA)
	adorno(Vector3(-9, 0.03, 0), Vector3(5, 0.03, 46), TIERRA)
	for s in [-1.0, 1.0]:
		bloque(Vector3(0, 0, 24.4 * s), Vector3(57.6, 2.4, 0.8), PIEDRA.darkened(0.15))
		bloque(Vector3(28.4 * s, 0, 0), Vector3(0.8, 2.4, 48), PIEDRA.darkened(0.15))
		bloque_t(Vector3(57.6, 20, 0.8), Transform3D(Basis.IDENTITY, Vector3(0, 12, 24.4 * s)), PIEDRA, false)
		bloque_t(Vector3(0.8, 20, 48), Transform3D(Basis.IDENTITY, Vector3(28.4 * s, 12, 0)), PIEDRA, false)
	for k in 8:
		var g := TAU * k / 8.0
		adorno(Vector3(cos(g) * 58, 1, sin(g) * 54), Vector3(38, 8 + 3 * (k % 3), 12), PASTO.darkened(0.15), false, Vector3(0, -g + PI * 0.5, 0))
	_molino(Vector3(-9, 0, -4))
	_harinera()
	_grua()
	_cosas()

func _molino(p: Vector3) -> void:
	tronco(p, 3.8, 2.8, 10.0, PIEDRA, PIEDRA, 12)
	tronco(p + Vector3.UP * 10.0, 3.2, 0.3, 3.0, TEJA, TEJA, 12)
	# Balcón de madera todo alrededor, con escalera y tarimas para llegar
	piso(p.x - 5, p.z - 5, p.x + 5, p.z + 5, 5.0, MADERA, [Rect2(p.x - 2.7, p.z - 2.7, 5.4, 5.4)], 0.3)
	for x in [-4.7, 4.7]:
		for z in [-4.7, 4.7]:
			bloque(p + Vector3(x, 0, z), Vector3(0.4, 4.7, 0.4), MADERA.darkened(0.2))
	escalera(p + Vector3(-5.6, 0, 0), 5.0, Vector3.RIGHT)
	saltos([p + Vector3(0, 0, 11), p + Vector3(1.6, 1.7, 9.6), p + Vector3(-2.0, 3.4, 8.0)], MADERA, 0.0, 2.2)
	recorridos.append([p + Vector3(-2.0, 3.4, 8.0), p + Vector3(-1.6, 5.0, 4.4)])
	bloque(p + Vector3(0, 0, 3.8), Vector3(1.8, 2.8, 0.5), MADERA.darkened(0.3)) # puerta
	_aspas = Node3D.new()
	_aspas.position = p + Vector3(0, 9.0, 4.4)
	var n := Node3D.new()
	Modelo.caja(n, Vector3(0.7, 0.7, 1.4), Vector3(0, 0, -0.5), MADERA.darkened(0.3))
	for k in 4:
		var b := Vector3(0, 0, 90.0 * k)
		var d := Vector3.UP.rotated(Vector3.BACK, PI * 0.5 * k)
		var l := Vector3.RIGHT.rotated(Vector3.BACK, PI * 0.5 * k)
		Modelo.caja(n, Vector3(0.22, 6.0, 0.16), d * 3.0, MADERA, b)
		Modelo.caja(n, Vector3(1.3, 4.4, 0.06), d * 3.7 + l * 0.7, BLANCO, b)
	var m := MeshInstance3D.new()
	m.mesh = Rompibles._fundir(n)
	m.material_override = Util.material_unido()
	_aspas.add_child(m)
	add_child(_aspas)

func _process(delta: float) -> void:
	_aspas.rotation.z += delta * 0.7

func _harinera() -> void:
	# Ala norte: x 2..27, z -23..-13, techo a 4; encima, un segundo cuerpo a 8
	muro(Vector2(2, -13), Vector2(27, -13), 0, 3.7, PIEDRA, [[2, 3.4, 0, 3.0, -1], [8, 3.4, 1.0, 2.8, T.VIDRIO], [14, 3.4, 0, 3.0, T.TABIQUE]])
	muro(Vector2(2, -23), Vector2(2, -13), 0, 3.7, PIEDRA, [[3, 3.4, 0, 3.0, -1]])
	muro(Vector2(2, -23), Vector2(27, -23), 0, 3.7, PIEDRA, [[5, 3, 1.0, 2.8, T.VIDRIO], [13, 3, 1.0, 2.8, T.VIDRIO]])
	piso(1.6, -23.4, 27.4, -12.6, 4.0, TEJA.lightened(0.1), [], 0.3)
	# Ala este: x 17..27, z -13..13
	muro(Vector2(17, -13), Vector2(17, 13), 0, 3.7, BLANCO, [[2.6, 3.4, 0, 3.0, -1], [9, 3, 1.0, 2.8, T.VIDRIO], [15.5, 3, 1.0, 2.8, T.VIDRIO], [21, 3.4, 0, 3.0, -1]])
	muro(Vector2(17, 13), Vector2(27, 13), 0, 3.7, BLANCO, [[3.4, 3.2, 0, 3.0, -1]])
	muro(Vector2(27, -23), Vector2(27, 13), 0, 3.7, BLANCO, [[8, 3, 1.0, 2.8, T.VIDRIO], [26, 3, 1.0, 2.8, T.VIDRIO]])
	piso(16.6, -12.6, 27.4, 13.4, 4.0, TEJA.lightened(0.1), [Rect2(22.6, -2, 3.4, 9.6)], 0.3)
	rampa(Vector3(24.3, 0, 7.6), Vector3(24.3, 4.0, -2.0), 3.0, MADERA)
	# Segundo cuerpo, en la esquina
	muro(Vector2(13, -13.2), Vector2(27, -13.2), 4, 3.7, PIEDRA, [[2, 3.4, 0, 3.0, -1], [8.6, 3.4, 1.0, 2.8, T.VIDRIO]])
	muro(Vector2(13, -23), Vector2(13, -13.2), 4, 3.7, PIEDRA, [[3.4, 3.2, 0, 3.0, -1]])
	muro(Vector2(13, -23), Vector2(27, -23), 4, 3.7, PIEDRA, [[5, 3.4, 1.0, 2.8, T.VIDRIO]])
	muro(Vector2(27, -23), Vector2(27, -13.2), 4, 3.7, PIEDRA)
	piso(12.6, -23.4, 27.4, -12.8, 8.0, TEJA, [], 0.3)
	escalera(Vector3(12.0, 4, -21.4), 4.0, Vector3.RIGHT)
	for x in [18.0, 23.0]: # silos sobre el techo de arriba
		tronco(Vector3(x, 8, -20), 1.7, 1.7, 3.2, METAL, METAL.lightened(0.15), 12)
	recorridos.append([Vector3(19.2, 11.2, -20), Vector3(21.8, 11.2, -20)])
	saltos([Vector3(14.6, 8, -17), Vector3(15.0, 9.6, -20.6)], MADERA, 8.0, 1.8)
	recorridos.append([Vector3(15.0, 9.6, -20.6), Vector3(17.4, 11.2, -20)])
	for p in [Vector3(8, 0, -18), Vector3(21, 0, 2), Vector3(18, 4, -18)]: # tolvas
		bloque(p, Vector3(2.4, 1.2, 1.6), METAL)
	lampara(Vector3(8, 3.3, -17), Color(1.0, 0.82, 0.5), 13, 2.0)
	lampara(Vector3(21, 3.3, 5), Color(1.0, 0.82, 0.5), 13, 2.0)
	lampara(Vector3(20, 7.3, -17), Color(1.0, 0.82, 0.5), 12, 2.0)

func _grua() -> void: # base en el patio; el brazo pasa sobre el camino
	bloque(Vector3(9, 0, 4.2), Vector3(2.4, 1.2, 2.4), PIEDRA)
	bloque(Vector3(9, 1.2, 4.2), Vector3(0.9, 9.8, 0.9), AMARILLO)
	bloque(Vector3(4, 11.0, 4.2), Vector3(21, 0.7, 0.9), AMARILLO)
	bloque(Vector3(6, 9.8, 4.2), Vector3(1.8, 1.2, 1.4), METAL.darkened(0.3))
	adorno(Vector3(5.5, 12.3, 4.2), Vector3(7.4, 0.12, 0.12), METAL, false, Vector3(0, 0, 0.3))
	colgado(Vector3(-5, 3.4, 4.3), Vector3(2.2, 1.6, 2.2), 11.0)
	colgado(Vector3(13.2, 2.5, 4.2), Vector3(2.2, 1.5, 2.2), 11.0)

func _cosas() -> void:
	cajas([Vector3(-22, 0, 16), Vector3(-23.3, 0, 16), Vector3(-22.6, 1.2, 16), Vector3(6, 0, -10), Vector3(25, 0, -20), Vector3(19, 0, 11), Vector3(4, 4, -21), Vector3(25, 4, 11), Vector3(-25, 0, -8)])
	barriles([Vector3(-18, 0, -18), Vector3(12, 0, 9), Vector3(4, 0, -21), Vector3(19, 4, -10), Vector3(-5, 5, -7.6), Vector3(25.6, 8, -14.4)])
	baldes([Vector3(0, 0, 3), Vector3(-15, 0, 12), Vector3(10, 4, -14), Vector3(20, 0, -10)])
	fuegos([Vector3(26, 0, 21)])
	pesadas([Vector3(-20, 0, 0)])
	for p in [Vector3(5, 0, 2), Vector3(-19, 0, 9), Vector3(-2, 0, -17), Vector3(14, 0, 20), Vector3(-20, 0, -12), Vector3(10, 0, -5)]: # bolsas de harina
		bloque(p, Vector3(2.6, 0.7, 1.5), BLANCO.darkened(0.08))
		bloque(p + Vector3.UP * 0.7, Vector3(1.9, 0.6, 1.4), BLANCO)
	vehiculos = [[Auto.Clase.BICI, Vector3(-24, 0.3, 21), 0.0], [Auto.Clase.VACA, Vector3(-22, 0.1, -20), 0.5]]
	apariciones = [Vector3(-25, 0.2, -16), Vector3(-25, 0.2, 12), Vector3(-4, 0.2, 21), Vector3(20, 0.2, 18), Vector3(6, 0.2, 7), Vector3(-6, 0.2, -20), Vector3(7, 0.2, -20.5), Vector3(20, 0.2, -4), Vector3(5, 4.2, -16), Vector3(19, 4.2, 9)]
	objetos = [[Armas.BAZOOCA, Vector3(21, 8, -15.4)], [Armas.RIFLE, Vector3(-9, 5, -8.2)], [Armas.LANZAGRANADAS, Vector3(16, 4, -20)], [Armas.ESCOPETA, Vector3(14, 0, -18)], [Armas.SUBFUSIL, Vector3(19.5, 0, 7)], [Armas.SUBFUSIL, Vector3(-16, 0, 20)], [Armas.HACHA, Vector3(-24, 0, 4)], [Armas.BATE, Vector3(1, 0, 11)], [Armas.BATE, Vector3(12, 0, -9.5)], [Armas.ESPADA, Vector3(23, 0, 18)], [Armas.HACHA, Vector3(-14, 0, -16)],
		[Objetos.BOTIQUIN, Vector3(9, 0, -15.5)], [Objetos.BOTIQUIN, Vector3(-20, 0, 21)], [Objetos.BOTIQUIN, Vector3(20, 4, 0)], [Objetos.MUNICION, Vector3(24.5, 4, -16)], [Objetos.MUNICION, Vector3(6, 0, 20)], [Objetos.MUNICION, Vector3(-17, 0, -6)], [Objetos.CHALECO, Vector3(-5.2, 5, -3)]]
