class_name Disfraces
# Cuerpos de los enemigos y jefes de la campaña. Usan el mismo esqueleto que los demás personajes.
const TIPOS := ["MIMO", "FORZUDO", "MATARIFE", "PIRO", "MAGO", "CARNICERO", "FOSFORO", "FOSFORA"]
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
