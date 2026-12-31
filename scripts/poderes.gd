class_name Poderes
# Los tres poderes que se encuentran en la Ciudad, y el choclo de la Granja, que agranda sin cambiar el aspecto. Duran hasta morir y reemplazan a las armas.
# El Boleador revolea sogas y se hamaca de los edificios, el Colibrí vuela y tira rayos, y el Mamut es enorme.
# Lo que mueve al que los tiene se calcula igual en su PC y en el servidor; lo que le hace a los demás, solo en el servidor.
enum { NADA, BOLEADOR, COLIBRI, MAMUT, GRANDOTE }
const E := Peleador.E
const PRIMERO := 103 # el tipo de objeto del Boleador; los otros siguen (ver Objetos)
# salto: velocidad al despegar. sigue: cuánto conserva en el aire de lo que venía rápido.
const DATOS := {
	BOLEADOR: {"nombre": "El Boleador", "estilo": "BOLEADOR", "vida": 170, "vel": 1.35, "fuerza": 2.0, "salto": 14.0, "sigue": 27.0,
		"ayuda": "Clic derecho (mantener): hamacarse   |   Q: bolear y atar   |   R: enlazar, y de nuevo para lanzar"},
	COLIBRI: {"nombre": "El Colibrí", "estilo": "COLIBRI", "vida": 190, "ignifugo": true, "fuerza": 1.0, "salto": 8.5, "sigue": 9.0,
		"ayuda": "Espacio en el aire: volar   |   Shift: embestir   |   Ctrl: bajar   |   Clic: rayos   |   Clic derecho: rayo fuerte"},
	MAMUT: {"nombre": "El Mamut", "estilo": "MAMUT", "vida": 500, "escala": 1.75, "vel": 1.3, "peso": true, "fuerza": 4.5, "salto": 26.0, "sigue": 14.0,
		"ayuda": "Espacio: súper salto   |   Clic: trompadas   |   Clic derecho: aplauso que voltea a todos"},
	GRANDOTE: {"nombre": "Grandote", "vida": 300, "escala": 1.55, "vel": 0.72, "peso": true, "fuerza": 3.4, "salto": 8.5, "sigue": 7.0,
		"ayuda": "Más vida y más fuerza, pero más lento   |   Clic: trompadas que voltean"},
}
const APLAUSO := {"alcance": 15.0, "dano": 24, "sonido": "derrumbe", "fuerza": 1.5}
const RAYO := {"nombre": "Rayo fuerte", "sonido": "laser", "dano": 42, "alcance": 130.0, "empuje": 5.0}
const LARGO := 65.0 # de la soga
const COLOR_SOGA := Color(0.9, 0.78, 0.5)
const COLOR_RAYO := Color(0.35, 1.0, 0.75)

static func nombre(n: int) -> String:
	return DATOS[n].nombre

# Con el lazo en la mano o volando. Devuelve true si ya se ocupó del movimiento de este paso.
static func paso(p: Peleador, dir: Vector3, delta: float) -> bool:
	match p.poder:
		BOLEADOR: return _boleador(p)
		COLIBRI: return _colibri(p, dir, delta)
		MAMUT:
			if p.apuntar and p.espera_poder <= 0.0:
				p.espera_poder = 2.2
				p._t_poder = 0.0
				var hacia := (p.punto_mira - p.pecho()).normalized()
				p._empujar(APLAUSO, p.pecho(), hacia, p.pecho() + hacia * 1.3)
	return false

# No puede quedar afuera de la cúpula, por alto que salte.
static func limitar(p: Peleador) -> void:
	var c := p.partida.mapa.cupula
	if c.is_empty():
		return
	var d: Vector3 = p.pecho() - c.centro
	if d.length() > c.radio - 3.0:
		var n := d.normalized()
		p.global_position += n * (c.radio - 3.0 - d.length())
		p.velocity -= n * maxf(0.0, p.velocity.dot(n))

# Cayó de alto: a él no le hace nada, y el Mamut sacude todo lo que tiene alrededor.
static func aterrizar(p: Peleador, caida: float) -> void:
	if p.poder != MAMUT or caida < 4.0:
		return
	for k in 10:
		p.partida.efectos.polvo(p.global_position + Vector3(cos(TAU * k / 10.0), 0, sin(TAU * k / 10.0)) * 2.2)
	p.partida.sonidos.en("derrumbe", p.global_position)
	if p.partida.red.es_cliente():
		return
	var radio := clampf(3.0 + caida * 0.25, 4.0, 7.5)
	if p.partida.robot():
		p.partida.robot().explotar(p.global_position + Vector3.UP, radio, 60, p)
	for o in p.partida.peleadores:
		if o == p or not o.vivo() or o.adentro() or p.aliado(o):
			continue
		var d := o.global_position - p.global_position
		if absf(d.y) > 2.5 or d.length() > radio:
			continue
		d.y = 0.0
		if o.danar(roundi(lerpf(45.0, 15.0, d.length() / radio)), Vector3.ZERO, p, "explosion") and o.vivo():
			o.derribar(d.normalized() * 9.0 + Vector3.UP * 8.0)

# --- El Boleador ---

static func _boleador(p: Peleador) -> bool:
	if p.pide_recargar and not p.partida.red.es_cliente():
		_lazo(p)
	if p.pide_gancho and p.espera_gancho <= 0.0:
		_bolear(p)
	if not p.apuntar or p.espera_poder > 0.0 or not p.partida.es_persona(p):
		return false
	var fin := _de_donde_colgarse(p)
	if fin == Vector3.INF:
		p.espera_poder = 0.2
		return false
	if p.is_on_floor():
		p.velocity.y = 9.5
	var plano := p.punto_mira - p.pecho()
	plano.y = 0.0
	p._dir = plano.normalized() if plano.length() > 0.1 else Basis(Vector3.UP, p.giro) * Vector3.FORWARD
	p._empezar(E.COLUMPIO)
	p._hasta = fin
	var frente := Basis(Vector3.UP, p.giro) * Vector3.FORWARD
	var d := p.pecho() - fin
	d -= frente.cross(Vector3.UP) * d.dot(frente.cross(Vector3.UP))
	var r := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.pecho(), p.pecho() + Vector3.DOWN * 40.0, 1))
	var piso: float = r.position.y if r else p.global_position.y - 40.0
	p.largo_soga = maxf(5.0, minf(d.length() * 0.96, fin.y - piso - 3.0)) # en lo más bajo pasa cerca del piso, sin tocarlo
	p.partida.sonidos.en("gancho", p.pecho())
	p.partida.red.difundir_ataque(p, p.pecho(), PackedVector3Array([fin]))
	return true

# Lo que está apuntando, si queda arriba; si no, busca un edificio adelante.
static func _de_donde_colgarse(p: Peleador) -> Vector3:
	var espacio := p.get_world_3d().direct_space_state
	var desde := p.pecho()
	var mira := (p.punto_mira - desde).normalized()
	var rayos := [mira]
	for alto in [50.0, 35.0, 62.0, 22.0]:
		for lado in [0.0, 25.0, -25.0, 50.0, -50.0, 75.0, -75.0]:
			rayos.append(Basis.from_euler(Vector3(deg_to_rad(alto), p.giro + deg_to_rad(lado), 0)) * Vector3.FORWARD)
	for d: Vector3 in rayos:
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, desde + d * LARGO, 1))
		if r and r.position.y > desde.y + 4.0 and not r.collider is Pieza:
			return r.position
	return Vector3.INF

static func columpiarse(p: Peleador, delta: float) -> void:
	var frente := Basis(Vector3.UP, p.giro) * Vector3.FORWARD
	var lado := frente.cross(Vector3.UP)
	var d := p.pecho() - p._hasta
	d -= lado * d.dot(lado) # se hamaca hacia donde mira: la soga no lo tira contra el edificio del costado
	p._pico = p.global_position.y
	p.velocity += (frente * (15.0 if p.velocity.dot(frente) < 25.0 else 0.0) + Vector3.DOWN * Peleador.GRAVEDAD) * delta
	var de_costado := p.velocity.dot(lado)
	p.velocity += lado * (move_toward(de_costado, p._hacia_ordenes().dot(lado) * 9.0, 40.0 * delta) - de_costado)
	p.largo_soga = maxf(5.0, p.largo_soga - 3.0 * delta) # se va recogiendo: así no toca el piso
	var n := d.normalized()
	if d.length() > p.largo_soga:
		p.velocity -= n * maxf(0.0, p.velocity.dot(n) + minf(14.0, (d.length() - p.largo_soga) * 6.0))
	p.velocity = p.velocity.limit_length(30.0)
	p.move_and_slide()
	limitar(p)
	if p.is_on_wall() and p.get_wall_normal().dot(frente) < -0.5: # se lleva una pared por delante: la sube corriendo
		p.velocity.y = 13.0
	p.rumbo = lerp_angle(p.rumbo, atan2(-p.velocity.x, -p.velocity.z) if Vector2(p.velocity.x, p.velocity.z).length() > 1.0 else p.giro, 0.15)
	var paso_de_largo: bool = d.y > -1.5 or (n.dot(frente) > 0.72 and p.t_estado > 0.4)
	if not p.apuntar or p.saltar or paso_de_largo or p.t_estado > 4.0 or (p.is_on_floor() and p.t_estado > 0.3):
		p.estado = E.NORMAL
		p.t_estado = 0.0
		p.espera_poder = 0.18
		p.velocity = Vector3(p.velocity.x, maxf(p.velocity.y, 2.0) + 5.0, p.velocity.z)

# Las boleadoras: al que le pegan queda atado y no puede hacer nada por un rato.
static func _bolear(p: Peleador) -> void:
	p.espera_gancho = 1.3
	p._t_poder = 0.0
	var desde := p.pecho()
	var t := p._trazar(desde, (p.punto_mira - desde).normalized(), 34.0, 0.35)
	ver(p, desde, t.fin)
	p.partida.red.difundir_ataque(p, desde, PackedVector3Array([t.fin]))
	var o: Peleador = t.victima
	if o == null or p.partida.red.es_cliente():
		return
	if o.danar(10, Vector3.ZERO, p, "patada"):
		p.partida.acierto(p, false, not o.vivo(), o)
		if o.derribable():
			o.imponer(E.ATADO, Vector3.ZERO)

# El lazo: la primera vez agarra a alguien o a una caja y lo trae; la segunda lo lanza hacia donde mira.
static func _lazo(p: Peleador) -> void:
	if p.enlazado:
		_soltar(p, true)
		return
	if p.espera_lazo > 0.0:
		return
	var desde := p.pecho()
	var hacia := (p.punto_mira - desde).normalized()
	var t := p._trazar(desde, hacia, 32.0, 0.4)
	p.espera_lazo = 0.6
	ver(p, desde, t.fin)
	p.partida.red.difundir_ataque(p, desde, PackedVector3Array([t.fin]))
	if t.victima:
		if t.victima.derribable():
			t.victima.imponer(E.MONTADO, -hacia * 6.0)
			t.victima.enlazado_por = p
			p.enlazado = t.victima
	elif t.auto and not (t.auto.conductor and p.aliado(t.auto.conductor)):
		t.auto.impulso(-hacia * 11.0 / t.auto.masa + Vector3.UP * 5.0, t.auto.global_position)
	elif t.piezas and t.piezas[0].collider.dato("mueve") and t.piezas[0].collider.cable < 0 and not t.piezas[0].collider.roto:
		p.enlazado = t.piezas[0].collider
		p.enlazado.autor = p
	if p.enlazado:
		p.t_lazo = 0.0
		p.partida.sonar("gancho", desde)

# En el servidor, en cada paso: lo trae y lo tiene en el aire, adelante. A los 3 segundos se le escapa.
static func llevar(p: Peleador, delta: float) -> void:
	p.espera_lazo -= delta
	if p.enlazado == null:
		return
	p.t_lazo += delta
	var o := p.enlazado as Peleador
	var z := p.enlazado as Pieza
	if not is_instance_valid(p.enlazado) or (o and (not o.vivo() or o.estado != E.MONTADO)) or (z and z.roto):
		p.enlazado = null
		return
	if not p.vivo() or p.poder != BOLEADOR or p.t_lazo > 3.0 or p.estado in [E.CAIDO, E.AGARRADO, E.ATADO, E.MONTADO]:
		_soltar(p, false)
		return
	var frente := Basis(Vector3.UP, p.giro) * Vector3.FORWARD
	var meta := p.global_position + frente * 2.6 + Vector3.UP * 1.9
	var v := ((meta - p.enlazado.global_position) * 9.0).limit_length(30.0)
	if o:
		o.velocity = v
		o.move_and_slide()
		o._pico = o.global_position.y
	else:
		z.despierta = true
		z.vel = v + Vector3.UP * Peleador.GRAVEDAD * delta # la gravedad la resta Rompibles

static func _soltar(p: Peleador, lanza: bool) -> void:
	var o := p.enlazado as Peleador
	var z := p.enlazado as Pieza
	var hacia: Vector3 = (p.punto_mira - p.enlazado.global_position).normalized()
	var vel := hacia * 24.0 + Vector3.UP * 5.0 if lanza else Vector3.ZERO
	p.enlazado = null
	p.espera_lazo = 0.8
	if lanza:
		p.partida.sonar("aire", p.pecho())
	if o:
		o.enlazado_por = null
		if lanza:
			o.danar_enlazado(18, p)
		if o.vivo():
			o.imponer(E.CAIDO, vel)
	elif z:
		z.autor = p
		z.vel = vel * 1.2

# --- El Colibrí ---

static func _colibri(p: Peleador, dir: Vector3, delta: float) -> bool:
	p.balas[Armas.RAYOS] = Armas.LISTA[Armas.RAYOS].cargador # no se le acaban
	if p.saltar and not p.volando and not p.is_on_floor():
		p.volando = true
		p.velocity.y = maxf(p.velocity.y, 3.0)
	if p.apuntar and p.espera_poder <= 0.0:
		p.espera_poder = 2.2
		p._t_poder = 0.0
		p._t_tiro = 0.0
		var desde := p.pecho()
		var mira := (p.punto_mira - desde).normalized()
		p._tirar(RAYO, desde, mira, desde + mira * 0.8, 0.0, 0.3)
	if not p.volando:
		return false
	if p.atacar and p.espera_ataque <= 0.0:
		p._disparar(Armas.LISTA[Armas.RAYOS])
	var mirada := Basis.from_euler(Vector3(p.inclinacion, p.giro, 0))
	var fuerte := p.correr and p.mover.y > 0.1
	var meta := mirada * Vector3.FORWARD * maxf(0.0, p.mover.y) * (38.0 if fuerte else 17.0)
	meta += dir * 12.0 if p.mover.y <= 0.1 else mirada.x * p.mover.x * 9.0
	meta.y += (float(p.freno) - float(p.agachar)) * 11.0
	p.velocity = p.velocity.move_toward(meta, (85.0 if fuerte else 55.0) * delta)
	if p._empuje != Vector3.ZERO:
		p.velocity += p._empuje
		p._empuje = Vector3.ZERO
	var iba := p.velocity
	p.partida.rompibles.atravesar(p, iba.normalized(), iba.length() < 20.0)
	p.move_and_slide()
	limitar(p)
	p._pico = p.global_position.y
	p.rumbo = lerp_angle(p.rumbo, p.giro, 0.3)
	_embestir(p, iba)
	if p.is_on_floor() and not p.freno and p.velocity.y <= 0.5:
		p.volando = false
	return true

# Se lleva por delante a los demás. A él no le pasa nada, choque contra lo que choque.
static func _embestir(p: Peleador, iba: Vector3) -> void:
	var v := iba.length()
	if v < 20.0 or p.partida.red.es_cliente():
		return
	if p.partida.robot() and p.espera_lazo <= 0.0:
		p.espera_lazo = 0.5
		p.partida.robot().pegar(p, iba.normalized(), 2.0, roundi(v * 1.2))
	for o in p.partida.peleadores:
		if o == p or not o.derribable() or p.aliado(o):
			continue
		var c := Geometry3D.get_closest_points_between_segments(p.pecho(), p.pecho() + iba * 0.04, o.global_position + Vector3.UP * 0.3, o.global_position + Vector3.UP * o.alto())
		if c[0].distance_to(c[1]) > 1.25 * maxf(1.0, o.escala * 0.8):
			continue
		var lanza := iba * 0.6 + Vector3.UP * 7.0
		if o.danar(roundi(v * 1.4), lanza, p, "auto"):
			p.partida.golpe(o.pecho(), true)
			p.partida.acierto(p, false, not o.vivo(), o)
			if o.vivo():
				o.derribar(lanza)

# --- Lo que se ve: lo usa el que ataca, y las demás PCs cuando les avisan ---

static func ver(p: Peleador, desde: Vector3, fin: Vector3) -> void:
	var efectos := p.partida.efectos
	match p.poder:
		BOLEADOR: efectos.cinta(desde, fin, COLOR_SOGA)
		COLIBRI: efectos.rayo(desde, fin, COLOR_RAYO)
		MAMUT: efectos.pulso(desde, fin)

static func animar(p: Peleador, pose: Dictionary, delta: float) -> Dictionary:
	pose = pose.duplicate()
	if p._t_poder < 0.35 and p.poder == MAMUT: # el aplauso
		var k := smoothstep(0.0, 0.12, p._t_poder)
		pose.merge({"brazo_i": Vector3(88, 0, lerpf(-70.0, 22.0, k)), "brazo_d": Vector3(88, 0, lerpf(70.0, -22.0, k)), "codo_i": Vector3(6, 0, 0), "codo_d": Vector3(6, 0, 0)}, true)
	elif p._t_poder < 0.3 and p.poder == BOLEADOR:
		pose.merge({"brazo_d": Vector3(lerpf(170.0, 70.0, p._t_poder / 0.3), 0, 8), "codo_d": Vector3(10, 0, 0)}, true)
	elif p.poder == COLIBRI and p.volando:
		var k := clampf(p.velocity.length() / 26.0, 0.0, 1.0)
		var tira := p._t_tiro < 0.35
		p._acostado = lerpf(p._acostado, -(PI * 0.5 - p.inclinacion) * 0.85 * smoothstep(0.35, 0.9, k), minf(1.0, 9.0 * delta))
		pose = {"torso": Vector3(-6, 0, 0), "cabeza": Vector3(8.0 + 50.0 * k, 0, 0), "pierna_i": Vector3(8, 0, -5), "rodilla_i": Vector3(-24 + 16.0 * k, 0, 0), "pierna_d": Vector3(0, 0, 5), "rodilla_d": Vector3(-36 + 26.0 * k, 0, 0),
			"brazo_i": Vector3(-22, 0, -34 + 18.0 * k), "codo_i": Vector3(12, 0, 0), "brazo_d": Vector3(rad_to_deg(p.inclinacion) + 92.0 if tira else -22.0, 0, 4.0 if tira else 34.0 - 18.0 * k), "codo_d": Vector3(4, 0, 0)}
		var b := Basis(Vector3.UP, p.rumbo) * Basis(Vector3.RIGHT, p._acostado)
		p._cuerpo.transform = Transform3D(b, Vector3.UP - b * Vector3.UP)
		p._t_estela -= delta
		if p._t_estela <= 0.0:
			p._t_estela = 0.05
			for s in [-0.16, 0.16]:
				p.partida.efectos.brillo(p._cuerpo.global_transform * Vector3(s, 0.95, 0.3), p.velocity.limit_length(30.0) - p._cuerpo.global_basis.y * 6.0)
	elif p.poder == COLIBRI:
		p._acostado = 0.0
		if p._t_tiro < 0.35:
			pose.merge({"brazo_d": Vector3(90.0 + rad_to_deg(p.inclinacion), 0, 4), "codo_d": Vector3(4, 0, 0)}, true)
	return pose
