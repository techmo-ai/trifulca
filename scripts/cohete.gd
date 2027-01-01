class_name Cohete
extends Auto
# Mochila cohete: se la pone el que la encuentra (E) y vuela hacia donde mira, como un misil.
# Atropella a la gente, y contra una pared rebota. Se le acaba la nafta; en el piso y quieta la recupera.
const VUELA := 36.0
const TURBO := 48.0
const ARMADA := 26.0 # con las manos en el arma (Mapa.mochila_libre) va más lento, para poder apuntar
const APUNTANDO := 13.0
const DURA := 26.0 # segundos de nafta a velocidad normal
var nafta := 1.0
var turbo := false
var _mira := 0.0 # inclinación de la vista
var _sube := 0.0
var _acuesta := 0.0
var _t_llama := 0.0
var _t_ruido := 0.0

func _armar() -> void:
	clase = Clase.COHETE
	nombre = "mochila cohete"
	cerrado = false
	mira_con_el = false
	VIDA_MAX = 1
	masa = 0.2
	collision_layer = 0
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	asientos = []
	ruedas = []
	vida_rueda = []
	_forma.shape.size = Vector3(0.7, 1.5, 0.7)
	_forma.position.y = 0.8
	_chasis = Modelo.arma_unida("mochila")
	_chasis.name = "Chasis"
	_chasis.scale = Vector3.ONE * 1.35
	_chasis.visibility_range_end = 55.0
	add_child(_chasis)
	_sombra = Util.sombra(self, Vector2(1.0, 1.0))
	_sombra.position.y = 0.04
	_sombra.visibility_range_end = 40.0

# En los mapas de siempre es un premio (ver Campana.premios). En la obra y el circuito está siempre.
func trabado() -> bool:
	return not partida.campana.activa and not partida.mapa.con_cohetes and not partida.campana.tiene("mochila")

# No gasta nafta y deja las manos libres para disparar; con Shift va a fondo.
func armada() -> bool:
	return partida.mapa.mochila_libre

func lugar_para(p: Peleador) -> int:
	return -1 if trabado() or conductor or p.rol.has("peso") else 0

func subir(p: Peleador) -> void:
	super(p)
	p.paracaidas = p.paracaidas and p.auto != self

func cerca(p: Peleador) -> bool:
	return global_position.distance_to(p.global_position) < 2.6 and lugar_para(p) >= 0

func tope_veloz() -> float:
	return VUELA

func danar(_cantidad: int, _autor: Peleador) -> void:
	pass

func impulso(_v: Vector3, _donde: Vector3) -> void:
	pass

func mostrar() -> void:
	pass

func reponer() -> void:
	super()
	nafta = 1.0
	turbo = false

func ordenes(p: Peleador) -> void:
	super(p)
	freno = false
	_mira = p.inclinacion
	_sube = float(p.freno) - float(p.agachar)
	turbo = p.correr and not p.apuntar if armada() else p.atacar and nafta > 0.03

func altura() -> float:
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.5, global_position + Vector3.DOWN * 80.0, 1 | 4, [get_rid()]))
	return global_position.y - r.position.y if r else 80.0

# En el aire se abre el paracaídas; la mochila sigue sola y vuelve a su lugar.
func bajar(p: Peleador = null) -> void:
	if p == null:
		p = conductor
	var alto := altura()
	_dejar(p)
	turbo = false
	p.global_position = global_position + Vector3.UP * 0.05
	p.velocity = velocity * 0.4
	p._pico = p.global_position.y
	p.paracaidas = alto > 5.0 and p.vivo()

func _andar(delta: float) -> void:
	var piso := altura() < 0.35
	if conductor == null:
		nafta = minf(1.0, nafta + delta / 6.0)
		velocity = Vector3(0, 0 if piso else maxf(-20.0, velocity.y - 24.0 * delta), 0)
		rapidez = 0.0
		basis = Basis(Vector3.UP, rumbo)
		move_and_slide()
		return
	rumbo = conductor.giro
	basis = Basis(Vector3.UP, rumbo)
	var frente := Basis.from_euler(Vector3(_mira, rumbo, 0)) * Vector3.FORWARD
	var libre := armada()
	var va := VUELA
	if libre:
		va = APUNTANDO if conductor.apuntar or conductor._t_tiro < 0.35 else ARMADA
	var meta := basis.x * doblar * (minf(va, 18.0) if libre else 12.0) + Vector3.UP * _sube * 14.0
	if turbo:
		meta += frente * TURBO
	elif acelerar > 0.0:
		meta += frente * va
	elif acelerar < 0.0:
		meta -= frente * (minf(va, 16.0) if libre else 9.0)
	elif not piso and not libre: # la armada se queda quieta en el aire
		meta += Vector3.DOWN * 1.2 # suelta todo: baja despacio
	if piso and meta.y < 2.0 and not turbo and acelerar <= 0.0: # caminando con la mochila puesta
		meta = Vector3(meta.x, -2.0, meta.z)
		nafta = minf(1.0, nafta + delta / 8.0)
	else:
		if piso and meta.y < 1.0: # al ras, sin arrastrarse
			meta.y = 1.0
		if not libre:
			nafta -= delta / DURA * (2.4 if turbo else 1.0)
	velocity = velocity.move_toward(meta, (95.0 if turbo else 70.0) * delta)
	var iba := velocity
	move_and_slide()
	rapidez = iba.length()
	_limite()
	if libre:
		global_position.y = minf(global_position.y, partida.mapa.techo)
	_embestir_gente(iba)
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if -iba.dot(c.get_normal()) > 17.0: # rebota: chocar no lastima al que la lleva
			velocity = iba.bounce(c.get_normal()) * 0.35
			rapidez = velocity.length()
			partida.golpe(c.get_position(), true)
			break
	if nafta <= 0.0:
		nafta = 0.0
		bajar()

func _embestir_gente(iba: Vector3) -> void:
	var v := iba.length()
	for p in partida.peleadores:
		_espera_golpe[p] = _espera_golpe.get(p, 0.0) - get_physics_process_delta_time()
		if v < 13.0 or p == conductor or conductor == null or not p.vivo() or p.adentro() or _espera_golpe[p] > 0.0 or conductor.aliado(p):
			continue
		var c := Geometry3D.get_closest_points_between_segments(global_position + Vector3.UP, global_position + Vector3.UP + iba * 0.03, p.global_position + Vector3.UP * 0.3, p.global_position + Vector3.UP * p.alto())
		if c[0].distance_to(c[1]) > 1.15 * maxf(1.0, p.escala * 0.8):
			continue
		_espera_golpe[p] = 0.7
		var lanza := iba * 0.55 + Vector3.UP * 7.0
		if p.danar(roundi(v * 1.9), lanza, conductor, "auto"):
			partida.golpe(p.pecho(), true)
			partida.acierto(conductor, false, not p.vivo(), p)
			if p.vivo():
				p.derribar(lanza)

func marcas() -> int:
	return clampi(roundi(nafta * 100.0), 0, 100) + 128 * int(turbo)

func poner_marcas(m: int) -> void:
	nafta = (m % 128) / 100.0
	turbo = m >= 128

func vuela() -> bool:
	return conductor != null and (rapidez > 3.0 or not conductor.is_on_floor() and altura() > 0.5)

# El cuerpo del que la lleva: parado cuando flota, acostado de cabeza cuando va fuerte.
func cuerpo() -> Transform3D:
	var b := Basis(Vector3.UP, rumbo) * Basis(Vector3.RIGHT, _acuesta) * Basis(Vector3.BACK, -doblar * 0.35)
	return Transform3D(b, global_position + Vector3.UP - b * Vector3.UP)

func postura() -> Dictionary:
	var k := clampf(rapidez / 24.0, 0.0, 1.0)
	return {"torso": Vector3(-6, 0, 0), "cabeza": Vector3(10.0 + 48.0 * k, 0, 0),
		"pierna_i": Vector3(8 - 10.0 * k, 0, -5), "rodilla_i": Vector3(-24 + 14.0 * k, 0, 0), "pierna_d": Vector3(2 - 6.0 * k, 0, 5), "rodilla_d": Vector3(-34 + 22.0 * k, 0, 0),
		"brazo_i": Vector3(24 - 30.0 * k, 0, -20 + 8.0 * k), "codo_i": Vector3(30 - 22.0 * k, 0, 0), "brazo_d": Vector3(24 + 146.0 * k, 0, 20 - 12.0 * k), "codo_d": Vector3(30 - 24.0 * k, 0, 0)}

var _antes := Vector3.ZERO
func _process(delta: float) -> void:
	if partida.red.es_cliente():
		_sentar()
	_sombra.visible = conductor == null and not partida.con_sombras
	if conductor == null:
		_acuesta = 0.0
		_chasis.visible = true
		_chasis.transform = Transform3D(Basis(Vector3.UP, Time.get_ticks_msec() * 0.001).scaled(Vector3.ONE * 1.35), Vector3(0, 0.95, 0))
		return
	var k := clampf(rapidez / 24.0, 0.0, 1.0)
	_acuesta = lerpf(_acuesta, -0.45 * k * signf(acelerar + 0.1) if armada() and not turbo else -(PI * 0.5 - conductor.inclinacion) * 0.92 * k, minf(1.0, 9.0 * delta))
	_chasis.visible = not conductor.primera and not conductor.encima
	_chasis.global_transform = cuerpo() * Transform3D(Basis.IDENTITY, Vector3(0, 1.16, 0.21))
	if partida.red.dedicado or not vuela():
		return
	_t_llama -= delta
	if _t_llama <= 0.0:
		_t_llama = 0.025
		var v := (global_position - _antes) / maxf(delta, 0.001)
		var c := cuerpo()
		for s in [-0.12, 0.12]:
			partida.efectos.propulsor(c * Vector3(s, 0.62, 0.32), v.limit_length(TURBO) - c.basis.y * (9.0 if turbo else 5.0), 0.34 if turbo else 0.24)
		if rapidez > 25.0 and conductor != partida.local: # la estela la ven los demás: al que vuela le taparía todo
			partida.efectos.humo(cuerpo() * Vector3(0, 0.2, 0.3))
	_t_ruido -= delta
	if _t_ruido <= 0.0:
		_t_ruido = 0.22
		partida.sonidos.en("propulsor", global_position)
	_antes = global_position
