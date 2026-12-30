class_name Disfraces
# Cuerpos de los enemigos y jefes de la campaña. Usan el mismo esqueleto que los demás personajes.
const TIPOS := ["MIMO", "FORZUDO", "MATARIFE", "PIRO", "MAGO", "CARNICERO", "FOSFORO", "FOSFORA", "FORAJIDO", "GUARDIA", "SOLDADO", "ROBOT", "GENERAL", "COLOSO"]
const PIEL := Color(0.87, 0.63, 0.47)
const NEGRO := Color(0.12, 0.11, 0.14)
const BLANCO := Color(0.95, 0.94, 0.92)

static func vestir(c: Cuerpo, e: String) -> void:
	match e:
		"MIMO": _mimo(c)
		"FORZUDO": _forzudo(c)
		"MATARIFE": _matarife(c)
		"PIRO": _piro(c)
		"MAGO": _mago(c)
		"CARNICERO": _carnicero(c)
		"FORAJIDO": _forajido(c)
		"GUARDIA": _soldado(c, true)
		"SOLDADO": _soldado(c, false)
		"ROBOT": _robot(c)
		"GENERAL": _general(c)
		"COLOSO": _coloso(c)
		"FOSFORO": _fosforo(c, true)
		"FOSFORA": _fosforo(c, false)

static func _rayas(c: Cuerpo, a: Color, b: Color) -> void:
	for l in ["i", "d"]:
		for k in 2:
			c._t("brazo_" + l, [[-0.2 + k * 0.13, 0.103, 0.103], [-0.14 + k * 0.13, 0.106, 0.106]], b)
			c._t("codo_" + l, [[-0.2 + k * 0.12, 0.103, 0.103], [-0.15 + k * 0.12, 0.103, 0.103]], b)
	for k in 4:
		var r: float = [0.187, 0.222, 0.292, 0.318][k]
		c._t("torso", [[0.05 + k * 0.12, r, r * 0.68 + 0.01], [0.1 + k * 0.12, r + 0.014, r * 0.68 + 0.02]], b if k % 2 == 0 else a.lerp(b, 0.85))

static func _mimo(c: Cuerpo) -> void:
	c._miembros(0.11, 0.09, 0.09, 0.09, NEGRO, NEGRO, BLANCO, BLANCO, BLANCO, 0.05, 0.08)
	c._t("cadera", [[-0.09, 0.17, 0.13], [0.08, 0.175, 0.135]], NEGRO)
	c._tronco(BLANCO)
	_rayas(c, BLANCO, NEGRO)
	for l in [-1.0, 1.0]: # tiradores rojos
		c._c("torso", Vector3(0.045, 0.5, 0.03), Vector3(0.11 * l, 0.28, -0.175), Color(0.85, 0.15, 0.15), Vector3(-5, 0, 0))
		c._c("cabeza", Vector3(0.018, 0.12, 0.012), Vector3(0.053 * l, 0.12, -0.142), NEGRO)
	c._cabeza_base(BLANCO, NEGRO, -10)
	c._boca(Color(0.8, 0.08, 0.1), 0.06)
	c._pelo_atras(NEGRO)
	c._t("cabeza", [[0.28, 0.17, 0.17], [0.32, 0.18, 0.18], [0.36, 0.1, 0.1]], NEGRO, 9, Vector3(0.03, 0, 0), Vector3(0, 0, -8)) # boina
	c._t("cabeza", [[0.36, 0.015, 0.015], [0.4, 0.015, 0.015]], NEGRO, 5, Vector3(0.03, 0, 0), Vector3(0, 0, -8))

static func _forzudo(c: Cuerpo) -> void:
	var malla := Color(0.82, 0.18, 0.16)
	c._miembros(0.16, 0.125, 0.15, 0.13, malla, NEGRO, PIEL, PIEL, PIEL, 0.12, 0.1)
	c._t("cadera", [[-0.1, 0.22, 0.18], [0.1, 0.24, 0.2]], malla)
	c._t("torso", [[0.0, 0.24, 0.2], [0.2, 0.29, 0.23], [0.4, 0.38, 0.23, -0.02], [0.53, 0.33, 0.18], [c.m.torso + 0.02, 0.14, 0.12]], PIEL)
	c._t("torso", [[0.0, 0.25, 0.21], [0.2, 0.3, 0.24], [0.33, 0.35, 0.24, -0.01]], malla)
	for l in [-1.0, 1.0]:
		c._c("torso", Vector3(0.07, 0.3, 0.05), Vector3(0.14 * l, 0.44, -0.2), malla, Vector3(-4, 0, 0))
		c._t("codo_" + ("i" if l < 0 else "d"), [[-0.26, 0.135, 0.135], [-0.16, 0.14, 0.14]], Color(0.36, 0.22, 0.14))
	c._t("cadera", [[0.02, 0.26, 0.22], [0.12, 0.265, 0.225]], Color(0.85, 0.65, 0.2))
	c._cabeza_base(PIEL, NEGRO, 20)
	c._t("cabeza", [[0.26, 0.12, 0.125], [0.31, 0.05, 0.06]], PIEL)
	for l in [-1.0, 1.0]: # bigotes de manubrio
		c._c("cabeza", Vector3(0.085, 0.03, 0.03), Vector3(0.045 * l, 0.085, -0.15), NEGRO, Vector3(0, 0, 12 * l))
		c._c("cabeza", Vector3(0.025, 0.05, 0.025), Vector3(0.092 * l, 0.11, -0.148), NEGRO)

static func _delantal(c: Cuerpo, tela: Color, ancho: float, z: float) -> void:
	c._c("torso", Vector3(ancho, 0.42, 0.03), Vector3(0, 0.24, -z), tela, Vector3(-4, 0, 0))
	c._c("cadera", Vector3(ancho * 1.15, 0.36, 0.03), Vector3(0, -0.12, -z + 0.02), tela, Vector3(5, 0, 0))
	for k in 7: # manchas
		c._c("torso" if k < 4 else "cadera", Vector3(0.04 + 0.025 * (k % 3), 0.05 + 0.03 * (k % 2), 0.01), Vector3(ancho * (0.36 - 0.12 * k) * 0.9, (0.12 + 0.09 * (k % 4)) if k < 4 else -0.05 - 0.07 * (k % 3), -z - 0.02 + (0.02 if k >= 4 else 0.0)), Color(0.55, 0.05, 0.06), Vector3(-4 if k < 4 else 5, 0, k * 30))

static func _matarife(c: Cuerpo) -> void:
	var ropa := Color(0.85, 0.86, 0.84)
	c._miembros(0.12, 0.1, 0.1, 0.1, Color(0.4, 0.45, 0.5), BLANCO, ropa, ropa, Color(0.85, 0.75, 0.3), 0.2, 0.085)
	c._t("cadera", [[-0.09, 0.18, 0.14], [0.08, 0.185, 0.145]], ropa)
	c._tronco(ropa)
	_delantal(c, Color(0.75, 0.72, 0.68), 0.32, 0.19)
	c._cabeza_base(PIEL.darkened(0.1), Color(0.3, 0.2, 0.15), 16)
	c._c("cabeza", Vector3(0.24, 0.11, 0.03), Vector3(0, 0.07, -0.145), Color(0.6, 0.8, 0.82)) # barbijo
	c._t("cabeza", [[0.2, 0.15, 0.155], [0.32, 0.14, 0.14], [0.36, 0.06, 0.06]], ropa)

static func _piro(c: Cuerpo) -> void:
	var traje := Color(0.88, 0.5, 0.12)
	var gris := Color(0.28, 0.28, 0.3)
	c._miembros(0.13, 0.11, 0.105, 0.105, traje, gris, traje, traje, gris, 0.16, 0.09)
	c._t("cadera", [[-0.1, 0.19, 0.15], [0.09, 0.19, 0.15]], traje)
	c._tronco(traje)
	c._cinto(gris, Color(0.8, 0.8, 0.8))
	for l in [-1.0, 1.0]:
		c._t("torso", [[0.05, 0.075, 0.075], [0.12, 0.085, 0.085], [0.42, 0.085, 0.085], [0.48, 0.04, 0.04]], Color(0.8, 0.16, 0.12), 8, Vector3(0.1 * l, 0, 0.23))
		c._c("torso", Vector3(0.05, 0.4, 0.03), Vector3(0.12 * l, 0.32, -0.175), gris, Vector3(-5, 0, 0))
	c._t("cabeza", [[-0.05, 0.1, 0.1], [0.05, 0.15, 0.15], [0.2, 0.165, 0.165], [0.32, 0.1, 0.11]], gris)
	for l in [-1.0, 1.0]:
		c._t("cabeza", [[0.0, 0.055, 0.055], [0.05, 0.048, 0.048]], Color(1.0, 0.75, 0.2), 7, Vector3(0.065 * l, 0.18, -0.14), Vector3(-90, 0, 0))
	c._t("cabeza", [[0.0, 0.06, 0.06], [0.08, 0.05, 0.05]], NEGRO, 7, Vector3(0, 0.06, -0.14), Vector3(-80, 0, 0))
	c.puntos.append([c._marca(0.15), 0.17])

static func _mago(c: Cuerpo) -> void:
	var rojo := Color(0.72, 0.1, 0.14)
	var oro := Color(0.95, 0.76, 0.25)
	c._miembros(0.12, 0.1, 0.1, 0.1, BLANCO, NEGRO, rojo, rojo, BLANCO, 0.24, 0.088)
	c._saco(rojo, BLANCO, 0.3, oro)
	for k in 4:
		c._c("torso", Vector3(0.2, 0.018, 0.02), Vector3(0, 0.16 + k * 0.09, -0.182), oro, Vector3(-6, 0, 0))
	for l in [-1.0, 1.0]:
		c._t("torso", [[0.5, 0.11, 0.1], [0.54, 0.12, 0.11]], oro, 8, Vector3(0.28 * l, 0, 0))
	c._cabeza_base(BLANCO, rojo, 22)
	for l in [-1.0, 1.0]:
		c._c("cabeza", Vector3(0.03, 0.1, 0.012), Vector3(0.053 * l, 0.12, -0.14), rojo)
		c._c("cabeza", Vector3(0.09, 0.02, 0.02), Vector3(0.05 * l, 0.075, -0.15), NEGRO, Vector3(0, 0, 25 * l))
	c._boca(rojo, 0.1)
	c._t("cabeza", [[0.27, 0.21, 0.21], [0.29, 0.21, 0.21]], NEGRO, 10)
	c._t("cabeza", [[0.28, 0.13, 0.13], [0.56, 0.15, 0.15]], NEGRO, 10)
	c._t("cabeza", [[0.3, 0.138, 0.138], [0.36, 0.14, 0.14]], rojo, 10)
	c._c("torso", Vector3(0.5, 0.8, 0.03), Vector3(0, 0.06, 0.2), rojo.darkened(0.3), Vector3(8, 0, 0)) # capa

static func _carnicero(c: Cuerpo) -> void:
	var camisa := Color(0.62, 0.6, 0.55)
	var piel := Color(0.82, 0.55, 0.45)
	c._miembros(0.17, 0.14, 0.16, 0.15, Color(0.25, 0.27, 0.33), NEGRO, camisa, piel, Color(0.45, 0.12, 0.1), 0.2, 0.12)
	c._t("cadera", [[-0.12, 0.27, 0.25], [0.12, 0.33, 0.31, -0.02]], camisa)
	c._t("torso", [[0.0, 0.33, 0.31, -0.03], [0.18, 0.37, 0.34, -0.04], [0.38, 0.37, 0.27, -0.01], [0.52, 0.32, 0.19], [c.m.torso + 0.02, 0.14, 0.13]], camisa)
	_delantal(c, Color(0.8, 0.77, 0.7), 0.42, 0.37)
	c._t("cabeza", [[-0.05, 0.12, 0.12], [0.02, 0.17, 0.17, -0.02], [0.16, 0.17, 0.17], [0.29, 0.11, 0.12]], piel)
	# Máscara de chancho, cosida
	var rosa := Color(0.93, 0.62, 0.6)
	c._c("cabeza", Vector3(0.3, 0.27, 0.06), Vector3(0, 0.13, -0.16), rosa)
	c._t("cabeza", [[0.0, 0.075, 0.06], [0.09, 0.07, 0.055]], rosa.darkened(0.12), 8, Vector3(0, 0.1, -0.18), Vector3(-90, 0, 0))
	for l in [-1.0, 1.0]:
		c._c("cabeza", Vector3(0.022, 0.034, 0.02), Vector3(0.025 * l, 0.1, -0.272), NEGRO)
		c._c("cabeza", Vector3(0.05, 0.045, 0.02), Vector3(0.08 * l, 0.19, -0.19), NEGRO)
		c._c("cabeza", Vector3(0.02, 0.02, 0.02), Vector3(0.08 * l, 0.19, -0.2), Color(1, 0.2, 0.1))
		c._c("cabeza", Vector3(0.1, 0.12, 0.03), Vector3(0.13 * l, 0.3, -0.12), rosa, Vector3(20, 0, -35 * l))
	for k in 5:
		c._c("cabeza", Vector3(0.012, 0.04, 0.01), Vector3(-0.1 + 0.05 * k, 0.255, -0.193), NEGRO, Vector3(0, 0, 20))
	c.puntos.append([c._marca(0.15), 0.2])

static func _fosforo(c: Cuerpo, el: bool) -> void:
	var cuero := Color(0.16, 0.13, 0.15)
	var fuego := Color(1.0, 0.45, 0.08) if el else Color(1.0, 0.75, 0.12)
	c._miembros(0.13 if el else 0.115, 0.1, 0.11 if el else 0.09, 0.1, cuero, cuero.lightened(0.08), cuero if el else PIEL, PIEL if el else cuero, cuero, 0.2, 0.09)
	c._saco(cuero, fuego, 0.14, cuero.lightened(0.15))
	c._cinto(fuego, Color(0.9, 0.9, 0.9))
	c._cabeza_base(PIEL, fuego, 24)
	c._boca(Color(0.3, 0.1, 0.08), 0.09)
	for k in 7: # pelo como llamas
		var g := TAU * k / 7.0
		c._t("cabeza", [[0.0, 0.055, 0.055], [0.12, 0.05, 0.05, 0.02], [0.3 if el else 0.42, 0.008, 0.008, 0.06]], fuego if k % 2 else Color(0.95, 0.22, 0.08), 5, Vector3(cos(g) * 0.075, 0.24, sin(g) * 0.075 + 0.01), Vector3(sin(g) * 22.0, 0, -cos(g) * 22.0))
	for l in [-1.0, 1.0]:
		c._t("torso", [[0.05, 0.07, 0.07], [0.42, 0.075, 0.075], [0.47, 0.03, 0.03]], Color(0.75, 0.75, 0.78), 8, Vector3(0.1 * l, 0, 0.24))
		for k in 3:
			c._t("torso", [[0.0, 0.02, 0.02], [0.08, 0.003, 0.003]], Color(0.8, 0.8, 0.82), 5, Vector3((0.2 + 0.05 * k) * l, 0.52 - 0.03 * k, 0))
	if el:
		c._t("cabeza", [[-0.08, 0.06, 0.05, -0.1], [0.05, 0.1, 0.06, -0.09]], fuego.darkened(0.2))
	else:
		c._lentes(NEGRO, Color(0.9, 0.3, 0.1))

static func _forajido(c: Cuerpo) -> void:
	var cuero := Color(0.27, 0.17, 0.13)
	var trapo := Color(0.78, 0.68, 0.5)
	c._miembros(0.12, 0.105, 0.105, 0.1, Color(0.35, 0.33, 0.36), cuero, cuero, PIEL.darkened(0.15), NEGRO, 0.24, 0.088)
	c._t("cadera", [[-0.12, 0.2, 0.16], [0.08, 0.185, 0.145]], cuero)
	c._tronco(cuero)
	c._cinto(trapo, Color(0.8, 0.8, 0.82))
	c._t("torso", [[0.44, 0.2, 0.18], [0.55, 0.15, 0.15]], trapo)
	c._cabeza_base(PIEL.darkened(0.15), NEGRO, 20)
	c._t("cabeza", [[-0.03, 0.12, 0.13, -0.02], [0.1, 0.145, 0.155, -0.012]], trapo) # pañuelo
	c._lentes(NEGRO, Color(0.95, 0.55, 0.15))
	for k in 6: # cresta
		c._c("cabeza", Vector3(0.035, 0.17, 0.06), Vector3(0, 0.33 - absf(k - 2) * 0.012, -0.12 + k * 0.05), Color(0.85, 0.16, 0.12), Vector3(-14 + k * 9, 0, 0))
	for l in [-1.0, 1.0]:
		c._t("torso", [[0.5, 0.12, 0.12], [0.56, 0.1, 0.1]], Color(0.45, 0.46, 0.5), 7, Vector3(0.29 * l, 0, 0))
		for k in 3:
			c._t("torso", [[0.0, 0.03, 0.03], [0.12, 0.003, 0.003]], Color(0.75, 0.76, 0.8), 5, Vector3((0.23 + 0.06 * k) * l, 0.55 - 0.01 * k, 0))

static func _soldado(c: Cuerpo, guardia: bool) -> void:
	var tela := Color(0.24, 0.27, 0.36) if guardia else Color(0.34, 0.37, 0.24)
	var chapa := tela.darkened(0.35)
	c._miembros(0.125, 0.105, 0.105, 0.1, tela, NEGRO, tela, tela, NEGRO, 0.22, 0.086)
	c._t("cadera", [[-0.09, 0.185, 0.145], [0.08, 0.185, 0.145]], tela)
	c._tronco(tela)
	c._t("torso", [[0.1, 0.225, 0.185], [0.34, 0.31, 0.215, -0.01], [0.46, 0.28, 0.19]], chapa) # chaleco
	c._c("torso", Vector3(0.1, 0.1, 0.02), Vector3(-0.1, 0.38, -0.205), Color(0.85, 0.15, 0.12)) # insignia del régimen
	c._cinto(NEGRO, Color(0.75, 0.65, 0.3))
	for l in [-1.0, 1.0]:
		c._c("cadera", Vector3(0.08, 0.1, 0.07), Vector3(0.14 * l, 0.03, -0.12), chapa)
	c._cabeza_base(PIEL, NEGRO, 14)
	if guardia:
		c._t("cabeza", [[0.22, 0.165, 0.17], [0.3, 0.17, 0.17], [0.34, 0.13, 0.13]], tela.darkened(0.2))
		c._c("cabeza", Vector3(0.24, 0.02, 0.12), Vector3(0, 0.225, -0.18), NEGRO, Vector3(-8, 0, 0))
		c._c("cabeza", Vector3(0.05, 0.05, 0.02), Vector3(0, 0.28, -0.17), Color(0.95, 0.76, 0.25))
	else:
		c._t("cabeza", [[0.13, 0.17, 0.18, 0.01], [0.24, 0.175, 0.185, 0.01], [0.33, 0.1, 0.11]], chapa)
		c._c("cabeza", Vector3(0.24, 0.07, 0.03), Vector3(0, 0.165, -0.15), Color(0.95, 0.2, 0.12))

static func _robot(c: Cuerpo) -> void:
	var chapa := Color(0.68, 0.71, 0.76)
	var oscuro := Color(0.2, 0.22, 0.26)
	var ojo := Color(1.0, 0.25, 0.12)
	for l in ["i", "d"]:
		c._t("pierna_" + l, [[-c.m.muslo, 0.05, 0.05], [0.04, 0.06, 0.06]], oscuro, 6)
		c._c("pierna_" + l, Vector3(0.15, 0.24, 0.17), Vector3(0, -0.16, 0), chapa)
		c._t("rodilla_" + l, [[-c.m.canilla, 0.05, 0.05], [0.06, 0.075, 0.075]], oscuro, 6)
		c._c("rodilla_" + l, Vector3(0.14, 0.26, 0.17), Vector3(0, -0.22, 0), chapa)
		c._c("pie_" + l, Vector3(0.17, 0.09, 0.32), Vector3(0, -0.01, -0.05), oscuro)
		c._t("brazo_" + l, [[-c.m.brazo, 0.045, 0.045], [0.05, 0.05, 0.05]], oscuro, 6)
		c._c("brazo_" + l, Vector3(0.17, 0.17, 0.19), Vector3(0, -0.02, 0), chapa)
		c._c("codo_" + l, Vector3(0.13, 0.22, 0.14), Vector3(0, -0.14, 0), chapa)
		c._c("mano_" + l, Vector3(0.11, 0.12, 0.11), Vector3(0, -0.04, 0), oscuro)
	c._c("cadera", Vector3(0.28, 0.16, 0.2), Vector3.ZERO, oscuro)
	c._c("torso", Vector3(0.52, 0.34, 0.32), Vector3(0, 0.36, 0), chapa)
	c._t("torso", [[-0.02, 0.09, 0.09], [0.22, 0.09, 0.09]], oscuro, 8)
	c._c("torso", Vector3(0.24, 0.12, 0.03), Vector3(0, 0.38, -0.165), ojo)
	c._c("torso", Vector3(0.34, 0.26, 0.12), Vector3(0, 0.36, 0.2), oscuro)
	c._c("cabeza", Vector3(0.24, 0.2, 0.24), Vector3(0, 0.13, 0), chapa)
	c._c("cabeza", Vector3(0.2, 0.05, 0.03), Vector3(0, 0.15, -0.125), ojo)
	c._t("cabeza", [[0.22, 0.012, 0.012], [0.42, 0.012, 0.012]], oscuro, 4, Vector3(0.08, 0, 0.05))

static func _general(c: Cuerpo) -> void:
	var tela := Color(0.2, 0.24, 0.18)
	var oro := Color(0.92, 0.74, 0.25)
	c._miembros(0.13, 0.11, 0.11, 0.105, Color(0.8, 0.76, 0.62), NEGRO, tela, tela, NEGRO, 0.3, 0.09)
	c._saco(tela, tela.lightened(0.1), 0.26, oro)
	c._cinto(NEGRO, oro)
	for l in [-1.0, 1.0]:
		c._t("torso", [[0.5, 0.13, 0.12], [0.55, 0.13, 0.12]], oro, 8, Vector3(0.28 * l, 0, 0))
	for k in 6: # medallas
		c._c("torso", Vector3(0.045, 0.035, 0.02), Vector3(-0.17 + 0.05 * (k % 3), 0.4 - 0.045 * (k / 3), -0.175), [Color(0.85, 0.2, 0.15), oro, Color(0.2, 0.4, 0.8)][k % 3])
	c._cabeza_base(PIEL.lightened(0.05), Color(0.8, 0.8, 0.8), 24)
	c._c("cabeza", Vector3(0.11, 0.035, 0.03), Vector3(0, 0.085, -0.145), Color(0.82, 0.82, 0.82))
	c._c("cabeza", Vector3(0.06, 0.06, 0.02), Vector3(0.053, 0.165, -0.15), NEGRO) # parche
	c._t("cabeza", [[0.22, 0.16, 0.165], [0.3, 0.2, 0.2], [0.35, 0.17, 0.17]], tela)
	c._t("cabeza", [[0.22, 0.165, 0.17], [0.25, 0.168, 0.172]], oro)
	c._c("cabeza", Vector3(0.22, 0.02, 0.1), Vector3(0, 0.225, -0.18), NEGRO, Vector3(-10, 0, 0))

static func _coloso(c: Cuerpo) -> void:
	var chapa := Color(0.36, 0.4, 0.46)
	var oscuro := Color(0.16, 0.17, 0.2)
	var aviso := Color(0.95, 0.7, 0.12)
	var fuego := Color(1.0, 0.35, 0.1)
	for l in ["i", "d"]:
		var s := -1.0 if l == "i" else 1.0
		c._t("pierna_" + l, [[-c.m.muslo, 0.09, 0.09], [0.05, 0.1, 0.1]], oscuro, 7)
		c._c("pierna_" + l, Vector3(0.24, 0.26, 0.28), Vector3(0, -0.15, 0), chapa)
		c._c("rodilla_" + l, Vector3(0.28, 0.34, 0.32), Vector3(0, -0.2, 0.01), chapa)
		c._c("rodilla_" + l, Vector3(0.2, 0.1, 0.05), Vector3(0, -0.02, -0.16), aviso)
		c._c("pie_" + l, Vector3(0.32, 0.12, 0.46), Vector3(0, 0.0, -0.04), oscuro)
		c._t("brazo_" + l, [[-c.m.brazo, 0.08, 0.08], [0.05, 0.09, 0.09]], oscuro, 7)
		c._c("brazo_" + l, Vector3(0.34, 0.28, 0.34), Vector3(0.05 * s, 0.03, 0), chapa)
		c._c("brazo_" + l, Vector3(0.36, 0.06, 0.36), Vector3(0.05 * s, 0.12, 0), aviso)
		c._c("codo_" + l, Vector3(0.26, 0.34, 0.28), Vector3(0, -0.16, 0), chapa)
		c._c("mano_" + l, Vector3(0.24, 0.2, 0.22), Vector3(0, -0.06, 0), oscuro)
	c._c("cadera", Vector3(0.42, 0.2, 0.3), Vector3.ZERO, oscuro)
	c._c("torso", Vector3(0.86, 0.5, 0.5), Vector3(0, 0.38, 0), chapa)
	c._c("torso", Vector3(0.6, 0.2, 0.4), Vector3(0, 0.08, 0), oscuro)
	c._t("torso", [[0.0, 0.17, 0.17], [0.05, 0.13, 0.13]], fuego, 10, Vector3(0, 0.38, -0.25), Vector3(-90, 0, 0)) # núcleo
	c._t("torso", [[0.0, 0.2, 0.2], [0.03, 0.2, 0.2]], oscuro, 10, Vector3(0, 0.38, -0.25), Vector3(-90, 0, 0))
	c._c("torso", Vector3(0.5, 0.42, 0.16), Vector3(0, 0.38, 0.3), fuego) # radiador: el punto débil
	for k in 4:
		c._c("torso", Vector3(0.54, 0.05, 0.18), Vector3(0, 0.24 + k * 0.1, 0.31), oscuro)
	for s in [-1.0, 1.0]:
		c._t("torso", [[0.55, 0.07, 0.07], [0.9, 0.08, 0.08]], oscuro, 7, Vector3(0.26 * s, 0, 0.2))
	c._c("cabeza", Vector3(0.34, 0.24, 0.32), Vector3(0, 0.08, -0.04), chapa)
	c._c("cabeza", Vector3(0.28, 0.06, 0.03), Vector3(0, 0.1, -0.205), fuego)
	c._c("cabeza", Vector3(0.36, 0.05, 0.1), Vector3(0, 0.19, -0.14), aviso)
