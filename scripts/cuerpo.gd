class_name Cuerpo
extends Node3D
# Personaje articulado: cadera, torso, cabeza, codos y rodillas. Mira hacia -Z.
# Las medidas cambian el estilo; las animaciones son las mismas para todos.
const MEDIDAS := {"muslo": 0.36, "canilla": 0.37, "torso": 0.58, "hombro": 0.33, "cadera": 0.12, "brazo": 0.28, "ante": 0.28, "borde": 0.012}
const ESTILOS := {
	"A": {"muslo": 0.23, "canilla": 0.23, "torso": 0.43, "hombro": 0.25, "cadera": 0.115, "brazo": 0.19, "ante": 0.18, "borde": 0.0},
	"B": {"muslo": 0.36, "canilla": 0.37, "torso": 0.58, "hombro": 0.33, "cadera": 0.12, "brazo": 0.28, "ante": 0.28, "borde": 0.012},
	"BT": {"muslo": 0.36, "canilla": 0.37, "torso": 0.58, "hombro": 0.33, "cadera": 0.12, "brazo": 0.28, "ante": 0.28, "borde": 0.012},
	"BM": {"muslo": 0.36, "canilla": 0.37, "torso": 0.58, "hombro": 0.33, "cadera": 0.12, "brazo": 0.28, "ante": 0.28, "borde": 0.012},
	"BR": {"muslo": 0.36, "canilla": 0.37, "torso": 0.58, "hombro": 0.33, "cadera": 0.12, "brazo": 0.28, "ante": 0.28, "borde": 0.012},
	"P1": MEDIDAS, "P2": MEDIDAS, "P3": MEDIDAS, "P4": MEDIDAS, "P5": MEDIDAS, "P6": MEDIDAS, "P7": MEDIDAS, "P8": MEDIDAS,
	"MIMO": MEDIDAS, "MATARIFE": MEDIDAS, "PIRO": MEDIDAS, "MAGO": MEDIDAS, "FOSFORO": MEDIDAS, "FOSFORA": MEDIDAS, "FORAJIDO": MEDIDAS, "GUARDIA": MEDIDAS, "SOLDADO": MEDIDAS, "ROBOT": MEDIDAS, "GENERAL": MEDIDAS, "ENFERMO": MEDIDAS, "CORREDOR": MEDIDAS, "DOCTORA": MEDIDAS, "MARINERO": MEDIDAS, "ALMIRANTE": MEDIDAS,
	"INFLADO": {"muslo": 0.29, "canilla": 0.3, "torso": 0.62, "hombro": 0.4, "cadera": 0.18, "brazo": 0.29, "ante": 0.28, "borde": 0.012},
	"PACIENTE": {"muslo": 0.32, "canilla": 0.32, "torso": 0.66, "hombro": 0.46, "cadera": 0.15, "brazo": 0.36, "ante": 0.38, "borde": 0.012},
	"CARCAJADA": MEDIDAS, "COPIA": MEDIDAS, "VISITANTE": MEDIDAS, "ZIRA": MEDIDAS,
	"SALTON": {"muslo": 0.24, "canilla": 0.26, "torso": 0.36, "hombro": 0.2, "cadera": 0.12, "brazo": 0.24, "ante": 0.26, "borde": 0.01},
	"CUSTODIO": {"muslo": 0.32, "canilla": 0.32, "torso": 0.6, "hombro": 0.42, "cadera": 0.17, "brazo": 0.32, "ante": 0.34, "borde": 0.012},
	"TITAN": {"muslo": 0.36, "canilla": 0.36, "torso": 0.62, "hombro": 0.5, "cadera": 0.22, "brazo": 0.34, "ante": 0.36, "borde": 0.01},
	"RISOTADA": {"muslo": 0.33, "canilla": 0.33, "torso": 0.6, "hombro": 0.4, "cadera": 0.14, "brazo": 0.34, "ante": 0.34, "borde": 0.011},
	"RAPTOR": {"muslo": 0.3, "canilla": 0.3, "torso": 0.34, "hombro": 0.15, "cadera": 0.14, "brazo": 0.13, "ante": 0.13, "borde": 0.01},
	"REX": {"muslo": 0.33, "canilla": 0.3, "torso": 0.36, "hombro": 0.17, "cadera": 0.2, "brazo": 0.09, "ante": 0.09, "borde": 0.01},
	"COLOSO": {"muslo": 0.27, "canilla": 0.3, "torso": 0.66, "hombro": 0.54, "cadera": 0.2, "brazo": 0.33, "ante": 0.34, "borde": 0.012},
	"FORZUDO": {"muslo": 0.33, "canilla": 0.33, "torso": 0.62, "hombro": 0.4, "cadera": 0.14, "brazo": 0.3, "ante": 0.29, "borde": 0.012},
	"CARNICERO": {"muslo": 0.29, "canilla": 0.3, "torso": 0.64, "hombro": 0.42, "cadera": 0.17, "brazo": 0.31, "ante": 0.3, "borde": 0.012},
	"BOLEADOR": MEDIDAS, "COLIBRI": MEDIDAS,
	"MAMUT": {"muslo": 0.3, "canilla": 0.3, "torso": 0.66, "hombro": 0.44, "cadera": 0.17, "brazo": 0.35, "ante": 0.36, "borde": 0.012},
	"C": {"muslo": 0.43, "canilla": 0.43, "torso": 0.56, "hombro": 0.215, "cadera": 0.095, "brazo": 0.29, "ante": 0.27, "borde": 0.0},
}
const PIEL := Color(0.87, 0.63, 0.47)
var estilo := "A"
var m: Dictionary
var j := {} # articulaciones por nombre
var puntos: Array = [] # [nodo, radio]: lo que no puede hundirse en el piso
var arma: Node3D
var _b := 0.0

func _init(e := "A") -> void:
	estilo = e
	m = ESTILOS[e]
	_b = m.borde
	_nudo("cadera", self, Vector3(0, pierna_total(), 0))
	_nudo("torso", j.cadera, Vector3(0, 0.06, 0))
	_nudo("cabeza", j.torso, Vector3(0, m.torso, 0))
	for l in [["i", -1.0], ["d", 1.0]]:
		_nudo("pierna_" + l[0], j.cadera, Vector3(m.cadera * l[1], 0, 0))
		_nudo("rodilla_" + l[0], j["pierna_" + l[0]], Vector3(0, -m.muslo, 0))
		_nudo("pie_" + l[0], j["rodilla_" + l[0]], Vector3(0, -m.canilla, 0))
		_nudo("brazo_" + l[0], j.torso, Vector3(m.hombro * l[1], m.torso - 0.09, 0))
		_nudo("codo_" + l[0], j["brazo_" + l[0]], Vector3(0, -m.brazo, 0))
		_nudo("mano_" + l[0], j["codo_" + l[0]], Vector3(0, -m.ante, 0))
		puntos.append([j["pie_" + l[0]], 0.09])
		puntos.append([j["mano_" + l[0]], 0.06])
		puntos.append([j["rodilla_" + l[0]], 0.08])
	if e in Disfraces.TIPOS:
		Disfraces.vestir(self, e)
	else:
		call("_vestir_" + e.to_lower())
	puntos.append([j.cadera, 0.15])
	puntos.append([j.torso, 0.15])

func pierna_total() -> float:
	return m.muslo + m.canilla + 0.09

func _nudo(nombre: String, padre: Node3D, pos: Vector3) -> void:
	var n := Node3D.new()
	n.name = nombre
	n.position = pos
	padre.add_child(n)
	j[nombre] = n

func _t(donde: String, anillos: Array, color: Color, lados := 8, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	return Modelo.poner(j[donde], Modelo.torno(anillos, lados), pos, color, rot, _b)

func _c(donde: String, tam: Vector3, pos: Vector3, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	return Modelo.caja(j[donde], tam, pos, color, rot)

func _miembros(r_muslo: float, r_canilla: float, r_brazo: float, r_ante: float, pantalon: Color, bota: Color, manga: Color, ante: Color, mano: Color, alto_bota: float, r_mano: float) -> void:
	for l in ["i", "d"]:
		_t("pierna_" + l, [[-m.muslo - 0.03, r_muslo * 0.72, r_muslo * 0.76], [-m.muslo * 0.45, r_muslo * 0.95, r_muslo], [0.05, r_muslo, r_muslo * 1.05]], pantalon)
		_t("rodilla_" + l, [[-m.canilla, r_canilla * 0.75, r_canilla * 0.8], [-m.canilla * 0.35, r_canilla, r_canilla * 1.08, 0.012], [0.04, r_muslo * 0.7, r_muslo * 0.74]], pantalon)
		_t("rodilla_" + l, [[-m.canilla - 0.02, r_canilla * 1.02, r_canilla * 1.08], [-m.canilla + alto_bota, r_canilla * 1.16, r_canilla * 1.22, 0.008]], bota)
		_t("pie_" + l, [[-0.09, r_canilla * 1.1, r_canilla * 1.95, -0.055], [-0.055, r_canilla * 1.12, r_canilla * 1.95, -0.055], [0.03, r_canilla * 0.95, r_canilla * 1.1, -0.01]], bota)
		_c("pie_" + l, Vector3(r_canilla * 2.1, 0.025, r_canilla * 3.7), Vector3(0, -0.08, -0.055), bota.darkened(0.5))
		_t("brazo_" + l, [[-m.brazo - 0.02, r_brazo * 0.78, r_brazo * 0.8], [-m.brazo * 0.4, r_brazo, r_brazo], [0.02, r_brazo * 1.12, r_brazo * 1.15], [0.07, r_brazo * 0.7, r_brazo * 0.75]], manga)
		_t("codo_" + l, [[-m.ante + 0.01, r_ante * 0.7, r_ante * 0.72], [-m.ante * 0.35, r_ante, r_ante], [0.03, r_ante * 0.78, r_ante * 0.8]], ante)
		_t("mano_" + l, [[-r_mano * 1.5, r_mano * 0.7, r_mano * 0.8], [-r_mano * 0.6, r_mano, r_mano * 1.15], [0.02, r_mano * 0.7, r_mano * 0.75]], mano, 7)

func _ojos(y: float, z: float, sep: float, tam: float, ceja: Color, enojo := 14.0) -> void:
	for l in [-1.0, 1.0]:
		_c("cabeza", Vector3(tam, tam * 1.25, 0.012), Vector3(sep * l, y, z), Color(0.97, 0.96, 0.92))
		_c("cabeza", Vector3(tam * 0.48, tam * 0.75, 0.014), Vector3(sep * l * 0.86, y - tam * 0.08, z - 0.004), Color(0.1, 0.08, 0.12))
		_c("cabeza", Vector3(tam * 1.6, tam * 0.42, 0.03), Vector3(sep * l, y + tam * 0.85, z - 0.004), ceja, Vector3(0, 0, enojo * l))

# A - Tuerca: soldador petiso y cabezón, con barba gris, antiparras y delantal de cuero.
func _vestir_a() -> void:
	var mono := Color(0.36, 0.42, 0.52)
	var cuero := Color(0.5, 0.29, 0.17)
	var barba := Color(0.72, 0.72, 0.7)
	var oscuro := Color(0.2, 0.18, 0.2)
	_miembros(0.105, 0.09, 0.078, 0.082, mono, oscuro, mono, cuero, cuero.darkened(0.15), 0.1, 0.085)
	_t("cadera", [[-0.08, 0.19, 0.16], [0.1, 0.235, 0.2]], mono, 10)
	_t("torso", [[-0.02, 0.24, 0.205], [0.12, 0.262, 0.225, -0.015], [0.28, 0.25, 0.195], [m.torso - 0.05, 0.19, 0.14], [m.torso + 0.02, 0.09, 0.09]], mono, 10)
	# Delantal con remaches y correa
	_c("torso", Vector3(0.3, 0.3, 0.03), Vector3(0, 0.17, -0.235), cuero, Vector3(-5, 0, 0))
	_c("cadera", Vector3(0.32, 0.2, 0.025), Vector3(0, -0.035, -0.225), cuero.darkened(0.12), Vector3(5, 0, 0))
	_t("torso", [[0.03, 0.262, 0.23], [0.075, 0.268, 0.235]], oscuro, 10)
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.035, 0.035, 0.02), Vector3(0.12 * l, 0.28, -0.242), Color(0.85, 0.68, 0.3))
	_c("torso", Vector3(0.05, 0.13, 0.04), Vector3(0.2, 0.06, -0.19), Color(0.6, 0.62, 0.66), Vector3(0, -30, 10))
	# Cabeza calva, barba ancha y antiparras sobre la frente
	_t("cabeza", [[0.0, 0.15, 0.15], [0.07, 0.235, 0.215], [0.2, 0.262, 0.24], [0.34, 0.235, 0.215], [0.43, 0.12, 0.11]], PIEL, 10)
	_t("cabeza", [[-0.13, 0.07, 0.045, -0.15], [-0.03, 0.17, 0.12, -0.12], [0.07, 0.25, 0.2, -0.045], [0.135, 0.268, 0.225, -0.018]], barba, 10)
	_c("cabeza", Vector3(0.1, 0.022, 0.02), Vector3(0, 0.075, -0.248), Color(0.35, 0.16, 0.14))
	_t("cabeza", [[0.29, 0.268, 0.248], [0.335, 0.258, 0.24]], oscuro, 10)
	for l in [-1.0, 1.0]:
		_t("cabeza", [[0.0, 0.075, 0.075], [0.05, 0.062, 0.062]], Color(0.78, 0.35, 0.16), 6, Vector3(0.088 * l, 0.33, -0.21), Vector3(-78, 0, 0))
		_t("cabeza", [[0.0, 0.05, 0.05], [0.008, 0.05, 0.05]], Color(0.95, 0.8, 0.3), 6, Vector3(0.088 * l, 0.34, -0.259), Vector3(-78, 0, 0))
		_c("cabeza", Vector3(0.05, 0.08, 0.06), Vector3(0.265 * l, 0.2, 0.0), PIEL.darkened(0.08))
	_ojos(0.205, -0.236, 0.085, 0.058, barba, 10)
	_c("cabeza", Vector3(0.05, 0.065, 0.05), Vector3(0, 0.155, -0.25), PIEL.lightened(0.06))
	puntos.append([_marca(0.2), 0.25])

# B - Chispa: peleadora ancha de hombros, cresta y vendas; con borde de historieta.
func _vestir_b() -> void:
	var chaleco := Color(0.12, 0.5, 0.56)
	var pantalon := Color(0.34, 0.22, 0.46)
	var pelo := Color(0.98, 0.44, 0.12)
	var piel := Color(0.63, 0.4, 0.28)
	var venda := Color(0.95, 0.9, 0.78)
	_miembros(0.12, 0.1, 0.095, 0.105, pantalon, Color(0.2, 0.18, 0.22), piel, venda, venda, 0.16, 0.085)
	_t("cadera", [[-0.09, 0.17, 0.13], [0.08, 0.175, 0.135]], pantalon)
	_t("cadera", [[0.03, 0.19, 0.15], [0.09, 0.185, 0.146]], Color(0.95, 0.72, 0.2))
	_t("torso", [[0.0, 0.16, 0.125], [0.18, 0.2, 0.15], [0.38, 0.31, 0.18, -0.01], [0.5, 0.3, 0.16], [m.torso, 0.12, 0.1]], chaleco)
	_c("torso", Vector3(0.13, 0.3, 0.03), Vector3(0, 0.33, -0.165), Color(0.97, 0.94, 0.86), Vector3(-6, 0, 0))
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.05, 0.32, 0.035), Vector3(0.09 * l, 0.35, -0.172), pelo, Vector3(-6, 0, -7 * l))
		for k in 3:
			_c("codo_" + ("i" if l < 0 else "d"), Vector3(0.2, 0.012, 0.2), Vector3(0, -0.06 - 0.06 * k, 0), venda.darkened(0.3), Vector3(0, 22, 9))
	_t("cabeza", [[-0.05, 0.08, 0.08], [0.02, 0.085, 0.09]], piel)
	_t("cabeza", [[0.0, 0.085, 0.1, -0.02], [0.07, 0.125, 0.13, -0.01], [0.2, 0.135, 0.14], [0.29, 0.1, 0.11]], piel)
	for k in 5:
		_t("cabeza", [[0.0, 0.035, 0.07], [0.19 - absf(k - 1.5) * 0.02, 0.012, 0.02, 0.05]], pelo, 6, Vector3(0, 0.25 - maxf(0, k - 2) * 0.045, -0.09 + k * 0.055), Vector3(-26 + k * 24, 0, 0))
	_ojos(0.16, -0.138, 0.052, 0.038, pelo.darkened(0.5), 20)
	_c("cabeza", Vector3(0.03, 0.05, 0.04), Vector3(0, 0.115, -0.145), piel.lightened(0.08))
	_c("cabeza", Vector3(0.075, 0.014, 0.02), Vector3(0.01, 0.06, -0.137), Color(0.3, 0.1, 0.1), Vector3(0, 0, 6))
	_c("cabeza", Vector3(0.06, 0.03, 0.012), Vector3(0.08, 0.1, -0.122), venda, Vector3(0, -35, 24))
	puntos.append([_marca(0.15), 0.16])

# Los demás peleadores con las proporciones de Chispa.
func _tronco(c: Color) -> void:
	_t("torso", [[0.0, 0.17, 0.13], [0.18, 0.205, 0.155], [0.38, 0.31, 0.18, -0.01], [0.5, 0.3, 0.16], [m.torso, 0.12, 0.1]], c)

func _cabeza_base(piel: Color, ceja: Color, enojo: float) -> void:
	_t("cabeza", [[-0.05, 0.08, 0.08], [0.02, 0.085, 0.09]], piel)
	_t("cabeza", [[0.0, 0.085, 0.1, -0.02], [0.07, 0.125, 0.13, -0.01], [0.2, 0.135, 0.14], [0.29, 0.1, 0.11]], piel)
	_ojos(0.16, -0.138, 0.052, 0.038, ceja, enojo)
	_c("cabeza", Vector3(0.03, 0.05, 0.04), Vector3(0, 0.115, -0.145), piel.lightened(0.08))
	puntos.append([_marca(0.15), 0.16])

func _vestir_bt() -> void:
	var mono := Color(0.36, 0.42, 0.52)
	var cuero := Color(0.5, 0.29, 0.17)
	var barba := Color(0.76, 0.76, 0.74)
	var oscuro := Color(0.2, 0.18, 0.2)
	_miembros(0.125, 0.105, 0.1, 0.112, mono, oscuro, mono, cuero, cuero.darkened(0.2), 0.15, 0.088)
	_t("cadera", [[-0.09, 0.185, 0.15], [0.08, 0.2, 0.17]], mono)
	_t("torso", [[0.0, 0.2, 0.17], [0.16, 0.235, 0.2, -0.02], [0.38, 0.315, 0.19, -0.01], [0.5, 0.3, 0.16], [m.torso, 0.12, 0.1]], mono)
	_c("torso", Vector3(0.27, 0.42, 0.03), Vector3(0, 0.2, -0.205), cuero, Vector3(-1, 0, 0))
	_c("cadera", Vector3(0.29, 0.26, 0.025), Vector3(0, -0.07, -0.19), cuero.darkened(0.12), Vector3(4, 0, 0))
	_t("torso", [[0.02, 0.225, 0.2], [0.065, 0.235, 0.21]], oscuro)
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.04, 0.04, 0.02), Vector3(0.105 * l, 0.37, -0.222), Color(0.88, 0.7, 0.3))
	_cabeza_base(PIEL, barba, 12)
	_t("cabeza", [[-0.12, 0.05, 0.035, -0.12], [-0.03, 0.11, 0.08, -0.08], [0.05, 0.14, 0.13, -0.025], [0.1, 0.143, 0.14, -0.012]], barba)
	_c("cabeza", Vector3(0.06, 0.014, 0.02), Vector3(0, 0.062, -0.152), Color(0.35, 0.16, 0.14))
	_t("cabeza", [[0.215, 0.143, 0.148], [0.25, 0.134, 0.14]], oscuro)
	for l in [-1.0, 1.0]:
		_t("cabeza", [[0.0, 0.048, 0.048], [0.035, 0.04, 0.04]], Color(0.8, 0.35, 0.15), 6, Vector3(0.056 * l, 0.238, -0.125), Vector3(-76, 0, 0))
		_c("cabeza", Vector3(0.045, 0.045, 0.01), Vector3(0.056 * l, 0.246, -0.166), Color(0.95, 0.8, 0.3), Vector3(14, 0, 0))

func _vestir_bm() -> void:
	var campera := Color(0.52, 0.22, 0.46)
	var oscuro := Color(0.17, 0.17, 0.24)
	var mostaza := Color(0.94, 0.68, 0.2)
	var pelo := Color(0.93, 0.91, 0.96)
	_miembros(0.115, 0.098, 0.094, 0.1, oscuro, Color(0.38, 0.23, 0.17), campera, campera.darkened(0.15), Color(0.14, 0.13, 0.16), 0.24, 0.082)
	_t("cadera", [[-0.16, 0.225, 0.19], [0.08, 0.18, 0.14]], campera)
	_t("cadera", [[0.02, 0.195, 0.155], [0.075, 0.19, 0.15]], Color(0.3, 0.17, 0.12))
	_c("cadera", Vector3(0.07, 0.06, 0.02), Vector3(0, 0.047, -0.155), mostaza)
	_tronco(campera)
	_c("torso", Vector3(0.025, 0.36, 0.02), Vector3(0, 0.26, -0.17), mostaza, Vector3(-6, 0, 0))
	_t("torso", [[0.48, 0.19, 0.165], [0.555, 0.18, 0.165], [0.61, 0.13, 0.13]], mostaza)
	_t("torso", [[-0.02, 0.04, 0.02], [0.34, 0.055, 0.02]], mostaza, 6, Vector3(0.1, 0.5, 0.17), Vector3(158, 0, 0))
	_cabeza_base(PIEL.lightened(0.12), Color(0.5, 0.45, 0.55), 16)
	_t("cabeza", [[0.0, 0.13, 0.11, 0.05], [0.16, 0.16, 0.145, 0.035], [0.29, 0.135, 0.14, 0.015], [0.36, 0.05, 0.07, 0.03]], campera.darkened(0.2))
	_t("cabeza", [[0.215, 0.135, 0.07, -0.085], [0.3, 0.1, 0.07, -0.05]], pelo)
	for k in 4:
		_t("cabeza", [[-0.08, 0.022, 0.022], [-0.04, 0.042, 0.038], [0.0, 0.024, 0.024]], pelo, 6, Vector3(0.13, 0.06 - 0.07 * k, -0.11))

func _vestir_br() -> void:
	var rojo := Color(0.8, 0.22, 0.2)
	var blanco := Color(0.95, 0.94, 0.9)
	var piel := Color(0.78, 0.55, 0.4)
	var pelo := Color(0.16, 0.12, 0.13)
	_miembros(0.12, 0.1, 0.096, 0.1, rojo, blanco, rojo, rojo, piel, 0.07, 0.085)
	_t("cadera", [[-0.09, 0.175, 0.135], [0.08, 0.185, 0.145]], rojo)
	_tronco(rojo)
	_t("torso", [[0.0, 0.18, 0.14], [0.05, 0.188, 0.146]], blanco)
	_c("torso", Vector3(0.4, 0.07, 0.03), Vector3(0, 0.36, -0.175), blanco, Vector3(-4, 0, 0))
	_c("torso", Vector3(0.018, 0.4, 0.02), Vector3(0, 0.25, -0.178), Color(0.3, 0.1, 0.1), Vector3(-5, 0, 0))
	for l in ["i", "d"]:
		var s := -1.0 if l == "i" else 1.0
		_c("brazo_" + l, Vector3(0.015, m.brazo, 0.05), Vector3(0.1 * s, -m.brazo * 0.45, 0), blanco)
		_c("pierna_" + l, Vector3(0.015, m.muslo * 0.9, 0.05), Vector3(0.115 * s, -m.muslo * 0.5, 0), blanco)
		_t("codo_" + l, [[-m.ante + 0.02, 0.085, 0.087], [-m.ante + 0.08, 0.098, 0.1]], blanco)
	_cabeza_base(piel, pelo, 8)
	for r in [[0, 0.3, 0.02, 0.115], [-0.1, 0.27, -0.03, 0.08], [0.1, 0.27, -0.03, 0.08], [-0.125, 0.2, 0.07, 0.085], [0.125, 0.2, 0.07, 0.085], [0, 0.29, -0.09, 0.075], [0, 0.18, 0.13, 0.1], [0, 0.29, 0.1, 0.09]]:
		_t("cabeza", [[-r[3], r[3] * 0.4, r[3] * 0.4], [-r[3] * 0.4, r[3], r[3]], [r[3] * 0.4, r[3], r[3]], [r[3], r[3] * 0.4, r[3] * 0.4]], pelo, 7, Vector3(r[0], r[1], r[2]))
	_c("cabeza", Vector3(0.07, 0.016, 0.02), Vector3(0.012, 0.062, -0.136), Color(0.35, 0.12, 0.12), Vector3(0, 0, 10))

# --- Peleadores de saco, campera y chaleco ---

func _cinto(c: Color, hebilla: Color) -> void:
	_t("cadera", [[0.02, 0.19, 0.15], [0.08, 0.186, 0.146]], c)
	_c("cadera", Vector3(0.07, 0.055, 0.02), Vector3(0, 0.05, -0.152), hebilla)

# Saco o campera abierta sobre una camisa, con solapas.
func _saco(tela: Color, camisa: Color, largo: float, solapa: Color) -> void:
	_t("cadera", [[-largo, 0.215, 0.175], [0.08, 0.19, 0.148]], tela)
	_tronco(tela)
	_c("torso", Vector3(0.15, 0.34, 0.03), Vector3(0, 0.36, -0.163), camisa, Vector3(-6, 0, 0))
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.055, 0.3, 0.035), Vector3(0.085 * l, 0.39, -0.172), solapa, Vector3(-6, 0, -12 * l))

func _lentes(marco: Color, vidrio: Color) -> void:
	for l in [-1.0, 1.0]:
		_c("cabeza", Vector3(0.095, 0.05, 0.02), Vector3(0.053 * l, 0.165, -0.148), vidrio)
		_c("cabeza", Vector3(0.012, 0.018, 0.15), Vector3(0.128 * l, 0.175, -0.07), marco)
	_c("cabeza", Vector3(0.21, 0.014, 0.022), Vector3(0, 0.192, -0.149), marco)

func _boca(c: Color, ancho := 0.07) -> void:
	_c("cabeza", Vector3(ancho, 0.014, 0.02), Vector3(0, 0.06, -0.137), c)

# Pelo corto peinado hacia atrás.
func _pelo_atras(c: Color, jopo := 0.0) -> void:
	_t("cabeza", [[0.1, 0.13, 0.09, 0.06], [0.2, 0.146, 0.128, 0.03], [0.29, 0.122, 0.135, 0.005], [0.33, 0.07, 0.09, 0.02]], c)
	_t("cabeza", [[0.235, 0.12, 0.05, -0.095], [0.31 + jopo, 0.085, 0.05, -0.075 - jopo * 0.3]], c.lightened(0.05))

# Tano: pelado de barrio, musculosa, tiradores y bigotazo.
func _vestir_p1() -> void:
	var piel := Color(0.88, 0.66, 0.52)
	var tela := Color(0.93, 0.92, 0.87)
	var jean := Color(0.27, 0.36, 0.52)
	_miembros(0.12, 0.1, 0.1, 0.1, jean, Color(0.4, 0.24, 0.15), piel, piel, piel, 0.1, 0.086)
	_t("cadera", [[-0.09, 0.175, 0.135], [0.08, 0.185, 0.145]], jean)
	_t("torso", [[0.0, 0.18, 0.15], [0.18, 0.215, 0.175, -0.02], [0.38, 0.305, 0.18, -0.01], [0.48, 0.24, 0.15]], tela)
	_t("torso", [[0.46, 0.29, 0.155], [0.52, 0.25, 0.14], [m.torso, 0.12, 0.1]], piel)
	_cinto(Color(0.3, 0.17, 0.1), Color(0.85, 0.7, 0.3))
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.04, 0.46, 0.025), Vector3(0.115 * l, 0.27, -0.188), Color(0.75, 0.17, 0.15), Vector3(-2, 0, 0))
		_c("torso", Vector3(0.04, 0.5, 0.025), Vector3(0.09 * l, 0.28, 0.17), Color(0.75, 0.17, 0.15), Vector3(0, 0, 8 * l))
		_c("cabeza", Vector3(0.075, 0.032, 0.035), Vector3(0.038 * l, 0.082, -0.146), Color(0.2, 0.14, 0.11), Vector3(0, 0, -16 * l))
	_cabeza_base(piel, Color(0.2, 0.14, 0.11), 12)
	_t("cabeza", [[0.12, 0.142, 0.1, 0.055], [0.19, 0.144, 0.11, 0.05]], Color(0.42, 0.33, 0.28))

# Yuri: mole de campera militar verde con cuello de corderito y barba colorada.
func _vestir_p2() -> void:
	var piel := Color(0.92, 0.72, 0.6)
	var verde := Color(0.2, 0.4, 0.24)
	var lana := Color(0.9, 0.85, 0.72)
	var barba := Color(0.7, 0.32, 0.14)
	_miembros(0.128, 0.108, 0.108, 0.108, Color(0.36, 0.33, 0.24), Color(0.17, 0.15, 0.15), verde, verde, Color(0.25, 0.2, 0.17), 0.2, 0.09)
	_saco(verde, Color(0.75, 0.73, 0.66), 0.15, verde.darkened(0.25))
	_t("torso", [[0.47, 0.215, 0.18], [0.54, 0.225, 0.19], [0.6, 0.15, 0.14]], lana)
	for l in ["i", "d"]:
		_t("codo_" + l, [[-m.ante + 0.02, 0.095, 0.097], [-m.ante + 0.07, 0.112, 0.114]], lana)
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.1, 0.09, 0.03), Vector3(0.17 * l, 0.33, -0.17), verde.darkened(0.2), Vector3(-6, 0, 0))
	_cabeza_base(piel, barba.darkened(0.3), 18)
	_t("cabeza", [[-0.06, 0.07, 0.05, -0.1], [0.02, 0.125, 0.11, -0.04], [0.1, 0.143, 0.14, -0.01]], barba)
	_boca(Color(0.35, 0.13, 0.12), 0.06)
	_c("cabeza", Vector3(0.014, 0.075, 0.012), Vector3(0.07, 0.2, -0.137), Color(0.75, 0.42, 0.36), Vector3(-12, 0, 16))

# Cero: agente de traje gris, corbata turquesa, lentes y auricular.
func _vestir_p3() -> void:
	var piel := Color(0.9, 0.72, 0.58)
	var traje := Color(0.17, 0.18, 0.23)
	var turquesa := Color(0.15, 0.72, 0.7)
	_miembros(0.112, 0.094, 0.092, 0.092, traje, Color(0.07, 0.07, 0.09), traje, traje, piel, 0.05, 0.08)
	_saco(traje, Color(0.95, 0.95, 0.96), 0.17, traje.lightened(0.12))
	_c("torso", Vector3(0.045, 0.3, 0.02), Vector3(0, 0.37, -0.184), turquesa, Vector3(-6, 0, 0))
	_c("torso", Vector3(0.06, 0.035, 0.02), Vector3(0.17, 0.41, -0.17), turquesa)
	for l in ["i", "d"]:
		_t("codo_" + l, [[-m.ante, 0.07, 0.072], [-m.ante + 0.04, 0.08, 0.082]], Color(0.95, 0.95, 0.96))
	_cabeza_base(piel, Color(0.12, 0.1, 0.12), 6)
	_pelo_atras(Color(0.14, 0.12, 0.15))
	_lentes(Color(0.08, 0.08, 0.1), Color(0.1, 0.12, 0.2))
	_boca(Color(0.45, 0.2, 0.2), 0.055)
	_c("cabeza", Vector3(0.03, 0.045, 0.04), Vector3(0.145, 0.14, 0.0), turquesa)
	_t("cabeza", [[-0.14, 0.01, 0.01], [0.0, 0.01, 0.01]], Color(0.85, 0.85, 0.85), 5, Vector3(0.13, 0.12, 0.04))

# Bruno: comando de gorra verde hacia atrás, chaleco con bolsillos y pantalón camuflado.
func _vestir_p4() -> void:
	var piel := Color(0.4, 0.26, 0.19)
	var verde := Color(0.33, 0.5, 0.2)
	var camu := Color(0.36, 0.38, 0.23)
	_miembros(0.124, 0.104, 0.106, 0.104, camu, Color(0.2, 0.16, 0.13), piel, piel, Color(0.13, 0.13, 0.14), 0.18, 0.088)
	for l in ["i", "d"]:
		for k in 3:
			_c("pierna_" + l, Vector3(0.1, 0.07, 0.24), Vector3(0.02 * (k - 1), -0.06 - k * 0.11, 0), [Color(0.23, 0.26, 0.15), Color(0.5, 0.46, 0.3)][k % 2], Vector3(0, 0, 14 * (k - 1)))
	_t("cadera", [[-0.09, 0.178, 0.137], [0.08, 0.185, 0.145]], camu)
	_t("torso", [[0.0, 0.17, 0.13], [0.18, 0.205, 0.155], [0.38, 0.31, 0.18, -0.01], [0.5, 0.3, 0.16], [m.torso, 0.12, 0.1]], verde)
	_t("torso", [[0.06, 0.205, 0.17], [0.4, 0.285, 0.198, -0.01]], Color(0.24, 0.24, 0.17))
	for x in [-0.12, 0.0, 0.12]:
		_c("torso", Vector3(0.09, 0.12, 0.05), Vector3(x, 0.16, -0.19), Color(0.32, 0.31, 0.21))
	_cinto(Color(0.14, 0.13, 0.12), Color(0.6, 0.6, 0.58))
	_cabeza_base(piel, Color(0.1, 0.07, 0.07), 16)
	_t("cabeza", [[0.21, 0.146, 0.15, 0.005], [0.29, 0.13, 0.135, 0.005], [0.33, 0.06, 0.07]], verde.darkened(0.1))
	_c("cabeza", Vector3(0.17, 0.02, 0.12), Vector3(0, 0.215, 0.19), verde.darkened(0.25), Vector3(-10, 0, 0))
	_boca(Color(0.25, 0.1, 0.1))

# Fierro: motoquero pelado de chaleco negro, barba candado y brazos tatuados.
func _vestir_p5() -> void:
	var piel := Color(0.84, 0.62, 0.48)
	var cuero := Color(0.13, 0.13, 0.15)
	var tinta := Color(0.2, 0.36, 0.42)
	_miembros(0.122, 0.102, 0.108, 0.106, Color(0.22, 0.24, 0.3), Color(0.1, 0.09, 0.1), piel, piel, cuero, 0.22, 0.088)
	_t("cadera", [[-0.09, 0.178, 0.137], [0.08, 0.185, 0.145]], Color(0.22, 0.24, 0.3))
	_tronco(cuero)
	_c("torso", Vector3(0.16, 0.42, 0.03), Vector3(0, 0.3, -0.165), piel.darkened(0.04), Vector3(-6, 0, 0))
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.06, 0.05, 0.03), Vector3(0.18 * l, 0.42, -0.17), Color(0.8, 0.8, 0.82))
	for l in ["i", "d"]:
		for k in 3:
			_c("brazo_" + l, Vector3(0.2, 0.025, 0.21), Vector3(0, -0.07 - k * 0.07, 0), tinta, Vector3(0, 0, 20 - 20 * k))
		_t("codo_" + l, [[-m.ante + 0.04, 0.09, 0.092], [-m.ante + 0.1, 0.1, 0.102]], cuero)
	_cinto(cuero, Color(0.85, 0.85, 0.88))
	_t("cadera", [[-0.02, 0.012, 0.012], [0.12, 0.012, 0.012]], Color(0.8, 0.8, 0.82), 5, Vector3(0.17, -0.06, -0.08), Vector3(0, 0, 30))
	_cabeza_base(piel, Color(0.16, 0.12, 0.1), 20)
	_t("cabeza", [[-0.05, 0.045, 0.03, -0.13], [0.03, 0.065, 0.04, -0.115], [0.09, 0.07, 0.035, -0.118]], Color(0.2, 0.15, 0.12))
	_boca(Color(0.5, 0.2, 0.18), 0.05)
	_t("cabeza", [[0.0, 0.02, 0.02], [0.012, 0.02, 0.02]], Color(0.9, 0.75, 0.3), 6, Vector3(0.137, 0.1, 0.0), Vector3(0, 0, 90))

# Vito: saco bordó, camisa abierta, cadena de oro y lentes ámbar.
func _vestir_p6() -> void:
	var piel := Color(0.8, 0.57, 0.42)
	var bordo := Color(0.5, 0.11, 0.15)
	var oro := Color(0.98, 0.78, 0.25)
	_miembros(0.115, 0.096, 0.095, 0.095, Color(0.14, 0.12, 0.15), Color(0.92, 0.9, 0.86), bordo, bordo, piel, 0.05, 0.082)
	_saco(bordo, Color(0.16, 0.14, 0.17), 0.14, bordo.darkened(0.35))
	_c("torso", Vector3(0.07, 0.17, 0.02), Vector3(0, 0.44, -0.176), piel, Vector3(-6, 0, 0))
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.016, 0.16, 0.016), Vector3(0.032 * l, 0.44, -0.19), oro, Vector3(-6, 0, -20 * l))
	_c("torso", Vector3(0.05, 0.05, 0.016), Vector3(0, 0.355, -0.196), oro, Vector3(0, 0, 45))
	_cabeza_base(piel, Color(0.12, 0.08, 0.09), 10)
	_pelo_atras(Color(0.13, 0.09, 0.1), 0.03)
	for l in [-1.0, 1.0]:
		_c("cabeza", Vector3(0.02, 0.12, 0.05), Vector3(0.135 * l, 0.13, -0.03), Color(0.13, 0.09, 0.1))
	_lentes(oro, Color(0.85, 0.45, 0.12))
	_boca(Color(0.45, 0.17, 0.16), 0.06)
	_t("mano_d", [[-0.065, 0.075, 0.09], [-0.05, 0.075, 0.09]], oro, 7)

# Nico: camisa roja a cuadros, chaleco de jean y jopo castaño.
func _vestir_p7() -> void:
	var piel := Color(0.93, 0.73, 0.59)
	var rojo := Color(0.82, 0.2, 0.16)
	var jean := Color(0.2, 0.27, 0.4)
	_miembros(0.116, 0.097, 0.095, 0.095, Color(0.2, 0.2, 0.23), Color(0.75, 0.16, 0.14), rojo, piel, piel, 0.09, 0.083)
	_t("cadera", [[-0.09, 0.175, 0.135], [0.08, 0.185, 0.145]], Color(0.2, 0.2, 0.23))
	_tronco(jean)
	_c("torso", Vector3(0.18, 0.44, 0.03), Vector3(0, 0.28, -0.163), rojo, Vector3(-5, 0, 0))
	for y in [0.14, 0.26, 0.38]:
		_c("torso", Vector3(0.18, 0.025, 0.034), Vector3(0, y, -0.158 - y * 0.03), Color(0.3, 0.08, 0.09), Vector3(-5, 0, 0))
	for l in ["i", "d"]:
		for k in 2:
			_t("brazo_" + l, [[-0.08 - k * 0.1, 0.1, 0.1], [-0.05 - k * 0.1, 0.103, 0.103]], Color(0.3, 0.08, 0.09))
		_t("codo_" + l, [[-0.05, 0.1, 0.1], [0.03, 0.105, 0.105]], rojo.darkened(0.15))
	_cinto(Color(0.35, 0.2, 0.12), Color(0.8, 0.8, 0.8))
	_cabeza_base(piel, Color(0.36, 0.2, 0.1), 10)
	_pelo_atras(Color(0.45, 0.25, 0.12), 0.08)
	_boca(Color(0.55, 0.25, 0.23), 0.065)

# Carcajada: payaso siniestro de galera chueca, moño a lunares, pelo celeste y nariz roja.
func _vestir_p8() -> void:
	var blanco := Color(0.96, 0.95, 0.93)
	var violeta := Color(0.42, 0.18, 0.55)
	var lima := Color(0.72, 0.88, 0.2)
	var pelo := Color(0.2, 0.7, 0.92)
	_miembros(0.12, 0.1, 0.098, 0.098, lima.darkened(0.25), Color(0.85, 0.2, 0.2), violeta, violeta, blanco, 0.06, 0.09)
	_saco(violeta, lima, 0.2, violeta.lightened(0.2))
	for k in 3:
		_c("torso", Vector3(0.04, 0.04, 0.02), Vector3(0, 0.14 + k * 0.11, -0.176 - k * 0.006), Color(1, 0.75, 0.2))
	for l in [-1.0, 1.0]:
		_c("torso", Vector3(0.1, 0.09, 0.035), Vector3(0.065 * l, 0.545, -0.165), Color(1, 0.75, 0.2), Vector3(0, 0, 14 * l))
		_t("cabeza", [[-0.09, 0.03, 0.03], [-0.03, 0.085, 0.085], [0.05, 0.08, 0.08], [0.1, 0.03, 0.03]], pelo, 7, Vector3(0.155 * l, 0.2, 0.03))
		_c("cabeza", Vector3(0.022, 0.13, 0.012), Vector3(0.053 * l, 0.17, -0.137), Color(0.15, 0.35, 0.75))
	_cabeza_base(blanco, Color(0.15, 0.35, 0.75), -16)
	_t("cabeza", [[-0.035, 0.015, 0.015], [0.0, 0.036, 0.036], [0.035, 0.015, 0.015]], Color(0.92, 0.12, 0.12), 7, Vector3(0, 0.12, -0.165))
	_c("cabeza", Vector3(0.12, 0.034, 0.018), Vector3(0, 0.058, -0.134), Color(0.85, 0.12, 0.14))
	_c("cabeza", Vector3(0.09, 0.014, 0.02), Vector3(0, 0.06, -0.137), Color(1, 0.95, 0.8))
	_t("cabeza", [[0.0, 0.13, 0.13], [0.015, 0.13, 0.13]], violeta.darkened(0.45), 9, Vector3(0.04, 0.3, 0.0), Vector3(0, 0, -14))
	_t("cabeza", [[0.0, 0.08, 0.08], [0.15, 0.09, 0.09]], violeta.darkened(0.35), 9, Vector3(0.04, 0.31, 0.0), Vector3(0, 0, -14))
	_t("cabeza", [[0.01, 0.084, 0.084], [0.045, 0.086, 0.086]], lima, 9, Vector3(0.04, 0.31, 0.0), Vector3(0, 0, -14))

# C - Mora: figura delgada, campera larga con capucha, bufanda y trenza.
func _vestir_c() -> void:
	var tapado := Color(0.46, 0.2, 0.42)
	var oscuro := Color(0.17, 0.17, 0.24)
	var mostaza := Color(0.92, 0.66, 0.2)
	_miembros(0.082, 0.07, 0.06, 0.056, oscuro, Color(0.35, 0.22, 0.17), tapado, tapado, Color(0.16, 0.15, 0.18), 0.27, 0.048)
	_t("cadera", [[-0.26, 0.225, 0.225, 0.0], [-0.1, 0.19, 0.17, 0.0], [0.07, 0.14, 0.11]], tapado)
	_t("cadera", [[0.02, 0.153, 0.122], [0.065, 0.148, 0.118]], Color(0.3, 0.17, 0.12))
	_c("cadera", Vector3(0.05, 0.05, 0.02), Vector3(0, 0.043, -0.12), mostaza)
	_t("torso", [[0.0, 0.138, 0.108], [0.16, 0.15, 0.115], [0.38, 0.195, 0.13], [0.49, 0.185, 0.115], [m.torso, 0.07, 0.07]], tapado)
	_c("torso", Vector3(0.02, 0.42, 0.015), Vector3(0, 0.23, -0.125), mostaza, Vector3(-3, 0, 0))
	_t("torso", [[0.47, 0.12, 0.12], [0.53, 0.135, 0.135], [0.59, 0.1, 0.1]], mostaza, 9)
	_t("torso", [[-0.2, 0.05, 0.016], [0.0, 0.038, 0.018]], mostaza, 6, Vector3(0.07, 0.5, -0.135), Vector3(4, 0, 8))
	_t("cabeza", [[0.0, 0.06, 0.075, -0.015], [0.07, 0.092, 0.1, -0.008], [0.18, 0.1, 0.108], [0.25, 0.07, 0.08]], PIEL.lightened(0.15))
	_t("cabeza", [[0.02, 0.11, 0.1, 0.04], [0.14, 0.128, 0.12, 0.028], [0.24, 0.112, 0.118, 0.015], [0.3, 0.045, 0.06, 0.03]], tapado.darkened(0.18))
	_t("cabeza", [[0.17, 0.106, 0.06, -0.062], [0.235, 0.085, 0.06, -0.045]], Color(0.92, 0.9, 0.95))
	for k in 5:
		_t("cabeza", [[-0.07, 0.018, 0.018], [-0.035, 0.034, 0.03], [0.0, 0.02, 0.02]], Color(0.92, 0.9, 0.95), 6, Vector3(0.105, 0.03 - 0.062 * k, -0.075))
	_ojos(0.12, -0.105, 0.038, 0.026, Color(0.5, 0.45, 0.55), 12)
	_c("cabeza", Vector3(0.018, 0.034, 0.025), Vector3(0, 0.085, -0.11), PIEL.lightened(0.08))
	_c("cabeza", Vector3(0.04, 0.008, 0.012), Vector3(0, 0.045, -0.098), Color(0.6, 0.25, 0.3))
	puntos.append([_marca(0.13), 0.13])

func _marca(y: float) -> Node3D:
	var n := Node3D.new()
	n.position.y = y
	j.cabeza.add_child(n)
	return n

# --- Una sola malla con esqueleto: el personaje entero en una orden de dibujo ---
var esqueleto: Skeleton3D
var malla: MeshInstance3D
var _huesos: Array[Node3D] = []

func hornear() -> void:
	esqueleto = Skeleton3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var piel_malla := Skin.new()
	for nombre in j:
		var nudo: Node3D = j[nombre]
		var piezas := nudo.get_children().filter(func(h): return h is MeshInstance3D)
		if piezas.is_empty():
			continue
		var hueso := _huesos.size()
		esqueleto.add_bone(nombre)
		piel_malla.add_bind(hueso, Transform3D.IDENTITY)
		_huesos.append(nudo)
		for p in piezas:
			Modelo.sumar(st, p, p.transform, hueso)
			p.free()
	malla = MeshInstance3D.new()
	malla.mesh = st.commit()
	malla.skin = piel_malla
	malla.material_override = Modelo.material_unido()
	malla.custom_aabb = AABB(Vector3(-1.6, -0.6, -1.6), Vector3(3.2, 3.4, 3.2))
	add_child(esqueleto)
	esqueleto.add_child(malla)
	malla.skeleton = NodePath("..")

# Copia las articulaciones al esqueleto. Llamar después de posar.
func copiar_huesos() -> void:
	var inv := global_transform.affine_inverse()
	for i in _huesos.size():
		var t := inv * _huesos[i].global_transform
		esqueleto.set_bone_pose_position(i, t.origin)
		esqueleto.set_bone_pose_rotation(i, t.basis.get_rotation_quaternion())

var _chaleco: MeshInstance3D
static var _malla_chaleco: Mesh
var _casco: MeshInstance3D # viene con el chaleco
static var _malla_casco: Mesh

func poner_chaleco(si: bool) -> void:
	if si and _chaleco == null:
		if _malla_chaleco == null:
			var n := Node3D.new()
			for t in [[[[0.1, 0.235, 0.19], [0.3, 0.31, 0.215], [0.46, 0.325, 0.205], [0.53, 0.2, 0.15]], Modelo.CHALECO, 10], [[[0.14, 0.26, 0.212], [0.19, 0.28, 0.218]], Modelo.CHALECO.darkened(0.4), 10]]:
				Modelo.poner(n, Modelo.torno(t[0], t[2]), Vector3.ZERO, t[1])
			for s in [-1.0, 1.0]:
				Modelo.caja(n, Vector3(0.12, 0.11, 0.05), Vector3(0.09 * s, 0.24, -0.215), Modelo.CHALECO.darkened(0.3))
			Modelo.caja(n, Vector3(0.24, 0.06, 0.02), Vector3(0, 0.39, -0.22), Color(0.95, 0.85, 0.3))
			_malla_chaleco = Rompibles._fundir(n)
		_chaleco = MeshInstance3D.new()
		_chaleco.mesh = _malla_chaleco
		_chaleco.material_override = Util.material_unido()
		j.torso.add_child(_chaleco)
		if _malla_casco == null:
			var c := Node3D.new()
			var tono := Modelo.CHALECO.darkened(0.12)
			Modelo.poner(c, Modelo.torno([[0.17, 0.215, 0.225], [0.22, 0.225, 0.235], [0.33, 0.2, 0.21], [0.41, 0.12, 0.13], [0.435, 0.02, 0.02]], 10), Vector3.ZERO, tono)
			Modelo.poner(c, Modelo.torno([[0.165, 0.235, 0.255], [0.195, 0.235, 0.255]], 10), Vector3.ZERO, tono.darkened(0.35))
			for s in [-1.0, 1.0]:
				Modelo.caja(c, Vector3(0.05, 0.17, 0.15), Vector3(0.205 * s, 0.12, 0.02), tono.darkened(0.2))
			Modelo.caja(c, Vector3(0.1, 0.05, 0.02), Vector3(0, 0.27, -0.228), Color(0.95, 0.85, 0.3))
			_malla_casco = Rompibles._fundir(c)
		_casco = MeshInstance3D.new()
		_casco.mesh = _malla_casco
		_casco.material_override = Util.material_unido()
		j.cabeza.add_child(_casco)
	if _chaleco:
		_chaleco.visible = si
		_casco.visible = si

# Cambia lo que lleva en la mano, usando modelos ya unidos.
func llevar(tipo: String) -> void:
	if arma:
		arma.free()
		arma = null
	if tipo == "":
		return
	arma = Modelo.arma_unida(tipo)
	if tipo in ["bate", "espada", "hacha"]:
		j.mano_d.add_child(arma)
		arma.position.y = -0.06
		arma.scale = Vector3.ONE * 1.3 # más grande, para que se note desde atrás
	else:
		j.torso.add_child(arma)

# --- Pose ---

func posar(p: Dictionary) -> void:
	for n in j:
		if n.begins_with("mano") or n.begins_with("pie_"):
			continue
		var g: Vector3 = p.get(n, Vector3.ZERO)
		j[n].basis = Basis.from_euler(g * (PI / 180.0))
	j.cadera.position.y = pierna_total() * p.get("alto", 1.0) + p.get("subir", 0.0)
	# Pies planos al apoyar
	for l in ["i", "d"]:
		var x: float = p.get("pierna_" + l, Vector3.ZERO).x + p.get("rodilla_" + l, Vector3.ZERO).x + p.get("cadera", Vector3.ZERO).x
		j["pie_" + l].rotation_degrees.x = clampf(-x, -35, 50) * p.get("pie_plano", 1.0)

# Apoya el punto más bajo en el piso (pegar) o solo evita que se hunda.
func apoyar(pegar: bool) -> void:
	var bajo := INF
	for q in puntos:
		bajo = minf(bajo, (q[0].global_position.y - global_position.y) / scale.y - q[1])
	if pegar or bajo < 0.0:
		j.cadera.position.y -= bajo

# Lleva una mano a un punto del mundo; el codo se abre hacia "codo".
func alcanzar(l: String, meta: Vector3, codo: Vector3) -> void:
	var hombro: Node3D = j["brazo_" + l]
	var padre: Node3D = hombro.get_parent()
	var inv := padre.global_basis.orthonormalized().inverse()
	var d := inv * (meta - hombro.global_position) / scale.y
	var largo := clampf(d.length(), 0.05, m.brazo + m.ante - 0.002)
	var t := d.normalized()
	var p := inv * codo
	p = (p - t * p.dot(t)).normalized()
	var a := acos(clampf((m.brazo * m.brazo + largo * largo - m.ante * m.ante) / (2 * m.brazo * largo), -1, 1))
	var u := t * cos(a) + p * sin(a)
	var b := (t - u * t.dot(u)).normalized()
	hombro.basis = Basis((-u).cross(-b), -u, -b)
	var e := acos(clampf((m.brazo * m.brazo + m.ante * m.ante - largo * largo) / (2 * m.brazo * m.ante), -1, 1))
	j["codo_" + l].basis = Basis(Vector3.RIGHT, PI - e)

func empunar(tipo: String) -> void:
	if arma:
		arma.queue_free()
	arma = Modelo.arma(tipo, _b * 0.6)
	if tipo in ["bate", "espada", "hacha"]:
		j.mano_d.add_child(arma)
		arma.position.y = -0.06
	else:
		j.torso.add_child(arma)

# Arma larga o pistola sostenida con las dos manos, apuntando al frente.
func apuntar(pos: Vector3, apoyo: Vector3, rot := Vector3.ZERO) -> void:
	arma.position = pos
	arma.rotation = rot
	var g := global_basis
	alcanzar("d", arma.global_transform * Vector3(0, -0.02, 0.07), g * Vector3(0.7, -1, 0.2))
	alcanzar("i", arma.global_transform * apoyo, g * Vector3(-0.5, -1, 0.1))
