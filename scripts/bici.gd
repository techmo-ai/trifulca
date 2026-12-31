class_name Bici
extends Auto
# Bicicleta: no tiene vida ni protege. Se puede saltar, hacer willy (Ctrl) y disparar para cualquier lado.
# Entran tres: el que pedalea, uno en el manubrio y otro sentado en los hombros del que pedalea.
var HOMBROS := 1 # asiento, o -1 si no hay
const VEL_BICI := 14.0
const SALTO_BICI := 9.6 # casi 2 metros
var veloz_bici := VEL_BICI
var fuerza_bici := 9.0
var manos := Vector3(0.26, 1.06, -0.2)
var willy := 0.0
var fase := 0.0
var _quiere_willy := false
var _salta := false
var _inclina := 0.0

func _armar() -> void:
	clase = Clase.BICI
	nombre = "bici"
	cerrado = false
	asientos = [[Vector3(0, 1.13, -0.34), 0.0, "manubrio"], [Vector3(0, 1.8, 0.2), 0.0, "hombros"]]
	VIDA_MAX = 1
	masa = 0.15
	collision_layer = 0 # las balas le pegan a la persona, no a la bici
	_forma.shape.size = Vector3(0.5, 1.0, 1.5)
	_forma.position.y = 0.51
	ruedas = [Vector3(0, 0.35, -0.55), Vector3(0, 0.35, 0.55)]
	vida_rueda = [VIDA_RUEDA, VIDA_RUEDA]
	tam_rueda = Vector3(0.05, 0.35, 0.35)
	_poner_chasis("bici")
	_chasis.visibility_range_end = 90.0
	_sombra = Util.sombra(self, Vector2(0.9, 2.0))
	_sombra.position.y = 0.04

func tope_veloz() -> float:
	return veloz_bici * (1.0 if flota else minf(partida.mapa.veloz, 1.2))

func danar(_cantidad: int, _autor: Peleador) -> void:
	pass

func ordenes(p: Peleador) -> void:
	super(p)
	freno = false
	_quiere_willy = p.agachar
	_salta = _salta or p.saltar

func bajar(p: Peleador = null) -> void:
	if p == null:
		p = conductor
	_dejar(p)
	_quiere_willy = false
	p.global_position = global_position + Vector3.UP * 0.1
	p.velocity = velocity
	p._pico = p.global_position.y

func _andar(delta: float) -> void:
	var piso := en_agua() if flota else is_on_floor()
	if acelerar != 0.0:
		rapidez = move_toward(rapidez, acelerar * (veloz_bici * minf(partida.mapa.veloz, 1.2) * _cuesta() if acelerar > 0.0 else 4.0), fuerza_bici * (1.0 if acelerar * rapidez >= 0.0 else 2.0) * delta)
	else:
		rapidez = move_toward(rapidez, 0.0, (4.0 if conductor else 12.0) * delta)
	willy = move_toward(willy, 0.62 if _quiere_willy and absf(rapidez) > 2.5 else 0.0, 2.4 * delta)
	rumbo -= doblar * clampf(absf(rapidez) / 3.0, 0.0, 1.0) * signf(rapidez) * (2.6 if piso else 1.2) * (1.0 - willy * 0.6) * delta
	if _salta and piso and conductor:
		_alza = SALTO_BICI
	_salta = false
	_avanzar(delta, 12.0)
	_atropellar(delta, 6.0, 0.9)

# Solo se cae si va a fondo y de lleno contra algo. Rozando o más despacio, frena y sigue arriba.
func _chocar(fuerza: float, n: Vector3) -> void:
	if conductor == null or fuerza < veloz_bici * 0.86 or absf(basis.z.dot(n)) < 0.8:
		return
	partida.golpe(global_position + Vector3.UP * 0.7, true)
	var sale := (n * 2.5 - basis.z * 1.5) + Vector3.UP * 4.0
	var todos := ocupantes()
	vaciar()
	for i in todos.size(): # cada uno para un lado
		var p := todos[i]
		p.danar(roundi((fuerza - 5.0) * 2.2), Vector3.ZERO, null, "caida")
		if p.vivo():
			p.imponer(Peleador.E.CAIDO, sale + basis.x * [0.0, 2.2, -2.2][(todos.size() - 1 - i) % 3])

func _hundirse() -> void:
	vaciar() # la bici vuelve sola; a la gente la alcanza el agua
	reponer()

func postura() -> Dictionary:
	return preload("res://scripts/animaciones.gd").pedalear(fase)

func dibujo() -> Transform3D:
	return global_transform * Transform3D(Basis(Vector3.BACK, _inclina) * Basis(Vector3.RIGHT, willy), Vector3(0, sin(willy) * 0.52, 0))

func marcas() -> int:
	return roundi(willy * 100.0)

func poner_marcas(m: int) -> void:
	willy = lerpf(willy, m / 100.0, 0.5)

func _process(delta: float) -> void:
	super(delta)
	_inclina = lerpf(_inclina, -doblar * clampf(rapidez / veloz_bici, 0.0, 1.0) * 0.3, minf(1.0, 8.0 * delta))
	fase = fmod(fase + rapidez * delta * 1.1, TAU)
	_chasis.global_transform = dibujo()
