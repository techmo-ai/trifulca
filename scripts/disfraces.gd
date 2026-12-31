class_name Disfraces
# Cuerpos de los enemigos y jefes de la campaña. Usan el mismo esqueleto que los demás personajes.
const TIPOS := ["BOLEADOR", "COLIBRI", "MAMUT", "MIMO", "FORZUDO", "MATARIFE", "PIRO", "MAGO", "CARNICERO", "FOSFORO", "FOSFORA", "FORAJIDO", "GUARDIA", "SOLDADO", "ROBOT", "GENERAL", "COLOSO", "ENFERMO", "CORREDOR", "INFLADO", "PACIENTE", "DOCTORA", "MARINERO", "ALMIRANTE", "RAPTOR", "REX", "CARCAJADA", "COPIA", "VISITANTE", "ZIRA", "SALTON", "CUSTODIO", "TITAN", "RISOTADA"]
const PIEL := Color(0.87, 0.63, 0.47)
const NEGRO := Color(0.12, 0.11, 0.14)
const BLANCO := Color(0.95, 0.94, 0.92)

static func vestir(c: Cuerpo, e: String) -> void:
	match e:
		"BOLEADOR": _boleador(c)
		"COLIBRI": _colibri(c)
		"MAMUT": _mamut(c)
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
		"ENFERMO": _enfermo(c, Color(0.45, 0.42, 0.55), Color(0.3, 0.28, 0.26))
		"CORREDOR": _enfermo(c, Color(0.75, 0.32, 0.2), Color(0.25, 0.32, 0.45))
		"INFLADO": _inflado(c)
		"PACIENTE": _paciente(c)
		"DOCTORA": _doctora(c)
		"MARINERO": _marinero(c)
		"ALMIRANTE": _almirante(c)
		"RAPTOR": _dino(c, false)
		"CARCAJADA", "COPIA": c._vestir_p8()
		"RISOTADA": _risotada(c)
		"VISITANTE": _visitante(c, false)
		"ZIRA": _visitante(c, true)
		"SALTON": _salton(c)
		"CUSTODIO": _custodio(c)
		"TITAN": _titan(c)
		"REX": _dino(c, true)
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

# --- Los de los poderes de la Ciudad ---

# Gaucho acróbata: poncho rayado, sombrero ancho, y sogas y boleadoras en la cintura.
static func _boleador(c: Cuerpo) -> void:
	var tela := Color(0.93, 0.88, 0.76)
	var poncho := Color(0.16, 0.3, 0.5)
	var raya := Color(0.93, 0.55, 0.16)
	var soga := Color(0.85, 0.7, 0.42)
	var cuero := Color(0.32, 0.18, 0.11)
	c._miembros(0.15, 0.1, 0.1, 0.09, tela, cuero, tela, tela, PIEL.darkened(0.1), 0.26, 0.09)
	for l in ["i", "d"]: # bombachas
		c._t("rodilla_" + l, [[-0.16, 0.09, 0.09], [-0.08, 0.16, 0.16], [0.05, 0.15, 0.15]], tela)
	c._t("cadera", [[-0.1, 0.2, 0.16], [0.08, 0.19, 0.15]], tela)
	c._tronco(tela)
	c._t("torso", [[0.02, 0.36, 0.25], [0.12, 0.35, 0.24], [0.5, 0.31, 0.19], [0.58, 0.12, 0.12]], poncho, 8)
	for k in 3:
		c._t("torso", [[0.05 + 0.14 * k, 0.362 - 0.012 * k, 0.252 - 0.015 * k], [0.1 + 0.14 * k, 0.36 - 0.012 * k, 0.25 - 0.015 * k]], raya if k != 1 else tela, 8)
	for k in 3: # el lazo enrollado
		c._t("cadera", [[0.0 + 0.045 * k, 0.235, 0.2], [0.035 + 0.045 * k, 0.235, 0.2]], soga.darkened(0.12 * (k % 2)), 9)
	for l in [-1.0, 1.0]: # boleadoras
		c._c("cadera", Vector3(0.025, 0.22, 0.025), Vector3(0.24 * l, -0.1, 0.02), soga)
		c._t("cadera", [[-0.06, 0.03, 0.03], [0.0, 0.065, 0.065], [0.06, 0.03, 0.03]], cuero, 7, Vector3(0.24 * l, -0.24, 0.02))
	c._cabeza_base(PIEL.darkened(0.1), NEGRO, 12)
	c._pelo_atras(NEGRO)
	c._c("cabeza", Vector3(0.13, 0.035, 0.03), Vector3(0, 0.075, -0.148), NEGRO)
	c._t("cabeza", [[-0.05, 0.13, 0.13], [0.0, 0.11, 0.12]], raya) # pañuelo
	c._t("cabeza", [[0.235, 0.3, 0.3], [0.26, 0.3, 0.3]], cuero, 10)
	c._t("cabeza", [[0.25, 0.17, 0.17], [0.37, 0.14, 0.14], [0.38, 0.05, 0.05]], cuero, 10)
	c._t("cabeza", [[0.26, 0.174, 0.174], [0.29, 0.17, 0.17]], raya, 10)

# Traje de vuelo de pájaro: casco con pico largo, alas de plumas de chapa y dos turbinas chicas.
static func _colibri(c: Cuerpo) -> void:
	var verde := Color(0.08, 0.55, 0.42)
	var claro := Color(0.3, 0.85, 0.62)
	var violeta := Color(0.72, 0.16, 0.6)
	var hueso := Color(0.93, 0.92, 0.85)
	var luz := Color(0.6, 1.0, 0.8)
	c._miembros(0.105, 0.09, 0.09, 0.088, verde, violeta, verde, hueso, violeta, 0.2, 0.085)
	c._t("cadera", [[-0.09, 0.17, 0.13], [0.08, 0.175, 0.135]], hueso)
	c._tronco(verde)
	for k in 5: # pechera de plumas
		for n in 3:
			c._c("torso", Vector3(0.1, 0.08, 0.03), Vector3((n - 1) * 0.1 + 0.04 * (k % 2), 0.12 + k * 0.085, -0.17 - 0.004 * k), violeta.lerp(claro, k / 5.0), Vector3(-14, 0, 0))
	for l in ["i", "d"]:
		var s := -1.0 if l == "i" else 1.0
		c._c("mano_" + l, Vector3(0.06, 0.03, 0.06), Vector3(0, -0.1, 0), luz)
		for k in 5: # alas
			c._c("torso", Vector3(0.09, 0.62 - 0.07 * k, 0.02), Vector3((0.16 + 0.085 * k) * s, 0.2 + 0.05 * k, 0.24 + 0.012 * k), claro if k % 2 else verde.lightened(0.12), Vector3(-6, 0, (16.0 + 9.0 * k) * s))
		c._t("torso", [[0.1, 0.045, 0.045], [0.16, 0.065, 0.065], [0.4, 0.06, 0.06], [0.45, 0.03, 0.03]], hueso, 7, Vector3(0.12 * s, 0, 0.2))
	c._t("cabeza", [[-0.05, 0.1, 0.1], [0.05, 0.145, 0.15], [0.18, 0.16, 0.17], [0.3, 0.1, 0.12]], verde)
	c._t("cabeza", [[0.0, 0.05, 0.04], [0.12, 0.026, 0.022], [0.36, 0.006, 0.006]], hueso, 6, Vector3(0, 0.1, -0.13), Vector3(-84, 0, 0)) # pico
	for l in [-1.0, 1.0]:
		c._t("cabeza", [[0.0, 0.05, 0.05], [0.04, 0.035, 0.035]], NEGRO, 8, Vector3(0.085 * l, 0.16, -0.125), Vector3(-90, -28 * l, 0))
		c._c("cabeza", Vector3(0.03, 0.03, 0.02), Vector3(0.1 * l, 0.17, -0.165), luz)
	for k in 3: # copete
		c._c("cabeza", Vector3(0.03, 0.2 - 0.03 * k, 0.05), Vector3(0, 0.33 - 0.02 * k, 0.02 + 0.07 * k), violeta, Vector3(35 + 14 * k, 0, 0))

# Bestia lanuda de la edad de hielo: colmillos, trompa, orejas y mechones por todos lados.
static func _mamut(c: Cuerpo) -> void:
	var lana := Color(0.55, 0.3, 0.17)
	var oscura := Color(0.38, 0.2, 0.12)
	var cuero := Color(0.62, 0.5, 0.45)
	var marfil := Color(0.97, 0.93, 0.8)
	c._miembros(0.2, 0.19, 0.19, 0.18, lana, oscura, lana, oscura, cuero, 0.1, 0.16)
	c._t("cadera", [[-0.14, 0.32, 0.28], [0.12, 0.36, 0.32]], oscura)
	c._t("torso", [[0.0, 0.36, 0.32, -0.03], [0.22, 0.43, 0.37, -0.03], [0.46, 0.5, 0.36, 0.02], [0.62, 0.36, 0.28, 0.05], [c.m.torso + 0.04, 0.2, 0.18]], lana)
	c._t("torso", [[0.02, 0.25, 0.08], [0.4, 0.27, 0.08]], cuero, 8, Vector3(0, 0, -0.32))
	for k in 12: # mechones
		var g := TAU * k / 12.0
		c._t("torso", [[-0.16, 0.012, 0.012], [0.06, 0.1, 0.08]], oscura if k % 2 else lana.lightened(0.08), 5, Vector3(cos(g) * 0.42, 0.42 + 0.07 * (k % 3), sin(g) * 0.32), Vector3(0, 0, 0))
		c._t("cadera", [[-0.26, 0.01, 0.01], [0.0, 0.1, 0.08]], lana if k % 2 else oscura, 5, Vector3(cos(g) * 0.29, 0.0, sin(g) * 0.25))
	for l in ["i", "d"]:
		for k in 5:
			var g := TAU * k / 5.0
			c._t("codo_" + l, [[-0.2, 0.01, 0.01], [0.02, 0.09, 0.07]], lana if k % 2 else oscura, 5, Vector3(cos(g) * 0.14, -0.06, sin(g) * 0.14))
			c._t("rodilla_" + l, [[-0.24, 0.01, 0.01], [0.02, 0.1, 0.08]], lana, 5, Vector3(cos(g) * 0.14, 0.0, sin(g) * 0.14))
	c._t("cabeza", [[-0.08, 0.17, 0.16], [0.06, 0.22, 0.2, -0.02], [0.22, 0.2, 0.19], [0.36, 0.12, 0.13]], lana)
	for k in 5: # trompa enrollada hacia arriba
		c._t("cabeza", [[0.0, 0.085 - 0.012 * k, 0.085 - 0.012 * k], [0.11, 0.075 - 0.012 * k, 0.075 - 0.012 * k]], cuero.darkened(0.05 * (k % 2)), 7, Vector3(0, 0.08 - 0.085 * minf(k, 3) + 0.03 * maxf(0, k - 3), -0.2 - 0.045 * k), Vector3(200 - 22 * k, 0, 0))
	for l in [-1.0, 1.0]:
		for k in 4: # colmillos curvos
			c._t("cabeza", [[0.0, 0.045 - 0.009 * k, 0.045 - 0.009 * k], [0.13, 0.036 - 0.009 * k, 0.036 - 0.009 * k]], marfil, 6, Vector3((0.13 + 0.035 * k) * l, 0.0 + 0.018 * k * k - 0.05 * k, -0.18 - 0.1 * k), Vector3(-115 + 24 * k, 0, 0))
		c._c("cabeza", Vector3(0.05, 0.26, 0.17), Vector3(0.25 * l, 0.1, 0.04), cuero.darkened(0.12), Vector3(0, 20 * l, 14 * l))
		c._c("cabeza", Vector3(0.045, 0.035, 0.02), Vector3(0.085 * l, 0.17, -0.205), Color(1.0, 0.85, 0.35))
		c._c("cabeza", Vector3(0.1, 0.03, 0.04), Vector3(0.085 * l, 0.205, -0.2), oscura, Vector3(0, 0, 16 * l))
	for k in 5: # jopo
		c._t("cabeza", [[0.0, 0.07, 0.07], [0.2, 0.008, 0.008, -0.05]], oscura, 5, Vector3(-0.08 + 0.04 * k, 0.3, -0.02 + 0.03 * (k % 2)), Vector3(10 * (k % 3), 0, 20 - 10 * k))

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

const VERDE := Color(0.56, 0.72, 0.46)

# Vecino intoxicado: verde, ojeroso y con la ropa rota.
static func _enfermo(c: Cuerpo, ropa: Color, pantalon: Color) -> void:
	c._miembros(0.11, 0.092, 0.095, 0.088, pantalon, NEGRO, ropa, VERDE, VERDE, 0.06, 0.086)
	c._t("cadera", [[-0.09, 0.17, 0.13], [0.08, 0.175, 0.135]], pantalon)
	c._tronco(ropa)
	for k in 5: # agujeros
		c._c("torso", Vector3(0.05 + 0.03 * (k % 2), 0.06, 0.012), Vector3(-0.14 + 0.07 * k, 0.12 + 0.09 * (k % 4), -0.165 - 0.012 * (k % 3)), VERDE.darkened(0.15), Vector3(-5, 0, 25 * k))
	c._cabeza_base(VERDE, Color(0.25, 0.3, 0.2), -16)
	for l in [-1.0, 1.0]:
		c._c("cabeza", Vector3(0.06, 0.03, 0.012), Vector3(0.053 * l, 0.115, -0.138), Color(0.3, 0.22, 0.35))
	c._boca(Color(0.2, 0.32, 0.12), 0.09)
	for k in 5: # pelos parados
		c._t("cabeza", [[0.0, 0.04, 0.04], [0.11, 0.004, 0.004]], Color(0.26, 0.22, 0.2), 5, Vector3(-0.09 + 0.045 * k, 0.27, 0.02 * (k % 2)), Vector3(8 * (k % 3), 0, 18 - 9 * k))
	c._t("cabeza", [[0.12, 0.146, 0.13, 0.025], [0.3, 0.11, 0.11, 0.02]], Color(0.26, 0.22, 0.2))

static func _inflado(c: Cuerpo) -> void:
	var gas := Color(0.62, 0.85, 0.3)
	var tela := Color(0.6, 0.55, 0.45)
	c._miembros(0.15, 0.12, 0.13, 0.12, tela, NEGRO, gas, VERDE, VERDE, 0.06, 0.1)
	c._t("cadera", [[-0.12, 0.27, 0.25], [0.12, 0.38, 0.36, -0.03]], tela)
	c._t("torso", [[0.0, 0.38, 0.36, -0.03], [0.22, 0.46, 0.44, -0.05], [0.44, 0.4, 0.34, -0.02], [0.58, 0.24, 0.2], [c.m.torso + 0.02, 0.12, 0.12]], gas)
	for k in 9: # ampollas
		var g := TAU * k / 9.0
		c._t("torso", [[-0.05, 0.02, 0.02], [0.0, 0.07, 0.07], [0.05, 0.02, 0.02]], Color(0.9, 1.0, 0.45), 6, Vector3(cos(g) * 0.4, 0.14 + 0.1 * (k % 4), sin(g) * 0.38 - 0.03))
	c._cabeza_base(VERDE, NEGRO, -20)
	c._boca(Color(0.2, 0.3, 0.1), 0.1)

static func _paciente(c: Cuerpo) -> void:
	var carne := Color(0.5, 0.68, 0.42)
	var bata := Color(0.72, 0.85, 0.86)
	c._miembros(0.15, 0.12, 0.17, 0.17, carne, carne.darkened(0.2), carne, carne.darkened(0.08), carne.darkened(0.25), 0.05, 0.14)
	c._t("cadera", [[-0.22, 0.27, 0.23], [0.12, 0.24, 0.2]], bata)
	c._t("torso", [[0.0, 0.26, 0.21], [0.25, 0.35, 0.27, -0.02], [0.46, 0.47, 0.29, 0.02], [0.6, 0.36, 0.24, 0.04], [c.m.torso + 0.04, 0.15, 0.15]], carne)
	c._t("torso", [[0.0, 0.27, 0.22], [0.2, 0.34, 0.265, -0.02], [0.32, 0.38, 0.28, -0.01]], bata)
	for l in [-1.0, 1.0]: # tanques de veneno en la espalda, con mangueras
		c._t("torso", [[0.1, 0.09, 0.09], [0.55, 0.09, 0.09], [0.6, 0.04, 0.04]], Color(0.55, 1.0, 0.3), 8, Vector3(0.14 * l, 0, 0.32))
		c._t("torso", [[0.3, 0.095, 0.095], [0.36, 0.095, 0.095]], NEGRO, 8, Vector3(0.14 * l, 0, 0.32))
		c._c("torso", Vector3(0.045, 0.045, 0.42), Vector3(0.27 * l, 0.6, 0.12), Color(0.4, 0.75, 0.25), Vector3(20, 30 * l, 0))
		for k in 3: # huesos
			c._t("torso", [[0.0, 0.04, 0.04], [0.2, 0.004, 0.004]], Color(0.9, 0.88, 0.75), 5, Vector3((0.24 + 0.09 * k) * l, 0.52 - 0.02 * k, 0.05), Vector3(0, 0, -20 * l))
	c._cabeza_base(carne, NEGRO, 26)
	c._c("cabeza", Vector3(0.3, 0.05, 0.3), Vector3(0, 0.22, 0.0), Color(0.92, 0.9, 0.82), Vector3(0, 0, 8)) # venda
	c._c("cabeza", Vector3(0.15, 0.07, 0.03), Vector3(0, 0.05, -0.14), Color(0.18, 0.05, 0.06))
	for k in 4:
		c._c("cabeza", Vector3(0.02, 0.035, 0.02), Vector3(-0.05 + 0.034 * k, 0.065, -0.156), Color(0.95, 0.93, 0.8))
	c.puntos.append([c._marca(0.15), 0.2])

static func _doctora(c: Cuerpo) -> void:
	var guardapolvo := Color(0.95, 0.97, 0.98)
	var pelo := Color(0.42, 0.2, 0.12)
	c._miembros(0.105, 0.088, 0.088, 0.09, Color(0.25, 0.3, 0.42), NEGRO, guardapolvo, guardapolvo, PIEL, 0.06, 0.078)
	c._saco(guardapolvo, Color(0.35, 0.7, 0.72), 0.34, guardapolvo.darkened(0.1))
	c._c("torso", Vector3(0.07, 0.09, 0.012), Vector3(0.13, 0.36, -0.185), Color(0.3, 0.6, 0.9))
	c._cabeza_base(PIEL, pelo, 4)
	c._lentes(NEGRO, Color(0.75, 0.9, 0.95))
	c._boca(Color(0.7, 0.25, 0.25), 0.05)
	c._t("cabeza", [[0.02, 0.13, 0.1, 0.06], [0.2, 0.158, 0.155, 0.022], [0.3, 0.14, 0.14, 0.01], [0.35, 0.05, 0.05, 0.01]], pelo)
	c._t("cabeza", [[-0.07, 0.07, 0.07], [0.0, 0.09, 0.09], [0.07, 0.05, 0.05]], pelo, 8, Vector3(0, 0.3, 0.12)) # rodete

static func _marinero(c: Cuerpo) -> void:
	var azul := Color(0.13, 0.22, 0.45)
	c._miembros(0.12, 0.1, 0.105, 0.1, azul, NEGRO, BLANCO, PIEL, PIEL, 0.1, 0.09)
	c._t("cadera", [[-0.09, 0.18, 0.14], [0.08, 0.185, 0.145]], azul)
	c._tronco(BLANCO)
	_rayas(c, BLANCO, azul)
	c._c("torso", Vector3(0.34, 0.2, 0.03), Vector3(0, 0.44, 0.17), azul)
	c._c("torso", Vector3(0.1, 0.12, 0.04), Vector3(0, 0.38, -0.2), Color(0.85, 0.18, 0.15), Vector3(0, 0, 45))
	c._cabeza_base(PIEL, NEGRO, 16)
	c._t("cabeza", [[-0.02, 0.11, 0.12, -0.012], [0.09, 0.142, 0.15, -0.008]], Color(0.3, 0.2, 0.14)) # barba
	c._t("cabeza", [[0.24, 0.155, 0.155], [0.29, 0.175, 0.175], [0.33, 0.17, 0.17], [0.35, 0.1, 0.1]], BLANCO, 10)
	c._t("cabeza", [[0.235, 0.16, 0.16], [0.265, 0.162, 0.162]], azul, 10)

static func _almirante(c: Cuerpo) -> void:
	var tela := Color(0.1, 0.13, 0.28)
	var oro := Color(0.95, 0.76, 0.25)
	var pelo := Color(0.85, 0.85, 0.9)
	c._miembros(0.115, 0.1, 0.1, 0.1, BLANCO, NEGRO, tela, tela, BLANCO, 0.3, 0.085)
	c._saco(tela, BLANCO, 0.42, oro)
	c._cinto(oro, BLANCO)
	for l in [-1.0, 1.0]:
		c._t("torso", [[0.5, 0.13, 0.12], [0.56, 0.12, 0.11]], oro, 8, Vector3(0.28 * l, 0, 0))
		for k in 4: # flecos
			c._c("torso", Vector3(0.02, 0.07, 0.02), Vector3((0.3 + 0.03 * k) * l, 0.47, -0.08 + 0.05 * k), oro)
		for k in 3:
			c._c("torso", Vector3(0.035, 0.035, 0.02), Vector3(0.09 * l, 0.14 + 0.11 * k, -0.19), oro)
		c._t("codo_" + ("i" if l < 0 else "d"), [[-0.24, 0.115, 0.115], [-0.18, 0.12, 0.12]], oro)
	c._cabeza_base(PIEL.darkened(0.1), pelo, 24)
	c._boca(Color(0.75, 0.1, 0.15), 0.07)
	c._c("cabeza", Vector3(0.012, 0.13, 0.012), Vector3(0.075, 0.13, -0.142), Color(0.6, 0.3, 0.26), Vector3(0, 0, 14)) # cicatriz
	c._t("cabeza", [[-0.12, 0.05, 0.05, 0.12], [0.04, 0.1, 0.09, 0.07], [0.24, 0.155, 0.155, 0.02]], pelo)
	c._t("cabeza", [[0.22, 0.3, 0.12], [0.3, 0.28, 0.13], [0.42, 0.13, 0.08], [0.45, 0.03, 0.03]], tela, 8) # bicornio
	c._t("cabeza", [[0.22, 0.31, 0.13], [0.245, 0.31, 0.13]], oro, 8)
	c._c("cabeza", Vector3(0.08, 0.08, 0.03), Vector3(0, 0.33, -0.12), Color(0.85, 0.15, 0.15), Vector3(0, 0, 45))

# Dinosaurio en dos patas: el cuerpo va acostado sobre la cadera, y el cuello y la cabeza cuelgan del torso.
static func _dino(c: Cuerpo, rex: bool) -> void:
	var piel := Color(0.42, 0.34, 0.24) if rex else Color(0.3, 0.52, 0.36)
	var panza := Color(0.78, 0.7, 0.5) if rex else Color(0.85, 0.82, 0.55)
	var raya := piel.darkened(0.4) if rex else Color(0.9, 0.42, 0.14)
	var g := 1.3 if rex else 1.0 # más macizo
	var acostado := Vector3(-90, 0, 0)
	c._t("cadera", [[-1.25, 0.015, 0.015], [-0.8, 0.055 * g, 0.06 * g], [-0.35, 0.11 * g, 0.13 * g], [0.0, 0.17 * g, 0.2 * g], [0.25, 0.165 * g, 0.19 * g], [0.45, 0.11 * g, 0.13 * g]], piel, 8, Vector3(0, 0.06, 0), acostado)
	c._t("cadera", [[-0.2, 0.1 * g, 0.08], [0.1, 0.13 * g, 0.12], [0.42, 0.08 * g, 0.07]], panza, 7, Vector3(0, -0.06 * g, 0), acostado)
	for k in 9: # rayas o cresta del lomo
		c._c("cadera", Vector3(0.05 if rex else 0.2 - 0.014 * k, 0.1 if rex else 0.03, 0.07), Vector3(0, 0.06 + (0.2 - 0.02 * absf(k - 2.0)) * g * (1.0 if k < 5 else 0.62 - 0.08 * (k - 5)), -0.28 + 0.13 * k), raya, Vector3(20, 0, 0))
	# Cuello y cabeza
	c._t("torso", [[-0.1, 0.13 * g, 0.12 * g], [0.2, 0.1 * g, 0.1 * g], [0.42, 0.095 * g, 0.09 * g]], piel, 7, Vector3(0, 0.02, -0.34), Vector3(-34, 0, 0))
	var y := -0.02
	var z := -0.56
	c._c("cabeza", Vector3(0.2 * g, 0.17 * g, 0.24 * g), Vector3(0, y + 0.04, z), piel)
	c._c("cabeza", Vector3(0.15 * g, 0.1 * g, 0.3 * g), Vector3(0, y + 0.03, z - 0.24 * g), piel)
	c._c("cabeza", Vector3(0.13 * g, 0.05, 0.34 * g), Vector3(0, y - 0.09 * g, z - 0.17 * g), panza, Vector3(10, 0, 0)) # mandíbula
	c._c("cabeza", Vector3(0.11 * g, 0.03, 0.26 * g), Vector3(0, y - 0.045 * g, z - 0.2 * g), Color(0.6, 0.15, 0.15))
	for l in [-1.0, 1.0]:
		c._c("cabeza", Vector3(0.02, 0.05, 0.055), Vector3(0.1 * g * l, y + 0.075 * g, z - 0.06), Color(1.0, 0.85, 0.2) if not rex else Color(1.0, 0.35, 0.12))
		c._c("cabeza", Vector3(0.022, 0.045, 0.02), Vector3(0.102 * g * l, y + 0.075 * g, z - 0.07), NEGRO)
		c._c("cabeza", Vector3(0.05, 0.035, 0.12), Vector3(0.075 * g * l, y + 0.13 * g, z - 0.05), raya, Vector3(-12, 0, 0))
		for k in 5: # dientes
			c._c("cabeza", Vector3(0.018, 0.045 * g, 0.022), Vector3(0.066 * g * l, y - 0.035 * g, z - (0.12 + 0.06 * k) * g), Color(0.96, 0.95, 0.85))
	if not rex:
		for k in 3:
			c._t("cabeza", [[0.0, 0.025, 0.025], [0.16, 0.004, 0.004]], raya, 5, Vector3(0, y + 0.1, z + 0.05 - 0.05 * k), Vector3(50, 0, 0))
	for l in ["i", "d"]:
		c._t("pierna_" + l, [[-c.m.muslo - 0.02, 0.06 * g, 0.07 * g], [-0.12, 0.1 * g, 0.13 * g], [0.08, 0.09 * g, 0.12 * g]], piel, 7)
		c._t("rodilla_" + l, [[-c.m.canilla, 0.035 * g, 0.04 * g], [0.03, 0.06 * g, 0.07 * g]], piel, 6)
		for k in 3:
			c._c("pie_" + l, Vector3(0.04 * g, 0.05, 0.17 * g), Vector3((k - 1) * 0.055 * g, -0.055, -0.08 * g), piel.darkened(0.15), Vector3(0, -(k - 1) * 16, 0))
			c._c("pie_" + l, Vector3(0.022, 0.03, 0.05), Vector3((k - 1) * 0.082 * g, -0.06, -0.18 * g), Color(0.9, 0.88, 0.75))
		c._t("brazo_" + l, [[-c.m.brazo, 0.03, 0.03], [0.02, 0.04, 0.04]], piel, 5, Vector3(0, -0.2, -0.36))
		c._t("codo_" + l, [[-c.m.ante, 0.018, 0.018], [0.02, 0.03, 0.03]], piel, 5, Vector3(0, -0.36 * 0.0, -0.0))
	for l in ["i", "d"]: # los bracitos salen del pecho
		c.j["brazo_" + l].position += Vector3(0, -0.2, -0.36)
		for h in c.j["brazo_" + l].get_children():
			if h is MeshInstance3D:
				h.position = Vector3.ZERO

const LILA := Color(0.62, 0.5, 0.85)
const LUZ := Color(0.4, 1.0, 0.85)

# Visitante: flaco, cabezón y con cuatro ojos. La embajadora lleva capa y corona de luz.
static func _visitante(c: Cuerpo, jefa: bool) -> void:
	var traje := Color(0.9, 0.92, 0.96) if jefa else Color(0.22, 0.26, 0.4)
	var claro := Color(1.0, 0.85, 0.4) if jefa else LUZ
	c._miembros(0.085, 0.075, 0.07, 0.07, traje, traje.darkened(0.3), traje, LILA, LILA, 0.12, 0.07)
	c._t("cadera", [[-0.09, 0.13, 0.11], [0.08, 0.13, 0.11]], traje)
	c._t("torso", [[0.0, 0.12, 0.1], [0.3, 0.19, 0.14], [0.46, 0.2, 0.13], [c.m.torso + 0.02, 0.06, 0.06]], traje)
	c._t("torso", [[0.0, 0.05, 0.05], [0.03, 0.05, 0.05]], claro, 6, Vector3(0, 0.36, -0.145), Vector3(-90, 0, 0))
	c._c("torso", Vector3(0.34, 0.03, 0.02), Vector3(0, 0.22, -0.13), claro)
	c._t("cabeza", [[-0.04, 0.05, 0.05], [0.04, 0.1, 0.1], [0.18, 0.2, 0.2, 0.03], [0.32, 0.22, 0.24, 0.06], [0.43, 0.1, 0.12, 0.08]], LILA, 9)
	for l in [-1.0, 1.0]:
		c._c("cabeza", Vector3(0.075, 0.05, 0.03), Vector3(0.07 * l, 0.17, -0.155), Color(0.08, 0.06, 0.14), Vector3(0, 0, 18 * l))
		c._c("cabeza", Vector3(0.04, 0.03, 0.03), Vector3(0.055 * l, 0.25, -0.165), Color(0.08, 0.06, 0.14), Vector3(0, 0, 18 * l))
		c._t("cabeza", [[0.0, 0.015, 0.015], [0.2, 0.01, 0.01]], LILA.darkened(0.2), 5, Vector3(0.1 * l, 0.4, 0.05), Vector3(0, 0, -24 * l))
		c._t("cabeza", [[-0.03, 0.01, 0.01], [0.0, 0.035, 0.035], [0.03, 0.01, 0.01]], claro, 6, Vector3(0.185 * l, 0.58, 0.05))
	if jefa:
		c._c("torso", Vector3(0.46, 0.75, 0.03), Vector3(0, 0.12, 0.17), Color(0.4, 0.25, 0.7), Vector3(6, 0, 0))
		c._t("cabeza", [[0.36, 0.25, 0.27], [0.39, 0.25, 0.27]], claro, 12, Vector3(0, 0, 0.05))

# Bicho saltarín de seis ojos
static func _salton(c: Cuerpo) -> void:
	var piel := Color(0.95, 0.5, 0.35)
	c._miembros(0.07, 0.06, 0.055, 0.06, piel, piel.darkened(0.3), piel, piel, Color(0.95, 0.9, 0.7), 0.04, 0.09)
	c._t("cadera", [[-0.1, 0.12, 0.12], [0.06, 0.2, 0.2]], piel)
	c._t("torso", [[0.0, 0.2, 0.2], [0.16, 0.27, 0.27, -0.03], [0.32, 0.24, 0.24], [0.42, 0.1, 0.1]], piel, 9)
	c._c("cabeza", Vector3(0.26, 0.1, 0.1), Vector3(0, -0.14, -0.23), Color(0.3, 0.08, 0.12))
	for k in 6:
		c._c("cabeza", Vector3(0.022, 0.07, 0.03), Vector3(-0.1 + 0.04 * k, -0.12, -0.285), Color(1, 0.97, 0.85))
		c._t("cabeza", [[0.0, 0.014, 0.014], [0.13 + 0.05 * (k % 2), 0.012, 0.012]], piel.darkened(0.2), 5, Vector3(-0.12 + 0.048 * k, 0.0, -0.05), Vector3(-12, 0, 20 - 8 * k))
		c._t("cabeza", [[-0.035, 0.01, 0.01], [0.0, 0.04, 0.04], [0.035, 0.01, 0.01]], LUZ, 6, Vector3(-0.18 + 0.072 * k, 0.15 + 0.05 * (k % 2), -0.09))

# Custodio: acorazado de frente, con un cristal en la espalda
static func _custodio(c: Cuerpo) -> void:
	var placa := Color(0.86, 0.88, 0.95)
	var base := Color(0.25, 0.22, 0.4)
	c._miembros(0.15, 0.13, 0.14, 0.15, base, placa, placa, base, placa, 0.2, 0.13)
	c._t("cadera", [[-0.12, 0.22, 0.18], [0.12, 0.22, 0.18]], base)
	c._t("torso", [[0.0, 0.22, 0.18], [0.3, 0.38, 0.27], [0.5, 0.42, 0.27], [c.m.torso + 0.03, 0.16, 0.16]], base)
	c._c("torso", Vector3(0.66, 0.42, 0.12), Vector3(0, 0.34, -0.26), placa, Vector3(-8, 0, 0))
	c._c("torso", Vector3(0.3, 0.06, 0.14), Vector3(0, 0.38, -0.27), LUZ, Vector3(-8, 0, 0))
	c._t("torso", [[-0.2, 0.02, 0.02], [0.0, 0.15, 0.13], [0.25, 0.02, 0.02]], Color(1.0, 0.45, 0.8), 6, Vector3(0, 0.36, 0.3)) # cristal: por atrás
	for l in [-1.0, 1.0]:
		c._t("torso", [[-0.05, 0.2, 0.2], [0.1, 0.16, 0.16], [0.2, 0.03, 0.03]], placa, 7, Vector3(0.44 * l, 0.5, 0))
	c._t("cabeza", [[-0.02, 0.12, 0.12], [0.14, 0.17, 0.18], [0.28, 0.1, 0.12]], placa, 7)
	c._c("cabeza", Vector3(0.24, 0.05, 0.03), Vector3(0, 0.13, -0.175), LUZ)

# El robot del General: verde y dorado, con él adentro de la cabina
static func _titan(c: Cuerpo) -> void:
	var chapa := Color(0.34, 0.4, 0.24)
	var oscuro := Color(0.15, 0.16, 0.15)
	var oro := Color(0.9, 0.72, 0.24)
	var energia := Color(0.8, 0.5, 1.0)
	for l in ["i", "d"]:
		var s := -1.0 if l == "i" else 1.0
		c._t("pierna_" + l, [[-c.m.muslo, 0.1, 0.1], [0.05, 0.12, 0.12]], oscuro, 7)
		c._c("pierna_" + l, Vector3(0.28, 0.28, 0.34), Vector3(0, -0.16, 0), chapa)
		c._c("rodilla_" + l, Vector3(0.32, 0.36, 0.38), Vector3(0, -0.2, 0.01), chapa)
		c._c("rodilla_" + l, Vector3(0.2, 0.14, 0.06), Vector3(0, -0.04, -0.2), oro)
		c._c("pie_" + l, Vector3(0.38, 0.13, 0.56), Vector3(0, 0.0, -0.06), oscuro)
		c._t("brazo_" + l, [[-c.m.brazo, 0.1, 0.1], [0.05, 0.11, 0.11]], oscuro, 7)
		c._c("brazo_" + l, Vector3(0.4, 0.34, 0.42), Vector3(0.07 * s, 0.06, 0), chapa)
		c._c("brazo_" + l, Vector3(0.42, 0.07, 0.44), Vector3(0.07 * s, 0.24, 0), oro)
		c._c("codo_" + l, Vector3(0.3, 0.4, 0.32), Vector3(0, -0.16, 0), chapa)
		for k in 4: # cañones en los puños
			c._t("mano_" + l, [[0.0, 0.05, 0.05], [0.16, 0.05, 0.05]], oscuro, 6, Vector3(-0.07 + 0.14 * (k % 2), -0.05, -0.07 + 0.14 * (k / 2)), Vector3(180, 0, 0))
	c._c("cadera", Vector3(0.5, 0.22, 0.36), Vector3.ZERO, oscuro)
	c._c("torso", Vector3(0.96, 0.44, 0.6), Vector3(0, 0.3, 0), chapa)
	c._c("torso", Vector3(0.7, 0.2, 0.44), Vector3(0, 0.03, 0), oscuro)
	c._c("torso", Vector3(0.62, 0.1, 0.04), Vector3(0, 0.22, -0.31), oro)
	for k in 3: # medallas
		c._t("torso", [[0.0, 0.05, 0.05], [0.03, 0.05, 0.05]], [oro, Color(0.8, 0.2, 0.2), oro][k], 7, Vector3(-0.32 + 0.13 * k, 0.4, -0.3), Vector3(-90, 0, 0))
	c._t("torso", [[-0.24, 0.05, 0.05], [0.0, 0.2, 0.16], [0.24, 0.05, 0.05]], energia, 8, Vector3(0, 0.34, 0.38)) # el corazón robado, atrás
	for s in [-1.0, 1.0]:
		c._c("torso", Vector3(0.12, 0.5, 0.14), Vector3(0.26 * s, 0.32, 0.36), oscuro)
		c._c("torso", Vector3(0.2, 0.22, 0.5), Vector3(0.42 * s, 0.66, 0.05), oscuro) # lanzamisiles
		c._c("torso", Vector3(0.14, 0.14, 0.02), Vector3(0.42 * s, 0.66, -0.21), Color(0.85, 0.2, 0.15))
	# Cabina abierta con el General
	c._c("cabeza", Vector3(0.46, 0.14, 0.44), Vector3(0, -0.05, 0), chapa)
	c._t("cabeza", [[0.0, 0.11, 0.09], [0.12, 0.12, 0.1]], Color(0.3, 0.36, 0.2))
	c._t("cabeza", [[0.12, 0.06, 0.06], [0.2, 0.075, 0.08], [0.28, 0.06, 0.065]], PIEL, 8)
	c._c("cabeza", Vector3(0.09, 0.025, 0.02), Vector3(0, 0.17, -0.08), Color(0.3, 0.25, 0.22)) # bigote
	c._t("cabeza", [[0.26, 0.09, 0.09], [0.3, 0.12, 0.12], [0.33, 0.1, 0.1]], Color(0.3, 0.36, 0.2), 8)
	c._c("cabeza", Vector3(0.1, 0.02, 0.06), Vector3(0, 0.265, -0.1), NEGRO)
	for s in [-1.0, 1.0]:
		c._c("cabeza", Vector3(0.03, 0.34, 0.03), Vector3(0.21 * s, 0.15, -0.18), oro)
		c._c("cabeza", Vector3(0.03, 0.34, 0.03), Vector3(0.21 * s, 0.15, 0.18), oro)
	c._c("cabeza", Vector3(0.48, 0.05, 0.44), Vector3(0, 0.34, 0), chapa)

# Carcajada, después de tomarse todo el gas
static func _risotada(c: Cuerpo) -> void:
	c._vestir_p8()
	var veneno := Color(0.55, 1.0, 0.3)
	for l in ["i", "d"]:
		var s := -1.0 if l == "i" else 1.0
		c._t("brazo_" + l, [[-0.3, 0.13, 0.13], [-0.1, 0.2, 0.2], [0.08, 0.17, 0.17]], Color(0.5, 0.3, 0.7), 8)
		c._t("codo_" + l, [[-0.3, 0.12, 0.12], [-0.12, 0.18, 0.18], [0.02, 0.12, 0.12]], VERDE, 8)
		c._t("mano_" + l, [[-0.24, 0.08, 0.1], [-0.1, 0.16, 0.18], [0.02, 0.1, 0.1]], BLANCO, 7)
		c._t("pierna_" + l, [[-0.3, 0.14, 0.14], [0.02, 0.19, 0.19]], Color(0.3, 0.6, 0.35), 8)
		for k in 3: # venas
			c._c("codo_" + l, Vector3(0.025, 0.12, 0.02), Vector3(0.1 * s, -0.08 - 0.08 * k, -0.13), veneno, Vector3(0, 0, 30 - 30 * k))
	c._t("torso", [[0.05, 0.27, 0.22], [0.3, 0.42, 0.3], [0.48, 0.46, 0.28], [0.6, 0.2, 0.2]], Color(0.5, 0.3, 0.7), 9)
	for k in 4:
		c._c("torso", Vector3(0.3 - 0.04 * k, 0.035, 0.02), Vector3(0, 0.16 + 0.1 * k, -0.31 + 0.01 * k), veneno, Vector3(0, 0, 14 - 9 * k))
	for l in [-1.0, 1.0]:
		c._c("cabeza", Vector3(0.05, 0.04, 0.02), Vector3(0.055 * l, 0.14, -0.165), veneno)
