extends Mapa
# "Refinería": cuatro islotes de hormigón en un lago de ácido, alrededor de una torre de destilación.
# Tres puentes, una balsa que va y viene, y una pasarela alta que cruza por la torre. Cargas colgadas en los pasos.
const HORMIGON := Color(0.47, 0.47, 0.5)
const ACERO := Color(0.45, 0.52, 0.58)
const ROJO := Color(0.7, 0.26, 0.18)
const AMARILLO := Color(0.92, 0.72, 0.16)
const COBRE := Color(0.72, 0.45, 0.28)
const NOCHE := Color(0.2, 0.2, 0.28)

func armar() -> void:
	con_auto = false
	zona = Rect2(-31, -25, 62, 50)
	vista = Vector3(30, 19, 1)
	lado_zona = 80.0
	cielo = Color(0.24, 0.18, 0.3)
	ambiente = Color(0.7, 0.72, 0.8)
	fuerza_ambiente = 0.75
	sol_color = Color(1.0, 0.8, 0.65)
	sol_fuerza = 0.7
	sol_giro = Vector3(-42, -40, 0)
	piso(-31, -25, 31, 25, -7, NOCHE, [], 0.6)
	acido(-31, -25, 31, 25, -2.6, -8)
	for s in [-1.0, 1.0]:
		bloque(Vector3(0, -7, 25.4 * s), Vector3(63.6, 11, 0.8), NOCHE)
		bloque(Vector3(31.4 * s, -7, 0), Vector3(0.8, 11, 50), NOCHE)
		bloque_t(Vector3(63.6, 18, 0.8), Transform3D(Basis.IDENTITY, Vector3(0, 13, 25.4 * s)), NOCHE, false)
		bloque_t(Vector3(0.8, 18, 50), Transform3D(Basis.IDENTITY, Vector3(31.4 * s, 13, 0)), NOCHE, false)
		for k in 7: # chimeneas de afuera
			adorno(Vector3(-27 + 9 * k, 7.0, 29.0 * s), Vector3(1.6, 14 + 4 * (k % 3), 1.6), ACERO.darkened(0.45))
			adorno(Vector3(-27 + 9 * k, 14.4 + 2 * (k % 3), 29.0 * s), Vector3(1.8, 0.7, 1.8), Color(1.0, 0.45, 0.2), true)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			bloque(Vector3(18 * x, -7, 15.5 * z), Vector3(20, 7, 14), HORMIGON)
			for k in 5: # franjas en el borde
				adorno(Vector3((9.5 + 4.2 * k) * x, 0.02, 8.8 * z), Vector3(2.0, 0.03, 0.4), AMARILLO)
	_torre()
	_puentes()
	_noroeste()
	_noreste()
	_suroeste()
	_sureste()
	_cosas()

func _torre() -> void:
	tronco(Vector3(0, -7, 0), 6.4, 5.4, 7.0, HORMIGON.darkened(0.15), HORMIGON, 10)
	tronco(Vector3.ZERO, 1.5, 1.5, 9.0, ACERO, ACERO.darkened(0.2), 10)
	tronco(Vector3(0, 9, 0), 1.5, 0.7, 2.0, ROJO, ROJO, 10)
	for y in [1.8, 6.4, 8.6]:
		adorno(Vector3(0, y, 0), Vector3(3.1, 0.25, 2.2), COBRE)
	piso(-4, -4, 4, 4, 4.2, ACERO.darkened(0.1), [Rect2(-1.6, -1.6, 3.2, 3.2)], 0.3)
	for x in [-3.7, 3.7]:
		for z in [-3.7, 3.7]:
			bloque(Vector3(x, 0, z), Vector3(0.3, 3.9, 0.3), AMARILLO.darkened(0.2))
	escalera(Vector3(-4.6, 0, 1.0), 4.2, Vector3.RIGHT)
	lampara(Vector3(2.5, 3.5, 0), Color(1.0, 0.7, 0.4), 12, 2.4)

func _puentes() -> void:
	piso(-8.2, -17, 8.2, -14, 0, ACERO, [], 0.3) # norte
	piso(-20, -8.7, -17, 8.7, 0, ACERO, [], 0.3) # oeste
	piso(17, -8.7, 20, 8.7, 0, ACERO, [], 0.3) # este
	piso(-17, -1.2, -4.8, 1.2, 0, ACERO.lightened(0.08), [], 0.3) # del oeste a la torre
	saltos([Vector3(17.2, 0, 0), Vector3(13.2, 0.6, 1.4), Vector3(8.8, 0.6, -1.0)], COBRE, -7.0, 2.2)
	# Pasarela alta: del techo del noroeste a la torre, y de la torre a la terraza del sudeste
	piso(-8.2, -11.6, 1.4, -9.2, 4.2, ACERO, [], 0.3)
	piso(-1.4, -9.2, 1.4, -4, 4.2, ACERO, [], 0.3)
	piso(-1.4, 4, 1.4, 9.2, 4.2, ACERO, [], 0.3)
	piso(-1.4, 9.2, 8.2, 11.6, 4.2, ACERO, [], 0.3)
	for p in [Vector3(-3, 0, -15.5), Vector3(3.5, 0, -15.5), Vector3(-18.5, 0, 0.0), Vector3(18.5, 0, -3.5), Vector3(-11, 0, 0)]:
		bloque(Vector3(p.x, 12, p.z), Vector3(7, 0.5, 0.5), AMARILLO.darkened(0.3)) # viga con su carga
		for s in [-1.0, 1.0]:
			adorno(Vector3(p.x + 3.3 * s, 2.5, p.z), Vector3(0.35, 19, 0.35), AMARILLO.darkened(0.3))
		colgado(p + Vector3.UP * 6.4, Vector3(2.0, 1.6, 2.0), 12)

func _noroeste() -> void: # sala de control con techo transitable
	muro(Vector2(-27, -21.5), Vector2(-9, -21.5), 0, 3.9, ROJO, [[3, 4, 1.0, 3.0, T.VIDRIO], [11, 4, 1.0, 3.0, T.VIDRIO]])
	muro(Vector2(-27, -21.5), Vector2(-27, -10), 0, 3.9, ROJO, [[4, 3, 0, 3.1, T.LADRILLO]])
	muro(Vector2(-20, -10.4), Vector2(-9, -10.4), 0, 3.9, ROJO, [[1.0, 3, 0, 3.2, -1], [5.5, 4, 1.0, 3.0, T.VIDRIO]])
	muro(Vector2(-9.2, -21.5), Vector2(-9.2, -10.4), 0, 3.9, ROJO, [[4.4, 3.2, 0, 3.2, -1]])
	piso(-27.4, -21.9, -8.2, -9.2, 4.2, HORMIGON.lightened(0.1), [Rect2(-26.6, -14.2, 9.6, 3.4)], 0.3)
	rampa(Vector3(-17.0, 0, -12.5), Vector3(-26.6, 4.2, -12.5), 3.0, ACERO)
	bloque(Vector3(-15, 0, -18), Vector3(4, 1.1, 1.2), ACERO)
	bloque(Vector3(-22, 4.2, -19), Vector3(3, 1.4, 2), ACERO)
	lampara(Vector3(-15, 3.4, -15), Color(0.6, 0.9, 1.0), 13, 2.2)

func _noreste() -> void: # tanques grandes: se sube y se salta de uno a otro
	for p in [Vector3(14, 0, -17), Vector3(20.5, 0, -17)]:
		tronco(p, 2.5, 2.5, 4.8, ACERO, ACERO.lightened(0.12), 14)
		adorno(p + Vector3.UP * 2.6, Vector3(4.9, 0.4, 2.1), AMARILLO)
	tronco(Vector3(25, 0, -12.6), 2.0, 2.0, 6.4, COBRE, COBRE.lightened(0.1), 12)
	escalera(Vector3(14, 0, -13.95), 4.8, Vector3.FORWARD)
	recorridos.append([Vector3(15.6, 4.8, -17), Vector3(19, 4.8, -17)])
	recorridos.append([Vector3(22, 4.8, -15.6), Vector3(24, 6.4, -13.8)])
	for z in [-20.8, -11.0]:
		bloque(Vector3(17, 0, z), Vector3(6, 0.7, 0.7), COBRE)

func _suroeste() -> void: # patio de caños con tarimas
	for k in 3:
		bloque(Vector3(-24.5 + 5.5 * k, 0, 20.5), Vector3(1.0, 3.4, 1.0), COBRE)
	bloque(Vector3(-19, 3.4, 20.5), Vector3(14, 1.0, 1.6), COBRE)
	saltos([Vector3(-11, 0, 15), Vector3(-11, 1.6, 18.6), Vector3(-11.4, 3.2, 21.6)], AMARILLO, 0.0, 2.2)
	recorridos.append([Vector3(-11.4, 3.2, 21.6), Vector3(-13.6, 4.4, 20.6)])
	bloque(Vector3(-17, 0, 12.5), Vector3(4, 1.3, 1.6), ACERO)
	bloque(Vector3(-24, 0, 14.5), Vector3(1.6, 1.3, 4), ACERO)
	lampara(Vector3(-18, 3.0, 16), Color(1.0, 0.65, 0.35), 13, 2.2)

func _sureste() -> void: # terraza de carga
	piso(8.2, 9.2, 27.4, 21.9, 4.2, HORMIGON.lightened(0.1), [Rect2(17, 17.6, 9.6, 3.4)], 0.3)
	rampa(Vector3(26.6, 0, 19.3), Vector3(17.0, 4.2, 19.3), 3.0, ACERO)
	for x in [9.4, 18.0, 26.8]:
		for z in [10.0, 16.8]:
			bloque(Vector3(x, 0, z), Vector3(0.7, 3.9, 0.7), ROJO)
	muro(Vector2(13.6, 10), Vector2(13.6, 17), 0, 3.9, ROJO, [[2, 3, 0, 3.1, T.TABIQUE]], 0.3)
	bloque(Vector3(22, 4.2, 13), Vector3(3.6, 2.6, 2.6), COBRE)
	saltos([Vector3(16.5, 4.2, 13), Vector3(18.6, 5.6, 13)], AMARILLO, 4.2, 1.8)
	recorridos.append([Vector3(18.6, 5.6, 13), Vector3(21.4, 6.8, 13)])
	lampara(Vector3(20, 3.4, 13), Color(1.0, 0.65, 0.35), 13, 2.2)

func _cosas() -> void:
	vehiculos = [[Auto.Clase.ELEVADOR, Vector3(-6.4, -0.32, 15.5), 0.0, Vector3.RIGHT * 12.8]]
	tanques([Vector3(-10.5, 0, -20), Vector3(26.5, 0, -20.5), Vector3(-26.5, 0, 21), Vector3(10.5, 4.2, 20.5)])
	barriles([Vector3(-9.5, 0, 9.5), Vector3(9.5, 0, -10), Vector3(24.6, 0, 10), Vector3(-25, 4.2, -17), Vector3(3.2, 4.2, -3), Vector3(-19.2, 0, 4.5), Vector3(0, 0, -16.3)])
	cajas([Vector3(-21, 0, -17), Vector3(-22.4, 0, -17), Vector3(-21.6, 1.2, -17), Vector3(22, 0, -20.8), Vector3(16, 0, 14.5), Vector3(-16.4, 0, 18), Vector3(25.5, 4.2, 15.5)])
	baldes([Vector3(-10.4, 0, -12), Vector3(11.5, 0, -13.5), Vector3(-20, 0, 17.5)])
	fuegos([Vector3(27, 0, -9.5), Vector3(-27, 0, 9.5)])
	apariciones = [Vector3(-24, 0.2, -19), Vector3(-12, 0.2, -13), Vector3(11, 0.2, -11), Vector3(24, 0.2, -18), Vector3(-26, 0.2, 18), Vector3(-10, 0.2, 11), Vector3(11, 0.2, 13), Vector3(25, 0.2, 12), Vector3(-12, 4.4, -18), Vector3(12, 4.4, 14)]
	objetos = [[Armas.BAZOOCA, Vector3(2.8, 4.2, 0)], [Armas.RIFLE, Vector3(-12, 4.2, -20)], [Armas.LANZAGRANADAS, Vector3(25, 4.2, 11)], [Armas.SUBFUSIL, Vector3(-24, 0, 11)], [Armas.ESCOPETA, Vector3(-18, 0, -20)], [Armas.ESCOPETA, Vector3(23, 0, 14)], [Armas.HACHA, Vector3(18.5, 0, 3)], [Armas.BATE, Vector3(-18.5, 0, -5)], [Armas.ESPADA, Vector3(10.5, 0, -20.5)], [Armas.BATE, Vector3(3.5, 0, 3.4)], [Armas.SUBFUSIL, Vector3(6, 0, -15.5)],
		[Objetos.BOTIQUIN, Vector3(-3.6, 0, -2.6)], [Objetos.BOTIQUIN, Vector3(25, 0, -16)], [Objetos.BOTIQUIN, Vector3(-16, 0, 17)], [Objetos.MUNICION, Vector3(11, 0, 20)], [Objetos.MUNICION, Vector3(-13, 0, -20)], [Objetos.MUNICION, Vector3(17.5, 0, -13)], [Objetos.CHALECO, Vector3(0, 4.2, -7)]]
