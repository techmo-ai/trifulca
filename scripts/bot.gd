class_name Bot
extends Node
# Bot: busca armas, pelea y se cubre. La dificultad cambia su puntería y sus reflejos.
const NIVELES: Array[Dictionary] = [
	{"nombre": "fácil", "error": 0.1, "reaccion": 0.9, "rafaga": 0.35, "pausa": 1.3, "juntos": 1, "dano": 0.6, "tecnica": 0.1},
	{"nombre": "normal", "error": 0.065, "reaccion": 0.55, "rafaga": 0.6, "pausa": 0.8, "juntos": 2, "dano": 0.85, "tecnica": 0.25},
	{"nombre": "difícil", "error": 0.035, "reaccion": 0.28, "rafaga": 1.1, "pausa": 0.4, "juntos": 3, "dano": 1.0, "tecnica": 0.45},
]
var p: Peleador
var atacando: Peleador = null # a quién ataca ahora: así los demás no se amontonan
var _objetivo: Peleador
var _meta := {} # objeto que va a buscar
var _pensar := 0.0
var _ve := false
var _viendo := 0.0
var _lado := 1.0
var _desvio := 0.0
var _trabado := 0.0
var _punteria := Vector3.ZERO
var _ciclo := 0.0
var _patea := 0.0

func _physics_process(delta: float) -> void:
	if not p.vivo() or p.partida.terminada:
		atacando = null
		_viendo = 0.0
		p.soltar_ordenes()
		return
	# La dificultad es para cuidar a las personas: entre bots pelean siempre en serio.
	var persona := _objetivo != null and p.partida.es_persona(_objetivo)
	var n := NIVELES[p.partida.dificultad if persona else 2]
	if p.estado == Peleador.E.MONTADO: # dirige el misil contra el más cercano
		var o := _cercano()
		if o:
			var h := o.pecho() - p.pecho()
			p.giro = atan2(-h.x, -h.z)
			p.inclinacion = atan2(h.y, Vector2(h.x, h.z).length())
		return
	_pensar -= delta
	_desvio -= delta
	_patea -= delta
	_ciclo += delta
	if _pensar <= 0.0:
		_pensar = randf_range(0.25, 0.45)
		_decidir(n)
	p.atacar = false
	p.apuntar = false
	p.agachar = false
	_viendo = _viendo + delta if _ve else 0.0
	if _objetivo == null or not _objetivo.vivo():
		atacando = null
		_caminar_a(_meta.pos if _meta else Vector3.ZERO, delta)
		return
	var d := _objetivo.pecho() - p.pecho()
	var plano := Vector2(d.x, d.z).length()
	var melee: bool = Armas.LISTA[p.arma].melee
	if _meta and (plano > 5.0 or not _ve):
		_caminar_a(_meta.pos, delta)
		return
	p.punto_mira = _objetivo.pecho() + _punteria * d.length()
	p.giro = lerp_angle(p.giro, atan2(-d.x, -d.z), minf(1.0, 9.0 * delta))
	p.inclinacion = atan2(d.y, plano)
	var listo: bool = _viendo > n.reaccion and atacando != null
	if melee:
		p.mover = Vector2(_lado * 0.5, 1.0) if plano > 1.7 else Vector2(_lado * 0.6, 0)
		if atacando == null and plano < 4.5: # espera su turno dando vueltas
			p.mover = Vector2(_lado, -0.2)
		if _patea > 0.0:
			p.atacar = not p.is_on_floor()
			p.mover = Vector2(0, 1)
		elif listo and plano < 2.4:
			p.atacar = fmod(_ciclo, n.rafaga + n.pausa) < n.rafaga
			p.apuntar = not p.atacar and randf() < n.tecnica
	else:
		p.mover = Vector2(_lado * 0.8, clampf((plano - (5.0 if p.arma == Armas.ESCOPETA else 9.0)) / 4.0, -1, 1)) if _ve else Vector2(0, 1)
		p.agachar = listo and n.tecnica > 0.2 and plano > 6.0 and fmod(_ciclo, 6.0) < 1.4
		p.atacar = listo and _ve and fmod(_ciclo, n.rafaga + n.pausa) < n.rafaga
	p.correr = plano > 7.0 and not p.atacar
	_destrabar(delta)

func _cercano() -> Peleador:
	var mejor: Peleador = null
	for o in p.partida.peleadores:
		if o != p and o.vivo() and (mejor == null or p.global_position.distance_to(o.global_position) < p.global_position.distance_to(mejor.global_position)):
			mejor = o
	return mejor

func _caminar_a(pos: Vector3, delta: float) -> void:
	var d := pos - p.global_position
	if Vector2(d.x, d.z).length() < 0.6:
		p.mover = Vector2.ZERO
		return
	p.giro = lerp_angle(p.giro, atan2(-d.x, -d.z), minf(1.0, 9.0 * delta))
	p.inclinacion = 0.0
	p.mover = Vector2(0, 1)
	p.correr = d.length() > 3.0
	_destrabar(delta)

func _destrabar(delta: float) -> void:
	if _desvio > 0.0:
		p.mover = Vector2(_lado, 0.3)
	var v := Vector2(p.velocity.x, p.velocity.z).length()
	_trabado = _trabado + delta if v < 1.2 and p.mover.length() > 0.5 and p.estado == Peleador.E.NORMAL else 0.0
	if _trabado > 0.35:
		_trabado = 0.0
		_desvio = randf_range(0.6, 1.4)
		_lado = -_lado
		p.saltar = true

func _decidir(n: Dictionary) -> void:
	# Rival: el más cercano, evitando ir todos contra el mismo
	_objetivo = null
	var mejor := INF
	for o in p.partida.peleadores:
		if o == p or not o.vivo():
			continue
		var costo := p.global_position.distance_to(o.global_position) + 7.0 * p.partida.atacantes(o, self)
		if costo < mejor:
			mejor = costo
			_objetivo = o
	# Arma: la mejor que tenga balas
	var con_balas := 1
	var dist := p.global_position.distance_to(_objetivo.global_position) if _objetivo else INF
	for s in [3, 2]:
		var w := p.slots[s]
		# La bazooca de cerca lo vuela a él; la escopeta de lejos no sirve.
		if (w == Armas.BAZOOCA and dist < 7.0) or (w == Armas.ESCOPETA and dist > 18.0 and p.slots[2] >= 0):
			continue
		if w >= 0 and p.balas[w] + p.reservas[w] > 0:
			con_balas = s
			break
	# Objeto que le conviene buscar
	_meta = {}
	var cerca := 16.0
	for o in p.partida.objetos.lista:
		var sirve: bool = p.vida < 45 if o.tipo == Objetos.BOTIQUIN else (con_balas == 1 if o.tipo == Objetos.MUNICION else p.libre(Armas.LISTA[o.tipo].slot))
		var lejos: float = p.global_position.distance_to(o.pos)
		if sirve and lejos < cerca and absf(o.pos.y - p.global_position.y) < 1.5:
			cerca = lejos
			_meta = o
	if _objetivo == null:
		return
	if dist < 2.8 or con_balas == 1:
		p.elegir_slot(1)
	else:
		p.elegir_slot(con_balas)
	var q := PhysicsRayQueryParameters3D.create(p.pecho(), _objetivo.pecho(), 1)
	_ve = p.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
	var persona := p.partida.es_persona(_objetivo)
	atacando = _objetivo if _ve and (not persona or p.partida.atacantes(_objetivo, self) < NIVELES[p.partida.dificultad].juntos) else null
	var e: float = NIVELES[p.partida.dificultad].error if persona else 0.03
	_punteria = Vector3(randfn(0, e), randfn(0, e * 0.7), randfn(0, e))
	if randf() < 0.15:
		_lado = -_lado
	if atacando and p.is_on_floor() and randf() < n.tecnica:
		if Armas.LISTA[p.arma].melee and dist > 2.5 and dist < 4.5:
			p.saltar = true
			_patea = 0.5
		elif dist > 2.0 and dist < 5.0 and p.correr:
			p.rodar = true
	elif _ve and randf() < n.tecnica * 0.2:
		p.rodar = true
