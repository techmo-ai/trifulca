extends Mapa
# Campaña 11, "La última risa": la avenida, el palacio, el patio de armas y la carpa.
const LOSA := Color(0.52, 0.5, 0.5)
const MARMOL := Color(0.8, 0.77, 0.72)
const PIEDRA := Color(0.46, 0.44, 0.48)
const ROJO := Color(0.72, 0.13, 0.15)
const ORO := Color(0.92, 0.74, 0.25)
const VERDE := Color(0.3, 0.36, 0.22)
const VIOLETA := Color(0.5, 0.26, 0.68)
const CARPA := Vector3(0, 0, -112)

func armar() -> void:
	zona = Rect2(-40, -146, 80, 222)
	centro = Vector3(0, 0, -30)
	vista = Vector3(80, 46, 4)
	con_auto = false
	lejos = 150.0
	lado_zona = 60.0
	cielo = Color(0.3, 0.13, 0.2)
	ambiente = Color(1.0, 0.8, 0.82)
	fuerza_ambiente = 0.66
	sol_color = Color(1.0, 0.7, 0.5)
	sol_fuerza = 0.85
	sol_giro = Vector3(-34, 40, 0)
	apariciones = [Vector3(0, 0.1, 70), Vector3(-4, 0.1, 68), Vector3(4, 0.1, 68), Vector3(-8, 0.1, 0), Vector3(8, 0.1, 0), Vector3(0, 0.1, -92)]
	piso(-40, -146, 40, 76, 0, LOSA)
	for l in [-1.0, 1.0]:
		muro(Vector2(40 * l, -146), Vector2(40 * l, 76), 0, 7, PIEDRA)
	muro(Vector2(-40, 76), Vector2(40, 76), 0, 7, PIEDRA)
	muro(Vector2(-40, -146), Vector2(40, -146), 0, 7, PIEDRA)
	ciudad(140, -6, Color(0.16, 0.08, 0.13), Color(1.0, 0.7, 0.3))
	parapetos([[15.5, 54.5], [-7, 47], [-8.5, 54.5], [2.5, 53.5], [-17, 64], [9.5, 63.5], [18.5, 44], [23.5, -2.5], [-11, -11.5], [14, 12], [3.5, 5.5], [20.5, -12], [14, -9], [20.5, 12.5], [-12.5, -2.5]], PIEDRA.lightened(0.15))
	_avenida()
	_salon()
	_patio()
	_carpa()
	maquinas = [
		{"tipo": "torreta", "nombre": "torreta", "pos": Vector3(-16, 0, 36), "tam": Vector3(2.2, 2.2, 2.2), "vida": 230},
		{"tipo": "torreta", "nombre": "torreta", "pos": Vector3(16, 0, 36), "tam": Vector3(2.2, 2.2, 2.2), "vida": 230},
		{"tipo": "torreta", "nombre": "torreta", "pos": Vector3(0, 1.2, 44), "tam": Vector3(2.2, 2.2, 2.2), "vida": 230},
		{"tipo": "generador", "nombre": "generador", "pos": Vector3(-24, 0, -8), "tam": Vector3(3.4, 5, 3.4), "vida": 380, "tapada": true},
		{"tipo": "generador", "nombre": "generador", "pos": Vector3(24, 0, -8), "tam": Vector3(3.4, 5, 3.4), "vida": 380, "tapada": true},
		{"tipo": "torreta", "nombre": "cañón", "pos": CARPA + Vector3(-9, 0, -14), "tam": Vector3(2.4, 2.4, 2.4), "vida": 300, "tapada": true},
		{"tipo": "torreta", "nombre": "cañón", "pos": CARPA + Vector3(9, 0, -14), "tam": Vector3(2.4, 2.4, 2.4), "vida": 300, "tapada": true},
		{"tipo": "caja", "nombre": "La caja", "pos": CARPA + Vector3(0, 0, -17), "tam": Vector3(6, 10, 6), "vida": 1300, "tapada": true}]
	objetos = [[Armas.RIFLE, Vector3(-6, 0, 69)], [Armas.ESCOPETA, Vector3(6, 0, 69)], [Objetos.MUNICION, Vector3(-23, 0, 62)], [Objetos.BOTIQUIN, Vector3(23, 0, 62)], [Armas.BAZOOCA, Vector3(-26, 0, 48)], [Armas.LANZAGRANADAS, Vector3(26, 0, 48)], [Objetos.CHALECO, Vector3(0, 0, 36)],
		[Objetos.BOTIQUIN, Vector3(-34, 0, 20)], [Objetos.MUNICION, Vector3(34, 0, 20)], [Armas.LASER, Vector3(0, 0, 4)], [Armas.MOTOSIERRA, Vector3(-34, 0, -20)], [Objetos.MUNICION, Vector3(34, 0, -20)], [Objetos.BOTIQUIN, Vector3(7, 0, -22)],
		[Armas.GRAVEDAD, Vector3(0, 0, -34)], [Armas.BAZOOCA, Vector3(-33, 0, -40)], [Armas.BAZOOCA, Vector3(33, 0, -40)], [Objetos.MUNICION, Vector3(-33, 0, -66)], [Objetos.MUNICION, Vector3(33, 0, -66)], [Objetos.BOTIQUIN, Vector3(-14, 0, -74)], [Objetos.BOTIQUIN, Vector3(14, 0, -74)], [Armas.MINIGUN, Vector3(0, 0, -74)], [Objetos.CHALECO, Vector3(24, 0, -34)],
		[Objetos.CHALECO, CARPA + Vector3(0, 0, 21)], [Armas.LASER, CARPA + Vector3(-20, 0, 6)], [Armas.BAZOOCA, CARPA + Vector3(20, 0, 6)], [Objetos.MUNICION, CARPA + Vector3(-14, 0, 16)], [Objetos.MUNICION, CARPA + Vector3(14, 0, 16)], [Objetos.BOTIQUIN, CARPA + Vector3(-20, 0, -8)], [Objetos.BOTIQUIN, CARPA + Vector3(20, 0, -8)], [Armas.MINIGUN, CARPA + Vector3(0, 0, 14)]]

func _bandera(p: Vector3, giro := 0.0) -> void:
	adorno(p, Vector3(2.4, 5.0, 0.12), ROJO, false, Vector3(0, giro, 0))
	adorno(p + Vector3(0, 0.4, 0), Vector3(1.3, 1.3, 0.2), ORO, false, Vector3(0, giro, 0))
	adorno(p + Vector3(0, 0.4, 0), Vector3(0.7, 0.7, 0.26), VERDE, false, Vector3(0, giro, 0))

func _avenida() -> void:
	adorno(Vector3(0, 0.03, 52), Vector3(16, 0.04, 46), Color(0.3, 0.28, 0.32))
	tronco(Vector3(0, 0, 44), 4.4, 4.0, 1.2, MARMOL, MARMOL.lightened(0.1), 10) # pedestal con la torreta
	for l in [-1.0, 1.0]:
		bloque(Vector3(33 * l, 0, 66), Vector3(12, 9, 14), Color(0.42, 0.34, 0.38))
		bloque(Vector3(33 * l, 0, 34), Vector3(12, 11, 12), Color(0.38, 0.32, 0.4))
		for k in 6:
			adorno(Vector3(26.95 * l, 2.6 + 2.6 * (k / 3), 62 + 3.4 * (k % 3)), Vector3(0.1, 1.2, 1.4), Color(1.0, 0.85, 0.5), true)
		for z in [58, 50, 34]:
			bloque(Vector3(11 * l, 0, z), Vector3(4.0, 1.3, 1.0), PIEDRA.lightened(0.1), 0.12 * l)
		for z in [64, 40]:
			_bandera(Vector3(26.9 * l, 5.4 if z > 50 else 7.0, z), PI * 0.5)
		bloque(Vector3(7 * l, 0, 30), Vector3(1.0, 3.0, 1.0), ORO)
	# Fachada
	muro(Vector2(-40, 26), Vector2(40, 26), 0, 11, MARMOL, [[8, 3, 2.0, 6.0, T.VIDRIO], [18, 3, 2.0, 6.0, T.VIDRIO], [35, 10, 0, 6, -1], [59, 3, 2.0, 6.0, T.VIDRIO], [69, 3, 2.0, 6.0, T.VIDRIO]])
	porton("palacio", Vector3(0, 0, 26), Vector3(10, 5.8, 0.6), ORO)
	for x in [-31, -24, -13, -7, 7, 13, 24, 31]:
		tronco(Vector3(x, 0, 28), 1.0, 0.8, 10.0, MARMOL.lightened(0.12), MARMOL, 8)
	bloque(Vector3(0, 11, 27), Vector3(66, 1.6, 5), MARMOL.darkened(0.08))
	cartel("ORDEN. SILENCIO. HIERRO.", Vector3(0, 11.8, 29.6), 0, ROJO, 220)
	cajas([Vector3(-20, 0, 56), Vector3(-21.3, 0, 56), Vector3(20, 0, 55), Vector3(-5, 0, 60)])
	barriles([Vector3(-12, 0, 44), Vector3(13, 0, 46), Vector3(22, 0, 40)])
	lampara(Vector3(0, 7, 58), Color(1, 0.75, 0.5), 22, 2.0)

func _salon() -> void:
	adorno(Vector3(0, 0.03, 0), Vector3(79, 0.04, 51), Color(0.36, 0.3, 0.34))
	adorno(Vector3(0, 0.06, 0), Vector3(8, 0.03, 51), ROJO)
	for l in [-1.0, 1.0]:
		for z in [18, 6, -6, -18]:
			tronco(Vector3(11 * l, 0, z), 1.1, 0.9, 9.0, MARMOL, MARMOL, 8)
			_bandera(Vector3(39.3 * l, 4.6, z), PI * 0.5)
		bloque(Vector3(22 * l, 0, 10), Vector3(9, 1.0, 1.6), Color(0.4, 0.26, 0.2)) # mesas con mapas
		bloque(Vector3(20 * l, 0, -18), Vector3(1.4, 1.4, 5), PIEDRA)
		bloque(Vector3(30 * l, 0, -1), Vector3(1.4, 1.4, 5), PIEDRA)
		lampara(Vector3(22 * l, 7, 2), Color(1, 0.85, 0.6), 24, 2.2)
	# El General en persona, de bronce y con la cabeza un poco grande
	for q in [[1.6, 2.6, 1.6, 0.0], [1.1, 2.0, 0.8, 2.6], [1.3, 1.3, 1.2, 4.6]]:
		bloque(Vector3(-6 + 0.0, q[3], -20), Vector3(q[0], q[1], q[2]), ORO.darkened(0.25))
	adorno(Vector3(-6, 5.9, -20), Vector3(1.9, 0.25, 1.8), VERDE)
	muro(Vector2(-40, -26), Vector2(40, -26), 0, 11, MARMOL, [[35, 10, 0, 7, -1]])
	porton("patio", Vector3(0, 0, -26), Vector3(10, 6.8, 0.6), ORO)
	cajas([Vector3(16, 0, 20), Vector3(-17, 0, -22)])

func _patio() -> void:
	adorno(Vector3(0, 0.03, -53), Vector3(60, 0.04, 44), Color(0.44, 0.4, 0.4))
	for p in [[-20, -46], [20, -46], [-20, -64], [20, -64]]:
		tronco(Vector3(p[0], 0, p[1]), 2.0, 1.7, 5.0, PIEDRA, MARMOL, 8)
		adorno(Vector3(p[0], 5.4, p[1]), Vector3(1.4, 0.9, 1.4), Color(1.0, 0.55, 0.2), true)
	for l in [-1.0, 1.0]:
		bloque(Vector3(33 * l, 0, -53), Vector3(5, 2.2, 10), VERDE)
		_bandera(Vector3(39.3 * l, 4.2, -40), PI * 0.5)
		_bandera(Vector3(39.3 * l, 4.2, -66), PI * 0.5)
	lampara(Vector3(0, 8, -52), Color(1, 0.7, 0.5), 28, 2.2)
	muro(Vector2(-40, -80), Vector2(40, -80), 0, 9, VIOLETA.darkened(0.2), [[35, 10, 0, 7, -1]])
	porton("carpa", Vector3(0, 0, -80), Vector3(10, 6.8, 0.6), Color(1.0, 0.82, 0.25))
	cartel("LA ÚLTIMA FUNCIÓN", Vector3(0, 8.0, -79.6), 0, Color(1.0, 0.85, 0.3), 190)

func _carpa() -> void:
	tronco(CARPA + Vector3(0, -0.96, 0), 27.0, 27.0, 1.0, VIOLETA, Color(0.85, 0.7, 0.45), 24)
	for k in 24: # lonas de colores y tribunas
		var g := TAU * (k + 0.5) / 24.0
		var d := Vector3(cos(g), 0, sin(g))
		if d.z > 0.95: # por acá se entra
			continue
		bloque(CARPA + d * 29.5, Vector3(3.0, 1.6, 8.0), VIOLETA.darkened(0.25), -g)
		adorno(CARPA + d * 32.6 + Vector3.UP * 4.2, Vector3(0.3, 8.4, 8.8), ROJO if k % 2 else Color(0.95, 0.9, 0.82), false, Vector3(0, -g, 0))
		adorno(CARPA + d * 21.0 + Vector3.UP * 12.4, Vector3(25.0, 0.25, 4.6), ROJO if k % 2 else Color(0.95, 0.9, 0.82), false, Vector3(0, -g, -0.38))
		if k % 2 == 0: # público de cartón
			for n in 2:
				adorno(CARPA + d * (28.6 + 1.6 * n) + Vector3(d.z, 0, -d.x) * (1.6 - 3.2 * n) + Vector3.UP * 2.3, Vector3(0.2, 1.5, 1.1), [Color(0.9, 0.7, 0.3), Color(0.4, 0.7, 0.8), Color(0.8, 0.4, 0.5)][(k + n) % 3], false, Vector3(0, -g, 0))
	for k in 12:
		var g := TAU * k / 12.0
		adorno(CARPA + Vector3(cos(g) * 26.0, 0.12, sin(g) * 26.0), Vector3(0.7, 0.25, 0.7), Color(1.0, 0.85, 0.35), true)
	for p in [Vector3(-13, 0, 4), Vector3(13, 0, 4), Vector3(-7, 0, -5), Vector3(7, 0, -5)]:
		tronco(CARPA + p, 1.7, 1.3, 1.3, [ROJO, Color(0.25, 0.55, 0.8)][int(absf(p.x)) % 2], ORO, 8)
	for l in [-1.0, 1.0]:
		lampara(CARPA + Vector3(12 * l, 9, 0), Color(1, 0.8, 0.9), 28, 2.4)
	barriles([CARPA + Vector3(-22, 0, 10), CARPA + Vector3(22, 0, 11)])
