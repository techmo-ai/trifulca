class_name Gigante
extends Auto
# El Tostatrón: un robot más alto que cualquier edificio de la Ciudad, contra el que pelean todos juntos.
# Camina solo por las calles, o lo maneja una persona. La coraza casi no se lastima: hay que romperle las dos
# rodillas para que caiga, y ahí se le abre el pecho. El servidor decide; las demás PCs repiten los ataques.
enum A { NADA, PISOTON, LASER, PUNO, TOSTADAS, MANOTAZO, CAIDO, MUERTO }
const ALTO := 61.0
const VEL := 7.5
const LARGO_PASO := 22.0 # metros que avanza con un paso de cada pie
const CADERA := 29.0
const MUSLO := 14.0
const BRAZO := 13.0
const DURA := {A.PISOTON: 2.2, A.LASER: 3.8, A.PUNO: 2.6, A.TOSTADAS: 3.4, A.MANOTAZO: 2.2, A.CAIDO: 13.0, A.MUERTO: 99.0}
const ESPERA := {A.PISOTON: 4.0, A.LASER: 9.0, A.PUNO: 5.0, A.TOSTADAS: 11.0, A.MANOTAZO: 6.0}
const FLOJAS := {"rodilla_i": 1500, "rodilla_d": 1500, "codo_i": 1300, "codo_d": 1300, "ojo": 1500}
const NOMBRES := {"rodilla_i": "una rodilla", "rodilla_d": "una rodilla", "codo_i": "un brazo", "codo_d": "un brazo", "ojo": "el ojo"}
const CREMA := Color(0.93, 0.87, 0.74)
const ROJO := Color(0.83, 0.25, 0.2)
const ACERO := Color(0.42, 0.45, 0.52)
const OSCURO := Color(0.16, 0.17, 0.21)
const LUZ := Color(1.0, 0.72, 0.15)
var accion := A.NADA
var t_accion := 0.0
var punto_a := Vector3.ZERO
var punto_b := Vector3.ZERO
var esperas := {}
var dureza := 1.0 # más gente, más aguanta
var rotas := {} # parte floja -> segundos que faltan para que se arregle
var partes := {} # nombre -> ParteGigante
var j := {}
var brazo := "d" # con cuál pega
var _suelta := false
var _paso := 0.0
var _anda := 0.0
var _pie := {"i": 0.0, "d": 0.5}
var _descanso := 3.0
var _golpeados := {}
var _resto := 0.0
var _t_rayo := 0.0
var _haz: MeshInstance3D
var _tuesta: MeshInstance3D # la puerta del pecho
var _mirada := 0.0
var _cae := 0.0 # 0 parado, 1 de rodillas
var _hacia := Vector3.INF # la esquina a la que va
var _t_fuego := 0.0
var _puntos: Array[Vector3] = []
var _hechos := 0
static var _mallas := {}

func _armar() -> void:
	nombre = "El Tostatrón"
	VIDA_MAX = 10000
	masa = 9999.0
	camara = [50.0, 44.0]
	mira_con_el = true
	asientos = []
	ruedas = []
	vida_rueda = []
	collision_layer = 0
	collision_mask = 0
	_forma.shape.size = Vector3(1, 1, 1)
	_forma.disabled = true
	_chasis = MeshInstance3D.new()
	_chasis.name = "Chasis"
	add_child(_chasis)
	_sombra = Util.sombra(self, Vector2(26, 22))
	_sombra.position.y = 0.12
	for l in ["i", "d"]:
		var s := -1.0 if l == "i" else 1.0
		_parte("muslo_" + l, Vector3(5.0, 14.0, 5.6), Vector3(0, -7, 0))
		_parte("canilla_" + l, Vector3(4.4, 12.0, 5.0), Vector3(0, -7.4, 0))
		_parte("rodilla_" + l, Vector3(5.8, 4.4, 6.8), Vector3(0, 0, -0.4), true)
		_parte("pie_" + l, Vector3(5.6, 3.2, 9.0), Vector3(0, 1.6, -1.2))
		_parte("brazo_" + l, Vector3(3.8, 12.0, 4.2), Vector3(0, -6, 0))
		_parte("mano_" + l, Vector3(5.0, 17.0, 5.0), Vector3(0, -8.0, 0))
		_parte("codo_" + l, Vector3(5.6, 4.2, 5.6), Vector3.ZERO, true)
		j["hombro_x_" + l] = 11.2 * s
	_parte("pelvis", Vector3(13.0, 5.5, 8.6), Vector3.ZERO)
	_parte("torso", Vector3(17.0, 17.5, 11.0), Vector3(0, 11.0, 0))
	_parte("cabeza", Vector3(9.0, 8.0, 8.0), Vector3(0, 4.6, 0))
	_parte("ojo", Vector3(7.6, 2.8, 2.0), Vector3(0, 5.2, -3.9), true)
	_parte("nucleo", Vector3(8.4, 7.0, 2.4), Vector3(0, 11.5, -5.2), true)
	for l in ["i", "d"]: # los que cuelgan de otra parte
		_colgar("rodilla_" + l, "canilla_" + l)
		_colgar("codo_" + l, "mano_" + l)
	_colgar("ojo", "cabeza")
	_colgar("nucleo", "torso")
	_haz = Util.caja(self, Vector3(1.5, 1.5, 1), Vector3.ZERO, Color(1.0, 0.25, 0.15), true)
	_haz.top_level = true
	_haz.hide()
	_tuesta = Util.caja(j.torso, Vector3(8.8, 7.4, 0.6), Vector3(0, 11.5, -5.9), ROJO.darkened(0.15))
	set_meta("haz", _haz.material_override)
	_posar(0.0)

func _colgar(cual: String, de: String) -> void:
	j[cual].reparent(j[de], false)

# Cada parte: un nodo en su articulación, y un cuerpo que tocan las balas y la gente.
func _parte(cual: String, tam: Vector3, centro_: Vector3, floja := false) -> void:
	var n := Node3D.new()
	n.name = cual
	add_child(n)
	j[cual] = n
	var c := ParteGigante.new()
	c.partida = partida
	c.g = self
	c.tipo = cual
	c.nombre = cual
	c.tam = tam
	c.floja = cual if floja else ""
	c.vida_max = FLOJAS.get(cual, 1)
	c.vida = c.vida_max
	c.collision_layer = 4
	c.collision_mask = 0
	var f := CollisionShape3D.new()
	f.shape = BoxShape3D.new()
	f.shape.size = tam
	c.add_child(f)
	c.position = centro_
	n.add_child(c)
	partes[cual] = c
	var m := _malla(cual)
	if m:
		var d := MeshInstance3D.new()
		d.mesh = m
		d.material_override = Util.material_unido()
		n.add_child(d)

# Un electrodoméstico gigante: pecho de tostadora con las rebanadas asomando, y manos de guante.
static func _malla(cual: String) -> Mesh:
	var tipo := cual.trim_suffix("_i").trim_suffix("_d")
	if tipo in ["rodilla", "codo", "ojo", "nucleo"]: # van dibujadas en la parte que las lleva
		return null
	if _mallas.has(tipo):
		return _mallas[tipo]
	var n := Node3D.new()
	var redondo := func(alto: float, r0: float, r1: float, pos: Vector3, color: Color, rot := Vector3.ZERO, lados := 10): Modelo.poner(n, Modelo.torno([[0.0, r0 * 0.9, r0 * 0.9], [alto * 0.06, r0, r0], [alto * 0.94, r1, r1], [alto, r1 * 0.9, r1 * 0.9]], lados), pos, color, rot)
	match tipo:
		"muslo":
			redondo.call(13.0, 2.0, 2.7, Vector3(0, -13.5, 0), ACERO)
			Modelo.caja(n, Vector3(4.8, 8.0, 5.4), Vector3(0, -6.0, 0), CREMA)
			Modelo.caja(n, Vector3(5.0, 1.0, 5.6), Vector3(0, -8.6, 0), ROJO)
		"canilla":
			Modelo.caja(n, Vector3(4.2, 9.5, 4.6), Vector3(0, -7.6, 0), CREMA)
			Modelo.caja(n, Vector3(3.0, 8.0, 0.6), Vector3(0, -7.4, -2.5), ROJO)
			redondo.call(5.8, 2.7, 2.7, Vector3(-2.9, 0, 0), OSCURO, Vector3(0, 0, -90))
			redondo.call(6.4, 1.9, 1.9, Vector3(-3.2, 0, 0), LUZ, Vector3(0, 0, -90))
			Modelo.caja(n, Vector3(3.6, 3.2, 0.8), Vector3(0, 0.2, -2.9), LUZ)
			redondo.call(2.0, 1.6, 1.6, Vector3(0, -13.6, 0), ACERO)
		"pie":
			Modelo.caja(n, Vector3(5.6, 1.2, 9.0), Vector3(0, 0.6, -1.2), OSCURO)
			Modelo.caja(n, Vector3(5.2, 2.0, 6.4), Vector3(0, 2.0, -0.4), ROJO)
			for x in [-1.8, 0.0, 1.8]:
				Modelo.caja(n, Vector3(1.4, 1.6, 2.2), Vector3(x, 1.6, -4.7), CREMA)
		"brazo":
			redondo.call(12.0, 1.5, 1.8, Vector3(0, -12.5, 0), ACERO)
			Modelo.poner(n, Modelo.torno([[-3.4, 0.6, 0.6], [-2.4, 3.0, 3.0], [0.0, 3.7, 3.7], [2.4, 3.0, 3.0], [3.4, 0.6, 0.6]], 10), Vector3(0, 0, 0), ROJO)
			for k in 4:
				redondo.call(0.8, 2.1, 2.1, Vector3(0, -4.8 - 1.9 * k, 0), OSCURO)
		"mano":
			redondo.call(5.4, 2.5, 2.5, Vector3(-2.7, 0, 0), OSCURO, Vector3(0, 0, -90))
			redondo.call(6.0, 1.7, 1.7, Vector3(-3.0, 0, 0), LUZ, Vector3(0, 0, -90))
			redondo.call(9.6, 2.9, 1.8, Vector3(0, -11.0, 0), CREMA)
			redondo.call(1.2, 3.1, 3.1, Vector3(0, -11.6, 0), ROJO)
			Modelo.caja(n, Vector3(5.0, 5.2, 5.0), Vector3(0, -14.2, 0), ACERO)
			for x in [-1.8, -0.6, 0.6, 1.8]:
				Modelo.caja(n, Vector3(1.05, 2.6, 1.6), Vector3(x, -15.6, -2.6), ACERO.lightened(0.15))
		"pelvis":
			Modelo.caja(n, Vector3(12.0, 4.0, 8.0), Vector3(0, 0.4, 0), ACERO)
			Modelo.caja(n, Vector3(4.0, 4.6, 8.8), Vector3(0, -0.6, 0), ROJO)
			redondo.call(5.4, 4.2, 4.6, Vector3(0, 1.2, 0), OSCURO)
			Modelo.caja(n, Vector3(10.0, 2.6, 8.2), Vector3(0, 3.4, 0), ACERO.darkened(0.2))
		"torso": # la tostadora
			Modelo.caja(n, Vector3(16.0, 14.6, 10.4), Vector3(0, 11.2, 0), CREMA)
			Modelo.caja(n, Vector3(17.0, 11.6, 8.6), Vector3(0, 11.2, 0), CREMA.darkened(0.06))
			Modelo.caja(n, Vector3(13.0, 1.4, 9.0), Vector3(0, 18.8, 0), ACERO.lightened(0.2))
			Modelo.caja(n, Vector3(16.6, 1.6, 11.0), Vector3(0, 4.2, 0), OSCURO)
			Modelo.caja(n, Vector3(10.4, 9.0, 1.0), Vector3(0, 11.5, -5.1), OSCURO)
			for k in 4: # las resistencias prendidas, detrás de la puerta
				Modelo.caja(n, Vector3(8.0, 0.8, 0.5), Vector3(0, 8.9 + 1.75 * k, -5.7), Color(1.0, 0.4, 0.1))
			for z in [-2.6, 2.6]:
				for x in [-4.4, 4.4]: # las rebanadas
					Modelo.caja(n, Vector3(3.4, 3.4, 1.3), Vector3(x, 20.6, z), Color(0.72, 0.45, 0.2))
					Modelo.caja(n, Vector3(2.7, 2.7, 1.5), Vector3(x, 20.5, z), Color(0.95, 0.8, 0.52))
			Modelo.caja(n, Vector3(0.6, 9.0, 1.4), Vector3(8.8, 11.0, 0), OSCURO) # la palanca
			Modelo.caja(n, Vector3(2.4, 1.4, 3.0), Vector3(9.6, 13.6, 0), ROJO)
			Modelo.caja(n, Vector3(3.0, 3.0, 0.4), Vector3(-6.4, 6.4, -5.3), ROJO)
			for x in [-1.0, 1.0]:
				redondo.call(9.0, 1.2, 0.8, Vector3(4.0 * x, 8.0, 5.4), ACERO)
		"cabeza":
			redondo.call(2.0, 2.4, 2.4, Vector3(0, -0.6, 0), OSCURO)
			Modelo.caja(n, Vector3(8.6, 7.0, 7.6), Vector3(0, 4.6, 0), CREMA)
			Modelo.caja(n, Vector3(9.2, 1.4, 8.2), Vector3(0, 8.2, 0), ROJO)
			Modelo.caja(n, Vector3(7.8, 3.0, 0.8), Vector3(0, 5.2, -3.8), OSCURO)
			Modelo.caja(n, Vector3(6.6, 1.5, 0.9), Vector3(0, 5.2, -4.1), LUZ)
			for k in 5: # la parrilla de los dientes
				Modelo.caja(n, Vector3(0.7, 1.2, 0.6), Vector3(-2.4 + 1.2 * k, 2.2, -3.8), OSCURO)
			for x in [-1.0, 1.0]:
				redondo.call(1.4, 1.9, 1.9, Vector3(4.2 * x, 4.8, 0), ACERO, Vector3(0, 0, -90 * x))
				redondo.call(4.6, 0.3, 0.3, Vector3(3.0 * x, 8.6, 0), OSCURO, Vector3(0, 0, -12 * x), 6)
				Modelo.poner(n, Modelo.torno([[-0.8, 0.2, 0.2], [0.0, 0.9, 0.9], [0.8, 0.2, 0.2]], 8), Vector3(3.95 * x, 13.2, 0), ROJO)
	_mallas[tipo] = Rompibles._fundir(n)
	return _mallas[tipo]

func cuerpos() -> Array[RID]:
	var l: Array[RID] = [get_rid()]
	for c in partes.values():
		l.append(c.get_rid())
	return l

# --- Nadie se sube ni se baja en el medio: ver Partida.elegir_piloto ---

func cerca(_p: Peleador) -> bool:
	return false

func lugar_para(_p: Peleador) -> int:
	return 0 if conductor == null else -1

func bajar(p: Peleador = null) -> void:
	if _suelta or (p and not p.activo):
		super(p)

func vaciar() -> void:
	_suelta = true
	super()
	_suelta = false

# Lo que conviene tirarle desde ahí.
func blanco(desde: Vector3) -> Vector3:
	if abierto():
		return partes.nucleo.centro()
	var mejor := Vector3.INF
	for n in ["rodilla_i", "rodilla_d", "ojo"]:
		var q: Vector3 = partes[n].centro()
		if not rotas.has(n) and (mejor == Vector3.INF or q.distance_to(desde) < mejor.distance_to(desde)):
			mejor = q
	return mejor if mejor != Vector3.INF else partes.torso.global_position

func _salida(_lado: float) -> Vector3:
	return partida.mapa.apariciones[0]

func impulso(_v: Vector3, _donde: Vector3) -> void:
	pass

func pinchar(_i: int, _d: int) -> void:
	pass

func reponer() -> void:
	super()
	accion = A.NADA
	t_accion = 0.0
	esperas = {}
	rotas = {}
	_cae = 0.0
	_paso = 0.0
	_anda = 0.0
	_descanso = 5.0
	_hacia = Vector3.INF
	for c: ParteGigante in partes.values():
		c.vida = c.vida_max
	if _haz:
		_haz.hide()

func mostrar() -> void:
	super()
	if has_meta("haz"):
		_haz.material_override = get_meta("haz")

# --- Daño ---

# Autos, explosiones cercanas a los pies y lo demás que le pega sin decir dónde.
func danar(cantidad: int, autor: Peleador) -> void:
	herir(partes.torso, cantidad, autor)

func herir(parte: ParteGigante, cantidad: int, autor: Peleador) -> void:
	if partida.red.es_cliente() or not sano() or partida.terminada or (autor and autor == conductor):
		return
	var fuerza := cantidad / dureza
	var floja := parte.floja
	var quita := fuerza * 0.12
	if floja == "nucleo":
		quita = fuerza * (2.6 if abierto() else 0.12)
	elif floja and not rotas.has(floja) and accion != A.CAIDO:
		quita = fuerza * 0.5
		parte.vida -= maxi(1, roundi(fuerza))
		if parte.vida <= 0:
			_romper(floja, autor)
	if quita < fuerza * 0.2:
		if _t_rayo <= 0.0:
			_t_rayo = 0.12
			partida.sonar("metal", parte.centro())
	elif autor == partida.local:
		partida.hud.acierto(false, parte.vida <= 0)
	elif autor:
		partida.red.avisar_acierto(partida.peleadores.find(autor), false, parte.vida <= 0, -1)
	_resto += quita
	var n := int(_resto)
	_resto -= n
	if autor:
		autor.cuenta.robot = autor.cuenta.get("robot", 0.0) + quita
		autor.bajas = int(autor.cuenta.robot / 100.0) # un punto por cada centésimo de su vida
	vida = maxi(0, vida - n)
	if vida == 0:
		_morir(autor)

func explotar(pos: Vector3, radio: float, dano: int, autor: Peleador) -> void:
	var mejor: ParteGigante = null
	var record := radio
	for c: ParteGigante in partes.values(): # una sola: la que quedó más cerca, y mejor si es floja
		var l := c.global_transform.affine_inverse() * pos
		var d := l.distance_to(l.clamp(c.tam * -0.5, c.tam * 0.5)) - (1.2 if c.floja and not rotas.has(c.floja) else 0.0)
		if d < record:
			record = d
			mejor = c
	if mejor:
		herir(mejor, ceili(dano * 1.6 * clampf(1.2 - maxf(0.0, record) / radio, 0.0, 1.0)), autor)

func pegar(p: Peleador, dir: Vector3, alcance: float, dano: int) -> void:
	for c: ParteGigante in partes.values():
		var l := c.global_transform.affine_inverse() * p.pecho()
		var d := c.global_transform * l.clamp(c.tam * -0.5, c.tam * 0.5) - p.pecho()
		if d.length() < alcance + 0.6 and (d.length() < 0.6 or dir.dot(d.normalized()) > 0.2):
			partida.golpe(p.pecho() + d, false)
			herir(partes[c.tipo.replace("canilla", "rodilla")], dano * 2, p) # a mano hay que arrimarse: vale el doble
			return

func _romper(cual: String, autor: Peleador) -> void:
	rotas[cual] = 45.0
	var c: ParteGigante = partes[cual]
	partida.ver_explosion(c.centro(), 2.4)
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.explosion.rpc(c.centro(), 2.4)
	partida.avisar("¡%s le rompió %s!" % [autor.nombre if autor else "Algo", NOMBRES[cual]], 2.5)
	if rotas.has("rodilla_i") and rotas.has("rodilla_d"):
		_mandar(A.CAIDO, Vector3.ZERO, Vector3.ZERO)
		partida.avisar("¡CAYÓ! Se le abrió el pecho: tírenle ahí", 4.0)

func abierto() -> bool:
	return accion == A.CAIDO and t_accion > 1.2 and t_accion < DURA[A.CAIDO] - 1.0

func _morir(autor: Peleador) -> void:
	vaciar()
	rapidez = 0.0
	_mandar(A.MUERTO, Vector3.ZERO, Vector3.ZERO)
	partida.gano_robot(false, autor)

# --- Ataques ---

func puede(a: int) -> bool:
	if not sano() or accion != A.NADA or _descanso > 0.0 or esperas.get(a, 0.0) > 0.0:
		return false
	return not (a == A.LASER and rotas.has("ojo")) and not (a in [A.PUNO, A.MANOTAZO] and rotas.has("codo_i") and rotas.has("codo_d"))

func _mandar(a: int, desde: Vector3, hasta: Vector3) -> void:
	partida.campana.emitir("robot", [a, desde, hasta])

# En todas las PCs: arranca el movimiento. El daño lo hace solo el servidor.
func empezar(a: int, desde: Vector3, hasta: Vector3) -> void:
	accion = a as A
	t_accion = 0.0
	punto_a = desde
	punto_b = hasta
	_golpeados = {}
	_hechos = 0
	_puntos.clear()
	esperas[a] = ESPERA.get(a, 0.0)
	if a in [A.PUNO, A.MANOTAZO]:
		brazo = "d" if to_local(hasta).x > 0.0 else "i"
		if rotas.has("codo_" + brazo):
			brazo = "i" if brazo == "d" else "d"
	match accion:
		A.PISOTON, A.PUNO: partida.sonidos.en("propulsor", partes.torso.global_position)
		A.LASER, A.MANOTAZO: partida.sonidos.en("aviso", partes.ojo.global_position)
		A.TOSTADAS: partida.sonidos.en("resorte", partes.torso.global_position)
		A.CAIDO, A.MUERTO:
			partida.sonidos.en("rugido", partes.torso.global_position)
			partida.sonidos.en("derrumbe", global_position)

func atacar(a: int, meta: Vector3) -> void:
	if not puede(a):
		return
	var frente := -basis.z
	var plano := Vector3(meta.x - global_position.x, 0, meta.z - global_position.z)
	var c := partida.campana
	match a:
		A.PISOTON:
			var pie := global_transform * Vector3(3.6, 0.1, -9.0)
			c.marcar(pie, 15.0, 1.25)
			_mandar(a, pie, pie)
		A.LASER:
			var lado := plano.cross(Vector3.UP).normalized() * (1.0 if randf() < 0.5 else -1.0) * 9.0
			_mandar(a, meta - lado, meta + lado + (plano.normalized() * 6.0))
		A.PUNO:
			if plano.length() < 1.0:
				plano = frente
			var p := global_position + plano.normalized() * clampf(plano.length(), 13.0, 27.0)
			p.y = clampf(meta.y, 0.0, 34.0)
			c.marcar(p + Vector3.UP * 0.1, 7.5, 1.15)
			_mandar(a, p, p)
		A.MANOTAZO:
			_mandar(a, meta, meta)
		A.TOSTADAS:
			_puntos.clear()
			var ps := _blancos()
			var lista: Array[Vector3] = []
			for k in 9:
				var o: Vector3 = ps[k % ps.size()] if ps else meta
				var q := o + Vector3(randf_range(-7, 7), 0, randf_range(-7, 7)) * float(k >= ps.size())
				lista.append(_piso(q))
				c.marcar(lista[k], 4.5, 1.5 + 0.18 * k)
			_mandar(a, meta, meta)
			_puntos = lista

func _piso(q: Vector3) -> Vector3:
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q + Vector3.UP * 3.0, q + Vector3.DOWN * 60.0, 1))
	return r.position if r else Vector3(q.x, 0.0, q.z)

func _blancos() -> Array[Vector3]:
	var l: Array[Vector3] = []
	for p in partida.peleadores:
		if p.vivo() and p != conductor:
			l.append(p.global_position)
	l.sort_custom(func(a, b): return a.distance_squared_to(global_position) < b.distance_squared_to(global_position))
	return l

# Lastima y revolea a los que estén cerca de ese punto.
func _aplastar(pos: Vector3, radio: float, dano: int, alto := 3.0, una_vez := false) -> void:
	for p in partida.peleadores:
		if p == conductor or not p.vivo() or (una_vez and _golpeados.has(p)):
			continue
		var d := (p.auto.global_position if p.auto else p.global_position) - pos
		if absf(d.y) > alto:
			continue
		d.y = 0.0
		var k := 1.0 - d.length() / radio
		if k <= 0.0:
			continue
		_golpeados[p] = true
		if p.auto and p.auto != self:
			p.auto.danar(roundi(dano * 1.6 * k), conductor)
			p.auto.impulso(d.normalized() * 16.0 * k + Vector3.UP * 7.0, pos)
		if not p.adentro() and p.danar(roundi(dano * lerpf(0.35, 1.0, k)), Vector3.ZERO, conductor, "explosion") and p.vivo():
			p.derribar(d.normalized() * lerpf(7.0, 14.0, k) + Vector3.UP * lerpf(5.0, 11.0, k))
	partida.rompibles.explotar(pos, radio * 0.6, dano, conductor)

func _hacer(delta: float) -> void: # solo en el servidor
	var t := t_accion
	match accion:
		A.PISOTON:
			if _hechos == 0 and t > 1.25:
				_hechos = 1
				_aplastar(punto_a, 15.0, 85)
		A.PUNO:
			if _hechos == 0 and t > 1.15:
				_hechos = 1
				_aplastar(punto_a, 7.5, 130, 5.0)
				partida.explotar(punto_a + Vector3.UP * 0.5, 4.0, 40, conductor, 2.2)
		A.MANOTAZO:
			if t > 0.8 and t < 1.35:
				_aplastar(partes["mano_" + brazo].global_transform * Vector3(0, -6, 0), 8.0, 70, 9.0, true)
		A.LASER:
			if t > 1.0 and t < 3.2:
				_t_fuego -= delta
				if _t_fuego <= 0.0:
					_t_fuego = 0.15
					_golpeados = {}
					var fin := _fin_rayo()
					for p in partida.peleadores:
						if p != conductor and p.vivo():
							var c := Geometry3D.get_closest_point_to_segment(p.pecho(), partes.ojo.global_position, fin)
							if c.distance_to(p.pecho()) < 2.0:
								if p.adentro():
									p.auto.danar(35, conductor)
								elif p.danar(15, Vector3.ZERO, conductor, "fuego"):
									p.prender(conductor)
					if randf() < 0.3:
						partida.rompibles._poner_zona(fin, 1.8, Rompibles.Z.FUEGO, conductor, 4.0)
		A.TOSTADAS:
			while _hechos < _puntos.size() and t > 1.5 + 0.18 * _hechos:
				_aplastar(_puntos[_hechos], 4.5, 60, 3.0)
				partida.explotar(_puntos[_hechos] + Vector3.UP * 0.4, 3.0, 25, conductor, 1.1)
				_hechos += 1
		A.CAIDO:
			if t > DURA[A.CAIDO] - 0.05: # se levanta con las rodillas arregladas
				for l in ["rodilla_i", "rodilla_d"]:
					rotas.erase(l)
					partes[l].vida = partes[l].vida_max

# Dónde termina el rayo: lo frenan los edificios.
func _fin_rayo() -> Vector3:
	var k := clampf((t_accion - 1.0) / 2.2, 0.0, 1.0)
	var meta := punto_a.lerp(punto_b, k)
	var desde: Vector3 = partes.ojo.global_position
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(desde, desde + (meta - desde) * 1.3, 1))
	return r.position if r else meta

# --- Caminar ---

func ordenes(p: Peleador) -> void:
	acelerar = clampf(p.mover.y, -0.6, 1.0)
	doblar = clampf(p.mover.x, -1, 1)
	if p.atacar:
		atacar(A.MANOTAZO if p.punto_mira.y > 12.0 else A.PUNO, p.punto_mira)
	elif p.apuntar:
		atacar(A.LASER, p.punto_mira)
	elif p.freno:
		atacar(A.PISOTON, p.punto_mira)
	elif p.pide_recargar:
		atacar(A.TOSTADAS, p.punto_mira)

# Solo: va hacia la gente de esquina en esquina, y pega con lo que le sirva.
func _pensar(delta: float) -> void:
	acelerar = 0.0
	doblar = 0.0
	var gente := _blancos()
	if gente.is_empty() or accion != A.NADA:
		return
	var o := gente[0]
	var d := Vector3(o.x - global_position.x, 0, o.z - global_position.z)
	var giro := wrapf(atan2(-d.x, -d.z) - rumbo, -PI, PI)
	if _descanso <= 0.0:
		var a := A.NADA
		if d.length() < 15.0 and o.y < 3.0 and puede(A.PISOTON):
			a = A.PISOTON
		elif d.length() < 27.0 and o.y > 9.0 and puede(A.MANOTAZO):
			a = A.MANOTAZO
		elif d.length() < 29.0 and o.y < 30.0 and absf(giro) < 1.0 and puede(A.PUNO):
			a = A.PUNO
		elif d.length() < 75.0 and absf(giro) < 1.4 and puede(A.LASER):
			a = A.LASER
		elif puede(A.TOSTADAS):
			a = A.TOSTADAS
		if a != A.NADA:
			atacar(a, o)
			return
	if d.length() < 20.0: # ya está encima: se da vuelta a mirarlo
		doblar = clampf(-giro * 2.0, -1, 1)
		return
	if _hacia == Vector3.INF or Vector2(_hacia.x - global_position.x, _hacia.z - global_position.z).length() < 1.5:
		_hacia = _esquina(o)
	var h := _hacia - global_position
	giro = wrapf(atan2(-h.x, -h.z) - rumbo, -PI, PI)
	doblar = clampf(-giro * 2.0, -1, 1)
	acelerar = 1.0 if absf(giro) < 0.25 else 0.0

# De las esquinas vecinas, la que más lo acerca.
func _esquina(meta: Vector3) -> Vector3:
	var yo := _en_esquina(global_position)
	var mejor := yo
	var record := INF
	var paso: float = partida.mapa.CALLES[1] - partida.mapa.CALLES[0]
	for v in [Vector3(paso, 0, 0), Vector3(-paso, 0, 0), Vector3(0, 0, paso), Vector3(0, 0, -paso)]:
		var q: Vector3 = yo + v
		if absf(q.x) > 73.0 or absf(q.z) > 73.0:
			continue
		var c := Vector2(q.x - meta.x, q.z - meta.z).length() + randf() * 4.0
		if c < record:
			record = c
			mejor = q
	return mejor if yo.distance_to(global_position) < 2.0 else yo

func _en_esquina(p: Vector3) -> Vector3:
	var c: Array = partida.mapa.CALLES
	var cerca := func(x: float) -> float: return c.reduce(func(a, b): return a if absf(a - x) < absf(b - x) else b)
	return Vector3(cerca.call(p.x), 0, cerca.call(p.z))

func _physics_process(delta: float) -> void:
	_t_rayo -= delta
	_descanso -= delta
	for a in esperas:
		esperas[a] -= delta
	for r in rotas.keys():
		rotas[r] -= delta
		if rotas[r] <= 0.0 and accion != A.CAIDO:
			rotas.erase(r)
			partes[r].vida = partes[r].vida_max
	if sano() and not partida.terminada:
		if conductor == null:
			_pensar(delta)
		_hacer(delta)
		var quieto := accion != A.NADA
		rapidez = move_toward(rapidez, 0.0 if quieto else acelerar * VEL, 6.0 * delta)
		if not quieto:
			rumbo -= doblar * 0.75 * delta
	else:
		rapidez = move_toward(rapidez, 0.0, 6.0 * delta)
	basis = Basis(Vector3.UP, rumbo)
	var q := global_position - basis.z * rapidez * delta
	# No sale de las calles: alguno de los dos ejes tiene que estar en el medio de una.
	var e := _en_esquina(q)
	if absf(q.x - e.x) > 1.2 and absf(q.z - e.z) > 1.2:
		if absf(q.x - e.x) < absf(q.z - e.z):
			q.x = e.x + clampf(q.x - e.x, -1.2, 1.2)
		else:
			q.z = e.z + clampf(q.z - e.z, -1.2, 1.2)
	velocity = (q - global_position) / maxf(delta, 0.001)
	global_position = Vector3(clampf(q.x, -74, 74), 0, clampf(q.z, -74, 74))
	_avanzar_accion(delta)
	_posar(delta)
	_sentar()

func _avanzar_accion(delta: float) -> void:
	var antes := t_accion
	t_accion += delta
	var pega: float = {A.PISOTON: 1.25, A.PUNO: 1.15}.get(accion, 99.0)
	if antes < pega and t_accion >= pega: # en todas las PCs: polvo, ruido y sacudón
		_impacto(punto_a, 1.6)
	if accion == A.CAIDO and antes < 0.8 and t_accion >= 0.8:
		_impacto(global_position, 1.6)
	if accion == A.TOSTADAS and not partida.red.dedicado and t_accion > 0.5 and t_accion < 1.1 and fmod(t_accion, 0.07) < delta: # salen las tostadas
		partida.efectos._nube(partes.torso.global_transform * Vector3(randf_range(-4, 4), 10, 0), Vector3(randf_range(-6, 6), 46, randf_range(-6, 6)), 2.0, 0.9, Color(0.75, 0.46, 0.2))
	if accion != A.NADA and t_accion >= DURA[accion]:
		accion = A.NADA
		_descanso = 1.1 if conductor else 1.7

func _impacto(pos: Vector3, fuerza: float) -> void:
	partida.sonidos.en("derrumbe", pos)
	partida.jugador.sacudir(pos, fuerza, 60.0)
	if partida.red.dedicado:
		return
	for k in 14:
		var g := TAU * k / 14.0
		partida.efectos._nube(pos + Vector3(cos(g), 0.1, sin(g)) * 3.0, Vector3(cos(g) * 9.0, 2.5, sin(g) * 9.0), 1.5 * fuerza, 0.9, Color(0.72, 0.68, 0.62))

# Cada vez que apoya un pie tiembla todo, y el que está abajo la pasa mal.
func _pisada(l: String) -> void:
	var pos: Vector3 = partes["pie_" + l].global_position
	pos.y = 0.0
	_impacto(pos, 0.8)
	if not partida.red.es_cliente():
		_aplastar(pos, 7.0, 75)
		for a in partida.autos:
			if a != self and a.sano() and a.global_position.distance_to(pos) < 5.0:
				a.danar(260, conductor)

# --- Red ---

func marcas() -> int:
	var m := 0
	var k := 0
	for f in FLOJAS:
		m |= int(rotas.has(f)) << k
		k += 1
	return m

func poner_marcas(m: int) -> void:
	var k := 0
	for f in FLOJAS:
		if m & (1 << k):
			rotas[f] = 9.0
		else:
			rotas.erase(f)
		k += 1

# --- Lo que se ve ---

func _process(delta: float) -> void:
	if partida.red.es_cliente():
		_avanzar_accion(delta)
		_posar(delta)
		_sentar()
	if _roto != not sano():
		mostrar()
	_sombra.visible = not partida.con_sombras
	_tuesta.position.y = lerpf(_tuesta.position.y, 19.5 if abierto() else 11.5, minf(1.0, 6.0 * delta))
	_haz.visible = accion == A.LASER and t_accion > 1.0 and t_accion < 3.2 and sano()
	if partida.red.dedicado:
		return
	if _haz.visible:
		var a: Vector3 = partes.ojo.global_position
		var b := _fin_rayo()
		var d := b - a
		_haz.global_transform = Transform3D(Basis.looking_at(d.normalized()) * Basis.from_scale(Vector3(1, 1, d.length())), a + d * 0.5)
		partida.efectos.llama(b, 2.2)
		if fmod(t_accion, 0.3) < delta:
			partida.sonidos.en("laser", b)
	elif accion == A.LASER and t_accion < 1.0:
		partida.efectos.brillo(partes.ojo.global_position - basis.z, Vector3(randf_range(-5, 5), randf_range(-5, 5), randf_range(-5, 5)))
	_humo -= delta
	if _humo <= 0.0:
		_humo = 0.16
		for r in rotas:
			var c: Vector3 = partes[r].global_position
			partida.efectos.llama(c + Vector3(randf_range(-2, 2), 1, randf_range(-2, 2)), 2.0)
		if not sano():
			for k in 3:
				partida.efectos.humo(partes.torso.global_position + Vector3(randf_range(-7, 7), randf_range(-6, 8), randf_range(-5, 5)))
			if t_accion < 6.0 and randf() < 0.35:
				partida.ver_explosion(partes.torso.global_position + Vector3(randf_range(-8, 8), randf_range(-12, 9), -5), 2.2)

# Todas las articulaciones, en el lugar del robot: adelante es -z.
func _posar(delta: float) -> void:
	_anda = move_toward(_anda, clampf(absf(rapidez) / VEL, 0.0, 1.0) if accion == A.NADA else 0.0, 1.6 * delta)
	var antes := _paso
	_paso = fposmod(_paso + rapidez * delta / LARGO_PASO, 1.0)
	var caido := accion in [A.CAIDO, A.MUERTO]
	if accion == A.CAIDO and t_accion > DURA[A.CAIDO] - 1.0:
		caido = false
	_cae = move_toward(_cae, float(caido), delta * (1.4 if caido else 1.0))
	var ca := smoothstep(0.0, 1.0, _cae)
	var agacha := 0.0 # cuánto baja la cadera y se inclina el torso para llegar abajo
	var t := t_accion
	var meta := Vector3.ZERO
	if accion == A.PUNO:
		meta = to_local(punto_a)
		agacha = smoothstep(0.75, 1.15, t) * (1.0 - smoothstep(1.6, 2.5, t)) * clampf(1.0 - meta.y / 30.0, 0.0, 1.0)
	elif accion == A.MANOTAZO:
		meta = to_local(punto_a)
		agacha = smoothstep(0.2, 0.8, t) * (1.0 - smoothstep(1.4, 2.1, t)) * clampf(1.0 - meta.y / 30.0, 0.0, 1.0) * 0.7
	var cadera := Vector3(0, CADERA + 0.7 * cos(_paso * TAU * 2.0) * _anda - 9.0 * agacha - 12.5 * ca, 1.5 * agacha)
	var giro_t := 0.10 * sin(_paso * TAU) * _anda
	if accion in [A.PUNO, A.MANOTAZO]:
		giro_t += clampf(atan2(-meta.x, -meta.z), -0.9, 0.9) * smoothstep(0.0, 0.7, t) * (1.0 - smoothstep(1.7, 2.3, t))
	var inclina := -0.05 * _anda - 1.05 * agacha - 0.42 * ca
	if accion == A.TOSTADAS:
		inclina += 0.16 * sin(clampf(t / 1.2, 0, 1) * PI)
	if accion == A.MUERTO: # se va para adelante de a poco
		inclina -= 0.35 * smoothstep(0.8, 3.0, t)
	j.pelvis.position = cadera
	j.torso.transform = Transform3D(Basis(Vector3.UP, giro_t) * Basis(Vector3.RIGHT, inclina), cadera + Vector3.UP * 1.5)
	var hombros: Transform3D = j.torso.transform
	# Piernas
	for l in ["i", "d"]:
		var s := -1.0 if l == "i" else 1.0
		var f := fposmod(_paso + _pie[l], 1.0)
		var z := 0.0
		var sube := 0.0
		if f < 0.5:
			z = lerpf(-1.0, 1.0, f * 2.0)
		else:
			var k := (f - 0.5) * 2.0
			z = lerpf(1.0, -1.0, smoothstep(0.0, 1.0, k))
			sube = 5.0 * sin(PI * k)
		var pie := Vector3(3.6 * s, sube * _anda, z * LARGO_PASO * 0.25 * _anda)
		var fa := fposmod(antes + _pie[l], 1.0)
		if _anda > 0.4 and ((fa > 0.5 and f < 0.5 and rapidez > 0.0) or (fa < 0.5 and f > 0.5 and rapidez < 0.0)):
			_pisada(l)
		if accion == A.PISOTON and l == "d":
			var k := smoothstep(0.0, 1.0, t) * (1.0 - smoothstep(1.12, 1.25, t))
			pie += Vector3(0, 12.0 * k, -9.0 * smoothstep(0.2, 1.25, t) * (1.0 - smoothstep(1.6, 2.2, t)))
		pie.z += ca * (7.0 if l == "d" else -6.0) + agacha * (4.0 if l == "d" else -4.0)
		_pierna(l, cadera + Vector3(3.6 * s, -1.0, 0), pie)
	# Brazos
	for l in ["i", "d"]:
		var s := -1.0 if l == "i" else 1.0
		var f := sin(_paso * TAU + (0.0 if l == "i" else PI)) * _anda
		var mano := hombros * Vector3(13.5 * s, -8.0, -3.0 - 7.0 * f)
		if ca > 0.0: # se apoya en el piso
			mano = mano.lerp(Vector3(14.0 * s, 2.0, -15.0), ca)
		if rotas.has("codo_" + l): # le cuelga
			mano = hombros * Vector3(12.0 * s, -10.0, 1.5 * sin(_paso * TAU))
		elif brazo == l and accion == A.PUNO:
			var alto := hombros * Vector3(10.0 * s, 34.0, 8.0)
			mano = mano.lerp(alto, smoothstep(0.0, 0.8, t))
			mano = mano.lerp(meta + Vector3.UP * 2.5, smoothstep(0.95, 1.15, t)).lerp(hombros * Vector3(13.5 * s, -8.0, -3.0), smoothstep(1.6, 2.5, t))
		elif brazo == l and accion == A.MANOTAZO:
			var ang := lerpf(1.5 * s, -1.3 * s, smoothstep(0.75, 1.4, t))
			var centro_ := atan2(-meta.x, -meta.z)
			var largo := clampf(Vector2(meta.x, meta.z).length(), 13.0, 25.0)
			var barre := Basis(Vector3.UP, centro_ - ang) * Vector3(0, 0, -largo) + Vector3.UP * (meta.y + 1.5)
			mano = mano.lerp(barre, smoothstep(0.0, 0.7, t) * (1.0 - smoothstep(1.5, 2.2, t)))
		_brazo(l, hombros * Vector3(11.2 * s, 16.0, 0), mano)
	# La cabeza mira al que ataca
	var mira := 0.0
	var baja := 0.0
	var cuello := hombros * Vector3(0, 19.5, 0)
	if accion == A.LASER:
		var o := to_local(punto_a.lerp(punto_b, clampf((t - 1.0) / 2.2, 0.0, 1.0))) - cuello
		mira = clampf(atan2(-o.x, -o.z), -1.7, 1.7)
		baja = atan2(o.y, Vector2(o.x, o.z).length())
	elif conductor:
		mira = clampf(wrapf(conductor.giro - rumbo, -PI, PI), -1.4, 1.4)
		baja = conductor.inclinacion * 0.6
	_mirada = lerp_angle(_mirada, mira, minf(1.0, 5.0 * delta))
	j.cabeza.transform = Transform3D(Basis(Vector3.UP, _mirada) * Basis(Vector3.RIGHT, baja - 0.5 * ca), cuello)

# Dos huesos que llegan a un punto. "hacia" es para dónde se dobla.
static func _doblar(desde: Vector3, hasta: Vector3, a: float, b: float, hacia: Vector3) -> Vector3:
	var d := hasta - desde
	var largo := clampf(d.length(), absf(a - b) + 0.1, a + b - 0.02)
	var t := d.normalized()
	var p := (hacia - t * hacia.dot(t)).normalized()
	var x := (a * a - b * b + largo * largo) / (2.0 * largo)
	return desde + t * x + p * sqrt(maxf(0.0, a * a - x * x))

static func _hueso(desde: Vector3, hasta: Vector3, frente: Vector3) -> Transform3D:
	var y := (desde - hasta).normalized()
	var z := (-frente - y * (-frente).dot(y)).normalized()
	return Transform3D(Basis(y.cross(z), y, z), desde)

func _pierna(l: String, arriba: Vector3, pie: Vector3) -> void:
	var tobillo := pie + Vector3(0, 2.6, 0.6)
	var d := tobillo - arriba
	tobillo = arriba + d.limit_length(MUSLO * 2.0 - 0.1)
	var rodilla := _doblar(arriba, tobillo, MUSLO, MUSLO, Vector3.FORWARD)
	j["muslo_" + l].transform = _hueso(arriba, rodilla, Vector3.FORWARD)
	j["canilla_" + l].transform = _hueso(rodilla, tobillo, Vector3.FORWARD)
	j["pie_" + l].transform = Transform3D(Basis.IDENTITY, tobillo - Vector3(0, 2.6, 0.6))

func _brazo(l: String, hombro: Vector3, mano: Vector3) -> void:
	var largo := BRAZO + 13.0
	mano = hombro + (mano - hombro).limit_length(largo + 1.5)
	var codo := _doblar(hombro, mano, BRAZO, 14.6, Vector3(1.0 if l == "d" else -1.0, -0.3, 0.8))
	j["brazo_" + l].transform = _hueso(hombro, codo, Vector3.FORWARD)
	j["mano_" + l].transform = _hueso(codo, mano, Vector3.FORWARD)
