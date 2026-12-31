class_name MotoGP
extends Bici
# Moto de carrera: 200 km/h. Se acuesta en las curvas, y el que choca fuerte sale volando.
const TOPE := 55.6
var _vira := 0.0 # el manubrio no va de golpe: a esa velocidad sería imposible

func _armar() -> void:
	super()
	clase = Clase.MOTO_GP
	nombre = "moto de carrera"
	HOMBROS = -1
	ruge = true
	mira_con_el = true
	asientos = [[Vector3(0, 1.12, 0.62), 0.0, "silla"]]
	masa = 0.35
	veloz_bici = TOPE
	manos = Vector3(0.3, 0.92, -0.42)
	_forma.shape.size = Vector3(0.5, 1.0, 1.9)
	ruedas = [Vector3(0, 0.32, -0.72), Vector3(0, 0.32, 0.72)]
	tam_rueda = Vector3(0.16, 0.32, 0.32)
	_chasis.free()
	_poner_chasis("moto gp %d" % (primera_rueda / 4 % 5))
	_chasis.visibility_range_end = 220.0
	_sombra.scale = Vector3(1, 1, 1.25)

func tope_veloz() -> float:
	return TOPE

func ordenes(p: Peleador) -> void:
	super(p)
	freno = p.freno
	_salta = false # Espacio frena

func _andar(delta: float) -> void:
	var piso := is_on_floor()
	var v := absf(rapidez)
	if freno or acelerar * rapidez < 0.0:
		rapidez = move_toward(rapidez, 0.0, 34.0 * delta)
	elif acelerar > 0.0:
		rapidez = move_toward(rapidez, TOPE * _cuesta(), 25.0 * (1.0 - 0.62 * v / TOPE) * delta)
	elif acelerar < 0.0:
		rapidez = move_toward(rapidez, -4.0, 10.0 * delta)
	else:
		rapidez = move_toward(rapidez, 0.0, (5.0 if conductor else 14.0) * delta)
	willy = move_toward(willy, 0.62 if _quiere_willy and v > 2.5 and v < 40.0 else 0.0, 2.4 * delta)
	_vira = move_toward(_vira, doblar, 6.0 * delta)
	# Cuanto más rápido, más abierta la curva: para doblar cerrado hay que frenar
	rumbo -= _vira * minf(v / 3.0, 1.0) * signf(rapidez) * minf(2.6, (52.0 if freno else 40.0) / maxf(1.0, v)) * (1.0 if piso else 0.35) * (1.0 - willy * 0.6) * delta
	_avanzar(delta, 12.0)
	_atropellar(delta, 6.0, 1.5)

# De costado contra la baranda, resbala. De frente, vuelan todos.
func _chocar(fuerza: float, n: Vector3) -> void:
	var de_lleno := fuerza * absf(basis.z.dot(n))
	if conductor == null or de_lleno < 19.0:
		return
	partida.golpe(global_position + Vector3.UP * 0.7, true)
	partida.sonar("derrumbe", global_position)
	var sale := n * 5.0 - basis.z * 2.0 + Vector3.UP * 7.0
	var todos := ocupantes()
	vaciar()
	for i in todos.size():
		var p := todos[i]
		p.danar(roundi((de_lleno - 12.0) * 1.6), Vector3.ZERO, null, "caida")
		if p.vivo():
			p.imponer(Peleador.E.CAIDO, sale + basis.x * [0.0, 2.6][(todos.size() - 1 - i) % 2])

# El que se tira andando fuerte, rueda.
func bajar(p: Peleador = null) -> void:
	if p == null:
		p = conductor
	super(p)
	if p.velocity.length() > 14.0:
		p.velocity = p.velocity.limit_length(12.0)
		if p.vivo() and p.estado == Peleador.E.NORMAL:
			p.imponer(Peleador.E.CAIDO, p.velocity + Vector3.UP * 3.0, false)

func postura() -> Dictionary:
	var k := clampf(absf(rapidez) / 30.0, 0.0, 1.0) # a fondo se esconde detrás del parabrisas
	return {"alto": 1.2, "pie_plano": 0.8, "torso": Vector3(-34.0 - 24.0 * k, 0, 0), "cabeza": Vector3(26.0 + 20.0 * k, 0, 0),
		"pierna_i": Vector3(74, 0, -14), "rodilla_i": Vector3(-108, 0, 0), "pierna_d": Vector3(74, 0, 14), "rodilla_d": Vector3(-108, 0, 0),
		"brazo_i": Vector3(74, 0, -10), "codo_i": Vector3(24, 0, 0), "brazo_d": Vector3(74, 0, 10), "codo_d": Vector3(24, 0, 0)}

func _process(delta: float) -> void:
	super(delta)
	_inclina = lerpf(_inclina, -doblar * clampf(rapidez / 22.0, 0.0, 1.0) * 0.8, minf(1.0, 6.0 * delta))
