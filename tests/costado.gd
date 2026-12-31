extends SceneTree
# El modo de costado: todo queda en el plano, los bots se mueven y pelean, y tres personas juegan con un teclado.
#   godot --headless --fixed-fps 60 --path . -s tests/costado.gd
var m: Partida
var fallas := 0

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	fallas += int(not ok)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func tecla(k: Key, abajo: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = abajo
	Input.parse_input_event(e)
	await pasos(2)

func eje(cual: JoyAxis, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = cual
	e.axis_value = v
	Input.parse_input_event(e)
	await pasos(2)

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await pasos(2)
	seed(5)
	m.mando.modo = Mando.Modo.TECLADO
	m.poner_en_casa(1)
	m.elegir_mapa(17)
	m.jugar()
	await pasos(40)
	await _teclado()
	await _salidas()
	for k in range(Mapa.DE_COSTADO, Mapa.LISTA.size()):
		await _bots(k)
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)

func _solos(quienes: Array[Peleador], donde: Array) -> void:
	for p in m.peleadores:
		p.soltar_ordenes()
		if not p in quienes:
			p.aparecer(Vector3(19.4, 0.2, 0))
			p.proteccion = 999.0
	for i in quienes.size():
		quienes[i].aparecer(donde[i])
		quienes[i].proteccion = 0.0
	await pasos(30)

func _teclado() -> void:
	m.cantidad_bots = 0
	m.poner_en_casa(3)
	m.controles = [Costado.C.WASD, Costado.C.FLECHAS, Costado.C.LETRAS]
	await pasos(5)
	m.pausar_bots(false)
	var g := m.mios()
	revisar(g.size() == 3 and g.all(func(p): return p.activo and m.es_persona(p)), "entran tres en la misma PC")
	revisar(m.peleadores.filter(func(p): return p.activo).size() == 3, "y sin bots, quedan ellos tres")
	await _solos(g, [Vector3(10, 3.4, 0), Vector3(12, 3.4, 0), Vector3(8, 3.4, 0)])
	var x := g.map(func(p): return p.global_position.x)
	await tecla(KEY_A, true)
	await tecla(KEY_RIGHT, true)
	await pasos(16)
	revisar(g[0].global_position.x < x[0] - 0.8 and g[1].global_position.x > x[1] + 0.8 and absf(g[2].global_position.x - x[2]) < 0.1, "A mueve al 1 y la flecha al 2, juntas; el 3 no se mueve")
	await tecla(KEY_A, false)
	await tecla(KEY_RIGHT, false)
	await tecla(KEY_I, true)
	await pasos(4)
	revisar(g[2].global_position.y > 3.5 and g[0].global_position.y < 3.3, "la I hace saltar al 3")
	await tecla(KEY_I, false)
	await pasos(50)
	await tecla(KEY_CTRL, true)
	await tecla(KEY_CTRL, false)
	await tecla(KEY_D, true)
	revisar(g[0].correr, "Ctrl: corre")
	await tecla(KEY_D, false)
	await pasos(30)
	revisar(not g[0].correr, "y al soltar deja de correr")
	# Piñas del 2 al 3
	await _solos(g, [Vector3(-19, 0.2, 0), Vector3(12, 3.4, 0), Vector3(10.7, 3.4, 0)])
	for p in g:
		p.elegir_slot(1)
	await tecla(KEY_LEFT, true)
	await tecla(KEY_LEFT, false)
	await tecla(KEY_ENTER, true)
	await pasos(30)
	await tecla(KEY_ENTER, false)
	revisar(g[2].vida < 100, "el 2 le pega al 3 con Enter (vida %d)" % g[2].vida)
	# El 1 le tira a uno que está más arriba, sin afinar
	await _solos(g, [Vector3(1, 0.2, 0), Vector3(-19, 0.2, 0), Vector3(5.6, 0.2, 0)])
	g[0].elegir_slot(2)
	g[0].llenar_balas()
	await tecla(KEY_D, true)
	await tecla(KEY_D, false)
	await tecla(KEY_F, true)
	await pasos(40)
	await tecla(KEY_F, false)
	revisar(g[2].vida < 100, "el 1 le tira al 3 con F (vida %d)" % g[2].vida)
	await tecla(KEY_G, true)
	await tecla(KEY_W, true)
	revisar(g[0].inclinacion > 0.6 and g[0].global_position.y < 0.3, "con G y W apunta para arriba y no salta (%.2f, altura %.2f, %s)" % [g[0].inclinacion, g[0].global_position.y, Armas.LISTA[g[0].arma].nombre])
	await tecla(KEY_W, false)
	await tecla(KEY_G, false)
	# El 3, con joystick
	m.controles[2] = Costado.C.JOY1
	await _solos(g, [Vector3(1, 0.2, 0), Vector3(-19, 0.2, 0), Vector3(11.6, 3.4, 0)])
	await eje(JOY_AXIS_LEFT_X, -1.0)
	await pasos(20)
	revisar(g[2].global_position.x < 10.4 and g[2].correr and g[0].global_position.x > 0.9, "la palanca mueve al 3, y a fondo corre")
	await eje(JOY_AXIS_LEFT_X, 0.0)
	var b := InputEventJoypadButton.new()
	b.button_index = m.mando.pie.saltar
	b.pressed = true
	Input.parse_input_event(b)
	await pasos(8)
	revisar(g[2].global_position.y > 3.5, "el botón lo hace saltar")
	b = b.duplicate()
	b.pressed = false
	Input.parse_input_event(b)
	await eje(JOY_AXIS_RIGHT_X, 0.7)
	await eje(JOY_AXIS_RIGHT_Y, -0.7)
	revisar(g[2].giro < 0.0 and absf(g[2].inclinacion - 0.78) < 0.1, "la otra palanca apunta")
	await eje(JOY_AXIS_RIGHT_X, 0.0)
	await eje(JOY_AXIS_RIGHT_Y, 0.0)
	m.controles[2] = Costado.C.LETRAS
	# Correr: Ctrl izquierdo el 1, Ctrl derecho el 2, M el 3
	await _solos(g, [Vector3(10, 3.4, 0), Vector3(12, 3.4, 0), Vector3(8, 3.4, 0)])
	for cual in [[KEY_LOCATION_LEFT, 0], [KEY_LOCATION_RIGHT, 1]]:
		var c := InputEventKey.new()
		c.physical_keycode = KEY_CTRL
		c.location = cual[0]
		c.pressed = true
		Input.parse_input_event(c)
		await pasos(2)
		revisar(m.lado._corre[cual[1]] and not m.lado._corre[1 - cual[1]], "un Ctrl para cada uno (%d)" % cual[1])
		c = c.duplicate()
		c.pressed = false
		Input.parse_input_event(c)
		m.lado._corre = [false, false, false]
		await pasos(2)
	await tecla(KEY_M, true)
	await tecla(KEY_M, false)
	await tecla(KEY_L, true)
	await pasos(6)
	revisar(g[2].correr, "el 3 corre con M")
	await tecla(KEY_L, false)
	await pasos(40)
	await tecla(KEY_V, true)
	await tecla(KEY_V, false)
	revisar(not g[2].correr and g[0].estado == Peleador.E.BAILE, "quieto deja de correr, y el 1 baila con V")
	# De un piso al otro, de un salto
	await _solos(g, [Vector3(3.7, 0.2, 0), Vector3(-19, 0.2, 0), Vector3(-15, 0.2, 0)])
	await tecla(KEY_W, true)
	await tecla(KEY_W, false)
	await pasos(4)
	await tecla(KEY_D, true)
	await pasos(50)
	await tecla(KEY_D, false)
	revisar(g[0].global_position.y > 3.1, "salta, se agarra del borde y sube al otro piso (altura %.1f)" % g[0].global_position.y)
	# La caja colgada
	await _solos(g, [Vector3(-4, 0.6, 0), Vector3(-19, 0.2, 0), Vector3(-15, 0.2, 0)])
	revisar(g[0].vivo() and absf(g[0].global_position.y - 0.3) < 0.35, "se para en la caja colgada sobre el vacío (altura %.1f)" % g[0].global_position.y)
	g[0].aparecer(Vector3(-2.2, 0.5, 0))
	await pasos(150)
	revisar(not g[0].vivo(), "y el vacío mata")
	# La cámara
	await _solos(g, [Vector3(-18, 0.2, 0), Vector3(0, 6.6, 0), Vector3(18, 0.2, 0)])
	for i in 200:
		await process_frame
	var cam := m.jugador.camara
	var pantalla := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	revisar(g.all(func(p): return not cam.is_position_behind(p.pecho()) and pantalla.has_point(cam.unproject_position(p.pecho()))), "la cámara encuadra a los tres aunque estén en las puntas %s %s %s" % [g.map(func(p): return cam.unproject_position(p.pecho())), pantalla, cam.global_position])

func _salidas() -> void:
	m.poner_en_casa(1)
	await pasos(3)
	revisar(m.mios().size() == 1 and m.controles[0] == Costado.C.MOUSE, "vuelve a jugar uno solo, con mouse")
	var p := m.local
	await _solos(m.mios(), [Vector3(10, 3.4, 0)])
	await process_frame
	var cam := m.jugador.camara
	for lado in [-1.0, 1.0]:
		var e := InputEventMouseMotion.new()
		e.position = cam.unproject_position(p.pecho() + Vector3(5.0 * lado, 3, 0))
		e.global_position = e.position
		root.push_input(e, true)
		await pasos(3)
		var hacia := (p.punto_mira - p.pecho()).normalized()
		revisar(hacia.x * lado > 0.6 and hacia.y > 0.3 and absf(p.punto_mira.z) < 0.01, "apunta adonde está el mouse (%.2f, %.2f)" % [hacia.x, hacia.y])
	m.poner_en_casa(2)
	m.elegir_mapa(1)
	await pasos(3)
	revisar(m.extras.is_empty() and not m.lado.visible and not m.mapa.costado and not m.es_persona(m.peleadores[1]), "al volver a un mapa común queda uno por PC")
	m.elegir_mapa(17)
	await pasos(3)
	revisar(m.extras.size() == 1, "y de costado otra vez, vuelve el segundo")
	revisar(m.mapa_siguiente() == 18, "la rotación sigue entre los de costado")
	m.poner_en_casa(1)

func _bots(k: int) -> void:
	m.cantidad_bots = 5
	m.dificultad = 2
	m.elegir_mapa(k)
	m.repartir()
	m.reiniciar()
	m.jugar()
	m.bot_local.set_physics_process(true)
	m.lado.set_physics_process(false)
	var fuera := 0.0
	var pisos := {}
	var bajas := 0
	var caidas := [0]
	var x0 := INF
	var x1 := -INF
	for i in 60 * 50:
		await physics_frame
		for p in m.peleadores:
			if p.activo:
				fuera = maxf(fuera, absf(p.global_position.z))
				if p.vivo() and p.is_on_floor():
					pisos[int(p.global_position.y / 2.5)] = pisos.get(int(p.global_position.y / 2.5), 0) + 1
					x0 = minf(x0, p.global_position.x)
					x1 = maxf(x1, p.global_position.x)
	for p in m.peleadores:
		bajas += p.bajas
		caidas[0] += p.muertes
	m.lado.set_physics_process(true)
	m.bot_local.set_physics_process(false)
	var nombre: String = Mapa.LISTA[k][0]
	revisar(fuera < 0.15, "%s: nadie se sale del plano (%.2f)" % [nombre, fuera])
	revisar(bajas >= 6, "%s: los bots pelean (%d kills, %d muertes en 50 s)" % [nombre, bajas, caidas[0]])
	revisar(pisos.size() >= 3 and x1 - x0 > 24.0, "%s: usan todos los pisos y se mueven (%s, de %.0f a %.0f)" % [nombre, pisos, x0, x1])
