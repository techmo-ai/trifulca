class_name Auto
extends CharacterBody3D
# Vehículo base y auto. Arcade: un solo cuerpo, sin simular ruedas ni suspensión.
# El que va adentro no recibe daño: lo recibe el vehículo. La bici (bici.gd) es la excepción.
enum Clase { AUTO, BICI, HELICOPTERO, MILITAR }
const VEL_MAX := 24.0
const ACELERACION := 17.0
const VUELVE := 10.0
const VIDA_RUEDA := 16 # dos tiros de pistola en la rueda, o uno de rifle
const OLVIDADO := 30.0 # segundos sin nadie, lejos de su lugar, hasta que vuelve
var VIDA_MAX := 300
var partida: Partida
var clase := Clase.AUTO
var nombre := "auto"
var cerrado := true # protege al que va adentro
var lugar := Vector3.ZERO
var giro_inicial := 0.0
var conductor: Peleador = null
var acelerar := 0.0
var doblar := 0.0
var freno := false
var rapidez := 0.0
var vida := 300
var rumbo := 0.0
var ruedas: Array[Vector3] = [Vector3(-0.86, 0.36, -1.32), Vector3(0.86, 0.36, -1.32), Vector3(-0.86, 0.36, 1.3), Vector3(0.86, 0.36, 1.3)]
var tam_rueda := Vector3(0.26, 0.36, 0.36)
var vida_rueda: Array[int] = [VIDA_RUEDA, VIDA_RUEDA, VIDA_RUEDA, VIDA_RUEDA]
var primera_rueda := 0 # lugar en el MultiMesh de la partida
var _vuelve := 0.0
var _humo := 0.0
var _solo := 0.0
var _tiempo := 0.0
var _giro_ruedas := 0.0
var _forma: CollisionShape3D
var _sombra: MeshInstance3D
var _espera_golpe := {}

func _ready() -> void:
	process_priority = -4 # después de la red y antes de los personajes y la cámara
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.4
	floor_max_angle = deg_to_rad(50)
	_forma = CollisionShape3D.new()
	_forma.shape = BoxShape3D.new()
	add_child(_forma)
	_armar()
	reponer()

func _armar() -> void:
	var alto := 1.8 if clase == Clase.MILITAR else 1.4
	_forma.shape.size = Vector3(1.9, alto, 4.0)
	_forma.position.y = alto * 0.5 + 0.01
	if clase == Clase.MILITAR:
		nombre = "vehículo militar"
		VIDA_MAX = 450
		ruedas = [Vector3(-0.9, 0.42, -1.35), Vector3(0.9, 0.42, -1.35), Vector3(-0.9, 0.42, 1.3), Vector3(0.9, 0.42, 1.3)]
		tam_rueda = Vector3(0.32, 0.42, 0.42)
	add_child(Chapa.malla("militar" if clase == Clase.MILITAR else "auto"))
	_sombra = Util.sombra(self, Vector2(3.2, 5.4))
	_sombra.position.y = 0.04

func sano() -> bool:
	return vida > 0

func reponer() -> void:
	vida = VIDA_MAX
	_vuelve = 0.0
	_solo = 0.0
	for i in ruedas.size():
		vida_rueda[i] = VIDA_RUEDA
	global_position = lugar
	velocity = Vector3.ZERO
	rapidez = 0.0
	rumbo = giro_inicial
	basis = Basis(Vector3.UP, rumbo)
	mostrar()

func mostrar() -> void:
	visible = sano()
	_forma.disabled = not sano()

func danar(cantidad: int, autor: Peleador) -> void:
	if partida.red.es_cliente() or not sano():
		return
	vida = maxi(0, vida - cantidad)
	if vida == 0:
		_reventar(autor)

func _reventar(autor: Peleador) -> void:
	vida = 0
	if conductor:
		bajar()
	_vuelve = VUELVE
	mostrar()
	partida.explotar(global_position + Vector3.UP, 6.0, 85, autor)

# --- Ruedas ---

func pinchadas() -> int:
	var n := 0
	for i in ruedas.size():
		n += int(vida_rueda[i] <= 0)
	return n

# Rueda que toca un tiro que va de a hasta b, o -1. Hay que darle a la rueda: la chapa no cuenta.
func rueda_en(a: Vector3, b: Vector3) -> int:
	if not cerrado or not sano():
		return -1
	for i in ruedas.size():
		var c := global_transform * ruedas[i]
		if Geometry3D.get_closest_point_to_segment(c, a, b).distance_to(c) < tam_rueda.y:
			return i
	return -1

func pinchar(i: int, dano: int) -> void:
	if partida.red.es_cliente() or vida_rueda[i] <= 0:
		return
	vida_rueda[i] -= dano
	if vida_rueda[i] <= 0:
		partida.sonar("pinchazo", global_transform * ruedas[i])

# --- Subir, bajar y manejar ---

func cerca(p: Peleador) -> bool:
	return sano() and conductor == null and global_position.distance_to(p.global_position) < 4.0

func subir(p: Peleador) -> void:
	conductor = p
	p.auto = self
	p.recargando = 0.0
	if cerrado:
		p.activar(false)
	add_collision_exception_with(p)

func bajar() -> void:
	var p := conductor
	conductor = null
	acelerar = 0.0
	doblar = 0.0
	p.auto = null
	p.velocity = Vector3.ZERO
	p.global_position = _salida()
	p.activar(true)

# Primer costado libre; si no hay ninguno, sale por el techo.
func _salida() -> Vector3:
	var forma := SphereShape3D.new()
	forma.radius = 0.4
	for local in [Vector3(-1.7, 0.2, 0), Vector3(1.7, 0.2, 0), Vector3(0, 0.2, 3.0), Vector3(0, 0.2, -3.0)]:
		var pos: Vector3 = global_transform * local
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = forma
		q.transform.origin = pos + Vector3.UP * 0.9
		q.collision_mask = 1
		if get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
			return pos
	return global_position + Vector3.UP * 1.8

# Pasa las órdenes del que maneja. Solo en el servidor.
func ordenes(p: Peleador) -> void:
	acelerar = clampf(p.mover.y, -1, 1)
	doblar = clampf(p.mover.x, -1, 1)
	freno = p.freno

func asiento() -> Vector3:
	return global_position

# Posición con que se dibuja (la bici la inclina).
func dibujo() -> Transform3D:
	return global_transform

func _physics_process(delta: float) -> void:
	if not sano():
		_vuelve -= delta
		if _vuelve <= 0.0:
			reponer()
		return
	_tiempo += delta
	_andar(delta)
	if global_position.y < -10.0 or partida.mapa.peligro_en(global_position + Vector3.UP * 0.2) == "agua":
		_hundirse()
		return
	if conductor:
		conductor.global_position = asiento()
		conductor.velocity = velocity
		_solo = 0.0
	elif global_position.distance_to(lugar) > 6.0:
		_solo += delta
		if _solo > OLVIDADO:
			reponer()

func _hundirse() -> void:
	if conductor:
		bajar()
	reponer()

func _andar(delta: float) -> void:
	var flojas := pinchadas()
	var tope := VEL_MAX * (1.0 - 0.11 * flojas)
	if acelerar != 0.0:
		rapidez = move_toward(rapidez, acelerar * (tope if acelerar > 0.0 else 9.0), ACELERACION * (2.0 if acelerar * rapidez < 0.0 else 1.0) * delta)
	else:
		rapidez = move_toward(rapidez, 0.0, (7.0 + 3.0 * flojas) * delta)
	if freno:
		rapidez = move_toward(rapidez, 0.0, 26.0 * delta)
	var agarre := clampf(absf(rapidez) / 6.0, 0.0, 1.0) * signf(rapidez)
	rumbo -= doblar * agarre * (2.9 if freno else 1.9) * (1.0 - 0.09 * flojas) * delta
	if flojas: # tira para el lado de la rueda pinchada y zigzaguea
		var tira := 0.0
		for i in ruedas.size():
			if vida_rueda[i] <= 0:
				tira -= signf(ruedas[i].x) * (0.32 if ruedas[i].z < 0.0 else 0.18)
		rumbo += (tira + 0.28 * flojas * sin(_tiempo * 5.5)) * agarre * delta
	var frente := _avanzar(delta, 14.0)
	_atropellar(delta, 6.0, 7.0)
	if frente == Vector3.ZERO:
		return

# Mueve el cuerpo según rapidez y rumbo, choca y devuelve hacia dónde mira.
func _avanzar(delta: float, se_endereza: float) -> Vector3:
	var normal := get_floor_normal() if is_on_floor() else Vector3.UP
	var frente := Basis(Vector3.UP, rumbo) * Vector3.FORWARD
	frente = (frente - normal * frente.dot(normal)).normalized()
	basis = basis.orthonormalized().slerp(Basis.looking_at(frente, normal), minf(1.0, se_endereza * delta))
	var caida := velocity.y - 24.0 * delta
	velocity = frente * rapidez
	if not is_on_floor():
		velocity.y = caida
	else:
		velocity.y -= 2.0
	var antes := rapidez
	move_and_slide()
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var n := c.get_normal()
		var z := c.get_collider() as Pieza
		if z and absf(antes) > 5.0 and not z.roto and absf(n.y) < 0.5 and cerrado and (z.tipo != Pieza.T.LADRILLO or absf(antes) > 16.0):
			partida.rompibles.golpear(z, absf(antes) * 9.0, "auto", c.get_position(), n, frente * signf(antes), conductor)
			if z.roto: # lo que se rompe casi no lo frena
				rapidez = antes * 0.85
				continue
		if absf(n.y) < 0.5 and frente.dot(n) * signf(antes) < -0.5:
			rapidez *= 0.35
			_chocar(absf(antes), n)
			break
	return frente

# Los choques abollan: a fondo contra una pared saca más de un tercio de la vida, y puede explotar.
func _chocar(fuerza: float, _n: Vector3) -> void:
	if fuerza < 9.0:
		return
	partida.golpe(global_transform * Vector3(0, 0.8, -2.0 * signf(rapidez)), true)
	partida.sonar("derrumbe" if fuerza > 17.0 else "metal", global_position)
	danar(roundi((fuerza - 8.0) * 8.0), conductor)

func _atropellar(delta: float, minimo: float, dano: float) -> void:
	for p in partida.peleadores:
		_espera_golpe[p] = _espera_golpe.get(p, 0.0) - delta
		if p == conductor or not p.vivo() or p.auto or absf(rapidez) < minimo or _espera_golpe[p] > 0.0 or (conductor and conductor.aliado(p)):
			continue
		var l := to_local(p.global_position)
		var medio: Vector3 = _forma.shape.size * 0.5
		if absf(l.x) < medio.x + 0.45 and absf(l.z) < medio.z + 0.6 and l.y > -0.8 and l.y < 1.3:
			_espera_golpe[p] = 0.6
			var lanza := velocity * 0.6 + Vector3.UP * (6.0 if cerrado else 3.5)
			if p.danar(int(absf(rapidez) * dano), lanza, conductor, "auto"):
				partida.golpe(p.pecho(), true)
				if p.vivo():
					p.derribar(lanza)
				if not cerrado:
					rapidez *= 0.5

# --- Red ---

func marcas() -> int:
	var m := 0
	for i in ruedas.size():
		m |= int(vida_rueda[i] <= 0) << i
	return m

func poner_marcas(m: int) -> void:
	for i in ruedas.size():
		vida_rueda[i] = 0 if m & (1 << i) else VIDA_RUEDA

# --- Lo que se ve ---

func _process(delta: float) -> void:
	if conductor and partida.red.es_cliente():
		conductor.global_position = asiento()
	if cerrado and sano() and vida < VIDA_MAX * 0.5:
		_humo -= delta
		if _humo <= 0.0:
			var grave := vida < VIDA_MAX * 0.25
			_humo = 0.06 if grave else 0.2
			var motor := global_transform * _donde_humea()
			partida.efectos.humo(motor)
			if grave:
				partida.efectos.llama(motor, 0.8)
	_giro_ruedas = fmod(_giro_ruedas - rapidez * delta / tam_rueda.y, TAU)
	_sombra.visible = not partida.con_sombras
	_poner_ruedas()

func _donde_humea() -> Vector3:
	return Vector3(0, 1.1, -1.6)

func _poner_ruedas() -> void:
	var t := dibujo()
	for i in ruedas.size():
		var floja := vida_rueda[i] <= 0
		var b := Basis(Vector3.UP, -doblar * 0.45 if ruedas[i].z < 0.0 else 0.0) * Basis(Vector3.RIGHT, _giro_ruedas)
		var pos := ruedas[i]
		if floja: # aplastada contra el piso
			b = Basis.from_scale(Vector3(1.25, 0.72, 1.0)) * b
			pos.y -= tam_rueda.y * 0.25
		partida.ruedas.set_instance_transform(primera_rueda + i, t * Transform3D(b * Basis.from_scale(tam_rueda), pos) if visible else Rompibles.NADA)
