extends Mapa
# "Circuito": una pista de carreras para ir a doscientos, con boxes, tribunas llenas y pasarela.
# En una moto o un auto se cuenta el tiempo de cada vuelta (ver cronometro.gd).
const PASTO := Color(0.4, 0.6, 0.3)
const ASFALTO := Color(0.27, 0.28, 0.32)
const GRIS := Color(0.62, 0.64, 0.68)
const BLANCO := Color(0.95, 0.95, 0.93)
const ROJO := Color(0.86, 0.17, 0.15)
const AZUL := Color(0.16, 0.34, 0.68)
const AVISO := Color(0.98, 0.78, 0.14)
const GRAVA := Color(0.78, 0.7, 0.54)
const HIERRO := Color(0.24, 0.26, 0.3)
const MEDIO := 7.5 # medio ancho de la pista
const CURVAS := [Vector2(0, 84), Vector2(60, 84), Vector2(118, 82), Vector2(156, 62), Vector2(158, 26), Vector2(128, 6), Vector2(92, 8), Vector2(68, -14), Vector2(82, -48), Vector2(116, -62), Vector2(116, -94), Vector2(72, -104), Vector2(8, -102), Vector2(-34, -84),
	Vector2(-42, -46), Vector2(-74, -24), Vector2(-104, -48), Vector2(-128, -84), Vector2(-160, -72), Vector2(-168, -20), Vector2(-164, 44), Vector2(-134, 78), Vector2(-60, 84)]

func armar() -> void:
	zona = Rect2(-206, -140, 412, 280)
	vista = Vector3(150, 80, 0)
	lado_zona = 145.0
	baldosa = 24.0
	lejos = 620.0
	con_auto = false
	con_cohetes = true
	bots_manejan = true
	misiles_heli = true
	paso_rutas = 3.0
	cielo = Color(0.46, 0.74, 0.96)
	ambiente = Color(0.86, 0.9, 1.0)
	fuerza_ambiente = 0.55
	sol_color = Color(1.0, 0.96, 0.86)
	sol_fuerza = 0.85
	sol_giro = Vector3(-52, 30, 0)
	poner_cupula(Vector3(0, -120, 0), 290.0)
	piso(-222, -156, 222, 156, 0, PASTO, [], 1.0)
	_trazado()
	_pista()
	_borde()
	_largada()
	_boxes()
	_paddock()
	_tribunas()
	_pasarela(70.0)
	_reparos()
	_lugares()

# Une los puntos con una curva suave y la parte en tramos parejos.
func _trazado() -> void:
	var fino := PackedVector3Array()
	var n := CURVAS.size()
	for i in n:
		var p := [CURVAS[(i - 1 + n) % n], CURVAS[i], CURVAS[(i + 1) % n], CURVAS[(i + 2) % n]]
		for k in 40:
			var q: Vector2 = (p[1] as Vector2).cubic_interpolate(p[2], p[0], p[3], k / 40.0)
			fino.append(Vector3(q.x, 0, q.y))
	var largo := 0.0
	for i in fino.size():
		largo += fino[i].distance_to(fino[(i + 1) % fino.size()])
	var paso := largo / roundi(largo / 6.5)
	pista.append(fino[0])
	var falta := paso
	for i in fino.size():
		var a := fino[i]
		var b := fino[(i + 1) % fino.size()]
		var d := a.distance_to(b)
		var va := 0.0
		while d - va >= falta:
			va += falta
			falta = paso
			if a.lerp(b, va / d).distance_to(fino[0]) > paso * 0.6 or pista.size() < 5:
				pista.append(a.lerp(b, va / d))
		falta -= d - va

# Cuánto dobla en ese punto; el signo dice para qué lado.
func _curva(i: int) -> float:
	var n := pista.size()
	var a := pista[i] - pista[(i - 2 + n) % n]
	var b := pista[(i + 2) % n] - pista[i]
	return a.signed_angle_to(b, Vector3.UP) / a.length()

func _pista() -> void:
	cinta(pista, -MEDIO - 6.0, MEDIO + 6.0, 0.012, PASTO.lightened(0.07), PASTO.darkened(0.05), 2)
	cinta(pista, -MEDIO, MEDIO, 0.03, ASFALTO)
	for s in [-MEDIO + 0.35, MEDIO - 0.6]:
		cinta(pista, s, s + 0.25, 0.045, BLANCO)
	for s in [-MEDIO - 1.1, MEDIO]:
		cinta(pista, s, s + 1.1, 0.04, ROJO, BLANCO, 1)
	var n := pista.size()
	for i in n: # goma pegada antes de las curvas, y gomas apiladas afuera
		var c := _curva(i)
		var d := (pista[(i + 1) % n] - pista[(i - 1 + n) % n]).normalized()
		var lado := d.cross(Vector3.UP)
		var giro := atan2(-d.x, -d.z)
		if absf(_curva((i + 5) % n)) > 0.022:
			for s in [-1.6, 1.4]:
				adorno(pista[i] + lado * s + Vector3.UP * 0.04, Vector3(0.45, 0.012, 6.6), ASFALTO.darkened(0.3), false, Vector3(0, giro, 0))
		if absf(c) > 0.024:
			var afuera := lado * signf(c)
			adorno(pista[i] + afuera * (MEDIO + 5.0) + Vector3.UP * 0.02, Vector3(7.6, 0.02, 8.0), GRAVA, false, Vector3(0, giro, 0))
			if i % 2 == 0:
				var p := pista[i] + afuera * (MEDIO + 10.0)
				if zona.grow(-3.0).has_point(Vector2(p.x, p.z)):
					bloque(p, Vector3(1.2, 1.15, 5.6), Color(0.12, 0.12, 0.13), giro)
					adorno(p + Vector3.UP * 1.0, Vector3(1.24, 0.32, 5.62), ROJO if i % 4 == 0 else BLANCO, false, Vector3(0, giro, 0))

func _borde() -> void:
	for l in [[Vector2(-206, -140), Vector2(206, -140)], [Vector2(-206, 140), Vector2(206, 140)], [Vector2(-206, -140), Vector2(-206, 140)], [Vector2(206, -140), Vector2(206, 140)]]:
		var a: Vector2 = l[0]
		var b: Vector2 = l[1]
		var n := roundi(a.distance_to(b) / 20.0)
		for k in n:
			var c := a.lerp(b, (k + 0.5) / n)
			var largo := a.distance_to(b) / n + 0.1
			var en_x := absf(b.x - a.x) > 1.0
			bloque(Vector3(c.x, 0, c.y), Vector3(largo, 3.0, 1.0) if en_x else Vector3(1.0, 3.0, largo), [AZUL, BLANCO, ROJO][k % 3])
	var r := RandomNumberGenerator.new()
	r.seed = 4
	dibujo(Vector3(1200, 0.4, 1200), Transform3D(Basis.IDENTITY, Vector3(0, -1.6, 0)), PASTO.lerp(cielo, 0.25), true)
	for k in 40: # sierras y árboles de fondo
		var g := TAU * k / 40.0
		var lejos_ := r.randf_range(300, 370)
		var alto := r.randf_range(18, 52)
		dibujo(Vector3(r.randf_range(50, 80), alto, 24), Transform3D(Basis(Vector3.UP, -g + PI / 2), Vector3(cos(g) * lejos_, alto * 0.42, sin(g) * lejos_)), Color(0.3, 0.5, 0.42).lerp(cielo, r.randf_range(0.25, 0.55)), true)
	for k in 90:
		var g := TAU * k / 90.0 + r.randf() * 0.05
		var p := Vector3(cos(g) * 232.0, 0, sin(g) * 166.0)
		if absf(p.x) > 210.0 or absf(p.z) > 144.0:
			var alto := r.randf_range(5, 9)
			adorno(p + Vector3.UP * alto * 0.5, Vector3(0.8, alto, 0.8), Color(0.4, 0.28, 0.2))
			adorno(p + Vector3.UP * alto, Vector3(5, alto * 0.8, 5), Color(0.24, 0.46, 0.22).lightened(r.randf() * 0.14), false, Vector3(0, r.randf(), 0))

func _largada() -> void:
	for k in 10: # bandera a cuadros
		for j in 2:
			adorno(Vector3(j * 1.0, 0.05, 84 - MEDIO + 0.75 + k * 1.5), Vector3(1.0, 0.02, 1.5), BLANCO if (k + j) % 2 else Color(0.06, 0.06, 0.07))
	for k in 8: # cajones de salida
		var p := Vector3(-7.0 - k * 5.0, 0.05, 84 + (3.0 if k % 2 else -3.0))
		adorno(p, Vector3(0.2, 0.02, 3.0), BLANCO)
		for s in [-1.4, 1.4]:
			adorno(p + Vector3(-1.0, 0, s), Vector3(2.2, 0.02, 0.2), BLANCO)
	for s in [-1.0, 1.0]:
		bloque(Vector3(3, 0, 84 + s * 10.0), Vector3(1.2, 8.0, 1.2), HIERRO)
	bloque(Vector3(3, 7.2, 84), Vector3(1.6, 2.2, 21.4), ROJO)
	for k in 5: # semáforo
		adorno(Vector3(2.1, 7.6, 80 + k * 2.0), Vector3(0.2, 1.0, 1.0), Color(0.08, 0.08, 0.09))
		adorno(Vector3(1.97, 7.6, 80 + k * 2.0), Vector3(0.1, 0.62, 0.62), Color(0.25, 1.0, 0.35), true)
	cartel("GRAN PREMIO TRIFULCA", Vector3(2.0, 9.9, 84), -PI * 0.5, AVISO, 300)

const FONDO := 52.0 # la pared de atrás de los boxes
func _boxes() -> void:
	adorno(Vector3(0, 0.02, 67.5), Vector3(170, 0.02, 7), ASFALTO.lightened(0.1)) # calle de boxes
	piso(-48, FONDO, 48, 64, 5.0, BLANCO.darkened(0.12), [], 0.5)
	for k in 9: # paredes entre box y box
		var x := -48.0 + k * 12.0
		bloque(Vector3(x, 0, 58), Vector3(0.5, 4.5, 12), GRIS)
		if k < 8:
			var c: Color = [ROJO, AZUL, AVISO, Color(0.2, 0.62, 0.4), Color(0.6, 0.3, 0.7), Color(0.95, 0.5, 0.15), Color(0.2, 0.7, 0.8), Color(0.3, 0.3, 0.34)][k]
			adorno(Vector3(x + 6, 4.6, 64.05), Vector3(11.6, 0.85, 0.1), c)
			adorno(Vector3(x + 6, 0.03, 58), Vector3(11.4, 0.02, 11.6), c.lerp(GRIS, 0.65))
			if k % 2: # al fondo, salida al paddock o pared con ventana
				muro(Vector2(x + 0.25, FONDO + 0.2), Vector2(x + 11.75, FONDO + 0.2), 0, 4.5, GRIS.lightened(0.1), [[4.5, 2.6, 0, 2.6, -1]])
			else:
				muro(Vector2(x + 0.25, FONDO + 0.2), Vector2(x + 11.75, FONDO + 0.2), 0, 4.5, GRIS.lightened(0.1), [[2, 7, 1.0, 2.6, T.VIDRIO]])
			bloque(Vector3(x + 2.0, 0, 54.2), Vector3(2.4, 1.0, 1.0), c.darkened(0.2)) # banco de herramientas
	for z in [FONDO + 0.1, 63.9]:
		for t in ([[-48.0, -24.0], [-20.0, 20.0], [24.0, 48.0]] if z > 60.0 else [[-48.0, 48.0]]):
			baranda(Vector3(t[0], 5, z), Vector3(t[1], 5, z), GRIS)
	for s in [-1.0, 1.0]: # a la terraza de los boxes
		rampa(Vector3(62.5 * s, 0, 58), Vector3(48 * s, 5, 58), 4.0, GRIS.darkened(0.1))
	parapetos([[-30, 57], [0, 60], [30, 57]], BLANCO, 5.0)
	for x in [-36.0, 12.0]: # sala de tiempos
		bloque(Vector3(x, 5, 54.0), Vector3(8, 2.8, 3.2), AZUL.lightened(0.1))
		adorno(Vector3(x, 6.7, 55.64), Vector3(7.2, 1.0, 0.08), Color(0.2, 0.3, 0.4))
	# Muro de boxes, con pasos
	for t in [[-80, -52], [-46, -18], [-12, 16], [22, 50], [56, 60]]:
		bloque(Vector3((t[0] + t[1]) * 0.5, 0, 72.5), Vector3(t[1] - t[0], 1.15, 0.6), BLANCO)
		adorno(Vector3((t[0] + t[1]) * 0.5, 0.8, 72.5), Vector3(t[1] - t[0], 0.3, 0.64), ROJO)

func _paddock() -> void:
	adorno(Vector3(0, 0.02, 34), Vector3(130, 0.02, 32), ASFALTO.lightened(0.16))
	for k in 6: # camiones de los equipos
		var x := -52.0 + k * 20.0
		var c: Color = [ROJO, AZUL, AVISO, Color(0.2, 0.62, 0.4), Color(0.6, 0.3, 0.7), Color(0.95, 0.5, 0.15)][k]
		bloque(Vector3(x, 0.7, 28), Vector3(3.0, 3.2, 11), c)
		bloque(Vector3(x, 0.5, 36), Vector3(2.8, 2.6, 2.8), BLANCO)
		adorno(Vector3(x, 2.2, 37.45), Vector3(2.4, 0.9, 0.06), Color(0.2, 0.28, 0.36))
		adorno(Vector3(x, 2.4, 28), Vector3(3.06, 0.6, 11.04), BLANCO)
		for z in [24.5, 31.5, 36.0]:
			bloque(Vector3(x, 0, z), Vector3(2.9, 0.75, 1.1), Color(0.12, 0.12, 0.13))
	for x in [-42.0, -2.0, 38.0]: # carpas
		piso(x - 4, 24, x + 4, 32, 3.4, BLANCO, [], 0.15)
		for a in [-3.8, 3.8]:
			for b in [24.2, 31.8]:
				bloque(Vector3(x + a, 0, b), Vector3(0.2, 3.25, 0.2), GRIS)
		bloque(Vector3(x, 0, 28), Vector3(3.4, 0.9, 1.0), GRIS.darkened(0.2))
	# Podio, y la torre de control con escalera
	for t in [[0.0, 1.5, "1"], [-3.0, 1.0, "2"], [3.0, 0.6, "3"]]:
		bloque(Vector3(t[0], 0, 12), Vector3(3, t[1], 3), AVISO if t[0] == 0.0 else GRIS)
	bloque(Vector3(0, 0, 9.5), Vector3(12, 5, 0.6), AZUL)
	cartel("PODIO", Vector3(0, 3.8, 9.9), 0.0, AVISO, 200)
	bloque(Vector3(-70, 0, 52), Vector3(6, 13, 6), BLANCO.darkened(0.06))
	for y in [4.0, 7.5, 11.0]:
		adorno(Vector3(-70, y, 52), Vector3(6.08, 1.3, 6.08), Color(0.18, 0.28, 0.38))
	piso(-75, 47, -65, 57, 13.4, GRIS, [Rect2(-71, 55, 2, 1.6)], 0.4)
	escalera(Vector3(-70, 0, 55.45), 13.4, Vector3.FORWARD, HIERRO.lightened(0.3))
	parapetos([[-70, 49.5], [-73, 52]], BLANCO, 13.4)

# Gradas con gente. Se pueden trepar escalón por escalón. frente: hacia dónde miran.
func _tribuna(o: Vector3, giro: float, largo: float, filas: int, color: Color, techo := true) -> void:
	var b := Basis(Vector3.UP, giro)
	var r := RandomNumberGenerator.new()
	r.seed = int(o.x * 7.0 + o.z)
	for s in [-1.0, 1.0]: # baranda, con la entrada en el medio
		bloque(o + b * Vector3((largo * 0.25 + 0.9) * s, 0, 0.1), Vector3(largo * 0.5 - 1.8, 0.9, 0.3), BLANCO, giro)
	for f in filas:
		var c := o + b * Vector3(0, 0, 1.2 + f * 1.5)
		bloque(c, Vector3(largo, 0.5 * (f + 1), 1.5), GRIS.darkened(0.05 * (f % 2)), giro)
		for k in int(largo / 0.95):
			var x := (k + 0.5) * 0.95 - largo * 0.5
			if absf(x) < 1.6 or absf(absf(x) - largo * 0.33) < 0.9: # pasillos
				if absf(x) < 1.6 and k % 2 == 0:
					adorno(c + b * Vector3(x, 0.5 * (f + 1) + 0.01, -0.62), Vector3(1.0, 0.02, 0.2), AVISO, false, Vector3(0, giro, 0))
				continue
			adorno(c + b * Vector3(x, 0.5 * (f + 1) + 0.16, 0.3), Vector3(0.7, 0.3, 0.6), color, false, Vector3(0, giro, 0))
			if r.randf() < 0.72:
				var p := c + b * Vector3(x, 0.5 * (f + 1) + 0.3, 0.3)
				var salta := r.randf_range(0.0, 0.34)
				var ropa := Color.from_hsv(r.randf(), r.randf_range(0.4, 0.8), r.randf_range(0.5, 0.95))
				adorno(p + Vector3.UP * (0.36 + salta), Vector3(0.46, 0.72, 0.3), ropa, false, Vector3(0, giro + r.randf_range(-0.3, 0.3), 0))
				adorno(p + Vector3.UP * (0.9 + salta), Vector3(0.27, 0.3, 0.27), Color(0.86, 0.66, 0.5).darkened(r.randf() * 0.45), false, Vector3(0, giro, 0))
				if r.randf() < 0.3: # brazos arriba
					for s in [-0.27, 0.27]:
						adorno(p + Vector3.UP * (1.0 + salta) + b * Vector3(s, 0, 0), Vector3(0.12, 0.62, 0.12), ropa.lightened(0.1), false, Vector3(0, giro, 0))
	var fondo := 1.2 + filas * 1.5
	var alto := 0.5 * filas
	bloque(o + b * Vector3(0, 0, fondo), Vector3(largo, alto + 1.2, 0.4), color, giro)
	if techo:
		bloque_t(Vector3(largo + 2.0, 0.3, fondo + 2.0), Transform3D(b * Basis(Vector3.RIGHT, -0.08), o + b * Vector3(0, alto + 4.6, fondo * 0.5)), BLANCO)
		for k in 5:
			var x := lerpf(-largo * 0.5 + 0.5, largo * 0.5 - 0.5, k / 4.0)
			adorno(o + b * Vector3(x, (alto + 4.6) * 0.5, fondo - 0.5), Vector3(0.4, alto + 4.6, 0.4), HIERRO, false, Vector3(0, giro, 0))
		for k in 7:
			adorno(o + b * Vector3(lerpf(-largo * 0.5, largo * 0.5, k / 6.0), alto + 5.8, 0.4), Vector3(0.1, 2.2, 0.1), HIERRO)
			adorno(o + b * Vector3(lerpf(-largo * 0.5, largo * 0.5, k / 6.0) + 0.8, alto + 6.4, 0.4), Vector3(1.5, 0.9, 0.05), [ROJO, AVISO, AZUL][k % 3], false, Vector3(0, giro, 0))

func _tribunas() -> void:
	for t in [[-78.0, ROJO], [-25.0, AZUL], [28.0, AVISO.darkened(0.1)], [106.0, ROJO]]:
		_tribuna(Vector3(t[0], 0, 104), 0.0, 44.0 if t[0] < 100.0 else 30.0, 9, t[1])
	_tribuna(Vector3(182, 0, 36), PI * 0.5, 50.0, 7, AZUL)
	_tribuna(Vector3(30, 0, -118), PI, 60.0, 7, ROJO)
	_tribuna(Vector3(-186, 0, 6), -PI * 0.5, 60.0, 7, AVISO.darkened(0.1))
	_tribuna(Vector3(-98, 0, -8), 0.0, 36.0, 6, AZUL, false)
	for t in [["NAFTA TRUENO", Vector3(-110, 5, -114), 0.0, ROJO], ["GOMAS EL OSO", Vector3(134, 5, -20), -PI * 0.5, AZUL], ["BUJÍAS CHISPA", Vector3(-14, 5, -66), PI * 0.5, AVISO]]: # carteles inventados
		var b := Basis(Vector3.UP, t[2])
		for s in [-6.0, 6.0]:
			bloque(t[1] * Vector3(1, 0, 1) + b * Vector3(s, 0, 0), Vector3(0.5, 3.4, 0.5), HIERRO, t[2])
		bloque(t[1] + Vector3.DOWN * 1.6, Vector3(15, 3.2, 0.4), t[3], t[2])
		cartel(t[0], t[1] + b * Vector3(0, 0, 0.25), t[2], BLANCO, 190)

# Puente para cruzar la recta a pie
func _pasarela(x: float) -> void:
	piso(x - 2, 70, x + 2, 98, 6.0, GRIS, [], 0.5)
	for s in [-2.0, 2.0]:
		baranda(Vector3(x + s, 6, 70), Vector3(x + s, 6, 98), ROJO)
		for z in [73.5, 95.0]:
			bloque(Vector3(x + s * 0.85, 0, z), Vector3(0.6, 5.5, 0.6), HIERRO)
	adorno(Vector3(x - 2.15, 5.7, 84), Vector3(0.1, 1.4, 24), AVISO)
	adorno(Vector3(x + 2.15, 5.7, 84), Vector3(0.1, 1.4, 24), AVISO)
	rampa(Vector3(x, 0, 53), Vector3(x, 6, 70), 3.6, GRIS.darkened(0.12))
	rampa(Vector3(x, 0, 115), Vector3(x, 6, 98), 3.6, GRIS.darkened(0.12))

func _reparos() -> void:
	loma(Vector3(14, 0, -50), 0.0, 11, 15, 3, 3.2, GRAVA.darkened(0.1)) # atajos por el pasto, volando
	loma(Vector3(-120, 0, 8), PI * 0.5, 11, 15, 3, 3.2, GRAVA.darkened(0.1))
	loma(Vector3(104, 0, 44), PI * 0.5, 10, 14, 3, 3.0, GRAVA.darkened(0.1))
	parapetos([[-30, 2], [30, 0], [0, -20], [44, -34], [-8, -44], [60, 28], [-84, 34], [-104, 30], [92, -26], [96, 40], [-140, -30], [-140, 30], [-70, -60], [-60, -100], [138, -60], [150, -100], [-88, -112], [130, 104], [-120, 104]], BLANCO)
	for t in [[Vector3(-52, 0, 4), 0.0], [Vector3(38, 0, -70), PI * 0.5], [Vector3(-134, 0, -14), 0.4]]: # autos de carrera chocados
		_chocado(t[0], t[1])
	cajas([Vector3(-20, 0, 40), Vector3(-21.3, 0, 40), Vector3(-20.6, 1.2, 40), Vector3(24, 0, 20), Vector3(50, 0, -62), Vector3(51.3, 0, -62), Vector3(-90, 0, 48), Vector3(110, 0, 34), Vector3(-34, 0, 56), Vector3(14, 0, 56), Vector3(-148, 0, 96), Vector3(-6, 0, -74)])
	barriles([Vector3(-43, 0, 54), Vector3(-7, 0, 54), Vector3(40, 0, 54), Vector3(41, 0, 55), Vector3(60, 0, 20), Vector3(-60, 0, 22), Vector3(100, 0, -30), Vector3(-100, 0, 66)])
	tanques([Vector3(56, 0, 40), Vector3(-62, 0, 40)])
	saltos([Vector3(-32, 3.9, 27), Vector3(-28.5, 5.4, 27), Vector3(-25.0, 6.8, 27)], AVISO)

func _chocado(o: Vector3, g: float) -> void:
	bloque(o, Vector3(1.9, 0.9, 4.6), Color(0.2, 0.62, 0.4), g)
	bloque(o + Basis(Vector3.UP, g) * Vector3(0, 0.9, 0.4), Vector3(1.5, 0.6, 2.0), Color(0.2, 0.28, 0.36), g)
	adorno(o + Basis(Vector3.UP, g) * Vector3(0, 1.5, 2.2), Vector3(2.0, 0.1, 0.5), Color(0.12, 0.12, 0.13), false, Vector3(0, g, 0))
	fuegos([o + Basis(Vector3.UP, g) * Vector3(2.4, 0, -1.6)])

func _lugares() -> void:
	var A := Auto.Clase
	for k in 8:
		vehiculos.append([A.MOTO_GP, Vector3(-9.0 - k * 5.0, 0.2, 84 + (3.0 if k % 2 else -3.0)), -PI * 0.5])
	vehiculos.append_array([[A.MOTO_GP, Vector3(-18, 0.2, 60), PI], [A.MOTO_GP, Vector3(30, 0.2, 60), PI], [A.MOTO_GP, Vector3(60, 0.2, -90), PI * 0.5], [A.MOTO_GP, Vector3(-150, 0.2, 10), PI],
		[A.AUTO, Vector3(-60, 0.3, 67.5), -PI * 0.5], [A.AUTO, Vector3(100, 0.3, -76), 0.0], [A.BUGGY, Vector3(-90, 0.3, 66), -PI * 0.5], [A.MILITAR, Vector3(76, 0.3, 40), PI],
		[A.COHETE, Vector3(-8, 5.1, 57), 0.0], [A.COHETE, Vector3(-68, 13.5, 53), 0.0], [A.HELICOPTERO, Vector3(-104, 0.1, 82 - 64), 0.0]])
	adorno(Vector3(-104, 0.03, 18), Vector3(12, 0.02, 12), ASFALTO)
	apariciones = [Vector3(-48, 0.2, 76), Vector3(20, 0.2, 76), Vector3(-30, 0.2, 60), Vector3(18, 0.2, 60), Vector3(-12, 0.2, 22), Vector3(48, 0.2, 34), Vector3(-72, 0.2, 34), Vector3(100, 0.2, 96), Vector3(140, 0.2, 40),
		Vector3(60, 0.2, -36), Vector3(46, 0.2, -88), Vector3(-10, 0.2, -86), Vector3(-60, 0.2, -52), Vector3(-116, 0.2, -30), Vector3(-146, 0.2, -4), Vector3(-146, 0.2, 60), Vector3(20, 0.2, -30), Vector3(-26, 0.2, -16)]
	objetos = [[Armas.RIFLE, Vector3(-42, 0, 74)], [Armas.SUBFUSIL, Vector3(26, 0, 76)], [Armas.ESCOPETA, Vector3(-32, 0, 62)], [Armas.SUBFUSIL, Vector3(20, 0, 62)], [Armas.HACHA, Vector3(-6, 0, 60)], [Armas.BATE, Vector3(42, 0, 60)],
		[Armas.BAZOOCA, Vector3(0, 5, 57)], [Armas.MINIGUN, Vector3(-72, 13.4, 55)], [Armas.LANZAGRANADAS, Vector3(70, 6, 84)], [Armas.LANZALLAMAS, Vector3(0, 0, 20)], [Armas.RIFLE, Vector3(52, 0, 34)], [Armas.ESCOPETA, Vector3(-74, 0, 30)],
		[Armas.RIFLE, Vector3(-25, 3.5, 114.2)], [Armas.SUBFUSIL, Vector3(64, 0, -34)], [Armas.RIFLE, Vector3(42, 0, -84)], [Armas.ESCOPETA, Vector3(-8, 0, -90)], [Armas.SUBFUSIL, Vector3(-62, 0, -56)], [Armas.RIFLE, Vector3(-118, 0, -26)], [Armas.SUBFUSIL, Vector3(-148, 0, 56)], [Armas.BAZOOCA, Vector3(28, 0, -6)], [Armas.ESPADA, Vector3(-30, 0, -20)],
		[Objetos.BOTIQUIN, Vector3(-8, 0, 40)], [Objetos.BOTIQUIN, Vector3(80, 0, -20)], [Objetos.BOTIQUIN, Vector3(-80, 0, -70)], [Objetos.BOTIQUIN, Vector3(130, 0, 60)], [Objetos.BOTIQUIN, Vector3(-130, 0, 40)], [Objetos.BOTIQUIN, Vector3(-28, 5, 60)],
		[Objetos.MUNICION, Vector3(30, 0, 40)], [Objetos.MUNICION, Vector3(10, 0, -72)], [Objetos.MUNICION, Vector3(-140, 0, -50)], [Objetos.MUNICION, Vector3(92, 0, 92)], [Objetos.MUNICION, Vector3(-90, 0, 40)],
		[Objetos.CHALECO, Vector3(40, 5, 60)], [Objetos.CHALECO, Vector3(-40, 0, -4)], [Objetos.CHALECO, Vector3(100, 0, -84)]]
