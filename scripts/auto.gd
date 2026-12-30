class_name Auto
extends CharacterBody3D
# Auto arcade: un solo cuerpo, sin simular ruedas ni suspensión.
const VEL_MAX := 24.0
const ACELERACION := 17.0
const VIDA_MAX := 300
const VUELVE := 10.0
var partida: Partida
var conductor: Peleador = null
var acelerar := 0.0
var doblar := 0.0
var freno := false
var rapidez := 0.0
var vida := VIDA_MAX
var _vuelve := 0.0
var _humo := 0.0
var _forma: CollisionShape3D
var rumbo := 0.0
var _ruedas: Array[Node3D] = []
var _espera_golpe := {}

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.4
	floor_max_angle = deg_to_rad(50)
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(1.9, 1.1, 3.9)
	forma.shape = caja
	forma.position.y = 0.85
	add_child(forma)
	_forma = forma
	var pintura := Color(0.75, 0.2, 0.16)
	Util.caja(self, Vector3(1.9, 0.55, 4.0), Vector3(0, 0.72, 0), pintura)
	Util.caja(self, Vector3(1.6, 0.55, 1.9), Vector3(0, 1.25, 0.25), Color(0.14, 0.18, 0.24))
	Util.caja(self, Vector3(1.64, 0.08, 1.8), Vector3(0, 1.55, 0.25), pintura)
	for x in [-0.65, 0.65]:
		Util.caja(self, Vector3(0.35, 0.18, 0.06), Vector3(x, 0.8, -2.02), Color(1, 0.95, 0.7), true)
		Util.caja(self, Vector3(0.35, 0.18, 0.06), Vector3(x, 0.8, 2.02), Color(0.9, 0.1, 0.1), true)
	Util.unir(self)
	for x in [-0.95, 0.95]:
		for z in [-1.25, 1.25]:
			_ruedas.append(Util.caja(self, Vector3(0.28, 0.62, 0.62), Vector3(x, 0.34, z), Color(0.08, 0.08, 0.09)))
	Util.sombra(self, Vector2(3.2, 5.4)).position.y = 0.04

func sano() -> bool:
	return vida > 0

func reponer() -> void:
	vida = VIDA_MAX if partida.mapa.con_auto else 0
	_vuelve = 0.0 if partida.mapa.con_auto else INF
	global_position = partida.mapa.lugar_auto
	velocity = Vector3.ZERO
	rapidez = 0.0
	rumbo = 0.0
	mostrar()

func mostrar() -> void:
	visible = sano()
	_forma.disabled = not sano()

func danar(cantidad: int, autor: Peleador) -> void:
	if partida.red.es_cliente() or not sano():
		return
	vida = maxi(0, vida - cantidad)
	if vida > 0:
		return
	var adentro := conductor
	if adentro:
		bajar()
	_vuelve = VUELVE
	mostrar()
	partida.explotar(global_position + Vector3.UP, 6.0, 85, autor)

func subir(p: Peleador) -> void:
	conductor = p
	p.auto = self
	p.activar(false)
	add_collision_exception_with(p)

func bajar() -> void:
	var p := conductor
	conductor = null
	acelerar = 0.0
	doblar = 0.0
	p.auto = null
	p.velocity = Vector3.ZERO
	# Primer costado libre; si no hay ninguno, sale por el techo.
	var lugar := global_position + Vector3.UP * 1.8
	var forma := SphereShape3D.new()
	forma.radius = 0.4
	for local in [Vector3(-1.7, 0.2, 0), Vector3(1.7, 0.2, 0), Vector3(0, 0.2, 3.0), Vector3(0, 0.2, -3.0)]:
		var pos: Vector3 = global_transform * local
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = forma
		q.transform.origin = pos + Vector3.UP * 0.9
		q.collision_mask = 1
		if get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
			lugar = pos
			break
	p.global_position = lugar
	p.activar(true)

func _physics_process(delta: float) -> void:
	if not sano():
		_vuelve -= delta
		if _vuelve <= 0.0:
			reponer()
		return
	if acelerar != 0.0:
		rapidez = move_toward(rapidez, acelerar * (VEL_MAX if acelerar > 0.0 else 9.0), ACELERACION * (2.0 if acelerar * rapidez < 0.0 else 1.0) * delta)
	else:
		rapidez = move_toward(rapidez, 0.0, 7.0 * delta)
	if freno:
		rapidez = move_toward(rapidez, 0.0, 26.0 * delta)
	var agarre := clampf(absf(rapidez) / 6.0, 0.0, 1.0) * signf(rapidez)
	rumbo -= doblar * agarre * (2.9 if freno else 1.9) * delta
	var normal := get_floor_normal() if is_on_floor() else Vector3.UP
	var frente := Basis(Vector3.UP, rumbo) * Vector3.FORWARD
	frente = (frente - normal * frente.dot(normal)).normalized()
	basis = basis.orthonormalized().slerp(Basis.looking_at(frente, normal), minf(1.0, 14.0 * delta))
	var caida := velocity.y - 24.0 * delta
	velocity = frente * rapidez
	if not is_on_floor():
		velocity.y = caida
	else:
		velocity.y -= 2.0
	var antes := rapidez
	move_and_slide()
	for i in get_slide_collision_count():
		var z := get_slide_collision(i).get_collider() as Pieza
		if z and absf(antes) > 5.0 and not z.roto:
			var c := get_slide_collision(i)
			if absf(c.get_normal().y) < 0.5 and (z.tipo != Pieza.T.LADRILLO or absf(antes) > 16.0):
				partida.rompibles.golpear(z, absf(antes) * 9.0, "auto", c.get_position(), c.get_normal(), frente * signf(antes), conductor)
				if z.roto: # lo que se rompe casi no lo frena
					rapidez = antes * 0.85
					continue
		var n := get_slide_collision(i).get_normal()
		if absf(n.y) < 0.5 and frente.dot(n) * signf(rapidez) < -0.5:
			rapidez *= 0.35
			break
	if global_position.y < -10.0:
		global_position = partida.mapa.lugar_auto
		rapidez = 0.0
	if conductor:
		conductor.global_position = global_position
	_atropellar(delta)

func _atropellar(delta: float) -> void:
	for p in partida.peleadores:
		_espera_golpe[p] = _espera_golpe.get(p, 0.0) - delta
		if p == conductor or not p.vivo() or p.auto or absf(rapidez) < 6.0 or _espera_golpe[p] > 0.0:
			continue
		var l := to_local(p.global_position)
		if absf(l.x) < 1.4 and absf(l.z) < 2.6 and l.y > -0.8 and l.y < 1.3:
			_espera_golpe[p] = 0.6
			var lanza := velocity * 0.6 + Vector3.UP * 6.0
			if p.danar(int(absf(rapidez) * 7.0), lanza, conductor, "auto"):
				partida.golpe(p.pecho(), true)
				if p.vivo():
					p.derribar(lanza)

func _process(delta: float) -> void:
	_humo -= delta
	if sano() and vida < VIDA_MAX * 0.45 and _humo <= 0.0:
		_humo = 0.1 if vida < VIDA_MAX * 0.2 else 0.25
		partida.efectos.humo(global_transform * Vector3(0, 1.1, -1.6))
	for r in _ruedas:
		r.rotation.x -= rapidez * delta / 0.31
