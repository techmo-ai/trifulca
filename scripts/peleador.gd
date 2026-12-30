class_name Peleador
extends CharacterBody3D
# Personaje. Jugador, bot o (más adelante) red solo rellenan las "órdenes".
const VIDA_MAX := 100
const CAMINAR := 6.0
const CORRER := 9.5
const SALTO := 8.5
const GRAVEDAD := 24.0
const ESPERA_REAPARECER := 2.0
const PROTECCION := 1.0

var partida: Partida
var nombre := ""
var color := Color.WHITE
# Órdenes
var mover := Vector2.ZERO # x = derecha, y = adelante
var correr := false
var saltar := false
var rodar := false
var atacar := false
var apuntar := false
var freno := false
var pide_recargar := false
var pide_auto := false
var giro := 0.0
var inclinacion := 0.0
var punto_mira := Vector3.ZERO
# Estado
var externo := false # lo mueve la red, no su propio _physics_process
var vida := VIDA_MAX
var bajas := 0
var muertes := 0
var arma := 2
var balas: Array[int] = []
var recargando := 0.0
var espera_ataque := 0.0
var reaparece := 0.0
var proteccion := 0.0
var rodando := 0.0
var espera_rodar := 0.0
var auto: Auto = null
var _empuje := Vector3.ZERO
var _dir_rodar := Vector3.ZERO
var _paso := 0.0
var _golpe := 0.0
var _forma: CollisionShape3D
var _cuerpo: Node3D
var _brazos: Array[Node3D] = []
var _piernas: Array[Node3D] = []
var _armas: Array[Node3D] = []
var _sombra: MeshInstance3D

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	_forma = CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.38
	capsula.height = 1.8
	_forma.shape = capsula
	_forma.position.y = 0.9
	add_child(_forma)
	for a in Armas.LISTA:
		balas.append(a.get("cargador", 0))
	_armar_cuerpo()

func _armar_cuerpo() -> void:
	var piel := Color(0.85, 0.62, 0.46)
	var pantalon := Color(0.18, 0.2, 0.28)
	_cuerpo = Node3D.new()
	add_child(_cuerpo)
	Util.caja(_cuerpo, Vector3(0.56, 0.66, 0.32), Vector3(0, 1.1, 0), color)
	Util.caja(_cuerpo, Vector3(0.34, 0.34, 0.34), Vector3(0, 1.62, 0), piel)
	Util.caja(_cuerpo, Vector3(0.38, 0.1, 0.4), Vector3(0, 1.74, -0.02), color.darkened(0.45))
	Util.unir(_cuerpo)
	for lado in [-1, 1]:
		var pierna := Node3D.new()
		pierna.position = Vector3(0.15 * lado, 0.78, 0)
		Util.caja(pierna, Vector3(0.22, 0.78, 0.26), Vector3(0, -0.39, 0), pantalon)
		_cuerpo.add_child(pierna)
		_piernas.append(pierna)
		var brazo := Node3D.new()
		brazo.position = Vector3(0.37 * lado, 1.38, 0)
		Util.caja(brazo, Vector3(0.18, 0.62, 0.2), Vector3(0, -0.28, 0), color.lightened(0.12))
		_cuerpo.add_child(brazo)
		_brazos.append(brazo)
	var largos: Array[Vector3] = [Vector3.ZERO, Vector3(0.08, 0.95, 0.08), Vector3(0.08, 0.3, 0.16), Vector3(0.1, 0.5, 0.2), Vector3(0.1, 0.95, 0.16)]
	for t in largos:
		var n := Node3D.new()
		n.position = Vector3(0, -0.56, 0)
		if t != Vector3.ZERO:
			Util.caja(n, t, Vector3(0, -t.y * 0.4, 0), Color(0.6, 0.42, 0.25) if _armas.size() == 1 else Color(0.12, 0.12, 0.14))
		n.visible = _armas.size() == arma
		_brazos[1].add_child(n)
		_armas.append(n)
	_sombra = Util.sombra(self, Vector2(1.3, 1.3))
	_sombra.top_level = true

func vivo() -> bool:
	return vida > 0

func pecho() -> Vector3:
	return global_position + Vector3(0, 1.2, 0)

func elegir_arma(n: int) -> void:
	if n == arma or n < 0 or n >= Armas.LISTA.size():
		return
	arma = n
	recargando = 0.0
	espera_ataque = 0.15
	for i in _armas.size():
		_armas[i].visible = i == n

func recargar() -> void:
	var a := Armas.LISTA[arma]
	if not a.melee and recargando <= 0.0 and balas[arma] < a.cargador:
		recargando = a.recarga

func aparecer(pos: Vector3) -> void:
	if auto:
		auto.bajar()
	global_position = pos
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	vida = VIDA_MAX
	proteccion = PROTECCION
	recargando = 0.0
	rodando = 0.0
	llenar_balas()
	activar(true)

func llenar_balas() -> void:
	for i in balas.size():
		balas[i] = Armas.LISTA[i].get("cargador", 0)

func soltar_ordenes() -> void:
	mover = Vector2.ZERO
	correr = false
	atacar = false
	apuntar = false
	freno = false
	_soltar_toques()

func _soltar_toques() -> void:
	saltar = false
	rodar = false
	pide_recargar = false
	pide_auto = false

func animar_golpe() -> void:
	_golpe = 1.0

func activar(si: bool) -> void:
	visible = si
	_sombra.visible = si
	_forma.disabled = not si

func danar(cantidad: int, empuje: Vector3, autor: Peleador) -> void:
	if partida.red.es_cliente() or not vivo() or proteccion > 0.0 or rodando > 0.12:
		return
	vida -= cantidad
	_empuje += empuje
	if vida <= 0:
		vida = 0
		muertes += 1
		reaparece = ESPERA_REAPARECER
		if auto:
			auto.bajar()
		activar(false)
		partida.anotar_baja(autor, self)

func _physics_process(delta: float) -> void:
	if not externo:
		paso(delta)

# Un tic de simulación con las órdenes actuales.
func paso(delta: float) -> void:
	_simular(delta)
	_soltar_toques()

func _simular(delta: float) -> void:
	espera_ataque -= delta
	proteccion -= delta
	espera_rodar -= delta
	if not vivo():
		reaparece -= delta
		if reaparece <= 0.0 and not partida.red.es_cliente() and not partida.terminada:
			aparecer(partida.mejor_aparicion(self))
		return
	if pide_auto:
		partida.usar_auto(self)
	if auto:
		if not partida.red.es_cliente():
			auto.acelerar = clampf(mover.y, -1, 1)
			auto.doblar = clampf(mover.x, -1, 1)
			auto.freno = freno
		return
	if pide_recargar:
		recargar()
	if recargando > 0.0:
		recargando -= delta
		if recargando <= 0.0:
			balas[arma] = Armas.LISTA[arma].cargador
	var base := Basis(Vector3.UP, giro)
	var dir := base * Vector3(mover.x, 0, -mover.y)
	if dir.length() > 1.0:
		dir = dir.normalized()
	if rodar and rodando <= 0.0 and espera_rodar <= 0.0 and is_on_floor():
		rodando = 0.4
		espera_rodar = 0.9
		_dir_rodar = dir.normalized() if dir.length() > 0.1 else base * Vector3.FORWARD
	var rapidez := CORRER if correr and not apuntar else CAMINAR
	var meta := dir * rapidez
	if rodando > 0.0:
		rodando -= delta
		meta = _dir_rodar * 12.0
	var plano := Vector3(velocity.x, 0, velocity.z).move_toward(meta, (70.0 if is_on_floor() else 28.0) * delta)
	if _empuje != Vector3.ZERO:
		plano += Vector3(_empuje.x, 0, _empuje.z)
		velocity.y += _empuje.y
		_empuje = Vector3.ZERO
	velocity.x = plano.x
	velocity.z = plano.z
	velocity.y -= GRAVEDAD * delta
	if saltar and is_on_floor():
		velocity.y = SALTO
	move_and_slide()
	if global_position.y < -10.0:
		danar(999, Vector3.ZERO, null)
		return
	if atacar and espera_ataque <= 0.0 and recargando <= 0.0 and rodando <= 0.0:
		_atacar()

func _atacar() -> void:
	var a := Armas.LISTA[arma]
	var espacio := get_world_3d().direct_space_state
	if a.melee:
		espera_ataque = a.cadencia
		animar_golpe()
		partida.sonidos.en(a.sonido, pecho())
		var impacto := Vector3.ZERO # cero = no le dio a nadie
		var frente := Basis(Vector3.UP, giro) * Vector3.FORWARD
		for otro in partida.peleadores:
			if otro == self or not otro.vivo() or otro.auto:
				continue
			var d := otro.global_position - global_position
			if d.length() < a.alcance and frente.dot(d.normalized()) > 0.35:
				var q := PhysicsRayQueryParameters3D.create(pecho(), otro.pecho(), 1)
				if espacio.intersect_ray(q).is_empty():
					otro.danar(a.dano, frente * a.empuje + Vector3.UP * 2.0, self)
					impacto = otro.pecho()
					partida.efectos.golpe(impacto)
		if impacto != Vector3.ZERO:
			partida.sonidos.en("golpe", impacto)
		partida.red.difundir_ataque(self, Vector3.ZERO, impacto, true)
		return
	if balas[arma] <= 0:
		recargar()
		return
	balas[arma] -= 1
	espera_ataque = a.cadencia
	var origen := pecho() + Basis(Vector3.UP, giro) * Vector3(0.35, 0.1, -0.45)
	var hacia := (punto_mira - pecho()).normalized()
	var disp: float = a.dispersion * (0.5 if apuntar else 1.4)
	hacia = (hacia + Vector3(randfn(0, disp), randfn(0, disp), randfn(0, disp))).normalized()
	# El rayo nace en el pecho para no disparar a través de paredes pegadas al arma.
	var q := PhysicsRayQueryParameters3D.create(pecho(), pecho() + hacia * a.alcance, 1 | 2 | 4, [get_rid()])
	var r := espacio.intersect_ray(q)
	var fin: Vector3 = r.position if r else q.to
	partida.efectos.disparo(origen, fin)
	partida.sonidos.en(a.sonido, origen)
	partida.red.difundir_ataque(self, origen, fin, false)
	if r:
		var victima: Peleador = null
		if r.collider is Peleador:
			victima = r.collider
		elif r.collider is Auto:
			victima = r.collider.conductor
		if victima:
			victima.danar(a.dano, hacia * a.empuje, self)

func _process(delta: float) -> void:
	if not visible:
		return
	_cuerpo.rotation.y = giro
	var v := Vector2(velocity.x, velocity.z).length()
	_paso += v * delta * 1.5
	var osc := sin(_paso) * clampf(v / CORRER, 0, 1) * 0.9
	_piernas[0].rotation.x = osc
	_piernas[1].rotation.x = -osc
	_golpe = move_toward(_golpe, 0.0, delta * 5.0)
	_brazos[0].rotation.x = -osc * 0.8
	if Armas.LISTA[arma].melee:
		_brazos[1].rotation.x = osc * 0.8 + _golpe * 2.0
	else:
		_brazos[1].rotation.x = PI / 2.0 + inclinacion if recargando <= 0.0 else 0.7
	if rodando > 0.0:
		_cuerpo.rotation.x = -(1.0 - rodando / 0.4) * TAU
		_cuerpo.position = Vector3(0, 0.6, 0) - Basis.from_euler(_cuerpo.rotation) * Vector3(0, 0.6, 0)
	else:
		_cuerpo.rotation.x = 0.0
		_cuerpo.position = Vector3.ZERO
	# Parpadeo mientras dura la protección al reaparecer
	_cuerpo.visible = proteccion <= 0.0 or fmod(proteccion, 0.16) > 0.06
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.5, global_position + Vector3.DOWN * 12.0, 1)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	_sombra.visible = not r.is_empty()
	if r:
		_sombra.global_position = r.position + Vector3.UP * 0.03
