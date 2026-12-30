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
	m.hud.cerrar_panel()
	m.jugador.set_physics_process(false)
	# Disparo
	yo.aparecer(Vector3(0, 0.1, 10))
	otro.aparecer(Vector3(0, 0.1, 6))
	yo.giro = 0.0
	await cuadros(70)
	yo.apuntar = true
	yo.punto_mira = otro.pecho()
	yo.atacar = true
	await cuadros(3)
	await foto("2_disparo")
	revisar(otro.vida < 100, "la pistola hace daño (vida %d)" % otro.vida)
	await cuadros(80)
	yo.atacar = false
	revisar(yo.bajas == 1 and not otro.vivo(), "la baja suma una kill")
	await cuadros(130)
	revisar(otro.vivo() and otro.vida == 100, "reaparece a los 2 segundos")
	# Melee
	yo.aparecer(Vector3(0, 0.1, 10))
	otro.aparecer(Vector3(0, 0.1, 8.4))
	await cuadros(70)
	yo.elegir_arma(1)
	yo.atacar = true
	await cuadros(15)
	yo.atacar = false
	revisar(otro.vida == 66, "el bate hace daño (vida %d)" % otro.vida)
	# Rampa
	yo.aparecer(Vector3(-20, 0.1, -14))
	yo.giro = -PI / 2
	yo.mover = Vector2(0, 1)
	await cuadros(150)
	yo.mover = Vector2.ZERO
	revisar(yo.global_position.y > 3.5, "se sube la rampa a pie (altura %.1f)" % yo.global_position.y)
	# Auto
	yo.aparecer(m.auto.global_position + Vector3(-2, 0, 0))
	otro.aparecer(m.auto.global_position + Vector3(0, 0, -14))
	await cuadros(70)
	m.auto.subir(yo)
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
