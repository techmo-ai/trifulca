extends Mapa
# "Granja": del tamaño del Patio. Granero con altillo, silo, tanque de agua, corral, maizal con espantapájaros
# y árboles que se trepan de rama en rama. Los animales están en animal.gd.
const PASTO := Color(0.42, 0.62, 0.27)
const TIERRA := Color(0.6, 0.45, 0.28)
const ROJO := Color(0.72, 0.22, 0.17)
const BLANCO := Color(0.93, 0.91, 0.85)
const MADERA := Color(0.55, 0.38, 0.22)
const PAJA := Color(0.92, 0.76, 0.32)
const CHAPA := Color(0.66, 0.7, 0.74)
const TRONCO := Color(0.4, 0.27, 0.17)
const HOJA := Color(0.27, 0.52, 0.22)

func armar() -> void:
	con_auto = false
	zona = Rect2(-34, -34, 68, 68)
	vista = Vector3(30, 16, 1)
	baldosa = 6.0
	lado_zona = 80.0
	lejos = 170.0
	cielo = Color(0.6, 0.83, 0.96)
	ambiente = Color(0.8, 0.86, 0.95)
	fuerza_ambiente = 0.75
	sol_color = Color(1.0, 0.95, 0.8)
	sol_giro = Vector3(-50, 40, 0)
	piso(-60, -60, 60, 60, 0, PASTO, [], 1.0)
	adorno(Vector3(0, 0.01, 2), Vector3(5, 0.03, 60), TIERRA)
	adorno(Vector3(-7, 0.012, -9.5), Vector3(28, 0.03, 4), TIERRA)
	for s in [-1.0, 1.0]: # tranquera alta alrededor
		for v in [true, false]:
			var t := Vector3(68, 1.0, 0.3) if v else Vector3(0.3, 1.0, 68)
			var p := Vector3(0, 0, 34 * s) if v else Vector3(34 * s, 0, 0)
			bloque(p, t, MADERA)
			bloque(p + Vector3.UP * 1.3, Vector3(t.x, 0.5, t.z), MADERA.lightened(0.1))
			bloque_t(Vector3(t.x, 9, t.z), Transform3D(Basis.IDENTITY, p + Vector3.UP * 5.0), MADERA, false) # nadie se va del campo
			for k in 15:
				var q := Vector3(-33.6 + k * 4.8, 0, 0) if v else Vector3(0, 0, -33.6 + k * 4.8)
				adorno(p + q + Vector3.UP * 1.1, Vector3(0.45, 2.2, 0.45), MADERA.darkened(0.2))
	for k in 9: # lomas al fondo
		var a := TAU * k / 9.0
		adorno(Vector3(cos(a) * 62, 1.0, sin(a) * 62), Vector3(34, 9 + 3 * (k % 3), 12), PASTO.darkened(0.12 + 0.05 * (k % 2)), false, Vector3(0, -a + PI * 0.5, 0))
	_granero()
	_casa()
	_silo(Vector3(-28, 0, -21))
	_tanque(Vector3(4.5, 0, 0))
	_corral()
	_maizal()
	_arbol(Vector3(-11, 0, 0), 0.0)
	_arbol(Vector3(12, 0, -12), 2.2)
	_arbol(Vector3(-6, 0, 27), 4.0)
	_cosas()

func _granero() -> void: # x -23..-7, z -30..-14
	var alto := 6.5
	muro(Vector2(-23, -14), Vector2(-7, -14), 0, alto, ROJO, [[5, 6, 0, 4.2, -1]])
	muro(Vector2(-23, -30), Vector2(-7, -30), 0, alto, ROJO, [[6, 4, 0, 3.6, -1]])
	muro(Vector2(-23, -30), Vector2(-23, -14), 0, alto, ROJO, [[3, 3, 1.2, 2.8, T.VIDRIO], [10, 3, 1.2, 2.8, T.VIDRIO]])
	muro(Vector2(-7, -30), Vector2(-7, -14), 0, alto, ROJO, [[3, 3, 0, 3.2, -1], [10, 3, 1.2, 2.8, T.VIDRIO]])
	for x in [-18.2, -11.8]: # marcos blancos
		adorno(Vector3(x, 2.1, -13.75), Vector3(0.4, 4.2, 0.12), BLANCO)
	adorno(Vector3(-15, 4.35, -13.75), Vector3(6.8, 0.35, 0.12), BLANCO)
	for x in [-23, -7]:
		adorno(Vector3(x, 3.2, -13.75), Vector3(0.4, 6.4, 0.12), BLANCO)
	# Altillo a los costados y atrás, con el medio abierto
	piso(-22.8, -29.8, -18.6, -14.2, 4.2, MADERA, [], 0.3)
	piso(-11.4, -29.8, -7.2, -14.2, 4.2, MADERA, [], 0.3)
	piso(-18.6, -29.8, -11.4, -25.4, 4.2, MADERA, [], 0.3)
	piso(-18.6, -16.2, -11.4, -14.2, 4.2, MADERA, [], 0.3)
	for x in [-18.8, -11.2]:
		for z in [-25.2, -20.0, -16.4]:
			bloque(Vector3(x, 0, z), Vector3(0.4, 3.9, 0.4), MADERA.darkened(0.2))
	escalera(Vector3(-15, 0, -24.8), 4.2, Vector3.FORWARD)
	# Techo a dos aguas: se puede caminar arriba
	var ancho := 8.9
	var g := atan2(3.4, 8.4)
	for s in [-1.0, 1.0]:
		bloque_t(Vector3(ancho + 0.5, 0.3, 17.4), Transform3D(Basis(Vector3.BACK, -g * s), Vector3(-15 + 4.25 * s, alto + 1.75, -22)), ROJO.darkened(0.35))
	for z in [-14.0, -30.0]: # triángulo del frente
		for k in 5:
			adorno(Vector3(-15, alto + 0.3 + 0.6 * k, z), Vector3(15.2 - 3.0 * k, 0.62, 0.35), ROJO)
	bloque(Vector3(-15, alto + 3.3, -22), Vector3(1.4, 0.35, 17.4), BLANCO)
	bloque(Vector3(-15, 5.9, -13.2), Vector3(0.4, 0.3, 2.4), MADERA.darkened(0.3)) # viga con roldana
	colgado(Vector3(-15, 3.0, -12.5), Vector3(1.5, 1.4, 1.5), 5.9)
	colgado(Vector3(-15, 2.8, -20.4), Vector3(1.6, 1.4, 1.6), 9.6)
	for p in [Vector3(-21, 0, -28), Vector3(-9, 0, -28.4), Vector3(-9, 0, -26.8), Vector3(-21.4, 4.2, -17), Vector3(-9, 4.2, -21)]:
		bloque(p, Vector3(2.2, 1.2, 1.4), PAJA)
	bloque(Vector3(-9, 1.2, -27.6), Vector3(2.2, 1.2, 1.4), PAJA.darkened(0.08))
	lampara(Vector3(-15, 5.6, -21), Color(1.0, 0.82, 0.5), 14, 2.2)
	# Fardos para subir al techo desde la puerta del costado
	bloque(Vector3(-4.6, 0, -18), Vector3(2.4, 1.7, 2.4), PAJA)
	saltos([Vector3(-4.6, 1.7, -18), Vector3(-3.4, 3.4, -22), Vector3(-4.0, 5.1, -26)], MADERA)
	recorridos.append([Vector3(-4.0, 5.1, -26), Vector3(-7.4, 6.95, -26)])

func _casa() -> void: # x 15..27, z -30..-20
	var c := Color(0.95, 0.86, 0.62)
	muro(Vector2(15, -20), Vector2(27, -20), 0, 3.6, c, [[1.2, 2.6, 0.9, 2.6, T.VIDRIO], [5, 2.2, 0, 2.7, -1], [8.4, 2.6, 0.9, 2.6, T.VIDRIO]])
	muro(Vector2(15, -30), Vector2(27, -30), 0, 3.6, c, [[4.6, 2.4, 0, 2.7, T.TABIQUE]])
	muro(Vector2(15, -30), Vector2(15, -20), 0, 3.6, c, [[3.6, 2.8, 0.9, 2.6, T.VIDRIO]])
	muro(Vector2(27, -30), Vector2(27, -20), 0, 3.6, c, [[3.6, 2.4, 0, 2.7, -1]])
	piso(14.4, -30.6, 27.6, -19.4, 4.0, Color(0.36, 0.42, 0.5), [], 0.4)
	piso(16, -19.4, 26, -16.6, 3.4, MADERA, [], 0.25) # galería
	for x in [16.4, 25.6]:
		bloque(Vector3(x, 0, -17), Vector3(0.35, 3.15, 0.35), BLANCO)
	bloque(Vector3(24.5, 4.0, -27), Vector3(1.4, 2.2, 1.4), ROJO.darkened(0.2)) # chimenea
	bloque(Vector3(18, 0, -28), Vector3(2.6, 0.9, 1.2), MADERA)
	escalera(Vector3(28.25, 0, -28.4), 4.0, Vector3.LEFT)
	lampara(Vector3(21, 3.0, -25), Color(1.0, 0.8, 0.5), 11, 2.0)

func _silo(p: Vector3) -> void:
	tronco(p, 3.0, 3.0, 10.0, CHAPA, CHAPA.darkened(0.2), 14)
	for k in 5:
		adorno(p + Vector3.UP * (1.6 + 1.9 * k), Vector3(5.7, 0.14, 2.6), CHAPA.darkened(0.25))
	escalera(p + Vector3(3.35, 0, 0), 10.0, Vector3.LEFT)
	tronco(p + Vector3(-1.0, 10.0, 0), 1.3, 0.2, 1.7, ROJO, ROJO, 10)

func _tanque(p: Vector3) -> void:
	for x in [-1.9, 1.9]:
		for z in [-1.9, 1.9]:
			bloque(p + Vector3(x, 0, z), Vector3(0.35, 6.2, 0.35), MADERA.darkened(0.15))
	bloque(p + Vector3.UP * 6.2, Vector3(6.4, 0.3, 6.4), MADERA)
	tronco(p + Vector3.UP * 6.5, 2.0, 2.0, 2.8, CHAPA, Color(0.35, 0.6, 0.75), 12)
	escalera(p + Vector3(0, 0, 3.85), 6.5, Vector3.FORWARD)

func _cerca(a: Vector3, b: Vector3) -> void:
	var d := b - a
	var t := d.abs() + Vector3(0.16, 0, 0.16)
	for y in [0.35, 0.85]:
		adorno((a + b) * 0.5 + Vector3.UP * y, Vector3(t.x, 0.2, t.z), BLANCO)
	bloque_t(Vector3(t.x, 1.1, t.z), Transform3D(Basis.IDENTITY, (a + b) * 0.5 + Vector3.UP * 0.55), BLANCO, false)
	var n := maxi(1, int(d.length() / 3.0))
	for k in n + 1:
		adorno(a + d * k / n + Vector3.UP * 0.6, Vector3(0.24, 1.2, 0.24), BLANCO.darkened(0.08))

func _corral() -> void: # x 11..30, z 6..30
	_cerca(Vector3(11, 0, 6), Vector3(18, 0, 6))
	_cerca(Vector3(23, 0, 6), Vector3(30, 0, 6))
	_cerca(Vector3(11, 0, 6), Vector3(11, 0, 15))
	_cerca(Vector3(11, 0, 20), Vector3(11, 0, 30))
	_cerca(Vector3(30, 0, 6), Vector3(30, 0, 30))
	_cerca(Vector3(11, 0, 30), Vector3(30, 0, 30))
	adorno(Vector3(20.5, 0.02, 18), Vector3(18.5, 0.03, 23.5), TIERRA.lightened(0.08))
	adorno(Vector3(15, 0.05, 26), Vector3(6, 0.03, 6), Color(0.36, 0.24, 0.16)) # chiquero
	# Establo abierto: techo bajo para pelear arriba
	for x in [20.5, 25, 29.4]:
		for z in [22.4, 28.6]:
			bloque(Vector3(x, 0, z), Vector3(0.4, 3.0, 0.4), MADERA)
	piso(19.8, 21.6, 30, 29.4, 3.3, ROJO.darkened(0.25), [], 0.3)
	bloque(Vector3(28.4, 0, 25.5), Vector3(1.0, 0.8, 5), MADERA.darkened(0.1)) # comedero
	bloque(Vector3(18.2, 0, 26.5), Vector3(1.8, 1.6, 1.8), PAJA)
	recorridos.append([Vector3(18.2, 1.6, 26.5), Vector3(21.2, 3.3, 26.5)])
	bloque(Vector3(14.5, 1.3, 5.95), Vector3(9.6, 0.9, 0.12), MADERA)
	cartel("NO MOLESTAR A LAS VACAS", Vector3(14.5, 1.7, 5.8), PI, Color(1, 0.95, 0.8), 60)

func _maizal() -> void: # x -31..-13, z 7..30
	adorno(Vector3(-22, 0.015, 18), Vector3(19, 0.03, 23), TIERRA)
	for a in 7:
		for b in 12:
			var p := Vector3(-30 + a * 2.7, 0, 8 + b * 1.95)
			if Vector2(p.x + 22, p.z - 18).length() < 3.6 or (b == 6 and a > 2):
				continue
			var h := 1.9 + 0.35 * ((a * 5 + b * 3) % 3)
			adorno(p + Vector3.UP * h * 0.5, Vector3(0.12, h, 0.12), HOJA)
			for k in 3:
				adorno(p + Vector3.UP * (0.5 + 0.5 * k), Vector3(1.1, 0.1, 0.22), HOJA.lightened(0.08 * k), false, Vector3(0, a + b + k * 1.2, 0.35))
			adorno(p + Vector3(0.12, h * 0.65, 0), Vector3(0.16, 0.4, 0.16), PAJA)
	# El espantapájaros
	var o := Vector3(-22, 0, 18)
	bloque(o, Vector3(0.25, 2.2, 0.25), MADERA)
	adorno(o + Vector3.UP * 1.75, Vector3(2.6, 0.16, 0.16), MADERA)
	adorno(o + Vector3.UP * 1.45, Vector3(0.8, 0.95, 0.42), Color(0.25, 0.42, 0.62))
	for s in [-1.0, 1.0]:
		adorno(o + Vector3(0.75 * s, 1.72, 0), Vector3(0.75, 0.34, 0.34), Color(0.72, 0.25, 0.2))
		adorno(o + Vector3(1.28 * s, 1.72, 0), Vector3(0.36, 0.24, 0.24), PAJA)
		adorno(o + Vector3(0.13 * s, 2.4, -0.28), Vector3(0.1, 0.1, 0.03), Color(0.1, 0.1, 0.1), false, Vector3(0, 0, 0.78))
	adorno(o + Vector3.UP * 2.32, Vector3(0.55, 0.58, 0.52), Color(0.86, 0.72, 0.5))
	adorno(o + Vector3(0, 2.2, -0.28), Vector3(0.3, 0.05, 0.03), Color(0.1, 0.1, 0.1))
	adorno(o + Vector3.UP * 2.64, Vector3(1.1, 0.08, 1.1), PAJA.darkened(0.25))
	adorno(o + Vector3.UP * 2.86, Vector3(0.5, 0.4, 0.5), PAJA.darkened(0.25))

# Tres ramas en escalón alrededor del tronco, y la copa arriba.
func _arbol(p: Vector3, giro: float) -> void:
	bloque(p, Vector3(1.1, 7.0, 1.1), TRONCO)
	var camino := []
	for k in 4:
		var a := giro + k * 1.5
		var q := p + Vector3(cos(a) * 2.1, 1.7 + 1.6 * k, sin(a) * 2.1)
		bloque_t(Vector3(2.3, 0.3, 2.3), Transform3D(Basis.IDENTITY, q + Vector3.DOWN * 0.15), HOJA.lightened(0.06 * (k % 2)))
		adorno((q + p + Vector3.UP * q.y) * 0.5 + Vector3.DOWN * 0.45, Vector3(2.0, 0.25, 0.25), TRONCO, false, Vector3(0, -a, 0))
		camino.append(q)
	recorridos.append(camino)
	for k in 5:
		var a := giro + 0.7 + TAU * k / 5.0
		adorno(p + Vector3(cos(a) * 1.7, 9.4 + 0.3 * (k % 2), sin(a) * 1.7), Vector3(2.8, 1.7, 2.8), HOJA.darkened(0.06 * (k % 3)), false, Vector3(0, a, 0))
	adorno(p + Vector3.UP * 10.6, Vector3(3.2, 1.5, 3.2), HOJA.lightened(0.1))

func _cosas() -> void:
	cajas([Vector3(-20, 0, -11), Vector3(-21.3, 0, -11), Vector3(-20.6, 1.2, -11), Vector3(9, 0, -24), Vector3(30, 0, -16), Vector3(-3, 0, 9), Vector3(7.5, 0, 14), Vector3(-20.5, 4.2, -27), Vector3(-10, 4.2, -17), Vector3(-30, 0, 3)])
	barriles([Vector3(2, 0, -30), Vector3(-26, 0, -12), Vector3(28.5, 0, -14), Vector3(8.5, 0, 28), Vector3(-9, 4.2, -28), Vector3(23, 4.0, -23)])
	baldes([Vector3(13, 0, 8), Vector3(-14, 0, -17), Vector3(5, 0, 6), Vector3(19, 0, -18)])
	pesadas([Vector3(6, 0, -14)])
	for p in [Vector3(-3, 0, -8), Vector3(8, 0, 21), Vector3(-9, 0, 13), Vector3(24, 0, -8), Vector3(-29, 0, -6)]:
		bloque(p, Vector3(2.4, 1.3, 1.6), PAJA)
	var A := Auto.Clase
	vehiculos = [[A.VACA, Vector3(16, 0.1, 12), 0.6], [A.VACA, Vector3(25, 0.1, 13), 2.4], [A.VACA, Vector3(24, 0.1, 19), -1.2], [A.VACA, Vector3(-2, 0.1, 17), 0.0],
		[A.CHANCHO, Vector3(14, 0.1, 25), 0.4], [A.CHANCHO, Vector3(16.5, 0.1, 22), 2.0], [A.CHANCHO, Vector3(20, 0.1, -13), 1.0], [A.CHANCHO, Vector3(-26, 0.1, -3), -1.0]]
	apariciones = [Vector3(0, 0.2, 30), Vector3(0, 0.2, -30), Vector3(-31, 0.2, -30), Vector3(31, 0.2, -31), Vector3(-31, 0.2, 31), Vector3(20, 0.2, 9), Vector3(-15, 0.2, -8), Vector3(29, 0.2, 0), Vector3(-15, 4.4, -28), Vector3(-30, 0.2, 5)]
	objetos = [[106, Vector3(-22, 0, 20.5)], [106, Vector3(-15, 4.2, -15.2)],
		[Armas.BAZOOCA, Vector3(6.9, 6.5, 2.3)], [Armas.RIFLE, Vector3(-26.4, 10.0, -21)], [Armas.ESCOPETA, Vector3(-15, 0, -20)], [Armas.ESCOPETA, Vector3(22, 0, -24)], [Armas.SUBFUSIL, Vector3(0, 0, -20)], [Armas.SUBFUSIL, Vector3(8, 0, 9)], [Armas.LANZAGRANADAS, Vector3(17, 4.0, -22)],
		[Armas.HACHA, Vector3(-3, 0, -12)], [Armas.HACHA, Vector3(26, 0, 27)], [Armas.BATE, Vector3(-12, 0, 19.7)], [Armas.BATE, Vector3(20, 0, 3)], [Armas.ESPADA, Vector3(-28, 0, -14)], [Armas.PISTOLA, Vector3(-24, 0, 4)],
		[Objetos.BOTIQUIN, Vector3(24, 0, -28)], [Objetos.BOTIQUIN, Vector3(-20.5, 4.2, -22)], [Objetos.BOTIQUIN, Vector3(4, 0, 26)], [Objetos.MUNICION, Vector3(28, 0, -4)], [Objetos.MUNICION, Vector3(-18, 0, -28)], [Objetos.MUNICION, Vector3(-4, 0, 21)], [Objetos.CHALECO, Vector3(4.5, 0, 0)]]
