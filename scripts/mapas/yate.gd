extends Mapa
# Campaña 8, "Mar adentro": el muelle, el mar y "La Carcajada de los Mares", un barco enorme.
const AGUA_FONDO := -7.0
const TABLA := Color(0.6, 0.42, 0.27)
const CASCO := Color(0.16, 0.18, 0.3)
const BLANCO := Color(0.92, 0.92, 0.95)
const ORO := Color(0.92, 0.74, 0.25)
const ROJO := Color(0.75, 0.16, 0.18)
const ALTO := 4.0 # cubierta

func armar() -> void:
	zona = Rect2(-110, -125, 220, 250)
	centro = Vector3(0, 0, -20)
	vista = Vector3(70, 34, 0)
	lado_zona = 80.0
	baldosa = 14.0
	lejos = 260.0
	con_auto = false
	paso_rutas = 2.0
	bots_manejan = true
	limite_mar = 122.0
	cielo = Color(0.95, 0.6, 0.42)
	ambiente = Color(0.86, 0.74, 0.82)
	fuerza_ambiente = 0.7
	sol_color = Color(1.0, 0.75, 0.5)
	sol_fuerza = 0.9
	sol_giro = Vector3(-26, 60, 0)
	piso(-190, -190, 190, 190, AGUA_FONDO, Color(0.2, 0.34, 0.45), [], 1.0)
	agua(-200, -200, 200, 200, 0.0, AGUA_FONDO - 1.0, [[Vector3(0, 0, 100), 20.0]], 9.0, Color(0.1, 0.32, 0.5), Color(0.6, 0.62, 0.7))
	parapetos([[-8, 97], [2.5, 100.5], [3.5, 92.5], [-3.5, 102.5]], Color(0.5, 0.36, 0.24), 1.2)
	_puerto()
	_barco()
	for k in 26:
		var g := TAU * k / 26.0
		var p := Vector3(cos(g), 0, sin(g)) * limite_mar
		adorno(p + Vector3.UP * 0.5, Vector3(1.1, 1.3, 1.1), ROJO if k % 2 else BLANCO)
	var L := Auto.Clase
	vehiculos = [[L.LANCHA, Vector3(-7, 0, 66), 0.0], [L.LANCHA, Vector3(7, 0, 66), 0.0], [L.MOTO_AGUA, Vector3(-14, 0, 72), 0.0], [L.MOTO_AGUA, Vector3(14, 0, 72), 0.0],
		[L.LANCHA, Vector3(-60, 0, -20), PI], [L.LANCHA, Vector3(60, 0, -20), PI], [L.LANCHA, Vector3(0, 0, -110), PI], [L.HALCON, Vector3(0, 130, -40), 0.0]]
	maquinas = [
		{"tipo": "torreta", "nombre": "torreta", "pos": Vector3(-6.6, ALTO, 0.0), "tam": Vector3(1.8, 1.8, 1.8), "vida": 190},
		{"tipo": "torreta", "nombre": "torreta", "pos": Vector3(6.6, ALTO, 0.0), "tam": Vector3(1.8, 1.8, 1.8), "vida": 190},
		{"tipo": "motor", "nombre": "motor", "pos": Vector3(-5.4, ALTO, -40), "tam": Vector3(2.6, 2.2, 3.4), "vida": 300, "tapada": true},
		{"tipo": "motor", "nombre": "motor", "pos": Vector3(5.4, ALTO, -40), "tam": Vector3(2.6, 2.2, 3.4), "vida": 300, "tapada": true},
		{"tipo": "turbina", "nombre": "turbina", "pos": Vector3(-1.55, 0.7, 0.2), "tam": Vector3(1.3, 1.3, 3.4), "vida": 420, "en": 7, "tapada": true},
		{"tipo": "turbina", "nombre": "turbina", "pos": Vector3(1.55, 0.7, 0.2), "tam": Vector3(1.3, 1.3, 3.4), "vida": 420, "en": 7, "tapada": true}]
	apariciones = [Vector3(0, 1.3, 98), Vector3(-4, 1.3, 96), Vector3(4, 1.3, 96), Vector3(0, ALTO + 0.1, -10), Vector3(0, ALTO + 0.1, -60)]
	objetos = [[Armas.RIFLE, Vector3(-6, 1.3, 100)], [Objetos.MUNICION, Vector3(6, 1.3, 100)], [Objetos.BOTIQUIN, Vector3(-9, 1.3, 92)], [Armas.SUBFUSIL, Vector3(9, 1.3, 92)], [Objetos.CHALECO, Vector3(0, 0.9, 72)],
		[Objetos.BOTIQUIN, Vector3(-5, ALTO, -3)], [Objetos.MUNICION, Vector3(5, ALTO, -3)], [Armas.ESCOPETA, Vector3(0, ALTO, -14)], [Objetos.BOTIQUIN, Vector3(7, ALTO, -26)], [Armas.MINIGUN, Vector3(-7, ALTO, -26)],
		[Objetos.MUNICION, Vector3(0, ALTO, -34)], [Objetos.CHALECO, Vector3(0, ALTO, -43)],
		[Armas.BAZOOCA, Vector3(-6.6, ALTO, -53)], [Armas.BAZOOCA, Vector3(6.6, ALTO, -53)], [Objetos.MUNICION, Vector3(-6.6, ALTO, -68)], [Objetos.MUNICION, Vector3(6.6, ALTO, -68)], [Objetos.BOTIQUIN, Vector3(0, ALTO, -80)], [Objetos.BOTIQUIN, Vector3(0, ALTO, -50)], [Armas.MINIGUN, Vector3(0, ALTO, -77)]]

func _puerto() -> void:
	tronco(Vector3(0, AGUA_FONDO, 100), 34.0, 24.0, 5.0, Color(0.6, 0.5, 0.36), Color(0.6, 0.5, 0.36), 12)
	tronco(Vector3(0, -2.0, 100), 24.0, 19.0, 3.2, Color(0.78, 0.68, 0.48), Color(0.5, 0.52, 0.46), 12)
	bloque(Vector3(0, 0.4, 76), Vector3(5, 0.35, 24), TABLA)
	bloque(Vector3(0, 0.4, 66.5), Vector3(9, 0.35, 5), TABLA)
	rampa(Vector3(0, 0.74, 84), Vector3(0, 1.2, 87), 5, TABLA)
	for z in [65, 70, 76, 82]:
		for x in [-2.6, 2.6]:
			bloque(Vector3(x, AGUA_FONDO, z), Vector3(0.45, 8.6, 0.45), TABLA.darkened(0.3))
	bloque(Vector3(-12, 1.2, 104), Vector3(8, 3.6, 6), Color(0.5, 0.36, 0.3))
	bloque(Vector3(-12, 4.8, 104), Vector3(9, 0.4, 7), Color(0.35, 0.24, 0.22))
	bloque(Vector3(12, 1.2, 105), Vector3(7, 2.6, 4), Color(0.3, 0.5, 0.6))
	bloque(Vector3(12, 3.8, 105), Vector3(6, 2.6, 4), Color(0.75, 0.35, 0.25))
	cartel("PUERTO VIEJO", Vector3(-12, 3.6, 100.9), PI, BLANCO, 120)
	cajas([Vector3(-6, 1.2, 93), Vector3(-7.3, 1.2, 93), Vector3(-6.6, 2.4, 93), Vector3(7, 1.2, 97), Vector3(3, 1.2, 104)])
	barriles([Vector3(8.6, 1.2, 97), Vector3(-3, 1.2, 105)])
	lampara(Vector3(0, 5.0, 92), Color(1, 0.8, 0.5), 18, 2.4)

func _barco() -> void:
	# Casco. La popa es baja, para subir desde una lancha
	bloque(Vector3(0, AGUA_FONDO, -36), Vector3(18, ALTO - AGUA_FONDO, 78), CASCO) # z 3 a -75
	for k in 3: # proa en punta
		var a := 14.5 - 4.5 * k
		bloque(Vector3(0, AGUA_FONDO, -77.0 - 4.0 * k), Vector3(a, ALTO - AGUA_FONDO, 4.0), CASCO)
	bloque(Vector3(0, AGUA_FONDO, 10), Vector3(16, 0.6 - AGUA_FONDO, 14), CASCO)
	rampa(Vector3(0, 0.6, 13.0), Vector3(0, ALTO, 2.6), 6, TABLA)
	adorno(Vector3(0, 0.62, 10), Vector3(15.6, 0.05, 13.6), TABLA)
	adorno(Vector3(0, ALTO + 0.02, -36), Vector3(17.4, 0.05, 77.6), TABLA.lightened(0.1))
	for k in 3:
		adorno(Vector3(0, ALTO + 0.02, -77.0 - 4.0 * k), Vector3(13.9 - 4.5 * k, 0.05, 4.0), TABLA.lightened(0.1))
	for s in [-1.0, 1.0]:
		adorno(Vector3(9.02 * s, 2.6, -36), Vector3(0.06, 0.7, 78), ORO)
		adorno(Vector3(9.02 * s, -0.1, -36), Vector3(0.06, 0.9, 78), ROJO)
		for k in 12: # ojos de buey
			adorno(Vector3(9.03 * s, 1.3, -4 - 6 * k), Vector3(0.08, 0.8, 0.8), Color(1.0, 0.9, 0.55), true)
		baranda(Vector3(8.8 * s, ALTO, 2.6), Vector3(8.8 * s, ALTO, -75), ORO)
		baranda(Vector3(8.8 * s, ALTO, 2.8), Vector3(3.4 * s, ALTO, 2.8), ORO)
		escalera(Vector3(9.6 * s, -1.0, -14), 5.2, Vector3(-s, 0, 0), ORO)
		escalera(Vector3(9.6 * s, -1.0, -62), 5.2, Vector3(-s, 0, 0), ORO)
	cartel("LA CARCAJADA DE LOS MARES", Vector3(9.12, 3.3, -36), PI * 0.5, BLANCO, 190)
	cartel("LA CARCAJADA DE LOS MARES", Vector3(-9.12, 3.3, -36), -PI * 0.5, BLANCO, 190)
	# Cubierta de fiesta: pileta, barras y reposeras
	for q in [[Vector3(0, ALTO, -17.6), Vector3(8, 0.6, 0.5)], [Vector3(0, ALTO, -24.4), Vector3(8, 0.6, 0.5)], [Vector3(-3.9, ALTO, -21), Vector3(0.5, 0.6, 6.4)], [Vector3(3.9, ALTO, -21), Vector3(0.5, 0.6, 6.4)]]:
		bloque(q[0], q[1], BLANCO)
	adorno(Vector3(0, ALTO + 0.3, -21), Vector3(7.4, 0.3, 6.4), Color(0.3, 0.85, 0.95), true)
	for s in [-1.0, 1.0]:
		bloque(Vector3(6.6 * s, ALTO, -10), Vector3(1.0, 1.2, 5), ROJO)
		adorno(Vector3(6.6 * s, ALTO + 1.25, -10), Vector3(1.3, 0.12, 5.3), ORO)
		for k in 3:
			bloque(Vector3(6.4 * s, ALTO, -17 - 3 * k), Vector3(1.8, 0.4, 0.8), Color(0.95, 0.9, 0.6))
	bloque(Vector3(0, ALTO, -7), Vector3(4, 1.0, 1.2), BLANCO)
	# Castillo: salón con los motores a los costados
	muro(Vector2(-9, -30), Vector2(9, -30), ALTO, 4.4, BLANCO, [[1, 2.4, 1.0, 2.6, T.VIDRIO], [6.5, 5, 0, 3.4, -1], [14.6, 2.4, 1.0, 2.6, T.VIDRIO]], 0.4)
	porton("salon", Vector3(0, ALTO, -30), Vector3(5, 3.3, 0.5), ROJO)
	muro(Vector2(-9, -47), Vector2(9, -47), ALTO, 4.4, BLANCO, [[6.5, 5, 0, 3.4, -1]], 0.4)
	porton("proa", Vector3(0, ALTO, -47), Vector3(5, 3.3, 0.5), ROJO)
	for s in [-1.0, 1.0]:
		muro(Vector2(8.7 * s, -47), Vector2(8.7 * s, -30), ALTO, 4.4, BLANCO, [[2, 3.4, 1.0, 2.6, T.VIDRIO], [11, 3.4, 1.0, 2.6, T.VIDRIO]], 0.3)
		bloque(Vector3(2.6 * s, ALTO, -35), Vector3(1.6, 0.9, 1.6), Color(0.2, 0.5, 0.3)) # mesas de juego
		for k in 3:
			adorno(Vector3(9.6 * s, ALTO + 5.6 + 0.0 * k, -33 - 5 * k), Vector3(0.1, 1.0, 2.6), Color(1.0, 0.85, 0.4), true)
	bloque(Vector3(0, ALTO + 4.4, -38.5), Vector3(18.4, 0.3, 17.6), BLANCO.darkened(0.1))
	bloque(Vector3(0, ALTO + 4.7, -38.5), Vector3(11, 3.2, 9), BLANCO)
	adorno(Vector3(0, ALTO + 6.6, -38.5), Vector3(11.1, 1.0, 9.1), Color(0.2, 0.3, 0.4))
	for x in [-2.6, 2.6]:
		bloque(Vector3(x, ALTO + 7.9, -37), Vector3(1.8, 4.2, 2.6), ROJO)
		adorno(Vector3(x, ALTO + 11.2, -37), Vector3(1.86, 0.7, 2.66), ORO)
	adorno(Vector3(0, ALTO + 0.04, -38.5), Vector3(4, 0.03, 16), Color(0.7, 0.12, 0.2))
	lampara(Vector3(0, ALTO + 3.8, -38.5), Color(1, 0.8, 0.5), 15, 3.0)
	lampara(Vector3(0, ALTO + 5, -14), Color(1, 0.8, 0.6), 18, 2.2)
	# Proa: helipuerto y contenedores para cubrirse
	for a in [0.0, PI * 0.5]:
		adorno(Vector3(0, ALTO + 0.05, -63), Vector3(0.6, 0.02, 6), ORO, false, Vector3(0, a, 0))
	for p in [[-5.6, -57.5, 0.0], [5.6, -57.5, 0.0], [-5.6, -71, 0.0], [5.6, -71, 0.0]]:
		bloque(Vector3(p[0], ALTO, p[1]), Vector3(2.4, 2.5, 3.6), [Color(0.7, 0.35, 0.2), Color(0.25, 0.5, 0.6)][int(p[1]) % 2])
	cajas([Vector3(-7, ALTO, -50), Vector3(7, ALTO, -50), Vector3(2, ALTO, -27), Vector3(-2, ALTO, -27)])
	barriles([Vector3(7.4, ALTO, -13.6), Vector3(-7.4, ALTO, -13.6)])
	lampara(Vector3(0, ALTO + 5, -63), Color(1, 0.85, 0.65), 20, 2.4)
