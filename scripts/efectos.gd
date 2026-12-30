class_name Efectos
extends Node3D
# Reserva fija de trazas e impactos: no se crean nodos durante el combate.
const CANTIDAD := 32
var _trazas: Array[MeshInstance3D] = []
var _impactos: Array[MeshInstance3D] = []
var _vida := PackedFloat32Array()
var _i := 0

func _ready() -> void:
	_vida.resize(CANTIDAD)
	for n in CANTIDAD:
		_trazas.append(Util.caja(self, Vector3(0.035, 0.035, 1), Vector3.ZERO, Color(1, 0.9, 0.5), true))
		_impactos.append(Util.caja(self, Vector3(0.16, 0.16, 0.16), Vector3.ZERO, Color(1, 0.75, 0.3), true))
		_trazas[n].hide()
		_impactos[n].hide()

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
	_vida[_i] = 0.07
	_i = (_i + 1) % CANTIDAD

func _process(delta: float) -> void:
	for n in CANTIDAD:
		if _vida[n] > 0.0:
			_vida[n] -= delta
			if _vida[n] <= 0.0:
				_trazas[n].hide()
				_impactos[n].hide()
