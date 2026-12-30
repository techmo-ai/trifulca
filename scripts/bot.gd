class_name Bot
extends Node
# Bot simple para probar combate y rendimiento.
var p: Peleador
var _objetivo: Peleador
var _pensar := 0.0
var _ve := false
var _lado := 1.0
var _desvio := 0.0
var _trabado := 0.0
var _punteria := Vector3.ZERO

func _physics_process(delta: float) -> void:
	if not p.vivo() or p.partida.terminada:
		p.atacar = false
		p.mover = Vector2.ZERO
		return
	_pensar -= delta
	_desvio -= delta
	if _pensar <= 0.0:
		_pensar = randf_range(0.25, 0.45)
		_decidir()
	if _objetivo == null or not _objetivo.vivo():
		p.atacar = false
		p.mover = Vector2(0, 1)
		return
	var d := _objetivo.pecho() - p.pecho()
	var plano := Vector2(d.x, d.z).length()
	p.punto_mira = _objetivo.pecho() + _punteria * d.length()
	p.giro = lerp_angle(p.giro, atan2(-d.x, -d.z), minf(1.0, 9.0 * delta))
	p.inclinacion = atan2(d.y, plano)
	var melee: bool = Armas.LISTA[p.arma].melee
	p.atacar = _ve and (plano < 2.2 or not melee)
	if _desvio > 0.0:
		p.mover = Vector2(_lado, 0.3)
	elif melee or not _ve:
		p.mover = Vector2(0, 1)
	else:
		p.mover = Vector2(_lado * 0.8, clampf((plano - 10.0) / 4.0, -1, 1))
	p.correr = plano > 9.0
	var v := Vector2(p.velocity.x, p.velocity.z).length()
	_trabado = _trabado + delta if v < 1.5 else 0.0
	if _trabado > 0.35:
		_trabado = 0.0
		_desvio = randf_range(0.6, 1.4)
		_lado = -_lado
		p.saltar = true

func _decidir() -> void:
	_objetivo = null
	var mejor := INF
	for o in p.partida.peleadores:
		if o != p and o.vivo():
			var dist := p.global_position.distance_to(o.global_position)
			if dist < mejor:
				mejor = dist
				_objetivo = o
	if _objetivo == null:
		return
	var q := PhysicsRayQueryParameters3D.create(p.pecho(), _objetivo.pecho(), 1)
	_ve = p.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
	_punteria = Vector3(randfn(0, 0.05), randfn(0, 0.04), randfn(0, 0.05))
	if randf() < 0.15:
		_lado = -_lado
	if randf() < 0.05:
		p.rodar = true
	p.elegir_arma(1 if mejor < 3.0 else (3 if mejor < 14.0 else 4))
