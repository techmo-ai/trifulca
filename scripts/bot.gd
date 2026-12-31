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
var _camino := PackedVector3Array()
var _recalcular := 0.0
var _golpea := false
var _ardiendo := 0.0
var chofer: Chofer
var jefe: Jefe
var _sospecha := 0.0
var _parada := 0
var _t_parada := 0.0
var _a_pie := 0.0

func _ready() -> void:
	chofer = Chofer.new(self)
	jefe = Jefe.new(self)

# Enemigo de la campaña que recién aparece en este lugar.
func preparar() -> void:
	atacando = null
	_objetivo = null
	_meta = {}
	_pensar = 0.0
	_ve = false
	_viendo = 0.0
	_camino.clear()
	_recalcular = 0.0
	_sospecha = 0.0
	_parada = 0
	_t_parada = 0.0
	p.remove_meta("ronda") if p.has_meta("ronda") else null
	p.remove_meta("va") if p.has_meta("va") else null
	jefe.empezar()

# A veces, después de eliminar a alguien y si no hay nadie cerca, baila un rato.
func _festejar(delta: float) -> bool:
	if p.estado == Peleador.E.BAILE:
		p.mover = Vector2.ZERO
		var o := _cercano()
		if o == null or o.global_position.distance_to(p.global_position) > 9.0:
			return true
		p.bailarin = 0.01
		return true
	if not p.has_meta("festeja"):
		return false
	var t: float = p.get_meta("festeja") - delta
	p.set_meta("festeja", t)
	if t > 0.0:
		return false
	p.remove_meta("festeja")
	var o := _cercano()
	if p.auto or p.poder or p.estado != Peleador.E.NORMAL or (o and o.global_position.distance_to(p.global_position) < 9.0):
		return false
	p.mover = Vector2.ZERO
	p.pide_baile = true
	p.bailarin = 2.4
	return true

func _physics_process(delta: float) -> void:
	if not p.vivo() or p.partida.terminada:
		atacando = null
		_viendo = 0.0
		p.soltar_ordenes()
		return
	var c := p.partida.campana
	if c.activa:
		if c.en_cine or c.es_actor(p):
			p.soltar_ordenes()
			return
		if p.rol.has("jefe"):
			jefe.paso(delta)
			return
	# La dificultad es para cuidar a las personas: entre bots pelean siempre en serio.
	var persona := _objetivo != null and p.partida.es_persona(_objetivo)
	var n := p.partida.nivel_bots(p, persona)
	if p.estado == Peleador.E.MONTADO: # dirige el misil contra el más cercano
		var o := _cercano()
		if o:
			var h := o.pecho() - p.pecho()
			p.giro = atan2(-h.x, -h.z)
			p.inclinacion = atan2(h.y, Vector2(h.x, h.z).length())
		return
	if p.quema <= 0.0:
		_ardiendo = 0.0
	else: # rueda para apagarse; los más torpes tardan
		_ardiendo += delta
		if _ardiendo > 1.6 - n.tecnica * 2.0:
			p.rodar = true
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
	if _festejar(delta):
		return
	_viendo = _viendo + delta if _ve else 0.0
	if c.activa and p.rol.get("modo", "") == "guardia" and not c.alertado(p):
		_vigilar(delta)
		return
	if c.activa and (_vecino(delta) if p.rol.get("modo", "") == "vecino" else p.equipo == 1 and _acompanar_heroe(delta)):
		return
	if p.auto and not p.pasajero():
		chofer.manejar(delta)
		return
	if p.partida.robot():
		_contra_robot(p.partida.robot(), delta)
		return
	if chofer.buscar(delta):
		return
	if _objetivo == null or not _objetivo.vivo():
		atacando = null
		if c.activa:
			p.mover = Vector2.ZERO
		else:
			_caminar_a(_meta.pos if _meta else p.partida.mapa.centro, delta)
		return
	var d := _objetivo.pecho() - p.pecho()
	var plano := Vector2(d.x, d.z).length()
	var melee: bool = Armas.LISTA[p.arma].melee
	if _meta and (plano > 5.0 or not _ve):
		_caminar_a(_meta.pos, delta)
		return
	if not _ve and (plano > 2.5 or absf(d.y) > 1.5): # no lo ve: va por el camino
		_caminar_a(_objetivo.global_position, delta)
		return
	p.punto_mira = _objetivo.pecho() + _punteria * d.length()
	if p.arma == Armas.LANZAGRANADAS: # tira por arriba, para que la curva llegue
		p.punto_mira.y += plano * plano * Misiles.GRANADA_CAE / (2.0 * Misiles.GRANADA_VEL * Misiles.GRANADA_VEL) - plano * 2.0 / Misiles.GRANADA_VEL - 0.5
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
		p.mover = Vector2(_lado * 0.8, clampf((plano - ({Armas.ESCOPETA: 5.0, Armas.LANZALLAMAS: 4.0}.get(p.arma, 9.0))) / 4.0, -1, 1)) if _ve else Vector2(0, 1)
		p.agachar = listo and n.tecnica > 0.2 and plano > 6.0 and fmod(_ciclo, 6.0) < 1.4
		p.atacar = listo and _ve and fmod(_ciclo, n.rafaga + n.pausa) < n.rafaga
	p.correr = plano > 7.0 and not p.atacar
	_destrabar(delta)
	_cuidar_borde()

# Todos contra el robot: le dan vueltas a tiro, salen de abajo y le apuntan a lo que se rompe.
func _contra_robot(g: Gigante, delta: float) -> void:
	p.correr = true
	if _esquivar():
		return
	if _meta:
		_caminar_a(_meta.pos, delta)
		return
	p.elegir_slot(3 if p.slots[3] >= 0 and p.balas[p.slots[3]] + p.reservas[p.slots[3]] > 0 else 2)
	var d := g.global_position - p.global_position
	d.y = 0.0
	if d.length() > 46.0 or d.length() < 20.0:
		_caminar_a(g.global_position - d.normalized() * 32.0, delta)
	else:
		p.mover = Vector2(_lado * 0.8, 0)
		p.correr = false
	var q := g.blanco(p.pecho())
	d = q - p.pecho()
	if d.length() > 75.0:
		return
	var hacia := atan2(-d.x, -d.z)
	p.mover = p.mover.rotated(hacia - p.giro)
	p.giro = hacia
	p.inclinacion = atan2(d.y, Vector2(d.x, d.z).length())
	p.punto_mira = q + _punteria * d.length()
	p.atacar = fmod(_ciclo, 1.8) < 1.1

# Vecino: se queda agachado hasta que lo mandan a un lugar.
func _vecino(delta: float) -> bool:
	if p.has_meta("va"):
		_caminar_a(p.get_meta("va"), delta)
	else:
		p.soltar_ordenes()
		p.agachar = true
	return true

# Compañero de la campaña: levanta a los caídos y no se separa de las personas.
func _acompanar_heroe(delta: float) -> bool:
	var c := p.partida.campana
	if _esquivar():
		return true
	var caido := c.a_levantar(p)
	if caido and p.auto and not p.pasajero(): # manejando: se acerca, y se baja a levantarlo
		p.atacar = false
		if caido.global_position.distance_to(p.global_position) > 9.0:
			chofer._seguir(p.auto, caido.global_position, 0.7, delta)
		else:
			p.soltar_ordenes()
			p.auto.bajar(p)
		return true
	if caido:
		if caido.global_position.distance_to(p.global_position) > 1.4:
			_caminar_a(caido.global_position, delta)
		else:
			p.mover = Vector2.ZERO
			p.agachar = true
		return true
	var guia := c.lider(p)
	if guia == null:
		return false
	if guia.auto and p.auto == null: # va con la persona, si hay lugar
		_a_pie += delta
		if guia.auto.lugar_para(p) > 0 and (guia.auto.cerca(p) or _a_pie > 3.0):
			guia.auto.subir(p)
			return true
	else:
		_a_pie = 0.0
	if p.auto and p.auto != guia.auto:
		p.auto.bajar(p)
		return true
	if c.estado.sigilo and not c.estado.alarma: # callado y pegado a la persona
		if guia.global_position.distance_to(p.global_position) > 3.0:
			_caminar_a(guia.global_position, delta)
			p.correr = guia.global_position.distance_to(p.global_position) > 9.0
		else:
			p.mover = Vector2.ZERO
		p.agachar = guia.agachado
		return true
	var q := c.maquina_para(p)
	if q and (_objetivo == null or not _objetivo.vivo() or not _ve or _ciclo - floorf(_ciclo / 8.0) * 8.0 < 4.5) and guia.global_position.distance_to(p.global_position) < 24.0:
		_romper(q, delta)
		return true
	var lejos := guia.global_position.distance_to(p.global_position)
	if lejos > 45.0 and p.auto == null: # se perdió
		p.global_position = c.lugar_libre(guia.global_position, 2.0, 5.0)
		p.velocity = Vector3.ZERO
		return true
	if lejos > 20.0 or _objetivo == null or not _objetivo.vivo() or _objetivo.global_position.distance_to(p.global_position) > 32.0:
		atacando = null
		if lejos > 4.0:
			_caminar_a(guia.global_position, delta)
		else:
			p.mover = Vector2.ZERO
		return true
	return false

func _romper(q: Maquina, delta: float) -> void:
	var d := q.centro() - p.pecho()
	var r := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.pecho(), q.centro(), 1 | 4, [p.auto.get_rid()] if p.auto else []))
	var a_tiro: bool = r and r.collider == q
	if p.auto == null and (not a_tiro or d.length() > 22.0):
		_caminar_a(q.centro() if q.auto == null else q.global_position, delta)
	else:
		p.mover = Vector2(_lado * 0.6, 0)
	if p.slots[3] >= 0 and p.balas[p.slots[3]] + p.reservas[p.slots[3]] > 0 and p.slots[3] != Armas.LANZAGRANADAS:
		p.elegir_slot(3)
	else:
		p.elegir_slot(2)
	p.giro = lerp_angle(p.giro, atan2(-d.x, -d.z), minf(1.0, 8.0 * delta))
	p.inclinacion = atan2(d.y, Vector2(d.x, d.z).length())
	p.punto_mira = q.centro() + _punteria * d.length()
	p.atacar = a_tiro and fmod(_ciclo, 1.4) < 0.9

# Guardia tranquilo: hace su ronda y mira. Ve lejos si uno está parado, y poco si está agachado.
func _vigilar(delta: float) -> void:
	var c := p.partida.campana
	p.correr = false
	p.mover = Vector2.ZERO
	p.elegir_slot(2 if p.slots[2] >= 0 else 1)
	var visto: Peleador = null
	for h in c.heroes():
		if not h.vivo() or not p.partida.es_persona(h):
			continue
		var d := h.global_position - p.global_position
		var largo := Conos.LARGO_AGACHADO if h.agachado else Conos.LARGO
		var plano := Vector3(d.x, 0, d.z)
		var frente := Basis(Vector3.UP, p.giro) * Vector3.FORWARD
		var ve := plano.length() < largo and absf(d.y) < 4.0 and frente.angle_to(plano) < Conos.ABRE
		var oye: bool = not h.agachado and plano.length() < (6.5 if h.correr and h.velocity.length() > 5.0 else 1.6) and absf(d.y) < 2.0
		if (ve and p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.ojo(), h.pecho(), 1)).is_empty()) or oye:
			visto = h
			_sospecha += delta * lerpf(3.2, 1.1, clampf(plano.length() / largo, 0.0, 1.0))
			break
	if visto:
		if _sospecha >= 1.0:
			c.vieron(p)
	else:
		_sospecha = maxf(0.0, _sospecha - delta * 0.35)
	if _sospecha > 0.25: # se da vuelta a mirar
		if visto:
			var d := visto.global_position - p.global_position
			p.giro = lerp_angle(p.giro, atan2(-d.x, -d.z), minf(1.0, 3.0 * delta))
		return
	var ronda: Array = p.get_meta("ronda", [p.global_position])
	var meta: Vector3 = ronda[_parada % ronda.size()]
	if Vector2(meta.x - p.global_position.x, meta.z - p.global_position.z).length() > 0.9:
		_caminar_a(meta, delta)
		p.mover *= 0.42
		p.correr = false
		p.saltar = false
		return
	_t_parada += delta
	p.giro += cos(_t_parada * TAU / 3.4) * 1.1 * delta # mira para los dos lados
	if _t_parada > 3.4:
		_t_parada = 0.0
		_parada += 1

# Sale de los círculos rojos y del camino de un jefe que embiste.
func _esquivar() -> bool:
	var c := p.partida.campana
	var m := c.marcas.adentro(p.global_position)
	var sale := Vector3.ZERO
	if m and m.t > 0.25:
		sale = p.global_position - m.pos
	else:
		for o in p.partida.peleadores:
			if o.estado == Peleador.E.EMBISTE and o.vivo():
				var d := p.global_position - o.global_position
				var ancho := o._dir.cross(Vector3.UP).dot(d)
				if d.length() < 11.0 and o._dir.dot(d) > 0.0 and absf(ancho) < 2.6:
					sale = o._dir.cross(Vector3.UP) * (1.0 if ancho >= 0.0 else -1.0)
	if sale == Vector3.ZERO: # fuego y ácido en el piso
		for z in p.partida.rompibles.zonas:
			var d: Vector3 = p.global_position - z.pos
			if absf(d.y) < 1.5 and Vector2(d.x, d.z).length() < z.radio + 0.5:
				sale = d if Vector2(d.x, d.z).length() > 0.1 else Vector3.RIGHT
				break
	if sale == Vector3.ZERO:
		return false
	sale.y = 0
	var l := Basis(Vector3.UP, p.giro).inverse() * (sale.normalized() if sale.length() > 0.05 else Vector3.RIGHT)
	p.mover = Vector2(l.x, -l.z)
	p.correr = true
	p.rodar = p.espera_rodar <= 0.0
	return true

func _cercano() -> Peleador:
	var mejor: Peleador = null
	for o in p.partida.peleadores:
		if o != p and o.vivo() and not p.aliado(o) and (mejor == null or p.global_position.distance_to(o.global_position) < p.global_position.distance_to(mejor.global_position)):
			mejor = o
	return mejor

# En pelea no camina hacia el vacío ni hacia el ácido.
func _cuidar_borde() -> void:
	if not p.is_on_floor() or p.mover == Vector2.ZERO:
		return
	var paso := p._hacia_ordenes().normalized()
	if _piso_seguro(p.global_position + paso * 1.3):
		return
	p.mover = Vector2(0, -0.6) if _piso_seguro(p.global_position - paso * 1.0) and absf(p.mover.x) < 0.3 else Vector2.ZERO
	p.saltar = false
	p.rodar = false
	_patea = 0.0
	_lado = -_lado

func _piso_seguro(donde: Vector3) -> bool:
	if p.partida.mapa.agua_en(donde + Vector3.DOWN * 2.5) > -100.0:
		return true
	var q := PhysicsRayQueryParameters3D.create(donde + Vector3.UP * 0.6, donde + Vector3.DOWN * 4.6, 1)
	var r := p.get_world_3d().direct_space_state.intersect_ray(q)
	return not r.is_empty() and p.partida.mapa.peligro_en(r.position + Vector3.UP * 0.3) == ""

func _caminar_a(pos: Vector3, delta: float) -> void:
	if _meta and _meta.tipo in Objetos.CAJAS and pos == _meta.pos and p.global_position.distance_to(pos) < 1.9: # la rompe a golpes
		p.mover = Vector2.ZERO
		p.giro = atan2(p.global_position.x - pos.x, p.global_position.z - pos.z)
		p.elegir_slot(1)
		p.atacar = p.espera_ataque <= 0.0
		return
	_recalcular -= delta
	if _recalcular <= 0.0 or (_camino.is_empty() and _recalcular < 0.7):
		_recalcular = randf_range(0.9, 1.3)
		_camino = p.partida.rutas.camino(p.global_position, pos)
	while _camino.size() > 1:
		var w := _camino[0] - p.global_position
		var sig := _camino[1] - p.global_position
		var plano_w := Vector2(w.x, w.z).length()
		if (plano_w < 0.8 and absf(w.y) < 1.5) or (Vector2(sig.x, sig.z).length() < Vector2(_camino[1].x - _camino[0].x, _camino[1].z - _camino[0].z).length() * 0.8 and absf(sig.y) < 1.0):
			_camino.remove_at(0)
		else:
			break
	var final := pos
	if _camino.size() > 1:
		pos = _camino[0]
	var d := pos - p.global_position
	if Vector2(d.x, d.z).length() < 0.6 and final == pos:
		p.mover = Vector2.ZERO
		return
	p.giro = lerp_angle(p.giro, atan2(-d.x, -d.z), minf(1.0, 9.0 * delta))
	p.inclinacion = 0.0
	p.mover = Vector2(0, 1)
	p.correr = final.distance_to(p.global_position) > 3.0 and p.partida.mapa.escalera_en(p.global_position).is_empty()
	# Si se está por pasar del borde frena, y si ya está en la orilla vuelve a lo firme
	if p.is_on_floor() and p.partida.mapa.escalera_en(p.global_position).is_empty():
		var paso := Vector3(d.x, 0, d.z).normalized()
		if not _piso_seguro(p.global_position + paso * 1.6):
			p.correr = false
		if not _piso_seguro(p.global_position + paso * 0.6):
			_recalcular = 0.0
			var f := p.partida.rutas.firme(p.global_position) - p.global_position
			if Vector2(f.x, f.z).length() > 0.3:
				d = f
				p.giro = atan2(-d.x, -d.z)
	if d.y > 0.45 and d.y < 1.5 and Vector2(d.x, d.z).length() < 1.7 and p.is_on_wall() or p.partida.mapa.costado and d.y > 1.2 and absf(d.x) < 1.7:
		p.saltar = true
	if p.partida.mapa.costado and p.is_on_wall() and d.y < 1.2 and p.is_on_floor(): # un vidrio o un tabique en el camino
		p.elegir_slot(1)
		p.atacar = p.espera_ataque <= 0.0
	_destrabar(delta)

func _destrabar(delta: float) -> void:
	if not p.partida.mapa.escalera_en(p.global_position).is_empty():
		_trabado = 0.0
		return
	if _desvio > 0.0:
		p.mover = Vector2(_lado, 0.3)
		if _golpea and Armas.LISTA[p.arma].melee:
			p.atacar = true
	var v := Vector2(p.velocity.x, p.velocity.z).length()
	_trabado = _trabado + delta if v < 1.2 and p.mover.length() > 0.5 and p.estado == Peleador.E.NORMAL else 0.0
	if _trabado > 0.35:
		_trabado = 0.0
		_desvio = randf_range(0.6, 1.4)
		_lado = -_lado
		p.saltar = true
		_golpea = randf() < 0.5 # quizás lo que lo traba se puede romper
		_recalcular = 0.0
		_cuidar_borde()

# Por equipos, se sube con un compañero que maneja y dispara desde ahí.
func _acompanar() -> void:
	if p.auto:
		if not p.pasajero() and not p.partida.mapa.bots_manejan: # se quedó con el volante
			p.auto.bajar(p)
		return
	if not p.partida.con_equipos or p.estado != Peleador.E.NORMAL:
		return
	for a in p.partida.autos:
		if a.conductor and p.partida.es_persona(a.conductor) and a.conductor.aliado(p) and absf(a.rapidez) < 5.0 and a.cerca(p):
			a.subir(p)
			return

func _decidir(n: Dictionary) -> void:
	_acompanar()
	# Rival: el más cercano, evitando ir todos contra el mismo
	_objetivo = null
	var mejor := INF
	for o in p.partida.peleadores:
		if o == p or not o.vivo() or p.aliado(o) or (p.partida.campana.activa and not p.partida.campana.blanco(o)):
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
		if (w == Armas.BAZOOCA and dist < 7.0) or (w == Armas.LANZAGRANADAS and (dist < 6.0 or dist > 24.0)) or (w == Armas.ESCOPETA and dist > 18.0 and p.slots[2] >= 0) or (w == Armas.LANZALLAMAS and dist > 11.0 and p.slots[2] >= 0):
			continue
		if w >= 0 and p.balas[w] + p.reservas[w] > 0:
			con_balas = s
			break
	# Objeto que le conviene buscar
	_meta = {}
	var cerca := 20.0
	for o in p.partida.objetos.lista if p.rol.is_empty() else []:
		if p.poder and o.tipo != Objetos.BOTIQUIN:
			continue
		var sirve: bool = true if o.tipo in Objetos.PODERES else (p.libre(3) or p.libre(1)) if o.tipo in Objetos.CAJAS else p.vida < 45 if o.tipo == Objetos.BOTIQUIN else (con_balas == 1 if o.tipo == Objetos.MUNICION else p.chaleco < 20 if o.tipo == Objetos.CHALECO else p.libre(Armas.LISTA[o.tipo].slot))
		var lejos: float = p.global_position.distance_to(o.pos)
		if sirve and lejos < cerca and absf(o.pos.y - p.global_position.y) < 1.5:
			cerca = lejos
			_meta = o
	if not p.partida.campana.activa:
		chofer.decidir(_objetivo)
	if _objetivo == null:
		return
	if dist < 2.8 or con_balas == 1:
		p.elegir_slot(1)
	else:
		p.elegir_slot(con_balas)
	var q := PhysicsRayQueryParameters3D.create(p.pecho(), _objetivo.pecho(), 1)
	var vidrio := p.get_world_3d().direct_space_state.intersect_ray(q).get("collider") as Pieza
	if vidrio and vidrio.tipo == Pieza.T.VIDRIO: # a través del vidrio también ve
		q.exclude = [vidrio.get_rid()]
	_ve = p.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
	var persona := p.partida.es_persona(_objetivo)
	atacando = _objetivo if _ve and (not persona or p.partida.atacantes(_objetivo, self) < p.partida.nivel_bots(p, true).juntos) else null
	var e: float = p.partida.nivel_bots(p, true).error if persona else 0.03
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
