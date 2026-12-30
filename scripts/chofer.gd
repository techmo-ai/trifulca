class_name Chofer
extends RefCounted
# Cómo usan los vehículos los bots: cuándo subirse, cómo manejar sin chocar, y cuándo bajarse.
const TOPE: Array[float] = [0.55, 0.78, 1.0] # parte de la velocidad máxima, según la dificultad
var b: Bot
var p: Peleador
var quiere: Auto = null # el vehículo al que está yendo a pie
var _t_quiere := 0.0
var _espera := 4.0 # no se sube de nuevo enseguida
var _quieto := 0.0
var _atras := 0.0
var _trabas := 0
var _lado := 1.0
var _libre := [99.0, 99.0, 99.0] # metros libres a la izquierda, adelante y a la derecha
var _t_mirar := 0.0
var _camino := PackedVector3Array()
var _t_camino := 0.0
var _lejos := 0.0
var _alto := 0.0

func _init(bot: Bot) -> void:
	b = bot
	p = bot.p

# Cada tanto: ¿conviene ir a buscar un vehículo?
func decidir(o: Peleador) -> void:
	if quiere and (not _sirve(quiere) or _t_quiere <= 0.0):
		quiere = null
		_espera = 5.0
	if quiere or p.auto or not p.partida.mapa.bots_manejan or _espera > 0.0 or p.estado != Peleador.E.NORMAL or o == null:
		return
	var mar := not p.partida.mapa.aguas.is_empty()
	if o.global_position.distance_to(p.global_position) < (14.0 if mar else 22.0):
		return
	var record := 70.0 if mar else 32.0
	for a in p.partida.autos:
		var d := a.global_position.distance_to(p.global_position)
		if d < record and _sirve(a) and absf(a.global_position.y - p.global_position.y) < (6.0 if mar else 2.5):
			record = d
			quiere = a
	_t_quiere = 20.0 if mar else 9.0
	if quiere == null:
		_espera = 2.0

func _sirve(a: Auto) -> bool:
	if not is_instance_valid(a) or not a.sano() or a.vida < a.VIDA_MAX * 0.35 or a.lugar_para(p) < 0:
		return false
	if a.conductor: # con otro, solo si es del equipo
		return a.conductor.aliado(p) and absf(a.rapidez) < 5.0
	return a.global_basis.y.y > 0.7

# Va caminando hasta el vehículo. Devuelve false si no hay ninguno.
func buscar(delta: float) -> bool:
	_espera -= delta
	_t_quiere -= delta
	if quiere == null or p.auto or not is_instance_valid(quiere):
		return false
	if quiere.cerca(p):
		quiere.subir(p)
		quiere = null
		_quieto = 0.0
		_trabas = 0
		_lejos = 0.0
		return p.auto != null
	b._caminar_a(quiere.global_position, delta)
	return true

func bajarse() -> void:
	_espera = randf_range(6.0, 11.0)
	p.soltar_ordenes()
	p.auto.bajar(p)

func manejar(delta: float) -> void:
	var v := p.auto
	var o := b._objetivo
	p.apuntar = false
	p.freno = false
	p.agachar = false
	p.mover = Vector2.ZERO
	if v is Helicoptero:
		_volar(v as Helicoptero, o, delta)
		return
	if p.artilla(): # buggy: persigue de costado y dispara para cualquier lado
		var q := p.partida.campana.maquina_para(p) if p.partida.campana.activa and p.equipo == 1 else null
		var blanco := Vector3.INF
		if q:
			blanco = q.centro()
		elif o and o.vivo():
			blanco = o.pecho()
		if blanco != Vector3.INF:
			var h := blanco - p.pecho()
			var lejos := Vector2(h.x, h.z).length()
			var meta := blanco
			if lejos < 26.0:
				meta += Vector3(-h.z, 0, h.x).normalized() * _lado * 20.0
			_seguir(v, Vector3(meta.x, v.global_position.y, meta.z), 0.85, delta)
			p.giro = lerp_angle(p.giro, atan2(-h.x, -h.z), minf(1.0, 9.0 * delta))
			p.punto_mira = blanco + b._punteria * h.length()
			p.atacar = lejos < 60.0 and (q != null or b._ve) and fmod(b._ciclo, 2.0) < 1.3
			return
	if o == null or not o.vivo():
		_seguir(v, p.partida.mapa.centro + Basis(Vector3.UP, v.rumbo) * Vector3(20, 0, -40), 0.5, delta)
		return
	var d := o.global_position - v.global_position
	var plano := Vector2(d.x, d.z).length()
	# Arriba de algo no lo va a alcanzar: se baja a buscarlo
	var en_tierra := v.flota and o.auto == null and not o.nadando and plano < 26.0 and absf(v.rapidez) < 6.0
	_lejos = _lejos + delta if absf(d.y) > 3.5 and plano < 18.0 or en_tierra else maxf(0.0, _lejos - delta)
	if _lejos > 2.5 or _trabas > 3 or (v.cerrado and v.vida < v.VIDA_MAX * 0.22) or v.pinchadas() > 2:
		bajarse()
		return
	var tope: float = p.partida.campana.nivel().manejo if p.partida.campana.activa else TOPE[p.partida.dificultad if p.partida.es_persona(o) else 2]
	if v is Barco and v.ocupantes().size() > 1 and plano < 30.0: # con tiradores a bordo, da vueltas
		_seguir(v, o.global_position + Vector3(-d.z, 0, d.x).normalized() * _lado * 16.0, 0.7, delta)
		return
	if v.cerrado: # le tira el auto encima, apuntando adonde va a estar
		var llega := clampf(plano / maxf(8.0, absf(v.rapidez)), 0.0, 1.4)
		_seguir(v, o.global_position + o.velocity * llega * 0.8, tope, delta)
		return
	# En la bici da vueltas alrededor, disparando
	var meta := o.global_position
	if plano < 20.0:
		meta += Vector3(-d.z, 0, d.x).normalized() * _lado * 13.0 - Vector3(d.x, 0, d.z).normalized() * 3.0
	_seguir(v, meta, maxf(0.7, tope), delta)
	var h := o.pecho() - p.pecho()
	p.giro = lerp_angle(p.giro, atan2(-h.x, -h.z), minf(1.0, 9.0 * delta))
	p.inclinacion = atan2(h.y, plano)
	p.punto_mira = o.pecho() + b._punteria * h.length()
	var n := p.partida.nivel_bots(p, p.partida.es_persona(o))
	p.atacar = b._ve and b._viendo > n.reaccion and plano < 45.0 and fmod(b._ciclo, n.rafaga + n.pausa) < n.rafaga

# Dobla hacia la meta, por el camino si está lejos, y esquiva lo que tiene adelante.
func _seguir(v: Auto, meta: Vector3, tope: float, delta: float) -> void:
	_t_camino -= delta
	var lejos := v.global_position.distance_to(meta)
	if _t_camino <= 0.0:
		_t_camino = randf_range(0.8, 1.2)
		_camino = (p.partida.rutas.camino_mar(v.global_position, meta) if v.flota else p.partida.rutas.camino(v.global_position, meta)) if lejos > 16.0 and not _recto(v, meta) else PackedVector3Array()
	while _camino.size() > 1 and _camino[0].distance_to(v.global_position) < 9.0 + absf(v.rapidez) * 0.25:
		_camino.remove_at(0)
	if _camino.size() > 1:
		meta = _camino[0]
	var l := v.to_local(meta)
	var ang := atan2(l.x, -l.z)
	var maximo := (v as Barco).tope if v is Barco else (24.0 if v is MotoAgua else 0.0)
	if maximo == 0.0:
		maximo = (Auto.VEL_MAX if v.cerrado else Bici.VEL_BICI) * p.partida.mapa.veloz
	if _atras > 0.0: # marcha atrás, doblando para el otro lado
		_atras -= delta
		p.mover = Vector2(-_lado, -1)
		return
	var x := clampf(ang * 2.2, -1.0, 1.0)
	var quiere_ir := maximo * tope * (1.0 - 0.55 * minf(1.0, absf(ang)))
	_mirar(v, delta)
	var frenada := absf(v.rapidez) * (1.1 if v.flota else 0.42) + 2.0
	if _libre[1] < 90.0 or (_libre[0] < frenada and x < 0.0) or (_libre[2] < frenada and x > 0.0):
		if _libre[1] < 90.0:
			x = -1.0 if _libre[0] > _libre[2] else 1.0
		else:
			x = 0.0
		quiere_ir = minf(quiere_ir, maxf(5.0, _libre[1] * 1.1))
	p.mover = Vector2(x, 1.0 if v.rapidez < quiere_ir else (-1.0 if v.rapidez > quiere_ir + 6.0 else 0.0))
	_quieto = _quieto + delta if absf(v.rapidez) < 1.5 else maxf(0.0, _quieto - delta * 2.0)
	if _quieto > 0.8:
		_quieto = 0.0
		_atras = 1.1
		_trabas += 1
		_lado = 1.0 if _libre[2] > _libre[0] else -1.0
	elif absf(v.rapidez) > 9.0 and _trabas > 0 and randf() < delta * 0.3:
		_trabas -= 1

func _recto(v: Auto, meta: Vector3) -> bool:
	var alto := Vector3.UP * (-0.3 if v.flota else 0.9)
	return absf(meta.y - v.global_position.y) < 2.0 and _rayo(v.global_position + alto, Vector3(meta.x, v.global_position.y, meta.z) + alto if v.flota else meta + alto) > 900.0

func _rayo(a: Vector3, c: Vector3) -> float:
	var r := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, c, 1))
	return 999.0 if r.is_empty() or (r.normal.y > 0.6 and not (p.auto and p.auto.flota)) else a.distance_to(r.position)

func _mirar(v: Auto, delta: float) -> void:
	_t_mirar -= delta
	if _t_mirar > 0.0:
		return
	_t_mirar = 0.07
	var desde := v.global_position + Vector3.UP * (-0.3 if v.flota else 0.9)
	var largo := 6.0 + absf(v.rapidez) * (1.4 if v.flota else 0.75)
	for k in 3:
		_libre[k] = _rayo(desde, desde + Basis(Vector3.UP, v.rumbo - (k - 1) * 0.32) * Vector3(0, 0, -largo))
	for s in [-1.0, 1.0]: # el ancho del vehículo
		var lado: Vector3 = Basis(Vector3.UP, v.rumbo) * Vector3(s * v._forma.shape.size.x * 0.55, 0, 0)
		_libre[1] = minf(_libre[1], _rayo(desde + lado, desde + lado + Basis(Vector3.UP, v.rumbo) * Vector3(0, 0, -largo)))

func _volar(h: Helicoptero, o: Peleador, delta: float) -> void:
	if h.cayendo or (h.vida < h.VIDA_MAX * 0.2 and h.altura() > 5.0):
		bajarse()
		return
	var piso := h.altura()
	if o == null or not o.vivo():
		p.freno = piso < 14.0
		return
	var d := o.global_position - h.global_position
	var plano := Vector2(d.x, d.z).length()
	_t_mirar -= delta
	if _t_mirar <= 0.0: # con algo adelante, sube
		_t_mirar = 0.2
		var desde := h.global_position + Vector3.UP
		_alto = 9.0 if _rayo(desde, desde + Vector3(d.x, 0, d.z).normalized() * 26.0) < 900.0 else maxf(0.0, _alto - 1.0)
	var falta := maxf(o.global_position.y + 13.0, h.global_position.y - piso + 9.0) + _alto - h.global_position.y
	p.freno = falta > 1.5
	p.agachar = falta < -3.0
	var canon := h.canon()
	var m := o.pecho() - canon
	p.giro = lerp_angle(p.giro, atan2(-m.x, -m.z), minf(1.0, 5.0 * delta))
	if _alto < 5.0:
		p.mover = Vector2(_lado * 0.6 if plano < 34.0 else 0.0, clampf((plano - 24.0) / 12.0, -1.0, 1.0))
	if randf() < delta * 0.25:
		_lado = -_lado
	var n := p.partida.nivel_bots(p, p.partida.es_persona(o))
	p.punto_mira = o.pecho() + b._punteria * m.length() * 1.3
	p.atacar = b._ve and b._viendo > n.reaccion and plano < 70.0 and fmod(b._ciclo, n.rafaga + n.pausa) < n.rafaga
	p.apuntar = p.atacar and plano > 14.0 and fmod(b._ciclo, 14.0) < 1.0
