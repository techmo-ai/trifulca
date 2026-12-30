class_name Helicoptero
extends Auto
# Vuela mirando hacia donde mira el piloto. Con poca vida humea, después se prende fuego y al final cae en picada girando.
const VEL_VUELO := 22.0
var cayendo := false
var ultimo: Peleador # quién lo derribó
var potencia := 0.0
var _t_cae := 0.0
const ESPERA_MISILES := 5.0
var espera_misiles := 0.0
var _sube := 0.0
var _rotor: MeshInstance3D
var _giro_rotor := 0.0

func _armar() -> void:
	clase = Clase.HELICOPTERO
	nombre = "helicóptero"
	VIDA_MAX = 420
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	masa = 1.4
	# Sentados en las puertas, con los pies para afuera
	asientos = [[Vector3(0.98, 0.72, -0.5), -PI / 2, "puerta"], [Vector3(-0.98, 0.72, -0.5), PI / 2, "puerta"], [Vector3(0.98, 0.72, 1.0), -PI / 2, "puerta"], [Vector3(-0.98, 0.72, 1.0), PI / 2, "puerta"]]
	_forma.shape.size = Vector3(1.8, 2.12, 4.2)
	_forma.position = Vector3(0, 1.07, -0.2)
	ruedas = []
	vida_rueda = []
	_poner_chasis("helicoptero")
	_rotor = Chapa.malla("rotor")
	_rotor.position = Vector3(0, 2.75, 0)
	_rotor.visibility_range_end = 90.0
	_chasis.add_child(_rotor)
	_sombra = Util.sombra(self, Vector2(5, 8))

func sano() -> bool:
	return vida > 0 or cayendo

func cerca(p: Peleador) -> bool:
	return super(p) and not cayendo

func reponer() -> void:
	cayendo = false
	_t_cae = 0.0
	potencia = 0.0
	ultimo = null
	super()

func ordenes(p: Peleador) -> void:
	super(p)
	_sube = float(p.freno) - float(p.agachar)

func danar(cantidad: int, autor: Peleador) -> void:
	if partida.red.es_cliente() or not sano():
		return
	if autor:
		ultimo = autor
	if cayendo:
		if cantidad > 80: # otro misil lo revienta en el aire
			_reventar(autor)
		return
	vida = maxi(0, vida - cantidad)
	if vida == 0:
		if altura() < 1.5:
			_reventar(autor)
		else:
			_caer()

func _caer() -> void:
	vida = 0
	cayendo = true
	_t_cae = 0.0
	partida.ver_explosion_chica(global_transform * _donde_humea())

func altura() -> float:
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.5, global_position + Vector3.DOWN * 80.0, 1 | 4, [get_rid()]))
	return global_position.y - r.position.y if r else 80.0

func bajar(p: Peleador = null) -> void:
	if p == null:
		p = conductor
	if altura() < 4.0:
		super(p)
		return
	var lado := 1.0 if to_local(asiento(p)).x > 0.1 else -1.0
	_dejar(p)
	p.global_position = global_transform * Vector3(2.4 * lado, -0.4, 0)
	p.velocity = velocity * 0.4 + Vector3.UP * 2.0
	p._pico = p.global_position.y
	p.paracaidas = true
	p.activar(true)
	if conductor == null and not cayendo: # sin nadie que lo maneje, se viene abajo
		_caer()

func _reventar(autor: Peleador) -> void:
	var todos := ocupantes()
	cayendo = false
	super(ultimo if ultimo else autor)
	for p in todos: # se estrelló con ellos adentro
		if p.vivo():
			p.paracaidas = false
			p.proteccion = 0.0
			p.danar(999, Vector3.UP * 5.0, ultimo, "explosion")

# Al caer es la explosión más grande del juego.
func _estallar(autor: Peleador) -> void:
	partida.explotar(global_position + Vector3.UP, 11.0, 150, autor, 2.6)
	partida.rompibles._poner_zona(global_position + Vector3.UP * 1.5, 4.0, Rompibles.Z.FUEGO, autor, 9.0)

func _quedar(delta: float) -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	super(delta)

func _andar(delta: float) -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	espera_misiles -= delta
	var antes := velocity
	var piso := altura() < 0.25
	if cayendo:
		_t_cae += delta
		rumbo += minf(8.0, 1.5 + _t_cae * 3.0) * delta
		velocity = velocity.move_toward(Vector3(velocity.x, -20.0, velocity.z), 9.0 * delta)
	elif conductor == null:
		potencia = move_toward(potencia, 0.0, delta)
		empuje = empuje.move_toward(Vector3.ZERO, 11.0 * delta)
		rumbo += _trompo * delta
		_trompo = move_toward(_trompo, 0.0, 5.0 * delta)
		_alza = 0.0
		velocity = empuje if piso else empuje + Vector3.DOWN * 3.0
	else:
		potencia = move_toward(potencia, 1.0, delta / 1.3)
		rumbo = rotate_toward(rumbo, conductor.giro, 2.4 * delta)
		var meta := Basis(Vector3.UP, rumbo) * Vector3(doblar * 0.8, 0, -acelerar) * VEL_VUELO
		var alza := _sube * 9.0
		if vida < VIDA_MAX * 0.25: # en llamas se desvía solo
			rumbo += 1.1 * sin(_tiempo * 2.3) * delta
			meta += Basis(Vector3.UP, rumbo) * Vector3(6.0 * sin(_tiempo * 1.7), 0, 0)
			alza -= 1.6
		if potencia < 0.75 or (piso and _sube <= 0.0):
			meta = Vector3.ZERO
			alza = 0.0
		velocity.x = move_toward(velocity.x, meta.x, 15.0 * delta)
		velocity.z = move_toward(velocity.z, meta.z, 15.0 * delta)
		velocity.y = move_toward(velocity.y, alza, 14.0 * delta)
	antes = velocity
	var plano := Basis(Vector3.UP, rumbo).inverse() * velocity
	var cabeceo := clampf(plano.z * 0.017, -0.4, 0.3) if not cayendo else -0.55
	basis = basis.orthonormalized().slerp(Basis(Vector3.UP, rumbo) * Basis(Vector3.RIGHT, cabeceo) * Basis(Vector3.BACK, clampf(-plano.x * 0.018, -0.4, 0.4)), minf(1.0, 5.0 * delta))
	move_and_slide()
	rapidez = velocity.length()
	_limite()
	for i in get_slide_collision_count():
		var choque := get_slide_collision(i)
		var fuerza := -antes.dot(choque.get_normal())
		if cayendo:
			_reventar(ultimo)
			return
		if choque.get_collider() is Auto and absf(choque.get_normal().y) < 0.7:
			_topar(choque.get_collider() as Auto, choque.get_normal(), choque.get_position(), antes)
			velocity *= 0.5
			break
		if fuerza > 7.0:
			velocity *= 0.3
			partida.golpe(get_slide_collision(i).get_position(), true)
			partida.sonar("derrumbe", global_position)
			danar(roundi((fuerza - 6.0) * 16.0), null)
			break
	if cayendo and _t_cae > 12.0:
		_reventar(ultimo)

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

# Un misil por ala. Van derecho adonde apunta la mira.
func tirar_misiles(p: Peleador) -> void:
	if espera_misiles > 0.0 or cayendo or partida.red.es_cliente():
		return
	espera_misiles = ESPERA_MISILES
	for s in [-1.0, 1.0]:
		var boca: Vector3 = global_transform * Vector3(1.35 * s, 0.75, -1.2)
		var hacia := (p.punto_mira - boca).normalized()
		if hacia.dot(-global_basis.z) < 0.2:
			hacia = -global_basis.z
		partida.misiles.lanzar(p, boca, hacia)
		partida.sonar("bazooca", boca)

func canon() -> Vector3:
	return global_transform * Vector3(0, 0.35, -2.5)

func marcas() -> int:
	return int(cayendo) + ceili(maxf(0.0, espera_misiles)) * 2

func poner_marcas(m: int) -> void:
	espera_misiles = float(m / 2)
	if m % 2 and not cayendo:
		_t_cae = 0.0
	cayendo = m % 2 == 1

func _donde_humea() -> Vector3:
	return Vector3(0, 2.2, 0.8)

func _process(delta: float) -> void:
	super(delta)
	if _roto:
		_rotor.rotation = Vector3(0.12, _giro_rotor, 0.1)
		return
	var gira := conductor != null or cayendo
	if partida.red.es_cliente():
		potencia = move_toward(potencia, float(gira), delta / 1.3)
	_giro_rotor = fmod(_giro_rotor + (24.0 * potencia if not cayendo else 13.0) * delta, TAU)
	_rotor.rotation = Vector3(0, _giro_rotor, 0)
	if cayendo:
		_humo -= delta
		if _humo <= 0.0:
			_humo = 0.04
			partida.efectos.humo(global_transform * Vector3(0, 1.6, 2.0))
			partida.efectos.llama(global_transform * _donde_humea(), 1.4)
	var a := altura() if _sombra.visible else 0.0
	_sombra.global_transform = Transform3D(Basis(Vector3.UP, rumbo), global_position + Vector3.DOWN * (a - 0.05))
