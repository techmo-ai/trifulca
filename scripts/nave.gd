class_name Nave
extends Auto
# Lo que vuela solo en la campaña. Sus partes son Maquinas ("en" en Mapa.maquinas): cuando se rompen todas, se cae.
# Mientras no aparece está guardada en su lugar, sin dibujarse ni chocar.
const DATOS := {
	Clase.HALCON: {"nombre": "El Halcón", "chasis": "halcon", "tam": Vector3(2.4, 2.4, 7.0), "alto": 9.0, "radio": 20.0, "vel": 13.0, "dano": 5, "cada": 0.12, "tira": 1.1, "pausa": 1.9, "bomba": 4.6, "sonido": "minigun"},
	Clase.PLATILLO: {"nombre": "platillo", "chasis": "platillo", "tam": Vector3(5.4, 1.6, 5.4), "alto": 11.0, "radio": 19.0, "vel": 15.0, "dano": 4, "cada": 0.16, "tira": 0.9, "pausa": 2.3, "bomba": 0.0, "sonido": "laser"},
	Clase.MADRE: {"nombre": "La nave madre", "chasis": "madre", "tam": Vector3(30, 5.0, 30), "alto": 24.0, "radio": 1.0, "vel": 6.0, "dano": 4, "cada": 0.16, "tira": 0.9, "pausa": 3.4, "bomba": 4.4, "sonido": "laser"},
}
var d := {}
var andando := false
var cayendo := false
var alrededor := Vector3.INF # si está puesto, gira alrededor de ese punto y no de los héroes
var quieta := Vector3.INF # o se queda ahí
var tranquila := false # vuela sin atacar
var rendida := false # ya cayó
var _ang := 0.0
var _ciclo := 0.0
var _t_tira := 0.0
var _t_bomba := 3.0
var _rotor: MeshInstance3D
var _gira := 0.0
var _suena := 0.0

func _armar() -> void:
	d = DATOS[clase]
	nombre = d.nombre
	VIDA_MAX = 9999
	masa = 40.0
	asientos = []
	ruedas = []
	vida_rueda = []
	collision_mask = 0
	_forma.shape.size = d.tam
	_forma.position.y = d.tam.y * 0.5
	_poner_chasis(d.chasis)
	_chasis.visibility_range_end = 0.0
	if clase == Clase.HALCON:
		_rotor = Chapa.malla("rotor")
		_rotor.position = Vector3(0, 2.75, 0)
		_rotor.scale = Vector3.ONE * 1.25
		_chasis.add_child(_rotor)
	_sombra = Util.sombra(self, Vector2(d.tam.x, d.tam.z) * 1.6)
	_ang = float(primera_rueda)

func reponer() -> void:
	super()
	andando = false
	cayendo = false
	rendida = false
	tranquila = false
	quieta = Vector3.INF
	alrededor = Vector3.INF
	_t_bomba = 4.0
	_ciclo = 0.0
	_ver()

func salir(desde: Vector3) -> void:
	reponer()
	global_position = desde
	andando = true
	_ver()

func _ver() -> void:
	visible = andando
	collision_layer = 4 if andando else 0
	for q in find_children("*", "Maquina", false, false):
		q.collision_layer = 4 if andando else 0

func sano() -> bool:
	return andando

func mostrar() -> void:
	pass

func lugar_para(_p: Peleador) -> int:
	return -1

func partes() -> Array:
	return partida.campana.maquinas.filter(func(q): return q.auto == self)

# Donde le peguen, lo siente una de sus partes.
func danar(cantidad: int, autor: Peleador) -> void:
	for q: Maquina in partes():
		if q.sana():
			q.danar(cantidad, autor)
			return

func pinchar(_rueda: int, _dano: int) -> void:
	pass

func impulso(_v: Vector3, _donde: Vector3) -> void:
	pass

func medio() -> Vector3:
	return global_transform * Vector3(0, d.tam.y * 0.5, 0)

func _physics_process(delta: float) -> void:
	if not andando:
		return
	_tiempo += delta
	var c := partida.campana
	if cayendo:
		_caer(delta)
		return
	var partes_ := partes()
	if partes_ and not partes_.any(func(q): return q.sana()):
		if clase == Clase.MADRE: # a esta no la tiran: se queda sin escudo
			rendida = true
			tranquila = true
			return
		cayendo = true
		velocity.y = 2.0
		return
	var o := c.cercano(global_position)
	if o == null:
		return
	var meta := quieta
	if meta == Vector3.INF:
		var base := alrededor if alrededor != Vector3.INF else o.global_position
		_ang += delta * d.vel / d.radio * 0.8
		meta = base + Vector3(cos(_ang) * d.radio, d.alto + sin(_tiempo * 0.9) * 1.5, sin(_ang) * d.radio)
	var falta := meta - global_position
	velocity = velocity.move_toward(falta.limit_length(1.0) * minf(d.vel, falta.length() * 1.6), 16.0 * delta)
	global_position += velocity * delta
	rapidez = velocity.length()
	var h := o.global_position - global_position
	rumbo = rumbo + 0.12 * delta if clase == Clase.MADRE else rotate_toward(rumbo, atan2(-h.x, -h.z), 1.8 * delta)
	var l := Basis(Vector3.UP, rumbo).inverse() * velocity
	basis = Basis(Vector3.UP, rumbo) * Basis.from_euler(Vector3(clampf(l.z * 0.016, -0.3, 0.3), 0, clampf(-l.x * 0.02, -0.3, 0.3)))
	if tranquila or c.en_cine:
		return
	_atacar(o, delta)

func _atacar(o: Peleador, delta: float) -> void:
	var c := partida.campana
	_ciclo += delta
	_t_tira -= delta
	if fmod(_ciclo, d.tira + d.pausa) < d.tira and _t_tira <= 0.0 and o.global_position.distance_to(global_position) < 70.0:
		_t_tira = d.cada
		var sin: Array[RID] = [get_rid()]
		for q in partes():
			sin.append(q.get_rid())
		c.tirar(global_transform * Vector3(0, -0.6, 0) if clase != Clase.HALCON else global_transform * Vector3(0, 0.3, -d.tam.z * 0.4), o.pecho() + o.velocity * 0.08, d.dano, sin, 0.05)
	_t_bomba -= delta
	if _t_bomba <= 0.0 and d.bomba > 0.0:
		_t_bomba = d.bomba
		for k in 3:
			var p := o.global_position + o.velocity * 0.5 + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)) * k
			c.bomba(c.piso(p), 3.0, 1.3 + 0.2 * k, 34)

func _caer(delta: float) -> void:
	velocity = velocity.move_toward(Vector3(velocity.x * 0.6, -18.0, velocity.z * 0.6), 12.0 * delta)
	global_position += velocity * delta
	rumbo += 4.0 * delta
	basis = Basis(Vector3.UP, rumbo) * Basis(Vector3.RIGHT, -0.5)
	var suelo := partida.mapa.agua_en(global_position)
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 3.0, global_position + Vector3.DOWN * 3.0, 1))
	if r or global_position.y < suelo or global_position.y < -8.0:
		partida.explotar(global_position + Vector3.UP, 5.0, 30, null, 2.6)
		reponer()
		rendida = true

func marcas() -> int:
	return int(andando) + int(cayendo) * 2

func poner_marcas(m: int) -> void:
	cayendo = m & 2
	if andando != bool(m & 1):
		andando = m & 1
		_ver()

func _process(delta: float) -> void:
	if not andando:
		return
	_sombra.visible = false
	_gira = fmod(_gira + 24.0 * delta, TAU)
	if _rotor:
		_rotor.rotation = Vector3(0, _gira, 0)
	_humo -= delta
	if cayendo and _humo <= 0.0:
		_humo = 0.04
		partida.efectos.humo(medio())
		partida.efectos.llama(medio(), 1.5)
