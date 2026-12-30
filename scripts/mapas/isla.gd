extends Mapa
# Campaña 9, "La isla": la playa, el criadero, el cañón por donde se escapa en auto y el cráter.
const ARENA := Color(0.88, 0.78, 0.55)
const PASTO := Color(0.3, 0.52, 0.26)
const TIERRA := Color(0.55, 0.42, 0.28)
const ROCA := Color(0.42, 0.4, 0.38)
const HOJA := Color(0.22, 0.55, 0.26)
const TRONCO := Color(0.45, 0.32, 0.2)
const CHAPA := Color(0.72, 0.76, 0.78)
const V := T.VIDRIO
const TORRES := [Vector3(-15, 0, -712), Vector3(15, 0, -712), Vector3(-15, 0, -742), Vector3(15, 0, -742)] # descargan contra el dinosaurio
const CRATER := Vector3(0, 0, -727)

func armar() -> void:
	zona = Rect2(-62, -782, 124, 880)
	centro = Vector3(0, 0, 10)
	vista = Vector3(74, 44, 2)
	con_auto = false

	paso_rutas = 3.0
	lejos = 230.0
	lado_zona = 70.0
	baldosa = 20.0
	cielo = Color(0.55, 0.78, 0.86)
	ambiente = Color(0.85, 0.95, 0.85)
	fuerza_ambiente = 0.62
	sol_color = Color(1.0, 0.93, 0.75)
	sol_fuerza = 1.0
	sol_giro = Vector3(-48, 30, 0)
	apariciones = [Vector3(0, 0.1, 80), Vector3(-4, 0.1, 78), Vector3(4, 0.1, 78), Vector3(-8, 0.1, 20), Vector3(8, 0.1, 20), Vector3(0, 0.1, -695)]
	piso(-70, -790, 70, 64, 0, PASTO, [], 1.0)
	piso(-70, 64, 70, 104, 0, ARENA, [], 1.0)
	adorno(Vector3(0, 0.03, 100), Vector3(140, 0.04, 9), Color(0.25, 0.65, 0.75))
	muro(Vector2(-62, 97), Vector2(62, 97), 0, 1.0, ROCA)
	parapetos([[9, 14.5], [15, 25], [-14, 8.5], [6.5, 7.5], [-15, 19], [6.5, -1], [-9, -1]], TRONCO)
	_selva()
	_criadero()
	_canon()
	_crater()
	var A := Auto.Clase
	vehiculos = [[A.MILITAR, Vector3(-6, 0.3, -19), 0.0], [A.BUGGY, Vector3(6, 0.3, -19), 0.0], [A.MILITAR, Vector3(-14, 0.3, -19), 0.0], [A.BUGGY, Vector3(14, 0.3, -19), 0.0], [A.DINO, Vector3(0, 0.2, -22), 0.0]]
	maquinas = []
	for p in [Vector3(-18, 0, 12), Vector3(18, 0, 12), Vector3(-9, 0, 2), Vector3(9, 0, 2)]:
		maquinas.append({"tipo": "incubadora", "nombre": "incubadora", "pos": p, "tam": Vector3(2.6, 3.2, 2.6), "vida": 170})
	objetos = [[Armas.RIFLE, Vector3(-5, 0, 76)], [Armas.HACHA, Vector3(5, 0, 76)], [Objetos.MUNICION, Vector3(-16, 0, 72)], [Objetos.BOTIQUIN, Vector3(16, 0, 60)], [Armas.ESCOPETA, Vector3(-18, 0, 50)], [Objetos.CHALECO, Vector3(0, 0, 40)],
		[Objetos.BOTIQUIN, Vector3(-24, 0, 24)], [Objetos.MUNICION, Vector3(24, 0, 24)], [Armas.LANZALLAMAS, Vector3(-24, 0, 0)], [Armas.SUBFUSIL, Vector3(24, 0, 0)], [Armas.LANZAGRANADAS, Vector3(0, 0, -5)], [Objetos.BOTIQUIN, Vector3(0, 0, 18)],
		[Armas.MINIGUN, Vector3(-3, 0, -15)], [Objetos.MUNICION, Vector3(3, 0, -15)],
		[Armas.BAZOOCA, Vector3(-24, 0, -712)], [Armas.BAZOOCA, Vector3(24, 0, -712)], [Armas.MINIGUN, Vector3(0, 0, -752)], [Objetos.MUNICION, Vector3(-24, 0, -742)], [Objetos.MUNICION, Vector3(24, 0, -742)], [Objetos.BOTIQUIN, Vector3(-9, 0, -754)], [Objetos.BOTIQUIN, Vector3(9, 0, -754)], [Objetos.CHALECO, Vector3(0, 0, -704)], [Armas.BAZOOCA, Vector3(0, 0, -744)], [Objetos.MUNICION, Vector3(0, 0, -710)]]

func _palma(p: Vector3, g: float, alto := 5.0) -> void:
	bloque(p, Vector3(0.45, alto, 0.45), TRONCO, g)
	for k in 6:
		var a := g + TAU * k / 6.0
		adorno(p + Vector3.UP * alto + Vector3(cos(a), 0, sin(a)) * 1.4, Vector3(3.0, 0.12, 0.8), HOJA if k % 2 else HOJA.lightened(0.15), false, Vector3(0, -a, -0.35))

func _selva() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for l in [-1.0, 1.0]:
		for k in 13: # paredones de los costados hasta el criadero
			tronco(Vector3((44 + r.randf_range(0, 5)) * l, 0, 94 - k * 9.0), 8.5, r.randf_range(4, 6), r.randf_range(7, 13), ROCA.lerp(PASTO, r.randf() * 0.4), PASTO, 7, r.randf() * 3)
	for p in [[-10, 68], [12, 70], [-26, 66], [27, 74], [-14, 56], [9, 54], [-28, 46], [27, 44], [-6, 46], [18, 50], [-20, 38], [30, 60], [-31, 80]]:
		_palma(Vector3(p[0], 0, p[1]), r.randf() * 3, r.randf_range(4.4, 6.4))
	for k in 26: # helechos
		var p := Vector3(r.randf_range(-33, 33), 0, r.randf_range(36, 62))
		for n in 3:
			adorno(p + Vector3.UP * 0.45, Vector3(0.3, 0.1, 2.0), HOJA.darkened(r.randf() * 0.3), false, Vector3(0.5, n * 2.1 + r.randf(), 0))
	# Huesos enormes en la playa
	for k in 6:
		adorno(Vector3(-22 + k * 1.6, 1.2, 84), Vector3(0.25, 2.6 - absf(k - 2.5) * 0.4, 0.25), Color(0.93, 0.9, 0.8), false, Vector3(0.5, 0, 0))
	bloque(Vector3(-24.6, 0, 84), Vector3(2.0, 1.4, 1.4), Color(0.93, 0.9, 0.8), 0.3)
	bloque(Vector3(14, 0, 88), Vector3(2.4, 0.8, 5.5), TRONCO, 0.7) # el bote
	cajas([Vector3(8, 0, 83), Vector3(-8, 0, 60), Vector3(9.4, 0, 83)])
	# Cerca del criadero
	muro(Vector2(-46, 32), Vector2(46, 32), 0, 5.0, Color(0.5, 0.52, 0.5), [[42, 8, 0, 5, -1]])
	porton("cerca", Vector3(0, 0, 32), Vector3(8, 4.8, 0.5), Color(0.85, 0.68, 0.2))
	for x in [-4.8, 4.8]:
		bloque(Vector3(x, 0, 32), Vector3(1.4, 7.4, 1.4), TRONCO)
	adorno(Vector3(0, 7.2, 32), Vector3(13, 1.7, 0.6), TRONCO.lightened(0.1))
	cartel("CRIADERO", Vector3(0, 7.25, 32.8), 0, Color(1.0, 0.85, 0.3), 170)
	cartel("NO DAR DE COMER (A NADIE)", Vector3(0, 4.2, 32.32), 0, Color(0.2, 0.1, 0.1), 60)

func _criadero() -> void:
	adorno(Vector3(0, 0.03, 11), Vector3(66, 0.04, 40), Color(0.6, 0.6, 0.56))
	for l in [-1.0, 1.0]: # galpones abiertos
		bloque(Vector3(18 * l, 6.0, 12), Vector3(16, 0.3, 14), CHAPA)
		for x in [-7.4, 7.4]:
			for z in [-6.4, 6.4]:
				bloque(Vector3(18 * l + x, 0, 12 + z), Vector3(0.5, 6.0, 0.5), CHAPA.darkened(0.4))
		bloque(Vector3(27 * l, 0, 14), Vector3(1.0, 1.1, 8), Color(0.5, 0.56, 0.6))
		lampara(Vector3(18 * l, 5.4, 12), Color(1.0, 0.9, 0.6), 14, 1.8)
		for z in [25, -4]: # jaulas
			for k in 5:
				adorno(Vector3((30 + k * 1.2) * l, 1.6, z), Vector3(0.12, 3.2, 0.12), CHAPA.darkened(0.5))
			bloque(Vector3(32.4 * l, 3.2, z), Vector3(5.2, 0.2, 5), CHAPA.darkened(0.3))
	for p in [[-6, 24], [7, 22], [-3, 10], [4, 12], [-14, -2], [14, -3], [0, 26]]:
		bloque(Vector3(p[0], 0, p[1]), Vector3(2.4, 1.3, 1.4), Color(0.62, 0.5, 0.3), p[0] * 0.2)
	barriles([Vector3(-12, 0, 20), Vector3(13, 0, 19), Vector3(-26, 0, 8), Vector3(26, 0, 5), Vector3(4, 0, -4)])
	cajas([Vector3(-9, 0, 27), Vector3(10, 0, 27), Vector3(-29, 0, 16), Vector3(29, 0, 19)])
	muro(Vector2(-46, -10), Vector2(46, -10), 0, 6.5, Color(0.5, 0.52, 0.5), [[40, 12, 0, 6.5, -1]])
	porton("norte", Vector3(0, 0, -10), Vector3(12, 6.3, 0.6), Color(0.6, 0.62, 0.6))
	cartel("PELIGRO: NO ABRIR. NUNCA.", Vector3(0, 4.0, -9.65), 0, Color(0.8, 0.1, 0.1), 110)
	adorno(Vector3(0, 0.03, -20), Vector3(38, 0.04, 14), TIERRA)

# Por dónde va el cañón: ondula cada vez más
static func eje(z: float) -> float:
	var k := clampf((-28.0 - z) / 40.0, 0.0, 1.0) * clampf((z + 692.0) / 40.0, 0.0, 1.0)
	return 15.0 * sin((z + 28.0) / 34.0) * k

func _canon() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for l in [-1.0, 1.0]:
		for x in [24, 36, 48]:
			tronco(Vector3(x * l, 0, -30), 9, 7, 10 + x * 0.1, ROCA, PASTO, 7, x)
	for k in 74:
		var z := -31.0 - k * 9.0
		var x := eje(z)
		if z > -694:
			circuito.append(Vector3(x, 0, z))
			adorno(Vector3(x, 0.03 + 0.004 * (k % 2), z), Vector3(12, 0.03, 11), TIERRA, false, Vector3(0, (eje(z - 4.5) - eje(z + 4.5)) / 9.0, 0))
		for l in [-1.0, 1.0]:
			var ancho := 23.0 + r.randf_range(0, 2.5)
			tronco(Vector3(x + ancho * l, 0, z), 8.6, r.randf_range(5.0, 7.0), r.randf_range(9, 17), ROCA.lerp(TIERRA, r.randf() * 0.5), PASTO, 7, r.randf() * 3)
			if k % 3 == int(l > 0) and z < -45 and z > -685: # estorbos al costado de la huella
				if r.randf() < 0.5:
					bloque(Vector3(x + r.randf_range(8, 11) * l, 0, z), Vector3(2.4, 1.8, 2.2), ROCA.lightened(0.1), r.randf() * 3)
				else:
					_palma(Vector3(x + r.randf_range(9, 12) * l, 0, z), r.randf() * 3, 6.0)
	for z in [-120.0, -230.0, -340.0, -460.0, -570.0, -650.0]: # troncos atravesados por arriba
		adorno(Vector3(eje(z), 8.5, z), Vector3(38, 1.5, 1.5), TRONCO, false, Vector3(0.3, 0.12, 0.05))

func _crater() -> void:
	adorno(CRATER + Vector3(0, 0.02, 0), Vector3(62, 0.03, 62), Color(0.45, 0.4, 0.36))
	for k in 30:
		var g := TAU * k / 30.0
		var p := CRATER + Vector3(cos(g), 0, sin(g)) * 40.0
		if p.z > -705 and absf(p.x) < 13: # la entrada
			continue
		tronco(p, 7.5, 5.0, 12 + (k * 7) % 6, ROCA.darkened(0.15), Color(0.5, 0.3, 0.2), 7, k)
	porton("crater", Vector3(0, 0, -691.5), Vector3(28, 7, 2.0), TRONCO)
	for t in TORRES:
		bloque(t, Vector3(2.2, 1.2, 2.2), ROCA.lightened(0.2))
		bloque(t + Vector3.UP * 1.2, Vector3(0.7, 6.0, 0.7), CHAPA.darkened(0.3))
		for y in [4.0, 5.0, 6.0]:
			adorno(t + Vector3.UP * y, Vector3(1.8, 0.25, 1.8), Color(0.9, 0.55, 0.25))
		adorno(t + Vector3.UP * 7.6, Vector3(1.2, 1.2, 1.2), Color(0.5, 0.9, 1.0), true)
	for p in [[-24, -727], [24, -727], [0, -762], [-8, -727], [8, -732]]:
		tronco(Vector3(p[0], 0, p[1]), 2.6, 1.8, 2.2, ROCA, ROCA.lightened(0.15), 7, p[0])
	lampara(CRATER + Vector3(-10, 5, 0), Color(1.0, 0.6, 0.3), 24, 1.6)
	lampara(CRATER + Vector3(10, 5, 0), Color(1.0, 0.6, 0.3), 24, 1.6)
