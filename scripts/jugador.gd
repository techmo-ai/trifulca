class_name Jugador
extends Node3D
# Teclado, mouse y cámara en tercera persona del jugador local.
var p: Peleador
var camara: Camera3D
var _sens := 0.0025
var _dist := 3.6

func _ready() -> void:
	camara = Camera3D.new()
	camara.fov = 72
	camara.far = 120.0
	add_child(camara)
	camara.current = true

func _unhandled_input(e: InputEvent) -> void:
	if p.partida.prueba.activa:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s := _sens * (0.55 if p.apuntar else 1.0)
		p.giro -= e.relative.x * s
		p.inclinacion = clampf(p.inclinacion - e.relative.y * s, -1.2, 1.1)
	elif e is InputEventMouseButton and e.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
			p.elegir_arma(posmod(p.arma - 1, Armas.LISTA.size()))
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			p.elegir_arma(posmod(p.arma + 1, Armas.LISTA.size()))
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5: p.elegir_arma(e.physical_keycode - KEY_1)
			KEY_R: p.recargar()
			KEY_C, KEY_CTRL: p.rodar = p.auto == null
			KEY_SPACE: p.saltar = p.auto == null
			KEY_E: _usar_auto()

func _usar_auto() -> void:
	if not p.vivo():
		return
	if p.auto:
		p.auto.bajar()
		return
	var a := p.partida.auto
	if a.conductor == null and a.global_position.distance_to(p.global_position) < 4.0:
		a.subir(p)

func _eje(mas: Key, menos: Key) -> float:
	return float(Input.is_physical_key_pressed(mas)) - float(Input.is_physical_key_pressed(menos))

func _physics_process(_delta: float) -> void:
	if p.partida.prueba.activa:
		return
	var libre := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not p.partida.terminada
	var ejes := Vector2(_eje(KEY_D, KEY_A), _eje(KEY_W, KEY_S)) if libre else Vector2.ZERO
	if p.auto:
		p.auto.acelerar = ejes.y
		p.auto.doblar = ejes.x
		p.auto.freno = Input.is_physical_key_pressed(KEY_SPACE)
		p.atacar = false
		return
	p.mover = ejes
	p.correr = Input.is_physical_key_pressed(KEY_SHIFT)
	p.atacar = libre and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	p.apuntar = libre and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var desde := camara.global_position
	var frente := -camara.global_basis.z
	# Empieza a la altura del personaje para no apuntar a algo que está detrás de él.
	var inicio := desde + frente * maxf(0.0, (p.pecho() - desde).dot(frente))
	var q := PhysicsRayQueryParameters3D.create(inicio, desde + frente * 120.0, 1 | 2 | 4, [p.get_rid()])
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	p.punto_mira = r.position if r else q.to

func _process(delta: float) -> void:
	if p.partida.prueba.activa or not p.vivo():
		return
	var centro: Vector3
	var mirada: Basis
	var meta := 3.6
	var hombro := 0.55
	if p.auto:
		p.giro = lerp_angle(p.giro, p.auto.rumbo, minf(1.0, 4.0 * delta))
		p.inclinacion = lerpf(p.inclinacion, -0.22, minf(1.0, 4.0 * delta))
		centro = p.auto.global_position + Vector3.UP * 1.8
		meta = 7.0
		hombro = 0.0
	else:
		centro = p.global_position + Vector3.UP * 1.65
		if p.apuntar:
			meta = 1.9
	mirada = Basis.from_euler(Vector3(p.inclinacion, p.giro, 0))
	camara.fov = lerpf(camara.fov, 52.0 if p.apuntar and not p.auto else 72.0, minf(1.0, 14.0 * delta))
	_dist = lerpf(_dist, meta, minf(1.0, 12.0 * delta))
	var destino := centro + mirada * Vector3(hombro, 0.1, _dist)
	var q := PhysicsRayQueryParameters3D.create(centro, destino, 1)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if r:
		destino = r.position + r.normal * 0.2
	camara.global_transform = Transform3D(mirada, destino)
