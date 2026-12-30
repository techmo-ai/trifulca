class_name Bici
extends Auto
# Bicicleta: no tiene vida ni protege. Se puede saltar, hacer willy (Ctrl) y disparar para todos lados apuntando.
const VEL_BICI := 14.0
const SALTO_BICI := 5.6
var willy := 0.0
var fase := 0.0
var _quiere_willy := false
var _salta := false
var _inclina := 0.0

func _armar() -> void:
	clase = Clase.BICI
	nombre = "bici"
	cerrado = false
	VIDA_MAX = 1
	collision_layer = 0 # las balas le pegan a la persona, no a la bici
	_forma.shape.size = Vector3(0.5, 1.0, 1.5)
	_forma.position.y = 0.51
	ruedas = [Vector3(0, 0.35, -0.55), Vector3(0, 0.35, 0.55)]
	vida_rueda = [VIDA_RUEDA, VIDA_RUEDA]
	tam_rueda = Vector3(0.05, 0.35, 0.35)
	var m := Chapa.malla("bici")
	m.name = "Cuadro"
	add_child(m)
	_sombra = Util.sombra(self, Vector2(0.9, 2.0))
	_sombra.position.y = 0.04

func danar(_cantidad: int, _autor: Peleador) -> void:
	pass

func ordenes(p: Peleador) -> void:
	super(p)
	freno = false
	_quiere_willy = p.agachar
	_salta = _salta or p.saltar

func bajar() -> void:
	var p := conductor
	conductor = null
	acelerar = 0.0
	doblar = 0.0
	_quiere_willy = false
	p.auto = null
	p.global_position = global_position + Vector3.UP * 0.1
	p.velocity = velocity
	p._pico = p.global_position.y

func _andar(delta: float) -> void:
	var piso := is_on_floor()
	if acelerar != 0.0:
		rapidez = move_toward(rapidez, acelerar * (VEL_BICI if acelerar > 0.0 else 4.0), (9.0 if acelerar * rapidez >= 0.0 else 18.0) * delta)
	else:
		rapidez = move_toward(rapidez, 0.0, (4.0 if conductor else 12.0) * delta)
	willy = move_toward(willy, 0.62 if _quiere_willy and absf(rapidez) > 2.5 else 0.0, 2.4 * delta)
	rumbo -= doblar * clampf(absf(rapidez) / 3.0, 0.0, 1.0) * signf(rapidez) * (2.6 if piso else 1.2) * (1.0 - willy * 0.6) * delta
	if _salta and piso and conductor:
		velocity.y = SALTO_BICI
		floor_snap_length = 0.0
	_salta = false
	_avanzar(delta, 12.0)
	if velocity.y < 0.5:
		floor_snap_length = 0.4
	_atropellar(delta, 6.0, 0.9)

func _avanzar(delta: float, e: float) -> Vector3:
	if velocity.y > 2.0 and floor_snap_length == 0.0 and is_on_floor(): # despega
		var frente := Basis(Vector3.UP, rumbo) * Vector3.FORWARD
		velocity = frente * rapidez + Vector3.UP * velocity.y
		move_and_slide()
		return frente
	return super(delta, e)

# Según la velocidad, el choque lo tira y le duele un poco.
func _chocar(fuerza: float, n: Vector3) -> void:
	var p := conductor
	if fuerza < 6.5 or p == null:
		return
	partida.golpe(global_position + Vector3.UP * 0.7, true)
	bajar()
	var sale := (n * 2.5 - basis.z * 1.5) + Vector3.UP * 4.0
	p.danar(roundi((fuerza - 5.0) * 2.2), Vector3.ZERO, null, "caida")
	if p.vivo():
		p.imponer(Peleador.E.CAIDO, sale)

func _hundirse() -> void:
	if conductor: # la bici vuelve sola; a la persona la alcanza el agua
		bajar()
	reponer()

func dibujo() -> Transform3D:
	return global_transform * Transform3D(Basis(Vector3.BACK, _inclina) * Basis(Vector3.RIGHT, willy), Vector3(0, sin(willy) * 0.52, 0))

func marcas() -> int:
	return roundi(willy * 100.0)

func poner_marcas(m: int) -> void:
	willy = lerpf(willy, m / 100.0, 0.5)

func _process(delta: float) -> void:
	super(delta)
	_inclina = lerpf(_inclina, -doblar * clampf(rapidez / VEL_BICI, 0.0, 1.0) * 0.3, minf(1.0, 8.0 * delta))
	fase = fmod(fase + rapidez * delta * 1.1, TAU)
	(get_node("Cuadro") as Node3D).global_transform = dibujo()
