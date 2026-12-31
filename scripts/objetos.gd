class_name Objetos
extends Node3D
# Armas y botiquines en el piso. El servidor manda la lista cuando cambia.
# En la partida común las armas vienen en cajas que caen del cielo y hay que romper; la luz dice qué tan buenas son.
const BOTIQUIN := 100
const MUNICION := 101
const CHALECO := 102
const PODERES := [103, 104, 105, 106] # en el orden de Poderes, desde el 1
const VUELVE_PODER := 35.0
const VUELVE := 12.0
const VUELVE_BAZOOCA := 30.0
const DURA_SUELTO := 20.0
const MAX := 48
const CAJAS := [110, 111, 112, 113]
const CALIDAD := [
	{"nombre": "Caja común", "color": Color(0.95, 0.95, 0.9), "sale": 46, "trae": [Armas.BATE, Armas.BATE, Armas.ESPADA, Armas.HACHA, Armas.MOLOTOV, MUNICION]},
	{"nombre": "Caja buena", "color": Color(0.25, 0.65, 1.0), "sale": 32, "trae": [Armas.SUBFUSIL, Armas.SUBFUSIL, Armas.ESCOPETA, Armas.HACHA, Armas.MINA, CHALECO]},
	{"nombre": "Caja rara", "color": Color(0.75, 0.3, 1.0), "sale": 16, "trae": [Armas.RIFLE, Armas.RIFLE, Armas.BALLESTA, Armas.MOTOSIERRA, Armas.LANZALLAMAS, Armas.CONFETI, Armas.GRAVEDAD]},
	{"nombre": "Caja legendaria", "color": Color(1.0, 0.75, 0.1), "sale": 6, "trae": [Armas.BAZOOCA, Armas.MINIGUN, Armas.LANZAGRANADAS, Armas.LASER]},
]
const CADA_CAJA := 12.0
const TOPE_CAJAS := 4
const VIDA_CAJA := 34
const CAE := 11.0 # metros por segundo
var _t_caja := 0.0
static var _malla_caja := {}
static var _forma_caja: BoxShape3D
var partida: Partida
var lista: Array[Dictionary] = [] # id, tipo, pos, desde, balas, reserva, lugar, t
var _vistas := {} # id -> nodo
var _espera := {} # lugar del mapa -> segundos para volver
var _id := 0

static func nombre(tipo: int) -> String:
	if tipo in CAJAS:
		return CALIDAD[tipo - 110].nombre
	if tipo in PODERES:
		return "Choclo gigante" if tipo == 106 else Poderes.nombre(tipo - 102)
	return {BOTIQUIN: "Botiquín", MUNICION: "Munición", CHALECO: "Chaleco con casco"}.get(tipo, "") if tipo >= BOTIQUIN else str(Armas.LISTA[tipo].nombre)

func reiniciar() -> void:
	lista.clear()
	_espera.clear()
	for i in partida.mapa.objetos.size():
		var tipo: int = partida.mapa.objetos[i][0]
		if _ganada(tipo) and (partida.campana.activa or tipo >= BOTIQUIN):
			_poner_del_mapa(i)
	_t_caja = CADA_CAJA
	if not partida.campana.activa and not partida.red.es_cliente():
		for k in 3:
			_tirar_caja()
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
			if o.lugar == -1:
				lista.erase(o)
				break

func soltar(tipo: int, cargadas: int, reserva: int, pos: Vector3, hacia: Vector3, de: Peleador = null) -> void:
	hacia.y = 0
	var espacio := get_world_3d().direct_space_state
	var desde := pos + Vector3.UP * 1.1
	var fin := desde + hacia.normalized().rotated(Vector3.UP, 0.0 if partida.mapa.costado else randf_range(-0.7, 0.7)) * randf_range(1.4, 2.4)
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
		if d < radio and o.tipo < BOTIQUIN and partida.sorpresa.deja_agarrar(o.tipo) and p.slots[Armas.LISTA[o.tipo].slot] != o.tipo:
			radio = d
			mejor = o
	return mejor

# E: cambia el arma de ese slot por la del piso.
func agarrar(p: Peleador, o: Dictionary, a_la_mano := false) -> void:
	if not partida.sorpresa.deja_agarrar(o.tipo):
		return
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
	if not partida.campana.activa:
		_t_caja -= delta
		if _t_caja <= 0.0:
			_t_caja = CADA_CAJA
			if lista.filter(func(x): return x.tipo in CAJAS).size() < TOPE_CAJAS:
				_tirar_caja()
				cambio()
	for i in _espera.keys():
		_espera[i] -= delta
		if _espera[i] <= 0.0:
			_espera.erase(i)
			_poner_del_mapa(i)
			cambio()
	for o in lista.duplicate():
		o.t += delta
		if o.lugar == -1 and o.t > DURA_SUELTO:
			_quitar(o)
			continue
		if o.tipo in CAJAS:
			for a in partida.autos:
				if absf(a.rapidez) > 5.0 and a.global_position.distance_to(o.pos) < 2.4:
					_abrir(o)
					break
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

# --- Cajas del cielo ---

func _tirar_caja() -> void:
	var puntos: Array = partida.mapa.objetos.filter(func(x): return x[0] < BOTIQUIN).map(func(x): return x[1])
	puntos = puntos.filter(func(p): return not lista.any(func(o): return o.pos.distance_to(p) < 3.0) and not partida.peleadores.any(func(q): return q.vivo() and q.global_position.distance_to(p) < 2.0))
	if puntos.is_empty():
		return
	var suerte := randi() % 100
	var cual := 0
	while suerte >= CALIDAD[cual].sale:
		suerte -= CALIDAD[cual].sale
		cual += 1
	var pos: Vector3 = puntos.pick_random()
	# Bajo techo cae desde el techo
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 1.3, pos + Vector3.UP * 34.0, 1))
	_agregar(CAJAS[cual], pos, Vector3(pos.x, maxf(pos.y, r.position.y - 1.3) if r else pos.y + 33.0, pos.z), VIDA_CAJA, 0, -2)
	if cual == 3:
		partida.sonar("aviso", pos + Vector3.UP * 3.0)

func golpear(id: int, dano: int, _autor: Peleador) -> void:
	if partida.red.es_cliente():
		return
	for o in lista:
		if o.id == id:
			o.balas -= dano
			partida.sonar("golpe", o.pos)
			if o.balas <= 0:
				_abrir(o)
			return

func _abrir(o: Dictionary) -> void:
	var q: Array = CALIDAD[o.tipo - 110].trae.filter(_ganada)
	var tipo: int = q.pick_random()
	var a: Dictionary = {} if tipo >= BOTIQUIN else Armas.LISTA[tipo]
	lista.erase(o)
	var desde: Vector3 = _vistas[o.id].position if _vistas.has(o.id) else o.pos
	partida.sonar("derrumbe", o.pos)
	_agregar(tipo, o.pos, desde + Vector3.UP * 0.7, a.get("cargador", 0), a.get("reserva", 0), -1)
	cambio()

func caja_cerca(p: Peleador) -> Dictionary:
	for o in lista:
		if o.tipo in CAJAS and p.global_position.distance_to(o.pos) < 3.5:
			return o
	return {}

func pegar(p: Peleador, dir: Vector3, alcance: float, dano: int) -> void:
	for o in lista.duplicate():
		if o.tipo in CAJAS and _vistas.has(o.id):
			var d: Vector3 = _vistas[o.id].position + Vector3.UP * 0.6 - p.pecho()
			var plano := Vector3(d.x, 0, d.z)
			if absf(d.y) < 1.7 and plano.length() < alcance + 0.4 and (plano.length() < 0.9 or dir.dot(plano.normalized()) > 0.35):
				golpear(o.id, maxi(dano, 12), p)

func explotar(pos: Vector3, radio: float, dano: int, autor: Peleador) -> void:
	for o in lista.duplicate():
		if o.tipo in CAJAS and _vistas.has(o.id):
			var d: float = _vistas[o.id].position.distance_to(pos)
			if d < radio:
				golpear(o.id, ceili(dano * (1.0 - d / radio)), autor)

func _caja(o: Dictionary) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 4 # la tocan las balas y los cuerpos; no tapa la vista de los bots
	b.collision_mask = 0
	if _forma_caja == null:
		_forma_caja = BoxShape3D.new()
		_forma_caja.size = Vector3.ONE * 1.2
	var f := CollisionShape3D.new()
	f.shape = _forma_caja
	f.position.y = 0.6
	b.add_child(f)
	var color: Color = CALIDAD[o.tipo - 110].color
	if not _malla_caja.has(o.tipo):
		_malla_caja[o.tipo] = [_dibujar_todo(o.tipo - 110), _dibujar_tela(color)]
	var m := MeshInstance3D.new()
	m.mesh = _malla_caja[o.tipo][0]
	m.material_override = _material_halo()
	m.visibility_range_end = 75.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.add_child(m)
	var tela := MeshInstance3D.new() # el paracaídas, mientras cae
	tela.name = "Tela"
	tela.mesh = _malla_caja[o.tipo][1]
	tela.material_override = Modelo.material_liso()
	tela.visible = o.desde.y - o.pos.y > 0.5
	tela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.add_child(tela)
	b.position = o.desde
	b.set_meta("id", o.id)
	b.set_meta("color", color)
	b.set_meta("desde", o.desde)
	b.set_meta("pos", o.pos)
	b.set_meta("t", 0.0)
	add_child(b)
	return b

# Lo que trae adentro, dibujado en los cuatro costados y en la tapa: dos garrotes cruzados, pistola, rayo y estrella.
const DIBUJOS := [
	["##........##", "###......###", ".###....###.", "..###..###..", "...######...", "....####....", "....####....", "...######...", ".#.##..##.#.", ".###....###.", ".###....###.", "##.#....#.##"],
	["............", ".........##.", "############", "############", "############", "#########...", "..####.#.#..", "..####..##..", ".####.......", ".####.......", ".####.......", "............"],
	["......####..", ".....####...", "....####....", "...####.....", "..########..", ".########...", "....####....", "...####.....", "..####......", "..###.......", ".##.........", ".#.........."],
	[".....##.....", ".....##.....", "....####....", "....####....", "############", ".##########.", "..########..", "...######...", "..########..", "..###..###..", ".###....###.", ".#........#."],
]
const GRADOS := 180.0 / PI # Modelo.caja gira en grados
const CUERPO := [Color(0.66, 0.45, 0.25), Color(0.2, 0.33, 0.5), Color(0.33, 0.2, 0.46), Color(0.2, 0.17, 0.2)]

static func _dibujar_caja(cual: int) -> Mesh:
	var n := Node3D.new()
	var color: Color = CALIDAD[cual].color
	var base: Color = CUERPO[cual]
	var placa := base.darkened(0.45)
	var herraje := Color(0.86, 0.68, 0.24) if cual == 3 else Color(0.5, 0.52, 0.56)
	for y in 4: # tablas, con las rendijas a la vista
		Modelo.caja(n, Vector3(1.12, 0.22, 1.12), Vector3.UP * (0.18 + 0.25 * y), base.lightened(0.07 * (y % 2)))
	Modelo.caja(n, Vector3(1.04, 0.98, 1.04), Vector3.UP * 0.55, base.darkened(0.5))
	Modelo.caja(n, Vector3(1.24, 0.16, 1.24), Vector3.UP * 1.12, base.lightened(0.14)) # la tapa
	Modelo.caja(n, Vector3(1.24, 0.1, 1.24), Vector3.UP * 0.05, base.darkened(0.25))
	for x in [-0.56, 0.56]: # esquineros
		for z in [-0.56, 0.56]:
			for y in [0.14, 1.12]:
				Modelo.caja(n, Vector3(0.24, 0.2, 0.24), Vector3(x, y, z), herraje)
	for k in 5: # en los costados y arriba: placa oscura con el dibujo de su color
		var b := Basis(Vector3.UP, PI * 0.5 * k) if k < 4 else Basis(Vector3.RIGHT, -PI * 0.5)
		var centro := Vector3(0, 0.58, 0) if k < 4 else Vector3(0, 0.6, 0)
		var z := 0.575 if k < 4 else 0.605
		Modelo.caja(n, Vector3(0.84, 0.84, 0.04), centro + b * Vector3(0, 0, z), placa, b.get_euler() * GRADOS)
	return Rompibles._fundir(n)

# La caja, el dibujo y el resplandor en una sola malla: una orden de dibujo por caja. El material no recibe luz, así
# que la sombra de cada cara va pintada.
static func _dibujar_todo(cual: int) -> Mesh:
	var d := MeshDataTool.new()
	var caja := ArrayMesh.new()
	caja.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _dibujar_caja(cual).surface_get_arrays(0))
	d.create_from_surface(caja, 0)
	for i in d.get_vertex_count():
		var n := d.get_vertex_normal(i).abs()
		var c := d.get_vertex_color(i).darkened(0.0 if n.y > 0.7 else (0.14 if n.z > n.x else 0.28))
		d.set_vertex_color(i, Color(c, 1.0))
	caja.clear_surfaces()
	d.commit_to_surface(caja)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(caja, 0, Transform3D())
	st.append_from(_dibujar_halo(cual), 0, Transform3D()) # al final: es lo transparente
	return st.commit()

static func _dibujar_tela(color: Color) -> Mesh:
	var n := Node3D.new()
	for k in 8:
		var g := TAU * k / 8.0
		var b := Basis(Vector3.UP, g)
		Modelo.caja(n, Vector3(1.0, 0.07, 0.85), b * Vector3(0, 3.45, 0.42), color if k % 2 else Color(0.96, 0.95, 0.92), Vector3(0.28, g, 0) * GRADOS)
		Modelo.caja(n, Vector3(1.12, 0.07, 0.8), b * Vector3(0, 3.08, 1.12), color if k % 2 else Color(0.96, 0.95, 0.92), Vector3(0.75, g, 0) * GRADOS)
	for x in [-0.5, 0.5]:
		for z in [-0.5, 0.5]:
			var d := Vector3(x * 1.7, 2.75, z * 1.7) - Vector3(x, 1.2, z)
			Modelo.caja(n, Vector3(0.03, 0.03, d.length()), Vector3(x, 1.2, z) + d * 0.5, Color(0.25, 0.22, 0.2), Basis.looking_at(d.normalized()).get_euler() * GRADOS)
	return Rompibles._fundir(n)

# Una pared de luz alrededor, que se desvanece al subir: se ve de lejos y no parece una cosa sólida.
static func _dibujar_halo(cual: int) -> Mesh:
	var color: Color = CALIDAD[cual].color
	var n := Node3D.new() # el dibujo va en esta malla para que brille aunque esté oscuro
	for k in 5:
		var b := Basis(Vector3.UP, PI * 0.5 * k) if k < 4 else Basis(Vector3.RIGHT, -PI * 0.5)
		var centro := Vector3(0, 0.58, 0) if k < 4 else Vector3(0, 0.6, 0)
		var z := 0.575 if k < 4 else 0.605
		for f in 12:
			var fila: String = DIBUJOS[cual][f]
			var i := 0
			while i < 12: # cada tramo seguido es una sola pieza
				if fila[i] != "#":
					i += 1
					continue
				var j := i
				while j < 12 and fila[j] == "#":
					j += 1
				Modelo.caja(n, Vector3(0.063 * (j - i), 0.065, 0.05), centro + b * Vector3(((i + j) * 0.5 - 6.0) * 0.063, (5.5 - f) * 0.063, z + 0.02), color, b.get_euler() * GRADOS)
				i = j
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for k in 12:
		var a := TAU * k / 12.0
		var b := TAU * (k + 1) / 12.0
		var p := [Vector3(cos(a) * 1.05, 0.03, sin(a) * 1.05), Vector3(cos(b) * 1.05, 0.03, sin(b) * 1.05), Vector3(cos(a) * 1.35, 2.6, sin(a) * 1.35), Vector3(cos(b) * 1.35, 2.6, sin(b) * 1.35)]
		for i in [0, 2, 1, 1, 2, 3]: # se ve solo la pared de atrás: la caja queda limpia
			st.set_color(Color(color, 0.42 if i < 2 else 0.0))
			st.add_vertex(p[i])
	st.index() # sin esto no se puede juntar con la otra
	var luz := st.commit()
	st.clear()
	st.append_from(Rompibles._fundir(n), 0, Transform3D())
	st.append_from(luz, 0, Transform3D())
	return st.commit()

static var _mat_halo: StandardMaterial3D
static func _material_halo() -> StandardMaterial3D:
	if _mat_halo == null:
		_mat_halo = StandardMaterial3D.new()
		_mat_halo.vertex_color_use_as_albedo = true
		_mat_halo.vertex_color_is_srgb = true
		_mat_halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_halo.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		_mat_halo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _mat_halo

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
		if tipo in [BOTIQUIN, MUNICION, CHALECO] + PODERES + CAJAS or (tipo > 0 and tipo < Armas.LISTA.size()):
			lista.append({"id": int(f[i]), "tipo": tipo, "pos": Vector3(f[i + 2], f[i + 3], f[i + 4]), "desde": Vector3(f[i + 5], f[i + 6], f[i + 7]), "t": 0.0, "lugar": 0, "balas": 0, "reserva": 0, "de": null})
	_dibujar()

func _dibujar() -> void:
	var quedan := {}
	for o in lista:
		quedan[o.id] = true
		if not _vistas.has(o.id) and o.tipo in CAJAS:
			_vistas[o.id] = _caja(o)
		elif not _vistas.has(o.id):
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
			if _vistas[id].has_meta("id"): # se rompió: astillas de su color
				for k in 12:
					partida.efectos._nube(_vistas[id].position + Vector3.UP * 0.6, Vector3(randf_range(-4, 4), randf_range(1, 6), randf_range(-4, 4)), 0.35, 0.5, _vistas[id].get_meta("color") if k % 2 else Color(0.5, 0.36, 0.22))
			_vistas[id].queue_free()
			_vistas.erase(id)

func _process(delta: float) -> void:
	for n: Node3D in _vistas.values():
		var t: float = n.get_meta("t") + delta * 2.0
		n.set_meta("t", t)
		var pos: Vector3 = n.get_meta("pos")
		if n.has_meta("id"):
			var alto := maxf(0.0, n.get_meta("desde").y - pos.y - t * 0.5 * CAE)
			n.position = pos + Vector3.UP * alto
			var cae := alto > 0.0
			if n.get_node("Tela").visible != cae:
				n.get_node("Tela").visible = cae
			continue
		if t < 1.0:
			var desde: Vector3 = n.get_meta("desde")
			n.position = desde.lerp(pos + Vector3.UP * 0.6, t) + Vector3.UP * 4.0 * t * (1.0 - t) * 0.9
			n.rotation = Vector3(t * 14.0, t * 5.0, 0)
		else:
			n.position = pos + Vector3.UP * (0.6 + 0.08 * sin(t * 2.0))
			n.rotation = Vector3(0, t, 0)
