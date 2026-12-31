class_name Objetos
extends Node3D
# Armas y botiquines en el piso. El servidor manda la lista cuando cambia.
const BOTIQUIN := 100
const MUNICION := 101
const CHALECO := 102
const PODERES := [103, 104, 105, 106] # en el orden de Poderes, desde el 1
const VUELVE_PODER := 35.0
const VUELVE := 12.0
const VUELVE_BAZOOCA := 30.0
const DURA_SUELTO := 20.0
const MAX := 48
var partida: Partida
var lista: Array[Dictionary] = [] # id, tipo, pos, desde, balas, reserva, lugar, t
var _vistas := {} # id -> nodo
var _espera := {} # lugar del mapa -> segundos para volver
var _id := 0

static func nombre(tipo: int) -> String:
	if tipo in PODERES:
		return "Choclo gigante" if tipo == 106 else Poderes.nombre(tipo - 102)
	return {BOTIQUIN: "Botiquín", MUNICION: "Munición", CHALECO: "Chaleco"}.get(tipo, "") if tipo >= BOTIQUIN else str(Armas.LISTA[tipo].nombre)

func reiniciar() -> void:
	lista.clear()
	_espera.clear()
	for i in partida.mapa.objetos.size():
		if _ganada(partida.mapa.objetos[i][0]):
			_poner_del_mapa(i)
	cambio()

# Las armas especiales aparecen si están en los premios de la partida: hoy, siempre.
func _ganada(tipo: int) -> bool:
	return tipo >= BOTIQUIN or not Armas.LISTA[tipo].has("premio") or partida.campana.tiene(Armas.LISTA[tipo].premio)

func _poner_del_mapa(i: int) -> void:
	var tipo: int = partida.mapa.objetos[i][0]
	if not partida.campana.activa and randf() < 0.5: # las armas especiales también salen en los demás mapas
		var otra: int = {Armas.HACHA: Armas.MOTOSIERRA, Armas.LANZAGRANADAS: Armas.MOLOTOV, Armas.PISTOLA: Armas.BALLESTA, Armas.SUBFUSIL: Armas.BALLESTA, Armas.RIFLE: Armas.LASER, Armas.ESCOPETA: Armas.MINA, Armas.MINIGUN: Armas.GRAVEDAD, Armas.BAZOOCA: Armas.CONFETI}.get(tipo, tipo)
		tipo = otra if _ganada(otra) else tipo
	var a: Dictionary = {} if tipo >= BOTIQUIN else Armas.LISTA[tipo]
	_agregar(tipo, partida.mapa.objetos[i][1], partida.mapa.objetos[i][1], a.get("cargador", 0), a.get("reserva", 0), i)

func _agregar(tipo: int, pos: Vector3, desde: Vector3, cargadas: int, reserva: int, lugar: int, de: Peleador = null) -> void:
	_id += 1
	lista.append({"id": _id, "tipo": tipo, "pos": pos, "desde": desde, "balas": cargadas, "reserva": reserva, "lugar": lugar, "t": 0.0, "de": de})
	if lista.size() > MAX: # se va el suelto más viejo
		for o in lista:
			if o.lugar < 0:
				lista.erase(o)
				break

func soltar(tipo: int, cargadas: int, reserva: int, pos: Vector3, hacia: Vector3, de: Peleador = null) -> void:
	hacia.y = 0
	var espacio := get_world_3d().direct_space_state
	var desde := pos + Vector3.UP * 1.1
	var fin := desde + hacia.normalized().rotated(Vector3.UP, randf_range(-0.7, 0.7)) * randf_range(1.4, 2.4)
	var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(desde, fin, 1))
	if r:
		fin = desde.lerp(r.position, 0.7)
	r = espacio.intersect_ray(PhysicsRayQueryParameters3D.create(fin, fin + Vector3.DOWN * 20.0, 1))
	if r.is_empty():
		return
	_agregar(tipo, r.position, desde, cargadas, reserva, -1, de)
	cambio()

func _quitar(o: Dictionary) -> void:
	if o.lugar >= 0:
		_espera[o.lugar] = VUELVE_PODER if o.tipo in PODERES else VUELVE_BAZOOCA if o.tipo in [Armas.BAZOOCA, Armas.MINIGUN, Armas.LANZAGRANADAS, Armas.LANZALLAMAS, CHALECO] else VUELVE
	lista.erase(o)
	cambio()

# Arma del piso que puede agarrar con E: una distinta de la que ya lleva en ese slot.
func para_agarrar(p: Peleador) -> Dictionary:
	if p.poder:
		return {}
	var radio := 2.0
	var mejor := {}
	for o in lista:
		var d: float = p.global_position.distance_to(o.pos)
		if d < radio and o.tipo < BOTIQUIN and p.slots[Armas.LISTA[o.tipo].slot] != o.tipo:
			radio = d
			mejor = o
	return mejor

# E: cambia el arma de ese slot por la del piso.
func agarrar(p: Peleador, o: Dictionary, a_la_mano := false) -> void:
	var s: int = Armas.LISTA[o.tipo].slot
	var tenia := p.slots[s]
	if tenia > Armas.PUNOS:
		soltar(tenia, p.balas[tenia], p.reservas[tenia], p.global_position, Basis(Vector3.UP, p.giro) * Vector3.BACK, p)
	p.recibir_arma(o.tipo, o.balas, o.reserva, a_la_mano)
	partida.sonar("recarga", p.global_position)
	_quitar(o)

func _physics_process(delta: float) -> void:
	if partida.red.es_cliente():
		return
	for i in _espera.keys():
		_espera[i] -= delta
		if _espera[i] <= 0.0:
			_espera.erase(i)
			_poner_del_mapa(i)
			cambio()
	for o in lista.duplicate():
		o.t += delta
		if o.lugar < 0 and o.t > DURA_SUELTO:
			_quitar(o)
			continue
		if o.t < 0.6:
			continue
		for p in partida.peleadores:
			if p.vivo() and not p.adentro() and not (partida.campana.activa and p.equipo == 2) and p.estado == Peleador.E.NORMAL and p.global_position.distance_to(o.pos) < 1.2 and (o.de != p or o.t > 3.0) and _pasar(p, o):
				break

# Al pasar por encima: cura, completa balas o llena un slot vacío.
func _pasar(p: Peleador, o: Dictionary) -> bool:
	if o.tipo in PODERES:
		if p.auto or p.poder == o.tipo - 102:
			return false
		p.poner_poder(o.tipo - 102)
		_quitar(o)
		return true
	if p.poder and o.tipo != BOTIQUIN:
		return false
	if o.tipo == BOTIQUIN:
		if p.vida >= p.vida_max:
			return false
		p.vida = mini(p.vida_max, p.vida + 50)
		partida.sonar("recarga", p.global_position)
		_quitar(o)
		return true
	if o.tipo == CHALECO:
		if p.chaleco >= Peleador.CHALECO_MAX:
			return false
		p.chaleco = Peleador.CHALECO_MAX
		partida.sonar("recarga", p.global_position)
		_quitar(o)
		return true
	if o.tipo == MUNICION: # llena la reserva de todo menos la bazooca
		var sirvio := false
		for s in [2, 3]:
			var w := p.slots[s]
			if w >= 0 and w != Armas.BAZOOCA and p.reservas[w] < Armas.LISTA[w].reserva:
				p.reservas[w] = Armas.LISTA[w].reserva
				sirvio = true
		if sirvio:
			partida.sonar("recarga", p.global_position)
			_quitar(o)
		return sirvio
	var a := Armas.LISTA[o.tipo]
	if p.libre(a.slot):
		agarrar(p, o)
		return true
	if p.slots[a.slot] == o.tipo and not a.melee and p.reservas[o.tipo] < a.reserva and o.balas + o.reserva > 0:
		p.reservas[o.tipo] = mini(a.reserva, p.reservas[o.tipo] + o.balas + o.reserva)
		partida.sonar("recarga", p.global_position)
		_quitar(o)
		return true
	return false

# --- Red y dibujo ---

func cambio() -> void:
	_dibujar()
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.objetos.rpc(empaquetar())

func empaquetar() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	for o in lista:
		f.append_array([o.id, o.tipo, o.pos.x, o.pos.y, o.pos.z, o.desde.x, o.desde.y, o.desde.z])
	return f

func desempaquetar(f: PackedFloat32Array) -> void:
	lista.clear()
	for i in range(0, f.size() - 7, 8):
		var tipo := int(f[i + 1])
		if tipo in [BOTIQUIN, MUNICION, CHALECO] + PODERES or (tipo > 0 and tipo < Armas.LISTA.size()):
			lista.append({"id": int(f[i]), "tipo": tipo, "pos": Vector3(f[i + 2], f[i + 3], f[i + 4]), "desde": Vector3(f[i + 5], f[i + 6], f[i + 7]), "t": 0.0, "lugar": 0, "balas": 0, "reserva": 0, "de": null})
	_dibujar()

func _dibujar() -> void:
	var quedan := {}
	for o in lista:
		quedan[o.id] = true
		if not _vistas.has(o.id):
			var n := Modelo.arma_unida("poder%d" % (o.tipo - 102) if o.tipo in PODERES else "botiquin" if o.tipo == BOTIQUIN else "municion" if o.tipo == MUNICION else "chaleco" if o.tipo == CHALECO else Armas.LISTA[o.tipo].modelo, false)
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.visibility_range_end = 90.0 if o.tipo in PODERES else 32.0
			n.scale = Vector3.ONE * (2.0 if o.tipo in PODERES else 1.25)
			n.position = o.pos + Vector3.UP * 0.6
			n.set_meta("desde", o.desde)
			n.set_meta("pos", o.pos)
			n.set_meta("t", 0.0 if o.desde != o.pos else 1.0)
			add_child(n)
			_vistas[o.id] = n
	for id in _vistas.keys():
		if not quedan.has(id):
			_vistas[id].queue_free()
			_vistas.erase(id)

func _process(delta: float) -> void:
	for n: Node3D in _vistas.values():
		var t: float = n.get_meta("t") + delta * 2.0
		n.set_meta("t", t)
		var pos: Vector3 = n.get_meta("pos")
		if t < 1.0:
			var desde: Vector3 = n.get_meta("desde")
			n.position = desde.lerp(pos + Vector3.UP * 0.6, t) + Vector3.UP * 4.0 * t * (1.0 - t) * 0.9
			n.rotation = Vector3(t * 14.0, t * 5.0, 0)
		else:
			n.position = pos + Vector3.UP * (0.6 + 0.08 * sin(t * 2.0))
			n.rotation = Vector3(0, t, 0)
