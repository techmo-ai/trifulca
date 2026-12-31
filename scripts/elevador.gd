class_name Elevador
extends Auto
# Plataforma que va y viene sola: elevador o balsa, según "viaje". Es un vehículo sin volante: así el que va parado arriba se mueve con ella también online.
var viaje := Vector3.UP * 5.0 # hasta dónde llega desde su lugar
var _k := 0.0 # metros recorridos
const ESPERA := 2.2
var _sube := 1.0
var _quieta := ESPERA

func _armar() -> void:
	nombre = "elevador"
	cerrado = false
	asientos = []
	ruedas = []
	vida_rueda = []
	_forma.shape.size = Vector3(2.9, 0.3, 2.9)
	_forma.position.y = 0.17
	var n := Node3D.new()
	Modelo.caja(n, Vector3(2.9, 0.26, 2.9), Vector3(0, 0.17, 0), Color(0.85, 0.7, 0.18))
	for s in [-1.0, 1.0]:
		Modelo.caja(n, Vector3(2.92, 0.12, 0.3), Vector3(0, 0.25, 1.25 * s), Color(0.18, 0.18, 0.2))
	_chasis = MeshInstance3D.new()
	_chasis.name = "Chasis"
	_chasis.mesh = Rompibles._fundir(n)
	_chasis.material_override = Util.material_unido()
	add_child(_chasis)
	_sombra = Util.sombra(self, Vector2(3.0, 3.0))

func lugar_para(_p: Peleador) -> int:
	return -1

func danar(_cantidad: int, _autor: Peleador) -> void:
	pass

func impulso(_v: Vector3, _donde: Vector3) -> void:
	pass

func reponer() -> void:
	super()
	_sube = 1.0
	_k = 0.0
	_quieta = ESPERA

func _physics_process(delta: float) -> void:
	velocity = Vector3.ZERO
	_quieta -= delta
	if _quieta > 0.0:
		return
	if _sube < 0.0 and viaje.y > 0.0: # con alguien abajo, espera
		for p in partida.peleadores:
			var l := p.global_position - global_position
			if p.vivo() and absf(l.x) < 1.8 and absf(l.z) < 1.8 and l.y < 0.0 and l.y > -p.alto() - 0.15:
				return
	_k = clampf(_k + _sube * 2.6 * delta, 0.0, viaje.length())
	global_position = lugar + viaje.normalized() * _k
	if (_sube < 0.0 and _k <= 0.0) or (_sube > 0.0 and _k >= viaje.length()):
		_sube = -_sube
		_quieta = ESPERA
		partida.sonar("metal", global_position)
