extends Mapa
# "Puerto": muelle con contenedores apilados, dos grúas y un barco amarrado.
const MUELLE := Color(0.44, 0.42, 0.42)
const COLORES := [Color(0.72, 0.25, 0.16), Color(0.16, 0.42, 0.5), Color(0.8, 0.55, 0.16), Color(0.25, 0.45, 0.28), Color(0.5, 0.32, 0.5)]
const CASCO := Color(0.42, 0.14, 0.13)
const CUBIERTA := Color(0.5, 0.42, 0.34)
const BLANCO := Color(0.82, 0.8, 0.76)
const GRUA := Color(0.88, 0.58, 0.12)
const CHAPA := Color(0.36, 0.42, 0.48)
const V := T.VIDRIO
const M := T.TABIQUE

# Contenedor de 6 x 2,6 x 2,6. hueco: se puede pasar por adentro.
func _cont(x: float, z: float, nivel: int, a_lo_largo: bool, c: int, hueco := false) -> void:
	var y := nivel * 2.6
	var col: Color = COLORES[c]
	var largo := Vector3(6, 2.6, 2.6) if a_lo_largo else Vector3(2.6, 2.6, 6)
	if hueco:
		var lado := Vector3(0, 0, 1.22) if a_lo_largo else Vector3(1.22, 0, 0)
		var chapa := Vector3(6, 2.6, 0.16) if a_lo_largo else Vector3(0.16, 2.6, 6)
		for s in [-1, 1]:
			bloque(Vector3(x, y, z) + lado * s, chapa, col)
		bloque(Vector3(x, y + 2.44, z), Vector3(largo.x, 0.16, largo.z), col)
	else:
		bloque(Vector3(x, y, z), largo, col)
	for k in 9: # nervaduras de la chapa
		var d := -2.6 + k * 0.65
		for s in [-1, 1]:
			adorno(Vector3(x, y + 1.3, z) + (Vector3(d, 0, 1.33 * s) if a_lo_largo else Vector3(1.33 * s, 0, d)), Vector3(0.2, 2.3, 0.06) if a_lo_largo else Vector3(0.06, 2.3, 0.2), col.darkened(0.22))

func _grua(x: float) -> void:
	for s in [-1, 1]:
		for z in [-16, 8]:
			bloque(Vector3(x + 5 * s, 0, z), Vector3(0.9, 14, 0.9), GRUA)
		bloque(Vector3(x + 5 * s, 13.2, -4), Vector3(0.8, 0.8, 26), GRUA)
		adorno(Vector3(x + 5 * s, 6.5, -4), Vector3(0.4, 0.4, 24), GRUA.darkened(0.15))
	bloque(Vector3(x, 14, 4), Vector3(1.2, 1.0, 50), GRUA)
	bloque(Vector3(x, 14, -16), Vector3(11, 0.8, 0.8), GRUA)
	bloque(Vector3(x, 14, 8), Vector3(11, 0.8, 0.8), GRUA)
	bloque(Vector3(x + 1.6, 11.8, 6), Vector3(2, 2, 2.4), BLANCO)
	adorno(Vector3(x + 1.6, 12.9, 7.24), Vector3(1.7, 1.0, 0.06), Color(1, 0.9, 0.5), true)

func armar() -> void:
	vehiculos = [[Auto.Clase.BICI, Vector3(-56, 0.3, -10), PI], [Auto.Clase.BICI, Vector3(56, 0.3, 4), 0.0], [Auto.Clase.COHETE, Vector3(8, 0.1, 10), 0.0]]
	zona = Rect2(-60, -40, 120, 78)
	centro = Vector3(0, 0, -2)
	vista = Vector3(32, 17, 2)
	lugar_auto = Vector3(2, 0.3, -33)
	cielo = Color(0.32, 0.17, 0.2)
	ambiente = Color(0.75, 0.62, 0.7)
	fuerza_ambiente = 0.68
	sol_color = Color(1.0, 0.68, 0.45)
	sol_fuerza = 0.95
	sol_giro = Vector3(-34, 150, 0)
	apariciones = [Vector3(-56, 0.2, -14), Vector3(56, 0.2, 8), Vector3(-30, 3.2, 20.5), Vector3(21, 3.2, 19), Vector3(-20, 0.2, -36), Vector3(26, 0.2, -36), Vector3(-54, 0.2, 10), Vector3(54, 0.2, -25), Vector3(4, 0.2, 10)]
	ciudad(105, -26, Color(0.17, 0.09, 0.13), Color(1, 0.7, 0.35))
	adorno(Vector3(-70, 16, 130), Vector3(20, 20, 0.5), Color(1, 0.62, 0.3), true, Vector3(0, 0.4, 0.78))
	piso(-60, -40, 60, 14, 0, MUELLE, [], 3.0)
	acido(-75, 14, 75, 60, -1.9, -9, "agua", Color(0.14, 0.24, 0.36))
	for k in 24:
		adorno(Vector3(-57.5 + k * 5, 0.02, 13.4), Vector3(2.4, 0.04, 0.8), Color(0.88, 0.72, 0.18))
	for k in 9: # amarras
		bloque(Vector3(-52 + k * 13, 0, 12.4), Vector3(0.6, 0.6, 0.6), Color(0.2, 0.2, 0.22))
	muro(Vector2(-60, -40), Vector2(60, -40), 0, 6, CHAPA, [], 1)
	muro(Vector2(-60, -40), Vector2(-60, 14), 0, 6, CHAPA, [], 1)
	muro(Vector2(60, -40), Vector2(60, 14), 0, 6, CHAPA, [], 1)

	# Barco: bodega a 0 m, cubierta a 3 m, puente a 3 y 7 m
	bloque(Vector3(-6, -5, 26), Vector3(62, 5, 16), CASCO)
	muro(Vector2(-37, 18.2), Vector2(25, 18.2), 0, 2.5, CASCO)
	muro(Vector2(-37, 33.8), Vector2(25, 33.8), 0, 2.5, CASCO)
	muro(Vector2(-36.8, 18), Vector2(-36.8, 34), 0, 2.5, CASCO)
	muro(Vector2(24.8, 18), Vector2(24.8, 34), 0, 2.5, CASCO)
	for k in 3: # proa
		bloque(Vector3(-38.5 - k * 2.4, -4, 26), Vector3(3, 7 + k * 0.5, 12 - k * 4), CASCO.lightened(0.05 * k))
	piso(-37, 18, 25, 34, 3, CUBIERTA, [Rect2(-24, 22, 14, 8), Rect2(-4, 22, 8, 8)])
	escalera(Vector3(-23.35, 0, 26), 3, Vector3.LEFT)
	escalera(Vector3(3.35, 0, 26), 3, Vector3.RIGHT)
	muro(Vector2(-7, 18), Vector2(-7, 34), 0, 2.5, CASCO.lightened(0.15), [[3, 3, 0, 2.3, M], [10, 2.6, 0, 2.3, -1]], 0.3)
	for t in [[-37, -28], [-24, 14.4], [17.6, 25]]:
		baranda(Vector3(t[0], 3, 18.15), Vector3(t[1], 3, 18.15), BLANCO)
	baranda(Vector3(-37, 3, 33.85), Vector3(25, 3, 33.85), BLANCO)
	muro(Vector2(12, 20.5), Vector2(24, 20.5), 3, 3.5, BLANCO, [[2, 5, 1.0, 2.7, V], [8.5, 2.6, 0, 2.6, -1]], 0.3)
	muro(Vector2(12, 32), Vector2(24, 32), 3, 3.5, BLANCO, [[3, 5, 1.0, 2.7, V]], 0.3)
	muro(Vector2(12.1, 20.5), Vector2(12.1, 32), 3, 3.5, BLANCO, [[1, 2.6, 0, 2.6, -1], [4.5, 5, 1.0, 2.7, V]], 0.3)
	muro(Vector2(23.9, 20.5), Vector2(23.9, 32), 3, 3.5, BLANCO, [[3, 5, 1.0, 2.7, V]], 0.3)
	piso(11.5, 20, 24.5, 32.5, 7, BLANCO.darkened(0.15))
	escalera(Vector3(11, 3, 31), 4, Vector3.RIGHT)
	bloque(Vector3(20, 7, 27), Vector3(3, 4.5, 3), CASCO)
	adorno(Vector3(20, 10.4, 27), Vector3(3.1, 0.8, 3.1), GRUA)
	rampa(Vector3(-26, 0, 11.6), Vector3(-26, 3, 18.05), 3.4, CHAPA)
	rampa(Vector3(16, 0, 11.6), Vector3(16, 3, 18.05), 3, CHAPA)
	cartel("LA PORFIADA", Vector3(-6, 1.3, 17.9), PI, BLANCO, 150)
	lampara(Vector3(-17, 2.2, 32), Color(1, 0.6, 0.25), 13, 2.4)
	lampara(Vector3(0, 2.2, 32), Color(0.4, 1.0, 0.7), 12, 2.2)
	lampara(Vector3(18, 6.2, 26), Color(1, 0.85, 0.55), 12, 2.4)

	# Contenedores: pasillos, escalones y puentes
	for c in [[-44, -4, 0, true, 0], [-44, -4, 1, true, 1], [-37.6, -4, 0, true, 2, true], [-44, 4, 0, true, 3], [-37.6, 4, 0, true, 4], [-37.6, 4, 1, true, 0], [-28, -10, 0, false, 1], [-28, -10, 1, false, 2], [-28, -3.6, 0, false, 0],
			[-20, 2, 0, true, 4], [-20, 2, 1, true, 3], [-20, -6, 0, true, 2, true], [-20, -22, 0, true, 0], [-13.6, -22, 0, true, 1], [-13.6, -22, 1, true, 4], [-4, -26, 0, false, 3], [-4, -14, 0, false, 2, true], [-4, -4, 0, false, 0], [-4, -4, 1, false, 1],
			[6, -8, 0, true, 1], [6, 2, 0, true, 3, true], [12.4, 2, 0, true, 0], [12.4, 2, 1, true, 2], [14, -16, 0, false, 4], [14, -22.4, 0, false, 1], [14, -22.4, 1, false, 3], [22, -10, 0, true, 2], [22, -10, 1, true, 0], [28.4, -10, 0, true, 3], [40, -6, 0, false, 4], [40, 0.4, 0, false, 1, true],
			[50, -4, 0, true, 0], [50, -4, 1, true, 2], [50, 4, 0, true, 1], [-52, -12, 0, false, 2]]:
		_cont(c[0], c[1], c[2], c[3], c[4], c.size() > 5)
	for e in [[Vector3(-47.65, 0, -4), 5.2, Vector3.RIGHT], [Vector3(-23.65, 0, 2), 5.2, Vector3.RIGHT], [Vector3(15.95, 0, 2), 5.2, Vector3.LEFT], [Vector3(-4, 0, -0.35), 5.2, Vector3.FORWARD], [Vector3(14, 0, -26.05), 5.2, Vector3.BACK], [Vector3(53.65, 0, -4), 5.2, Vector3.LEFT], [Vector3(18.35, 0, -10), 5.2, Vector3.RIGHT]]:
		escalera(e[0], e[1], e[2])
	pieza(M, Vector3(-10.5, 5.2, 0.0), Vector3(12, 0.25, 2.2)) # tablón entre pilas
	pieza(M, Vector3(3.4, 5.2, 0.2), Vector3(12.2, 0.25, 2.2))
	saltos([Vector3(14, 5.2, -22), Vector3(18.6, 6.0, -22), Vector3(23.6, 6.2, -22), Vector3(28.4, 6.0, -22)], CHAPA.lightened(0.2))
	recorridos.append([Vector3(28.4, 6.0, -22), Vector3(34, 5.5, -22)])
	_grua(-13)
	_grua(28)
	colgado(Vector3(-13, 3.8, 4.6), Vector3(3, 1.6, 2.4), 14)
	colgado(Vector3(-13, 2.2, 26), Vector3(2.4, 1.6, 2.4), 14)
	colgado(Vector3(28, 4.4, -17.2), Vector3(2.6, 1.6, 2.4), 14)
	colgado(Vector3(28, 4.6, 4), Vector3(2.6, 2.0, 2.6), 14)

	# Galpón, al este
	muro(Vector2(32, -14.2), Vector2(58, -14.2), 0, 5, CHAPA, [[3, 5, 0, 3.6, -1], [11, 4, 0, 3, T.LADRILLO], [18, 5, 1.2, 3.4, V]])
	muro(Vector2(32.2, -39), Vector2(32.2, -14), 0, 5, CHAPA, [[4, 3, 0, 2.8, M], [13, 5, 0, 3.6, -1]])
	muro(Vector2(57.8, -39), Vector2(57.8, -14), 0, 5, CHAPA)
	piso(32, -39.5, 58, -14, 5.5, CHAPA.darkened(0.2), [Rect2(42, -28, 6, 5)])
	pieza(V, Vector3(45, 5.3, -25.5), Vector3(6, 0.18, 5))
	escalera(Vector3(31.35, 0, -33), 5.5, Vector3.RIGHT)
	for z in [-34, -30, -20]:
		pieza(T.ESTANTE, Vector3(51, 0, z), Vector3(8, 3.6, 1.2))
	lampara(Vector3(39, 4.6, -20), Color(0.45, 0.7, 1.0), 14, 2.6)
	lampara(Vector3(45, 4.6, -32), Color(1.0, 0.6, 0.3), 14, 2.6)
	# Oficina, al oeste
	muro(Vector2(-58, -24.2), Vector2(-42, -24.2), 0, 3.5, BLANCO.darkened(0.2), [[2, 2.6, 0, 2.6, -1], [6, 5, 0.9, 2.6, V], [12, 2.6, 0, 2.6, M]])
	muro(Vector2(-42.2, -39), Vector2(-42.2, -24), 0, 3.5, BLANCO.darkened(0.2), [[3, 2.6, 0, 2.6, -1], [8, 5, 0.9, 2.6, V]])
	muro(Vector2(-57.8, -39), Vector2(-57.8, -24), 0, 3.5, BLANCO.darkened(0.2))
	piso(-58, -39.5, -42, -24, 4, BLANCO.darkened(0.35))
	rampa(Vector3(-32.6, 0, -31), Vector3(-42, 4, -31), 3, CHAPA)
	bloque(Vector3(-52, 0, -32), Vector3(3, 0.9, 1.2), CUBIERTA)
	lampara(Vector3(-50, 3.1, -31), Color(1.0, 0.85, 0.55), 13, 2.4)
	for p in [[-32, -16], [-34, 9], [2, 7], [20, -30], [34, 8]]: # postes de luz
		bloque(Vector3(p[0], 0, p[1]), Vector3(0.22, 6, 0.22), Color(0.2, 0.2, 0.22))
		lampara(Vector3(p[0], 5.8, p[1]), Color(1.0, 0.75, 0.4), 15, 2.4)

	cajas([Vector3(-33, 0, 0), Vector3(-34.3, 0, 0), Vector3(-33.6, 1.2, 0), Vector3(-15, 0, -12), Vector3(-10, 0, 8), Vector3(1, 0, -20), Vector3(2.3, 0, -20), Vector3(9, 0, -30), Vector3(24, 0, 2), Vector3(24, 1.2, 2), Vector3(25.3, 0, 2), Vector3(35, 0, -26), Vector3(36.3, 0, -26), Vector3(35.6, 1.2, -26),
		Vector3(-33, 3, 31), Vector3(-31.7, 3, 31), Vector3(-8, 3, 31.5), Vector3(8, 3, 21), Vector3(-21, 0, 32), Vector3(-19.7, 0, 32), Vector3(-12, 0, 20), Vector3(-2, 0, 31), Vector3(-55, 0, 3), Vector3(56, 0, -10), Vector3(-46, 0, -37)])
	barriles([Vector3(-24, 0, -14), Vector3(-25, 0, -14), Vector3(-9, 0, 5), Vector3(9, 0, -12), Vector3(20, 0, 5), Vector3(34, 0, -12), Vector3(45, 0, 8), Vector3(-48, 0, 8), Vector3(38, 0, -36), Vector3(56, 0, -17), Vector3(-55, 0, -26), Vector3(-27, 3, 20), Vector3(9, 3, 32), Vector3(-15, 0, 21), Vector3(-6, 0, 20), Vector3(20, 0, -36), Vector3(-37, 0, -34)])
	baldes([Vector3(-18, 0, -14), Vector3(3, 0, -3), Vector3(20, 0, -3), Vector3(-12, 3, 20), Vector3(22, 3, 24), Vector3(40, 0, -24), Vector3(-48, 0, -27), Vector3(10, 0, 8)])
	fuegos([Vector3(-40, 0, -12), Vector3(8, 0, -22), Vector3(33, 0, 4), Vector3(-10, 0, -32), Vector3(54, 0, 10), Vector3(-34, 3, 23)])
	pesadas([Vector3(-22, 0, -30), Vector3(38, 0, 10), Vector3(-9.0, 3, 19.6), Vector3(26, 0, -24)])

	objetos = [[Armas.BAZOOCA, Vector3(16, 7, 24)], [Armas.MINIGUN, Vector3(-4, 5.2, -5)], [Armas.RIFLE, Vector3(-46, 5.2, -4)], [Armas.RIFLE, Vector3(52, 5.2, -4)], [Armas.ESCOPETA, Vector3(0, 0, 26)], [Armas.LANZAGRANADAS, Vector3(40, 0, -30)], [Armas.SUBFUSIL, Vector3(-18, 0, 26)], [Armas.SUBFUSIL, Vector3(20, 0, -20)], [Armas.SUBFUSIL, Vector3(-55, 0, -32)],
		[Armas.ESPADA, Vector3(-33, 3, 26)], [Armas.ESPADA, Vector3(-37.6, 0, -4)], [Armas.BATE, Vector3(6, 0, 2)], [Armas.BATE, Vector3(-20, 0, -6)], [Armas.HACHA, Vector3(40, 0, 0.4)], [Armas.PISTOLA, Vector3(16, 0, 9)], [Armas.LANZALLAMAS, Vector3(-4, 0, -12)], [Objetos.CHALECO, Vector3(-30, 0, 10)], [Objetos.CHALECO, Vector3(34, 0, -2)],
		[Objetos.MUNICION, Vector3(-30, 0, 8)], [Objetos.MUNICION, Vector3(-4, 0, -14)], [Objetos.MUNICION, Vector3(34, 0, -4)], [Objetos.MUNICION, Vector3(18, 3, 28)], [Objetos.MUNICION, Vector3(45, 5.5, -18)], [Objetos.MUNICION, Vector3(-50, 4, -34)],
		[Objetos.BOTIQUIN, Vector3(-10, 0, 32)], [Objetos.BOTIQUIN, Vector3(54, 0, -24)], [Objetos.BOTIQUIN, Vector3(-45, 0, -28)], [Objetos.BOTIQUIN, Vector3(4, 0, -34)], [Objetos.BOTIQUIN, Vector3(56, 0, 3)]]
