extends SceneTree
# Prueba del online en una sola PC: abre un servidor y dos clientes sin ventana.
#   godot --headless --path . -s tests/red.gd
# Va en tiempo real (sin --fixed-fps). Con --puerto-cliente=N los clientes usan otro puerto.
const PUERTO := 7791
var m: Partida
var fallas := 0
var quien := "servidor"

func revisar(ok: bool, que: String) -> void:
	print("%s  [%s] %s" % ["OK   " if ok else "FALLA", quien, que])
	if not ok:
		fallas += 1

func espera(s: float) -> void:
	await create_timer(s).timeout

func opcion(nombre: String, defecto: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % nombre):
			return a.get_slice("=", 1)
	return defecto

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	m.campana.hechas = 0 # sin premios: que no dependa de lo que se jugó en esta PC
	m.elegir_mapa(0)
	await physics_frame
	quien = opcion("cliente", "servidor")
	if quien == "servidor":
		await _servidor()
	else:
		await _cliente()
	quit(mini(fallas, 100))

func _servidor() -> void:
	revisar(m.red.crear("", true, PUERTO) == "", "abre el puerto")
	m.pausar_bots(true)
	for b in m.find_children("*", "", false, false):
		if b is Bot:
			b.process_mode = Node.PROCESS_MODE_DISABLED
	var puerto := opcion("puerto-cliente", str(PUERTO))
	var procesos: Array[int] = []
	for n in ["Ana", "Beto"]:
		procesos.append(OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/red.gd", "--", "--cliente=" + n, "--puerto-cliente=" + puerto]))
	var limite := 10.0
	while m.red._lugar_de.size() < 2 and limite > 0.0:
		await espera(0.1)
		limite -= 0.1
	revisar(m.red._lugar_de.size() == 2, "entran dos clientes")
	var ana: Peleador
	var beto: Peleador
	for p in m.peleadores:
		if p.nombre == "Ana": ana = p
		if p.nombre == "Beto": beto = p
	if ana == null or beto == null:
		return
	ana.aparecer(Vector3(0, 0.1, 10))
	beto.aparecer(Vector3(0, 0.1, 2))
	await espera(0.8)
	var inicio := ana.global_position
	await espera(2.2)
	revisar(ana.global_position.distance_to(inicio) > 2.0, "Ana se mueve (%.1f m)" % ana.global_position.distance_to(inicio))
	limite = 8.0
	while ana.bajas == 0 and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(ana.bajas == 1, "Ana elimina a Beto")
	await espera(2.8)
	ana.aparecer(Vector3(1.5, 0.1, 11))
	beto.aparecer(Vector3(1.5, 0.1, 5))
	beto.proteccion = 0.0
	limite = 6.0
	while ana.estado != Peleador.E.AGARRE and limite > 0.0:
		await espera(0.02)
		limite -= 0.02
	revisar(ana.estado == Peleador.E.AGARRE and beto.estado == Peleador.E.AGARRADO, "Ana tacklea a Beto")
	await espera(2.2)
	ana.aparecer(Vector3(1.5, 0.1, 11))
	beto.aparecer(Vector3(1.5, 0.1, 2))
	beto.proteccion = 0.0
	ana.recibir_arma(Armas.BAZOOCA, 1, 2, true)
	limite = 8.0
	while ana.bajas < 2 and limite > 0.0:
		await espera(0.02)
		limite -= 0.02
	revisar(ana.bajas == 2 and not beto.vivo(), "el misil de Ana elimina a Beto")
	await espera(0.5)
	m.auto.global_position = ana.global_position + Vector3(2.5, 0.5, 0)
	m.poner_equipos(true)
	# Cosas que se rompen: los clientes tienen que ver lo mismo
	var R := m.rompibles
	for p in R.piezas:
		if p.tipo == Pieza.T.BARRIL:
			p.autor = ana
			R.romper(p, Vector3.FORWARD)
			break
	var movida := R.piezas.filter(func(p): return p.tipo == Pieza.T.CAJA)[8] as Pieza
	R.empujar(movida, Vector3(4, 0, 0))
	limite = 34.0
	var bici := m.autos.filter(func(a): return a is Bici)[0] as Bici
	var paseo := false
	var manejo := false
	var pedaleo := false
	var salto := false
	var camion: Auto
	var bot: Peleador
	while m.red._lugar_de.size() > 0 and limite > 0.0:
		manejo = manejo or (m.auto.conductor == ana and m.auto.rapidez > 5.0)
		if manejo and not pedaleo and ana.auto == null:
			bici.global_position = ana.global_position + Vector3(0.8, 0.1, 0)
		pedaleo = pedaleo or (bici.conductor == ana and bici.rapidez > 3.0)
		if pedaleo and not salto and ana.auto == null:
			salto = true
			ana.global_position = Vector3(26, 12, 0)
			ana.paracaidas = true
		if ana.agachado and pedaleo and m.numero_mapa == 0 and ana.auto == null and salto: # Ana avisa que está lista
			m.elegir_mapa(5)
			m.pausar_bots(true)
			for b in m.find_children("*", "", false, false):
				if b is Bot:
					b.process_mode = Node.PROCESS_MODE_DISABLED
			await physics_frame
			# Primero, de pasajera: maneja un bot del servidor
			camion = m.autos.filter(func(a): return a.clase == Auto.Clase.MILITAR)[0]
			bot = m.peleadores.filter(func(p): return p.activo and not m.red.es_humano(m.peleadores.find(p)))[0]
			bot.aparecer(camion.global_position + Vector3(0, 0, 2.5))
			bot.equipo = ana.equipo # con un rival no se puede subir
			camion.subir(bot)
			camion.global_position = Vector3(-16.5, 0.1, 24)
			ana.aparecer(Vector3(-17, 0.1, 26.5))
		if camion and ana.auto == camion:
			paseo = true
			bot.mover = Vector2(0, 0.4) # arranca cuando ella ya subió
		elif paseo and camion.conductor:
			camion.vaciar()
			bot.mover = Vector2.ZERO
			camion.global_position = Vector3(-60, 0.2, 40)
			ana.aparecer(Vector3(-19, 0.1, 21))
		if m.numero_mapa == 5 and ana.paracaidas and ana.agachar: # por último, al agua
			camion = null
			paseo = false
			m.elegir_mapa(7)
			m.pausar_bots(true)
			for b in m.find_children("*", "", false, false):
				if b is Bot:
					b.process_mode = Node.PROCESS_MODE_DISABLED
			await physics_frame
			ana.aparecer(Vector3(-60, -1.4, 100))
			m.autos.filter(func(a): return a.clase == Auto.Clase.LANCHA)[0].global_position = Vector3(-60, 0, 93)
		await espera(0.05)
		limite -= 0.05
	revisar(manejo, "Ana maneja el auto")
	revisar(pedaleo, "Ana anda en bici")
	revisar(m.red._lugar_de.is_empty() and ana.nombre != "Ana", "al salir, los bots ocupan su lugar")
	for p in procesos:
		while OS.is_process_running(p):
			await espera(0.05)
		revisar(OS.get_process_exit_code(p) == 0, "el cliente terminó sin fallas")

func _cliente() -> void:
	m.plantel[0].estilo = "P8" if quien == "Ana" else "P5"
	m.red.unirse("127.0.0.1", quien, int(opcion("puerto-cliente", str(PUERTO))))
	var limite := 8.0
	while (not m.red.es_cliente() or not _estan()) and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(m.red.es_cliente(), "se conecta (%d ms)" % m.red.latencia)
	if not m.red.es_cliente():
		return
	m.jugador.set_physics_process(false)
	var yo := m.local
	var otro: Peleador
	for p in m.peleadores:
		if p.nombre == ("Beto" if quien == "Ana" else "Ana"): otro = p
	revisar(yo.nombre == quien, "recibe su lugar y los nombres")
	revisar(yo.estilo == m.plantel[0].estilo and otro.estilo == ("P5" if quien == "Ana" else "P8"), "cada uno ve al otro con el personaje que eligió")
	# Espera la colocación que hace el servidor
	limite = 5.0
	while absf(yo.global_position.x) > 0.5 and limite > 0.0:
		await espera(0.02)
		limite -= 0.02
	await espera(0.9)
	if quien == "Ana":
		var antes := yo.global_position
		yo.giro = 0.0
		yo.mover = Vector2(1, 0)
		await espera(0.05)
		revisar(yo.global_position.x > antes.x + 0.02, "el control responde al instante")
		await espera(0.45)
		yo.saltar = true
		var correccion := 0.0
		for i in 60:
			await physics_frame
			correccion = maxf(correccion, m.red.ultimo_error)
		yo.mover = Vector2.ZERO
		await espera(0.8)
		var real: PackedFloat32Array = m.red._fotos.back().f
		var b: int = m.red._yo * Red.POR_PELEADOR
		var dif := yo.global_position.distance_to(Vector3(real[b], real[b + 1], real[b + 2]))
		revisar(dif < 0.1, "posición igual a la del servidor (diferencia %.3f m)" % dif)
		revisar(correccion < 0.6, "correcciones chicas al moverse (máxima %.3f m)" % correccion)
		yo.elegir_slot(2)
		yo.agachar = true
		await espera(0.6)
		revisar(yo.agachado and m.red.ultimo_error < 0.3, "se agacha igual que en el servidor (error %.3f m)" % m.red.ultimo_error)
		yo.agachar = false
		yo.apuntar = true
		limite = 6.0
		while yo.bajas == 0 and limite > 0.0:
			yo.punto_mira = otro.pecho()
			var hacia := otro.pecho() - yo.ojo()
			yo.giro = atan2(-hacia.x, -hacia.z)
			yo.inclinacion = atan2(hacia.y, Vector2(hacia.x, hacia.z).length())
			yo.atacar = true
			await espera(0.03)
			limite -= 0.03
		yo.atacar = false
		await espera(0.2)
		var tiros: int = m.sonidos.veces.get("pistola", 0)
		var aciertos: int = m.sonidos.veces.get("acierto", 0)
		revisar(aciertos >= tiros * 0.6, "acierta apuntando a un rival que corre (%d de %d)" % [aciertos, tiros])
		revisar(yo.bajas == 1 and not otro.vivo(), "ve su kill")
		revisar(otro.muerte % 10 in [Peleador.M.BALA, Peleador.M.CABEZA], "ve la muerte por bala (%d)" % otro.muerte)
		revisar(m.sonidos.veces.has("kill"), "escucha su kill")
		await espera(2.6)
		revisar(otro.vivo(), "ve reaparecer a Beto")
		# Tackle a Beto: el servidor decide el choque y los dos lados lo ven
		revisar(await _pegado(yo, otro), "se acerca corriendo a Beto")
		yo.elegir_slot(1)
		yo.apuntar = false
		yo.correr = true
		yo.mover = Vector2(0, 1)
		await espera(0.35)
		yo.rodar = true
		limite = 1.2
		while yo.estado != Peleador.E.AGARRE and limite > 0.0:
			await physics_frame
			limite -= 1.0 / 60.0
		yo.mover = Vector2.ZERO
		yo.correr = false
		revisar(yo.estado == Peleador.E.AGARRE, "su tackle agarra a Beto")
		await espera(0.4)
		revisar(otro.estado == Peleador.E.AGARRADO, "ve a Beto agarrado")
		await espera(1.6)
		revisar(yo.estado == Peleador.E.NORMAL, "se levanta")
		limite = 5.0
		while yo.slots[3] != Armas.BAZOOCA and limite > 0.0:
			await espera(0.02)
			limite -= 0.02
		yo.elegir_slot(3)
		yo.giro = 0.0
		yo.inclinacion = -0.05
		yo.apuntar = true
		await espera(0.6)
		yo.atacar = true
		await espera(0.1)
		yo.atacar = false
		yo.apuntar = false
		var vio := false
		limite = 5.0
		while yo.bajas < 2 and limite > 0.0:
			vio = vio or (m.misiles._dibujos[0].visible and otro.estado == Peleador.E.MONTADO)
			await espera(0.02)
			limite -= 0.02
		revisar(vio, "ve el misil llevándose a Beto")
		m.red.ultimo_error = 0.0
		await espera(0.5)
		yo.pide_auto = true
		await espera(0.5)
		revisar(yo.auto != null, "sube al auto")
		yo.mover = Vector2(0, 1)
		await espera(0.8)
		yo.mover = Vector2.ZERO
		yo.freno = true
		await espera(1.0)
		yo.pide_auto = true
		await espera(0.5)
		revisar(yo.auto == null and yo.visible, "baja del auto")
		revisar(m.con_equipos and yo.equipo > 0, "se entera de que ahora es por equipos")
		var era: int = yo.equipo
		m.cambiar_lugar(m.peleadores.find(yo), "P2", 3 - era)
		await espera(0.4)
		revisar(yo.estilo == "P2" and yo.equipo == 3 - era, "cambia de personaje y de equipo en plena partida")
		await espera(0.3)
		yo.pide_auto = true
		await espera(0.5)
		revisar(yo.auto is Bici and yo.visible, "sube a la bici")
		var de := yo.global_position
		yo.mover = Vector2(0, 1)
		await espera(0.9)
		yo.mover = Vector2.ZERO
		revisar(yo.global_position.distance_to(de) > 1.0 and yo.auto != null and yo.global_position.distance_to(yo.auto.global_position) < 0.1, "la ve moverse (%.1f m)" % yo.global_position.distance_to(de))
		yo.pide_auto = true
		await espera(0.6)
		revisar(yo.paracaidas and yo.global_position.y > 6.0, "cae en paracaídas (altura %.1f)" % yo.global_position.y)
		yo.giro = 0.0
		yo.mover = Vector2(0, 1)
		correccion = 0.0
		for i in 40:
			await physics_frame
			correccion = maxf(correccion, m.red.ultimo_error)
		yo.mover = Vector2.ZERO
		revisar(correccion < 0.6, "dirige el paracaídas sin tirones (%.2f m)" % correccion)
		var R := m.rompibles
		revisar(R.rotas >= 1 and R.piezas.any(func(p): return p.roto and p.tipo == Pieza.T.BARRIL), "ve romperse el barril")
		revisar(R.piezas.any(func(p): return p.tipo == Pieza.T.CAJA and not p.roto and p.global_position.distance_to(p.origen) > 0.3 and p.vista.distance_to(p.global_position) < 0.05), "ve moverse la caja")
		yo.elegir_slot(3)
		await espera(0.3)
		var tenia: int = yo.arma
		yo.pide_soltar = true
		await espera(0.5)
		revisar(tenia == Armas.PUNOS or yo.arma != tenia, "G tira el arma en el servidor (%d -> %d)" % [tenia, yo.arma])
		await espera(0.3)
		yo.agachar = true
		limite = 4.0
		while m.numero_mapa != 5 and limite > 0.0:
			await espera(0.02)
			limite -= 0.02
		yo.agachar = false
		revisar(m.numero_mapa == 5 and m.autos.size() == 13, "pasa a la base militar con sus %d vehículos" % m.autos.size())
		await espera(0.7)
		yo.pide_auto = true
		await espera(0.8)
		var camion := yo.auto
		revisar(yo.pasajero() and yo.visible and camion.conductor != null and not camion.conductor.visible, "sube de pasajera con otro que maneja")
		if camion:
			revisar(yo.global_position.distance_to(camion.asiento(yo)) < 0.1 and yo.global_position.y > camion.global_position.y + 0.2, "va en su asiento")
			yo.punto_mira = yo.pecho() + Vector3(20, 3, 0)
			var balas_antes := yo.balas[yo.arma]
			yo.atacar = true
			await espera(0.4)
			yo.atacar = false
			revisar(yo.balas[yo.arma] < balas_antes or Armas.LISTA[yo.arma].melee, "y dispara desde ahí (%d balas menos)" % (balas_antes - yo.balas[yo.arma]))
			yo.pide_auto = true
			await espera(0.6)
			revisar(yo.auto == null, "se baja del vehículo")
		await espera(0.4)
		yo.pide_auto = true
		await espera(0.4)
		revisar(yo.auto is Helicoptero and not yo.visible, "sube al helicóptero")
		if yo.auto == null:
			m.red.salir()
			return
		var heli := yo.auto as Helicoptero
		yo.freno = true
		yo.giro = 0.0
		var brinco := 0.0
		var estaba := heli.global_position
		for i in 200:
			await physics_frame
			brinco = maxf(brinco, heli.global_position.distance_to(estaba))
			estaba = heli.global_position
		revisar(heli.global_position.y > 8.0 and brinco < 1.0, "vuela en línea (altura %.1f, paso máximo %.2f m)" % [heli.global_position.y, brinco])
		yo.freno = false
		yo.pide_auto = true
		await espera(0.5)
		revisar(yo.paracaidas and yo.visible and heli.cayendo, "salta en paracaídas y ve caer el helicóptero")
		yo.agachar = true
		limite = 3.0
		while m.numero_mapa != 7 and limite > 0.0:
			await espera(0.02)
			limite -= 0.02
		yo.agachar = false
		await espera(0.8)
		revisar(m.numero_mapa == 7 and yo.nadando, "pasa al Archipiélago y nada")
		yo.giro = 0.0
		correccion = 0.0
		yo.mover = Vector2(0, 1)
		var z0 := yo.global_position.z
		for i in 50:
			await physics_frame
			correccion = maxf(correccion, m.red.ultimo_error)
		yo.agachar = true
		for i in 25:
			await physics_frame
			correccion = maxf(correccion, m.red.ultimo_error)
		yo.agachar = false
		yo.mover = Vector2.ZERO
		revisar(z0 - yo.global_position.z > 1.5 and correccion < 0.5, "nada y se sumerge sin tirones (%.1f m, corrección %.2f m)" % [z0 - yo.global_position.z, correccion])
		await espera(0.6) # si llegó a trepar al borde, que termine
		yo.pide_auto = true
		await espera(0.5)
		revisar(yo.auto is Barco and yo.visible, "sube a la lancha y se la ve al timón")
		if yo.auto:
			var lancha := yo.auto
			var desde := lancha.global_position
			yo.mover = Vector2(0, 1)
			await espera(1.6)
			revisar(lancha.global_position.distance_to(desde) > 5.0 and yo.global_position.distance_to(lancha.global_position) < 2.0, "la maneja (%.1f m)" % lancha.global_position.distance_to(desde))
	else:
		var x := otro.global_position.x
		var movido := 0.0
		var agachada := false
		limite = 9.0
		while yo.vivo() and limite > 0.0:
			agachada = agachada or otro.agachado
			movido = maxf(movido, absf(otro.global_position.x - x))
			if movido > 2.0: # le tiran mientras corre de lado a lado
				yo.correr = true
				yo.mover = Vector2(1.0 if fmod(limite, 1.0) > 0.5 else -1.0, 0)
			await espera(0.02)
			limite -= 0.02
		yo.soltar_ordenes()
		yo.correr = false
		revisar(agachada, "ve agacharse a Ana")
		revisar(movido > 2.0, "ve moverse a Ana (%.1f m)" % movido)
		revisar(not yo.vivo(), "se entera de que lo eliminaron")
		revisar(m.sonidos.veces.has("pistola") and m.sonidos.veces.has("dano"), "escucha los disparos de Ana y su propio daño")
		await espera(2.6)
		revisar(yo.vivo() and yo.visible and yo.vida == 100, "reaparece")
		limite = 8.0
		while yo.estado != Peleador.E.AGARRADO and limite > 0.0:
			await espera(0.02)
			limite -= 0.02
		revisar(yo.estado == Peleador.E.AGARRADO, "siente el tackle de Ana")
		revisar(yo.vida < 100 and yo.slots[2] < 0, "el tackle lastima y desarma (vida %d)" % yo.vida)
		limite = 3.0
		while yo.slots[2] < 0 and yo.estado != Peleador.E.NORMAL and limite > 0.0:
			await espera(0.02)
			limite -= 0.02
		limite = 10.0
		while yo.estado != Peleador.E.MONTADO and limite > 0.0:
			await espera(0.02)
			limite -= 0.02
		revisar(yo.estado == Peleador.E.MONTADO, "se lo lleva el misil de Ana")
		var alto := yo.global_position.y
		var salto := 0.0
		var previa := yo.global_position
		while yo.vivo() and yo.estado == Peleador.E.MONTADO and limite > -4.0:
			yo.inclinacion = 0.9
			yo.giro = 0.0
			await process_frame
			salto = maxf(salto, yo.global_position.distance_to(previa))
			previa = yo.global_position
			alto = maxf(alto, yo.global_position.y)
			limite -= 1.0 / 60.0
		revisar(alto > 2.0, "lo dirige hacia arriba (%.1f m)" % alto)
		revisar(salto < 1.5, "viaja sin saltos (máximo %.2f m)" % salto)
		revisar(not m.objetos.lista.is_empty(), "ve los objetos del piso (%d)" % m.objetos.lista.size())
	m.red.salir()
	revisar(m.red.modo == Red.Modo.LOCAL and m.local == m.peleadores[0], "vuelve al juego local")

# Espera a que el servidor los ponga cerca y enfrentados.
func _pegado(yo: Peleador, otro: Peleador) -> bool:
	var limite := 6.0
	while limite > 0.0:
		if absf(yo.global_position.distance_to(otro.global_position) - 6.0) < 0.4:
			await espera(0.3)
			yo.giro = 0.0
			return true
		await espera(0.02)
		limite -= 0.02
	return false

func _estan() -> bool:
	var n := []
	for p in m.peleadores:
		n.append(p.nombre)
	return n.has("Ana") and n.has("Beto") and not m.red._fotos.is_empty()

