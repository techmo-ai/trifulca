class_name Camion
extends Auto
# "La Aplanadora": el camión blindado del régimen. Da vueltas solo por Mapa.circuito; se lo vence por partes (Maquina).
const VEL := 12.5
var en_marcha := false
var _i := 0
var _t_bomba := 3.0

func _armar() -> void:
	nombre = "La Aplanadora"
	VIDA_MAX = 9999
	masa = 40.0
	_forma.shape.size = Vector3(4.0, 3.4, 13.0)
	_forma.position.y = 2.2
	asientos = []
	ruedas = [Vector3(-1.9, 0.85, -4.6), Vector3(1.9, 0.85, -4.6), Vector3(-1.9, 0.85, 4.4), Vector3(1.9, 0.85, 4.4)]
	tam_rueda = Vector3(0.7, 0.88, 0.88)
	_poner_chasis("camion")
	_chasis.visibility_range_end = 400.0
	_sombra = Util.sombra(self, Vector2(5.4, 15))
	_sombra.position.y = 0.05

func lugar_para(_p: Peleador) -> int:
	return -1

func danar(_cantidad: int, _autor: Peleador) -> void:
	pass

func pinchar(_rueda: int, _dano: int) -> void:
	pass

func impulso(_v: Vector3, _donde: Vector3) -> void:
	pass

func arrancar() -> void:
	reponer()
	en_marcha = true
	_i = 0
	_t_bomba = 6.0

func _andar(delta: float) -> void:
	var c: Array = partida.mapa.circuito
	if not en_marcha or c.is_empty() or partida.campana.en_cine:
		rapidez = move_toward(rapidez, 0.0, 9.0 * delta)
		_avanzar(delta, 6.0)
		return
	var l := to_local(c[_i])
	if Vector2(l.x, l.z).length() < 11.0:
		_i = (_i + 1) % c.size()
		l = to_local(c[_i])
	doblar = clampf(atan2(l.x, -l.z) * 1.6, -1.0, 1.0)
	rapidez = move_toward(rapidez, VEL, 5.0 * delta)
	rumbo -= doblar * 0.75 * delta
	_avanzar(delta, 6.0)
	_atropellar(delta, 4.0, 3.0)
	_t_bomba -= delta
	if _t_bomba <= 0.0: # suelta explosivos atrás
		_t_bomba = 3.2
		var pos := global_transform * Vector3(randf_range(-2, 2), 0.1, 9.5)
		partida.campana.bomba(partida.campana.piso(pos), 3.8, 1.2, 60)

func _chocar(_fuerza: float, _n: Vector3) -> void:
	pass
