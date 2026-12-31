extends Mapa
# "Refinería": tres plataformas angostas sobre un lago de ácido. La sala de control, la torre de destilación en el
# medio y los tanques. Se cruza por tres alturas: puentes y balsa abajo, carga colgada y caño al medio, cartel arriba.
const HORMIGON := Color(0.47, 0.47, 0.5)
const ACERO := Color(0.45, 0.52, 0.58)
const ROJO := Color(0.7, 0.26, 0.18)
const AMARILLO := Color(0.92, 0.72, 0.16)
const COBRE := Color(0.72, 0.45, 0.28)
const NOCHE := Color(0.2, 0.2, 0.28)
const V := T.VIDRIO

func armar() -> void:
	con_auto = false
	zona = Rect2(-28, -10, 56, 20)
	centro = Vector3(0, 3, 0)
	vista = Vector3(25, 15, 5)
	lado_zona = 80.0
	cielo = Color(0.24, 0.18, 0.3)
	ambiente = Color(0.72, 0.74, 0.82)
	fuerza_ambiente = 0.8
	sol_color = Color(1.0, 0.8, 0.65)
	sol_fuerza = 0.7
	sol_giro = Vector3(-42, -40, 0)
	ciudad(62, -8, NOCHE, Color(1.0, 0.55, 0.25))
	adorno(Vector3(0, -3.2, 0), Vector3(130, 0.2, 110), NOCHE)
	acido(-37, -20, 37, 20, -2.6, -40)
	for s in [-1.0, 1.0]:
		for k in 7: # chimeneas de afuera
			var alto := 14.0 + 4 * (k % 3)
			adorno(Vector3(-30 + 10 * k, alto * 0.5 - 3, 27.0 * s), Vector3(1.8, alto, 1.8), ACERO.darkened(0.45))
			adorno(Vector3(-30 + 10 * k, alto - 2.6, 27.0 * s), Vector3(2.0, 0.8, 2.0), Color(1.0, 0.45, 0.2), true)
	_control()
	_torre()
	_tanques()
	_cruces()
	_cosas()

func _base(x0: float, z0: float, x1: float, z1: float) -> void:
	bloque(Vector3((x0 + x1) * 0.5, -8, (z0 + z1) * 0.5), Vector3(x1 - x0, 7.5, z1 - z0), HORMIGON.darkened(0.2))
	piso(x0, z0, x1, z1, 0, HORMIGON, [], 0.5)
	for k in int((x1 - x0) / 2.4): # franjas en el borde
		for s in [z0 + 0.25, z1 - 0.25]:
			adorno(Vector3(x0 + 1.2 + 2.4 * k, 0.02, s), Vector3(1.2, 0.03, 0.35), AMARILLO)

func _control() -> void: # x -26..-12, z -8..8: sala abajo, techo a 4,5 y arriba una cabina con techo a 9
	_base(-26, -8, -12, 8)
	var subida := Rect2(-25.7, -3.4, 2.9, 9.6)
	piso(-26.3, -8.3, -11.7, 8.3, 4.5, HORMIGON.lightened(0.1), [subida], 0.35)
	rampa(Vector3(-24.2, 0, 6.2), Vector3(-24.2, 4.5, -3.4), 2.7, ACERO)
	for s in [-1.0, 1.0]:
		muro(Vector2(-26, 7.85 * s), Vector2(-12, 7.85 * s), 0, 4.15, ROJO, [[5.0, 6.5, 0.9, 3.1, V]], 0.3)
	muro(Vector2(-25.85, -8), Vector2(-25.85, 8), 0, 4.15, ROJO, [[6, 4, 1.0, 3.0, V]], 0.3)
	muro(Vector2(-12.15, -8), Vector2(-12.15, 8), 0, 4.15, ROJO, [[1.0, 4.6, 0.9, 3.2, V], [6.6, 2.8, 0, 3.1, -1], [10.4, 4.6, 0.9, 3.2, V]], 0.3)
	muro(Vector2(-21.8, -8), Vector2(-21.8, 8), 0, 4.15, ACERO, [[1.6, 2.4, 0, 3.0, T.TABIQUE], [12.8, 2.4, 0, 3.0, -1]], 0.25)
	for z in [-4.6, 4.6]: # tableros con luces
		bloque(Vector3(-17, 0, z), Vector3(4.4, 1.1, 1.0), ACERO.darkened(0.15))
		for k in 5:
			adorno(Vector3(-18.6 + 0.8 * k, 1.14, z), Vector3(0.4, 0.06, 0.4), [Color(1, 0.4, 0.3), Color(0.4, 1, 0.5), AMARILLO][k % 3], true)
	lampara(Vector3(-17, 3.6, 0), Color(0.6, 0.9, 1.0), 13, 2.4)
	# Cabina
	piso(-20.3, -8.3, -11.7, -0.9, 9.0, HORMIGON.lightened(0.1), [], 0.35)
	muro(Vector2(-20, -7.85), Vector2(-12, -7.85), 4.5, 4.15, ROJO, [[2.0, 4.0, 0.9, 3.1, V]], 0.3)
	muro(Vector2(-20, -1.2), Vector2(-12, -1.2), 4.5, 4.15, ROJO, [[0.8, 2.6, 0, 3.0, -1], [4.4, 2.8, 0.9, 3.1, V]], 0.3)
	muro(Vector2(-19.85, -8), Vector2(-19.85, -1), 4.5, 4.15, ROJO, [[1.6, 3.4, 0.9, 3.1, V]], 0.3)
	muro(Vector2(-12.15, -8), Vector2(-12.15, -1), 4.5, 4.15, ROJO, [[2.2, 2.6, 0, 3.0, -1]], 0.3)
	escalera(Vector3(-21.0, 4.5, -5.8), 4.5, Vector3.RIGHT)
	lampara(Vector3(-16, 8.0, -4.5), Color(1.0, 0.8, 0.55), 10, 2.0)
	bloque(Vector3(-16.6, 4.5, 4.8), Vector3(2.8, 1.3, 1.8), ACERO)
	baranda(Vector3(-22.6, 4.5, -3.2), Vector3(-22.6, 4.5, 6.2), AMARILLO)

func _torre() -> void: # x -5..5, z -7..7
	_base(-5, -7, 5, 7)
	tronco(Vector3.ZERO, 1.6, 1.6, 12.0, ACERO, ACERO.darkened(0.2), 10)
	tronco(Vector3(0, 12, 0), 1.6, 0.7, 2.4, ROJO, ROJO, 10)
	for y in [2.2, 6.8, 11.0]:
		adorno(Vector3(0, y, 0), Vector3(3.3, 0.3, 2.3), COBRE)
	piso(-5, -5, 5, 5, 4.5, ACERO.darkened(0.1), [Rect2(-1.8, -1.8, 3.6, 3.6)], 0.3)
	piso(-4, -4, 4, 4, 9.0, ACERO.darkened(0.1), [Rect2(-1.8, -1.8, 3.6, 3.6)], 0.3)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			bloque(Vector3(4.7 * x, 0, 4.7 * z), Vector3(0.35, 4.2, 0.35), AMARILLO.darkened(0.2))
			bloque(Vector3(3.7 * x, 4.5, 3.7 * z), Vector3(0.3, 4.2, 0.3), AMARILLO.darkened(0.2))
	escalera(Vector3(-2.6, 0, 5.6), 4.5, Vector3.FORWARD)
	escalera(Vector3(2.4, 0, -5.6), 4.5, Vector3.BACK)
	escalera(Vector3(2.4, 4.5, 4.6), 4.5, Vector3.FORWARD)
	lampara(Vector3(2.8, 3.6, 0), Color(1.0, 0.65, 0.35), 12, 2.4)

func _tanques() -> void: # x 12..26, z -8..8
	_base(12, -8, 26, 8)
	piso(12, -8, 26, -1.6, 4.5, HORMIGON.lightened(0.1), [], 0.35) # terraza de carga
	for x in [12.5, 19.0, 25.5]:
		for z in [-7.5, -2.1]:
			bloque(Vector3(x, 0, z), Vector3(0.6, 4.15, 0.6), ROJO)
	muro(Vector2(12.5, -7.85), Vector2(25.5, -7.85), 0, 4.15, ROJO, [[2, 3.4, 1.0, 3.0, V], [7.6, 3.4, 1.0, 3.0, V]], 0.3)
	muro(Vector2(19, -7.5), Vector2(19, -2.1), 0, 4.15, ACERO, [[1.6, 2.4, 0, 3.0, T.TABIQUE]], 0.25)
	rampa(Vector3(14.6, 0, 0.0), Vector3(24.2, 4.5, 0.0), 2.6, ACERO)
	piso(24.2, -1.6, 26, 1.4, 4.5, ACERO, [], 0.3)
	for p in [Vector3(15.2, 0, 4.6), Vector3(22.4, 0, 4.6)]: # se salta de uno al otro, y de ahí a la rampa
		tronco(p, 2.2, 2.2, 4.5, ACERO, ACERO.lightened(0.15), 14)
		adorno(p + Vector3.UP * 2.6, Vector3(4.3, 0.4, 1.9), AMARILLO)
	recorridos.append([Vector3(16.6, 4.5, 4.6), Vector3(21.0, 4.5, 4.6)])
	escalera(Vector3(17.85, 0, 4.6), 4.5, Vector3.LEFT)
	recorridos.append([Vector3(25.0, 4.5, 0.8), Vector3(23.0, 4.5, 3.6)])
	tronco(Vector3(23.4, 4.5, -5.6), 1.5, 1.5, 3.2, COBRE, COBRE.lightened(0.1), 12)
	escalera(Vector3(23.4, 4.5, -3.65), 3.2, Vector3.FORWARD)
	saltos([Vector3(18.0, 4.5, -5.6), Vector3(20.2, 6.0, -5.6)], AMARILLO, 4.5, 1.8)
	recorridos.append([Vector3(20.2, 6.0, -5.6), Vector3(23.0, 7.7, -5.6)])
	lampara(Vector3(15.6, 3.6, -5), Color(1.0, 0.65, 0.35), 12, 2.2)

func _cruces() -> void:
	piso(-12, -1.3, -5, 1.3, 0, ACERO, [], 0.3)
	piso(5, -6.0, 12, -3.6, 0, ACERO, [], 0.3)
	piso(5, -1.3, 12, 1.3, 4.5, COBRE, [], 0.3)
	# El cartel cuelga del paso más alto
	piso(-11.7, -3.9, -4, -1.9, 9.0, AMARILLO, [], 0.3)
	bloque(Vector3(-7.9, 6.7, -2.9), Vector3(6.6, 1.9, 0.25), NOCHE.darkened(0.2))
	cartel("EL BIDÓN", Vector3(-7.9, 7.65, -2.72), 0.0, Color(1.0, 0.6, 0.25), 130)
	# La grúa puente, con sus dos cargas
	bloque(Vector3(0, 15.4, 3.4), Vector3(38, 0.6, 0.6), AMARILLO.darkened(0.2))
	for x in [-18.6, 18.6]:
		bloque(Vector3(x, 0.0 if x > 0 else 4.5, 3.4 if x > 0 else 7.4), Vector3(0.5, 15.4 if x > 0 else 11.5, 0.5), AMARILLO.darkened(0.2))
	bloque(Vector3(-18.6, 15.4, 5.4), Vector3(0.5, 0.6, 4.4), AMARILLO.darkened(0.2))
	colgado(Vector3(-8.4, 2.9, 3.4), Vector3(2.4, 1.6, 2.4), 15.4)
	colgado(Vector3(8.5, 2.9, 3.9), Vector3(2.4, 1.6, 2.4), 15.4)

func _cosas() -> void:
	vehiculos = [[Auto.Clase.ELEVADOR, Vector3(6.8, -0.32, 5.2), 0.0, Vector3.RIGHT * 3.4]] # la balsa
	tanques([Vector3(-13.6, 4.5, 6.6), Vector3(24.6, 0, -6.4)])
	barriles([Vector3(-4, 0, -6), Vector3(4, 0, 6), Vector3(-13.4, 0, -6.6), Vector3(13, 0, 2.2), Vector3(13.4, 4.5, -6.6), Vector3(3.2, 9, -3.2), Vector3(-19, 9, -1.8)])
	cajas([Vector3(-14.4, 0, 6.6), Vector3(-15.7, 0, 6.6), Vector3(17.4, 0, -6.6), Vector3(0, 4.5, -4.2), Vector3(24.8, 0, -4.2), Vector3(-24.6, 4.5, -7.2)])
	baldes([Vector3(-19.6, 0, -1.4), Vector3(21, 0, -3.4), Vector3(0.8, 4.5, 4.2)])
	fuegos([Vector3(-4.2, 0, 3.2), Vector3(25.2, 0, 7)])
	apariciones = [Vector3(-14, 0.2, -2.6), Vector3(-20, 0.2, 2.4), Vector3(-24, 0.2, -6.6), Vector3(-14, 4.7, 2), Vector3(-24.4, 4.7, -5), Vector3(-17.5, 4.7, -4.4), Vector3(-3.4, 0.2, -3.4), Vector3(3.4, 0.2, 2.8), Vector3(-3.6, 4.7, 0), Vector3(13.4, 0.2, -4.8), Vector3(21.6, 0.2, -5), Vector3(18.8, 0.2, 6), Vector3(14.6, 4.7, -4), Vector3(25, 4.7, -3), Vector3(-14, 9.2, -6)]
	objetos = [[Armas.BAZOOCA, Vector3(23.4, 7.7, -5.6)], [Armas.RIFLE, Vector3(-18, 9, -6)], [Armas.LANZAGRANADAS, Vector3(2.8, 9, 2.6)], [Armas.SUBFUSIL, Vector3(15.2, 4.5, 4.4)], [Armas.ESCOPETA, Vector3(-14.6, 0, 2.6)], [Armas.SUBFUSIL, Vector3(-3.4, 0, 0)],
		[Objetos.BOTIQUIN, Vector3(-24, 0, 7)], [Objetos.BOTIQUIN, Vector3(22, 0, -6)], [Objetos.BOTIQUIN, Vector3(3.6, 4.5, 2.4)], [Objetos.MUNICION, Vector3(-17, 4.5, -3)], [Objetos.MUNICION, Vector3(16, 0, -4)], [Objetos.CHALECO, Vector3(-8, 9, -2.9)]]
