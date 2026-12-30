extends Mapa
# Campaña 4, "Ruta salvaje": un circuito de ruta alrededor de mesetas. En el medio, el parador; por la ruta anda La Aplanadora.
const ARENA := Color(0.8, 0.6, 0.4)
const ASFALTO := Color(0.3, 0.28, 0.29)
const ROCA := Color(0.68, 0.36, 0.24)
const CHAPA := Color(0.55, 0.6, 0.62)
const MADERA := Color(0.5, 0.36, 0.24)
const LARGO := 118.0
const ANCHO := 74.0

func armar() -> void:
	zona = Rect2(-160, -116, 320, 232)
	vista = Vector3(120, 60, 4)
	con_auto = false
	veloz = 1.2
	bots_manejan = true
	paso_rutas = 3.0
	lejos = 420.0
	lado_zona = 110.0
	baldosa = 22.0
	cielo = Color(0.96, 0.7, 0.45)
	ambiente = Color(1.0, 0.86, 0.76)
	fuerza_ambiente = 0.55
	sol_color = Color(1.0, 0.86, 0.62)
	sol_fuerza = 0.95
	sol_giro = Vector3(-36, 40, 0)
	apariciones = [Vector3(0, 0.1, 46), Vector3(-6, 0.1, 44), Vector3(6, 0.1, 44), Vector3(-40, 0.1, 60), Vector3(40, 0.1, 60), Vector3(0, 0.1, 98)]
	piso(-168, -124, 168, 124, 0, ARENA, [], 1.0)
	parapetos([[15, 54], [-14, 47.5], [6.5, 47], [4, 58], [6.5, 40.5], [-9, 41]], MADERA)
	_ruta()
	_rocas()
	_parador()
	var A := Auto.Clase
	vehiculos = [[A.BUGGY, Vector3(-9, 0.3, 58), 0.0], [A.BUGGY, Vector3(9, 0.3, 58), 0.0], [A.MILITAR, Vector3(-18, 0.3, 58), 0.0], [A.BICI, Vector3(18, 0.3, 56), 0.0],
		[A.AUTO, Vector3(-LARGO, 0.3, 20), PI], [A.AUTO, Vector3(LARGO, 0.3, 20), PI], [A.MILITAR, Vector3(-LARGO, 0.3, -20), PI], [A.BICI, Vector3(LARGO, 0.3, -10), PI], [A.BICI, Vector3(LARGO, 0.3, -20), PI],
		[A.CAMION, Vector3(0, 0.1, -ANCHO), PI * 0.5]]
	maquinas = [
		{"tipo": "torreta", "nombre": "Torreta", "pos": Vector3(0, 4.0, -3.6), "tam": Vector3(1.7, 1.6, 1.7), "vida": 300, "en": 9},
		{"tipo": "torreta", "nombre": "Torreta", "pos": Vector3(0, 3.65, 4.6), "tam": Vector3(1.7, 1.6, 1.7), "vida": 300, "en": 9},
		{"tipo": "tanque", "nombre": "Tanque", "pos": Vector3(-2.5, 1.5, 1.6), "tam": Vector3(1.3, 1.5, 4.2), "vida": 320, "en": 9},
		{"tipo": "tanque", "nombre": "Tanque", "pos": Vector3(2.5, 1.5, 1.6), "tam": Vector3(1.3, 1.5, 4.2), "vida": 320, "en": 9},
		{"tipo": "motor", "nombre": "Motor", "pos": Vector3(0, 1.5, 6.7), "tam": Vector3(2.8, 2.0, 1.0), "vida": 700, "en": 9, "tapada": true}]
	objetos = [[Armas.ESCOPETA, Vector3(-14, 0, 40)], [Armas.RIFLE, Vector3(14, 0, 40)], [Armas.BAZOOCA, Vector3(0, 0, 27)], [Objetos.MUNICION, Vector3(-10, 0, 48)], [Objetos.MUNICION, Vector3(12, 0, 50)], [Objetos.BOTIQUIN, Vector3(22, 0, 44)], [Objetos.BOTIQUIN, Vector3(-22, 0, 44)], [Objetos.CHALECO, Vector3(5, 0, 50)],
		[Objetos.BOTIQUIN, Vector3(-LARGO - 8, 0, 0)], [Objetos.BOTIQUIN, Vector3(LARGO + 8, 0, 0)], [Armas.BAZOOCA, Vector3(-50, 0, -60)], [Armas.BAZOOCA, Vector3(50, 0, -60)], [Objetos.MUNICION, Vector3(0, 0, -60)], [Armas.BAZOOCA, Vector3(-LARGO + 10, 0, 40)], [Armas.LANZAGRANADAS, Vector3(LARGO - 10, 0, 40)]]

func _ruta() -> void:
	for g in 48: # óvalo de curvas anchas
		var p := _punto(g / 48.0)
		var q := _punto((g + 1) / 48.0)
		var d := q - p
		adorno((p + q) * 0.5 + Vector3.UP * (0.02 + 0.004 * (g % 2)), Vector3(15, 0.03, d.length() + 2.2), ASFALTO, false, Vector3(0, atan2(d.x, d.z), 0))
		adorno((p + q) * 0.5 + Vector3.UP * 0.05, Vector3(0.35, 0.02, d.length() * 0.5), Color(0.92, 0.78, 0.35), false, Vector3(0, atan2(d.x, d.z), 0))
		if g % 2 == 0:
			circuito.append(p)
	# El camión arranca en el medio de la recta del fondo, hacia -x
	var i := 0
	for k in circuito.size():
		if circuito[k].distance_to(Vector3(-14, 0, -ANCHO)) < circuito[i].distance_to(Vector3(-14, 0, -ANCHO)):
			i = k
	circuito = circuito.slice(i) + circuito.slice(0, i)
	adorno(Vector3(0, 0.035, 64), Vector3(9, 0.03, 16), ASFALTO)

# De 0 a 1, en sentido antihorario visto de arriba: por el fondo se va hacia -x.
func _punto(t: float) -> Vector3:
	var g := -t * TAU
	var c := cos(g)
	var s := sin(g)
	return Vector3(signf(c) * pow(absf(c), 0.62) * LARGO, 0, signf(s) * pow(absf(s), 0.62) * ANCHO)

func _rocas() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 8
	for k in 64: # paredones de afuera
		var g := TAU * k / 64.0
		var p := Vector3(clampf(cos(g) * 230, -158, 158), 0, clampf(sin(g) * 190, -114, 114))
		bloque(p, Vector3(r.randf_range(15, 20), r.randf_range(9, 20), r.randf_range(15, 20)), ROCA.lerp(ARENA, r.randf() * 0.35), r.randf() * 0.5)
	for m in [[-62, 0, 26, 15], [62, 0, 26, 15], [0, -20, 34, 20], [-30, -34, 12, 9], [34, -32, 12, 8]]: # mesetas del medio
		for n in 3:
			tronco(Vector3(m[0], n * m[3] / 3.0, m[1]), m[2] * (0.62 - n * 0.09), m[2] * (0.56 - n * 0.09), m[3] / 3.0, ROCA.lerp(ARENA, n * 0.18), ARENA.lightened(0.08), 9, n * 0.5)
	for k in 26: # piedras y cactus de adorno, fuera de la ruta
		var p := _punto(r.randf()) * r.randf_range(1.16, 1.22)
		if k % 2:
			adorno(p + Vector3.UP * 0.4, Vector3(1.4, 1.1, 1.2) * r.randf_range(0.6, 1.4), ROCA.lightened(0.1), false, Vector3(r.randf(), r.randf() * 3, 0))
		else:
			adorno(p + Vector3.UP * 1.3, Vector3(0.45, 2.6, 0.45), Color(0.3, 0.48, 0.28))
			for l in [-1.0, 1.0]:
				adorno(p + Vector3(0.5 * l, 1.4 + 0.2 * l, 0), Vector3(0.7, 0.3, 0.3), Color(0.3, 0.48, 0.28))
				adorno(p + Vector3(0.75 * l, 1.8 + 0.2 * l, 0), Vector3(0.3, 0.9, 0.3), Color(0.3, 0.48, 0.28))
	for k in 14: # huesos y manchas
		var p := _punto(r.randf()) * r.randf_range(0.72, 0.84)
		adorno(p + Vector3.UP * 0.03, Vector3(r.randf_range(4, 9), 0.02, r.randf_range(3, 6)), ARENA.darkened(0.12), false, Vector3(0, r.randf() * 3, 0))

func _parador() -> void:
	bloque(Vector3(0, 0, 33), Vector3(16, 4, 8), Color(0.85, 0.72, 0.5))
	adorno(Vector3(0, 4.2, 33), Vector3(17.5, 0.4, 9.5), Color(0.6, 0.22, 0.18))
	adorno(Vector3(0, 1.9, 37.05), Vector3(10, 1.5, 0.1), Color(1, 0.88, 0.55), true)
	adorno(Vector3(0, 3.2, 38.3), Vector3(16, 0.2, 2.8), Color(0.75, 0.3, 0.2), false, Vector3(0.15, 0, 0))
	cartel("PARADOR EL TOPO", Vector3(0, 5.6, 37), 0, Color(1, 0.85, 0.4), 170)
	for l in [-1.0, 1.0]:
		bloque(Vector3(26 * l, 0, 50), Vector3(3, 1.2, 9), MADERA)
		bloque(Vector3(16 * l, 0, 34), Vector3(4, 2.4, 4), CHAPA)
		adorno(Vector3(7.5 * l, 1.6, 38.6), Vector3(0.25, 3.2, 0.25), MADERA)
		bloque(Vector3(30 * l, 0, 70), Vector3(0.6, 7, 0.6), CHAPA)
		adorno(Vector3(30 * l, 7.6, 70), Vector3(8, 3, 0.4), Color(0.9, 0.85, 0.75))
	cartel("CURVA PELIGROSA", Vector3(-30, 7.6, 70.4), 0, Color(0.7, 0.15, 0.1), 90)
	cartel("NO PARE", Vector3(30, 7.6, 70.4), 0, Color(0.7, 0.15, 0.1), 120)
	cajas([Vector3(-19, 0, 46), Vector3(-20.3, 0, 46), Vector3(-19.6, 1.2, 46), Vector3(19, 0, 47), Vector3(20.3, 0, 47)])
	barriles([Vector3(-12, 0, 37), Vector3(13, 0, 36), Vector3(24, 0, 40), Vector3(-24, 0, 39)])
	tanques([Vector3(-22, 0, 33)])
	lampara(Vector3(0, 5, 44), Color(1, 0.8, 0.5), 20, 1.8)
