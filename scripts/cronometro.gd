class_name Cronometro
extends RefCounted
# Tiempo de vuelta del que maneja en esta PC, en los mapas que tienen Mapa.pista. Hay que dar la vuelta entera, sin cortar camino.
const LEJOS := 24.0
var mejor := 0.0
var ultima := 0.0
var va := -1.0 # segundos de esta vuelta, o -1 si todavía no pasó por la largada
var _i := -1
var _hecho := 0
var _mapa: Mapa

# Devuelve true si acaba de completar una vuelta.
func paso(delta: float, p: Peleador, mapa: Mapa) -> bool:
	if mapa != _mapa:
		_mapa = mapa
		mejor = 0.0
		va = -1.0
	if mapa.pista.is_empty() or p.auto == null or p.auto.conductor != p or p.auto is Cohete or p.auto is Helicoptero:
		va = -1.0
		_i = -1
		return false
	var n := mapa.pista.size()
	var i := mapa.lugar_en_pista(p.global_position, _i)
	if va >= 0.0:
		va += delta
	if Vector2(mapa.pista[i].x - p.global_position.x, mapa.pista[i].z - p.global_position.z).length() > LEJOS: # cortó camino
		va = -1.0
		_i = -1
		return false
	var fin := false
	if _i >= 0:
		var d := posmod(i - _i + n / 2, n) - n / 2
		_hecho += d
		if d > 0 and i < _i: # pasó por la largada
			if va >= 0.0 and _hecho >= n - 6:
				ultima = va
				fin = true
				if mejor <= 0.0 or ultima < mejor:
					mejor = ultima
			va = 0.0
			_hecho = 0
	_i = i
	return fin

static func texto(t: float) -> String:
	return "%d:%04.1f" % [int(t) / 60, fmod(t, 60.0)]
