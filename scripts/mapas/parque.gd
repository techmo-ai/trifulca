extends Mapa
# Campaña 1, "La invitación": parque de diversiones de noche. Se avanza hacia -z: entrada, kermés, espejos y carpa.
const PISO := Color(0.42, 0.36, 0.42)
const CERCO := Color(0.3, 0.2, 0.36)
const ROJO := Color(0.82, 0.2, 0.2)
const CREMA := Color(0.95, 0.88, 0.74)
const LUZ := Color(1.0, 0.75, 0.3)
const V := T.VIDRIO

func armar() -> void:
	zona = Rect2(-24, -66, 48, 124)
	centro = Vector3(0, 0, 0)
	con_auto = false
	lejos = 110.0
	lado_zona = 42.0
	cielo = Color(0.09, 0.06, 0.17)
	ambiente = Color(0.66, 0.58, 0.85)
	fuerza_ambiente = 0.75
	sol_color = Color(0.75, 0.75, 1.0)
	sol_fuerza = 0.65
	apariciones = [Vector3(0, 0.1, 53), Vector3(-6, 0.1, 50), Vector3(6, 0.1, 50), Vector3(-14, 0.1, 20), Vector3(14, 0.1, 8), Vector3(0, 0.1, -40)]
	piso(-24, -66, 24, 58, 0, PISO)
	for l in [-1.0, 1.0]:
		muro(Vector2(24 * l, -66), Vector2(24 * l, 58), 0, 5, CERCO)
		for k in 15: # guirnaldas de luces
			adorno(Vector3(23.7 * l, 4.6, 54 - k * 8), Vector3(0.1, 0.35, 0.35), [LUZ, Color(1, 0.35, 0.45), Color(0.4, 0.85, 1)][k % 3], true)
	muro(Vector2(-24, 58), Vector2(24, 58), 0, 5, CERCO)
	muro(Vector2(-24, -66), Vector2(24, -66), 0, 5, CERCO)
	ciudad(120, -4, Color(0.1, 0.08, 0.18), Color(0.9, 0.7, 0.4))
	_entrada()
	_kermes()
	_espejos()
	_carpa()
	# La vuelta al mundo, de fondo
	var eje := Vector3(44, 20, -6)
	for k in 16:
		var g := TAU * k / 16.0
		var p := eje + Vector3(0, sin(g), cos(g)) * 17.0
		dibujo(Vector3(0.4, 0.4, 6.8), Transform3D(Basis(Vector3.RIGHT, -g + PI * 0.5), p), Color(0.7, 0.3, 0.6), true)
		dibujo(Vector3(0.2, 0.2, 17), Transform3D(Basis(Vector3.RIGHT, -g), (eje + p) * 0.5), Color(0.35, 0.25, 0.5), true)
		if k % 2 == 0:
			adorno(p + Vector3.DOWN * 1.4, Vector3(1.8, 1.6, 1.8), [LUZ, Color(1, 0.35, 0.45), Color(0.4, 0.85, 1)][k % 3], true)

func _entrada() -> void:
	# Arco de entrada y boleterías
	for l in [-1.0, 1.0]:
		bloque(Vector3(13 * l, 0, 45), Vector3(5, 3.4, 4), ROJO)
		adorno(Vector3(13 * l, 3.7, 45), Vector3(6, 0.5, 5), CREMA)
		adorno(Vector3(13 * l, 1.9, 42.95), Vector3(2.4, 1.2, 0.1), Color(1, 0.85, 0.5), true)
		bloque(Vector3(8 * l, 0, 33), Vector3(1.6, 7, 1.6), ROJO)
		for k in 5:
			adorno(Vector3(8 * l, 0.8 + k * 1.4, 33), Vector3(1.7, 0.5, 1.7), CREMA)
	adorno(Vector3(0, 7.2, 33), Vector3(19, 2.2, 1.2), CERCO.darkened(0.2))
	cartel("PARQUE CARCAJADA", Vector3(0, 7.2, 33.7), 0, LUZ, 170)
	muro(Vector2(-24, 33), Vector2(24, 33), 0, 4.2, CERCO, [[16.8, 14.4, 0, 4.2, -1]])
	porton("entrada", Vector3(0, 0, 33), Vector3(14.4, 3.9, 0.5))
	# Tarima desde donde habla Carcajada
	bloque(Vector3(0, 0, 25), Vector3(7, 1.1, 5), Color(0.5, 0.2, 0.55))
	for p in [[-5, 48, 0.0], [5, 48, 0.0], [0, 43.6, 0.0], [-6.5, 39, 0.5], [6.5, 39, -0.5], [-9, 53, 0.3], [9, 53, -0.3]]:
		_carrito(Vector3(p[0], 0, p[1]), p[2])
	lampara(Vector3(0, 6, 47), LUZ, 18, 2.6)
	lampara(Vector3(-15, 5, 38), Color(1, 0.4, 0.6), 14, 2.2)
	cajas([Vector3(-18, 0, 50), Vector3(-19.3, 0, 50), Vector3(-18.6, 1.2, 50), Vector3(18, 0, 38), Vector3(19.4, 0, 38)])
	barriles([Vector3(20, 0, 52)])

# Carritos y vallas a media altura: agachado tapan entero, y parado se tira por arriba.
func _carrito(p: Vector3, giro := 0.0, color := ROJO) -> void:
	bloque(p, Vector3(3.0, 1.15, 0.9), color, giro)
	adorno(p + Vector3.UP * 0.75, Vector3(3.06, 0.3, 0.96), CREMA, false, Vector3(0, giro, 0))

func _puesto(x: float, z: float, color: Color, dir: float) -> void:
	bloque(Vector3(x, 0, z), Vector3(0.9, 1.1, 5.2), color)
	for s in [-2.5, 2.5]:
		bloque(Vector3(x + dir * 2.6, 0, z + s), Vector3(5.2, 2.9, 0.2), color.darkened(0.25))
	for k in 6: # techo a rayas
		adorno(Vector3(x + dir * 2.2, 3.1, z - 2.6 + k * 1.04), Vector3(6.2, 0.16, 1.04), color if k % 2 else CREMA, false, Vector3(0, 0, -0.12 * dir))
	for k in 4:
		adorno(Vector3(x + dir * 4.7, 0.9 + (k % 2) * 0.8, z - 1.6 + k * 1.05), Vector3(0.4, 0.5, 0.4), [LUZ, Color(0.4, 0.85, 1), ROJO, Color(0.5, 1, 0.5)][k], true)

func _kermes() -> void:
	for k in 3:
		_puesto(-15.5, 27 - k * 9.5, [ROJO, Color(0.2, 0.55, 0.7), Color(0.75, 0.55, 0.15)][k], -1.0)
		_puesto(15.5, 27 - k * 9.5, [Color(0.25, 0.6, 0.35), Color(0.6, 0.25, 0.6), ROJO][k], 1.0)
	# Calesita
	bloque(Vector3(0, 0, 12), Vector3(8, 0.5, 8), CREMA)
	bloque(Vector3(0, 0.5, 12), Vector3(1.4, 4.2, 1.4), ROJO)
	tronco(Vector3(0, 4.7, 12), 6.0, 0.4, 1.8, ROJO, LUZ, 10)
	for k in 6:
		var g := TAU * k / 6.0
		var p := Vector3(cos(g) * 3.2, 0.5, 12 + sin(g) * 3.2)
		adorno(p + Vector3.UP * 2.1, Vector3(0.1, 4.2, 0.1), LUZ)
		adorno(p + Vector3.UP * 1.1, Vector3(0.5, 0.6, 1.3), CREMA if k % 2 else Color(0.55, 0.35, 0.25), false, Vector3(0, -g, 0))
		adorno(p + Vector3(-sin(g), 1.6, cos(g)) * Vector3(-0.6, 1, -0.6), Vector3(0.3, 0.7, 0.4), CREMA if k % 2 else Color(0.55, 0.35, 0.25), false, Vector3(0, -g, 0))
	trampa(-10, 17, -5, 19.4, 0, 4.5, 1.6, 0.0)
	trampa(5, 17, 10, 19.4, 0, 4.5, 1.6, 2.2)
	trampa(-10, 4, -4, 6.4, 0, 4.5, 1.6, 1.1)
	trampa(4, 4, 10, 6.4, 0, 4.5, 1.6, 3.3)
	for p in [[-8.5, 23, 0.0], [8.5, 22.6, 0.0], [-3.6, 20.2, 0.3], [3.6, 20.2, -0.3], [-8, 11, 1.2], [8, 11, -1.2], [-3.5, 4.2, 0.0], [2.6, 5.4, 0.0]]:
		_carrito(Vector3(p[0], 0, p[1]), p[2], Color(0.2, 0.55, 0.7))
	lampara(Vector3(-8, 5.5, 22), LUZ, 17, 2.4)
	lampara(Vector3(9, 5.5, 8), Color(0.5, 0.7, 1), 17, 2.4)
	cajas([Vector3(-7, 0, 27), Vector3(8, 0, 26), Vector3(9.3, 0, 26), Vector3(-9, 0, 9), Vector3(11, 0, 1.6)])
	barriles([Vector3(-11, 0, 13), Vector3(11, 0, 13.5), Vector3(20, 0, 3)])
	fuegos([Vector3(-4, 0, 30), Vector3(4.5, 0, 29.6), Vector3(-19, 0, 2)])
	objetos.append_array([[Armas.SUBFUSIL, Vector3(0, 1.1, 25)], [Armas.BATE, Vector3(-18, 0, 27)], [Objetos.MUNICION, Vector3(18, 0, 17.5)], [Objetos.BOTIQUIN, Vector3(-18, 0, 8)], [Objetos.MUNICION, Vector3(-12, 0, 2)], [Armas.ESCOPETA, Vector3(18, 0, 8)]])

func _espejos() -> void:
	var pared := Color(0.36, 0.22, 0.5)
	muro(Vector2(-24, 0), Vector2(24, 0), 0, 5, pared, [[21.5, 5, 0, 3.2, -1]])
	porton("espejos", Vector3(0, 0, 0), Vector3(5, 3.2, 0.5))
	cartel("CASA DE LOS ESPEJOS", Vector3(0, 4.1, 0.35), 0, Color(0.6, 0.9, 1), 120)
	for x in [-1.0, 1.0]:
		bloque(Vector3(3.6 * x, 0, 0.6), Vector3(1.4, 4.4, 0.6), Color(0.95, 0.9, 0.85)) # payasos de la puerta
		adorno(Vector3(3.6 * x, 3.6, 0.95), Vector3(0.5, 0.5, 0.2), ROJO, true)
	muro(Vector2(-24, -26), Vector2(24, -26), 0, 5, pared, [[21.5, 5, 0, 3.4, -1]])
	porton("carpa", Vector3(0, 0, -26), Vector3(5, 3.4, 0.5))
	# Laberinto: paredes con espejos que se rompen
	for f in [[-6, [[2, 5], [12, 5], [30, 5], [41, 4]]], [-13, [[7, 5], [20, 6], [36, 5]]], [-20, [[2, 5], [14, 5], [28, 5], [41, 4]]]]:
		var huecos := []
		for h in f[1]:
			huecos.append([h[0], 2.6, 0, 3, -1])
			huecos.append([h[0] + 2.6, h[1] - 0.4, 0.3, 2.8, V])
		muro(Vector2(-24, f[0]), Vector2(24, f[0]), 0, 4, pared.lightened(0.1), huecos, 0.3)
	for f in [[-15, 0, -6], [9, 0, -6], [-5, -6, -13], [13, -6, -13], [-13, -13, -20], [4, -13, -20], [-6, -20, -26], [15, -20, -26]]:
		muro(Vector2(f[0], f[1]), Vector2(f[0], f[2]), 0, 4, pared, [[1.6, 2.6, 0.3, 2.8, V]] if int(f[0]) % 2 else [[2.0, 2.4, 0, 3, -1]], 0.3)
	for p in [[-19, -3, Color(0.5, 0.8, 1)], [2, -9.5, Color(1, 0.4, 0.8)], [19, -16, Color(0.5, 1, 0.7)], [-10, -23, Color(1, 0.7, 0.3)]]:
		lampara(Vector3(p[0], 3.6, p[1]), p[2], 15, 2.6)
	objetos.append_array([[Objetos.BOTIQUIN, Vector3(-21, 0, -9.5)], [Objetos.MUNICION, Vector3(21, 0, -3)], [Armas.RIFLE, Vector3(21, 0, -23)], [Objetos.MUNICION, Vector3(-21, 0, -23)], [Objetos.CHALECO, Vector3(0, 0, -23)]])
	barriles([Vector3(-22, 0, -16.5), Vector3(8, 0, -9.5)])

func _carpa() -> void:
	# Carpa de circo: pista en el medio y gradas a los costados
	for k in 10:
		adorno(Vector3(-21.6 + k * 4.8, 11.5 - absf(k - 4.5) * 1.1, -46), Vector3(4.8, 0.3, 40), ROJO if k % 2 else CREMA, false, Vector3(0, 0, signf(4.5 - k) * 0.22))
	for l in [-1.0, 1.0]:
		for k in 3:
			bloque(Vector3((22.4 - k * 1.8) * l, 0, -46), Vector3(1.8, 2.4 - k * 0.8, 34), [Color(0.5, 0.2, 0.25), Color(0.58, 0.24, 0.28), Color(0.66, 0.28, 0.3)][k])
		for z in [-33.0, -58.0]:
			bloque(Vector3(9 * l, 0, z), Vector3(1.1, 11, 1.1), CREMA)
			adorno(Vector3(9 * l, 5, z), Vector3(1.2, 1.0, 1.2), ROJO)
	for k in 24: # borde de la pista
		var g := TAU * k / 24.0
		adorno(Vector3(cos(g) * 13, 0.12, -45.5 + sin(g) * 13), Vector3(0.5, 0.24, 3.5), ROJO if k % 2 else CREMA, false, Vector3(0, -g, 0))
	adorno(Vector3(0, 0.02, -45.5), Vector3(24, 0.03, 24), Color(0.7, 0.55, 0.36))
	bloque(Vector3(0, 0, -62.5), Vector3(14, 2.0, 6), Color(0.5, 0.2, 0.55))
	rampa(Vector3(-9.5, 0, -62), Vector3(-6.6, 2.0, -62), 3, Color(0.6, 0.3, 0.6))
	cartel("¡LA GRAN FUNCIÓN!", Vector3(0, 5.6, -65.3), 0, LUZ, 170)
	trampa(-14, -52, -9, -47, 0, 6, 1.8, 0)
	trampa(9, -44, 14, -39, 0, 6, 1.8, 3)
	lampara(Vector3(0, 8, -45), LUZ, 24, 3.0)
	lampara(Vector3(-10, 6, -60), Color(1, 0.4, 0.5), 16, 2.4)
	lampara(Vector3(12, 6, -32), Color(0.6, 0.6, 1), 16, 2.2)
	cajas([Vector3(-13, 0, -31), Vector3(-14.3, 0, -31), Vector3(14, 0, -31), Vector3(14, 0, -58), Vector3(-13.6, 0, -58)])
	objetos.append_array([[Objetos.BOTIQUIN, Vector3(-15, 0, -34)], [Objetos.BOTIQUIN, Vector3(15, 0, -55)], [Objetos.MUNICION, Vector3(15, 0, -35)], [Objetos.MUNICION, Vector3(-15, 0, -56)], [Armas.LANZAGRANADAS, Vector3(0, 2.0, -62.5)], [Objetos.CHALECO, Vector3(5, 0, -29)]])
