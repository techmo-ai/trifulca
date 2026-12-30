class_name Jefe
extends RefCounted
# Cómo pelea un jefe: camina hacia alguien, avisa el ataque, lo hace y descansa. Todo pasa en el servidor.
# Cambia de fase al 66% y al 33% de la vida: suma ataques y se apura.
var b: Bot
var p: Peleador
var fase := 0
var _t := 1.5
var _a := {} # ataque en curso
var _paso := "" # "", "aviso", "hace"
var _pos := Vector3.ZERO
var _puntos: Array[Vector3] = []
var _tocados := {}
var _ultimo := {}
var _cambia := 0.0
var _o: Peleador

func _init(bot: Bot) -> void:
	b = bot
	p = bot.p

func empezar() -> void:
	fase = 0
	_t = 1.5
	_paso = ""
	_a = {}
	_ultimo = {}
	_o = null

func atontar(seg: float) -> void:
	p.velocity = Vector3.ZERO
	p.estado = Peleador.E.ATONTADO
	p.t_estado = 0.0
	_paso = ""
	_t = seg

func _vida() -> float:
	return p.vida / float(p.vida_max)

func paso(delta: float) -> void:
	p.atacar = false
	p.apuntar = false
	p.agachar = false
	p.correr = false
	p.mover = Vector2.ZERO
	_cambia -= delta
	if _o == null or not _o.en_pie() or _cambia <= 0.0:
		_o = _elegir()
		_cambia = randf_range(4.0, 7.0)
	if _o == null:
		return
	if p.has_meta("caza"):
		_cazar(delta)
		return
	var f := 0 if _vida() > 0.66 else (1 if _vida() > 0.33 else 2)
	if f > fase:
		fase = f
		p.partida.sonar("rugido", p.pecho())
		p.partida.campana.cambio_fase(p, fase)
	if p.estado == Peleador.E.ATONTADO:
		_t -= delta
		if _t <= 0.0:
			p.estado = Peleador.E.NORMAL
			_descansar()
		return
	_t -= delta
	match _paso:
		"": _acercarse(delta)
		"aviso":
			_mirar(delta, 7.0)
			if _t <= 0.0:
				_paso = "hace"
				p.estado = Peleador.E.NORMAL
				_t = _a.get("dura", 0.0)
				_hacer()
		"hace": _seguir(delta)

# Persigue a los que escapan en auto por Mapa.circuito. Va más rápido si se le alejan: siempre está cerca, y a veces muerde.
func _cazar(delta: float) -> void:
	var c := p.partida.campana
	var camino: Array = p.partida.mapa.circuito
	_o = c.cercano(p.global_position)
	if _o == null:
		return
	var d := _lejos()
	var meta := _o.global_position
	if d > 13.0:
		for w in camino:
			if w.z < p.global_position.z - 3.0 and w.z > _o.global_position.z:
				meta = w
				break
	var l := meta - p.global_position
	p.giro = lerp_angle(p.giro, atan2(-l.x, -l.z), minf(1.0, 5.0 * delta))
	p.mover = Vector2(0, 1)
	p.correr = true
	if p.rol.is_read_only():
		p.rol = p.rol.duplicate()
	p.rol.vel = clampf(remap(d, 6.0, 26.0, 1.4, 5.0), 1.4, 5.0) * p.get_meta("caza")
	_t -= delta
	if d < 4.8 and _t <= 0.0:
		_t = 2.6
		p.estado = Peleador.E.GIRA
		p.t_estado = 0.0
		p.partida.sonar("rugido", p.pecho())
		c.golpear_area(p, _o.global_position, 3.0, 16)
		for a in p.partida.autos:
			if a.sano() and a.global_position.distance_to(_o.global_position) < 4.0:
				a.danar(75, null)
	elif p.estado == Peleador.E.GIRA and p.t_estado > 0.4:
		p.estado = Peleador.E.NORMAL

func _elegir() -> Peleador:
	var mejor: Peleador = null
	var record := INF
	for o in p.partida.peleadores:
		if o != p and o.en_pie() and not p.aliado(o):
			var d := o.global_position.distance_to(p.global_position) * randf_range(0.6, 1.4)
			if d < record:
				record = d
				mejor = o
	return mejor

func _lejos() -> float:
	var d := _o.global_position - p.global_position
	return Vector2(d.x, d.z).length()

func _mirar(delta: float, fuerza: float) -> void:
	var d := _o.pecho() - p.pecho()
	p.giro = lerp_angle(p.giro, atan2(-d.x, -d.z), minf(1.0, fuerza * delta))
	p.rumbo = p.giro
	p.inclinacion = atan2(d.y, Vector2(d.x, d.z).length())
	p.punto_mira = _o.pecho()

func _acercarse(delta: float) -> void:
	b._objetivo = _o
	if _lejos() > 2.6 * p.escala:
		b._caminar_a(_o.global_position, delta)
		p.saltar = p.saltar and p.escala < 1.4
	else:
		_mirar(delta, 6.0)
	if _t > 0.0:
		return
	var sirven := []
	for a in p.rol.ataques:
		if a.get("fase", 0) <= fase and _lejos() >= a.get("min", 0.0) and _lejos() <= a.get("max", 60.0) and (a != _ultimo or p.rol.ataques.size() == 1) and (a.tipo != "invocar" or p.partida.campana.puede_invocar()):
			sirven.append(a)
	if sirven.is_empty():
		_t = 0.3
		return
	_a = sirven.pick_random()
	_ultimo = _a
	_paso = "aviso"
	_t = _a.aviso * (1.0 - 0.13 * fase)
	p.estado = Peleador.E.AVISO
	p.t_estado = 0.0
	_preparar()

# Lo que se ve antes de que pegue.
func _preparar() -> void:
	var c := p.partida.campana
	_puntos.clear()
	match _a.tipo:
		"golpe", "anillo":
			_pos = c.piso(p.global_position)
			c.marcar(_pos, _a.radio, _t)
		"salto":
			_pos = c.piso(_o.global_position + _o.velocity * 0.3)
			c.marcar(_pos, _a.radio, _t + 0.7)
		"lluvia":
			for k in int(_a.cuantos) + fase * 2:
				var o := p.partida.campana.heroe_al_azar()
				var g := randf() * TAU
				var donde := o.global_position + (Vector3(cos(g), 0, sin(g)) * randf_range(1.5, 7.0) if k > 2 else o.velocity * randf_range(0.2, 0.9))
				_puntos.append(c.piso(donde))
				c.marcar(_puntos[-1], _a.radio, _t)
	p.partida.sonar("aviso", p.pecho())

func _hacer() -> void:
	var c := p.partida.campana
	_tocados.clear()
	var dano: int = _a.get("dano", 0)
	match _a.tipo:
		"golpe":
			c.golpear_area(p, _pos, _a.radio, dano)
			_descansar()
		"anillo":
			for k in 8:
				var g := TAU * k / 8.0
				p.partida.rompibles._poner_zona(_pos + Vector3(cos(g), 0.1, sin(g)) * _a.radio * 0.75, 1.5, Rompibles.Z.FUEGO, p, 6.0)
			c.golpear_area(p, _pos, _a.radio, dano)
			_descansar()
		"lluvia":
			for q in _puntos:
				if _a.has("fuego") or _a.has("acido"):
					p.partida.rompibles._poner_zona(q + Vector3.UP * 0.1, _a.radio * 0.8, Rompibles.Z.FUEGO if _a.has("fuego") else Rompibles.Z.ACIDO, p, 5.0)
				p.partida.explotar(q + Vector3.UP * 0.3, _a.radio, dano, p, 0.7)
			_descansar()
		"embestida":
			var d := _o.global_position - p.global_position
			p._dir = Vector3(d.x, 0, d.z).normalized()
			p.estado = Peleador.E.EMBISTE
			p.t_estado = 0.0
			p.vel_embiste = _a.vel * (1.0 + 0.1 * fase)
			_t = 1.7
		"salto":
			var d := _pos - p.global_position
			p.velocity = Vector3(d.x / 0.7, d.y / 0.7 + Peleador.GRAVEDAD * 0.35, d.z / 0.7)
			p.estado = Peleador.E.BRINCO
			p.t_estado = 0.0
			_t = 0.7
		"tele":
			c.humo(p.global_position)
			p.global_position = c.lugar_libre(_o.global_position, 9.0, 15.0)
			c.humo(p.global_position)
			_t = 0.15
			_descansar()
			_t = 0.4
		"invocar":
			c.invocar(_a.quien, int(_a.cuantos))
			_descansar()
		"granadas":
			for k in int(_a.cuantos) + fase:
				var o := c.heroe_al_azar()
				var meta := o.pecho() + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)) + o.velocity * 0.4
				var desde := p.pecho() + Vector3.UP * 0.6 * p.escala
				var d := meta - desde
				var plano := Vector2(d.x, d.z).length()
				var t := maxf(0.4, plano / Misiles.GRANADA_VEL)
				p.partida.misiles.lanzar(p, desde, Vector3(d.x, d.y + 0.5 * Misiles.GRANADA_CAE * t * t - 2.0 * t, d.z).normalized(), true)
			_descansar()
		"laser":
			c.emitir("rayo", [p.partida.peleadores.find(p), _t])
		"arma":
			p.recibir_arma(_a.arma, 200, 600, true)
			p.reservas[_a.arma] = 600

func _seguir(delta: float) -> void:
	var c := p.partida.campana
	match _a.tipo:
		"embestida":
			for o in c.heroes():
				if o.en_pie() and not _tocados.has(o) and o.pecho().distance_to(p.pecho()) < 1.5 * p.escala + 0.5:
					_tocados[o] = true
					if o.danar(_a.dano, p._dir * 6.0, p, "auto"):
						p.partida.golpe(o.pecho(), true)
						if _a.has("fuego"):
							o.prender(p)
						if o.en_pie():
							o.derribar(p._dir * 10.0 + Vector3.UP * 6.0)
			if p.is_on_wall() and p.t_estado > 0.15: # contra la pared: queda atontado y recibe el doble
				p.partida.golpe(p.pecho() + p._dir, true)
				p.partida.sonar("derrumbe", p.global_position)
				p.velocity = Vector3.ZERO
				p.estado = Peleador.E.ATONTADO
				p.t_estado = 0.0
				_paso = ""
				_t = 3.0
				return
			if _t <= 0.0:
				p.estado = Peleador.E.NORMAL
				_descansar()
		"salto":
			if _t <= 0.0 and (p.is_on_floor() or _t < -1.0):
				p.estado = Peleador.E.NORMAL
				c.golpear_area(p, p.global_position, _a.radio, _a.dano)
				_descansar()
		"barrido": # gira con la motosierra mientras avanza
			p.estado = Peleador.E.GIRA
			p.rumbo += delta * 13.0
			var d := _o.global_position - p.global_position
			p._dir = Vector3(d.x, 0, d.z).normalized()
			for o in c.heroes():
				_tocados[o] = _tocados.get(o, 0.0) - delta
				var l := o.global_position - p.global_position
				if o.en_pie() and _tocados[o] <= 0.0 and absf(l.y) < 2.5 and Vector2(l.x, l.z).length() < _a.radio:
					_tocados[o] = 0.4
					if o.danar(_a.dano, Vector3(l.x, 0, l.z).normalized() * 6.0, p, "melee", Peleador.M.CORTE):
						p.partida.golpe(o.pecho(), false)
			if _t <= 0.0:
				p.estado = Peleador.E.NORMAL
				_descansar()
		"laser": # barre despacio: hay que correr de costado o cubrirse
			_mirar(delta, 1.1 + 0.25 * fase)
			var x := c.recta_rayo(p)
			for o in c.heroes():
				_tocados[o] = _tocados.get(o, 0.0) - delta
				if o.en_pie() and _tocados[o] <= 0.0:
					var q := Geometry3D.get_closest_points_between_segments(x[0], x[1], o.global_position + Vector3.UP * 0.2, o.global_position + Vector3.UP * o.alto())
					if q[0].distance_to(q[1]) < 0.55:
						_tocados[o] = 0.22
						o.danar(_a.dano, Vector3.ZERO, p, "bala")
			if _t <= 0.0:
				_descansar()
		"arma":
			_mirar(delta, 3.2)
			p.atacar = true
			p.punto_mira = _o.pecho() + Vector3(randf_range(-0.7, 0.7), randf_range(-0.4, 0.4), randf_range(-0.7, 0.7))
			if _a.has("persigue") and _lejos() > 4.0:
				p.mover = Vector2(0, 1)
			if _t <= 0.0:
				_descansar()
		_: _descansar()

func _descansar() -> void:
	_paso = ""
	_t = randf_range(1.0, 1.7) - 0.3 * fase
