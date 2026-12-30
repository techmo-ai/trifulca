class_name Sangre
extends Node3D
# Gotas y manchas. Dos MultiMesh: por más sangre que haya, son dos órdenes de dibujo.
const GOTAS := 90
const MANCHAS := 70
const ROJO := Color(0.62, 0.03, 0.04)
var _gotas: MultiMesh
var _manchas: MultiMesh
var _datos: Array[Dictionary] = [] # pos, vel, t, piso, tam
var _g := 0
var _m := 0
var manchadas := 0 # lo usan las pruebas

func _ready() -> void:
	var gota := BoxMesh.new()
	gota.size = Vector3.ONE * 0.07
	_gotas = _crear(gota, GOTAS)
	_manchas = _crear(Modelo.torno([[0.0, 0.5, 0.5], [0.004, 0.42, 0.42]], 9), MANCHAS)
	for i in GOTAS:
		_datos.append({"t": 9.0, "pos": Vector3.ZERO, "vel": Vector3.ZERO, "piso": 0.0, "tam": 1.0})

func limpiar() -> void:
	for i in MANCHAS:
		_manchas.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))

func _crear(malla: Mesh, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = mm
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodo.material_override = Util.material(ROJO)
	nodo.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 200, 400))
	add_child(nodo)
	return mm

func _rayo(desde: Vector3, hasta: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(desde, hasta, 1))

func manchar(pos: Vector3, normal: Vector3, tam: float) -> void:
	var lado := normal.cross(Vector3.RIGHT if absf(normal.x) < 0.9 else Vector3.UP).normalized()
	var base := Basis(lado, normal, lado.cross(normal)).rotated(normal, randf() * TAU)
	base = base * Basis.from_scale(Vector3(tam * randf_range(0.7, 1.3), 1.0, tam))
	_manchas.set_instance_transform(_m, Transform3D(base, pos + normal * (0.012 + 0.0004 * (_m % 20))))
	_m = (_m + 1) % MANCHAS
	manchadas += 1

# Gotas hacia "dir", mancha abajo y en la pared de atrás si está cerca.
func chorro(pos: Vector3, dir: Vector3, cantidad: int) -> void:
	var abajo := _rayo(pos, pos + Vector3.DOWN * 12.0)
	var piso: float = abajo.position.y if abajo else -100.0
	for i in cantidad:
		var vel := dir * randf_range(0.5, 4.5) + Vector3(randf_range(-1.6, 1.6), randf_range(0.5, 3.6), randf_range(-1.6, 1.6))
		_datos[_g] = {"t": 0.0, "pos": pos, "vel": vel, "piso": piso, "tam": randf_range(0.6, 1.5)}
		_g = (_g + 1) % GOTAS
	var pared := _rayo(pos, pos + dir * 2.6)
	if pared:
		manchar(pared.position, pared.normal, 0.3 + cantidad * 0.03)

func charco(pos: Vector3, tam: float) -> void:
	var r := _rayo(pos + Vector3.UP * 0.4, pos + Vector3.DOWN * 3.0)
	if r:
		manchar(r.position, r.normal, tam)

func _process(delta: float) -> void:
	for i in GOTAS:
		var d := _datos[i]
		if d.t > 1.5:
			continue
		d.t += delta
		d.vel.y -= 16.0 * delta
		d.pos += d.vel * delta
		if d.pos.y < d.piso + 0.02:
			if i % 3 == 0 and d.piso > -50.0:
				manchar(Vector3(d.pos.x, d.piso, d.pos.z), Vector3.UP, 0.16 * d.tam)
			d.t = 9.0
		_gotas.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (d.tam if d.t < 1.5 else 0.0)), d.pos))
