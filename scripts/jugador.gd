class_name Jugador
extends Node3D
# Teclado, mouse (el joystick está en mando.gd) y cámara en tercera persona del jugador local.
var p: Peleador
var camara: Camera3D
var _sens := 0.0025
var _dist := 3.6
var _sacudon := 0.0
var _mira := 0.0 # 0 = tercera persona, 1 = primera persona con la mira
const ZOOM := [1.0, 2.0, 4.0]
var zoom: int: # cada arma recuerda el suyo
	get: return _zooms.get(p.arma, 0)
	set(v): _zooms[p.arma] = clampi(v, 0, ZOOM.size() - 1)
var _zooms := {}
var _vista: MeshInstance3D # el arma y las manos, pegadas a la cámara
var _paso := 0.0
var _balas := -1
var _arma := -1
var _corre := false # Ctrl: corre hasta que se queda quieto o lo vuelve a tocar
var _anduvo := 0.0 # con Ctrl tocado: cuánto lleva moviéndose (o quieto, en negativo)
var _t_morir := 0.0 # hace cuánto que mantiene la T
var _apretaba := false
var _alto := 1.65
var _en: Auto # el vehículo que maneja, y hacia dónde apuntaba en el cuadro anterior
var _rumbo := 0.0
var _al_frente := 0.0 # segundos que le quedan a la vista para acomodarse sola hacia adelante
var _marca: MeshInstance3D # flecha sobre el rival al que llega el golpe

func _ready() -> void:
	camara = Camera3D.new()
	camara.fov = 72
	camara.far = 120.0
	camara.near = 0.07 # más chico, los dibujos del piso titilan de lejos
	process_physics_priority = -10 # las órdenes se leen antes de mover al personaje
	add_child(camara)
	camara.current = true
	_vista = MeshInstance3D.new()
	var mate := StandardMaterial3D.new()
	mate.vertex_color_use_as_albedo = true
	mate.vertex_color_is_srgb = true
	mate.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	_vista.material_override = mate
	_vista.hide()
	camara.add_child(_vista)
	_marca = MeshInstance3D.new()
	_marca.mesh = Modelo.torno([[0.0, 0.01, 0.01], [0.26, 0.17, 0.17]], 4)
	_marca.material_override = Util.material(Color(1, 0.85, 0.2), true)
	_marca.hide()
	add_child(_marca)

func sacudir(pos: Vector3, fuerza: float, alcance: float) -> void:
	var k := fuerza * clampf(1.3 - pos.distance_to(p.global_position) / alcance, 0.0, 1.0)
	_sacudon = maxf(_sacudon, k)
	if k > 0.15:
		p.partida.mando.temblar(k, 0.12 + 0.25 * minf(k, 1.0))

# Lo que abarca la mira, según el arma y el zoom elegido.
func fov_mira() -> float:
	return rad_to_deg(2.0 * atan(tan(deg_to_rad(Armas.LISTA[p.arma].fov) * 0.5) / ZOOM[zoom]))

# Con más zoom, la vista va más lenta en la misma proporción.
func lentitud() -> float:
	return fov_mira() / 85.0 if p.en_mira() else 1.0

func acercar(cuanto: int) -> void:
	var antes := zoom
	zoom += cuanto
	if zoom != antes:
		p.partida.sonidos.propio("vacia")

func mirar_adelante() -> void:
	_al_frente = 0.6

func _unhandled_input(e: InputEvent) -> void:
	if p.partida.prueba.activa or p.partida.mapa.costado or p.partida.hud.panel_abierto():
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s := _sens * lentitud()
		_al_frente = 0.0
		p.giro -= e.relative.x * s
		p.inclinacion = clampf(p.inclinacion - e.relative.y * s, -1.2, 1.1)
	elif e is InputEventMouseButton and e.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif e.button_index == MOUSE_BUTTON_MIDDLE:
			mirar_adelante()
		elif e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var s := -1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1
			if p.en_mira(): # apuntando, la ruedita acerca y aleja
				acercar(-s)
			else:
				p.slot_vecino(s)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_1, KEY_2, KEY_3: p.elegir_slot(e.physical_keycode - KEY_1 + 1)
			KEY_R: p.pide_recargar = true
			KEY_CTRL:
				_corre = not _corre and p.auto == null and not p.nadando and not p.volando
				_anduvo = 0.0
			KEY_B: p.pide_baile = p.auto == null
			KEY_SHIFT: p.rodar = p.auto == null and not p.volando # volando, es embestir
			KEY_Z: # para notebooks sin ruedita: pasa al siguiente y después vuelve
				if p.en_mira():
					acercar(1 if zoom < ZOOM.size() - 1 else -zoom)
			KEY_G: p.pide_soltar = p.auto == null
			KEY_SPACE: p.saltar = not p.adentro()
			KEY_E: p.pide_auto = true
			KEY_Q: p.pide_gancho = p.auto == null

func _eje(mas: Key, menos: Key) -> float:
	return float(Input.is_physical_key_pressed(mas)) - float(Input.is_physical_key_pressed(menos))

func _physics_process(delta: float) -> void:
	if p.partida.prueba.activa or p.partida.mapa.costado: # de costado manda costado.gd
		return
	var j := p.partida.mando
	var libre := (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or j.activo) and not p.partida.hud.panel_abierto() and not p.partida.terminada and not p.partida.campana.en_cine
	var ejes := Vector2(_eje(KEY_D, KEY_A), _eje(KEY_W, KEY_S)) if libre else Vector2.ZERO
	if libre and j.activo:
		ejes = (ejes + j.mover(p)).clamp(-Vector2.ONE, Vector2.ONE)
	p.mover = ejes
	p.freno = libre and (Input.is_physical_key_pressed(KEY_SPACE) or j.frena(p))
	p.agachar = libre and (Input.is_physical_key_pressed(KEY_C) or (Input.is_physical_key_pressed(KEY_CTRL) and (p.auto != null or p.nadando or p.volando)) or j.baja(p))
	if libre and p.vivo() and (Input.is_physical_key_pressed(KEY_T) or j.reaparece(p)):
		if _t_morir == 0.0:
			p.partida.hud.aviso(j.t("Mantené T para reaparecer"), 0.7)
		_t_morir += delta
		if _t_morir > 0.6 and _t_morir - delta <= 0.6: # una sola vez, hasta que suelte
			p.pide_morir = true
	else:
		_t_morir = 0.0
	if ejes.y > -0.1 and ejes.length() > 0.1:
		_anduvo = maxf(_anduvo, 0.0) + delta
	elif _anduvo != 0.0: # ya había arrancado: si se queda quieto, deja de correr
		_anduvo = minf(_anduvo, 0.0) - delta
	_corre = _corre and _anduvo > -0.25 and p.auto == null and not p.agachar
	var vuela := p.pilotea()
	var robot := p.auto as Gigante
	if p.al_volante() and not vuela and not p.artilla() and not robot:
		p.apuntar = false
		p.atacar = libre and (p.auto is Pesada or p.auto is Cohete) and (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or j.ataca(p)) # trabaja, o acelera a fondo
		return
	p.correr = _corre or j.corre or ((p.volando or p.con_mochila()) and libre and (Input.is_physical_key_pressed(KEY_SHIFT) or (p.con_mochila() and j.aprieta(j.pie.correr))))
	p.atacar = libre and (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or j.ataca(p))
	p.apuntar = libre and (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or j.apunta(p))
	if not vuela and not p.artilla() and not robot:
		_cuidar_balas()
	var desde := camara.global_position
	var frente := Basis.from_euler(Vector3(p.inclinacion, p.giro, 0)) * Vector3.FORWARD
	# Empieza a la altura del personaje para no apuntar a algo que está detrás de él.
	var inicio := desde + frente * maxf(0.0, ((p.auto as Helicoptero).canon() - desde).dot(frente) if vuela else (p.pecho() - desde).dot(frente))
	var q := PhysicsRayQueryParameters3D.create(inicio, desde + frente * camara.far, 1 | 2 | 4, [p.get_rid()])
	if p.auto:
		var sin: Array[RID] = [p.auto.get_rid()]
		for o in p.auto.ocupantes():
			sin.append(o.get_rid())
		if robot:
			sin.append_array(robot.cuerpos())
		q.exclude = sin
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	p.punto_mira = r.position if r else q.to

# Avisa cuando quedan pocas balas y cambia de arma cuando no queda ninguna.
func _cuidar_balas() -> void:
	var a := Armas.LISTA[p.arma]
	if p.arma == _arma and not a.melee and p.balas[p.arma] < _balas and a.cargador > 1 and p.balas[p.arma] <= ceili(a.cargador * 0.25):
		p.partida.sonidos.propio("pocas")
	if p.sin_balas():
		if p.atacar and not _apretaba:
			p.partida.sonidos.propio("vacia")
		if p.espera_ataque < -0.5 and p.estado == Peleador.E.NORMAL:
			p.elegir_slot(p.slot_con_balas())
			p.partida.hud.aviso("Sin balas: pasaste a " + Armas.LISTA[p.arma].nombre, 1.5)
	_apretaba = p.atacar
	_arma = p.arma
	_balas = p.balas[p.arma]

func _process(delta: float) -> void:
	_marca.hide()
	if p.partida.prueba.activa:
		_mira = 0.0
		_apuntar(delta)
		return
	if p.partida.mapa.costado:
		_mira = 0.0
		_vista.hide()
		p.primera = false
		p.encima = false
		_sacudon = move_toward(_sacudon, 0.0, delta * 3.0)
		p.partida.lado.encuadrar(camara, delta, _sacudon)
		return
	if p.partida.mando.activo and not p.partida.hud.panel_abierto() and not p.partida.campana.en_cine and p.partida.mando.mirar(p, delta):
		_al_frente = 0.0
	var melee: bool = Armas.LISTA[p.arma].melee
	if melee and not p.poder and p.vivo() and p.auto == null:
		var o := p.rival_cercano(3.4, 0.25)
		if o:
			_marca.show()
			_marca.global_position = _en_cuadro(o) + Vector3.UP * 2.2
			_marca.rotation.y += delta * 4.0
	_mirar_manejando(delta)
	var centro: Vector3
	var mirada: Basis
	var meta := 3.6
	var hombro := 0.55
	if p.pilotea():
		centro = _en_cuadro(p.auto) + Vector3.UP * 4.4
		meta = 11.0
		hombro = 0.0
	elif p.auto is Gigante: # desde arriba del hombro
		centro = _en_cuadro(p.auto) + Vector3.UP * 52.0
		meta = 24.0
		hombro = 15.0
	elif p.auto is Cohete:
		centro = _en_cuadro(p.auto) + Vector3.UP * 1.7
		meta = 5.4 + p.auto.rapidez * 0.04
		hombro = 0.0
		if p.con_mochila(): # que el cuerpo no tape la mira
			centro += Vector3.UP * 0.5
			meta = 4.6 + p.auto.rapidez * 0.03
			hombro = 1.2
	elif p.auto is MotoGP:
		centro = _en_cuadro(p) + Vector3.UP * 1.75
		meta = 4.4 + absf(p.auto.rapidez) * 0.025
		hombro = 0.0
	elif p.auto is Bici:
		centro = _en_cuadro(p) + Vector3.UP * 1.9
		meta = 4.6
		hombro = 0.6
	elif p.pasajero() and p.auto is Helicoptero: # corrida para afuera y bien cerca: si no, el fuselaje taparía todo
		var lado := signf(p.auto.to_local(p.global_position).x)
		centro = _en_cuadro(p) + Vector3.UP * 2.25 + p.auto.global_basis.x * lado * 0.95
		meta = 1.1
		hombro = 0.35
	elif p.pasajero():
		centro = _en_cuadro(p) + Vector3.UP * 1.95
		meta = 4.8
		hombro = 0.7
	elif p.artilla():
		centro = _en_cuadro(p.auto) + Vector3.UP * 3.0
		meta = 7.5
		hombro = 0.0
	elif p.auto:
		centro = _en_cuadro(p.auto) + Vector3.UP * float(p.auto.camara[0])
		meta = p.auto.camara[1]
		hombro = 0.0
	else:
		_alto = lerpf(_alto, 1.05 if p.agachado else 1.65, minf(1.0, 12.0 * delta))
		centro = _en_cuadro(p) + Vector3.UP * _alto * p.escala
		if melee: # más lejos y más alta: así se mide mejor la distancia
			meta = 4.7
			hombro = 0.95
			centro += Vector3.UP * 0.6
		if p.poder: # se mueve rápido y ocupa más: se ve de más lejos
			meta = 5.0 * p.escala + (1.5 if p.volando or p.estado == Peleador.E.COLUMPIO else 0.0)
			hombro = 0.8 * p.escala
			if p.volando or p.estado == Peleador.E.COLUMPIO: # que el cuerpo no tape la mira
				hombro = 1.3
				centro += Vector3.UP * 0.8
		if p.estado == Peleador.E.MUERTO:
			meta = 5.5
		elif p.partida.campana.estado.jefes: # contra un jefe se ve más lejos
			meta += 1.3
		elif p.paracaidas:
			meta = 6.5
		elif p.estado == Peleador.E.MONTADO:
			meta = 5.5
			hombro = 0.0
			if p.t_estado < 0.35: # la vista gira hacia donde va el misil y después manda el mouse
				var d := p.velocity.normalized()
				p.giro = lerp_angle(p.giro, atan2(-d.x, -d.z), minf(1.0, 12.0 * delta))
				p.inclinacion = lerpf(p.inclinacion, asin(clampf(d.y, -1.0, 1.0)), minf(1.0, 12.0 * delta))
	mirada = Basis.from_euler(Vector3(p.inclinacion, p.giro, 0))
	var va := p.velocity.length() if p.auto else Vector2(p.velocity.x, p.velocity.z).length()
	camara.fov = lerpf(camara.fov, (78.0 if va > 7.0 else 72.0) + clampf((va - 24.0) * 0.45, 0.0, 14.0), minf(1.0, 14.0 * delta)) # a 200 se siente
	_dist = lerpf(_dist, meta, minf(1.0, 12.0 * delta))
	var destino := centro + mirada * Vector3(hombro, 0.1, _dist)
	var q := PhysicsRayQueryParameters3D.create(centro, destino, 1)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if r:
		destino = r.position + r.normal * 0.2
	_sacudon = move_toward(_sacudon, 0.0, delta * 3.0)
	var tiempo := Time.get_ticks_msec() * 0.001
	destino += mirada * Vector3(sin(tiempo * 71.0), cos(tiempo * 93.0), 0) * _sacudon * _sacudon * 0.22
	camara.global_transform = Transform3D(mirada, destino)
	# Con una pared atrás, la cámara puede quedar adentro del personaje: ahí no se lo dibuja.
	var plano := Vector2(destino.x - _en_cuadro(p).x, destino.z - _en_cuadro(p).z)
	p.encima = plano.length() < 0.75 and destino.y < _en_cuadro(p).y + 2.2
	_apuntar(delta)

# Dónde se lo está dibujando: entre un paso de la física y el siguiente.
func _en_cuadro(n: Node3D) -> Vector3:
	return n.get_global_transform_interpolated().origin

# Al manejar, la vista es libre: el mouse la lleva para cualquier lado y ahí se queda. En autos y barcos además dobla
# junto con el vehículo, así el que mira adelante no tiene que acomodarla en cada curva.
func _mirar_manejando(delta: float) -> void:
	var a := p.auto if (p.al_volante() or (p.auto and p.auto.mira_con_el and not p.pasajero())) and not p.auto is Cohete else null
	if a != _en:
		_en = a
		_al_frente = 0.6 if a else 0.0 # recién subido, mira hacia adelante
	elif a and not (p.pilotea() or p.artilla()):
		p.giro += wrapf(a.rumbo - _rumbo, -PI, PI)
	if a == null:
		return
	_rumbo = a.rumbo
	if _al_frente > 0.0:
		_al_frente -= delta
		p.giro = lerp_angle(p.giro, a.rumbo, minf(1.0, 9.0 * delta))
		p.inclinacion = lerpf(p.inclinacion, -0.22, minf(1.0, 9.0 * delta))

# Pasa la cámara al ojo del personaje y le pone el arma adelante, con la mira en el centro.
func _apuntar(delta: float) -> void:
	_mira = move_toward(_mira, float(p.en_mira()), delta / 0.12) if p.poder == 0 else 0.0
	p.primera = _mira > 0.45
	var a := Armas.LISTA[p.arma]
	_vista.visible = p.primera and not a.melee
	if _mira <= 0.0:
		return
	var k := smoothstep(0.0, 1.0, _mira)
	camara.global_position = camara.global_position.lerp(p.ojo() + _en_cuadro(p) - p.global_position, k)
	if a.melee:
		return
	camara.fov = lerpf(camara.fov, fov_mira(), k)
	_vista.mesh = Modelo.arma_en_mano(a.modelo, p.estilo, a.apoyo)
	var tiro := maxf(0.0, 1.0 - p._t_tiro / 0.12)
	var v := Vector2(p.velocity.x, p.velocity.z).length()
	_paso += delta * v * 1.9
	var baja := smoothstep(0.0, 0.2, p.recargando) * 0.2 + (1.0 - k) * 0.25
	var pos := Vector3(-a.get("mira_x", 0.0) + sin(_paso) * 0.0015 * v / 5.0, -a.mira - baja + absf(cos(_paso)) * 0.0015 * v / 5.0, -a.ojo + tiro * 0.05)
	# A mitad de tamaño y a mitad de distancia se ve igual, y el arma no atraviesa las paredes.
	# El zoom acerca lo de lejos, no el arma: así nunca tapa la mira.
	var z := minf(1.0, tan(deg_to_rad(camara.fov) * 0.5) / tan(deg_to_rad(a.fov) * 0.5))
	_vista.transform = Transform3D(Basis.from_scale(Vector3(z, z, 1)), Vector3.ZERO) * Transform3D(Basis.from_euler(Vector3(tiro * 0.03 - baja * 1.5, 0, baja * 1.5)) * Basis.from_scale(Vector3.ONE * 0.5), pos * 0.5)
