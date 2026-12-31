class_name Pesada
extends Auto
# Máquinas de obra: lentas, duras y muy pesadas. No se les pinchan las ruedas ni las frena un auto.
# El clic las hace trabajar: la excavadora baja la pala, la demoledora revolea la bola y la aplanadora acelera.
# La cabina de las dos primeras gira hacia donde mira el que maneja.
const DATOS := {
	Clase.EXCAVADORA: {"nombre": "excavadora", "vida": 1100, "veloz": 9.5, "dobla": 1.5, "cuerpo": Vector3(2.9, 1.3, 4.3), "cabina": Vector3(2.3, 1.7, 2.6), "dura": 0.95},
	Clase.DEMOLEDORA: {"nombre": "demoledora", "vida": 1400, "veloz": 7.5, "dobla": 1.2, "cuerpo": Vector3(3.2, 1.3, 4.8), "cabina": Vector3(2.5, 1.9, 3.0), "dura": 1.3},
	Clase.APLANADORA: {"nombre": "aplanadora", "vida": 1300, "veloz": 8.5, "dobla": 1.25, "cuerpo": Vector3(2.5, 1.5, 5.0), "cabina": Vector3(1.9, 1.3, 1.7), "dura": 6.0},
}
const TURBO := 1.7 # segundos que dura el acelerón de la aplanadora
const CABLE := 4.7
const PLUMA := Vector3(0, 6.6, -5.4) # punta de la pluma, vista desde la cabina
var d: Dictionary
var torre := 0.0 # giro de la cabina, en el mundo
var fase := 9.0 # segundos desde que empezó a trabajar
var _trabaja := false
var _hechos := {}
var _t_aplasta := 0.0
var _torre: Node3D
var _brazo: Node3D
var _t_polvo := 0.0

func _armar() -> void:
	d = DATOS[clase]
	nombre = d.nombre
	VIDA_MAX = d.vida
	masa = 14.0
	pesa = true
	camara = [4.0, 10.5]
	_forma.shape.size = d.cuerpo
	_forma.position.y = d.cuerpo.y * 0.5 + 0.02
	_techo(d.cabina, Vector3(0, d.cuerpo.y + d.cabina.y * 0.5, 0.35 if clase != Clase.APLANADORA else 0.6))
	var arriba: float = d.cuerpo.y + d.cabina.y + 0.82
	asientos = [[Vector3(0, arriba, 0.5), 0.0, "techo"]]
	ruedas = []
	vida_rueda = []
	match clase:
		Clase.EXCAVADORA:
			_poner_chasis("orugas")
			_torre = _parte("excavadora", _chasis, Vector3(0, 1.0, 0.2))
			_brazo = _parte("pala", _torre, Vector3(0.35, 2.7, -3.9))
		Clase.DEMOLEDORA:
			_poner_chasis("orugas")
			_chasis.scale = Vector3(1.1, 1.0, 1.12)
			_torre = _parte("demoledora", self, Vector3(0, 1.0, 0.2))
			_brazo = _parte("bola", _torre, PLUMA - Vector3(0, 1.0, 0.2))
		_:
			_poner_chasis("aplanadora")
			_brazo = _parte("rodillo", _chasis, Vector3(0, 0.85, -1.85))
	_chasis.visibility_range_end = 260.0
	_sombra = Util.sombra(self, Vector2(4.6, 7.0))
	_sombra.position.y = 0.05

func _parte(tipo: String, padre: Node3D, pos: Vector3) -> Node3D:
	var m := Chapa.malla(tipo)
	m.position = pos
	m.visibility_range_end = 260.0
	padre.add_child(m)
	return m

func tope_veloz() -> float:
	return d.veloz

func reponer() -> void:
	super()
	torre = rumbo
	fase = 9.0

func ordenes(p: Peleador) -> void:
	super(p)
	_trabaja = p.atacar

func pinchar(_rueda: int, _dano: int) -> void:
	pass

func impulso(v: Vector3, donde: Vector3) -> void:
	super(v * 0.35, donde)

func _estallar(autor: Peleador) -> void:
	partida.explotar(global_position + Vector3.UP * 1.5, 8.0, 110, autor, 1.9)
	partida.rompibles._poner_zona(global_position + Vector3.UP, 3.2, Rompibles.Z.FUEGO, autor, 8.0)

func _salida(lado: float) -> Vector3:
	return super(lado * 1.35)

func _andar(delta: float) -> void:
	fase += delta
	_t_aplasta -= delta
	if conductor:
		_apuntar_torre(delta)
		if _trabaja and fase > d.dura:
			fase = 0.0
			_hechos.clear()
			partida.sonar("propulsor" if clase == Clase.APLANADORA else "metal", global_position + Vector3.UP * 2.0)
	else:
		_trabaja = false
	var tope: float = d.veloz * _cuesta()
	if clase == Clase.APLANADORA and fase < TURBO:
		tope = 16.0
		acelerar = 1.0
	if acelerar != 0.0:
		rapidez = move_toward(rapidez, tope if acelerar > 0.0 else -d.veloz * 0.6, (22.0 if tope > 12.0 else 9.0) * delta)
	else:
		rapidez = move_toward(rapidez, 0.0, 12.0 * delta)
	if rapidez > tope:
		rapidez = maxf(tope, rapidez - 20.0 * delta)
	if freno:
		rapidez = move_toward(rapidez, 0.0, 26.0 * delta)
	# Con orugas gira en el lugar
	var agarre := 1.0 if clase != Clase.APLANADORA else clampf(absf(rapidez) / 3.0, 0.0, 1.0) * signf(rapidez)
	rumbo -= doblar * agarre * d.dobla * (1.0 if rapidez > -0.5 or clase == Clase.APLANADORA else -1.0) * delta
	_avanzar(delta, 9.0)
	_atropellar(delta, 3.0, 6.0)
	match clase:
		Clase.EXCAVADORA:
			if fase > 0.24 and fase < 0.5:
				_moler(_alcance(6.0, 0.9), 2.5, 95, 0.0)
		Clase.DEMOLEDORA:
			if fase > 0.3 and fase < 0.95:
				_moler(bola(), 2.0, 130, 0.0)
		_:
			if absf(rapidez) > 1.5:
				_moler(global_transform * Vector3(0, 0.7, -2.1 if rapidez > 0.0 else 2.1), 1.5, 999, 0.4)

func _apuntar_torre(delta: float) -> void:
	torre = rotate_toward(torre, conductor.giro, 2.6 * delta)

# Punto a tantos metros adelante de la cabina.
func _alcance(lejos: float, alto: float) -> Vector3:
	return global_position + Basis(Vector3.UP, torre) * Vector3(0, 0, -lejos) + Vector3.UP * alto

# Hacia afuera es positivo. Toma envión para atrás y sale para adelante.
func _angulo_bola() -> float:
	if fase >= d.dura:
		return 0.09 * sin(_tiempo * 1.7)
	if fase < 0.3:
		return lerpf(0.0, -0.75, smoothstep(0.0, 0.3, fase))
	if fase < 0.72:
		return lerpf(-0.75, 1.25, smoothstep(0.3, 0.72, fase))
	return lerpf(1.25, 0.0, smoothstep(0.72, 1.3, fase))

func bola() -> Vector3:
	var a := _angulo_bola()
	return _alcance(-PLUMA.z + sin(a) * CABLE, PLUMA.y - cos(a) * CABLE)

# Lastima y rompe todo lo que hay en ese lugar. Una vez por golpe, o cada tantos segundos si es continuo.
func _moler(pos: Vector3, radio: float, dano: int, cada: float) -> void:
	var fuera := pos - global_position
	fuera = Vector3(fuera.x, 0, fuera.z).normalized()
	var mata := dano > 500
	for p in partida.peleadores:
		if p.auto == self or not p.vivo() or p.adentro() or p.sobre == self or (conductor and conductor.aliado(p)) or _ya(p, cada):
			continue
		var lejos := p.pecho() - pos
		if mata: # solo lo que queda debajo del rodillo
			var l := to_local(p.global_position)
			if absf(l.x) > 1.5 or absf(l.y) > 1.3 or absf(absf(l.z) - 2.3) > 1.0 or l.z * rapidez > 0.0:
				continue
		elif lejos.length() > radio + 0.5:
			continue
		_hechos[p] = _tiempo
		if p.danar(dano, fuera * 9.0 + Vector3.UP * 6.0, conductor, "aplastado" if mata else "auto"):
			partida.golpe(p.pecho(), true)
			if conductor:
				partida.acierto(conductor, false, not p.vivo(), p)
			if p.vivo():
				p.derribar(fuera * 12.0 + Vector3.UP * 7.0)
	for a in partida.autos:
		if a == self or not a.cerrado or not a.visible or _ya(a, cada):
			continue
		var l: Vector3 = (a.global_transform.affine_inverse() * pos).abs() - a._forma.shape.size * 0.5
		if maxf(l.x, l.z) > radio * 0.8 or a.global_position.y - pos.y > radio + 1.0 or pos.y - a.global_position.y > radio + 2.6:
			continue
		_hechos[a] = _tiempo
		a.impulso(fuera * (3.0 if mata else 14.0) / maxf(1.0, a.masa * 0.6) + Vector3.UP * (0.0 if mata else 5.0), pos)
		partida.golpe(pos, true)
		partida.sonar("derrumbe", pos)
		if a.sano() and not (conductor and conductor.aliado(a.conductor)):
			a.danar(120 if mata else roundi(dano * 1.5), conductor)
	for z in partida.rompibles.piezas:
		if z.roto or z.caido or z.distancia(pos) > radio * 0.8 or _ya(z, maxf(cada, 0.0)):
			continue
		_hechos[z] = _tiempo
		partida.rompibles.golpear(z, 500.0, "auto", z.global_position, Vector3.UP, fuera, conductor)
	if conductor and not mata and not _hechos.has("campana"):
		_hechos["campana"] = _tiempo
		partida.campana.pegar_maquina(conductor, fuera, 8.0, 160)

func _ya(que: Object, cada: float) -> bool:
	return _hechos.has(que) and (cada <= 0.0 or _tiempo - _hechos[que] < cada)

# Los choques no la abollan: lo que toca se lleva la peor parte.
func _chocar(fuerza: float, _n: Vector3) -> void:
	if fuerza > 6.0 and _t_aplasta <= 0.0:
		_t_aplasta = 0.6
		partida.golpe(global_transform * Vector3(0, 1.0, -2.6 * signf(rapidez)), true)

# --- Red: el momento del golpe. La cabina se deduce de hacia dónde mira el que maneja ---

func marcas() -> int:
	return clampi(roundi(fase * 20.0), 0, 127)

func poner_marcas(m: int) -> void:
	if m >= 127:
		fase = maxf(fase, 6.4)
	elif absf(fase - m / 20.0) > 0.12: # entre foto y foto sigue solo: queda parejo
		fase = m / 20.0

func _donde_humea() -> Vector3:
	return Vector3(0.6, 2.6, 1.4)

func _process(delta: float) -> void:
	super(delta)
	if partida.red.es_cliente():
		fase += delta
		_tiempo += delta
		if conductor and sano():
			_apuntar_torre(delta)
	if _roto:
		return
	match clase:
		Clase.EXCAVADORA:
			_torre.rotation.y = torre - rumbo
			var g := -0.5 # plegada; levanta el brazo y lo baja de golpe
			if fase < 0.17:
				g = lerpf(-0.5, 1.7, smoothstep(0.0, 0.17, fase))
			elif fase < 0.3:
				g = lerpf(1.7, 0.6, smoothstep(0.17, 0.3, fase))
			elif fase < 0.95:
				g = lerpf(0.6, -0.5, smoothstep(0.45, 0.95, fase))
			_brazo.rotation.x = g
		Clase.DEMOLEDORA:
			_torre.rotation.y = torre - rumbo
			_brazo.rotation.x = _angulo_bola()
		_:
			_brazo.rotation.x = fmod(_brazo.rotation.x - rapidez * delta / 0.85, TAU)
	_t_polvo -= delta
	if absf(rapidez) > 3.0 and _t_polvo <= 0.0 and not partida.red.dedicado:
		_t_polvo = 0.16
		partida.efectos.polvo(global_transform * Vector3(randf_range(-1.2, 1.2), 0.1, 2.2 * signf(rapidez)))
	if clase != Clase.APLANADORA and fase > 0.3 and fase - delta <= 0.3:
		partida.efectos.polvo(_alcance(6.0, 0.1) if clase == Clase.EXCAVADORA else bola())
