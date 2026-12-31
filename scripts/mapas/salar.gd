extends Mapa
# "Salar": una llanura de sal enorme para pelear en auto. Todo lo que choca está lejos de los caminos,
# y el único helicóptero espera arriba de un cerro al que solo se sube saltando.
const SAL := Color(0.72, 0.66, 0.58)
const CAMINO := Color(0.42, 0.38, 0.37)
const ROCA := Color(0.72, 0.38, 0.25)
const TIERRA := Color(0.8, 0.56, 0.38)
const CACTUS := Color(0.3, 0.5, 0.3)
const CHAPA := Color(0.55, 0.62, 0.64)
const OXIDO := Color(0.62, 0.3, 0.2)
const AVISO := Color(0.95, 0.66, 0.12)
const BLANCO := Color(0.98, 0.96, 0.92)
const BORDE := 200.0 # radio de lo plano
const CIMA := 26.0

func armar() -> void:
	zona = Rect2(-195, -195, 390, 390)
	vista = Vector3(150, 62, 4)
	lado_zona = 150.0
	baldosa = 26.0
	lejos = 620.0
	con_auto = false
	veloz = 1.35
	bots_manejan = true
	misiles_heli = true
	paso_rutas = 3.0
	cielo = Color(0.5, 0.76, 0.94)
	ambiente = Color(0.86, 0.88, 1.0)
	fuerza_ambiente = 0.52
	sol_color = Color(1.0, 0.94, 0.82)
	sol_fuerza = 0.8
	sol_giro = Vector3(-48, 28, 0)
	poner_cupula(Vector3(0, -110, 0), 266.0)
	piso(-252, -252, 252, 252, 0, SAL, [], 1.0)
	_manchas()
	_horizonte()
	_borde()
	_caminos()
	_cerro()
	_lomas()
	_reparos()
	_lugares()

func _en(g: float, r: float, y := 0.0) -> Vector3: # punto a tantos grados del centro
	return Vector3(cos(deg_to_rad(g)) * r, y, sin(deg_to_rad(g)) * r)

# Placas de sal y grietas: sin ellas, a toda velocidad parece que uno está quieto.
func _manchas() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for k in 240:
		var g := r.randf() * TAU
		var p := Vector3(cos(g), 0, sin(g)) * lerpf(34.0, BORDE - 6.0, sqrt(r.randf()))
		var giro := Vector3(0, r.randf() * TAU, 0)
		if k % 3 == 0:
			adorno(p + Vector3.UP * 0.008, Vector3(r.randf_range(5, 13), 0.02, r.randf_range(4, 9)), SAL.lightened(r.randf_range(0.12, 0.3)), false, giro)
		else:
			adorno(p + Vector3.UP * 0.014, Vector3(r.randf_range(3, 9), 0.02, 0.16), SAL.darkened(0.22), false, giro)

func _horizonte() -> void:
	dibujo(Vector3(1200, 0.4, 1200), Transform3D(Basis.IDENTITY, Vector3(0, -1.6, 0)), SAL.lightened(0.12), true)
	var r := RandomNumberGenerator.new()
	r.seed = 21
	for k in 22: # mesetas lejanas, de dos pisos
		var g := TAU * k / 22.0 + r.randf() * 0.12
		var d := r.randf_range(290, 380)
		var alto := r.randf_range(24, 62)
		var ancho := r.randf_range(40, 78)
		var c := ROCA.lerp(cielo, r.randf_range(0.28, 0.55))
		for n in 2:
			dibujo(Vector3(ancho * (1.0 - n * 0.28), alto * (0.6 if n == 0 else 0.4), 20), Transform3D(Basis(Vector3.UP, -g + PI / 2), Vector3(cos(g) * d, alto * (0.3 if n == 0 else 0.8), sin(g) * d)), c.lightened(n * 0.07), true)
	for k in 12:
		var g := TAU * k / 12.0 + r.randf() * 0.4
		var c := Vector3(cos(g), 0, sin(g)) * r.randf_range(120, 330) + Vector3.UP * r.randf_range(150, 185)
		for n in 3:
			dibujo(Vector3(r.randf_range(18, 34), r.randf_range(4, 7), r.randf_range(10, 18)), Transform3D(Basis(Vector3.UP, r.randf()), c + Vector3(n * 13 - 13, r.randf_range(-2, 2), r.randf_range(-5, 5))), Color(0.98, 0.98, 1.0).darkened(n * 0.03), true)

# El límite no es una pared: es un peralte. El que llega a fondo se trepa, pierde velocidad y vuelve.
func _borde() -> void:
	const LADOS := 40
	for k in LADOS:
		var g := TAU * k / LADOS
		var ancho := TAU * (BORDE + 30.0) / LADOS + 2.0
		for t in [[BORDE - 2.0, -0.35, 13.0, 0.21], [BORDE + 9.4, 1.95, 13.0, 0.42], [BORDE + 20.6, 6.7, 16.0, 0.64]]: # dónde empieza, altura, largo, pendiente
			var b := Basis(Vector3.UP, -g) * Basis(Vector3.BACK, t[3])
			var pie := Vector3(cos(g) * t[0], t[1], sin(g) * t[0])
			bloque_t(Vector3(t[2], 1.0, ancho), Transform3D(b, pie + b * Vector3(t[2] * 0.5, -0.5, 0)), TIERRA.lightened(0.16 if t[3] < 0.4 else 0.08 if t[3] < 0.6 else 0.0))
		bloque(Vector3(cos(g) * (BORDE + 40.0), 0, sin(g) * (BORDE + 40.0)), Vector3(12, 18.0 + 5.0 * absf(sin(k * 2.3)), ancho + 3.0), ROCA.darkened(0.06 * (k % 3)), -g)

# Dos anillos y seis rayos: siempre hay por dónde seguir sin frenar.
func _caminos() -> void:
	for a in [[62.0, 13.0, 30], [142.0, 17.0, 54]]:
		for k in a[2]:
			var g: float = TAU * k / a[2]
			var largo: float = TAU * a[0] / a[2] + 1.6
			adorno(Vector3(cos(g) * a[0], 0.045, sin(g) * a[0]), Vector3(a[1], 0.02, largo), CAMINO, false, Vector3(0, -g, 0))
			if k % 2 == 0:
				adorno(Vector3(cos(g) * a[0], 0.07, sin(g) * a[0]), Vector3(0.4, 0.02, largo * 0.55), BLANCO, false, Vector3(0, -g, 0))
	for k in 6:
		var g := TAU * k / 6.0 + 0.26
		for t in [[70.0, 132.0], [152.0, 196.0]]:
			adorno(Vector3(cos(g), 0, sin(g)) * (t[0] + t[1]) * 0.5 + Vector3.UP * 0.03, Vector3(t[1] - t[0], 0.02, 12), CAMINO.lightened(0.05), false, Vector3(0, -g, 0))

# Cerro de cuatro pisos: las paredes no se trepan. Se sube por cornisas chicas que van dando la vuelta.
func _cerro() -> void:
	var pisos := [[0.0, 6.5, 44.0], [6.5, 6.5, 36.0], [13.0, 6.5, 28.0], [19.5, 6.5, 20.0]] # base, alto, ancho
	for n in pisos.size():
		var p: Array = pisos[n]
		var c := ROCA.lightened(0.05 * n)
		bloque(Vector3(0, p[0], 0), Vector3(p[2], p[1], p[2]), c)
		for k in 4: # esquinas salidas, de alturas distintas
			var e: float = p[2] * 0.5 - 2.2 + 0.5 * k
			var s: float = 4.4 + (3 - n) * 0.9
			bloque(Vector3(e * (1 if k % 2 else -1), p[0], e * (1 if k > 1 else -1)), Vector3(s, p[1] - 0.4 - 0.9 * ((k + n) % 3), s), c.darkened(0.08 + 0.03 * (k % 2)), PI / 4)
		adorno(Vector3(0, p[0] + p[1] * 0.45, 0), Vector3(p[2] + 0.12, 0.7, p[2] + 0.12), c.darkened(0.16))
		adorno(Vector3(0, p[0] + p[1] - 0.3, 0), Vector3(p[2] + 0.2, 0.62, p[2] + 0.2), c.lightened(0.1))
	# Piedras sueltas al pie, para que se funda con la sal
	for k in 12:
		var g := 30.0 * k + 11.0
		if k in [4, 5]: # por acá empieza la subida
			continue
		bloque(_en(g, 29.5), Vector3(4.5 + k % 3, 1.6 + (k * 7) % 5 * 0.5, 4.0), ROCA.darkened(0.1), g)
	var alto := 0.0
	for n in pisos.size(): # cada piso se sube por una cara distinta
		var m: float = pisos[n][2] * 0.5
		var b := Basis(Vector3.UP, PI / 2 * n)
		var paso := 4.0 if n < 3 else 3.3
		var camino := [b * Vector3(-3.4 - paso * 0.9, alto, -m - 1.6)]
		for k in 3:
			var c := b * Vector3(-3.4 + k * paso, alto + 1.65 * (k + 1), -m - 0.75)
			bloque(c + Vector3.DOWN * 0.55, Vector3(1.9, 0.55, 1.9), AVISO.lerp(ROCA, 0.35 + n * 0.12), PI / 2 * n)
			camino.append(c)
		alto += 6.5
		camino.append(b * Vector3(-3.4 + paso * 2.8, alto, -m + 1.4))
		recorridos.append(camino)
	# Helipuerto
	adorno(Vector3(0, CIMA + 0.01, 0), Vector3(12, 0.02, 12), CAMINO)
	for s in [-1, 1]:
		adorno(Vector3(5.8 * s, CIMA + 0.03, 0), Vector3(0.35, 0.02, 12), AVISO)
		adorno(Vector3(0, CIMA + 0.03, 5.8 * s), Vector3(12, 0.02, 0.35), AVISO)
		adorno(Vector3(1.4 * s, CIMA + 0.03, 0), Vector3(0.6, 0.02, 5), BLANCO)
		bloque(Vector3(9 * s, CIMA, 9), Vector3(0.3, 7, 0.3), CHAPA)
		adorno(Vector3(9 * s - 1.1, CIMA + 6.3, 9), Vector3(2.2, 1.1, 0.06), AVISO) # bandera: se ve desde todo el mapa
	adorno(Vector3(0, CIMA + 0.03, 0), Vector3(2.4, 0.02, 0.6), BLANCO)

# Lomas para saltar con el auto: se suben de los dos lados y no tienen de qué chocarse.
func _lomas() -> void:
	for t in [[40.0, 104.0], [112.0, 104.0], [160.0, 104.0], [232.0, 104.0], [280.0, 104.0], [352.0, 104.0], [90.0, 172.0], [270.0, 172.0]]:
		var o := _en(t[0], t[1])
		loma(o, -deg_to_rad(t[0]), 11.0, 16.0, 3.0, 3.0, TIERRA) # cruzada al radio: se toma dando la vuelta

func _piedras(o: Vector3, g: float) -> void:
	bloque(o, Vector3(7, 3.4, 4.6), ROCA, g)
	bloque(o + Basis(Vector3.UP, g) * Vector3(4.4, 0, 1.4), Vector3(4, 2.0, 4), ROCA.darkened(0.1), g + 0.5)
	bloque(o + Basis(Vector3.UP, g) * Vector3(-0.6, 3.4, 0.2), Vector3(4, 1.4, 3.2), ROCA.lightened(0.08), g + 0.3)

func _cactus(p: Vector3, alto: float) -> void:
	bloque(p, Vector3(0.6, alto, 0.6), CACTUS)
	for s in [-1, 1]:
		adorno(p + Vector3(0.65 * s, alto * (0.5 + 0.1 * s), 0), Vector3(0.9, 0.4, 0.4), CACTUS.darkened(0.08))
		adorno(p + Vector3(0.95 * s, alto * (0.65 + 0.1 * s), 0), Vector3(0.42, alto * 0.32, 0.42), CACTUS.lightened(0.04))

# Pocos reparos y bien separados, siempre entre los dos anillos o afuera del grande.
func _reparos() -> void:
	for t in [[17.0, 100.0], [75.0, 100.0], [195.0, 100.0], [255.0, 100.0], [45.0, 170.0], [135.0, 170.0], [225.0, 170.0], [315.0, 170.0]]:
		_piedras(_en(t[0], t[1]), deg_to_rad(t[0] * 3.0))
	for t in [[2.0, 86.0], [58.0, 84.0], [122.0, 84.0], [182.0, 86.0], [238.0, 84.0], [302.0, 84.0], [20.0, 166.0], [68.0, 168.0], [112.0, 168.0], [160.0, 166.0], [200.0, 166.0], [248.0, 168.0], [292.0, 168.0], [340.0, 166.0]]:
		_cactus(_en(t[0], t[1]), 3.2 + fmod(t[0], 3.0) * 0.6)
	_estacion(_en(135.0, 100.0))
	_campamento(_en(315.0, 100.0))

# Estación de servicio abandonada
func _estacion(o: Vector3) -> void:
	adorno(o + Vector3.UP * 0.055, Vector3(22, 0.02, 20), CAMINO.lightened(0.12))
	piso(o.x - 7, o.z - 5, o.x + 7, o.z + 3, 5.0, OXIDO, [], 0.5)
	adorno(o + Vector3(0, 4.75, 3.03), Vector3(14, 0.5, 0.06), AVISO)
	for s in [-1, 1]:
		bloque(o + Vector3(5.6 * s, 0, -1), Vector3(0.5, 4.5, 0.5), CHAPA)
		bloque(o + Vector3(2.2 * s, 0, -1), Vector3(0.9, 1.5, 0.7), AVISO)
	bloque(o + Vector3(0, 0, -8.5), Vector3(9, 3.2, 4), CHAPA.lightened(0.12))
	cartel("NAFTA", o + Vector3(0, 6.1, -1), PI * 0.25, AVISO, 200)
	barriles([o + Vector3(8.6, 0, 1), o + Vector3(9.6, 0, 2.2), o + Vector3(-9, 0, -4), o + Vector3(-6, 0, -8)])
	tanques([o + Vector3(7.4, 0, -8.5)])
	cajas([o + Vector3(-7.6, 0, 5), o + Vector3(6.4, 0, 6)])

# Contenedores y un micro varado
func _campamento(o: Vector3) -> void:
	bloque(o + Vector3(-6, 0, -4), Vector3(8, 2.6, 2.6), OXIDO)
	bloque(o + Vector3(-5, 2.6, -4), Vector3(6, 2.4, 2.5), CHAPA)
	bloque(o + Vector3(5, 0, -5), Vector3(2.6, 2.6, 7), AVISO.darkened(0.2))
	bloque(o + Vector3(1, 0.5, 6), Vector3(11, 2.6, 2.7), BLANCO.darkened(0.06))
	adorno(o + Vector3(1, 2.2, 6), Vector3(9.6, 0.8, 2.76), Color(0.25, 0.32, 0.4))
	adorno(o + Vector3(1, 1.2, 6), Vector3(11.05, 0.35, 2.75), OXIDO)
	for x in [-3.0, 4.6]:
		bloque(o + Vector3(x, 0, 6), Vector3(1.0, 0.9, 2.5), Color(0.16, 0.16, 0.17))
	cajas([o + Vector3(-0.5, 0, -5), o + Vector3(0.8, 0, -5), o + Vector3(0.1, 1.2, -5), o + Vector3(8, 0, 3)])
	barriles([o + Vector3(-11.5, 0, -4), o + Vector3(8.4, 0, 6)])

func _lugares() -> void:
	# Un auto al lado de casi cada aparición, mirando para donde sigue el anillo
	for k in 8:
		var g := 22.5 + 45.0 * k
		apariciones.append(_en(g, 72, 0.2))
		vehiculos.append([Auto.Clase.MILITAR if k in [2, 6] else Auto.Clase.AUTO, _en(g + 5.0, 73, 0.3), -deg_to_rad(g)])
	for k in 8:
		var g := 45.0 * k
		apariciones.append(_en(g, 128, 0.2))
		vehiculos.append([Auto.Clase.BICI if k % 2 == 0 else (Auto.Clase.BUGGY if k == 1 or k == 5 else Auto.Clase.AUTO), _en(g + 3.0, 127, 0.3), PI - deg_to_rad(g)])
	for g in [150.0, 330.0]:
		vehiculos.append([Auto.Clase.BICI, _en(g, 74, 0.3), 0.0])
		vehiculos.append([Auto.Clase.DINO, _en(g + 12.0, 74, 0.3), 0.0])
	vehiculos.append([Auto.Clase.HELICOPTERO, Vector3(0, CIMA + 0.1, 0), 0.0])
	for g in [33.0, 213.0]:
		vehiculos.append([Auto.Clase.COHETE, _en(g, 66, 0.1), 0.0])
	for t in [[17.0, 100.0, Armas.BAZOOCA], [195.0, 100.0, Armas.BAZOOCA], [45.0, 170.0, Armas.MINIGUN], [225.0, 170.0, Armas.MINIGUN], [75.0, 100.0, Armas.LANZAGRANADAS], [255.0, 100.0, Armas.LANZAGRANADAS], [135.0, 170.0, Armas.BAZOOCA], [315.0, 170.0, Armas.BAZOOCA]]:
		objetos.append([t[2], _en(t[0], t[1] - 9.0)])
		objetos.append([Objetos.CHALECO if t[1] < 120.0 else Objetos.MUNICION, _en(t[0], t[1] + 9.0)])
	for k in 8: # cerca de donde se aparece: algo mejor que la pistola
		objetos.append([[Armas.SUBFUSIL, Armas.RIFLE, Armas.ESCOPETA, Armas.SUBFUSIL][k % 4], _en(22.5 + 45.0 * k - 6.0, 72)])
		objetos.append([[Armas.RIFLE, Objetos.MUNICION, Armas.SUBFUSIL, Objetos.BOTIQUIN][k % 4], _en(45.0 * k - 4.0, 128)])
		objetos.append([[Objetos.BOTIQUIN, Objetos.MUNICION][k % 2], _en(45.0 * k, 52)])
	var e := _en(135.0, 100.0)
	var c := _en(315.0, 100.0)
	objetos.append_array([[Armas.LANZALLAMAS, e + Vector3(0, 0, 1)], [Objetos.BOTIQUIN, e + Vector3(4, 0, -3)], [Armas.BATE, e + Vector3(-5, 0, 5)],
		[Armas.HACHA, c + Vector3(0, 0, 0)], [Armas.RIFLE, c + Vector3(-2, 0, 2)], [Objetos.BOTIQUIN, c + Vector3(-9, 0, 0)], [Armas.ESPADA, c + Vector3(3, 0, 10)]])
