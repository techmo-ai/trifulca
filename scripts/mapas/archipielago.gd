extends Mapa
# "Archipiélago": mucha más agua que tierra. Islas, un muelle, un faro, un barco hundido y una plataforma petrolera.
const ARENA := Color(0.93, 0.82, 0.58)
const PASTO := Color(0.42, 0.66, 0.34)
const TRONCO := Color(0.52, 0.36, 0.22)
const HOJA := Color(0.24, 0.55, 0.28)
const TABLA := Color(0.64, 0.45, 0.28)
const ROCA := Color(0.5, 0.48, 0.5)
const OXIDO := Color(0.55, 0.29, 0.2)
const ACERO := Color(0.42, 0.47, 0.53)
const AVISO := Color(0.96, 0.72, 0.14)
const BLANCO := Color(0.95, 0.94, 0.9)
const FONDO := -7.0
const ISLAS := [[Vector3(0, 0, 0), 30.0], [Vector3(0, 0, -88), 13.0], [Vector3(78, 0, 68), 15.0], [Vector3(-16, 0, 92), 17.0], [Vector3(-94, 0, 14), 17.0], [Vector3(-66, 0, -72), 10.0]]

func armar() -> void:
	zona = Rect2(-150, -150, 300, 300)
	vista = Vector3(105, 46, 2)
	lado_zona = 150.0
	baldosa = 30.0
	lejos = 460.0
	con_auto = false
	bots_manejan = true
	misiles_heli = true
	paso_rutas = 2.5
	limite_mar = 138.0
	cielo = Color(0.55, 0.82, 0.95)
	ambiente = Color(0.82, 0.9, 1.0)
	fuerza_ambiente = 0.62
	sol_color = Color(1.0, 0.94, 0.8)
	sol_fuerza = 0.85
	sol_giro = Vector3(-50, 30, 0)
	poner_cupula(Vector3(0, -40, 0), 215.0)
	piso(-215, -215, 215, 215, FONDO, Color(0.2, 0.42, 0.5), [], 1.0)
	agua(-225, -225, 225, 225, 0.0, FONDO - 1.0, ISLAS)
	for i in ISLAS:
		_isla(i[0], i[1])
	_centro()
	_muelle()
	_plataforma(Vector3(92, 0, -34))
	_hundido(Vector3(46, 0, -82))
	_chicas()
	_boyas()
	_flota()

func _isla(c: Vector3, r: float) -> void:
	tronco(c + Vector3.UP * FONDO, r + 20.0, r + 7.0, -FONDO - 2.2, ARENA.darkened(0.25), ARENA.darkened(0.2), 14)
	tronco(c + Vector3.DOWN * 2.2, r + 7.0, r, 3.0, ARENA, ARENA, 14)
	tronco(c + Vector3.UP * 0.7, r - 2.5, r - 4.0, 0.5, PASTO.darkened(0.1), PASTO, 14, 0.2)
	var n := int(r * 0.35)
	for k in n:
		var g := TAU * k / n + r
		_palmera(c + Vector3(cos(g), 0, sin(g)) * (r - 1.6) + Vector3.UP * 0.75, g)

func _palmera(p: Vector3, g: float) -> void:
	bloque(p, Vector3(0.36, 4.6, 0.36), TRONCO, g)
	for k in 6:
		var a := g + TAU * k / 6.0
		var d := Vector3(cos(a), 0, sin(a))
		adorno(p + Vector3.UP * 4.6 + d * 1.1, Vector3(2.4, 0.1, 0.6), HOJA if k % 2 else HOJA.lightened(0.12), false, Vector3(0, -a, -0.35))
	for k in 2:
		adorno(p + Vector3(0.25 - 0.5 * k, 4.3, 0.2), Vector3.ONE * 0.3, TRONCO.darkened(0.2))

# Pueblo con el faro en el cerro
func _centro() -> void:
	tronco(Vector3(-8, 1.1, -8), 13.0, 5.5, 5.0, ROCA, PASTO, 9)
	rampa(Vector3(7.5, 1.15, -8), Vector3(-4.0, 6.1, -8), 3.0, TABLA)
	var f := Vector3(-8, 6.1, -8)
	for k in 6:
		tronco(f + Vector3.UP * k * 2.0, 2.0 - k * 0.12, 1.88 - k * 0.12, 2.0, BLANCO if k % 2 else Color(0.84, 0.2, 0.18), BLANCO, 10)
	bloque(f + Vector3.UP * 12.0, Vector3(5.0, 0.3, 5.0), ACERO)
	escalera(f + Vector3(0, 0, 2.6), 12.3, Vector3.FORWARD, ACERO)
	bloque(f + Vector3.UP * 12.3, Vector3(1.6, 0.3, 1.6), ACERO)
	adorno(f + Vector3.UP * 13.3, Vector3(1.2, 1.4, 1.2), Color(1, 0.95, 0.6), true)
	adorno(f + Vector3.UP * 14.2, Vector3(2.0, 0.4, 2.0), Color(0.84, 0.2, 0.18))
	for s in [-1.0, 1.0]:
		baranda(f + Vector3(2.4 * s, 12.3, -2.4), f + Vector3(2.4 * s, 12.3, 2.4), BLANCO)
	arma(Armas.RIFLE, f + Vector3(1.8, 12.4, -1.8))
	_casa(Vector3(13, 1.2, 10), Color(0.3, 0.62, 0.7))
	_casa(Vector3(-13, 1.2, 14), Color(0.93, 0.56, 0.36))
	_casa(Vector3(14, 1.2, -15), Color(0.86, 0.75, 0.4))
	cajas([Vector3(5, 1.2, 12), Vector3(6.3, 1.2, 12), Vector3(5.6, 2.4, 12), Vector3(-3, 1.2, 18), Vector3(20, 1.2, -3)])
	barriles([Vector3(7, 1.2, 4), Vector3(-19, 1.2, 4), Vector3(8, 1.2, -18)])
	arma(Armas.MINIGUN, Vector3(0, 1.3, 6))
	arma(Armas.ESCOPETA, Vector3(13, 1.4, 10))
	arma(Armas.HACHA, Vector3(-13, 1.4, 14))
	arma(Objetos.CHALECO, Vector3(14, 1.4, -15))
	arma(Objetos.BOTIQUIN, Vector3(4, 1.3, -21))
	for p in [Vector3(20, 1.2, 4), Vector3(-20, 1.2, 8), Vector3(3, 1.2, 21), Vector3(18, 1.2, -10)]:
		apariciones.append(p)

# Casa sobre el pasto, abierta por dos lados
func _casa(c: Vector3, color: Color) -> void:
	muro(Vector2(c.x - 3.5, c.z - 3), Vector2(c.x + 3.5, c.z - 3), c.y, 3.0, color, [[2.6, 1.8, 0.0, 2.3, -1]], 0.25)
	muro(Vector2(c.x - 3.5, c.z + 3), Vector2(c.x + 3.5, c.z + 3), c.y, 3.0, color, [[2.6, 1.8, 0.0, 2.3, -1]], 0.25)
	muro(Vector2(c.x - 3.5, c.z - 3), Vector2(c.x - 3.5, c.z + 3), c.y, 3.0, color, [[2.0, 2.0, 0.9, 2.2, T.VIDRIO]], 0.25)
	muro(Vector2(c.x + 3.5, c.z - 3), Vector2(c.x + 3.5, c.z + 3), c.y, 3.0, color, [[2.0, 2.0, 0.9, 2.2, T.VIDRIO]], 0.25)
	bloque(c + Vector3.UP * 3.0, Vector3(8.2, 0.25, 7.2), TRONCO)
	adorno(c + Vector3.UP * 3.35, Vector3(7.0, 0.2, 6.0), Color(0.86, 0.68, 0.38))

func _pilote(p: Vector3, y: float) -> void:
	bloque(Vector3(p.x, FONDO, p.z), Vector3(0.4, y - FONDO + 0.7, 0.4), TRONCO)

func _muelle() -> void:
	var z := 60.0
	bloque(Vector3(-16, 0.4, 66), Vector3(3.4, 0.35, 22), TABLA)
	bloque(Vector3(-16, 0.4, 54), Vector3(30, 0.35, 3.4), TABLA)
	for x in [-30, -23, -9, -2]:
		_pilote(Vector3(x, 0, 52.2), 0.7)
	for q in [58, 64, 70]:
		_pilote(Vector3(-17.9, 0, q), 0.7)
		_pilote(Vector3(-14.1, 0, q), 0.7)
	rampa(Vector3(-16, 0.74, 76.5), Vector3(-16, 1.2, 80.5), 3.4, TABLA)
	bloque(Vector3(-16, 1.2, 92), Vector3(9, 4.2, 7), Color(0.7, 0.3, 0.24))
	adorno(Vector3(-16, 5.5, 92), Vector3(10, 0.3, 8), ACERO)
	cartel("MUELLE", Vector3(-16, 4.6, 88.4), PI, BLANCO, 160)
	escalera(Vector3(-10.9, 1.2, 92), 4.2, Vector3.LEFT, ACERO)
	cajas([Vector3(-25, 0.75, 54), Vector3(-7, 0.75, 54), Vector3(-6, 1.2, 97), Vector3(-26, 1.2, 90)])
	pesadas([Vector3(-24, 1.2, 97)])
	arma(Armas.BAZOOCA, Vector3(-16, 5.7, 92))
	arma(Armas.SUBFUSIL, Vector3(-3, 0.85, 54))
	arma(Objetos.BOTIQUIN, Vector3(-28, 0.85, 54))
	apariciones.append_array([Vector3(-8, 1.2, 85), Vector3(-24, 1.2, 86)])

# Plataforma petrolera: el helicóptero está en el techo
func _plataforma(c: Vector3) -> void:
	for x in [-8, 8]:
		for z in [-8, 8]:
			bloque(c + Vector3(x, FONDO, z), Vector3(1.6, 4.0 - FONDO, 1.6), AVISO)
	piso(c.x - 12, c.z - 12, c.x + 12, c.z + 12, 4.4, ACERO, [], 0.5)
	bloque(c + Vector3(0, 0.05, 13.4), Vector3(8, 0.4, 3.4), OXIDO)
	for x in [-3.4, 3.4]:
		_pilote(c + Vector3(x, 0, 14.6), 0.4)
	escalera(c + Vector3(0, 0.45, 12.55), 3.95, Vector3.FORWARD, AVISO)
	bloque(c + Vector3(-6.5, 4.4, -6), Vector3(9, 3.6, 9), Color(0.72, 0.74, 0.76))
	rampa(c + Vector3(9.5, 4.42, -7.5), c + Vector3(-1.9, 8.0, -7.5), 2.6, OXIDO)
	piso(c.x - 11.4, c.z - 11, c.x - 1.6, c.z - 1, 8.1, ACERO.darkened(0.2), [], 0.15)
	adorno(c + Vector3(-6.5, 8.12, -6), Vector3(5.5, 0.02, 0.7), AVISO)
	for x in [-9.0, -4.0]:
		adorno(c + Vector3(x, 8.12, -6), Vector3(0.7, 0.02, 4.5), AVISO)
	bloque(c + Vector3(8, 4.4, 7), Vector3(2.4, 12, 2.4), OXIDO)
	adorno(c + Vector3(8, 16.8, 7), Vector3(1.0, 1.6, 1.0), Color(1, 0.6, 0.15), true)
	for s in [-1.0, 1.0]:
		baranda(c + Vector3(11.8 * s, 4.4, -11.8), c + Vector3(11.8 * s, 4.4, 11.8), AVISO)
	tanques([c + Vector3(-8, 4.4, 8), c + Vector3(-5.5, 4.4, 8)])
	barriles([c + Vector3(3, 4.4, 5), c + Vector3(9, 4.4, 0)])
	cajas([c + Vector3(-9, 4.4, 2), c + Vector3(4, 4.4, 9.5)])
	arma(Armas.LANZAGRANADAS, c + Vector3(4, 4.5, 2))
	arma(Objetos.CHALECO, c + Vector3(-9.5, 4.5, 10))
	apariciones.append(c + Vector3(1, 4.4, 8))
	vehiculos.append([Auto.Clase.HELICOPTERO, c + Vector3(-6.5, 8.2, -6), 0.0])
	vehiculos.append([Auto.Clase.COHETE, c + Vector3(-1.0, 8.1, -6), 0.0])

# Carguero partido: la mitad asoma inclinada
func _hundido(c: Vector3) -> void:
	var b := Basis.from_euler(Vector3(0.16, 0.6, 0.1))
	var t := Transform3D(b, c)
	bloque_t(Vector3(9, 6, 26), t * Transform3D(Basis.IDENTITY, Vector3(0, -2.4, 0)), OXIDO)
	bloque_t(Vector3(9.1, 0.7, 26.1), t * Transform3D(Basis.IDENTITY, Vector3(0, 0.3, 0)), Color(0.3, 0.32, 0.36))
	bloque_t(Vector3(6.5, 4.5, 5), t * Transform3D(Basis.IDENTITY, Vector3(0, 2.9, -8)), BLANCO.darkened(0.12))
	bloque_t(Vector3(2.2, 3.5, 2.2), t * Transform3D(Basis.IDENTITY, Vector3(0, 6.8, -8)), Color(0.75, 0.22, 0.16))
	for x in [-3.4, 3.4]:
		bloque_t(Vector3(1.6, 1.8, 3.0), t * Transform3D(Basis.IDENTITY, Vector3(x * 0.7, 1.5, 3)), AVISO.darkened(0.2))
	arma(Armas.LANZALLAMAS, t * Vector3(0, 0.7, 0) + Vector3.UP * 0.1)
	arma(Objetos.MUNICION, t * Vector3(3, 0.7, -3) + Vector3.UP * 0.1)

func _chicas() -> void:
	for d in [[Vector3(0, 1.2, -88), Armas.ESPADA, Armas.RIFLE], [Vector3(78, 1.2, 68), Armas.BAZOOCA, Armas.PISTOLA], [Vector3(-94, 1.2, 14), Armas.ESCOPETA, Armas.SUBFUSIL], [Vector3(-66, 1.2, -72), Armas.MINIGUN, Objetos.BOTIQUIN]]:
		var c: Vector3 = d[0]
		arma(d[1], c + Vector3(0, 0.1, 2))
		arma(d[2], c + Vector3(-4, 0.1, -3))
		for k in 3:
			var g := k * 1.5 + 0.2
			bloque(c + Vector3(cos(g) * 4.5, -0.3, sin(g) * 4.5), Vector3(2.4, 1.6 + k * 0.5, 2.0), ROCA.lightened(0.05 * k), g)
		cajas([c + Vector3(2, 0, -3.5)])
		if d[2] != Objetos.BOTIQUIN:
			apariciones.append(c + Vector3(-1, 0, -6))
	arma(Objetos.BOTIQUIN, Vector3(-101, 1.3, 14))
	for p in [Vector3(38, 0, 40), Vector3(-48, 0, -30), Vector3(-52, 0, 62), Vector3(48, 0, -44), Vector3(112, 0, 26)]: # peñones
		tronco(p + Vector3.UP * FONDO, 6.0, 2.0, -FONDO + 2.6, ROCA, ROCA.lightened(0.15), 7, p.x)

func _boyas() -> void:
	for k in 40:
		var g := TAU * k / 40.0
		var p := Vector3(cos(g), 0, sin(g)) * limite_mar
		adorno(p + Vector3.UP * 0.4, Vector3(0.9, 1.1, 0.9), Color(0.92, 0.28, 0.16) if k % 2 else BLANCO)
		adorno(p + Vector3.UP * 1.2, Vector3(0.3, 0.6, 0.3), AVISO, true)

func _flota() -> void:
	var c := Auto.Clase
	vehiculos.append_array([
		[c.YATE_GRANDE, Vector3(46, 0, 8), 0.0], [c.YATE, Vector3(-58, 0, 34), 0.9], [c.YATE, Vector3(28, 0, -58), -1.2],
		[c.LANCHA, Vector3(-27, 0, 49), 0.0], [c.LANCHA, Vector3(-6, 0, 49), 0.0], [c.LANCHA, Vector3(39, 0, -10), 0.0], [c.LANCHA, Vector3(-39, 0, 6), 0.0], [c.LANCHA, Vector3(92, 0, -14), 1.5], [c.LANCHA, Vector3(-74, 0, 34), -0.6],
		[c.MOTO_AGUA, Vector3(-22, 0, 58), 0.0], [c.MOTO_AGUA, Vector3(-10, 0, 58), 0.0], [c.MOTO_AGUA, Vector3(6, 0, 40), 2.0], [c.MOTO_AGUA, Vector3(0, 0, -110), 0.0], [c.MOTO_AGUA, Vector3(76, 0, 46), 1.0], [c.MOTO_AGUA, Vector3(62, 0, 88), 1.0], [c.MOTO_AGUA, Vector3(-94, 0, -9), 0.5], [c.MOTO_AGUA, Vector3(-50, 0, -58), 0.0], [c.MOTO_AGUA, Vector3(12, 0, -72), 0.0], [c.MOTO_AGUA, Vector3(-16, 0, -38), 0.0]])
