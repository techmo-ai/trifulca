class_name Rutas
extends Node
# Caminos para los bots: una grilla de puntos sobre todos los pisos, unida con AStar.
# Se arma de a poco al cargar el mapa, así no traba el juego. Solo la usa quien simula los bots.
var PASO := 1.5 # lo decide el mapa
var mapa: Mapa
var ignorar: Array[RID] = [] # cajas y barriles: se esquivan, no cortan el camino
var lista := false
var _a := AStar3D.new()
var _q := PhysicsRayQueryParameters3D.new() # una sola: cargarle la lista de ignorados es lo caro
var _col := {} # Vector2i -> ids de los pisos de esa columna
var _fila := 0
var _etapa := 0
var _nx := 0
var _nz := 0

func armar(m: Mapa, sin: Array[RID]) -> void:
	mapa = m
	ignorar = sin
	_q.collision_mask = 1
	_q.exclude = sin
	lista = false
	_a.clear()
	_col.clear()
	_fila = 0
	_etapa = -2 # la física tarda un instante en ver el mapa nuevo
	PASO = m.paso_rutas
	_nx = int(m.zona.size.x / PASO)
	_nz = int(m.zona.size.y / PASO)

func _physics_process(_delta: float) -> void:
	if lista or mapa == null:
		return
	if _etapa < 0:
		_etapa += 1
		return
	var empezo := Time.get_ticks_usec()
	for k in 3:
		if k > 0 and Time.get_ticks_usec() - empezo > 5000: # en una PC lenta tarda más, pero no traba
			return
		if _etapa == 0:
			_pisos(_fila)
		else:
			_unir(_fila)
		_fila += 1
		if _fila > _nz:
			_fila = 0
			_etapa += 1
			if _etapa == 2:
				_escaleras()
				lista = true
				return

func _espacio() -> PhysicsDirectSpaceState3D:
	return mapa.get_world_3d().direct_space_state

func _rayo(a: Vector3, b: Vector3) -> Dictionary:
	_q.from = a
	_q.to = b
	return _espacio().intersect_ray(_q)

func _pisos(iz: int) -> void:
	for ix in _nx + 1:
		var x := mapa.zona.position.x + ix * PASO + 0.03 # corrido: justo en la unión de dos losas el rayo no toca nada
		var z := mapa.zona.position.y + iz * PASO + 0.03
		var y := 20.0
		var ids: Array[int] = []
		for n in 6:
			var r := _rayo(Vector3(x, y, z), Vector3(x, -8, z))
			if r.is_empty():
				break
			y = r.position.y - 0.15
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

func _unir(iz: int) -> void:
	for ix in _nx + 1:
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
		_a.connect_points(b, a, false)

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

func _cerca(p: Vector3) -> int:
	var c := Vector2i(roundi((p.x - mapa.zona.position.x) / PASO), roundi((p.z - mapa.zona.position.y) / PASO))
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
