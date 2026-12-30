class_name Misiles
extends Node3D
# Misiles de la bazooca. El servidor los mueve; los clientes solo los dibujan.
# Si le pega de lleno a alguien, se lo lleva puesto y esa persona lo dirige con la vista.
const RAPIDO := 46.0
const LLEVADO := 10.0
const DURA_LLEVADO := 3.0
const DURA_LIBRE := 4.0
const GIRO := 4.5 # radianes por segundo que puede doblar quien va arriba
const RADIO := 5.5
const DANO := 95
const DANO_AUTO := 220
const MAX := 20
const GRANADA_VEL := 24.0
const GRANADA_CAE := 16.0
const GRANADA_RADIO := 4.6
const GRANADA_DANO := 78
const GRANADA_AUTO := 90
var partida: Partida
var lista: Array[Dictionary] = [] # id, pos, dir, autor, pasajero, t
var _dibujos: Array[MeshInstance3D] = []
var _granadas: Array[MeshInstance3D] = []
var _minas: Array[MeshInstance3D] = []
var _id := 0
var _estela := 0.0

func _ready() -> void:
	for i in MAX:
		var m := Modelo.arma_unida("misil")
		m.hide()
		add_child(m)
		_dibujos.append(m)
		var g := Modelo.arma_unida("granada")
		g.hide()
		add_child(g)
		_granadas.append(g)
		var n := Modelo.arma_unida("mina")
		n.hide()
		add_child(n)
		_minas.append(n)

func reiniciar() -> void:
	lista.clear()

func lanzar(autor: Peleador, pos: Vector3, dir: Vector3, granada := false, molotov := false, mina := false) -> void:
	if mina:
		_dejar_lugar(autor)
	if lista.size() >= MAX:
		return
	_id = (_id + 1) % 10000
	lista.append({"id": _id, "pos": pos, "dir": dir.normalized(), "autor": autor, "pasajero": null, "t": 0.0, "granada": granada, "molotov": molotov, "mina": mina, "quieta": false, "vel": dir.normalized() * GRANADA_VEL + Vector3.UP * 2.0, "mecha": 9.0, "sin": [autor.auto.get_rid()] if autor.auto else []})

# Hasta dos minas por persona: al poner otra, la más vieja se va.
func _dejar_lugar(autor: Peleador) -> void:
	var suyas := lista.filter(func(m): return m.mina and m.autor == autor)
	if suyas.size() >= 2:
		lista.erase(suyas[0])

func _vigilar(m: Dictionary) -> void:
	if m.t > 60.0:
		lista.erase(m)
		return
	if m.t < 1.4:
		return
	for o in partida.peleadores:
		if o != m.autor and o.vivo() and not o.aliado(m.autor) and partida.campana.es_actor(o) == false and o.global_position.distance_to(m.pos) < (3.2 if o.auto else 1.9) + 0.4 * (o.escala - 1.0):
			partida.sonar("aviso", m.pos)
			lista.erase(m)
			partida.explotar(m.pos + Vector3.UP * 0.3, 5.0, 105, m.autor)
			return

func _physics_process(delta: float) -> void:
	if partida.red.es_cliente():
		return
	for m in lista.duplicate():
		m.t += delta
		if m.quieta:
			_vigilar(m)
		elif m.granada:
			_rebotar(m, delta)
		elif m.pasajero:
			_llevar(m, delta)
		else:
			_volar(m, delta)

# La granada hace una curva y rebota. Estalla al tocar a alguien o un segundo después del primer rebote.
func _rebotar(m: Dictionary, delta: float) -> void:
	m.vel.y -= GRANADA_CAE * delta
	var fin: Vector3 = m.pos + m.vel * delta
	var r := _choque(m.pos, fin, m.sin)
	if r:
		fin = r.position + r.normal * 0.06
		if r.collider is Auto:
			m.pos = fin
			_explotar(m, r.collider as Auto)
			return
		if m.mina and r.normal.y > 0.6:
			m.pos = fin
			m.dir = Vector3.FORWARD
			m.t = 0.0
			m.quieta = true
			return
		if m.molotov:
			m.pos = fin
			_explotar(m)
			return
		m.vel = m.vel.bounce(r.normal) * 0.45
		if not m.mina:
			m.mecha = minf(m.mecha, 1.0)
	for o in partida.peleadores if not m.mina else []:
		if o == m.autor and m.t < 0.4 or not o.vivo() or o.adentro() or o.aliado(m.autor):
			continue
		var c := Geometry3D.get_closest_points_between_segments(m.pos, fin, o.global_position + Vector3.UP * 0.3, o.global_position + Vector3.UP * o.alto())
		if c[0].distance_to(c[1]) < 0.5:
			m.pos = c[0]
			_explotar(m)
			return
	m.pos = fin
	if m.vel.length() > 0.5:
		m.dir = m.vel.normalized()
	m.mecha -= delta
	if m.mecha <= 0.0 or m.t > 6.0:
		_explotar(m)

func _volar(m: Dictionary, delta: float) -> void:
	# Se bambolea un poco: la bazooca no es un arma de precisión.
	var dir: Vector3 = (m.dir + Vector3(sin(m.t * 17.0 + m.id), cos(m.t * 13.0 + m.id) * 0.6, cos(m.t * 15.0 + m.id * 2.0)) * 0.018).normalized()
	var fin: Vector3 = m.pos + dir * RAPIDO * delta
	var r := _choque(m.pos, fin, m.sin)
	if r:
		fin = r.position
	var tocado: Peleador = null
	for o in partida.peleadores:
		if o == m.autor or not o.vivo() or o.adentro() or o.aliado(m.autor) or (o.estado == Peleador.E.RODAR and o.t_estado < 0.3):
			continue
		var c := Geometry3D.get_closest_points_between_segments(m.pos, fin, o.global_position + Vector3.UP * 0.3, o.global_position + Vector3.UP * o.alto())
		if c[0].distance_to(c[1]) < 0.55:
			tocado = o
			fin = c[0]
	m.pos = fin
	if tocado:
		if tocado.derribable():
			_enganchar(m, tocado)
		else: # en el piso, protegido o ya en otro misil
			tocado.danar(999, m.dir * 6.0 + Vector3.UP * 6.0, m.autor, "misil")
			_explotar(m)
	elif r:
		_explotar(m, r.collider as Auto)
	elif m.t > DURA_LIBRE:
		_explotar(m)

func _enganchar(m: Dictionary, o: Peleador) -> void:
	m.pasajero = o
	m.t = 0.0
	m.pos = Vector3(m.pos.x, maxf(m.pos.y, o.global_position.y + 1.0), m.pos.z)
	o.imponer(Peleador.E.MONTADO, m.dir * LLEVADO)
	partida.golpe(o.pecho(), true)
	partida.acierto(m.autor, false, false, o)

func _llevar(m: Dictionary, delta: float) -> void:
	var o: Peleador = m.pasajero
	if not o.vivo() or o.estado != Peleador.E.MONTADO: # se fue de la partida
		_explotar(m)
		return
	if m.t > 0.35:
		var meta := Basis.from_euler(Vector3(o.inclinacion, o.giro, 0)) * Vector3.FORWARD
		var ang: float = m.dir.angle_to(meta)
		if ang > 3.0:
			m.dir = m.dir.rotated(Vector3.UP, GIRO * delta)
		elif ang > 0.001:
			m.dir = m.dir.slerp(meta, minf(1.0, GIRO * delta / ang)).normalized()
	var paso: Vector3 = m.dir * LLEVADO * delta
	var r := _choque(m.pos, m.pos + paso + m.dir * 0.7, m.sin)
	m.pos += paso
	o.global_position = m.pos + m.dir * 0.4 + Vector3.DOWN * 0.95
	o.velocity = m.dir * LLEVADO
	o.rumbo = atan2(m.dir.x, m.dir.z)
	var choca: bool = not r.is_empty() or m.t > DURA_LLEVADO
	for x in partida.peleadores:
		if x != o and x.vivo() and not x.adentro() and x.pecho().distance_to(m.pos) < 1.2:
			choca = true
			x.danar(999, m.dir * 6.0 + Vector3.UP * 6.0, o, "misil") # impacto directo: mata
	if choca:
		_explotar(m, r.get("collider") as Auto)

# sin: el vehículo desde el que se tiró, que no lo frena
func _choque(desde: Vector3, hasta: Vector3, sin: Array) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, 1 | 4, sin))

func _explotar(m: Dictionary, contra: Auto = null) -> void:
	lista.erase(m)
	var culpable: Peleador = m.autor
	var o: Peleador = m.pasajero
	if o and o.vivo() and o.estado == Peleador.E.MONTADO:
		culpable = o # las eliminaciones de la explosión son de quien dirigía
		o.danar(999, -m.dir * 5.0 + Vector3.UP * 7.0, m.autor, "misil")
		partida.acierto(m.autor, false, true, o)
	if m.molotov: # rompe en el piso y deja un charco de fuego
		partida.rompibles._poner_zona(m.pos + Vector3.UP * 0.3, 2.8, Rompibles.Z.FUEGO, m.autor, 7.0)
		partida.explotar(m.pos, 2.6, 26, m.autor, 0.5)
		return
	if contra:
		contra.danar(GRANADA_AUTO if m.granada else DANO_AUTO, culpable)
	partida.explotar(m.pos, GRANADA_RADIO if m.granada else RADIO, GRANADA_DANO if m.granada else DANO, culpable)

# --- Red y dibujo ---

func empaquetar() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	for m in lista:
		f.append_array([m.id, m.pos.x, m.pos.y, m.pos.z, m.dir.x, m.dir.y, m.dir.z, float(m.granada) + float(m.mina)])
	return f

func _process(delta: float) -> void:
	if not partida.red.es_cliente():
		ver(lista, delta)

func ver(misiles: Array[Dictionary], delta: float) -> void:
	_estela -= delta
	var humea := _estela <= 0.0
	if humea:
		_estela = 0.05
	for i in MAX:
		_dibujos[i].hide()
		_granadas[i].hide()
		_minas[i].hide()
		if i < misiles.size():
			var d := _minas[i] if misiles[i].mina else (_granadas[i] if misiles[i].granada else _dibujos[i])
			d.show()
			var dir: Vector3 = misiles[i].dir
			d.global_transform = Transform3D(Basis.looking_at(dir, Vector3.RIGHT if absf(dir.y) > 0.98 else Vector3.UP), misiles[i].pos)
			if humea and not misiles[i].granada:
				partida.efectos.estela(d.global_position - dir * 0.4)
