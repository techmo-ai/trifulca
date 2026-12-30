class_name Partida
extends Node3D
# Reglas: todos contra todos, 4 peleadores, 5 minutos o 20 kills.
const META_BAJAS := 20
const DURACION := 300.0
var peleadores: Array[Peleador] = []
var local: Peleador
var jugador: Jugador
var bot_local: Bot
var auto: Auto
var efectos: Efectos
var hud: Hud
var prueba: Prueba
var tiempo := DURACION
var terminada := false
var _reinicio := 0.0
var _bots: Array[Bot] = []

func _ready() -> void:
	add_child(Mapa.new())
	efectos = Efectos.new()
	add_child(efectos)
	auto = Auto.new()
	auto.partida = self
	add_child(auto)
	prueba = Prueba.new()
	prueba.partida = self
	var datos := [["Vos", Color(0.2, 0.55, 0.85)], ["Chispa", Color(0.88, 0.45, 0.15)], ["Tuerca", Color(0.35, 0.65, 0.3)], ["Mora", Color(0.6, 0.3, 0.65)]]
	for d in datos:
		var p := Peleador.new()
		p.partida = self
		p.nombre = d[0]
		p.color = d[1]
		add_child(p)
		peleadores.append(p)
		var b := Bot.new()
		b.p = p
		add_child(b)
		_bots.append(b)
	local = peleadores[0]
	bot_local = _bots[0]
	jugador = Jugador.new()
	jugador.p = local
	add_child(jugador)
	hud = Hud.new()
	hud.partida = self
	add_child(hud)
	add_child(prueba)
	reiniciar()
	_pausar_bots(true)
	if "--prueba" in OS.get_cmdline_user_args():
		_empezar_prueba()

func _pausar_bots(si: bool) -> void:
	for b in _bots:
		b.set_physics_process(not si and b != bot_local)
		b.p.atacar = false
		b.p.mover = Vector2.ZERO

func reiniciar() -> void:
	tiempo = DURACION
	terminada = false
	if auto.conductor:
		auto.bajar()
	auto.global_position = Vector3(12, 0.3, 14)
	auto.rapidez = 0.0
	auto.rumbo = 0.0
	for i in peleadores.size():
		peleadores[i].bajas = 0
		peleadores[i].muertes = 0
		peleadores[i].aparecer(Mapa.APARICIONES[i])
		var hacia := -Mapa.APARICIONES[i]
		peleadores[i].giro = atan2(-hacia.x, -hacia.z)
		peleadores[i].inclinacion = 0.0

func mejor_aparicion(quien: Peleador) -> Vector3:
	var mejor := Mapa.APARICIONES[0]
	var record := -1.0
	for punto in Mapa.APARICIONES:
		var cerca := INF
		for o in peleadores:
			if o != quien and o.vivo():
				cerca = minf(cerca, punto.distance_to(o.global_position))
		if cerca > record:
			record = cerca
			mejor = punto
	return mejor

func anotar_baja(autor: Peleador, victima: Peleador) -> void:
	if autor and autor != victima:
		autor.bajas += 1
	hud.baja(autor.nombre if autor else "", victima.nombre)
	if autor and autor.bajas >= META_BAJAS and not prueba.activa:
		_terminar()

func _terminar() -> void:
	terminada = true
	_reinicio = 6.0
	var g := peleadores[0]
	for p in peleadores:
		if p.bajas > g.bajas:
			g = p
	hud.aviso("Ganó %s con %d kills. Nueva ronda en 6 s" % [g.nombre, g.bajas], 6.0)

func _process(delta: float) -> void:
	if terminada:
		_reinicio -= delta
		if _reinicio <= 0.0:
			reiniciar()
	elif not hud.panel_abierto() and not prueba.activa:
		tiempo -= delta
		if tiempo <= 0.0:
			_terminar()

func _empezar_prueba() -> void:
	hud.cerrar_panel()
	_pausar_bots(false)
	prueba.iniciar()

func jugar() -> void:
	hud.cerrar_panel()
	_pausar_bots(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	match e.physical_keycode:
		KEY_F10: get_tree().quit()
		KEY_F11:
			var llena := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if llena else DisplayServer.WINDOW_MODE_FULLSCREEN)
		KEY_F6:
			if not prueba.activa:
				var escala := get_viewport().scaling_3d_scale
				get_viewport().scaling_3d_scale = 0.75 if escala > 0.9 else (0.5 if escala > 0.6 else 1.0)
		KEY_F5:
			if not prueba.activa:
				_empezar_prueba()
		KEY_F1:
			if not prueba.activa:
				_pausar_bots(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				hud.ayuda()
		KEY_ENTER, KEY_KP_ENTER:
			if hud.panel_abierto():
				jugar()
