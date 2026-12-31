extends Mapa
# Campaña 10, "Visita de arriba": un observatorio en el desierto, de noche, con tres antenas y demasiado cielo.
const ARENA := Color(0.42, 0.38, 0.5)
const LOSA := Color(0.4, 0.42, 0.52)
const PARED := Color(0.62, 0.64, 0.74)
const HIERRO := Color(0.3, 0.32, 0.42)
const ROCA := Color(0.34, 0.28, 0.4)
const LUZ := Color(0.4, 1.0, 0.85)
const ANTENAS := [Vector3(-26, 0, 10), Vector3(26, 0, 2), Vector3(0, 0, -24)]

func armar() -> void:
	zona = Rect2(-84, -100, 168, 180)
	vista = Vector3(84, 48, 4)
	con_auto = false
	misiles_heli = true
	paso_rutas = 2.5
	lejos = 230.0
	lado_zona = 85.0
	baldosa = 20.0
	cielo = Color(0.07, 0.06, 0.16)
	ambiente = Color(0.66, 0.68, 1.0)
	fuerza_ambiente = 0.8
	sol_color = Color(0.7, 0.8, 1.0)
	sol_fuerza = 0.6
	sol_giro = Vector3(-50, -30, 0)
	apariciones = [Vector3(0, 0.1, 71), Vector3(-4, 0.1, 69), Vector3(4, 0.1, 69), Vector3(-7, 0.1, 15), Vector3(5, 0.1, 15), Vector3(0, 0.1, -50)]
	piso(-92, -108, 92, 88, 0, ARENA, [], 1.0)
	adorno(Vector3(0, 0.03, 54), Vector3(9, 0.04, 50), Color(0.24, 0.24, 0.32))
	adorno(Vector3(0, 0.03, -2), Vector3(76, 0.04, 62), LOSA)
	parapetos([[-6, 58], [-6, 43], [3.5, 56.5], [11, 58.5], [7, 40], [-5, -12], [11, -18.5], [-5, -24.5], [5.5, -11.5], [-7.5, -42.5], [15.5, -47.5], [-7.5, -52], [9, -50.5]], HIERRO.lightened(0.1))
	_campo()
	_base()
	poner_cupula(Vector3(0, -40, -10), 120.0)
	var A := Auto.Clase
	vehiculos = [[A.HELICOPTERO, Vector3(-14, 0.35, -2), 0.0], [A.HELICOPTERO, Vector3(14, 0.35, 14), 0.0],
		[A.PLATILLO, Vector3(-60, 130, 0), 0.0], [A.PLATILLO, Vector3(0, 130, 0), 0.0], [A.PLATILLO, Vector3(60, 130, 0), 0.0], [A.MADRE, Vector3(0, 170, -60), 0.0],
		[A.COHETE, Vector3(-8.5, 0.1, 55), 0.0], [A.COHETE, Vector3(9, 0.1, 51.5), 0.0], [A.COHETE, Vector3(-11, 0.1, -22.5), 0.0]]
	maquinas = []
	for k in 3:
		maquinas.append({"tipo": "nucleo", "nombre": "núcleo", "pos": Vector3(0, -1.0, 0), "tam": Vector3(1.9, 1.7, 1.9), "vida": 260, "en": 2 + k, "tapada": true})
	for k in 4:
		var g := PI * 0.25 + PI * 0.5 * k
		maquinas.append({"tipo": "nucleo", "nombre": "escudo", "pos": Vector3(cos(g) * 9.5, -2.4, sin(g) * 9.5), "tam": Vector3(3.2, 2.9, 3.2), "vida": 330, "en": 5, "tapada": true})
	maquinas.append({"tipo": "nucleo", "nombre": "inhibidor", "pos": Vector3(0, -4.0, 0), "tam": Vector3(5.0, 4.2, 5.0), "vida": 700, "en": 5, "tapada": true})
	objetos = [[Armas.RIFLE, Vector3(-5, 0, 68)], [Armas.ESCOPETA, Vector3(5, 0, 68)], [Objetos.MUNICION, Vector3(-15, 0, 56)], [Objetos.BOTIQUIN, Vector3(14, 0, 50)], [Armas.HACHA, Vector3(0, 0, 42)],
		[Armas.LASER, Vector3(-9, 0, 20)], [Objetos.CHALECO, Vector3(9, 0, 22)], [Objetos.MUNICION, Vector3(-32, 0, 16)], [Objetos.MUNICION, Vector3(32, 0, 8)], [Objetos.BOTIQUIN, Vector3(-20, 0, -10)], [Objetos.BOTIQUIN, Vector3(22, 0, -14)], [Armas.MINIGUN, Vector3(0, 0, 4)],
		[Armas.BAZOOCA, Vector3(-17, 0, -26)], [Armas.BAZOOCA, Vector3(33, 0, -20)], [Armas.BAZOOCA, Vector3(0, 0, -32)], [Objetos.MUNICION, Vector3(-9, 0, -34)], [Objetos.MUNICION, Vector3(9, 0, -34)],
		[Armas.LASER, Vector3(-14, 0, -56)], [Armas.MINIGUN, Vector3(14, 0, -56)], [Objetos.BOTIQUIN, Vector3(-20, 0, -72)], [Objetos.BOTIQUIN, Vector3(20, 0, -72)], [Objetos.MUNICION, Vector3(0, 0, -80)], [Objetos.CHALECO, Vector3(0, 0, -48)]]

func _campo() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 21
	for k in 34: # sierras alrededor
		var g := TAU * k / 34.0
		tronco(Vector3(clampf(cos(g) * 130, -90, 90), 0, clampf(sin(g) * 138, -98, 98) - 10), r.randf_range(11, 14), r.randf_range(3, 7), r.randf_range(9, 20), ROCA.lerp(ARENA, r.randf() * 0.4), ARENA, 7, r.randf() * 3)
	for p in [[-14, 62], [16, 60], [-26, 52], [28, 48], [-30, 68], [-9, 47], [34, 66], [-22, -44], [24, -46], [-12, -66], [13, -68], [-34, -62], [36, -60]]:
		tronco(Vector3(p[0], 0, p[1]), r.randf_range(1.6, 2.6), 1.2, r.randf_range(1.6, 2.6), ROCA, ROCA.lightened(0.15), 6, r.randf() * 3)
	# Platillo estrellado al lado de la ruta
	for q in [[2.9, 0.3], [2.3, 0.6], [1.2, 0.95]]:
		tronco(Vector3(15, q[1] - 0.3, 41), q[0] * 1.5, q[0] * 1.25, 0.5, Color(0.72, 0.75, 0.86), Color(0.72, 0.75, 0.86), 12)
	for k in 6:
		var g := TAU * k / 6.0
		adorno(Vector3(15 + cos(g) * 3.4, 0.95, 41 + sin(g) * 3.4), Vector3(0.5, 0.25, 0.5), LUZ, true)
	adorno(Vector3(15, 0.02, 52), Vector3(5, 0.03, 20), ROCA.darkened(0.3), false, Vector3(0, 0.15, 0)) # el surco
	lampara(Vector3(15, 3, 41), LUZ, 16, 2.6)
	for k in 60: # estrellas
		var g := r.randf() * TAU
		var alto := r.randf_range(0.25, 1.2)
		adorno(Vector3(cos(g) * cos(alto), sin(alto), sin(g) * cos(alto)) * 190.0, Vector3.ONE * r.randf_range(0.5, 1.1), Color(0.9, 0.92, 1.0), true)

func _antena(p: Vector3) -> void:
	tronco(p, 1.9, 1.5, 1.0, HIERRO, HIERRO.lightened(0.15), 8)
	bloque(p + Vector3.UP, Vector3(0.6, 6.0, 0.6), PARED)
	for k in 7:
		var a := k * PI / 6.0
		adorno(p + Vector3(cos(a) * 2.4, 7.6 + sin(a) * 1.4, -0.5), Vector3(1.6, 1.3, 0.2), PARED.lightened(0.1), false, Vector3(-0.3, 0, a - PI * 0.5))
	adorno(p + Vector3(0, 7.8, -0.3), Vector3(3.8, 2.4, 0.2), PARED, false, Vector3(-0.3, 0, 0))
	adorno(p + Vector3(0, 8.0, -1.8), Vector3(0.3, 0.3, 0.3), Color(1.0, 0.3, 0.3), true)
	bloque(p + Vector3(0, 0, 2.6), Vector3(1.8, 1.1, 0.8), HIERRO)
	adorno(p + Vector3(0, 1.2, 2.6), Vector3(1.5, 0.12, 0.6), LUZ, true)
	adorno(p + Vector3(0, 0.05, 0), Vector3(9, 0.03, 9), Color(0.3, 0.7, 0.7))

func _base() -> void:
	muro(Vector2(-40, 30), Vector2(40, 30), 0, 4.0, HIERRO, [[35, 10, 0, 4, -1]])
	porton("base", Vector3(0, 0, 30), Vector3(10, 3.8, 0.5), Color(0.85, 0.7, 0.25))
	for l in [-1.0, 1.0]:
		muro(Vector2(40 * l, -34), Vector2(40 * l, 30), 0, 4.0, HIERRO, [[26, 12, 0, 4, -1]])
		muro(Vector2(40 * l, 30), Vector2(74 * l, 30), 0, 4.0, HIERRO)
	cartel("OBSERVATORIO DEL SUR", Vector3(0, 4.6, 30.3), 0, Color(0.9, 0.95, 1.0), 130)
	for p in ANTENAS:
		_antena(p)
	# Cúpula del telescopio
	tronco(Vector3(-28, 0, -18), 8.0, 8.0, 4.0, PARED, PARED, 14)
	tronco(Vector3(-28, 4, -18), 7.6, 5.6, 3.2, PARED.lightened(0.15), PARED, 14)
	tronco(Vector3(-28, 7.2, -18), 5.6, 1.6, 1.8, PARED.lightened(0.15), PARED, 14)
	adorno(Vector3(-25, 8.0, -14.5), Vector3(1.6, 1.6, 7.0), HIERRO, false, Vector3(-0.7, 0.6, 0))
	# Laboratorio
	bloque(Vector3(27, 0, 21), Vector3(14, 4.0, 8), PARED)
	adorno(Vector3(27, 2.4, 16.9), Vector3(11, 1.0, 0.1), Color(1.0, 0.9, 0.6), true)
	bloque(Vector3(-30, 0, 24), Vector3(10, 3.4, 6), PARED.darkened(0.15))
	for p in [Vector3(-14, 0, -2), Vector3(14, 0, 14)]: # helipuertos
		tronco(p, 5.4, 5.0, 0.3, HIERRO, HIERRO.lightened(0.2), 12)
		for a in [0.0, PI * 0.5]:
			adorno(p + Vector3.UP * 0.32, Vector3(0.5, 0.02, 4.5), Color(1.0, 0.85, 0.3), false, Vector3(0, a, 0))
	for p in [[-8, 11, 0.0], [8, -8, 0.0], [20, -8, 0.6], [-36, -4, 0.0], [34, -28, 0.0], [-14, 24, 0.0], [4, 22, 0.3]]:
		bloque(Vector3(p[0], 0, p[1]), Vector3(3.2, 1.3, 1.1), HIERRO.lightened(0.1), p[2])
	cajas([Vector3(-20, 0, 21), Vector3(-21.3, 0, 21), Vector3(18, 0, 24), Vector3(6, 0, 27), Vector3(36, 0, -10), Vector3(-9, 0, -20)])
	barriles([Vector3(-36, 0, 4), Vector3(36, 0, 13), Vector3(10, 0, -26), Vector3(-6, 0, 27)])
	for p in [[0, 26], [-20, -8], [20, -4], [0, -16]]:
		lampara(Vector3(p[0], 6, p[1]), Color(0.75, 0.85, 1.0), 20, 2.2)
