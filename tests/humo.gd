extends SceneTree
# Prueba de humo: godot --path . -s tests/humo.gd  (agregar -- --fotos=CARPETA para capturas)
var fallas := 0

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	if not ok:
		fallas += 1

func tecla(k: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = true
	root.push_input(e, true)

func cuadros(n: int) -> void:
	for i in n:
		await physics_frame

func foto(nombre: String) -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fotos="):
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(a.trim_prefix("--fotos=").path_join(nombre + ".png"))

# Los enfrenta a esa distancia, sin protección y mirando hacia -Z.
func poner(yo, otro, lejos: float) -> void:
	for p in [yo, otro]:
		p.soltar_ordenes()
		p.correr = false
	yo.aparecer(Vector3(1.5, 0.1, 11))
	otro.aparecer(Vector3(1.5, 0.1, 11 - lejos))
	yo.giro = 0.0
	yo.rumbo = 0.0
	yo.inclinacion = 0.0
	await cuadros(10)
	yo.proteccion = 0.0
	otro.proteccion = 0.0

func _initialize() -> void:
	_correr()

func _correr() -> void:
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await cuadros(30)
	await foto("1_ayuda")
	var yo = m.peleadores[0]
	var otro = m.peleadores[1]
	revisar(yo.is_on_floor(), "el jugador se apoya en el piso")
	var x: Button = m.hud._panel.get_child(0)
	for apretado in [true, false]:
		var clic := InputEventMouseButton.new()
		clic.button_index = MOUSE_BUTTON_LEFT
		clic.pressed = apretado
		clic.position = x.get_global_rect().get_center()
		clic.global_position = clic.position
		root.push_input(clic, true)
	revisar(not m.hud.panel_abierto(), "la X cierra el menú")
	tecla(KEY_ESCAPE)
	revisar(m.hud.panel_abierto() and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Esc abre el menú y suelta el mouse")
	m._empezar_prueba()
	tecla(KEY_ESCAPE)
	revisar(not m.prueba.activa and m.hud.panel_abierto(), "Esc cancela la prueba de rendimiento")
	# Opciones (se dejan como estaban)
	var bots_antes: int = m.cantidad_bots
	m.hud._bots.pressed.emit()
	while m.cantidad_bots != 0:
		m.hud._bots.pressed.emit()
	revisar(m.peleadores.filter(func(p): return p.activo).size() == 1, "con 0 bots queda solo el jugador")
	while m.cantidad_bots != 3:
		m.hud._bots.pressed.emit()
	revisar(m.peleadores.filter(func(p): return p.activo).size() == 4, "con 3 bots son 4 en total")
	var nivel_antes: int = m.dificultad
	m.hud._nivel.pressed.emit()
	revisar(m.dificultad == (nivel_antes + 1) % 3, "cambia la dificultad")
	m.dificultad = nivel_antes
	m.cantidad_bots = bots_antes
	m.guardar_opciones()
	m.hud.cerrar_panel()
	m.jugador.set_physics_process(false)
	m.reiniciar()
	m.peleadores[2].aparecer(Vector3(-27, 0.1, 27))
	m.peleadores[3].aparecer(Vector3(27, 0.1, -27))
	for capa in [m.hud._rojo, m.hud._lente, m.hud._marca]:
		revisar(capa.size.x > 100.0, "la capa de pantalla ocupa toda la ventana")
	# Disparo
	await poner(yo, otro, 4.0)
	yo.apuntar = true
	yo.punto_mira = otro.pecho()
	yo.inclinacion = -0.12
	yo.atacar = true
	var tics := 0
	while otro.vivo() and tics < 400:
		await physics_frame
		tics += 1
		if tics == 3:
			await foto("2_disparo")
	yo.atacar = false
	yo.apuntar = false
	revisar(tics > 70 and tics < 200, "con la pistola se tarda %.1f s en matar" % (tics / 60.0))
	revisar(yo.bajas == 1 and not otro.vivo(), "la baja suma una kill")
	revisar(m.objetos.lista.any(func(o): return o.lugar < 0 and o.tipo == Armas.PISTOLA), "al morir se le cae el arma")
	await cuadros(20)
	await foto("6_muerte")
	await cuadros(110)
	revisar(otro.vivo() and otro.vida == 100, "reaparece a los 2 segundos")
	otro.danar(50, Vector3.ZERO, yo)
	revisar(otro.vida == 100, "al reaparecer está protegido")
	# Mira en primera persona
	for caso in [[Armas.PISTOLA, 20.0, 0.0], [Armas.RIFLE, 25.0, 0.0], [Armas.SUBFUSIL, 6.0, -0.07]]:
		await poner(yo, otro, caso[1])
		if caso[0] != Armas.PISTOLA:
			yo.recibir_arma(caso[0], 20, 20, true)
		yo.inclinacion = caso[2]
		yo.apuntar = true
		await cuadros(20)
		revisar(yo.primera and m.jugador.camara.global_position.distance_to(yo.ojo()) < 0.05, "al apuntar, la cámara va al ojo (%s)" % Armas.LISTA[caso[0]].nombre)
		revisar(m.hud._lente.visible == (caso[0] == Armas.RIFLE), "la mira telescópica es solo del rifle")
		await foto("mira_%d" % caso[0])
		yo.atacar = true
		await cuadros(1)
		yo.atacar = false
		var d: int = Armas.LISTA[caso[0]].dano
		revisar(otro.vida == 100 - (roundi(d * 1.6) if caso[2] == 0.0 else d), "el tiro va justo al centro de la mira, a %d m (vida %d)" % [caso[1], otro.vida])
		revisar(m.hud._t_marca > 0.0, "avisa que la bala pegó")
		yo.apuntar = false
		await cuadros(15)
		revisar(not yo.primera and not m.jugador._vista.visible, "al soltar, vuelve a tercera persona")
	yo.inclinacion = 0.0
	# Combo: tres golpes desde lejos, el tercero tira
	await poner(yo, otro, 3.0)
	yo.elegir_slot(1)
	yo.atacar = true
	await cuadros(12)
	revisar(otro.vida == 92 and otro.estado == Peleador.E.GOLPEADO, "la primera piña llega desde 3 m y hace tambalear (vida %d)" % otro.vida)
	await foto("7_pina")
	await cuadros(33)
	yo.atacar = false
	revisar(otro.vida == 70 and otro.estado == Peleador.E.CAIDO, "el tercer golpe del combo lo tira (vida %d)" % otro.vida)
	otro.danar(20, Vector3.ZERO, yo, "melee")
	revisar(otro.vida == 70, "no se puede rematar a golpes al que está en el piso")
	await foto("8_caido")
	await cuadros(100)
	revisar(otro.estado == Peleador.E.NORMAL, "se levanta solo")
	# Bloqueo
	await poner(yo, otro, 1.5)
	yo.elegir_slot(1)
	otro.elegir_slot(1)
	otro.giro = PI
	otro.apuntar = true
	yo.atacar = true
	await cuadros(12)
	yo.atacar = false
	otro.apuntar = false
	revisar(otro.vida == 98 and otro.estado == Peleador.E.NORMAL, "bloquear frena la piña (vida %d)" % otro.vida)
	# Bate
	await poner(yo, otro, 1.6)
	yo.recibir_arma(Armas.BATE, 0, 0)
	yo.elegir_slot(2)
	yo.atacar = true
	await cuadros(20)
	yo.atacar = false
	revisar(otro.vida == 74, "el bate hace daño (vida %d)" % otro.vida)
	# Patada voladora: tira y desarma
	await poner(yo, otro, 3.6)
	yo.elegir_slot(1)
	yo.saltar = true
	await cuadros(8)
	yo.atacar = true
	await cuadros(8)
	await foto("9_patada")
	await cuadros(8)
	yo.atacar = false
	revisar(otro.vida == 84 and otro.estado == Peleador.E.CAIDO, "la patada voladora lo tira (vida %d)" % otro.vida)
	revisar(otro.slots[3] < 0 and otro.arma == Armas.PUNOS, "la patada voladora lo desarma")
	# Tackle que pega
	await poner(yo, otro, 6.0)
	yo.elegir_slot(1)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	await cuadros(20)
	await foto("10_correr")
	yo.rodar = true
	await cuadros(10)
	yo.mover = Vector2.ZERO
	await cuadros(8)
	revisar(yo.estado == Peleador.E.AGARRE and otro.estado == Peleador.E.AGARRADO, "el tackle se lo lleva puesto y los dos caen")
	await foto("11_tackle")
	yo.atacar = true
	await cuadros(30)
	revisar(yo.estado == Peleador.E.AGARRE, "después del tackle no se puede atacar por un momento")
	yo.atacar = false
	await cuadros(60)
	revisar(yo.estado == Peleador.E.NORMAL and otro.estado == Peleador.E.NORMAL, "los dos se levantan")
	# Tackle al aire: tumbacabeza y sigue
	await poner(yo, otro, -9.0)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	await cuadros(20)
	yo.rodar = true
	var rodo := false
	for i in 60:
		await physics_frame
		rodo = rodo or yo.estado == Peleador.E.RODAR
	revisar(rodo and yo.estado == Peleador.E.NORMAL and yo.velocity.length() > 7.0, "el tackle errado termina en tumbacabeza y sigue corriendo")
	yo.mover = Vector2.ZERO
	yo.correr = false
	# Slots y objetos
	yo.recibir_arma(Armas.SUBFUSIL, 30, 60)
	yo.aparecer(Vector3(5, 0.1, 20))
	yo.recibir_arma(Armas.SUBFUSIL, 30, 60)
	m.objetos._agregar(Armas.RIFLE, yo.global_position, yo.global_position, 20, 20, -1)
	yo.pide_auto = true
	await cuadros(2)
	revisar(yo.slots[4] == Armas.RIFLE and yo.arma == Armas.RIFLE, "E cambia el subfusil por el rifle (mismo slot)")
	revisar(m.objetos.lista.any(func(o): return o.lugar < 0 and o.tipo == Armas.SUBFUSIL), "el subfusil queda en el piso")
	yo.punto_mira = Vector3(5, 3, -20)
	yo.atacar = true
	await cuadros(15)
	yo.atacar = false
	yo.proteccion = 0.0
	yo.danar(60, Vector3.ZERO, null)
	m.objetos._agregar(Objetos.BOTIQUIN, yo.global_position, yo.global_position, 0, 0, -1)
	await cuadros(45)
	revisar(yo.vida == 90, "el botiquín cura 50 (vida %d)" % yo.vida)
	# Rampa
	yo.aparecer(Vector3(-20, 0.1, -14))
	yo.giro = -PI / 2
	yo.mover = Vector2(0, 1)
	await cuadros(190)
	yo.mover = Vector2.ZERO
	revisar(yo.global_position.y > 3.5, "se sube la rampa a pie (altura %.1f)" % yo.global_position.y)
	# Auto
	yo.aparecer(m.auto.global_position + Vector3(-2, 0, 0))
	otro.aparecer(m.auto.global_position + Vector3(0, 0, -14))
	await cuadros(70)
	m.auto.subir(yo)
	yo.proteccion = 0.0
	yo.danar(50, Vector3.ZERO, null)
	revisar(yo.vida == 90 and m.auto.vida == 260, "el auto absorbe el 80%% del daño (vida %d, auto %d)" % [yo.vida, m.auto.vida])
	await cuadros(3)
	revisar(m.sonidos._motor.playing, "suena el motor del auto")
	yo.mover = Vector2(0, 1)
	await cuadros(45)
	await foto("3_auto")
	await cuadros(60)
	revisar(not otro.vivo() or otro.vida < 100, "el auto atropella (vida %d)" % otro.vida)
	yo.mover = Vector2.ZERO
	m.auto.bajar()
	await cuadros(5)
	revisar(yo.visible and yo.auto == null, "el jugador baja del auto")
	yo.aparecer(Vector3(-27, 0.1, -27))
	otro.aparecer(m.auto.global_position + Vector3(3, 0, 0))
	otro.proteccion = 0.0
	m.auto.danar(300, yo)
	await cuadros(2)
	await foto("12_explosion")
	revisar(not m.auto.visible and otro.vida < 100, "el auto explota y lastima al que está cerca (vida %d)" % otro.vida)
	m.auto._vuelve = 0.0
	await cuadros(2)
	revisar(m.auto.visible and m.auto.vida == 300, "el auto vuelve")
	# Combate automático entre los 4
	m.prueba.duracion = 25.0
	m._empezar_prueba()
	await cuadros(700)
	await foto("4_combate")
	while m.prueba.activa:
		var total := 0
		for p in m.peleadores:
			total += p.bajas
		set_meta("bajas", total)
		await physics_frame
	revisar(get_meta("bajas", 0) > 0, "los bots pelean solos (%d kills)" % get_meta("bajas", 0))
	await cuadros(15)
	await foto("5_resultado")
	yo.recargar()
	await cuadros(3)
	for s in Sonidos.LISTA:
		revisar(m.sonidos.veces.get(s, 0) > 0, "suena: %s (%d)" % [s, m.sonidos.veces.get(s, 0)])
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)
