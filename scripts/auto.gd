class_name Auto
extends CharacterBody3D
# Vehículo base y auto. Arcade: un solo cuerpo, sin simular ruedas ni suspensión.
# El que va adentro no recibe daño: lo recibe el vehículo. La bici (bici.gd) es la excepción.
enum Clase { AUTO, BICI, HELICOPTERO, MILITAR, MOTO_AGUA, LANCHA, YATE, YATE_GRANDE, BUGGY, CAMION, HALCON, PLATILLO, MADRE, DINO, MOTO_GP, EXCAVADORA, DEMOLEDORA, APLANADORA, COHETE, VACA, CHANCHO, ELEVADOR, GIGANTE }
const VEL_MAX := 24.0
const ACELERACION := 17.0
const VUELVE := 30.0 # cuánto queda el vehículo roto; después espera a que no haya nadie cerca
const VIDA_RUEDA := 16 # dos tiros de pistola en la rueda, o uno de rifle
const OLVIDADO := 30.0 # segundos sin nadie, lejos de su lugar, hasta que vuelve
var VIDA_MAX := 300
var partida: Partida
var clase := Clase.AUTO
var nombre := "auto"
var cerrado := true # protege al que va adentro
var tapado := true # si no se ve al que maneja; en una lancha se lo ve y le pueden dar
var puesto: Array = [] # asiento del que maneja, cuando se lo ve
var flota := false
var pesa := false # máquina de obra: rompe lo que toca aunque vaya despacio
var ruge := false # suena el motor aunque sea abierto
var mira_con_el := false # la vista dobla junto con el vehículo aunque sea abierto
var camara: Array = [1.8, 7.0] # altura y distancia de la cámara del que maneja
var lugar := Vector3.ZERO
var giro_inicial := 0.0
var conductor: Peleador = null
# Los que van con el que maneja: se los ve, pueden disparar y les pueden dar.
# Cada asiento: [dónde va la cadera, hacia dónde mira el cuerpo, postura de Animaciones.ASIENTOS]
var asientos: Array = [[Vector3(0.74, 1.04, 0.0), 0.0, "ventana"], [Vector3(-0.74, 1.04, 0.42), 0.0, "ventana"], [Vector3(0, 1.36, 0.4), 0.0, "techo"]]
var pasajeros: Array[Peleador] = [] # uno por asiento; null es libre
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
var masa := 1.0
var empuje := Vector3.ZERO # lo que le dieron choques y explosiones: se gasta contra el piso
var _trompo := 0.0
var _alza := 0.0
var _t_tope := 0.0
var _inercia := Vector3.ZERO # en el agua no dobla en seco: sigue de largo un poco
var _atropella_desde := -0.8
var _cabina: CollisionShape3D
var _chasis: MeshInstance3D
var _roto := false # si ya se lo dibuja quemado
var _t_roto := 0.0
static var _hollin: StandardMaterial3D

func _ready() -> void:
	Partida.suavizar(self)
	process_priority = -4 # después de la red y antes de los personajes y la cámara
	collision_layer = 4
	collision_mask = 1 | 4
	floor_snap_length = 0.4
	floor_max_angle = deg_to_rad(50)
	_forma = CollisionShape3D.new()
	_forma.shape = BoxShape3D.new()
	add_child(_forma)
	_armar()
	pasajeros.resize(asientos.size())
	reponer()

func _armar() -> void:
	# Capó y techo por separado: así uno se para donde se ve la chapa
	var alto := 1.12 if clase == Clase.MILITAR else 0.94
	_forma.shape.size = Vector3(1.8, alto, 4.1)
	_forma.position.y = alto * 0.5 + 0.01
	if clase == Clase.MILITAR:
		_techo(Vector3(1.66, 0.74, 2.45), Vector3(0, 1.49, 0.75))
	else:
		_techo(Vector3(1.4, 0.54, 1.5), Vector3(0, 1.2, 0.42))
	if clase == Clase.MILITAR:
		nombre = "vehículo militar"
		asientos = [[Vector3(0.78, 1.26, 0.1), 0.0, "ventana"], [Vector3(-0.78, 1.26, 0.1), 0.0, "ventana"], [Vector3(0, 1.76, 1.0), 0.0, "techo"]]
		VIDA_MAX = 450
		masa = 1.7
		ruedas = [Vector3(-0.9, 0.42, -1.35), Vector3(0.9, 0.42, -1.35), Vector3(-0.9, 0.42, 1.3), Vector3(0.9, 0.42, 1.3)]
		tam_rueda = Vector3(0.32, 0.42, 0.42)
	_poner_chasis("militar" if clase == Clase.MILITAR else "auto")
	_sombra = Util.sombra(self, Vector2(3.2, 5.4))
	_sombra.position.y = 0.04

func _techo(tam: Vector3, pos: Vector3) -> void:
	_cabina = CollisionShape3D.new()
	_cabina.shape = BoxShape3D.new()
	_cabina.shape.size = tam
	_cabina.position = pos
	add_child(_cabina)

func _poner_chasis(tipo: String) -> void:
	_chasis = Chapa.malla(tipo)
	_chasis.name = "Chasis"
	_chasis.visibility_range_end = 170.0
	add_child(_chasis)

# Lo más rápido que anda en este mapa.
func tope_veloz() -> float:
	return VEL_MAX * partida.mapa.veloz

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
	empuje = Vector3.ZERO
	_inercia = Vector3.ZERO
	_trompo = 0.0
	_alza = 0.0
	rapidez = 0.0
	rumbo = giro_inicial
	basis = Basis(Vector3.UP, rumbo)
	reset_physics_interpolation()
	mostrar()

# Entero o quemado. El roto no desaparece: queda como un cuerpo más, sirve de cubierta y se lo puede empujar.
func mostrar() -> void:
	if _roto == not sano():
		return
	_roto = not sano()
	_t_roto = 0.0
	_chasis.transform = Transform3D.IDENTITY
	if _hollin == null:
		_hollin = Util.material_unido().duplicate()
		_hollin.albedo_color = Color(0.13, 0.115, 0.11)
	for h: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if h != _sombra:
			h.material_override = _hollin if _roto else Util.material_unido()
	for i in ruedas.size():
		partida.ruedas.set_instance_color(primera_rueda + i, Color(0.16, 0.14, 0.14) if _roto else Color.WHITE)

func danar(cantidad: int, autor: Peleador) -> void:
	if partida.red.es_cliente() or not sano():
		return
	vida = maxi(0, vida - cantidad)
	if vida == 0:
		_reventar(autor)

func _reventar(autor: Peleador) -> void:
	vida = 0
	vaciar()
	_vuelve = 12.0 if partida.campana.activa else VUELVE
	mostrar()
	_estallar(autor)
	rapidez *= 0.4
	empuje = Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5))
	_trompo = randf_range(-3.0, 3.0)
	_alza = 7.0

func _estallar(autor: Peleador) -> void:
	partida.explotar(global_position + Vector3.UP, 6.0, 85, autor, 1.3)
	partida.rompibles._poner_zona(global_position + Vector3.UP, 2.3, Rompibles.Z.FUEGO, autor, 7.0)

# Golpe que viene de afuera. donde: el punto en que lo recibe, para que además gire.
func impulso(v: Vector3, donde: Vector3) -> void:
	empuje += Vector3(v.x, 0, v.z)
	if v.y > 1.0:
		_alza = maxf(_alza, v.y)
	_trompo = clampf(_trompo + (donde - global_position).cross(v).y * 0.22, -5.0, 5.0)

# Choque contra otro vehículo: el más pesado empuja más, y los dos se abollan.
func _topar(o: Auto, n: Vector3, donde: Vector3, v: Vector3) -> void:
	n = Vector3(n.x, 0, n.z).normalized()
	var fuerza := -(v - o.velocity).dot(n)
	if fuerza < 0.4:
		return
	var parte := masa / (masa + o.masa)
	o.impulso(-n * fuerza * parte * 1.3 + Vector3.UP * (fuerza * 0.16 if fuerza > 13.0 else 0.0), donde)
	if o.velocity.dot(n) > 0.0: # venía de frente
		o.rapidez *= 0.45
	rapidez *= lerpf(0.35, 0.8, parte)
	empuje += n * fuerza * (1.0 - parte) * 0.5
	if fuerza < 8.0 or _t_tope > 0.0:
		return
	_t_tope = 0.4
	o._t_tope = 0.4
	partida.golpe(donde, true)
	partida.sonar("derrumbe" if fuerza > 17.0 else "metal", donde)
	var suyo := conductor
	if not (suyo and suyo.aliado(o.conductor)):
		o.danar(roundi((fuerza - 6.0) * 6.0 * parte * 2.0), suyo)
		danar(roundi((fuerza - 6.0) * 6.0 * (1.0 - parte) * 2.0), o.conductor)

# --- Ruedas ---

func pinchadas() -> int:
	var n := 0
	for i in ruedas.size():
		n += int(vida_rueda[i] <= 0)
	return n

# Rueda que toca un tiro que va de a hasta b, o -1. Hay que darle a la rueda: la chapa no cuenta.
func rueda_en(a: Vector3, b: Vector3) -> int:
	if not cerrado or _roto:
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
	return sano() and global_position.distance_to(p.global_position) < 4.0 and lugar_para(p) >= 0

# 0 es el volante, 1 en adelante los demás asientos, -1 si no puede subir. Con equipos, solo suben compañeros.
func lugar_para(p: Peleador) -> int:
	if partida.con_equipos and conductor and not conductor.aliado(p):
		return -1
	if conductor == null:
		return 0
	var i := pasajeros.find(null)
	if i < 0 and partida.es_persona(p): # un bot le deja el lugar a una persona
		for k in pasajeros.size():
			if not partida.es_persona(pasajeros[k]):
				return k + 1
	return i + 1 if i >= 0 else -1

func subir(p: Peleador) -> void:
	var i := lugar_para(p)
	if i < 0:
		return
	if i > 0 and pasajeros[i - 1]:
		bajar(pasajeros[i - 1])
	p.auto = self
	p.recargando = 0.0
	if i == 0:
		conductor = p
	else:
		pasajeros[i - 1] = p
	if p.adentro():
		p.activar(false)

# Todos los que van arriba; el que maneja, al final.
func ocupantes() -> Array[Peleador]:
	var l: Array[Peleador] = []
	for p in pasajeros:
		if p:
			l.append(p)
	if conductor:
		l.append(conductor)
	return l

func vaciar() -> void:
	for p in ocupantes(): # el que maneja va último: así nadie toma su lugar
		bajar(p)

# Sin decir quién, baja el que maneja.
func bajar(p: Peleador = null) -> void:
	if p == null:
		p = conductor
	var sale := _salida(1.0 if to_local(asiento(p)).x > 0.1 else -1.0)
	_dejar(p)
	p.velocity = Vector3.ZERO
	p.global_position = sale
	p.activar(true)

# Libera su lugar. Si era el que manejaba, el primer pasajero pasa al volante.
func _dejar(p: Peleador) -> void:
	p.auto = null
	if p != conductor:
		pasajeros[pasajeros.find(p)] = null
		return
	conductor = null
	acelerar = 0.0
	doblar = 0.0
	for k in pasajeros.size():
		if pasajeros[k]:
			conductor = pasajeros[k]
			pasajeros[k] = null
			conductor.recargando = 0.0
			if conductor.adentro():
				conductor.activar(false)
			return

# Primer costado libre, empezando por el suyo; si no hay ninguno, sale por el techo.
func _salida(lado: float) -> Vector3:
	var forma := SphereShape3D.new()
	forma.radius = 0.4
	for local in [Vector3(1.7 * lado, 0.2, 0), Vector3(-1.7 * lado, 0.2, 0), Vector3(0, 0.2, 3.0), Vector3(0, 0.2, -3.0)]:
		var pos: Vector3 = global_transform * local
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = forma
		q.transform.origin = pos + Vector3.UP * 0.9
		q.collision_mask = 1 | 4
		q.exclude = [get_rid()]
		if get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
			return pos
	return global_position + Vector3.UP * 1.8

# Pasa las órdenes del que maneja. Solo en el servidor.
func ordenes(p: Peleador) -> void:
	acelerar = clampf(p.mover.y, -1, 1)
	doblar = clampf(p.mover.x, -1, 1)
	freno = p.freno

# Dónde va esa persona. Los pasajeros se inclinan con el vehículo.
func asiento(p: Peleador) -> Vector3:
	if p == conductor:
		return global_position if puesto.is_empty() else dibujo() * Vector3(puesto[0]) + Vector3.DOWN * 0.82
	return dibujo() * Vector3(asientos[pasajeros.find(p)][0]) + Vector3.DOWN * 0.82

func _sentar() -> void:
	for p in pasajeros:
		if p:
			p.global_position = asiento(p)
			p.velocity = velocity
	if conductor:
		conductor.global_position = asiento(conductor)
		conductor.velocity = velocity

# Posición con que se dibuja (la bici la inclina).
func dibujo() -> Transform3D:
	return global_transform * _chasis.transform

func _physics_process(delta: float) -> void:
	if not sano():
		_vuelve -= delta
		rapidez = move_toward(rapidez, 0.0, 12.0 * delta)
		_quedar(delta)
		if global_position.y < -10.0 or partida.mapa.peligro_en(global_position + Vector3.UP * 0.2) == "agua" or (_vuelve <= 0.0 and (_vuelve < -40.0 or not partida.peleadores.any(func(p): return p.vivo() and p.global_position.distance_to(global_position) < 14.0))):
			reponer()
		return
	_tiempo += delta
	_t_tope -= delta
	_andar(delta)
	if global_position.y < -10.0 or partida.mapa.peligro_en(global_position + Vector3.UP * 0.2) == "agua":
		_hundirse()
		return
	_sentar()
	if conductor:
		_solo = 0.0
	elif global_position.distance_to(lugar) > 6.0:
		_solo += delta
		if _solo > OLVIDADO and not partida.peleadores.any(func(p): return p.sobre == self):
			reponer()

# Roto: solo lo mueven los empujones y su peso.
func _quedar(delta: float) -> void:
	_t_tope -= delta
	_avanzar(delta, 6.0)

func _hundirse() -> void:
	vaciar()
	reponer()

func _andar(delta: float) -> void:
	var flojas := pinchadas()
	var tope := VEL_MAX * partida.mapa.veloz * (1.0 - 0.11 * flojas)
	tope *= _cuesta()
	if rapidez > tope: # se pasó: frena más rápido de lo que acelera
		rapidez = maxf(tope, rapidez - 45.0 * delta)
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

# En una cuesta muy empinada pierde fuerza: por eso los bordes del Salar lo frenan sin que choque.
func _cuesta() -> float:
	return clampf(1.0 - (velocity.y / maxf(1.0, absf(rapidez)) - 0.35) * 4.0, 0.2, 1.0)

# Mueve el cuerpo según rapidez y rumbo, choca y devuelve hacia dónde mira.
func _avanzar(delta: float, se_endereza: float) -> Vector3:
	if flota:
		return _navegar(delta)
	var normal := get_floor_normal() if is_on_floor() else Vector3.UP
	var frente := Basis(Vector3.UP, rumbo) * Vector3.FORWARD
	frente = (frente - normal * frente.dot(normal)).normalized()
	basis = basis.orthonormalized().slerp(Basis.looking_at(frente, normal), minf(1.0, se_endereza * delta))
	var caida := velocity.y - 24.0 * delta
	_trompo = move_toward(_trompo, 0.0, (5.0 if is_on_floor() else 0.5) * delta)
	rumbo += _trompo * delta
	empuje = empuje.move_toward(Vector3.ZERO, (11.0 if is_on_floor() else 1.0) * delta)
	velocity = frente * rapidez + empuje
	if _alza > 0.0:
		velocity.y = _alza
		_alza = 0.0
		floor_snap_length = 0.0
	elif not is_on_floor():
		velocity.y = caida
	else:
		velocity.y -= 2.0
	var antes := rapidez
	var iba := velocity
	move_and_slide()
	if velocity.y < 0.5:
		floor_snap_length = 0.4
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var n := c.get_normal()
		var o := c.get_collider() as Auto
		if o and absf(n.y) < 0.7:
			_topar(o, n, c.get_position(), iba)
			if not cerrado and frente.dot(n) * signf(antes) < -0.5:
				_chocar(absf(antes), n)
			break
		var z := c.get_collider() as Pieza
		if z and absf(antes) > (1.0 if pesa else 5.0) and not z.roto and absf(n.y) < 0.5 and cerrado and (pesa or z.tipo != Pieza.T.LADRILLO or absf(antes) > 16.0):
			partida.rompibles.golpear(z, 500.0 if pesa else absf(antes) * 9.0, "auto", c.get_position(), n, frente * signf(antes), conductor)
			if z.roto: # lo que se rompe casi no lo frena
				rapidez = antes * 0.85
				continue
		if absf(n.y) < 0.5 and frente.dot(n) * signf(antes) < -0.5:
			rapidez *= 0.35
			_chocar(absf(antes), n)
			break
	return frente

func en_agua() -> bool:
	return global_position.y < partida.mapa.agua_en(global_position) + 0.2

# Flota, patina al doblar y se queda varado en la playa.
func _navegar(delta: float) -> Vector3:
	var sup := partida.mapa.agua_en(global_position)
	var moja := en_agua() and velocity.y < 4.0 # saltando, no
	_trompo = move_toward(_trompo, 0.0, 3.0 * delta)
	rumbo += _trompo * delta
	basis = Basis(Vector3.UP, rumbo)
	var frente := -basis.z
	if not moja and is_on_floor(): # varado: solo sale despacio
		rapidez = move_toward(rapidez, clampf(rapidez, -3.0, 2.0), 40.0 * delta)
	_inercia = _inercia.lerp(frente * rapidez, 1.0 - exp(-(2.6 if moja else 0.6) * delta))
	empuje = empuje.move_toward(Vector3.ZERO, 8.0 * delta)
	var y := clampf((sup - global_position.y) * 6.0, -3.0, 3.0) if moja else velocity.y - 24.0 * delta
	if _alza > 0.0:
		y = _alza
		_alza = 0.0
	velocity = _inercia + empuje + partida.mapa.corriente(global_position)
	velocity.y = y
	floor_snap_length = 0.0 if moja else 0.3
	var antes := rapidez
	var iba := velocity
	move_and_slide()
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var n := c.get_normal()
		var o := c.get_collider() as Auto
		if o and absf(n.y) < 0.7:
			_topar(o, n, c.get_position(), iba)
			_inercia = Vector3(velocity.x, 0, velocity.z) * 0.6
			break
		if absf(n.y) < 0.5 and iba.normalized().dot(n) < -0.4:
			rapidez *= 0.4
			_inercia = _inercia.bounce(Vector3(n.x, 0, n.z).normalized()) * 0.3
			_chocar(absf(antes), n)
			break
	return frente

# Estela de espuma. Devuelve cuánto falta para la próxima.
func espumar(delta: float, falta: float, atras: float) -> float:
	falta -= delta
	if falta > 0.0 or absf(rapidez) < 4.0 or partida.red.dedicado or not en_agua():
		return falta
	for s in [-0.6, 0.6]:
		partida.efectos.espuma(global_transform * Vector3(s, 0.1, atras))
	return 0.05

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
		if p.auto == self or (p.auto and p.auto.cerrado) or not p.vivo() or p.sobre == self or absf(rapidez) < minimo or _espera_golpe[p] > 0.0 or (conductor and conductor.aliado(p)):
			continue
		var l := to_local(p.global_position)
		var medio: Vector3 = _forma.shape.size * 0.5
		if absf(l.x) < medio.x + 0.45 and absf(l.z) < medio.z + 0.6 and l.y > _atropella_desde and l.y < 1.3:
			_espera_golpe[p] = 0.6
			var lanza := velocity * 0.6 + Vector3.UP * (6.0 if cerrado else 3.5)
			if p.danar(int(absf(rapidez) * dano), lanza, conductor, "auto"):
				partida.golpe(p.pecho(), true)
				if p.vivo():
					p.derribar(lanza)
				if not cerrado:
					rapidez *= 0.5

func en_limite() -> bool:
	var c: Dictionary = partida.mapa.cupula
	return not c.is_empty() and (global_position + Vector3.UP * 1.5).distance_to(c.centro) > c.radio - 5.0

# La cúpula del mapa: no deja salir, resbala por adentro.
func _limite() -> void:
	var c: Dictionary = partida.mapa.cupula
	if c.is_empty():
		var z := partida.mapa.zona.grow(-3.0)
		global_position = Vector3(clampf(global_position.x, z.position.x, z.end.x), minf(global_position.y, 34.0), clampf(global_position.z, z.position.y, z.end.y))
		return
	var d: Vector3 = global_position + Vector3.UP * 1.5 - c.centro
	var tope: float = c.radio - 3.5
	if d.length() > tope:
		var n := d.normalized()
		global_position = c.centro + n * tope - Vector3.UP * 1.5
		velocity -= n * maxf(0.0, velocity.dot(n))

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
	if partida.red.es_cliente():
		_sentar()
	if _roto != not sano():
		mostrar()
	if _roto:
		_ver_roto(delta)
	elif cerrado and vida < VIDA_MAX * 0.5 and vida > 0:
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

# Al explotar da una vuelta en el aire y queda ladeado, humeando.
func _ver_roto(delta: float) -> void:
	_t_roto += delta
	var k := minf(1.0, _t_roto / 0.6)
	var b := Basis(Vector3.RIGHT, TAU * smoothstep(0.0, 1.0, k)) * Basis(Vector3.BACK, 0.07 * k)
	var medio := Vector3(0, 0.8, 0)
	_chasis.transform = Transform3D(b, medio - b * medio + Vector3.DOWN * 0.1 * k)
	_humo -= delta
	if _humo <= 0.0 and _t_roto < 26.0:
		_humo = 0.12 if _t_roto < 8.0 else 0.35
		var pos := global_transform * (_donde_humea() + Vector3(randf_range(-0.5, 0.5), -0.2, randf_range(0.0, 2.2)))
		partida.efectos.humo(pos)
		if _t_roto < 8.0:
			partida.efectos.llama(pos, 1.0)

func _donde_humea() -> Vector3:
	return Vector3(0, 1.1, -1.6)

func _poner_ruedas() -> void:
	var t := dibujo()
	for i in ruedas.size():
		var floja := vida_rueda[i] <= 0 or _roto
		var b := Basis(Vector3.UP, -doblar * 0.45 if ruedas[i].z < 0.0 else 0.0) * Basis(Vector3.RIGHT, _giro_ruedas)
		var pos := ruedas[i]
		if floja: # aplastada contra el piso
			b = Basis.from_scale(Vector3(1.25, 0.72, 1.0)) * b
			pos.y -= tam_rueda.y * 0.25
		partida.ruedas.set_instance_transform(primera_rueda + i, t * Transform3D(b * Basis.from_scale(tam_rueda), pos) if visible else Rompibles.NADA)
