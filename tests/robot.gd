extends SceneTree
# Todos contra el robot gigante. godot --headless --fixed-fps 60 --path . -s tests/robot.gd
var fallas := 0
var m: Partida

func revisar(bien: bool, que: String) -> void:
	print(("OK     " if bien else "FALLA  ") + que)
	fallas += int(not bien)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

# La mochila sin nafta: aparece puesta, vuela sin límite, dispara volando y el robot igual lo alcanza.
func _mochila(yo: Peleador) -> void:
	m.robot_persona = false
	m.mapa.mochila_libre = true
	m.reiniciar()
	m.pausar_bots(true)
	for p in m.peleadores:
		p.soltar_ordenes()
	var g := m.robot()
	g.set_physics_process(false)
	g.reponer()
	g.global_position = Vector3(24, 0, 24)
	g.basis = Basis()
	g.rumbo = 0.0
	g._posar(1.0)
	revisar(yo.con_mochila() and m.peleadores[1].auto == null, "las personas aparecen con la mochila puesta")
	yo.proteccion = 999.0
	var c := yo.auto as Cohete
	c.global_position = Vector3(24, 3, -24)
	yo.giro = PI
	yo.inclinacion = 0.0
	yo.freno = true
	await pasos(180)
	yo.freno = false
	await pasos(30)
	var alto := c.global_position.y
	revisar(alto > 36.0, "sube hasta la altura del robot (%.0f m)" % alto)
	await pasos(60 * 45)
	revisar(yo.auto == c and c.nafta == 1.0 and absf(c.global_position.y - alto) < 0.5, "a los 45 segundos sigue en el aire, quieta y sin gastar nafta")
	yo.freno = true
	await pasos(300)
	yo.freno = false
	revisar(c.global_position.y > 60.0 and c.global_position.y <= 75.1, "llega por arriba de la cabeza, con techo (%.0f m)" % c.global_position.y)
	c.global_position = Vector3(24, 24, -24)
	yo.elegir_slot(2)
	yo.llenar_balas()
	g.dureza = 1.0
	var q: Vector3 = g.partes.torso.centro()
	var vida := g.vida
	var balas := yo.balas[yo.arma]
	var desde := c.global_position
	yo.mover = Vector2(1, 0)
	for k in 90:
		yo.punto_mira = q
		yo.atacar = k % 16 < 4
		await physics_frame
	yo.atacar = false
	yo.mover = Vector2.ZERO
	revisar(yo.balas[yo.arma] < balas and g.vida < vida and c.global_position.distance_to(desde) > 8.0 and yo.auto == c, "dispara mientras vuela, y le pega (%d de daño, %.0f m)" % [vida - g.vida, c.global_position.distance_to(desde)])
	yo.recibir_arma(Armas.BAZOOCA, 1, 2, true)
	yo.elegir_slot(3)
	yo.espera_ataque = 0.0
	vida = g.vida
	yo.punto_mira = q
	yo.atacar = true
	await pasos(4)
	yo.atacar = false
	await pasos(120)
	revisar(g.vida < vida and yo.auto == c, "con la bazooca también (%d)" % (vida - g.vida))
	yo.mover = Vector2(0, 1)
	yo.giro = 0.0
	yo.correr = true
	await pasos(40)
	revisar(c.rapidez > 40.0, "con Shift va a fondo (%.0f m/s)" % c.rapidez)
	yo.correr = false
	yo.mover = Vector2.ZERO
	await pasos(30)
	yo.pide_auto = true
	await pasos(3)
	revisar(yo.auto == null and yo.paracaidas, "E se la saca en el aire, con paracaídas")
	yo.pide_auto = true
	await pasos(3)
	revisar(yo.con_mochila() and not yo.paracaidas, "y E se la vuelve a poner, donde sea")
	# Volar no lo hace intocable
	for caso in [[Gigante.A.LASER, Vector3(24, 30, -16), 3.4], [Gigante.A.MANOTAZO, Vector3(24, 20, 2), 1.6]]:
		g.reponer()
		g.global_position = Vector3(24, 0, 24)
		g._descanso = 0.0
		g.esperas = {}
		yo.auto.global_position = caso[1]
		yo.auto.velocity = Vector3.ZERO
		await pasos(2)
		yo.proteccion = 0.0
		yo.vida = 100
		g.atacar(caso[0], caso[1])
		for k in int(caso[2] * 60):
			g._physics_process(1.0 / 60.0)
			await physics_frame
		revisar(yo.vida < 100, "%s alcanza al que se queda quieto volando (%d de vida)" % [Gigante.A.keys()[caso[0]], yo.vida])
		yo.aparecer(Vector3(24, 0.2, -40))
	g.set_physics_process(true)

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.risas = 0.0
	m.cantidad_bots = 5
	m.robot_persona = false
	m.elegir_mapa(Mapa.ROBOT)
	m.mapa.mochila_libre = false # primero a pie; volando, en _mochila
	m.jugar()
	m.pausar_bots(true)
	m.jugador.set_physics_process(false)
	m.objetos._t_caja = 9999.0
	var g := m.robot()
	var yo := m.peleadores[0]
	var otro := m.peleadores[1]
	yo.soltar_ordenes()
	revisar(g != null and g.lugar_para(yo) == 0 and not g.cerca(yo), "está el robot, y nadie se sube caminando")
	revisar(yo.aliado(otro), "las personas y los bots son todos compañeros")
	# Más alto que lo más alto de la Ciudad de verdad
	var alto := 0.0
	for c: ParteGigante in g.partes.values():
		alto = maxf(alto, (c.global_transform * Vector3(0, c.tam.y * 0.5, 0)).y)
	revisar(alto > 49.5, "mide más que la torre más alta de la Ciudad con su antena (%.0f m contra 49)" % alto)
	# Camina por las calles, sin meterse en los edificios
	var desde := g.global_position
	var fuera := 0
	var pisadas := 0
	yo.aparecer(Vector3(24, 0.2, 60))
	for p in m.peleadores: # los demás, pegados: si no, va por el que tiene más cerca
		p.global_position = Vector3(24, 0.2, 60 + p.get_index() * 0.3)
	for k in 60 * 40:
		yo.proteccion = 9.0
		g._descanso = 5.0 # que no ataque
		await physics_frame
		var e := g._en_esquina(g.global_position)
		fuera += int(absf(g.global_position.x - e.x) > 1.3 and absf(g.global_position.z - e.z) > 1.3)
	revisar(g.global_position.distance_to(desde) > 40.0 and fuera == 0, "camina solo hacia la gente y por el medio de las calles (%.0f m)" % g.global_position.distance_to(desde))
	revisar(Vector2(g.global_position.x - 24, g.global_position.z - 60).length() < 60.0, "llegó cerca")
	# Cada ataque lastima al que está ahí, y no al que se corre
	g.set_physics_process(false)
	g.reponer()
	g.global_position = Vector3(24, 0, 24)
	g.basis = Basis()
	g.rumbo = 0.0
	g.rapidez = 0.0
	g._posar(1.0)
	for q in [[Gigante.A.PISOTON, Vector3(27, 0.2, 14), 1.4], [Gigante.A.PUNO, Vector3(27, 0.2, 4), 1.4], [Gigante.A.MANOTAZO, Vector3(-36, 12.3, 6), 1.6], [Gigante.A.LASER, Vector3(24, 0.2, -16), 3.4], [Gigante.A.TOSTADAS, Vector3(20, 0.2, -20), 4.0]]:
		for corre in [false, true]:
			for p in m.peleadores:
				p.aparecer(Vector3(-72, 0.2, 72 - p.get_index() * 0.5))
			yo.aparecer(q[1])
			yo.proteccion = 0.0
			yo.chaleco = 0
			g.accion = Gigante.A.NADA
			g.global_position.x = -24.0 if q[0] == Gigante.A.MANOTAZO else 24.0 # ese es para los techos
			g._descanso = 0.0
			g.esperas = {}
			g.atacar(q[0], q[1])
			var antes := yo.vida
			for k in int(q[2] * 60):
				if corre and k == 30:
					yo.aparecer(Vector3(-24, 0.2, -72))
					yo.proteccion = 0.0
				g._physics_process(1.0 / 60.0)
				await physics_frame
			revisar((yo.vida < antes) == not corre, "%s: %s (%d de vida)" % [Gigante.A.keys()[q[0]], "el que se corre se salva" if corre else "pega", yo.vida])
	# La coraza casi no sufre; las rodillas sí, y con las dos rotas se cae y se abre
	g.accion = Gigante.A.NADA
	g.dureza = 1.0
	g.vida = g.VIDA_MAX
	g.herir(g.partes.torso, 100, yo)
	revisar(g.vida >= g.VIDA_MAX - 13, "tirarle a la coraza casi no sirve")
	yo.aparecer(Vector3(24, 0.2, -10))
	yo.aparecer(Vector3(24, 0.2, -4))
	await pasos(10)
	var q := g.partes.rodilla_d.centro() as Vector3
	yo.giro = atan2(yo.global_position.x - q.x, yo.global_position.z - q.z)
	yo.punto_mira = q
	yo.dar_arma(Armas.RIFLE) if yo.has_method("dar_arma") else null
	var antes := g.partes.rodilla_d.vida as int
	yo.elegir_slot(2)
	for k in 60:
		yo.atacar = k % 20 < 4
		await physics_frame
	yo.atacar = false
	revisar(g.partes.rodilla_d.vida < antes, "una bala de verdad le pega a la rodilla (%d a %d)" % [antes, g.partes.rodilla_d.vida])

	antes = g.partes.rodilla_i.vida + g.partes.rodilla_d.vida # están juntas: le toca a la más cercana
	m.explotar(g.partes.rodilla_i.centro() + Vector3(0, 0, -5), 6.0, 100, yo)
	revisar(g.partes.rodilla_i.vida + g.partes.rodilla_d.vida < antes, "y una explosión también")
	for l in ["rodilla_i", "rodilla_d"]:
		g.herir(g.partes[l], 2000, yo)
	revisar(g.accion == Gigante.A.CAIDO and g.rotas.size() == 2, "con las dos rodillas rotas se cae")
	for k in 120:
		g._physics_process(1.0 / 60.0)
	antes = g.vida
	g.herir(g.partes.nucleo, 100, yo)
	revisar(g.abierto() and antes - g.vida >= 250, "caído se le abre el pecho y le entra mucho más (%d)" % (antes - g.vida))
	revisar(yo.bajas > 0, "el daño suma puntos (%d)" % yo.bajas)
	for k in 60 * 13:
		g._physics_process(1.0 / 60.0)
	revisar(g.accion != Gigante.A.CAIDO and g.rotas.is_empty() and g._cae < 0.05, "se levanta con las rodillas arregladas")
	g.herir(g.partes.nucleo, 999999, yo)
	revisar(not g.sano() and m.terminada and m.hud._premios.visible, "al quedar sin vida se rompe y termina la ronda")
	g.set_physics_process(true)
	await pasos(60 * 12)
	revisar(not m.terminada and m.robot().sano() and m.numero_mapa == Mapa.ROBOT and yo.bajas < 5, "arranca otra ronda con el robot entero")
	# Lo maneja una persona
	m.robot_persona = true
	m.reiniciar()
	g = m.robot()
	revisar(g.conductor == yo and yo.adentro() and not yo.aliado(otro) and m.hud._robot.visible, "por turnos lo maneja una persona, y es rival de los demás")
	yo.mover = Vector2(0, 1)
	desde = g.global_position
	await pasos(240)
	revisar(g.global_position.distance_to(desde) > 15.0 and yo.global_position.distance_to(g.global_position) < 1.0, "camina con W (%.0f m)" % g.global_position.distance_to(desde))
	yo.mover = Vector2.ZERO
	yo.pide_auto = true
	await pasos(3)
	yo.pide_morir = true
	await pasos(3)
	revisar(g.conductor == yo, "con E o T no se baja en el medio")
	g._descanso = 0.0
	yo.punto_mira = g.global_transform * Vector3(4, 0, -20)
	yo.atacar = true
	await pasos(3)
	yo.atacar = false
	revisar(g.accion == Gigante.A.PUNO, "clic: puñetazo")
	await pasos(300)
	yo.freno = true
	await pasos(3)
	yo.freno = false
	revisar(g.accion == Gigante.A.PISOTON, "espacio: pisotón")
	# El tiempo se acaba: gana el robot
	m.tiempo = 0.01
	await pasos(5)
	revisar(m.terminada, "si se acaba el tiempo gana el robot")
	# Los bots solos, a ver cuánto le sacan en un minuto
	m.robot_persona = false
	m.reiniciar()
	m.pausar_bots(false)
	yo.aparecer(Vector3(-72, 0.2, 72))
	yo.muertes = 0
	await pasos(60 * 60)
	g = m.robot()
	var muertos := 0
	for p in m.peleadores:
		muertos += p.muertes
	revisar(g.vida < g.VIDA_MAX * 0.97, "los bots le pegan: en un minuto queda en %d%%, y él bajó a %d" % [g.vida * 100 / g.VIDA_MAX, muertos])
	revisar(muertos > 0, "y él a ellos")
	await _mochila(yo)
	# Volver a la partida común
	m.elegir_mapa(1)
	await pasos(5)
	revisar(m.robot() == null and not yo.aliado(otro) or m.con_equipos, "al cambiar de mapa vuelve lo de siempre")
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)
