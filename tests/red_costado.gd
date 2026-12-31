extends SceneTree
# El modo de costado en línea, en tiempo real: dos personas en la PC que crea la partida y dos en la que entra.
#   godot --headless --path . -s tests/red_costado.gd
const PUERTO := 7795
var m: Partida
var fallas := 0
var quien := "servidor"

func revisar(ok: bool, que: String) -> void:
	print("%s  [%s] %s" % ["OK   " if ok else "FALLA", quien, que])
	fallas += int(not ok)

func espera(s: float) -> void:
	await create_timer(s).timeout

func hasta(c: Callable, seg: float) -> bool:
	var fin := Time.get_ticks_msec() + int(seg * 1000)
	while Time.get_ticks_msec() < fin:
		if c.call():
			return true
		await physics_frame
	return false

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	m.cantidad_bots = 2
	m.elegir_mapa(1)
	m.poner_en_casa(2)
	if "--cliente" in OS.get_cmdline_user_args():
		quien = "Ana"
		await _cliente()
	else:
		await _servidor()
	quit(mini(fallas, 100))

func _servidor() -> void:
	m.elegir_mapa(17)
	revisar(m.red.crear("Yo", false, PUERTO) == "", "abre la partida")
	revisar(m.extras.size() == 1 and m.red.es_humano(m.extras[0]), "con dos en esta PC")
	var otro := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/red_costado.gd", "--", "--cliente"])
	var d := func(): return m.red._datos.values()[0] if m.red._datos else {"extras": []}
	revisar(await hasta(func(): return d.call().extras.size() == 1, 12.0), "entran Ana y su acompañante")
	if fallas:
		return
	for b in m.find_children("*", "", false, false):
		if b is Bot:
			b.process_mode = Node.PROCESS_MODE_DISABLED
	var ana: Peleador = m.peleadores[m.red._lugar_de.values()[0]]
	var ana2: Peleador = m.peleadores[d.call().extras[0]]
	revisar(m.peleadores.filter(func(p): return p.activo).size() == 6 and ana2.nombre == "Ana 2", "quedan 4 personas y 2 bots (%s)" % ana2.nombre)
	for p in m.peleadores:
		p.soltar_ordenes()
		if p != ana and p != ana2 and p.activo:
			p.aparecer(Vector3(-19, 0.3, 0))
	m.objetos.lista = m.objetos.lista.filter(func(o): return not o.tipo in Objetos.CAJAS) # una caja del cielo en el medio les corta el paso
	m.objetos.cambio()
	m.objetos._t_caja = 9999.0
	ana.aparecer(Vector3(6, 3.4, 0))
	ana2.aparecer(Vector3(9, 3.4, 0))
	revisar(await hasta(func(): return ana.global_position.x > 9.0 and ana2.global_position.x < 7.0, 8.0), "cada una se mueve por su lado (%.1f y %.1f)" % [ana.global_position.x, ana2.global_position.x])
	revisar(await hasta(func(): return ana2.global_position.y > 3.7, 6.0), "la segunda salta")
	var yo2 := m.peleadores[m.extras[0]]
	yo2.aparecer(Vector3(13.4, 3.4, 0))
	ana2.aparecer(Vector3(12.0, 3.4, 0))
	ana.aparecer(Vector3(6, 3.4, 0))
	yo2.proteccion = 0.0
	revisar(await hasta(func(): return yo2.vida < 100, 8.0), "y le pega al segundo de esta PC (vida %d)" % yo2.vida)
	await espera(0.5)
	m.elegir_mapa(1)
	revisar(await hasta(func(): return d.call().extras.is_empty() and m.extras.is_empty(), 3.0), "en un mapa común queda uno por PC")
	m.elegir_mapa(18)
	revisar(await hasta(func(): return d.call().extras.size() == 1 and m.extras.size() == 1, 4.0), "y de costado vuelven los dos")
	revisar(await hasta(func(): return m.red._lugar_de.is_empty(), 8.0), "Ana se va")
	revisar(not m.red.es_humano(m.peleadores.find(ana2)) and not ana2.externo, "y su acompañante también")
	revisar(await hasta(func(): return not OS.is_process_running(otro), 6.0) and OS.get_process_exit_code(otro) == 0, "el cliente terminó sin fallas")

func _cliente() -> void:
	m.red.unirse("127.0.0.1", quien, PUERTO)
	revisar(await hasta(func(): return m.red.es_cliente() and m.red._fotos.size() > 2 and m.extras.size() == 1, 10.0), "se conecta con dos")
	if fallas:
		return
	m.lado.set_physics_process(false)
	var yo := m.local
	var dos := m.peleadores[m.extras[0]]
	revisar(not yo.externo and not dos.externo and m.mapa.costado and m.lado.visible, "las dos se manejan desde acá")
	await hasta(func(): return yo.global_position.distance_to(Vector3(6, 3.2, 0)) < 0.5 and dos.global_position.distance_to(Vector3(9, 3.2, 0)) < 0.5, 6.0)
	await espera(0.3)
	var salto := 0.0
	var antes := dos.global_position
	yo.giro = -PI * 0.5
	yo.mover = Vector2(0, 1)
	dos.giro = PI * 0.5
	dos.mover = Vector2(0, 1)
	for i in 50:
		await physics_frame
		salto = maxf(salto, dos.global_position.distance_to(antes))
		antes = dos.global_position
	yo.mover = Vector2.ZERO
	dos.mover = Vector2.ZERO
	revisar(dos.global_position.x < 7.0 and salto < 0.3, "la segunda camina sin tirones (llega a %.1f, paso máximo %.2f)" % [dos.global_position.x, salto])
	await espera(0.4)
	dos.saltar = true
	await espera(0.1)
	revisar(dos.global_position.y > 3.3, "y salta en el momento")
	await hasta(func(): return dos.global_position.distance_to(Vector3(12, 3.2, 0)) < 0.5, 5.0)
	await espera(0.3)
	dos.giro = -PI * 0.5
	dos.elegir_slot(1)
	for i in 40:
		dos.atacar = true
		await physics_frame
	dos.atacar = false
	revisar(await hasta(func(): return m.numero_mapa == 1 and m.extras.is_empty() and not m.lado.visible, 6.0), "pasa al mapa común")
	revisar(await hasta(func(): return m.numero_mapa == 18 and m.extras.size() == 1 and m.lado.visible, 6.0), "y otra vez de costado, con las dos")
	await espera(0.5)
	m.red.salir()
	revisar(m.mios().size() == 2 and m.local == m.peleadores[0], "al salir siguen las dos en su PC")
