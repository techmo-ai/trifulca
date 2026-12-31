extends SceneTree
# Campaña en línea, en una sola PC: un servidor que juega y un cliente sin ventana.
#   godot --headless --path . -s tests/red_campana.gd
const PUERTO := 7793
var m: Partida
var c: Campana
var fallas := 0
var cliente := false
var completo := false # el cliente llegó al final de sus pruebas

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
	c.dificultad = 1
	m.jugador.set_physics_process(false)
	cliente = "--cliente" in OS.get_cmdline_user_args()
	if cliente:
		await _cliente()
		revisar(completo, "hizo todas las pruebas")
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
	c.poner_dificultad(2)
	c.cambiar("bocas", [Vector3(-20, 0.1, 36)])
	j.vida_max = c.vida_de(j)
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
	await _otras(id)
	c.ganar()
	await create_timer(1.0).timeout
	c._t_fin = 0.0
	c.salir()
	await hasta(func(): return not OS.is_process_running(pid), 12.0)
	revisar(OS.get_process_exit_code(pid) == 0, "el cliente terminó sin fallas")

# Misiones 4 y 5: máquinas, vehículo jefe y guardias, vistos desde la otra PC.
func _otras(id: int) -> void:
	c.empezar(3)
	c.mision.queue_free()
	c.mision = null
	c.ver("fin_plano", [])
	c.cambiar("cine", false)
	var amigo := m.peleadores[m.red._lugar_de[id]]
	amigo.aparecer(Vector3(-9, 0.1, 55))
	var k := m.autos[9] as Camion
	k.arrancar()
	k.en_marcha = false
	c.maquinas[0].danar(int(200.8 * c.nivel().jefe), null)
	c.destapar([4])
	var b := m.autos[0]
	b.reponer()
	b.global_position = k.global_transform * Vector3(0, 0.3, 24)
	await create_timer(0.6).timeout
	b.subir(amigo)
	var vida := c.maquinas[4].vida
	revisar(await hasta(func(): return c.maquinas[4].vida < vida, 9.0), "el cliente maneja el buggy y le tira al motor")
	await create_timer(3.0).timeout
	c.empezar(4)
	c.mision.queue_free()
	c.mision = null
	c.ver("fin_plano", [])
	c.cambiar("cine", false)
	m.peleadores[0].aparecer(Vector3(0, 0.1, 56))
	amigo.aparecer(Vector3(4, 0.1, 56))
	var g := c.poner("GUARDIA", Vector3(0, 0.1, 45), Armas.SUBFUSIL)
	g.set_meta("ronda", [g.global_position])
	g.giro = 0.0
	m.pausar_bots(true)
	c.cambiar("sigilo", true)
	await create_timer(2.5).timeout
	c.vieron(g)
	await create_timer(3.6).timeout
	revisar(c.estado.alarma, "suena la alarma")
	await create_timer(0.6).timeout
	c.empezar(7)
	c.mision.queue_free()
	c.mision = null
	c.ver("fin_plano", [])
	c.cambiar("cine", false)
	c.estado.premios = ["mochila", "mina"]
	c._mandar()
	m.peleadores[0].aparecer(Vector3(-3, 1.3, 98))
	amigo.aparecer(Vector3(3, 1.3, 98))
	var h := m.autos[7] as Nave
	h.salir(Vector3(0, 12, 60))
	h.tranquila = true
	h.quieta = Vector3(0, 12, 60)
	await create_timer(2.0).timeout
	m.misiles.lanzar(m.peleadores[0], Vector3(0, 2.0, 96), Vector3(0, -0.2, -1), true, false, true)
	await create_timer(3.0).timeout
	c.empezar(8)
	c.mision.queue_free()
	c.mision = null
	c.ver("fin_plano", [])
	c.cambiar("cine", false)
	m.peleadores[0].aparecer(Vector3(-3, 0.1, -14))
	amigo.aparecer(Vector3(0, 0.1, -19))
	await create_timer(1.0).timeout
	m.autos[4].subir(amigo)
	var antes := m.autos[4].global_position
	revisar(await hasta(func(): return m.autos[4].global_position.distance_to(antes) > 6.0, 8.0), "el cliente anda en dinosaurio")
	await create_timer(0.6).timeout
	c.empezar(9)
	c.mision.queue_free()
	c.mision = null
	c.ver("fin_plano", [])
	c.cambiar("cine", false)
	m.peleadores[0].aparecer(Vector3(-6, 0.1, 62))
	amigo.aparecer(Vector3(0, 0.1, 62))
	var n := m.autos[5] as Nave
	n.salir(Vector3(0, 24, 20))
	n.tranquila = true
	n.quieta = Vector3(0, 21, 20)
	var v := c.poner("VISITANTE", Vector3(0, 0.1, 57), Armas.LASER)
	m.pausar_bots(true)
	v.proteccion = 0.0
	amigo.recibir_arma(Armas.GRAVEDAD, 6, 6, true)
	revisar(await hasta(func(): return v.global_position.z < 52.0, 9.0), "el cliente manda a volar a un enemigo")
	await create_timer(1.0).timeout
	amigo.aparecer(Vector3(0, 0.1, 62))
	var mochila := m.autos[6] as Cohete
	mochila.subir(amigo)
	var top := [0.0, 0.0]
	revisar(await hasta(func():
		top[0] = maxf(top[0], amigo.global_position.y)
		top[1] = maxf(top[1], mochila.rapidez)
		return top[0] > 8.0 and top[1] > 25.0, 9.0), "el cliente vuela con la mochila (%.1f m, %.1f m/s)" % top)
	await create_timer(0.8).timeout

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
	revisar(await hasta(func(): return c.estado.nivel == 2 and c.bocas._todas[0].visible and c.bocas._todas[0].position.is_equal_approx(Vector3(-20, 0.1, 36))), "ve la dificultad y por dónde salen los enemigos")
	c.poner_dificultad(0)
	revisar(c.estado.nivel == 2 and c.dificultad == 1, "el cliente no puede cambiar la dificultad")
	revisar(await hasta(func(): return c.tiene("gancho") and m.local.global_position.distance_to(Vector3(12, 0, 50)) < 1.0), "recibe el premio y su lugar")
	await create_timer(0.4).timeout
	m.local.giro = -PI * 0.5
	m.local.punto_mira = m.local.pecho() + Vector3(20, 4, 0)
	m.local.inclinacion = 0.2
	m.local.pide_gancho = true
	revisar(await hasta(func(): return m.local.global_position.x > 20.0, 4.0), "el gancho lo lleva")
	revisar(await hasta(func(): return not m.local.vivo(), 6.0) and await hasta(func(): return m.local.vivo(), 9.0), "cae y lo levantan")
	revisar(await hasta(func(): return m.numero_mapa == Campana.DESDE + 3 and c.maquinas.size() == 5, 8.0), "pasa a la misión de la ruta, con las partes del camión")
	revisar(await hasta(func(): return c.maquinas[0].vida == 100 and not c.maquinas[4].tapada), "ve cuánta vida le queda a cada parte")
	revisar(await hasta(func(): return m.local.artilla()), "queda al volante del buggy")
	await create_timer(0.5).timeout
	var motor := c.maquinas[4].vida
	for i in 60:
		m.local.punto_mira = c.maquinas[4].centro()
		m.local.atacar = true
		await create_timer(0.03).timeout
	m.local.atacar = false
	revisar(await hasta(func(): return c.maquinas[4].vida < motor, 3.0), "le tira al motor manejando, y ve que le baja la vida")
	revisar(await hasta(func(): return m.numero_mapa == Campana.DESDE + 4 and c.estado.sigilo and c.conos.visible, 8.0), "en la misión de sigilo ve lo que miran los guardias")
	revisar(await hasta(func(): return c.enemigos().any(func(p): return c.alertado(p)), 6.0) and await hasta(func(): return c.estado.alarma, 6.0), "ve al guardia alertado y la alarma")
	revisar(await hasta(func(): return m.numero_mapa == Campana.DESDE + 7 and c.maquinas.size() == 6, 9.0), "pasa a la misión del mar")
	revisar(await hasta(func(): return m.autos[7].visible and m.autos[7].global_position.distance_to(Vector3(0, 12, 60)) < 6.0, 6.0), "ve volar al helicóptero jefe")
	revisar(await hasta(func(): return c.tiene("mochila") and m.local.global_position.distance_to(Vector3(3, 1.3, 98)) < 1.5, 4.0), "recibe la mochila")
	revisar(await hasta(func(): return m.misiles._minas.any(func(x): return x.visible), 5.0), "ve la mina en el piso")
	revisar(await hasta(func(): return m.numero_mapa == Campana.DESDE + 8 and m.local.auto is Dino, 9.0), "se sube al dinosaurio")
	var sale := m.local.global_position
	m.local.mover = Vector2(0, 1)
	revisar(await hasta(func(): return m.local.auto and absf(m.local.auto.rapidez) > 5.0 and m.local.global_position.distance_to(sale) > 12.0, 7.0), "y lo hace correr")
	m.local.mover = Vector2.ZERO
	revisar(await hasta(func(): return m.numero_mapa == Campana.DESDE + 9 and c.maquinas.size() == 8, 9.0), "pasa a la misión del observatorio")
	revisar(await hasta(func(): return m.autos[5].visible and m.autos[5].global_position.distance_to(Vector3(0, 21, 20)) < 6.0, 6.0), "ve la nave grande")
	revisar(await hasta(func(): return m.local.slots.has(Armas.GRAVEDAD), 5.0), "recibe el impulsor")
	m.local.slot = 3
	m.local.revisar_slot()
	await create_timer(0.8).timeout
	m.local.giro = 0.0
	m.local.inclinacion = 0.0
	m.local.punto_mira = Vector3(0, 1.2, 50)
	m.local.atacar = true
	await create_timer(0.1).timeout
	m.local.atacar = false
	var ene := c.enemigos()
	revisar(ene.size() == 1 and await hasta(func(): return ene[0].global_position.z < 52.5, 4.0), "y ve volar al que empujó")
	revisar(await hasta(func(): return m.local.auto is Cohete, 5.0), "se pone la mochila cohete")
	var piso := m.local.global_position.y
	m.local.inclinacion = 0.5
	m.local.giro = PI
	m.local.mover = Vector2(0, 1)
	revisar(await hasta(func(): return m.local.global_position.y > piso + 8.0 and m.local.visible and m.local.auto.nafta < 0.97, 5.0), "vuela hacia donde mira, y ve la nafta que le queda")
	m.local.mover = Vector2.ZERO
	revisar(await hasta(func(): return not c.activa and m.numero_mapa == 0, 8.0) and c.hechas == 10, "al ganar también le queda a él, y vuelve la partida común")
	m.red.salir()
	completo = true
