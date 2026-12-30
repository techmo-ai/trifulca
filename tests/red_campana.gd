extends SceneTree
# Campaña en línea, en una sola PC: un servidor que juega y un cliente sin ventana.
#   godot --headless --path . -s tests/red_campana.gd
const PUERTO := 7793
var m: Partida
var c: Campana
var fallas := 0
var cliente := false

func revisar(ok: bool, que: String) -> void:
	print("%s  [%s] %s" % ["OK   " if ok else "FALLA", "cliente" if cliente else "servidor", que])
	if not ok:
		fallas += 1

func hasta(cond: Callable, limite := 8.0) -> bool:
	while limite > 0.0 and not cond.call():
		await create_timer(0.05).timeout
		limite -= 0.05
	return cond.call()

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	c = m.campana
	c.hechas = 0
	m.jugador.set_physics_process(false)
	cliente = "--cliente" in OS.get_cmdline_user_args()
	if cliente:
		await _cliente()
	else:
		await _servidor()
	quit(mini(fallas, 100))

func _servidor() -> void:
	m.poner_mapa(0)
	revisar(m.red.crear("Dueño", false, PUERTO) == "", "abre el puerto")
	m.hud.cerrar_panel()
	var pid := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/red_campana.gd", "--", "--cliente"])
	revisar(await hasta(func(): return m.red._lugar_de.size() == 1, 12.0), "entra un cliente")
	if m.red._lugar_de.is_empty():
		return
	var id: int = m.red._lugar_de.keys()[0]
	revisar(c.empezar(0) == "" and m.red._lugar_de[id] < 3, "los dos quedan en el equipo")
	revisar(c.personas() == 2, "cuenta dos personas")
	var amigo := m.peleadores[m.red._lugar_de[id]]
	revisar(await hasta(func(): return not c.en_cine, 6.0), "el cliente puede saltear la escena")
	c.mision.queue_free()
	c.mision = null
	c.cambiar("objetivo", "Prueba")
	var j := c.poner("MAGO", Vector3(6, 0.1, 40))
	c.cambiar("jefes", [[m.peleadores.find(j), j.vida_max]])
	c.abrir("entrada")
	m.pausar_bots(true)
	j.vida = 500
	m.peleadores[0].aparecer(Vector3(0, 0.1, 50))
	m.peleadores[2].aparecer(Vector3(0, 0.1, 44))
	amigo.aparecer(Vector3(12, 0.1, 50))
	c.estado.premios = ["gancho"]
	c._mandar()
	revisar(await hasta(func(): return amigo.global_position.x > 20.0, 9.0), "el cliente usa el gancho")
	amigo.proteccion = 0.0
	amigo.danar(999, Vector3.ZERO, null, "bala")
	await create_timer(1.6).timeout
	amigo.global_position = m.peleadores[0].global_position + Vector3(1, 0, 0)
	revisar(await hasta(func(): return amigo.vivo(), 8.0), "lo levantan")
	await create_timer(1.0).timeout
	c.retirar(j)
	c.ganar()
	await create_timer(1.0).timeout
	c._t_fin = 0.0
	c.salir()
	await hasta(func(): return not OS.is_process_running(pid), 12.0)
	revisar(OS.get_process_exit_code(pid) == 0, "el cliente terminó sin fallas")

func _cliente() -> void:
	m.red.unirse("127.0.0.1", "Ana", PUERTO)
	revisar(await hasta(func(): return m.red.es_cliente() and m.numero_mapa == Campana.DESDE, 14.0), "entra y pasa al mapa de la misión")
	revisar(await hasta(func(): return c.en_cine and not c._plano.is_empty(), 4.0), "ve la escena")
	revisar(c.empezar(0) != "", "el cliente no puede elegir la misión")
	for k in 60: # saltea escena por escena
		if not c.en_cine:
			break
		c.pedir_salto()
		await create_timer(0.08).timeout
	revisar(await hasta(func(): return c.estado.objetivo == "Prueba" and c.estado.jefes.size() == 1), "recibe el objetivo y el jefe")
	if c.estado.jefes.is_empty():
		return
	var j := m.peleadores[c.estado.jefes[0][0]]
	revisar(await hasta(func(): return j.activo and j.estilo == "MAGO" and j.vida == 500 and j.escala > 1.2), "ve al jefe con su tamaño y su vida")
	revisar(not m.mapa.portones.entrada.visible, "ve la puerta abierta")
	revisar(await hasta(func(): return c.tiene("gancho") and m.local.global_position.distance_to(Vector3(12, 0, 50)) < 1.0), "recibe el premio y su lugar")
	await create_timer(0.4).timeout
	m.local.giro = -PI * 0.5
	m.local.punto_mira = m.local.pecho() + Vector3(20, 4, 0)
	m.local.inclinacion = 0.2
	m.local.pide_gancho = true
	revisar(await hasta(func(): return m.local.global_position.x > 20.0, 4.0), "el gancho lo lleva")
	revisar(await hasta(func(): return not m.local.vivo(), 6.0) and await hasta(func(): return m.local.vivo(), 9.0), "cae y lo levantan")
	revisar(await hasta(func(): return not c.activa and m.numero_mapa == 0, 8.0) and c.hechas == 1, "al ganar también le queda a él, y vuelve la partida común")
	m.red.salir()
