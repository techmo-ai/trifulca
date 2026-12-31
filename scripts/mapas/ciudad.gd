extends Mapa
# "Ciudad": cinco por cinco manzanas con torres para hamacarse, una plaza en el medio, un estacionamiento de tres
# pisos, locales con vidriera y una cancha. Acá están los poderes: ver poderes.gd.
const CALLE := Color(0.27, 0.28, 0.32)
const VEREDA := Color(0.72, 0.71, 0.69)
const PASTO := Color(0.4, 0.62, 0.32)
const BLANCO := Color(0.94, 0.94, 0.92)
const AMARILLO := Color(0.97, 0.76, 0.2)
const VIDRIO := Color(0.42, 0.62, 0.76)
const NOCHE := Color(0.2, 0.28, 0.38)
const CEMENTO := Color(0.62, 0.62, 0.64)
const TRONCO := Color(0.42, 0.28, 0.18)
const CALLES := [-72.0, -24.0, 24.0, 72.0]
const ANCHO := 12.0
var _r := RandomNumberGenerator.new()
var altura := 1.0 # cuánto miden las torres: ver ciudad_robot.gd

func armar() -> void:
	_r.seed = 21
	zona = Rect2(-106, -106, 212, 212)
	vista = Vector3(120, 85, 6)
	lado_zona = 110.0
	baldosa = 16.0
	lejos = 420.0
	con_auto = false
	bots_manejan = true
	paso_rutas = 2.0
	cielo = Color(0.98, 0.76, 0.58)
	ambiente = Color(0.78, 0.8, 1.0)
	fuerza_ambiente = 0.62
	sol_color = Color(1.0, 0.86, 0.66)
	sol_fuerza = 0.9
	sol_giro = Vector3(-42, 58, 0)
	poner_cupula(Vector3(0, -40, 0), 176.0)
	piso(-126, -126, 126, 126, 0, CALLE, [], 1.0)
	dibujo(Vector3(900, 0.4, 900), Transform3D(Basis.IDENTITY, Vector3(0, -7.0, 0)), Color(0.6, 0.55, 0.55), true)
	_calles()
	_plaza()
	_estacionamiento(Vector3(-48, 0, 0))
	_cancha(Vector3(48, 0, 0))
	_locales(Vector3(0, 0, -48), [["PANADERÍA LA MIGA", Color(0.93, 0.62, 0.36)], ["DISCOS RAYADOS", Color(0.52, 0.42, 0.72)]])
	_locales(Vector3(0, 0, 48), [["BICIS DOÑA RUEDA", Color(0.36, 0.66, 0.62)], ["PIZZA TORCIDA", Color(0.86, 0.36, 0.3)]])
	_torres()
	_borde()
	_cosas()
	_lugares()
	ciudad(196.0, -4.0, Color(0.62, 0.5, 0.56), Color(1.0, 0.86, 0.6))

func _calles() -> void:
	for a in 5: # veredas
		for b in 5:
			var r := _manzana(a, b)
			adorno(Vector3(r.get_center().x, 0.03, r.get_center().y), Vector3(r.size.x, 0.06, r.size.y), VEREDA)
	for c in CALLES:
		for k in 21:
			var x := -100.0 + k * 10.0
			if CALLES.all(func(o): return absf(o - x) > 7.0):
				adorno(Vector3(x, 0.03, c), Vector3(3.6, 0.02, 0.25), AMARILLO)
				adorno(Vector3(c, 0.03, x), Vector3(0.25, 0.02, 3.6), AMARILLO)
		for o in CALLES: # sendas peatonales
			for s in [-1.0, 1.0]:
				for k in 5:
					adorno(Vector3(c - 4.4 + k * 2.2, 0.03, o + 7.4 * s), Vector3(1.0, 0.02, 1.8), BLANCO)
					adorno(Vector3(c + 7.4 * s, 0.03, o - 4.4 + k * 2.2), Vector3(1.8, 0.02, 1.0), BLANCO)
			_semaforo(Vector3(c + 7.6, 0, o + 9.6), 0.0)
			_semaforo(Vector3(c - 7.6, 0, o - 9.6), PI)

func _manzana(a: int, b: int) -> Rect2:
	var bordes := [[-108.0, -78.0], [-66.0, -30.0], [-18.0, 18.0], [30.0, 66.0], [78.0, 108.0]]
	return Rect2(bordes[a][0], bordes[b][0], bordes[a][1] - bordes[a][0], bordes[b][1] - bordes[b][0])

func _semaforo(p: Vector3, giro: float) -> void:
	var b := Basis(Vector3.UP, giro)
	bloque(p, Vector3(0.22, 6.0, 0.22), NOCHE)
	adorno(p + b * Vector3(-2.4, 5.8, 0), Vector3(5.0, 0.16, 0.16), NOCHE)
	adorno(p + b * Vector3(-4.6, 5.2, 0), Vector3(0.45, 1.3, 0.4), AMARILLO.darkened(0.25))
	for k in 3:
		adorno(p + b * Vector3(-4.6, 5.6 - 0.4 * k, 0.22), Vector3(0.28, 0.28, 0.06), [Color(1, 0.25, 0.2), Color(1, 0.8, 0.2), Color(0.3, 1, 0.45)][k], true)

func _arbol(p: Vector3, alto := 4.6) -> void:
	bloque(p, Vector3(0.45, alto * 0.6, 0.45), TRONCO)
	for k in 3:
		var t := alto * (0.62 - 0.15 * k)
		adorno(p + Vector3.UP * alto * (0.6 + 0.2 * k), Vector3(t, alto * 0.24, t), PASTO.darkened(0.12 - 0.09 * k), false, Vector3(0, 0.5 * k + p.x, 0))

func _farol(p: Vector3) -> void:
	bloque(p, Vector3(0.18, 4.4, 0.18), NOCHE)
	adorno(p + Vector3.UP * 4.6, Vector3(0.55, 0.5, 0.55), Color(1.0, 0.9, 0.62), true)

# Un edificio: cuerpo liso, una faja de ventanas por piso, y la terraza con su borde y sus tanques.
func _torre(p: Vector3, tam: Vector3, color: Color, estilo := 0) -> void:
	tam.y *= altura
	bloque(p, tam, color)
	bloque(p, Vector3(tam.x + 0.5, 0.9, tam.z + 0.5), color.darkened(0.35))
	var pisos := int((tam.y - 4.0) / 3.6)
	for n in pisos:
		var y := p.y + 4.6 + n * 3.6
		var luz := VIDRIO if (n * 7 + int(p.x)) % 4 else Color(1.0, 0.86, 0.55)
		for s in [-1.0, 1.0]:
			if estilo == 1: # columnas a la vista
				for k in 3:
					adorno(Vector3(p.x + (k - 1) * tam.x * 0.3, y, p.z + tam.z * 0.5 * s), Vector3(tam.x * 0.2, 2.2, 0.12), luz)
					adorno(Vector3(p.x + tam.x * 0.5 * s, y, p.z + (k - 1) * tam.z * 0.3), Vector3(0.12, 2.2, tam.z * 0.2), luz)
			else:
				adorno(Vector3(p.x, y, p.z + tam.z * 0.5 * s), Vector3(tam.x * 0.88, 1.7, 0.12), luz)
				adorno(Vector3(p.x + tam.x * 0.5 * s, y, p.z), Vector3(0.12, 1.7, tam.z * 0.88), luz)
	var arriba := p + Vector3.UP * tam.y
	for s in [-1.0, 1.0]:
		bloque(arriba + Vector3(0, 0, (tam.z * 0.5 - 0.2) * s), Vector3(tam.x, 0.9, 0.4), color.lightened(0.15))
		bloque(arriba + Vector3((tam.x * 0.5 - 0.2) * s, 0, 0), Vector3(0.4, 0.9, tam.z), color.lightened(0.15))
	bloque(arriba + Vector3(tam.x * 0.2, 0, -tam.z * 0.2), Vector3(3.0, 2.6, 3.0), CEMENTO)
	if estilo == 2: # antena
		bloque(arriba, Vector3(0.5, 9.0, 0.5), NOCHE)
		adorno(arriba + Vector3.UP * 9.2, Vector3(0.7, 0.5, 0.7), Color(1, 0.2, 0.2), true)

func _torres() -> void:
	const C := [Color(0.72, 0.4, 0.32), Color(0.38, 0.5, 0.62), Color(0.84, 0.72, 0.54), Color(0.5, 0.58, 0.52), Color(0.62, 0.48, 0.6), Color(0.78, 0.78, 0.8)]
	for e in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: # las cuatro manzanas altas, con pasajes en el medio
		var o := Vector3(48 * e.x, 0, 48 * e.y)
		var n := int(e.x + 1) + int(e.y + 1) / 2
		_torre(o + Vector3(-9.5, 0, -9.5), Vector3(13, 46 - 5 * n, 13), C[n], n % 3)
		_torre(o + Vector3(9.5, 0, 9), Vector3(13, 30 + 5 * n, 14), C[(n + 2) % 6], (n + 1) % 3)
		_torre(o + Vector3(10, 0, -9.5), Vector3(11, 15 + 2 * n, 12), C[(n + 3) % 6], 1)
		_torre(o + Vector3(-9.5, 0, 9.5), Vector3(12, 21 - 2 * n, 12), C[(n + 4) % 6], 0)
		_arbol(o + Vector3(0, 0, 0.5))
	for a in 5: # el anillo de afuera
		for b in 5:
			if a in [0, 4] or b in [0, 4]:
				var c := _manzana(a, b).get_center()
				var k := a * 5 + b
				if a in [0, 4] and b in [0, 4]: # esquinas: plazoletas
					adorno(Vector3(c.x, 0.05, c.y), Vector3(22, 0.05, 22), PASTO)
					for s in [-1.0, 1.0]:
						_arbol(Vector3(c.x + 7 * s, 0, c.y - 7 * s), 5.5)
					continue
				_torre(Vector3(c.x, 0, c.y), Vector3(17 + 3 * (k % 2), 16 + 4.0 * (k * 3 % 7), 17 + 3 * (k % 3)), C[k % 6], k % 3)

func _plaza() -> void:
	adorno(Vector3(0, 0.05, 0), Vector3(32, 0.05, 32), PASTO)
	for g in [0.0, PI * 0.5]:
		adorno(Vector3(0, 0.09, 0), Vector3(36, 0.04, 3.6), VEREDA.lightened(0.12), false, Vector3(0, g, 0))
	tronco(Vector3.ZERO, 5.2, 5.0, 0.5, CEMENTO, Color(0.4, 0.72, 0.82), 12) # la fuente
	tronco(Vector3(0, 0.5, 0), 1.6, 1.1, 1.4, CEMENTO, CEMENTO.lightened(0.1), 8)
	tronco(Vector3(0, 1.9, 0), 0.5, 0.35, 3.4, BLANCO, BLANCO, 6)
	for k in 4:
		var b := Basis(Vector3.UP, PI * 0.5 * k)
		_arbol(b * Vector3(11, 0, 11), 6.0)
		_arbol(b * Vector3(14, 0, 6.5), 4.6)
		_farol(b * Vector3(6.5, 0, 6.5))
		bloque(b * Vector3(8.5, 0, 3.0), Vector3(0.7, 0.55, 2.4) if k % 2 == 0 else Vector3(2.4, 0.55, 0.7), TRONCO.lightened(0.15))
	bloque(Vector3(-12, 0, 0.0) + Vector3(0, 0, 4.4), Vector3(2.6, 2.6, 2.6), Color(0.86, 0.36, 0.3)) # puesto de diarios
	bloque(Vector3(-12, 2.6, 4.4), Vector3(3.4, 0.25, 3.4), BLANCO)

# Tres losas abiertas con rampas anchas: se sube a pie o en auto.
func _estacionamiento(o: Vector3) -> void:
	for n in 3:
		var y := 4.0 * (n + 1)
		var z := -13.0 if n % 2 == 0 else 7.0
		piso(o.x - 15, o.z - 15, o.x + 15, o.z + 15, y, CEMENTO.lightened(0.05 * n), [Rect2(o.x - 9, o.z + z, 13.0, 6.0)], 0.4)
		if n % 2 == 0:
			rampa(o + Vector3(-9.0, y - 4.0, z + 3.0), o + Vector3(4.0, y, z + 3.0), 5.6, CEMENTO.darkened(0.15))
		else:
			rampa(o + Vector3(4.0, y - 4.0, z + 3.0), o + Vector3(-9.0, y, z + 3.0), 5.6, CEMENTO.darkened(0.15))
		for s in [-1.0, 1.0]:
			bloque(o + Vector3(0, y, 14.8 * s), Vector3(30, 0.8, 0.3), AMARILLO)
			bloque(o + Vector3(14.8 * s, y, 0), Vector3(0.3, 0.8, 30), AMARILLO)
			for x in [-14.0, 14.0]:
				bloque(o + Vector3(x, y - 4.0, 14.0 * s), Vector3(0.8, 3.6, 0.8), CEMENTO.darkened(0.2))
			bloque(o + Vector3(8.0 * s, y - 4.0, 0), Vector3(0.8, 3.6, 0.8), CEMENTO.darkened(0.2))
		for k in 5:
			adorno(o + Vector3(8.0, y + 0.02, -8.0 + k * 4.0), Vector3(5.0, 0.02, 0.15), BLANCO)
	cartel("ESTACIONAMIENTO", o + Vector3(15.2, 10.4, 0), PI * 0.5, AMARILLO, 220)

func _cancha(o: Vector3) -> void:
	adorno(o + Vector3.UP * 0.08, Vector3(28, 0.04, 18), Color(0.75, 0.38, 0.28))
	for s in [-1.0, 1.0]:
		adorno(o + Vector3(0, 0.12, 8.6 * s), Vector3(28, 0.02, 0.2), BLANCO)
		adorno(o + Vector3(13.8 * s, 0.12, 0), Vector3(0.2, 0.02, 17.4), BLANCO)
		bloque(o + Vector3(14.6 * s, 0, 0), Vector3(0.3, 4.2, 0.3), NOCHE)
		bloque(o + Vector3(13.9 * s, 3.4, 0), Vector3(0.15, 1.5, 2.4), BLANCO)
		adorno(o + Vector3(13.3 * s, 3.6, 0), Vector3(0.9, 0.08, 0.9), Color(0.95, 0.42, 0.12))
		for k in 3: # tribuna
			bloque(o + Vector3(0, 0, (11.4 + 1.1 * k) * s), Vector3(20, 0.5 * (k + 1), 1.1), CEMENTO.lightened(0.08 * k))
		_farol(o + Vector3(15.5, 0, 12.0 * s))
	adorno(o + Vector3.UP * 0.12, Vector3(0.2, 0.02, 17.2), BLANCO)

# Dos locales de una planta, con vidriera adelante, puerta atrás y escalera a la terraza.
func _locales(o: Vector3, cuales: Array) -> void:
	var s := -signf(o.z) # la vidriera mira a la plaza
	for k in 2:
		var c := o + Vector3(-8.5 + 17.0 * k, 0, 0)
		var color: Color = cuales[k][1]
		var x0 := c.x - 7.0
		var x1 := c.x + 7.0
		var frente := c.z + 6.0 * s
		var fondo := c.z - 6.0 * s
		muro(Vector2(x0, frente), Vector2(x1, frente), 0, 4.0, color, [[1.0, 4.5, 0.5, 3.0, T.VIDRIO], [6.0, 2.0, 0.0, 2.8, -1], [8.5, 4.5, 0.5, 3.0, T.VIDRIO]])
		muro(Vector2(x0, fondo), Vector2(x1, fondo), 0, 4.0, color, [[6.0, 2.4, 0.0, 2.8, -1]])
		muro(Vector2(x0, c.z - 6.0), Vector2(x0, c.z + 6.0), 0, 4.0, color.darkened(0.1))
		muro(Vector2(x1, c.z - 6.0), Vector2(x1, c.z + 6.0), 0, 4.0, color.darkened(0.1))
		piso(x0 - 0.2, c.z - 6.2, x1 + 0.2, c.z + 6.2, 4.4, color.lightened(0.2), [], 0.4)
		adorno(Vector3(c.x, 3.2, frente + 0.8 * s), Vector3(13, 0.12, 1.6), BLANCO, false, Vector3(0.25 * s, 0, 0))
		cartel(cuales[k][0], Vector3(c.x, 3.75, frente + 0.3 * s), 0.0 if s > 0 else PI, BLANCO, 110)
		bloque(c + Vector3(0, 0, -2.2 * s), Vector3(5.0, 1.0, 0.9), color.darkened(0.35))
		escalera(Vector3(x0 - 0.65 if k == 0 else x1 + 0.65, 0, c.z), 4.4, Vector3.RIGHT if k == 0 else Vector3.LEFT)
	saltos([o + Vector3(-2.6, 4.4, 0), o + Vector3(-0.2, 5.4, 4.5 * -s)], AMARILLO)

func _borde() -> void:
	for e in 4: # la última calle termina en un muro con enredaderas
		var b := Basis(Vector3.UP, PI * 0.5 * e)
		for k in 9:
			bloque(b * Vector3(-96 + k * 24.0, 0, -108.5), Vector3(24.2, 3.4 + 0.5 * (k % 2), 0.8), CEMENTO.darkened(0.1 * (k % 2)), PI * 0.5 * e)

func _cosas() -> void:
	cajas([Vector3(-8, 0, 30), Vector3(-9.3, 0, 30), Vector3(-8.6, 1.2, 30), Vector3(9, 0, -31), Vector3(48, 0, 27), Vector3(49.3, 0, 27), Vector3(-29, 0, 32), Vector3(29, 0, -20), Vector3(28, 0, 20), Vector3(-28, 0, -21),
		Vector3(-40, 12, 6), Vector3(-41.3, 12, 6), Vector3(16.5, 0, 13), Vector3(-16.5, 0, -13), Vector3(3, 0, -39), Vector3(-3, 0, 39), Vector3(80, 0, 20), Vector3(-80, 0, -20), Vector3(20, 0, 80), Vector3(-20, 0, -80)])
	barriles([Vector3(-46, 0, 12), Vector3(-34.5, 8, -4), Vector3(66, 0, -19), Vector3(-67, 0, 20), Vector3(19, 0, 67), Vector3(-19, 0, -67)])
	baldes([Vector3(7.6, 0, 17), Vector3(-7.6, 0, -17), Vector3(17, 0, -7.6), Vector3(-17, 0, 7.6), Vector3(31, 0, 31), Vector3(-31, 0, -31)])
	parapetos([[24, 6], [-24, -6], [6, 24], [-6, -24], [72, 40], [-72, -40]], AMARILLO.darkened(0.1))

func _lugares() -> void:
	var A := Auto.Clase
	vehiculos = [[A.AUTO, Vector3(20.8, 0.3, -46), 0.0], [A.AUTO, Vector3(-20.8, 0.3, 46), PI], [A.AUTO, Vector3(46, 0.3, 75.2), PI * 0.5], [A.AUTO, Vector3(-46, 0.3, -75.2), -PI * 0.5], [A.AUTO, Vector3(-40, 4.3, 3), PI * 0.5],
		[A.MILITAR, Vector3(75.2, 0.3, -46), 0.0], [A.BICI, Vector3(5, 0.3, 15.6), 0.0], [A.BICI, Vector3(-5, 0.3, -15.6), 0.0], [A.MOTO_GP, Vector3(-75.2, 0.2, 46), 0.0], [A.MOTO_GP, Vector3(3, 0.2, 75), PI * 0.5]]
	apariciones = [Vector3(0, 0.2, 14), Vector3(0, 0.2, -14), Vector3(24, 0.2, 40), Vector3(-24, 0.2, -40), Vector3(72, 0.2, 10), Vector3(-72, 0.2, -10), Vector3(10, 0.2, -72), Vector3(-10, 0.2, 72),
		Vector3(72, 0.2, 60), Vector3(-72, 0.2, -60), Vector3(60, 0.2, -24), Vector3(-60, 0.2, 24), Vector3(48, 0.2, 5), Vector3(-36, 8.2, 8), Vector3(24, 0.2, -88), Vector3(-24, 0.2, 88)]
	var P := Objetos.PODERES
	objetos = [[P[0], Vector3(8.5, 0, 8.5)], [P[1], Vector3(-44, 12, -2)], [P[2], Vector3(48, 0, -3)], [P[0], Vector3(-72, 0, 72)], [P[1], Vector3(72, 0, -72)], [P[2], Vector3(-24, 0, -72)],
		[Armas.RIFLE, Vector3(24, 0, 18)], [Armas.RIFLE, Vector3(-72, 0, -30)], [Armas.SUBFUSIL, Vector3(-24, 0, 18)], [Armas.SUBFUSIL, Vector3(72, 0, 30)], [Armas.ESCOPETA, Vector3(-8.5, 0, -45)], [Armas.ESCOPETA, Vector3(8.5, 0, 45)],
		[Armas.BAZOOCA, Vector3(8.5, 4.4, -48)], [Armas.BAZOOCA, Vector3(-8.5, 4.4, 48)], [Armas.LANZAGRANADAS, Vector3(-38, 8, -2)], [Armas.MINIGUN, Vector3(-52, 12, 10)], [Armas.HACHA, Vector3(-56, 0, 0)], [Armas.BATE, Vector3(40, 0, 4)], [Armas.ESPADA, Vector3(48, 0, 50)],
		[Objetos.BOTIQUIN, Vector3(10, 0, -45)], [Objetos.BOTIQUIN, Vector3(-10, 0, 45)], [Objetos.BOTIQUIN, Vector3(72, 0, -20)], [Objetos.BOTIQUIN, Vector3(-60, 4, 4)], [Objetos.BOTIQUIN, Vector3(-72, 0, 30)],
		[Objetos.MUNICION, Vector3(24, 0, -24)], [Objetos.MUNICION, Vector3(-24, 0, 60)], [Objetos.MUNICION, Vector3(60, 0, 72)], [Objetos.MUNICION, Vector3(-60, 0, -72)], [Objetos.CHALECO, Vector3(24, 0, 72)], [Objetos.CHALECO, Vector3(-40, 8, 10)]]
