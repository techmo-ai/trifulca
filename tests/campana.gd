extends SceneTree
# Campaña: reglas (caer, levantar, repetir, ganar, salir) y cada misión jugada entera por bots.
#   godot --headless --fixed-fps 60 --path . -s tests/campana.gd   (-- --mision=N para una sola, -- --reglas para las reglas)
var m: Partida
var c: Campana
var fallas := 0

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	if not ok:
		fallas += 1

func cuadros(n: int) -> void:
	for i in n:
		await physics_frame

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	c = m.campana
	var hechas := c.hechas # se deja como estaba
	var guardada := c.guardada.duplicate()
	var dificultad := c.dificultad
	c.poner_dificultad(1)
	m.hud.cerrar_panel()
	m.jugador.set_physics_process(false)
	m.sonidos.veces.clear()
	seed(3)
	var cuales := range(Campana.MISIONES.size())
	var reglas := true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mision="):
			cuales = [int(a.trim_prefix("--mision="))]
			reglas = false
		if a == "--reglas":
			cuales = []
	if reglas:
		await _reglas()
		await _dificultades()
	for k: int in cuales:
		await _jugar(k)
	for s in (["gancho", "motosierra", "triunfo"] if reglas else ([] if cuales in [[3], [4]] else (["quejido"] if cuales == [6] else (["chillido"] if cuales == [8] else (["laser", "triunfo"] if cuales == [9] else ["aviso", "rugido"]))))):
		revisar(m.sonidos.veces.get(s, 0) > 0, "suena: %s" % s)
	c.hechas = hechas
	c.guardada = guardada
	c.dificultad = dificultad
	c._guardar()
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)

func _reglas() -> void:
	c.hechas = 0
	m.poner_equipos(false)
	m.poner_mapa(0)
	m.repartir()
	var antes := m.peleadores.filter(func(p): return p.activo).size()
	revisar(Campana.MISIONES.all(func(x): return c.tiene(x.premio)) and c.empezar(0) == "" and c.activa, "sin ganar nada ya está todo, y arranca la primera misión")
	await cuadros(5)
	var yo := m.peleadores[0]
	var a := m.peleadores[1]
	revisar(c.heroes().size() == 3 and yo.equipo == 1 and yo.aliado(a), "son tres del mismo equipo")
	revisar(c.en_cine and not m.jugador.camara.current, "empieza con una escena")
	yo.danar(50, Vector3.ZERO, null, "bala")
	revisar(yo.vida == 100, "en la escena nadie recibe daño")
	for i in 400:
		c.saltar = true
		await physics_frame
		if not c.en_cine:
			break
	revisar(not c.en_cine and m.jugador.camara.current, "Enter saltea la escena")
	# Se para el guion para probar lo demás con calma
	c.mision.queue_free()
	await cuadros(2)
	m.pausar_bots(true)
	for p in c.enemigos() + c.actores:
		c.retirar(p)
	c.actores.clear()
	yo.proteccion = 0.0
	yo.danar(999, Vector3.ZERO, null, "bala")
	revisar(not yo.vivo() and yo.slots[2] >= 0, "al caer no pierde el arma")
	yo.global_position = a.global_position + Vector3(1.2, 0, 0)
	m.peleadores[2].global_position = a.global_position + Vector3(9, 0, 0)
	await cuadros(330)
	revisar(yo.vivo() and yo.vida == 50, "un compañero al lado lo levanta")
	# Enemigos
	var f := c.poner("FORZUDO", yo.global_position + Vector3(0, 0, -6))
	m.pausar_bots(true)
	await cuadros(20)
	revisar(f.is_on_floor() and f.pecho().y - f.global_position.y > 1.45 and f.vida_max == 230, "el Forzudo es más grande y aguanta más")
	f.derribar(Vector3(0, 5, 5))
	f.imponer(Peleador.E.GOLPEADO, Vector3(5, 0, 0))
	revisar(f.estado == Peleador.E.NORMAL and not f.derribable(), "a los grandes no se los puede tirar")
	f.danar(9999, Vector3.ZERO, yo, "bala")
	f.danar(9999, Vector3.ZERO, yo, "bala")
	f.danar(9999, Vector3.ZERO, yo, "bala")
	await cuadros(200)
	revisar(not f.activo, "los enemigos caídos se van")
	# Armas que se ganan
	c.estado.premios = ["gancho"]
	yo.aparecer(Vector3(12, 0.1, 50))
	yo.giro = -PI * 0.5
	yo.inclinacion = 0.2
	await cuadros(5)
	yo.punto_mira = yo.pecho() + Vector3(20, 4, 0)
	var x := yo.global_position.x
	yo.pide_gancho = true
	await cuadros(70)
	revisar(yo.global_position.x > x + 7.0 and yo.estado == Peleador.E.NORMAL, "el gancho lo lleva a la pared (%.1f m)" % (yo.global_position.x - x))
	# T en la campaña: vuelve con el equipo, sin morir
	yo.aparecer(Vector3(12, 0.1, 50))
	var destino: Vector3 = c.aparicion(yo)
	yo.pide_morir = true
	await cuadros(3)
	revisar(yo.vivo() and yo.estado == Peleador.E.NORMAL and yo.global_position.distance_to(destino) < 4.0, "con T vuelve al inicio de la parte")
	yo.aparecer(Vector3(12, 0.1, 50))
	yo.giro = -PI * 0.5
	await cuadros(5)
	c.estado.premios = []
	x = yo.global_position.x
	yo.giro = PI * 0.5
	yo.pide_gancho = true
	await cuadros(40)
	revisar(absf(yo.global_position.x - x) < 1.0, "sin ganarlo, el gancho no anda")
	var g := c.poner("MATARIFE", Vector3(10, 0.1, 50))
	m.pausar_bots(true)
	yo.aparecer(Vector3(10, 0.1, 51.8))
	yo.giro = 0.0
	yo.recibir_arma(Armas.MOTOSIERRA, 0, 0, true)
	yo.ir_a_slot(1) if yo.has_method("ir_a_slot") else yo.set("slot", 1)
	yo.revisar_slot()
	await cuadros(25)
	yo.atacar = true
	await cuadros(90)
	yo.atacar = false
	revisar(g.vida < 60, "la motosierra corta mientras se aprieta (vida %d)" % g.vida)
	yo.recibir_arma(Armas.MOLOTOV, 1, 2, true)
	yo.slot = 3
	yo.revisar_slot()
	yo.giro = PI * 0.5
	yo.punto_mira = yo.pecho() + Vector3(-9, -0.5, 0)
	var zonas := m.rompibles.zonas.size()
	await cuadros(30)
	yo.atacar = true
	await cuadros(3)
	yo.atacar = false
	await cuadros(80)
	revisar(m.rompibles.zonas.size() > zonas, "la molotov deja fuego en el piso")
	# Minas: esperan en el piso y no le explotan al dueño
	yo.aparecer(Vector3(12, 0.1, 50))
	yo.recibir_arma(Armas.MINA, 1, 3, true)
	yo.slot = 3
	yo.revisar_slot()
	yo.giro = 0.0
	yo.punto_mira = yo.global_position + Vector3(0, 0, -5)
	await cuadros(60)
	yo.atacar = true
	await cuadros(3)
	yo.atacar = false
	await cuadros(150)
	var minas := m.misiles.lista.filter(func(x): return x.mina and x.quieta)
	revisar(minas.size() == 1, "la mina queda en el piso")
	if minas:
		yo.aparecer(minas[0].pos + Vector3(0.5, 0.1, 0))
		await cuadros(30)
		revisar(m.misiles.lista.size() == 1, "al dueño no le explota")
		yo.aparecer(Vector3(12, 0.1, 56))
		var pisa := c.poner("MIMO", minas[0].pos + Vector3(0.6, 0.1, 0))
		m.pausar_bots(true)
		await cuadros(20)
		revisar(m.misiles.lista.is_empty() and not pisa.vivo(), "explota cuando pasa un enemigo")
	# Impulsor y cañón de confeti
	for arma in [Armas.GRAVEDAD, Armas.CONFETI]:
		yo.aparecer(Vector3(0, 0.1, 58))
		var e := c.poner("MIMO", Vector3(0, 0.1, 53))
		m.pausar_bots(true)
		e.proteccion = 0.0
		yo.recibir_arma(arma, 4, 4, true)
		yo.slot = 3
		yo.revisar_slot()
		yo.giro = 0.0
		yo.punto_mira = Vector3(0, 1.2, 48)
		await cuadros(35)
		var vida_e := e.vida
		yo.atacar = true
		await cuadros(3)
		yo.atacar = false
		await cuadros(45)
		revisar(e.vida < vida_e and (e.global_position.z < 50.0 or arma == Armas.CONFETI), "%s pega (le quedan %d, terminó en z %.1f)" % [Armas.LISTA[arma].nombre, e.vida, e.global_position.z])
		c.retirar(e)
	# Los jefes aguantan más las armas que tiran sin parar
	var saca := {}
	for cual in [Armas.RIFLE, Armas.MINIGUN, Armas.LASER]:
		var j := c.poner("COLOSO", Vector3(0, 0.2, 44), Armas.PUNOS)
		await cuadros(2)
		j.proteccion = 0.0
		yo.arma = cual
		saca[cual] = 0
		for i in 100:
			saca[cual] += j._aguantar(8, yo, Peleador.M.BALA)
		c.retirar(j)
	revisar(saca[Armas.RIFLE] > saca[Armas.MINIGUN] * 1.4 and saca[Armas.RIFLE] > saca[Armas.LASER] * 1.5, "a un jefe la minigun y el láser le sacan bastante menos (%s)" % [saca])
	# Caen los tres: se repite la etapa
	var vieja := c.mision
	for h in c.heroes():
		h.proteccion = 0.0
		h.danar(999, Vector3.ZERO, null, "bala")
	await cuadros(230)
	revisar(c.mision != vieja and c.heroes().all(func(h): return h.vivo()) and c.enemigos().size() <= 8 and c.caidas == 1, "si caen todos, vuelven al último punto")
	c.mision.queue_free()
	c.mision = null
	c.ganar()
	revisar(c.hechas == 1 and c.guardada == [1, 0], "al ganar queda guardado")
	await cuadros(570)
	revisar(c.numero == 1 and m.numero_mapa == Campana.DESDE + 1 and "gancho" in c.estado.premios, "sigue la misión 2, con el premio")
	c.salir()
	await cuadros(5)
	revisar(not c.activa and m.numero_mapa == 0 and not m.con_equipos and m.peleadores.filter(func(p): return p.activo).size() == antes, "al salir vuelve la partida común")
	revisar(m.jugador.camara.current and not m.peleadores.any(func(p): return p.rol.has("vida")), "no quedan enemigos de la campaña")
	m.pausar_bots(true)

# La juegan bots; al de la persona se lo acerca a cada objetivo. Se le perdona caer.
# Dificultad propia, salidas fijas y avisadas, y curarse al cubrirse.
func _dificultades() -> void:
	c.empezar(0)
	c.mision.queue_free()
	c.mision = load("res://scripts/misiones/invitacion.gd").new() # sin arrancar: solo para largar una oleada
	c.mision.c = c
	c.mision.m = m
	c.add_child(c.mision)
	c.ver("fin_plano", [])
	c.cambiar("cine", false)
	for i in 3:
		m.peleadores[i].aparecer(Vector3(i * 1.5, 0.1, 47))
	var yo := m.peleadores[0]
	m.pausar_bots(true)
	var cuenta := []
	var vidas := []
	for d in 3:
		c.poner_dificultad(d)
		cuenta.append(c.cuantos(20))
		var j := c.poner("MAGO", Vector3(6, 0.1, 40))
		vidas.append(j.vida_max)
		c.retirar(j)
		await cuadros(2)
	revisar(cuenta[0] < cuenta[1] and cuenta[1] < cuenta[2] and vidas[0] < vidas[1] and vidas[1] < vidas[2], "más dificultad: más enemigos %s y jefes con más vida %s" % [cuenta, vidas])
	var g := ConfigFile.new()
	g.load("user://campana.cfg")
	revisar(int(g.get_value("campana", "dificultad", -1)) == 2, "la dificultad queda guardada")
	c.poner_dificultad(0)
	var puntos := [Vector3(-20, 0.1, 36), Vector3(20, 0.1, 36), Vector3(-20, 0.1, 56), Vector3(20, 0.1, 56)]
	c.mision.oleada([["MIMO", 8, Armas.PISTOLA]], puntos, 6)
	await cuadros(60)
	var bocas: Array = c.estado.bocas.duplicate()
	revisar(bocas.size() == 1 and bocas[0].z < 47.0 and c.enemigos().is_empty() and not c.bocas.avisa.is_empty(), "avisa por dónde salen antes de que salgan, y es adelante")
	var lejos := 0.0
	var salieron := 0
	var vistos := []
	for k in 60 * 40:
		await physics_frame
		for e in c.enemigos():
			if e.vivo() and not e in vistos:
				vistos.append(e)
				salieron += 1
				lejos = maxf(lejos, e.global_position.distance_to(bocas[0]))
			elif e.vivo():
				e.proteccion = 0.0
				if k % 200 == 199:
					e.danar(999, Vector3.ZERO, yo, "bala")
		vistos = vistos.filter(func(e): return e.vivo())
		if c.estado.bocas.is_empty():
			break
	revisar(salieron == c.cuantos(8) and lejos < 2.5, "salen todos por el mismo lugar (%d, a %.1f m)" % [salieron, lejos])
	var rueda := c.poner("ROBOT", Vector3(6, 0.1, 40))
	await cuadros(5)
	var pesado := c.poner("FORZUDO", Vector3(9, 0.1, 40))
	rueda.estado = Peleador.E.RODAR
	rueda.t_estado = 0.0
	var rodaba := not rueda.danar(1, Vector3.ZERO, null, "bala") and rueda.vivo() and pesado.vivo()
	await c.mision.limpiar()
	revisar(rodaba and c.enemigos().is_empty(), "al terminar una parte no queda nadie, ni el que estaba rodando ni el pesado")
	var basta := [false]
	c.mision.refuerzos([["MIMO", Armas.PISTOLA]], puntos, 6, 1.0, func(): return basta[0])
	await cuadros(60)
	var aviso := not c.bocas.avisa.is_empty()
	basta[0] = true
	await cuadros(60 * 6)
	revisar(aviso and c.enemigos().is_empty() and c.estado.bocas.is_empty(), "si la parte termina durante el aviso, los refuerzos ya no salen")
	yo.proteccion = 0.0
	yo.danar(60, Vector3.ZERO, null, "bala")
	var golpeado := yo.vida
	await cuadros(150)
	var pronto := yo.vida
	await cuadros(60 * 7)
	revisar(golpeado < 75 and pronto == golpeado and yo.vida == c.nivel().cura, "cubierto un rato se cura hasta %d (de %d a %d)" % [c.nivel().cura, golpeado, yo.vida])
	c.poner_dificultad(1)
	c.salir()
	await cuadros(5)

func _jugar(k: int) -> void:
	var nombre: String = Campana.MISIONES[k].nombre
	c.hechas = k
	c.empezar(k)
	var t := 0
	var veces := 0
	var etapas := {}
	var perdidos := {}
	while t < 60 * 420 and c._t_fin <= 0.0:
		await physics_frame
		t += 1
		c.saltar = c.en_cine
		etapas[c.etapa] = true
		veces = maxi(veces, c.caidas)
		m._bots[0].set_physics_process(true)
		if k == 3 and c.etapa > 0 and t % 120 == 0 and not c.en_cine and m.peleadores[0].vivo() and m.peleadores[0].auto == null and c.a_levantar(m.peleadores[0]) == null: # la de los vehículos
			for a in m.autos.slice(0, 2):
				if a.sano() and a.conductor == null:
					m.peleadores[0].global_position = a.global_position + Vector3(2.4, 0, 0)
					a.subir(m.peleadores[0])
					break
		if k in [7, 8] and c.etapa == k - 6 and not c.en_cine and m.peleadores[0].vivo(): # lanchas y huida en auto
			var yo := m.peleadores[0]
			var a := yo.auto
			if a == null and t % 120 == 0 and not c.estado.objetivo.begins_with("Suban al"):
				for v in m.autos.slice(0, 2):
					if v.sano() and v.conductor == null:
						yo.global_position = v.global_position + Vector3(2.4, 0.5, 0)
						v.subir(yo)
						break
			elif a and k == 8:
				m._bots[0].set_physics_process(false)
				yo.soltar_ordenes()
				for w: Vector3 in m.mapa.circuito + [Vector3(0, 0, -698)]:
					if w.z < a.global_position.z - 9.0:
						m._bots[0].chofer._seguir(a, w, 1.0, 1 / 60.0)
						break
		if t % 60 == 0:
			for p in m.peleadores:
				var q := p.global_position
				if p.activo and (q.y < -8.0 or not m.mapa.zona.grow(4.0).has_point(Vector2(q.x, q.z))):
					perdidos[p.nombre] = q
			for h in c.heroes(): # esto prueba el guion, no la dificultad
				if h.vivo():
					h.vida = mini(100, h.vida + 6)
		if t % 90 == 0 and c.estado.meta != Vector3.INF and m.peleadores[0].vivo() and not c.en_cine and not (k == 8 and c.etapa == 2):
			if m.peleadores[0].auto:
				m.peleadores[0].auto.bajar(m.peleadores[0])
			m.peleadores[0].global_position = c.estado.meta + Vector3(0.8, 0.2, 0.8)
	revisar(c._t_fin > 0.0, "%s: se termina (%d s, hasta %d repeticiones, etapa %d, quedan %d)" % [nombre, t / 60, veces, c.etapa, c.estado.quedan])
	revisar(perdidos.is_empty(), "%s: nadie se cae del mapa %s" % [nombre, str(perdidos) if perdidos else ""])
	c.salir()
