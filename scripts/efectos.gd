class_name Efectos
extends Node3D
# Reserva fija de trazas e impactos: no se crean nodos durante el combate.
const CANTIDAD := 32
var _trazas: Array[MeshInstance3D] = []
var _impactos: Array[MeshInstance3D] = []
var _vida := PackedFloat32Array()
var _i := 0
var sangre: Sangre
# Nubes: polvo, humo, sangre de historieta (chispas rojas) y fuego.
const NUBES := 64
var _nubes: Array[MeshInstance3D] = []
var _datos: Array[Dictionary] = []
var _n := 0

func _ready() -> void:
	sangre = Sangre.new()
	add_child(sangre)
	_vida.resize(CANTIDAD)
	for n in CANTIDAD:
		_trazas.append(Util.caja(self, Vector3(0.035, 0.035, 1), Vector3.ZERO, Color(1, 0.9, 0.5), true))
		_impactos.append(Util.caja(self, Vector3(0.16, 0.16, 0.16), Vector3.ZERO, Color(1, 0.75, 0.3), true))
		_trazas[n].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_impactos[n].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_trazas[n].hide()
		_impactos[n].hide()
	var bola := Modelo.torno([[-0.5, 0.2, 0.2], [-0.22, 0.46, 0.46], [0.22, 0.46, 0.46], [0.5, 0.2, 0.2]], 6)
	for n in NUBES:
		var m := MeshInstance3D.new()
		m.mesh = bola
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.hide()
		add_child(m)
		_nubes.append(m)
		_datos.append({"t": 1.0, "dura": 1.0, "vel": Vector3.ZERO, "tam": 0.1})

func _nube(pos: Vector3, vel: Vector3, tam: float, dura: float, color: Color) -> void:
	_nubes[_n].material_override = Util.material(color, true)
	_nubes[_n].global_position = pos
	_nubes[_n].rotation = Vector3(_n, _n * 2.0, 0)
	_nubes[_n].scale = Vector3.ONE * 0.01
	_nubes[_n].show()
	_datos[_n] = {"t": 0.0, "dura": dura, "vel": vel, "tam": tam}
	_n = (_n + 1) % NUBES

func polvo(pos: Vector3) -> void:
	_nube(pos + Vector3.UP * 0.08, Vector3(randf_range(-0.4, 0.4), 0.7, randf_range(-0.4, 0.4)), 0.24, 0.4, Color(0.8, 0.74, 0.68))

func estela(pos: Vector3) -> void:
	_nube(pos, Vector3(randf_range(-0.3, 0.3), 0.3, randf_range(-0.3, 0.3)), 0.34, 0.45, Color(0.86, 0.83, 0.8))

func llama(pos: Vector3, tam: float) -> void:
	_nube(pos, Vector3(randf_range(-0.3, 0.3), 2.0, randf_range(-0.3, 0.3)), tam, 0.5, [Color(1, 0.85, 0.35), Color(1, 0.5, 0.12), Color(0.9, 0.25, 0.1)][_n % 3])

func burbuja(pos: Vector3) -> void:
	_nube(pos, Vector3(0, 0.5, 0), 0.3, 0.6, Color(0.7, 1, 0.4))

func humo(pos: Vector3) -> void:
	_nube(pos, Vector3(randf_range(-0.4, 0.4), 2.2, randf_range(-0.4, 0.4)), 0.6, 0.9, Color(0.3, 0.29, 0.32))

func golpazo(pos: Vector3, fuerte: bool) -> void:
	for k in 8 if fuerte else 5:
		var g := TAU * k / (8.0 if fuerte else 5.0)
		_nube(pos, Vector3(cos(g) * 5.0, sin(g) * 5.0, sin(g * 2.0) * 3.0), 0.26 if fuerte else 0.17, 0.2, Color(1, 0.93, 0.5))

func explosion(pos: Vector3) -> void:
	var colores := [Color(1, 0.95, 0.6), Color(1, 0.62, 0.15), Color(0.9, 0.3, 0.12), Color(0.3, 0.27, 0.3)]
	for k in 22:
		var dir := Vector3(randf_range(-1, 1), randf_range(-0.1, 1), randf_range(-1, 1)).normalized()
		_nube(pos + dir * 0.5, dir * randf_range(3, 7), randf_range(1.2, 2.4), 0.8 if k % 4 == 3 else 0.45, colores[k % 4])

func disparo(desde: Vector3, hasta: Vector3) -> void:
	var largo := desde.distance_to(hasta)
	if largo < 0.1:
		return
	var dir := (hasta - desde) / largo
	var arriba := Vector3.RIGHT if absf(dir.y) > 0.98 else Vector3.UP
	_trazas[_i].global_transform = Transform3D(Basis.looking_at(dir, arriba) * Basis.from_scale(Vector3(1, 1, largo)), (desde + hasta) * 0.5)
	_trazas[_i].show()
	golpe(hasta)

func golpe(pos: Vector3) -> void:
	_impactos[_i].global_position = pos
	_impactos[_i].show()
	_vida[_i] = 0.1
	_i = (_i + 1) % CANTIDAD

func _process(delta: float) -> void:
	for n in NUBES:
		var d := _datos[n]
		if d.t < 1.0:
			d.t += delta / d.dura
			_nubes[n].position += d.vel * delta
			_nubes[n].scale = Vector3.ONE * maxf(0.01, d.tam * sin(minf(1.0, d.t * 0.8 + 0.2) * PI))
			if d.t >= 1.0:
				_nubes[n].hide()
	for n in CANTIDAD:
		if _vida[n] > 0.0:
			_vida[n] -= delta
			if _vida[n] <= 0.0:
				_trazas[n].hide()
				_impactos[n].hide()
