class_name Rutas
extends Node
# Caminos para los bots: una grilla de puntos sobre todos los pisos, unida con AStar.
# En el juego publicado ya viene calculada (caminos/, ver tools/hornear.gd). Si no, se arma de a poco al cargar el
# mapa, sin pasarse de PRESUPUESTO en cada paso. Solo la usa quien simula los bots.
const PRESUPUESTO := 2500 # microsegundos por paso
const SUBE_SALTANDO := 3.4 # hasta esta altura se llega saltando y agarrándose del borde
var PASO := 1.5 # lo decide el mapa
var mapa: Mapa
var ignorar: Array[RID] = [] # cajas y barriles: se esquivan, no cortan el camino
var lista := false
var _a := AStar3D.new()
var _q := PhysicsRayQueryParameters3D.new() # una sola: cargarle la lista de ignorados es lo caro
var _col := {} # Vector2i -> ids de los pisos de esa columna
var _fila := 0
var _columna := 0
var _etapa := 0
var _nx := 0
var _nz := 0
var _z0 := 0.0 # la primera fila; de costado hay una sola

func armar(m: Mapa, sin: Array[RID], numero := -1) -> void:
	mapa = m
	ignorar = sin
	_q.collision_mask = 1
	_q.exclude = sin
	lista = false
	_a.clear()
	_col.clear()
	_fila = 0
	_columna = 0
	_mar = null
	_etapa = -2 # la física tarda un instante en ver el mapa nuevo
	PASO = m.paso_rutas
	_nx = int(m.zona.size.x / PASO)
	_nz = 0 if m.costado else int(m.zona.size.y / PASO)
	_z0 = 0.0 if m.costado else m.zona.position.y
	if numero >= 0:
		lista = cargar(archivo(numero), version())

func _physics_process(_delta: float) -> void:
	if lista or mapa == null:
		return
	if _etapa < 0:
		_etapa += 1
		return
	var empezo := Time.get_ticks_usec()
	var tope := 15000 if DisplayServer.get_name() == "headless" else PRESUPUESTO
	while Time.get_ticks_usec() - empezo < tope:
		if _etapa == 0:
			_pisos(_columna, _fila)
		else:
			_unir(_columna, _fila)
		_columna += 1
		if _columna <= _nx:
			continue
		_columna = 0
		_fila += 1
		if _fila > _nz:
			_fila = 0
			_etapa += 1
			if _etapa == 2:
				_escaleras()
				_mares()
				lista = true
				return

# --- Ya calculada ---

static func archivo(numero: int) -> String:
	return "res://caminos/%d.bin" % numero

# Sin publicar es 0: ahí se calcula siempre, porque los mapas van cambiando.
static func version() -> String:
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	return "" if v == "0" else v

func guardar(ruta: String, de: String) -> void:
	var de_columna := {}
	for c in _col:
		for id in _col[c]:
			de_columna[id] = c
	var ids := _a.get_point_ids()
	var orden := {}
	var puntos_ := PackedVector3Array()
	var pesos := PackedByteArray()
	var columnas := PackedInt32Array()
	for id in ids:
		orden[id] = puntos_.size()
		puntos_.append(_a.get_point_position(id))
		pesos.append(int(_a.get_point_weight_scale(id) > 1.0))
		var c: Vector2i = de_columna.get(id, Vector2i(-1, -1))
		columnas.append_array([c.x, c.y])
	var dobles := PackedInt32Array() # de ida y vuelta
	var simples := PackedInt32Array() # solo de ida
	for id in ids:
		for o in _a.get_point_connections(id):
			if not _a.are_points_connected(o, id, false):
				simples.append_array([orden[id], orden[o]])
			elif id < o:
				dobles.append_array([orden[id], orden[o]])
	var mar := PackedByteArray()
	if _mar:
		for x in _mar.region.size.x:
			for z in _mar.region.size.y:
				mar.append(int(_mar.is_point_solid(Vector2i(x, z))))
	var f := FileAccess.open_compressed(ruta, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	f.store_var({"de": de, "puntos": puntos_, "pesos": pesos, "columnas": columnas, "dobles": dobles, "simples": simples, "mar": mar})

# Solo sirve la que se calculó con esta misma versión del juego: si un mapa cambió, la vieja mandaría contra las paredes.
func cargar(ruta: String, de: String) -> bool:
	if de == "" or not FileAccess.file_exists(ruta):
		return false
	var f := FileAccess.open_compressed(ruta, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return false
	var d: Dictionary = f.get_var()
	if d.de != de:
		return false
	_a.reserve_space(maxi(1, d.puntos.size()))
	for i in d.puntos.size():
		_a.add_point(i, d.puntos[i], 2.5 if d.pesos[i] else 1.0)
		var c := Vector2i(d.columnas[i * 2], d.columnas[i * 2 + 1])
		if c.x >= 0:
			if _col.has(c):
				_col[c].append(i)
			else:
				_col[c] = [i]
	for i in range(0, d.dobles.size(), 2):
		_a.connect_points(d.dobles[i], d.dobles[i + 1])
	for i in range(0, d.simples.size(), 2):
		_a.connect_points(d.simples[i], d.simples[i + 1], false)
	if d.mar:
		_mar = _grilla_mar()
		for i in d.mar.size():
			if d.mar[i]:
				_mar.set_point_solid(Vector2i(i / _mar.region.size.y, i % _mar.region.size.y))
	lista = true
	return true

func _espacio() -> PhysicsDirectSpaceState3D:
	return mapa.get_world_3d().direct_space_state

func _rayo(a: Vector3, b: Vector3) -> Dictionary:
	_q.from = a
	_q.to = b
	return _espacio().intersect_ray(_q)

func _pisos(ix: int, iz: int) -> void:
	var x := mapa.zona.position.x + ix * PASO + 0.03 # corrido: justo en la unión de dos losas el rayo no toca nada
	var z := _z0 + iz * PASO + 0.03
	var y := 20.0
	var ids: Array[int] = []
	for n in 6:
		var r := _rayo(Vector3(x, y, z), Vector3(x, -8, z))
		if r.is_empty():
			break
		y = r.position.y - 0.15
		if r.position.y < mapa.agua_en(r.position + Vector3.UP * 0.05) - 1.0: # al fondo del mar no se camina
			break
		if r.normal.y < 0.7 or mapa.peligro_en(r.position + Vector3.UP * 0.3) or _rayo(r.position + Vector3.UP * 0.1, r.position + Vector3.UP * 1.75):
			continue
		var id := _a.get_available_point_id()
		_a.add_point(id, r.position)
		ids.append(id)
		# Pegado a un borde o una pared cuesta más: así van por el medio.
		for d in [Vector3(0.7, 0, 0), Vector3(-0.7, 0, 0), Vector3(0, 0, 0.7), Vector3(0, 0, -0.7)]:
			if _rayo(r.position + Vector3.UP * 0.9, r.position + Vector3.UP * 0.9 + d) or _rayo(r.position + d + Vector3.UP * 0.9, r.position + d + Vector3.DOWN * 1.2).is_empty():
				_a.set_point_weight_scale(id, 2.5)
	_col[Vector2i(ix, iz)] = ids

func _unir(ix: int, iz: int) -> void:
	for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
		for a in _col.get(Vector2i(ix, iz), []):
			for b in _col.get(Vector2i(ix, iz) + d, []):
				_enlazar(a, b, d.x != 0 and d.y != 0)

func _enlazar(a: int, b: int, diagonal: bool) -> void:
	var pa := _a.get_point_position(a)
	var pb := _a.get_point_position(b)
	if pa.y > pb.y:
		var x := a
		a = b
		b = x
		pa = _a.get_point_position(a)
		pb = _a.get_point_position(b)
	var sube := pb.y - pa.y
	if sube > 4.2 or (diagonal and sube > 1.2):
		return
	var h := pb.y
	var libre := true
	for alto in ([0.5, 1.4] if sube < 1.2 else [0.3, 1.0]): # por arriba del escalón
		var base: Vector3 = Vector3.UP * float(alto)
		var desde: Vector3 = pa + base if sube < 1.2 else Vector3(pa.x, h, pa.z) + base
		if _rayo(desde, pb + base) or _rayo(pb + base, desde):
			libre = false
	if not libre:
		return
	# A mitad de camino tiene que haber piso, o es un hueco
	var medio := (pa + pb) * 0.5
	var r := _rayo(medio + Vector3.UP * 0.9, medio + Vector3.DOWN * (1.0 + sube))
	if r.is_empty():
		return
	if sube < 1.2:
		_a.connect_points(a, b)
		return
	# Solo se puede bajar, y sin techo ni rampa entre los dos pisos
	var baja := _rayo(Vector3(pa.x, h + 0.3, pa.z), pa + Vector3.DOWN * 0.3)
	if baja and absf(baja.position.y - pa.y) < 0.2:
		_a.connect_points(b, a, mapa.costado and sube < SUBE_SALTANDO)

func _escaleras() -> void:
	for e in mapa.escaleras:
		var abajo := _cerca(e.pie - e.dir * 0.6)
		var arriba := _cerca(e.pie + Vector3.UP * e.alto + e.dir * 1.5)
		if abajo < 0 or arriba < 0:
			continue
		var pie := _a.get_available_point_id()
		_a.add_point(pie, e.pie)
		var punta := _a.get_available_point_id()
		_a.add_point(punta, e.pie + Vector3.UP * e.alto + e.dir * 0.9)
		_a.connect_points(abajo, pie)
		_a.connect_points(pie, punta) # bajando, la escalera frena la caída
		_a.connect_points(punta, arriba)

# Grilla aparte para las lanchas: por dónde hay agua libre.
const CELDA_MAR := 6.0
var _mar: AStarGrid2D = null

func _mares() -> void:
	_mar = null
	if mapa.aguas.is_empty():
		return
	_mar = _grilla_mar()
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = BoxShape3D.new()
	q.shape.size = Vector3(CELDA_MAR + 1.5, 1.0, CELDA_MAR + 1.5)
	q.collision_mask = 1
	for x in _mar.region.size.x:
		for z in _mar.region.size.y:
			var p := _celda(Vector2i(x, z))
			var sup := mapa.agua_en(p)
			q.transform.origin = Vector3(p.x, sup, p.z)
			_mar.set_point_solid(Vector2i(x, z), sup < -100.0 or not _espacio().intersect_shape(q, 1).is_empty())

func _grilla_mar() -> AStarGrid2D:
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, int(mapa.zona.size.x / CELDA_MAR), int(mapa.zona.size.y / CELDA_MAR))
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	return g

func _celda(c: Vector2i) -> Vector3:
	return Vector3(mapa.zona.position.x + (c.x + 0.5) * CELDA_MAR, mapa.aguas[0].end.y - 0.2, mapa.zona.position.y + (c.y + 0.5) * CELDA_MAR)

func _celda_libre(p: Vector3) -> Vector2i:
	var c := Vector2i(floori((p.x - mapa.zona.position.x) / CELDA_MAR), floori((p.z - mapa.zona.position.y) / CELDA_MAR)).clamp(Vector2i.ZERO, _mar.region.size - Vector2i.ONE)
	for r in 9:
		var mejor := Vector2i(-1, -1)
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				var o := c + Vector2i(dx, dz)
				if maxi(absi(dx), absi(dz)) == r and _mar.region.has_point(o) and not _mar.is_point_solid(o) and (mejor.x < 0 or _celda(o).distance_to(p) < _celda(mejor).distance_to(p)):
					mejor = o
		if mejor.x >= 0:
			return mejor
	return Vector2i(-1, -1)

# Camino por agua hasta lo más cerca que se pueda llegar.
func camino_mar(desde: Vector3, hasta: Vector3) -> PackedVector3Array:
	var r := PackedVector3Array()
	if _mar == null:
		return r
	var a := _celda_libre(desde)
	var b := _celda_libre(hasta)
	if a.x < 0 or b.x < 0:
		return r
	for c in _mar.get_id_path(a, b, true):
		r.append(_celda(c))
	return r

func _cerca(p: Vector3) -> int:
	var c := Vector2i(roundi((p.x - mapa.zona.position.x) / PASO), roundi((p.z - _z0) / PASO))
	var mejor := -1
	var record := 9.0
	for dx in range(-2, 3):
		for dz in range(-2, 3):
			for id in _col.get(c + Vector2i(dx, dz), []):
				var q := _a.get_point_position(id)
				var d := Vector2(q.x - p.x, q.z - p.z).length() + absf(q.y - p.y) * 3.0
				if d < record:
					record = d
					mejor = id
	return mejor

func camino(desde: Vector3, hasta: Vector3) -> PackedVector3Array:
	if not lista:
		return PackedVector3Array()
	var a := _cerca(desde)
	var b := _cerca(hasta)
	if a < 0 or b < 0:
		return PackedVector3Array()
	return _a.get_point_path(a, b)

# El lugar firme más cercano, o el mismo punto si no hay ninguno.
func firme(p: Vector3) -> Vector3:
	var id := _cerca(p) if lista else -1
	return p if id < 0 else _a.get_point_position(id)

func puntos() -> int:
	return _a.get_point_count()
