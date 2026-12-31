extends Mapa
# "Planta química": piletas de ácido, pasarelas a 4 m y tanques que se derraman.
const HORMIGON := Color(0.4, 0.42, 0.42)
const VERDE := Color(0.16, 0.36, 0.27)
const CANO := Color(0.2, 0.52, 0.38)
const AMARILLO := Color(0.86, 0.72, 0.16)
const ROJO := Color(0.62, 0.2, 0.14)
const ACERO := Color(0.48, 0.54, 0.54)
const V := T.VIDRIO
const M := T.TABIQUE

func _cano(a: Vector3, b: Vector3, ancho := 0.7, color := CANO) -> void:
	var d := b - a
	bloque_t(d.abs() + Vector3.ONE * ancho - d.abs().sign() * ancho, Transform3D(Basis.IDENTITY, (a + b) * 0.5), color)
	for p in [a, b, (a + b) * 0.5]:
		adorno(p, Vector3.ONE * (ancho + 0.18) - d.abs().sign() * (ancho - 0.2), color.darkened(0.3))

func armar() -> void:
	vehiculos = [[Auto.Clase.BICI, Vector3(-46, 0.3, 15), 0.0], [Auto.Clase.BICI, Vector3(46, 0.3, 23), 0.0], [Auto.Clase.COHETE, Vector3(42, 0.1, 26), 0.0]]
	zona = Rect2(-50, -30, 100, 60)
	vista = Vector3(24, 14, 1)
	lugar_auto = Vector3(-41, 0.3, 22)
	cielo = Color(0.1, 0.17, 0.13)
	ambiente = Color(0.62, 0.74, 0.68)
	fuerza_ambiente = 0.72
	sol_color = Color(0.8, 1.0, 0.8)
	sol_fuerza = 0.6
	sol_giro = Vector3(-58, 25, 0)
	apariciones = [Vector3(-46, 0.2, -26), Vector3(46, 0.2, 26), Vector3(-46, 0.2, 12), Vector3(46, 0.2, -26), Vector3(4, 4.2, -27), Vector3(-10, 4.2, 24), Vector3(20, 4.2, 24), Vector3(-30, 0.2, 27), Vector3(16, 0.2, -13)]
	ciudad(90, -20, Color(0.07, 0.13, 0.1), Color(0.7, 1.0, 0.4))
	var piletas := [Rect2(-24, -8, 14, 16), Rect2(-2, -8, 13, 16), Rect2(21, -8, 14, 16)]
	piso(-50, -30, 50, 30, 0, HORMIGON, piletas, 1.0)
	for r: Rect2 in piletas:
		piso(r.position.x - 0.5, r.position.y - 0.5, r.end.x + 0.5, r.end.y + 0.5, -3, VERDE, [], 0.6)
		for l in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.position.x, r.end.y), r.end], [r.position, Vector2(r.position.x, r.end.y)], [Vector2(r.end.x, r.position.y), r.end]]:
			muro(l[0], l[1], -3, 2.2, VERDE)
		acido(r.position.x, r.position.y, r.end.x, r.end.y, -0.9, -4)
		for z in [r.position.y - 0.3, r.end.y + 0.3]: # franja de aviso
			for k in 10:
				adorno(Vector3(r.position.x + (k + 0.5) * r.size.x / 10.0, 0.01, z), Vector3(r.size.x / 22.0, 0.03, 0.35), AMARILLO)
		escalera(Vector3(r.position.x + 0.65, -3, 5), 3, Vector3.LEFT)
		escalera(Vector3(r.end.x - 0.65, -3, -5), 3, Vector3.RIGHT)
		lampara(Vector3(r.get_center().x, 1.6, r.get_center().y + 5), Color(0.5, 1.0, 0.25), 13, 2.4)
	# Paredes de afuera
	muro(Vector2(-50, -30), Vector2(50, -30), 0, 9, VERDE, [], 1)
	muro(Vector2(-50, 30), Vector2(50, 30), 0, 9, VERDE, [], 1)
	muro(Vector2(-50, -30), Vector2(-50, 30), 0, 9, VERDE, [], 1)
	muro(Vector2(50, -30), Vector2(50, 30), 0, 9, VERDE, [], 1)
	for k in 9:
		for s in [-1, 1]:
			adorno(Vector3(-44 + k * 11, 6.6, 29.45 * s), Vector3(3.4, 1.6, 0.1), Color(0.65, 0.95, 0.5) if k % 3 else Color(0.2, 0.35, 0.25), true)
	# Pasarela central y dos que la cruzan
	piso(-38, -1.5, 40, 1.5, 4, ACERO, [], 0.25)
	for x in [-6, 16]:
		piso(x - 1.5, -18, x + 1.5, -1.5, 4, ACERO, [], 0.25)
		piso(x - 1.5, 1.5, x + 1.5, 18, 4, ACERO, [], 0.25)
		for z in [-10, 10]:
			bloque(Vector3(x, 0, z), Vector3(0.5, 3.75, 0.5), AMARILLO)
	for x in [-37, -27, 18.5, 38]:
		bloque(Vector3(x, 0, 0), Vector3(0.5, 3.75, 0.5), AMARILLO)
	rampa(Vector3(-47, 0, 0), Vector3(-38, 4, 0), 3, ACERO)
	rampa(Vector3(49, 0, 0), Vector3(40, 4, 0), 3, ACERO)
	for s in [-1.45, 1.45]:
		for t in [[-37, -8], [-4, 14], [18, 24], [32, 39]]:
			baranda(Vector3(t[0], 4, s), Vector3(t[1], 4, s))
	# Norte: sala de control arriba, talleres abajo
	piso(-14, -30, 24, -18, 4, HORMIGON.lightened(0.1))
	muro(Vector2(-14, -18.2), Vector2(24, -18.2), 4, 3.4, VERDE.lightened(0.1), [[1, 5, 0.8, 2.8, V], [6.7, 2.6, 0, 2.7, -1], [10.5, 7.5, 0.8, 2.8, V], [19.5, 7.5, 0.8, 2.8, V], [28.7, 2.6, 0, 2.7, -1], [32.5, 4, 0.8, 2.8, V]])
	muro(Vector2(-13.8, -30), Vector2(-13.8, -18), 4, 3.4, VERDE.lightened(0.1), [[4, 3, 0, 2.8, T.LADRILLO]])
	muro(Vector2(23.8, -30), Vector2(23.8, -18), 4, 3.4, VERDE.lightened(0.1), [[4, 2.6, 0, 2.7, -1]])
	muro(Vector2(5, -30), Vector2(5, -18), 4, 3.4, VERDE.lightened(0.15), [[5, 2.8, 0, 2.7, M]], 0.3)
	piso(-14, -30, 24, -18, 7.8, VERDE.darkened(0.2), [], 0.4)
	muro(Vector2(-14, -18.2), Vector2(24, -18.2), 0, 3.5, HORMIGON, [[2, 3, 0, 2.8, -1], [9, 5, 0, 3, T.LADRILLO], [20, 3, 0, 2.8, -1], [30, 3, 0, 2.8, M]])
	muro(Vector2(-13.8, -30), Vector2(-13.8, -18), 0, 3.5, HORMIGON, [[4, 2.8, 0, 2.8, -1]])
	muro(Vector2(23.8, -30), Vector2(23.8, -18), 0, 3.5, HORMIGON, [[4, 2.8, 0, 2.8, M]])
	escalera(Vector3(24.6, 0, -24.6), 4, Vector3.LEFT)
	piso(24, -26.6, 24.1, -22.6, 4, ACERO, [], 0.2)
	for x in [-10, -1, 9, 19]:
		bloque(Vector3(x, 4, -28.6), Vector3(3.6, 1.2, 1.2), ACERO.darkened(0.3))
		for k in 5:
			adorno(Vector3(x - 1.4 + k * 0.7, 4.9, -27.96), Vector3(0.3, 0.3, 0.04), [Color(0.4, 1, 0.4), Color(1, 0.4, 0.2), Color(1, 0.9, 0.3)][k % 3], true)
	for p in [Vector3(-7, 7.0, -24), Vector3(14, 7.0, -24)]:
		lampara(p, Color(1.0, 0.85, 0.5), 13, 2.2)
	for p in [Vector3(-6, 3.1, -24), Vector3(14, 3.1, -24)]:
		lampara(p, Color(1.0, 0.45, 0.25), 12, 2.4)
	# Sur: plataforma con máquinas
	piso(-14, 18, 24, 27, 4, HORMIGON.lightened(0.1))
	for x in [-13, 0, 11, 23]:
		for z in [18.6, 26.4]:
			bloque(Vector3(x, 0, z), Vector3(0.6, 3.5, 0.6), AMARILLO)
	escalera(Vector3(4, 0, 17.4), 4, Vector3.BACK)
	rampa(Vector3(33, 0, 25), Vector3(24, 4, 25), 3, ACERO)
	baranda(Vector3(-4, 4, 18.1), Vector3(2.6, 4, 18.1))
	baranda(Vector3(5.4, 4, 18.1), Vector3(14, 4, 18.1))
	for x in [-9, 8, 18]:
		bloque(Vector3(x, 4, 25.4), Vector3(3, 2.4, 2), CANO)
		adorno(Vector3(x, 5.4, 24.36), Vector3(1.2, 1.2, 0.1), Color(0.6, 1, 0.3), true)
	lampara(Vector3(4, 3.2, 23), Color(0.4, 0.8, 1.0), 13, 2.2)
	# Caños grandes: decorado y cobertura
	_cano(Vector3(-30, 0.35, -22), Vector3(-30, 8.4, -22))
	_cano(Vector3(-30, 8.4, -22), Vector3(-30, 8.4, 26))
	_cano(Vector3(-49, 0.5, -14), Vector3(-34, 0.5, -14), 1.0)
	_cano(Vector3(36, 0.5, 14), Vector3(49, 0.5, 14), 1.0)
	_cano(Vector3(28, 8.4, -29), Vector3(28, 8.4, 29))
	_cano(Vector3(38, 0.35, -20), Vector3(38, 6, -20), 1.1, ROJO)
	# Salas laterales
	muro(Vector2(-34, 10), Vector2(-34, 30), 0, 4, HORMIGON, [[3, 5, 0, 3.4, -1], [12, 4, 0, 3, T.LADRILLO]])
	muro(Vector2(36, -30), Vector2(36, -14), 0, 4, HORMIGON, [[3, 3, 0, 2.8, M], [9, 4, 0, 3, T.LADRILLO]])
	bloque(Vector3(-42, 0, -21), Vector3(5, 2.6, 2.6), ROJO)
	bloque(Vector3(43, 0, -22), Vector3(2.6, 2.6, 5), CANO)
	bloque(Vector3(43, 0, 20), Vector3(5, 2.6, 2.6), ROJO)
	bloque(Vector3(-20, 0, 21), Vector3(2.6, 2.6, 5), CANO)
	lampara(Vector3(-42, 5, -20), Color(1.0, 0.6, 0.3), 14, 2.4)
	lampara(Vector3(-42, 5, 20), Color(1.0, 0.6, 0.3), 14, 2.4)
	lampara(Vector3(43, 5, 20), Color(1.0, 0.6, 0.3), 14, 2.4)
	lampara(Vector3(43, 5, -20), Color(0.4, 0.8, 1.0), 14, 2.4)
	cartel("PELIGRO", Vector3(5, 3.0, -17.9), 0, Color(1, 0.8, 0.1), 110)
	saltos([Vector3(-6, 4, -12), Vector3(-10, 5.8, -13), Vector3(-11.5, 7.0, -15.6)], AMARILLO)
	recorridos.append([Vector3(-11.5, 7.0, -15.6), Vector3(-11, 7.8, -20)])
	saltos([Vector3(-4, 7.8, -24), Vector3(0, 9.6, -24), Vector3(2.4, 11.3, -21)], AMARILLO, 7.8)
	# Cargas colgadas sobre las pasarelas
	for x in [5, 30]:
		bloque(Vector3(x, 12, 0), Vector3(0.8, 0.8, 60), AMARILLO.darkened(0.2))
		colgado(Vector3(x, 6.6, 0), Vector3(2.4, 1.6, 2.4), 12)
	colgado(Vector3(5, 2.5, 14.4), Vector3(2.4, 1.5, 2.4), 12)
	pescante(Vector3(-2, 2.5, 11.5), Vector3(2.2, 1.5, 2.2), Vector3(-2, 0, 15.5))
	pescante(Vector3(11.8, 2.5, -11), Vector3(2.2, 1.5, 2.2), Vector3(11.8, 0, -15.5))
	pescante(Vector3(20.5, 2.5, 14.4), Vector3(2.2, 1.5, 2.2), Vector3(23.5, 0, 14.4))

	tanques([Vector3(-45, 0, -17.5), Vector3(-27.5, 0, -12), Vector3(14, 0, -12), Vector3(18, 0, 12), Vector3(39, 0, 10), Vector3(12, 4, 20.5), Vector3(-12, 4, 25), Vector3(-10, 0, 26), Vector3(46, 0, -14)])
	cajas([Vector3(-40, 0, -8), Vector3(-41.3, 0, -8), Vector3(-40.6, 1.2, -8), Vector3(-28, 0, 14), Vector3(-6, 0, 13), Vector3(8, 0, 22), Vector3(9.3, 0, 22), Vector3(14, 0, 14), Vector3(38, 0, -11), Vector3(46, 0, 8), Vector3(44.7, 0, 8),
		Vector3(0, 0, -27), Vector3(18, 0, -28), Vector3(-11, 0, -28), Vector3(-2, 4, 20), Vector3(20, 4, 20), Vector3(-9, 4, -20), Vector3(1, 4, -26), Vector3(12, 4, -21), Vector3(30, 0, -13), Vector3(-47, 0, 26)])
	barriles([Vector3(-32, 0, -27), Vector3(-31, 0, -27), Vector3(-8, 0, -11), Vector3(12.5, 0, 9.5), Vector3(-27, 0, 10), Vector3(19, 0, -10), Vector3(37, 0, 6), Vector3(47, 0, 22), Vector3(47, 0, 23), Vector3(4, 0, -20), Vector3(22, 0, -21), Vector3(22, 4, 19.5), Vector3(-12, 4, 19.5), Vector3(17, 4, -27.5), Vector3(-31.8, 4, 0.9), Vector3(16, 4, 14)])
	baldes([Vector3(-20, 0, 12), Vector3(14, 0, 6), Vector3(3, 4, -20), Vector3(28, 0, 11), Vector3(-36, 0, 5), Vector3(5, 4, 22), Vector3(38, 0, -5)])
	fuegos([Vector3(-25, 0, 26), Vector3(33, 0, -26), Vector3(-26, 0, -14), Vector3(29, 0, 16), Vector3(9, 0, -24)])
	pesadas([Vector3(-37, 0, 7), Vector3(20, 0, 22), Vector3(34, 0, 12)])

	objetos = [[Armas.BAZOOCA, Vector3(5, 4, 0)], [Armas.RIFLE, Vector3(0, 4, -22)], [Armas.MINIGUN, Vector3(22, 4, 22)], [Armas.ESCOPETA, Vector3(-6, 0, -26)], [Armas.LANZAGRANADAS, Vector3(40, 0, 26)], [Armas.SUBFUSIL, Vector3(-38, 0, 26)], [Armas.SUBFUSIL, Vector3(16, 4, -8)], [Armas.SUBFUSIL, Vector3(45, 0, -26)],
		[Armas.ESPADA, Vector3(14, 0, -24)], [Armas.ESPADA, Vector3(-8, 0, 21)], [Armas.BATE, Vector3(-28, 0, -5)], [Armas.BATE, Vector3(38, 0, -8)], [Armas.HACHA, Vector3(16, 0, 2)], [Armas.PISTOLA, Vector3(-44, 0, 6)], [Armas.LANZALLAMAS, Vector3(16, 0, 22)], [Objetos.CHALECO, Vector3(-46, 0, -8)], [Objetos.CHALECO, Vector3(44, 0, 6)],
		[Objetos.MUNICION, Vector3(-6, 4, 8)], [Objetos.MUNICION, Vector3(20, 4, -26)], [Objetos.MUNICION, Vector3(-46, 0, -10)], [Objetos.MUNICION, Vector3(44, 0, 4)], [Objetos.MUNICION, Vector3(16, 0, 20)],
		[Objetos.BOTIQUIN, Vector3(-11, 4, -26)], [Objetos.BOTIQUIN, Vector3(-46, 0, 20)], [Objetos.BOTIQUIN, Vector3(46, 0, -18)], [Objetos.BOTIQUIN, Vector3(16, 4, 23)]]
