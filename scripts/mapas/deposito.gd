extends Mapa
# "Depósito": galpón cerrado con estanterías que se caen en cadena, oficinas arriba y sótano.
const PISO := Color(0.4, 0.38, 0.38)
const PARED := Color(0.5, 0.36, 0.28)
const CHAPA := Color(0.24, 0.34, 0.42)
const NARANJA := Color(0.9, 0.5, 0.14)
const MADERA := Color(0.52, 0.38, 0.22)
const V := T.VIDRIO
const M := T.TABIQUE

func armar() -> void:
	vehiculos = [[Auto.Clase.BICI, Vector3(-34, 0.3, 22), 0.0], [Auto.Clase.BICI, Vector3(34, 0.3, 22), 0.0]]
	zona = Rect2(-40, -25, 80, 50)
	vista = Vector3(15, 7.5, 1.5)
	con_auto = false
	cielo = Color(0.05, 0.05, 0.08)
	ambiente = Color(0.7, 0.66, 0.72)
	fuerza_ambiente = 0.72
	sol_color = Color(1.0, 0.85, 0.65)
	sol_fuerza = 0.7
	sol_giro = Vector3(-62, 30, 0)
	apariciones = [Vector3(-37, 0.2, 22), Vector3(37, 0.2, 22), Vector3(37, 4.7, -22), Vector3(-35, 4.7, -23.5), Vector3(-34, -4.3, -20), Vector3(4, 0.2, 22), Vector3(12, 0.2, -16), Vector3(-37, 0.2, 2), Vector3(37, 4.7, 2)]
	var bajada := Rect2(-31, -8.2, 9, 3.4)
	var trampa := Rect2(-20.6, -13, 3, 3)
	piso(-40, -25, 40, 25, 0, PISO, [bajada, trampa])
	muro(Vector2(-40, -25), Vector2(40, -25), 0, 10, PARED, [], 1)
	muro(Vector2(-40, 25), Vector2(40, 25), 0, 10, PARED, [], 1)
	muro(Vector2(-40, -25), Vector2(-40, 25), 0, 10, PARED, [], 1)
	muro(Vector2(40, -25), Vector2(40, 25), 0, 10, PARED, [], 1)
	for k in 10: # ventanales altos
		adorno(Vector3(-36 + k * 8, 7.6, 24.45), Vector3(4.4, 2.0, 0.1), Color(0.5, 0.65, 1.0) if k % 3 else Color(1, 0.75, 0.4), true)
		adorno(Vector3(-36 + k * 8, 7.6, -24.45), Vector3(4.4, 2.0, 0.1), Color(0.5, 0.65, 1.0) if k % 4 else Color(1, 0.75, 0.4), true)
	for x in [-26, -13, 0, 13, 26]: # vigas del techo
		bloque(Vector3(x, 10, 0), Vector3(0.7, 0.8, 50), CHAPA)
		for z in [-24.2, 24.2]:
			bloque(Vector3(x, 0, z), Vector3(0.8, 10, 0.8), CHAPA)
	# Franjas en el piso
	for z in [5.2, 11, 17]:
		adorno(Vector3(-12, 0.01, z), Vector3(48, 0.02, 0.16), NARANJA)

	# Estanterías: se tiran y arrastran a la de al lado
	for z in [8, 13.8, 19.6]:
		for x in [-30, -20.5, -11, -1.5, 8]:
			if not (x == -11 and z == 13.8):
				pieza(T.ESTANTE, Vector3(x, 0, z), Vector3(8, 5.4, 1.5))

	# Sótano
	piso(-39, -24, -12, 2, -4.5, PISO.darkened(0.25))
	muro(Vector2(-39, -24), Vector2(-12, -24), -4.5, 4, PARED.darkened(0.2))
	muro(Vector2(-39, 2), Vector2(-12, 2), -4.5, 4, PARED.darkened(0.2))
	muro(Vector2(-39, -24), Vector2(-39, 2), -4.5, 4, PARED.darkened(0.2))
	muro(Vector2(-12, -24), Vector2(-12, 2), -4.5, 4, PARED.darkened(0.2))
	muro(Vector2(-39, -14), Vector2(-24, -14), -4.5, 4, PARED.darkened(0.1), [[3, 2.6, 0, 2.6, -1], [9, 4, 0, 3, T.LADRILLO]])
	rampa(Vector3(-32.2, -4.5, -6.5), Vector3(-21.9, 0, -6.5), 3, CHAPA)
	escalera(Vector3(-18.25, -4.5, -11.5), 4.5, Vector3.RIGHT)
	for p in [[-36, -10], [-22, -2], [-14, -20]]:
		bloque(Vector3(p[0], -4.5, p[1]), Vector3(0.8, 4, 0.8), PARED)
	lampara(Vector3(-34, -1.0, -18), Color(1.0, 0.35, 0.2), 13, 2.8)
	lampara(Vector3(-18, -1.0, -18), Color(0.5, 1.0, 0.3), 12, 2.4)
	lampara(Vector3(-22, -1.0, -1), Color(1.0, 0.6, 0.25), 13, 2.6)

	# Oficinas arriba, al este
	piso(20, -25, 40, 6, 4.5, CHAPA.lightened(0.1))
	muro(Vector2(20.2, -24.5), Vector2(20.2, 6), 4.5, 3.4, PARED.lightened(0.1), [[0.4, 2.2, 0, 2.6, -1], [4.0, 2.6, 0, 2.7, -1], [8, 7.5, 0.8, 2.8, V], [17, 5, 0.0, 2.8, V], [25.8, 3.0, 0, 2.7, -1]], 0.3)
	muro(Vector2(20, 5.8), Vector2(40, 5.8), 4.5, 3.4, PARED.lightened(0.1), [[2, 7.5, 0.8, 2.8, V], [12, 5, 0.8, 2.8, V]], 0.3)
	muro(Vector2(20, -10), Vector2(40, -10), 4.5, 3.4, PARED.lightened(0.15), [[3, 2.6, 0, 2.6, -1], [10, 3, 0, 2.8, T.LADRILLO], [15.5, 2.6, 0, 2.6, M]], 0.3)
	rampa(Vector3(10, 0, 2.8), Vector3(20.05, 4.5, 2.8), 3, CHAPA)
	escalera(Vector3(19.35, 0, -19.2), 4.5, Vector3.RIGHT)
	for p in [[25, -20], [34, -16], [26, -4], [35, 0]]:
		bloque(Vector3(p[0], 4.5, p[1]), Vector3(2.4, 0.9, 1.1), MADERA)
		adorno(Vector3(p[0], 5.65, p[1]), Vector3(0.7, 0.45, 0.08), Color(0.4, 0.9, 1.0), true)
	lampara(Vector3(30, 7.6, -17), Color(0.45, 0.65, 1.0), 14, 2.6)
	lampara(Vector3(30, 7.6, -2), Color(1.0, 0.85, 0.55), 14, 2.4)
	# Debajo de las oficinas
	muro(Vector2(20.2, -24.5), Vector2(20.2, 6), 0, 4, PARED, [[2, 5, 1.0, 3, V], [9, 3, 0, 2.8, -1], [16, 4, 0, 3, T.LADRILLO], [24, 2.6, 0, 2.7, M]])
	muro(Vector2(20, 5.8), Vector2(40, 5.8), 0, 4, PARED, [[8, 4, 0, 3, -1]])
	lampara(Vector3(30, 3.7, -9), Color(1.0, 0.45, 0.25), 14, 2.6)
	bloque(Vector3(33, 0, -18), Vector3(4, 2.2, 2.4), CHAPA)
	bloque(Vector3(27, 0, -1), Vector3(3, 1.1, 3), MADERA)

	# Pasarela del norte
	piso(-38, -24.5, 20, -22, 4.5, CHAPA.lightened(0.15), [], 0.25)
	for x in [-37, -28, -10, 5, 18]:
		bloque(Vector3(x, 0, -22.4), Vector3(0.4, 4.25, 0.4), NARANJA)
	baranda(Vector3(-34, 4.5, -22.05), Vector3(-10, 4.5, -22.05), NARANJA)
	baranda(Vector3(-6, 4.5, -22.05), Vector3(8, 4.5, -22.05), NARANJA)
	baranda(Vector3(12, 4.5, -22.05), Vector3(18, 4.5, -22.05), NARANJA)
	escalera(Vector3(-36, 0, -21.4), 4.5, Vector3.FORWARD)
	saltos([Vector3(-24, 4.5, -23.2), Vector3(-23, 5.9, -18.8), Vector3(-21.5, 7.2, -14.4), Vector3(-16.4, 7.2, -13.6), Vector3(-14, 7.4, -9), Vector3(-9, 7.4, -7.5)], NARANJA)
	# Centro: cinta y cargas colgadas
	bloque(Vector3(-2, 0, -3), Vector3(16, 0.9, 1.8), Color(0.22, 0.23, 0.26))
	for k in 13:
		adorno(Vector3(-9.6 + k * 1.27, 0.93, -3), Vector3(0.12, 0.05, 1.7), Color(0.4, 0.42, 0.45))
	bloque(Vector3(0, 10, -18.4), Vector3(26, 0.5, 0.5), CHAPA)
	bloque(Vector3(14.7, 10, -5), Vector3(4, 0.5, 0.5), CHAPA)
	colgado(Vector3(-8, 2.9, -18.4), Vector3(2.4, 1.6, 2.4), 10)
	colgado(Vector3(10, 2.9, -18.4), Vector3(2.4, 1.6, 2.4), 10)
	colgado(Vector3(16.4, 2.9, -5), Vector3(2.4, 1.6, 2.4), 10)
	colgado(Vector3(-5, 5.6, -7.5), Vector3(2.4, 1.8, 2.4), 10)
	bloque(Vector3(-2.5, 10, -7.5), Vector3(5.4, 0.5, 0.5), CHAPA)
	for p in [[-30, 11], [-11, 13.8], [6, 11], [0, -13], [30, 15], [-33, -1]]:
		lampara(Vector3(p[0], 6.8, p[1]), Color(1.0, 0.82, 0.55), 16, 2.4)
	bloque(Vector3(33, 0, 15), Vector3(6, 2.6, 2.6), Color(0.62, 0.24, 0.16))
	bloque(Vector3(26, 0, 19), Vector3(2.6, 2.6, 6), Color(0.16, 0.42, 0.45))
	cartel("CARGA Y DESCARGA", Vector3(0, 8.4, 24.3), PI, Color(1, 0.7, 0.2), 130)

	cajas([Vector3(-4, 0.9, -3), Vector3(0, 0.9, -3), Vector3(3.4, 0.9, -3), Vector3(-8, 0, -14), Vector3(-6.7, 0, -14), Vector3(-7.3, 1.2, -14), Vector3(8, 0, -18), Vector3(9.3, 0, -18), Vector3(15, 0, -8), Vector3(15, 1.2, -8), Vector3(16.3, 0, -8), Vector3(-36, 0, 6), Vector3(-34.7, 0, 6),
		Vector3(30, 0, 22), Vector3(31.3, 0, 22), Vector3(36, 0, 9), Vector3(37, 0, -12), Vector3(23, 0, -20), Vector3(38, 4.5, -7), Vector3(23, 4.5, -13), Vector3(-36, -4.5, -5), Vector3(-34.7, -4.5, -5), Vector3(-15, -4.5, -1), Vector3(-28, -4.5, -21), Vector3(14, 0, 22), Vector3(-10, 0, 14)])
	barriles([Vector3(-26, 0, 3), Vector3(-25, 0, 3), Vector3(4, 0, 4), Vector3(16, 0, 10), Vector3(17, 0, -14), Vector3(-3, 0, -20), Vector3(22, 0, 3.8), Vector3(37, 0, -22), Vector3(38, 4.5, 3), Vector3(22, 4.5, -8), Vector3(-37, -4.5, -12), Vector3(-14, -4.5, -8), Vector3(-26, -4.5, -12.5), Vector3(2, 4.5, -23.6), Vector3(38, 0, 23)])
	baldes([Vector3(-14, 0, 2), Vector3(6, 0, -11), Vector3(13, 0, 8), Vector3(29, 0, 9), Vector3(28, 4.5, -7), Vector3(-30, -4.5, -17), Vector3(-20, 4.5, -23)])
	fuegos([Vector3(-37, 0, -16), Vector3(17, 0, 19), Vector3(-17, -4.5, -22), Vector3(-36, -4.5, 0), Vector3(38, 0, 2)])
	pesadas([Vector3(-5, 0, 2), Vector3(22.5, 0, 10), Vector3(-14, 0, -20)])
	tanques([Vector3(-14, -4.5, -13.5), Vector3(-37, -4.5, -21.5), Vector3(37, 0, -3)])

	objetos = [[Armas.BAZOOCA, Vector3(30, 4.5, -20)], [Armas.MINIGUN, Vector3(-20, -4.5, -19)], [Armas.RIFLE, Vector3(-10, 4.5, -23.3)], [Armas.ESCOPETA, Vector3(-34, -4.5, -9)], [Armas.LANZAGRANADAS, Vector3(28, 0, -14)], [Armas.SUBFUSIL, Vector3(-11, 0, 11)], [Armas.SUBFUSIL, Vector3(30, 4.5, 3)], [Armas.SUBFUSIL, Vector3(-28, 0, -18)],
		[Armas.ESPADA, Vector3(36, 0, 19)], [Armas.ESPADA, Vector3(-37, 0, 12)], [Armas.BATE, Vector3(2, 0, 11)], [Armas.BATE, Vector3(9, 0, -5)], [Armas.HACHA, Vector3(-25, -4.5, -8.5)], [Armas.PISTOLA, Vector3(-20, 0, 22.5)], [Armas.LANZALLAMAS, Vector3(4, 0, -19)], [Objetos.CHALECO, Vector3(-26, 0, 13)], [Objetos.CHALECO, Vector3(24, 0, -6)],
		[Objetos.MUNICION, Vector3(-26, 0, 11)], [Objetos.MUNICION, Vector3(4, 0, -21)], [Objetos.MUNICION, Vector3(24, 0, -8)], [Objetos.MUNICION, Vector3(36, 4.5, -13)], [Objetos.MUNICION, Vector3(-30, -4.5, -1)],
		[Objetos.BOTIQUIN, Vector3(8, 0, 22.5)], [Objetos.BOTIQUIN, Vector3(-37, -4.5, -17)], [Objetos.BOTIQUIN, Vector3(38, 0, -8)], [Objetos.BOTIQUIN, Vector3(23, 4.5, -23)]]
