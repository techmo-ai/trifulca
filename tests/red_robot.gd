extends SceneTree
# El robot gigante y las sorpresas jugando online: un servidor y un cliente en esta PC, en tiempo real.
#   godot --headless --path . -s tests/red_robot.gd
const PUERTO := 7796
var m: Partida
var fallas := 0
var quien := "servidor"

func revisar(ok: bool, que: String) -> void:
	print("%s  [%s] %s" % ["OK   " if ok else "FALLA", quien, que])
	fallas += int(not ok)

func espera(s: float) -> void:
	await create_timer(s).timeout

func hasta(que: Callable, limite: float) -> bool:
	while not que.call() and limite > 0.0:
		await espera(0.03)
		limite -= 0.03
	return que.call()

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	m.risas = 0.0
	m.sorpresas = 0
	m.cantidad_bots = 1
	if "--cliente" in OS.get_cmdline_user_args():
		quien = "Ana"
		await _cliente()
	else:
		await _servidor()
	quit(mini(fallas, 100))

func _servidor() -> void:
	m.elegir_mapa(1)
	m.sorpresa.poner(Sorpresa.C.APURADOS)
	revisar(m.red.crear("", true, PUERTO) == "", "abre el puerto")
	m.sorpresa.poner(Sorpresa.C.APURADOS)
	var otro := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/red_robot.gd", "--", "--cliente"])
	revisar(await hasta(func(): return not m.red._lugar_de.is_empty(), 12.0), "entra el cliente")
	if fallas:
		return
	for b in m.find_children("*", "", false, false):
		if b is Bot:
			b.process_mode = Node.PROCESS_MODE_DISABLED
	var ana: Peleador = m.peleadores[m.red._lugar_de.values()[0]]
	for p in m.peleadores:
		if p != ana:
			p.soltar_ordenes()
	await espera(2.5)
	for k in 3: # varias: una PC lenta puede estar todavía cargando cuando cae la primera
		var habia := m.sorpresa._caen.size()
		for lado in [Vector3(4, 0, 0), Vector3(-4, 0, 0), Vector3(0, 0, 4), Vector3(0, 0, -4), Vector3.ZERO]: # contra una pared no cae nada
			if m.sorpresa._caen.size() == habia:
				m.sorpresa.tirar(true, ana.global_position + lado)
		await espera(1.0)
	m.robot_persona = true
	m.elegir_mapa(Mapa.ROBOT)
	var g := m.robot()
	revisar(g.conductor == ana, "le toca el robot a Ana")
	revisar(await hasta(func(): return g.rapidez > 4.0, 6.0), "y camina con las órdenes de Ana")
	revisar(await hasta(func(): return g.accion == Gigante.A.PUNO, 9.0), "y pega con su clic")
	await espera(4.0)
	m.robot_persona = false
	m.reiniciar()
	g = m.robot()
	g._descanso = 99.0
	revisar(g.conductor == null and ana.vivo() and ana.con_mochila(), "en la otra ronda lo maneja la máquina")
	revisar(await hasta(func(): return ana.global_position.y > 5.0 and ana.balas[ana.arma] < Armas.LISTA[ana.arma].cargador and ana.con_mochila(), 6.0), "Ana vuela y dispara a la vez")
	for l in ["rodilla_i", "rodilla_d"]:
		g.herir(g.partes[l], ceili(1600 * g.dureza), ana)
	await espera(3.0)
	g.herir(g.partes.nucleo, 9999999, ana)
	revisar(m.terminada, "lo rompen")
	revisar(await hasta(func(): return not OS.is_process_running(otro), 15.0) and OS.get_process_exit_code(otro) == 0, "el cliente terminó sin fallas")

func _cliente() -> void:
	m.red.unirse("127.0.0.1", quien, PUERTO)
	revisar(await hasta(func(): return m.red.es_cliente() and not m.red._fotos.is_empty(), 9.0), "se conecta")
	if fallas:
		return
	m.jugador.set_physics_process(false)
	revisar(await hasta(func(): return m.sorpresa.cual == Sorpresa.C.APURADOS, 3.0), "se entera de la ronda sorpresa que ya estaba")
	revisar(await hasta(func(): return not m.sorpresa._caen.is_empty(), 6.0), "ve caer la vaca")
	var yo := m.local
	revisar(await hasta(func(): return m.robot() != null and yo.auto == m.robot(), 9.0), "maneja el robot")
	revisar(m.sorpresa.cual == Sorpresa.C.NADA, "y la sorpresa ya no está")
	var g := m.robot()
	var antes := g.global_position
	yo.mover = Vector2(0, 1)
	var salto := 0.0
	var previa := antes
	var mano: Vector3 = g.partes.mano_d.position
	var pie: Vector3 = g.j.pie_d.position
	var mueve := 0.0
	for k in 150:
		await physics_frame
		salto = maxf(salto, g.global_position.distance_to(previa))
		previa = g.global_position
		mueve = maxf(mueve, g.j.pie_d.position.distance_to(pie))
	yo.mover = Vector2.ZERO
	revisar(g.global_position.distance_to(antes) > 5.0 and salto < 1.0 and mueve > 1.0 and mano.is_finite(), "camina sin tirones y mueve las piernas (%.1f m, paso máximo %.2f)" % [g.global_position.distance_to(antes), salto])
	await espera(2.5)
	yo.punto_mira = g.global_transform * Vector3(4, 0, -20)
	yo.atacar = true
	revisar(await hasta(func(): return g.accion == Gigante.A.PUNO, 5.0), "se ve su puñetazo")
	yo.atacar = false
	revisar(await hasta(func(): return m.robot() and m.robot().conductor == null and yo.con_mochila(), 9.0), "se baja al cambiar la ronda")
	g = m.robot()
	yo.freno = true
	yo.atacar = true
	yo.punto_mira = g.global_position + Vector3.UP * 20
	revisar(await hasta(func(): return yo.global_position.y > 5.0 and yo.visible and yo.balas[yo.arma] < Armas.LISTA[yo.arma].cargador, 6.0), "vuela con la mochila y dispara")
	yo.soltar_ordenes()
	revisar(await hasta(func(): return g.accion == Gigante.A.CAIDO and g.rotas.size() == 2 and g._cae > 0.9, 6.0), "se lo ve caer de rodillas")
	revisar(await hasta(func(): return not g.sano() and m.terminada, 8.0), "y hacerse chatarra")
	await espera(0.5)
	revisar(m.hud._premios.visible, "con los premios")
