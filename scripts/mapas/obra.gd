extends Mapa
# "Obra": un edificio a medio hacer, otro por demoler, un pozo y una grúa. Las máquinas andan por el medio
# y una calle da toda la vuelta: ahí las motos llegan a fondo.
const TIERRA := Color(0.62, 0.47, 0.33)
const BARRO := Color(0.5, 0.36, 0.25)
const CEMENTO := Color(0.66, 0.66, 0.66)
const ASFALTO := Color(0.3, 0.31, 0.34)
const HIERRO := Color(0.32, 0.34, 0.38)
const AVISO := Color(0.97, 0.7, 0.12)
const NARANJA := Color(0.95, 0.42, 0.12)
const BLANCO := Color(0.94, 0.93, 0.9)
const CELESTE := Color(0.32, 0.55, 0.68)
const L := T.LADRILLO
const M := T.TABIQUE
const POZO := Rect2(18, 22, 50, 38)
const HONDO := 5.0

func armar() -> void:
	zona = Rect2(-108, -108, 216, 216)
	vista = Vector3(105, 62, 3)
	lado_zona = 110.0
	baldosa = 13.0
	lejos = 420.0
	con_auto = false
	con_cohetes = true
	bots_manejan = true
	misiles_heli = true
	paso_rutas = 2.0
	cielo = Color(0.62, 0.8, 0.93)
	ambiente = Color(0.84, 0.86, 1.0)
	fuerza_ambiente = 0.55
	sol_color = Color(1.0, 0.95, 0.82)
	sol_fuerza = 0.85
	sol_giro = Vector3(-50, 40, 0)
	poner_cupula(Vector3(0, -40, 0), 172.0)
	piso(-126, -126, 126, 126, 0, TIERRA, [POZO], 1.0)
	dibujo(Vector3(900, 0.4, 900), Transform3D(Basis.IDENTITY, Vector3(0, -7.0, 0)), Color(0.55, 0.6, 0.56), true)
	_calle()
	_cerca()
	_edificio()
	_viejo()
	_pozo()
	_grua()
	_oficinas()
	_materiales()
	_lugares()
	ciudad(190.0, -4.0, Color(0.56, 0.63, 0.72), Color(0.82, 0.88, 0.92))

# Vuelta entera de asfalto, con las esquinas redondeadas
func _calle() -> void:
	var p := PackedVector3Array()
	const LEJOS := 92.0
	const RADIO := 26.0
	for e in 4:
		var b := Basis(Vector3.UP, PI * 0.5 * e)
		for k in 8:
			p.append(b * Vector3(lerpf(-LEJOS + RADIO, LEJOS - RADIO, k / 8.0), 0, LEJOS))
		for k in 7:
			var g := PI * 0.5 * k / 7.0
			p.append(b * Vector3(LEJOS - RADIO + sin(g) * RADIO, 0, LEJOS - RADIO + cos(g) * RADIO))
	cinta(p, -8.0, 8.0, 0.03, ASFALTO)
	cinta(p, -0.15, 0.15, 0.05, BLANCO, ASFALTO, 1)
	for s in [-7.6, 7.3]:
		cinta(p, s, s + 0.3, 0.05, AVISO)
	for t in [[Vector3(-60, 0, 66), Vector2(9, 38)], [Vector3(66, 0, -12), Vector2(38, 9)], [Vector3(-2, 0, -62), Vector2(9, 46)]]: # entradas
		adorno(t[0] + Vector3.UP * 0.045, Vector3(t[1].x, 0.02, t[1].y), ASFALTO.lightened(0.06))
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for k in 60: # huellas y manchas de barro
		var o := Vector3(r.randf_range(-78, 78), 0.012, r.randf_range(-78, 78))
		if not POZO.grow(9.0).has_point(Vector2(o.x, o.z)):
			adorno(o, Vector3(r.randf_range(3, 9), 0.02, r.randf_range(2, 6)), BARRO.lightened(r.randf_range(0.0, 0.16)), false, Vector3(0, r.randf() * TAU, 0))

func _cerca() -> void:
	for e in 4:
		var b := Basis(Vector3.UP, PI * 0.5 * e)
		for k in 12:
			var c := b * Vector3(-99 + k * 18.0, 0, -109)
			bloque(c, Vector3(18.2, 4.0 + 0.4 * (k % 2), 0.8), CELESTE.darkened(0.08 * (k % 2)) if k % 4 else NARANJA, PI * 0.5 * e)
			adorno(c + b * Vector3(0, 0.6, 0.45), Vector3(18.2, 0.7, 0.05), AVISO, false, Vector3(0, PI * 0.5 * e, 0))
	for t in [["DEMOLEMOS Y PREGUNTAMOS DESPUÉS", Vector3(0, 6.0, -108.4), 0.0], ["PELIGRO: HOMBRES PELEANDO", Vector3(0, 6.0, 108.4), PI]]:
		cartel(t[0], t[1], t[2], AVISO, 260)

# Cinco losas, columnas y casi ninguna pared: se pelea por pisos. Una rampa ancha sube al primero en moto o con máquina.
const X0 := -56.0
const X1 := -12.0
const Z0 := -44.0
const Z1 := -14.0
func _edificio() -> void:
	bloque(Vector3((X0 + X1) * 0.5, 0, (Z0 + Z1) * 0.5), Vector3(X1 - X0, 0.03, Z1 - Z0), CEMENTO.darkened(0.1))
	for n in 4:
		var y := 4.0 * (n + 1)
		var hx := X0 + 5.0 if n % 2 == 0 else X1 - 14.0
		var tapa := n < 3
		piso(X0, Z0, X1, Z1, y, CEMENTO.lightened(0.03 * n), [Rect2(hx, Z0 + 2.0, 9.0, 3.4)] if tapa or n == 3 else [], 0.4)
		rampa(Vector3(hx, y - 4.0, Z0 + 3.7), Vector3(hx + 9.0, y, Z0 + 3.7), 3.0, HIERRO.lightened(0.12))
		for i in 7: # columnas
			for j in 4:
				var c := Vector3(lerpf(X0 + 0.6, X1 - 0.6, i / 6.0), y - 4.0, lerpf(Z0 + 0.6, Z1 - 0.6, j / 3.0))
				if (n == 0 and i == 6 and j in [1, 2]) or (absf(c.x - hx - 4.5) < 5.6 and absf(c.z - Z0 - 3.7) < 2.2):
					continue
				bloque(c, Vector3(0.7, 3.6, 0.7), CEMENTO.darkened(0.12))
	for i in 7: # los fierros que esperan el piso que sigue
		for j in 4:
			for s in [Vector3(-0.2, 0, 0.2), Vector3(0.2, 0, -0.2)]:
				adorno(Vector3(lerpf(X0 + 0.6, X1 - 0.6, i / 6.0), 16.8, lerpf(Z0 + 0.6, Z1 - 0.6, j / 3.0)) + s, Vector3(0.06, 1.7, 0.06), NARANJA.darkened(0.4))
	# Rampa ancha de tierra apisonada
	rampa(Vector3(X1 + 17.0, 0, -29), Vector3(X1, 4.0, -29), 8.0, BARRO.lightened(0.15))
	# Paredes a medio levantar: se tiran abajo
	var paso := (X1 - X0 - 1.2) / 6.0
	for t in [[0, 1, L], [0, 3, L], [0, 4, M], [1, 0, L], [1, 2, L], [1, 5, L], [2, 1, M], [2, 3, L], [2, 4, L], [3, 2, L], [3, 5, M]]:
		for k in 2:
			pieza(t[2], Vector3(X0 + 0.95 + paso * t[1] + (paso - 0.7) * (0.25 + 0.5 * k), 4.0 * t[0], Z1 - 0.6), Vector3((paso - 0.7) * 0.5, 2.7 if k == 0 else 1.9, 0.3))
	var pz := (Z1 - Z0 - 1.2) / 3.0
	for t in [[0, 1, L], [1, 2, L], [2, 1, L], [3, 1, M]]:
		for k in 3:
			pieza(t[2], Vector3(X0 + 0.6, 4.0 * t[0], Z0 + 0.95 + pz * t[1] + (pz - 0.7) * (k + 0.5) / 3.0), Vector3(0.3, 2.7 - 0.5 * k, (pz - 0.7) / 3.0))
	for n in 4: # tabiques de adentro
		for k in 2:
			pieza(M, Vector3(-37 + n * 5.0, 4.0 * n, -24.5 - k * 2.2), Vector3(0.2, 2.6, 2.1))
	parapetos([[-30, -20], [-46, -29]], CEMENTO)
	for n in range(1, 5):
		parapetos([[-20.0 - n * 5.0, -19.0], [-50.0 + n * 6.0, -30.0]], CEMENTO.darkened(0.05), 4.0 * n)
	# Andamio con lona, del lado de la calle
	for n in 4:
		var y := 4.0 * n
		piso(X0 - 2.6, Z0 + 8.0, X0, Z1, y + 4.0, AVISO.darkened(0.25), [], 0.15)
		for k in 4:
			adorno(Vector3(X0 - 2.5, y + 2.0, lerpf(Z0 + 8.2, Z1 - 0.2, k / 3.0)), Vector3(0.1, 4.0, 0.1), HIERRO)
			if k < 3 and (n + k) % 2 == 0:
				adorno(Vector3(X0 - 2.55, y + 2.1, lerpf(Z0 + 8.2, Z1 - 0.2, (k + 0.5) / 3.0)), Vector3(0.05, 3.4, 6.6), Color(0.3, 0.62, 0.42))
	for y in [4.0, 8.0, 12.0, 16.0]:
		baranda(Vector3(X0, y, Z1 - 0.1), Vector3(X0 + 14.0, y, Z1 - 0.1), NARANJA)

# El que hay que tirar: dos pisos con todas las paredes de ladrillo suelto.
func _viejo() -> void:
	const A := Vector3(48, 0, -52)
	var rojo := Color(0.7, 0.42, 0.34)
	bloque(A, Vector3(24, 0.04, 18), CEMENTO.darkened(0.25))
	for n in 2:
		var y := 4.2 * n
		for i in 4:
			for j in 3:
				bloque(A + Vector3(-11.5 + 23.0 * i / 3.0, y, -8.5 + 8.5 * j), Vector3(0.9, 3.8, 0.9), rojo.darkened(0.25))
		piso(A.x - 12.0, A.z - 9.0, A.x + 12.0, A.z + 9.0, y + 4.2, rojo.darkened(0.12), [Rect2(A.x - 10.6, A.z - 7.4, 9.0, 3.2) if n == 0 else Rect2(A.x + 1.6, A.z + 4.2, 9.0, 3.2)], 0.4)
		for i in 3:
			for s in [-8.5, 8.5]:
				for k in 3:
					if n == 0 and s > 0.0 and i == 1 and k == 1: # la puerta
						continue
					pieza(L, A + Vector3(-11.5 + 23.0 * i / 3.0 + 0.45 + 6.77 * (k + 0.5) / 3.0, y, s), Vector3(2.25, 3.75 if k != 1 else 1.5, 0.35))
		for j in 2:
			for s in [-11.5, 11.5]:
				for k in 3:
					pieza(L, A + Vector3(s, y, -8.5 + 8.5 * j + 0.45 + 7.6 * (k + 0.5) / 3.0), Vector3(0.35, 3.75 if k != 1 else 1.5, 2.5))
	rampa(A + Vector3(-10.6, 0, -5.8), A + Vector3(-1.6, 4.2, -5.8), 2.8, rojo.darkened(0.3))
	rampa(A + Vector3(1.6, 4.2, 5.8), A + Vector3(10.6, 8.4, 5.8), 2.8, rojo.darkened(0.3))
	cartel("A DEMOLER", A + Vector3(0, 10.0, 9.2), 0.0, Color(1, 0.35, 0.25), 260)

func _pozo() -> void:
	var c := POZO.get_center()
	piso(POZO.position.x - 1, POZO.position.y - 1, POZO.end.x + 1, POZO.end.y + 1, -HONDO, BARRO, [], 1.0)
	for s in [-1.0, 1.0]:
		bloque(Vector3(c.x, -HONDO, c.y + s * (POZO.size.y * 0.5 + 0.5)), Vector3(POZO.size.x + 2.0, HONDO - 1.0, 1.0), BARRO.darkened(0.12))
		bloque(Vector3(c.x + s * (POZO.size.x * 0.5 + 0.5), -HONDO, c.y), Vector3(1.0, HONDO - 1.0, POZO.size.y + 2.0), BARRO.darkened(0.12))
	# Dos rampas anchas, en esquinas opuestas: se cruza el pozo sin frenar
	rampa(Vector3(POZO.position.x, 0, 28), Vector3(POZO.position.x + 17.0, -HONDO, 28), 9.0, TIERRA.darkened(0.1))
	rampa(Vector3(POZO.end.x, 0, 54), Vector3(POZO.end.x - 17.0, -HONDO, 54), 9.0, TIERRA.darkened(0.1))
	for i in 3: # pilotes y fierros de los cimientos
		for j in 2:
			var p := Vector3(36 + i * 7.0, -HONDO, 38 + j * 8.0)
			bloque(p, Vector3(1.6, 1.3 + (i + j) % 2 * 1.2, 1.6), CEMENTO)
			for s in [-0.4, 0.4]:
				adorno(p + Vector3(s, 3.0, s), Vector3(0.07, 1.6, 0.07), NARANJA.darkened(0.4))
	adorno(Vector3(26, -HONDO + 0.03, 50), Vector3(11, 0.02, 9), Color(0.3, 0.36, 0.36))
	for t in [[Vector3(POZO.position.x + 1, 0, 60.4), Vector3(POZO.end.x - 1, 0, 60.4)], [Vector3(POZO.position.x + 1, 0, 21.6), Vector3(POZO.end.x - 1, 0, 21.6)]]:
		baranda(t[0], t[1], NARANJA)
	cajas([Vector3(31, -HONDO, 55), Vector3(32.3, -HONDO, 55), Vector3(56, -HONDO, 30)])
	barriles([Vector3(60, -HONDO, 36), Vector3(61.2, -HONDO, 36.4)])

# Grúa torre: se sube al descanso por la escalera, y la carga cuelga arriba del pasillo.
func _grua() -> void:
	var o := Vector3(2, 0, 4)
	bloque(o, Vector3(6, 1.0, 6), CEMENTO)
	bloque(o + Vector3.UP, Vector3(1.9, 38, 1.9), AVISO)
	for k in 18: # reticulado
		for s in [-1.0, 1.0]:
			adorno(o + Vector3(0, 2.0 + k * 2.05, 0.97 * s), Vector3(2.5, 0.14, 0.06), AVISO.darkened(0.45), false, Vector3(0, 0, 0.8 * (1 if k % 2 else -1)))
			adorno(o + Vector3(0.97 * s, 2.0 + k * 2.05, 0), Vector3(0.06, 0.14, 2.5), AVISO.darkened(0.45), false, Vector3(0.8 * (1 if k % 2 else -1), 0, 0))
	for y in [36.0, 38.0]:
		adorno(o + Vector3(17, y, 0), Vector3(62, 0.3, 0.3 if y > 37.0 else 1.6), AVISO)
	for k in 26:
		adorno(o + Vector3(-12 + k * 2.3, 37, 0), Vector3(0.16, 2.6, 0.16), AVISO.darkened(0.2), false, Vector3(0, 0, 0.7 * (1 if k % 2 else -1)))
	adorno(o + Vector3(-12, 34.6, 0), Vector3(4, 3, 2.6), CEMENTO.darkened(0.3))
	adorno(o + Vector3(2.2, 34.6, 0), Vector3(1.8, 2.2, 1.8), CELESTE)
	adorno(o + Vector3(0, 40.5, 0), Vector3(0.5, 5, 0.5), AVISO)
	adorno(o + Vector3(0, 43.2, 0), Vector3(0.5, 0.5, 0.5), Color(1, 0.2, 0.15), true)
	# Descanso a doce metros
	piso(o.x - 3.6, o.z - 3.6, o.x + 3.6, o.z + 3.6, 12.0, HIERRO, [], 0.25)
	escalera(o + Vector3(0, 0, 4.05), 12.0, Vector3.FORWARD, HIERRO.lightened(0.4))
	baranda(o + Vector3(-3.5, 12, -3.5), o + Vector3(3.5, 12, -3.5))
	for s in [-1.0, 1.0]:
		baranda(o + Vector3(3.5 * s, 12, 3.5), o + Vector3(1.0 * s, 12, 3.5))
		for z in [-3.3, 3.3]:
			bloque(o + Vector3(3.3 * s, 0, z), Vector3(0.3, 11.75, 0.3), HIERRO)
	colgado(o + Vector3(7.2, 10.4, 0), Vector3(3.2, 1.5, 3.2), 35.8)
	colgado(o + Vector3(13.6, 11.3, 0), Vector3(5.0, 0.6, 1.8), 35.8)

func _contenedor(p: Vector3, largo_x: bool, color: Color) -> void:
	var tam := Vector3(7.0, 2.7, 2.7) if largo_x else Vector3(2.7, 2.7, 7.0)
	bloque(p, tam, color)
	for k in 6:
		var s := (k - 2.5) * 1.1
		adorno(p + (Vector3(s, 1.35, 0) if largo_x else Vector3(0, 1.35, s)), Vector3(0.18, 2.4, 2.78) if largo_x else Vector3(2.78, 2.4, 0.18), color.darkened(0.12))

# Casillas de los arquitectos, baños y el comedor
func _oficinas() -> void:
	_contenedor(Vector3(-66, 0, 22), true, CELESTE)
	_contenedor(Vector3(-58.8, 0, 22), true, BLANCO.darkened(0.1))
	_contenedor(Vector3(-62, 2.7, 22), true, NARANJA)
	_contenedor(Vector3(-72, 0, 36), false, BLANCO.darkened(0.1))
	_contenedor(Vector3(-72, 0, 44), false, CELESTE.darkened(0.15))
	for t in [Vector3(-66, 1.6, 23.4), Vector3(-58.8, 1.6, 23.4), Vector3(-62, 4.3, 23.4)]:
		for s in [-1.7, 1.7]:
			adorno(t + Vector3(s, 0, 0), Vector3(1.6, 0.9, 0.08), Color(0.2, 0.28, 0.36))
	for k in 4: # baños químicos: volcarlos no se puede, pero dan ganas
		bloque(Vector3(-74, 0, 53 + k * 1.7), Vector3(1.4, 2.4, 1.4), [Color(0.25, 0.5, 0.75), Color(0.25, 0.62, 0.45)][k % 2])
		adorno(Vector3(-73.27, 1.1, 53 + k * 1.7), Vector3(0.05, 1.9, 0.9), BLANCO)
	for x in [-50.0, -43.0]: # comedor al aire libre
		bloque(Vector3(x, 0, 36), Vector3(1.0, 0.8, 5.0), Color(0.6, 0.44, 0.28))
	piso(-54, 32, -39, 41, 4.0, NARANJA, [], 0.2)
	for x in [-53.6, -39.4]:
		for z in [32.4, 40.6]:
			bloque(Vector3(x, 0, z), Vector3(0.3, 3.8, 0.3), HIERRO)
	saltos([Vector3(-65, 5.4 - 2.7, 22), Vector3(-68.5, 4.3, 25.6), Vector3(-65.6, 5.9, 28.6), Vector3(-60.6, 7.4, 28.6)], AVISO)

func _acopio(p: Vector3, color: Color) -> void:
	tronco(p, 7.0, 1.4, 4.2, color.darkened(0.08), color.lightened(0.06), 11, p.x)

func _materiales() -> void:
	# Lomas de tierra: se saltan en moto
	loma(Vector3(-30, 0, 62), PI * 0.5, 11, 13, 2.5, 3.0, BARRO.lightened(0.12))
	loma(Vector3(78, 0, 4), 0.0, 10, 13, 2.5, 3.0, BARRO.lightened(0.12))
	loma(Vector3(-76, 0, -30), 0.0, 9, 13, 2.5, 2.8, BARRO.lightened(0.12))
	loma(Vector3(14, 0, -76), PI * 0.5, 9, 12, 2.0, 2.6, BARRO.lightened(0.12))
	for t in [[Vector3(-20, 0, 40), Color(0.76, 0.68, 0.5)], [Vector3(-8, 0, 50), Color(0.55, 0.55, 0.56)], [Vector3(76, 0, 72), TIERRA], [Vector3(-68, 0, -66), Color(0.76, 0.68, 0.5)]]:
		_acopio(t[0], t[1])
	# Caños cuadrados de hormigón: se pasa por adentro, también en moto
	for t in [Vector3(-34, 0, 14), Vector3(-26, 0, 14), Vector3(26, 0, -14)]:
		for s in [-1.0, 1.0]:
			bloque(t + Vector3(1.9 * s, 0, 0), Vector3(0.4, 3.4, 7.5), CEMENTO)
		bloque(t + Vector3(0, 3.4, 0), Vector3(4.2, 0.4, 7.5), CEMENTO.lightened(0.05))
	# Pilas de vigas, ladrillos y bolsas
	for t in [[Vector3(26, 0, -30), 0.3], [Vector3(70, 0, -26), 1.4], [Vector3(-2, 0, 74), 1.57]]:
		for n in 3:
			bloque(t[0] + Vector3.UP * 0.45 * n, Vector3(8.0 - n * 0.4, 0.45, 2.4 - 0.5 * n), NARANJA.darkened(0.25 + 0.06 * n), t[1])
	for t in [Vector3(-4, 0, -52), Vector3(20, 0, -58), Vector3(-52, 0, 6), Vector3(70, 0, 40 - 58), Vector3(4, 0, 30)]:
		bloque(t, Vector3(2.2, 1.2, 2.2), Color(0.74, 0.4, 0.3))
		adorno(t + Vector3.UP * 1.22, Vector3(2.0, 0.06, 2.0), BLANCO)
	_hormigonera(Vector3(-14, 0, -4))
	_hormigonera(Vector3(30, 0, -80), PI * 0.5)
	_volcador(Vector3(-14, 0, 60), 0.5)
	_volcador(Vector3(74, 0, -44), 0.0)
	for t in [Vector3(-44, 0, 20), Vector3(12, 0, 26), Vector3(-72, 0, -10), Vector3(36, 0, -4), Vector3(4, 0, -28)]: # mallas de fierro y tablones
		for k in 7:
			adorno(t + Vector3(-1.8 + k * 0.6, 0.12, 0), Vector3(0.08, 0.08, 4.2), NARANJA.darkened(0.45))
			adorno(t + Vector3(0, 0.18, -1.8 + k * 0.6), Vector3(4.2, 0.08, 0.08), NARANJA.darkened(0.45))
	for t in [[Vector3(-26, 0, -56), CELESTE], [Vector3(-46, 0, -60), NARANJA], [Vector3(20, 0, 70), BLANCO.darkened(0.1)], [Vector3(66, 0, 6), CELESTE.darkened(0.15)]]:
		_contenedor(t[0], int(t[0].x) % 4 == 2, t[1])
	parapetos([[14, -8], [-14, 22], [-44, 56], [36, 10], [54, 12], [-66, 4], [-66, -10], [24, -44], [62, 70], [40, 72], [8, 60], [76, -52]], CEMENTO)
	cajas([Vector3(10, 0, -20), Vector3(11.3, 0, -20), Vector3(10.6, 1.2, -20), Vector3(-40, 0, 48), Vector3(-41.3, 0, 48), Vector3(60, 0, -34), Vector3(61.3, 0, -34), Vector3(-6, 0, 62), Vector3(-66, 0, -44), Vector3(72, 0, 18), Vector3(-48, 4, -38), Vector3(-20, 8, -20)])
	barriles([Vector3(8, 0, 12), Vector3(9.1, 0, 12.6), Vector3(-10, 0, -10), Vector3(66, 0, -44), Vector3(67.1, 0, -44.4), Vector3(-46, 0, 8), Vector3(30, 0, 76), Vector3(-70, 0, 12), Vector3(-34, 4, -18), Vector3(-26, 12, -36)])
	tanques([Vector3(18, 0, -2), Vector3(-62, 0, -54), Vector3(74, 0, -72)])
	baldes([Vector3(-20, 0, 8), Vector3(-34, 0, 36), Vector3(4, 0, -36), Vector3(56, 0, 6), Vector3(-30, 4, -26), Vector3(-44, 8, -22)])
	for k in 14: # conos
		var g := TAU * k / 14.0
		adorno(Vector3(cos(g) * 80.5, 0.3, sin(g) * 80.5).clamp(Vector3(-80, 0, -80), Vector3(80, 1, 80)), Vector3(0.35, 0.6, 0.35), NARANJA)
	for p in [Vector3(-78, 0, -78), Vector3(78, 0, 78), Vector3(78, 0, -78), Vector3(-78, 0, 78)]: # torres de luz
		bloque(p, Vector3(1.2, 11, 1.2), HIERRO)
		adorno(p + Vector3(0, 11.5, 0), Vector3(3.2, 1.2, 0.5), Color(1, 0.97, 0.8), true, Vector3(0, atan2(-p.x, -p.z), 0))

# Camión con el tambor de cemento. Está roto: solo sirve para cubrirse.
func _hormigonera(o: Vector3, g := 0.0) -> void:
	var b := Basis(Vector3.UP, g)
	bloque(o + Vector3.UP * 0.6, Vector3(2.4, 0.5, 8.0), HIERRO, g)
	bloque(o + b * Vector3(0, 0.9, -3.1), Vector3(2.4, 2.1, 1.9), NARANJA, g)
	adorno(o + b * Vector3(0, 2.3, -4.07), Vector3(2.0, 0.8, 0.05), Color(0.2, 0.28, 0.36), false, Vector3(0, g, 0))
	bloque_t(Vector3(2.2, 2.2, 4.4), Transform3D(b * Basis(Vector3.RIGHT, 0.14), o + b * Vector3(0, 2.35, 0.9)), BLANCO.darkened(0.08))
	for k in 3: # tambor redondo: la misma caja, girada
		dibujo(Vector3(2.3, 2.3, 3.4 - k * 0.5), Transform3D(b * Basis(Vector3.RIGHT, 0.14) * Basis(Vector3.BACK, PI / 8 * (k + 1)), o + b * Vector3(0, 2.35, 0.9)), CELESTE if k == 1 else BLANCO.darkened(0.08))
	for z in [-3.0, 1.4, 2.7]:
		bloque(o + b * Vector3(0, 0, z), Vector3(2.5, 0.95, 0.95), Color(0.13, 0.13, 0.14), g)

func _volcador(o: Vector3, g: float) -> void:
	var b := Basis(Vector3.UP, g)
	bloque(o + Vector3.UP * 0.6, Vector3(2.5, 0.5, 8.0), HIERRO, g)
	bloque(o + b * Vector3(0, 0.9, -3.0), Vector3(2.5, 2.2, 2.0), AVISO, g)
	adorno(o + b * Vector3(0, 2.4, -4.02), Vector3(2.1, 0.8, 0.05), Color(0.2, 0.28, 0.36), false, Vector3(0, g, 0))
	bloque(o + b * Vector3(0, 1.1, 1.3), Vector3(2.7, 1.6, 5.0), AVISO.darkened(0.25), g)
	adorno(o + b * Vector3(0, 2.8, 1.3), Vector3(2.3, 0.7, 4.4), BARRO, false, Vector3(0, g, 0))
	for z in [-3.0, 1.4, 2.7]:
		bloque(o + b * Vector3(0, 0, z), Vector3(2.7, 1.05, 1.05), Color(0.13, 0.13, 0.14), g)

func _lugares() -> void:
	var A := Auto.Clase
	vehiculos = [
		[A.EXCAVADORA, Vector3(48, -HONDO + 0.2, 55), PI * 0.5], [A.EXCAVADORA, Vector3(-28, 0.2, 28), 0.0],
		[A.DEMOLEDORA, Vector3(48, 0.2, -30), 0.0], [A.DEMOLEDORA, Vector3(-68, 0.2, -18), -PI * 0.5],
		[A.APLANADORA, Vector3(12, 0.2, 74), -PI * 0.5], [A.APLANADORA, Vector3(-6, 0.2, -66), PI],
		[A.COHETE, Vector3(2, 12.05, 1.4), 0.0], [A.COHETE, Vector3(-62, 0.1, 58), 0.0],
		[A.MILITAR, Vector3(78, 0.3, 30), 0.0], [A.BICI, Vector3(-46, 0.3, 30), 0.0]]
	for e in 4: # dos motos por lado, listas para salir por la calle
		var b := Basis(Vector3.UP, PI * 0.5 * e)
		vehiculos.append([A.MOTO_GP, b * Vector3(-30, 0, 87) + Vector3.UP * 0.2, PI * 0.5 * e - PI * 0.5])
		if e % 2 == 0:
			vehiculos.append([A.MOTO_GP, b * Vector3(24, 0, 97) + Vector3.UP * 0.2, PI * 0.5 * e + PI * 0.5])
	apariciones = [Vector3(-34, 0.2, 86), Vector3(86, 0.2, 34), Vector3(34, 0.2, -86), Vector3(-86, 0.2, -34), Vector3(-60, 0.2, 48), Vector3(-34, 0.2, 24), Vector3(12, 0.2, 40),
		Vector3(72, 0.2, 62), Vector3(60, 0.2, -10), Vector3(48, 0.2, -52), Vector3(22, 0.2, -70), Vector3(-34, 0.2, -56), Vector3(-34, 0.2, -30), Vector3(-30, 8.2, -28), Vector3(-72, 0.2, -52), Vector3(44, -HONDO + 0.2, 34)]
	objetos = [[Armas.RIFLE, Vector3(-36, 0, 80)], [Armas.SUBFUSIL, Vector3(80, 0, 40)], [Armas.ESCOPETA, Vector3(36, 0, -74)], [Armas.SUBFUSIL, Vector3(-82, 0, -40)],
		[Armas.HACHA, Vector3(-46.5, 0, 36)], [Armas.BATE, Vector3(10, 0, 44)], [Armas.ESPADA, Vector3(48, 0, -48)], [Armas.HACHA, Vector3(-18, 0, -36)],
		[Armas.BAZOOCA, Vector3(-34, 16, -30)], [Armas.MINIGUN, Vector3(4.6, 12, 6.0)], [Armas.LANZAGRANADAS, Vector3(48, 4.2, -52)], [Armas.LANZALLAMAS, Vector3(38, -HONDO, 42)], [Armas.BAZOOCA, Vector3(52, 8.4, -50)],
		[Armas.RIFLE, Vector3(-24, 4, -24)], [Armas.ESCOPETA, Vector3(-46, 8, -28)], [Armas.SUBFUSIL, Vector3(-20, 12, -28)], [Armas.PISTOLA, Vector3(26, 0, -14)], [Armas.RIFLE, Vector3(-30, 0, 14)],
		[Objetos.BOTIQUIN, Vector3(-60, 0, 28)], [Objetos.BOTIQUIN, Vector3(60, -HONDO, 44)], [Objetos.BOTIQUIN, Vector3(-40, 12, -20)], [Objetos.BOTIQUIN, Vector3(66, 0, -60)], [Objetos.BOTIQUIN, Vector3(20, 0, 12)],
		[Objetos.MUNICION, Vector3(-10, 0, 28)], [Objetos.MUNICION, Vector3(30, -HONDO, 36)], [Objetos.MUNICION, Vector3(-30, 8, -20)], [Objetos.MUNICION, Vector3(40, 0, -66)], [Objetos.MUNICION, Vector3(-70, 0, -4)],
		[Objetos.CHALECO, Vector3(-50, 16, -22)], [Objetos.CHALECO, Vector3(76, 0, 52)], [Objetos.CHALECO, Vector3(-46, 0, 62)]]
