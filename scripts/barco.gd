class_name Barco
extends Auto
# Lanchas y yates. El origen está en la línea de flotación; el casco baja del agua y las cubiertas se pueden caminar.
# tope m/s, acel m/s², giro radianes/s. cajas: [tamaño, centro, color, inclinación]: chocan y también se dibujan.
const BLANCO := Color(0.94, 0.94, 0.92)
const MADERA := Color(0.72, 0.5, 0.3)
const AZUL := Color(0.14, 0.26, 0.46)
const VIDRIO := Color(0.16, 0.26, 0.34)
const GRIS := Color(0.55, 0.58, 0.62)
const DATOS := {
	Clase.LANCHA: {"nombre": "lancha", "vida": 280, "tope": 21.0, "acel": 11.0, "giro": 1.5, "masa": 0.9, "tapado": false, "camara": [2.4, 8.0],
		"puesto": [Vector3(0.42, 0.72, 0.1), 0.0, "silla"],
		"asientos": [[Vector3(-0.42, 0.72, 0.1), 0.0, "silla"], [Vector3(0.45, 0.78, 1.75), 0.0, "silla"], [Vector3(-0.45, 0.78, 1.75), 0.0, "silla"]],
		"cajas": [[Vector3(2.0, 0.75, 5.0), Vector3(0, -0.05, 0.1), Color(0.86, 0.2, 0.16), 0.0]]},
	Clase.YATE: {"nombre": "yate", "vida": 620, "tope": 15.0, "acel": 6.0, "giro": 0.85, "masa": 3.0, "tapado": true, "camara": [4.4, 14.0], "torretas": {0: Vector3(0, 0.9, -4.6)},
		"asientos": [[Vector3(0, 1.72, -3.7), 0.0, "techo"], [Vector3(1.2, 1.72, 2.4), 0.0, "techo"], [Vector3(-1.2, 1.72, 2.4), 0.0, "techo"], [Vector3(0.7, 3.42, 0.4), 0.0, "techo"], [Vector3(-0.7, 3.42, 0.4), 0.0, "techo"]],
		"cajas": [[Vector3(3.6, 1.6, 9.6), Vector3(0, 0.1, -0.4), BLANCO, 0.0], [Vector3(3.2, 0.5, 1.4), Vector3(0, 0.1, 5.1), MADERA, 0.0], [Vector3(2.5, 1.7, 3.6), Vector3(0, 1.75, 0.0), BLANCO, 0.0]]},
	Clase.YATE_GRANDE: {"nombre": "yate grande", "vida": 1300, "tope": 10.0, "acel": 3.0, "giro": 0.42, "masa": 8.0, "tapado": true, "camara": [8.0, 25.0], "torretas": {0: Vector3(0, 1.7, -9.6), 1: Vector3(0, 4.5, 0.6)},
		"asientos": [[Vector3(0, 2.52, -8.6), 0.0, "techo"], [Vector3(0, 5.32, 1.6), 0.0, "techo"], [Vector3(2.6, 2.52, 7.6), 0.0, "techo"], [Vector3(-2.6, 2.52, 7.6), 0.0, "techo"], [Vector3(0, 2.52, -5.8), 0.0, "techo"]],
		"cajas": [
			[Vector3(7.0, 2.6, 20.0), Vector3(0, 0.4, -1.4), BLANCO, 0.0], # casco: cubierta a 1.7
			[Vector3(6.4, 0.8, 3.0), Vector3(0, 0.0, 10.1), MADERA, 0.0], # plataforma para subir desde el agua
			[Vector3(1.8, 0.2, 3.1), Vector3(0, 0.95, 10.05), MADERA, 0.448], # rampa a la cubierta
			[Vector3(0.2, 2.5, 8.0), Vector3(2.4, 2.95, -0.8), BLANCO, 0.0], [Vector3(0.2, 2.5, 8.0), Vector3(-2.4, 2.95, -0.8), BLANCO, 0.0], # sala
			[Vector3(1.7, 2.5, 0.2), Vector3(1.65, 2.95, 3.1), BLANCO, 0.0], [Vector3(1.7, 2.5, 0.2), Vector3(-1.65, 2.95, 3.1), BLANCO, 0.0], [Vector3(1.6, 0.35, 0.2), Vector3(0, 4.02, 3.1), BLANCO, 0.0],
			[Vector3(1.7, 2.5, 0.2), Vector3(1.65, 2.95, -4.7), BLANCO, 0.0], [Vector3(1.7, 2.5, 0.2), Vector3(-1.65, 2.95, -4.7), BLANCO, 0.0], [Vector3(1.6, 0.35, 0.2), Vector3(0, 4.02, -4.7), BLANCO, 0.0],
			[Vector3(5.0, 0.2, 8.0), Vector3(0, 4.3, -0.8), BLANCO, 0.0], # techo, a 4.4
			[Vector3(0.95, 0.16, 5.4), Vector3(2.98, 2.95, 4.6), MADERA, 0.51], # rampa al techo
			[Vector3(0.9, 0.9, 2.2), Vector3(-1.7, 2.15, -1.0), Color(0.6, 0.2, 0.2), 0.0], # sillón y mesa
			[Vector3(1.0, 0.7, 1.0), Vector3(0.9, 2.05, -1.2), MADERA, 0.0]]},
}
var tope := 20.0
var acel := 10.0
var giro_max := 1.0
var torretas := {} # asiento -> dónde está la ametralladora fija
var _armas := {}
var _vaiven := 0.0
var _espuma := 0.0

func _armar() -> void:
	var d: Dictionary = DATOS[clase]
	nombre = d.nombre
	flota = true
	tapado = d.tapado
	puesto = d.get("puesto", [])
	asientos = d.asientos
	torretas = d.get("torretas", {})
	camara = d.camara
	VIDA_MAX = d.vida
	tope = d.tope
	acel = d.acel
	giro_max = d.giro
	masa = d.masa
	ruedas = []
	vida_rueda = []
	_atropella_desde = -1.7
	for k in d.cajas.size():
		var c: Array = d.cajas[k]
		var f := _forma
		if k > 0:
			f = CollisionShape3D.new()
			f.shape = BoxShape3D.new()
			add_child(f)
		f.shape.size = c[0]
		f.position = c[1]
		f.rotation.x = c[3]
	_poner_chasis(d.nombre)
	_chasis.visibility_range_end = 320.0
	for i in torretas:
		var t := Chapa.malla("torreta")
		t.position = torretas[i]
		t.visibility_range_end = 110.0
		add_child(t)
		_armas[i] = t
	_sombra = Util.sombra(self, Vector2(0.1, 0.1))
	_sombra.hide()

# Se puede subir desde el agua o la cubierta, por cualquier costado.
func cerca(p: Peleador) -> bool:
	var l := to_local(p.global_position)
	var m: Vector3 = _forma.shape.size * 0.5
	return sano() and absf(l.x) < m.x + 2.4 and absf(l.z) < m.z + 3.2 and l.y > -4.0 and l.y < 6.5 and lugar_para(p) >= 0

func _salida(lado: float) -> Vector3:
	match clase:
		Clase.YATE: return global_transform * Vector3(1.3 * lado, 0.95, 3.0)
		Clase.YATE_GRANDE: return global_transform * Vector3(1.4 * lado, 1.75, 5.4)
	return super(lado)

func _andar(delta: float) -> void:
	var maximo := tope * partida.mapa.veloz
	if acelerar != 0.0:
		rapidez = move_toward(rapidez, acelerar * (maximo if acelerar > 0.0 else maximo * 0.35), acel * (2.0 if acelerar * rapidez < 0.0 else 1.0) * delta)
	else:
		rapidez = move_toward(rapidez, 0.0, acel * 0.45 * delta)
	if freno:
		rapidez = move_toward(rapidez, 0.0, acel * 1.6 * delta)
	rumbo -= doblar * giro_max * clampf(absf(rapidez) / 5.0, 0.0, 1.0) * signf(rapidez) * delta
	_avanzar(delta, 0.0)
	_atropellar(delta, 5.0, 6.0)

# Destruido se hunde de a poco.
func _quedar(delta: float) -> void:
	rapidez = move_toward(rapidez, 0.0, 4.0 * delta)
	if _vuelve > VUELVE - 14.0:
		velocity = Vector3(0, -0.45 if clase == Clase.LANCHA else -0.6, 0)
		move_and_slide()

func impulso(v: Vector3, donde: Vector3) -> void:
	super(v / maxf(1.0, masa), donde)
	_alza = 0.0

func _reventar(autor: Peleador) -> void:
	super(autor)
	_alza = 0.0
	_trompo = 0.0
	empuje = Vector3.ZERO

# Boca de la ametralladora fija de ese asiento.
func boca(p: Peleador) -> Vector3:
	return global_transform * (torretas[pasajeros.find(p)] + Vector3.UP * 0.95) + Basis.from_euler(Vector3(p.inclinacion, p.giro, 0)) * Vector3(0, 0, -1.0)

func tiene_torreta(p: Peleador) -> bool:
	return torretas.has(pasajeros.find(p))

func marcas() -> int:
	return 0

func poner_marcas(_m: int) -> void:
	pass

func _donde_humea() -> Vector3:
	return Vector3(0, 1.0, 1.8)

func _ver_roto(delta: float) -> void:
	_t_roto += delta
	_chasis.rotation = Vector3(0.05, 0, 0.1) * minf(1.0, _t_roto / 4.0)
	_humo -= delta
	if _humo <= 0.0 and _t_roto < 14.0:
		_humo = 0.1
		var pos := global_transform * (_donde_humea() + Vector3(randf_range(-1, 1), 0, randf_range(-2, 1)))
		partida.efectos.humo(pos)
		partida.efectos.llama(pos, 1.2)

func _process(delta: float) -> void:
	super(delta)
	if _roto:
		return
	_vaiven += delta
	if clase == Clase.LANCHA: # la trompa se levanta con la velocidad y se inclina al doblar
		var k := clampf(rapidez / tope, 0.0, 1.0)
		var b := Basis.from_euler(Vector3(0.13 * k + 0.02 * sin(_vaiven * 1.7), 0, -doblar * 0.2 * k + 0.03 * sin(_vaiven * 1.3)))
		_chasis.basis = _chasis.basis.orthonormalized().slerp(b, minf(1.0, 5.0 * delta))
		_chasis.position.y = 0.06 * sin(_vaiven * 1.5) + 0.12 * k
	for i in _armas:
		var p := pasajeros[i]
		_armas[i].rotation = Vector3(p.inclinacion, p.giro - rumbo, 0) if p else Vector3.ZERO
	_espuma = espumar(delta, _espuma, _forma.shape.size.z * 0.5)
