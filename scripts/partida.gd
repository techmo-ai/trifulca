class_name Partida
extends Node3D
# Reglas: todos contra todos, 4 peleadores, 5 minutos o 20 kills.
const META_BAJAS := 20
const DURACION := 300.0
const DATOS := [["Vos", "BR"], ["Chispa", "B"], ["Tuerca", "BT"], ["Mora", "BM"]]
const OPCIONES := "user://opciones.cfg"
var cantidad_bots := 3
var dificultad := 0
var mapa_elegido := -1 # -1: cambia en cada ronda
var con_sombras := true
var mapa: Mapa
var numero_mapa := 0
var rompibles: Rompibles
var rutas: Rutas
var peleadores: Array[Peleador] = []
var local: Peleador
var jugador: Jugador
var bot_local: Bot
var auto: Auto
var efectos: Efectos
var hud: Hud
var prueba: Prueba
var red: Red
var sonidos: Sonidos
var objetos: Objetos
var misiles: Misiles
var tiempo := DURACION
var terminada := false
var _reinicio := 0.0
var _bots: Array[Bot] = []

func _ready() -> void:
	_leer_opciones()
	efectos = Efectos.new()
	add_child(efectos)
	rompibles = Rompibles.new()
	rompibles.partida = self
	add_child(rompibles)
	rutas = Rutas.new()
	add_child(rutas)
	auto = Auto.new()
	auto.partida = self
	add_child(auto)
	prueba = Prueba.new()
	prueba.partida = self
	red = Red.new()
	red.name = "Red" # mismo nombre en todas las PCs para que se encuentren los mensajes
	red.partida = self
	add_child(red)
	objetos = Objetos.new()
	objetos.partida = self
	add_child(objetos)
	misiles = Misiles.new()
	misiles.partida = self
	add_child(misiles)
	for d in DATOS:
		var p := Peleador.new()
		p.partida = self
		p.nombre = d[0]
		p.estilo = d[1]
		add_child(p)
		peleadores.append(p)
		var b := Bot.new()
		b.p = p
		add_child(b)
		_bots.append(b)
	local = peleadores[0]
	sonidos = Sonidos.new()
	sonidos.partida = self
	add_child(sonidos)
	bot_local = _bots[0]
	jugador = Jugador.new()
	jugador.p = local
	add_child(jugador)
	hud = Hud.new()
	hud.partida = self
	add_child(hud)
	add_child(prueba)
	poner_mapa(mapa_elegido if mapa_elegido >= 0 else 1)
	repartir()
	reiniciar()
	pausar_bots(true)
	if "--servidor" in OS.get_cmdline_user_args():
		var error := red.crear("", true)
		print(error if error else "Servidor abierto en el puerto UDP %d. Direcciones: %s" % [Red.PUERTO, ", ".join(direcciones())])
		hud.cerrar_panel()
	elif "--prueba" in OS.get_cmdline_user_args():
		_empezar_prueba()

func pausar_bots(si: bool) -> void:
	for i in _bots.size():
		_bots[i].set_physics_process(not si and not red.es_humano(i))
		if not red.es_humano(i):
			peleadores[i].soltar_ordenes()

func nombres_iniciales() -> void:
	for i in peleadores.size():
		peleadores[i].nombre = DATOS[i][0]
	if red.dedicado:
		peleadores[0].nombre = "Rulo"

func elegir_local(i: int) -> void:
	local.primera = false
	local.encima = false
	local = peleadores[i]
	jugador.p = local

# --- Opciones ---

# Las sombras cuestan: en procesadores chicos arrancan apagadas. Se cambian en el menú.
func _pc_rapida() -> bool:
	var cpu := OS.get_processor_name().to_lower()
	return not ("celeron" in cpu or "pentium" in cpu or "atom" in cpu)

func _leer_opciones() -> void:
	con_sombras = _pc_rapida()
	var c := ConfigFile.new()
	if c.load(OPCIONES) == OK:
		cantidad_bots = clampi(int(c.get_value("juego", "bots", 3)), 0, 3)
		dificultad = clampi(int(c.get_value("juego", "dificultad", 0)), 0, 2)
		mapa_elegido = clampi(int(c.get_value("juego", "mapa", -1)), -1, Mapa.LISTA.size() - 1)
		con_sombras = bool(c.get_value("juego", "sombras", _pc_rapida()))
		Modelo.poner_borde(bool(c.get_value("juego", "borde", true)))

func guardar_opciones() -> void:
	var c := ConfigFile.new()
	c.set_value("juego", "bots", cantidad_bots)
	c.set_value("juego", "dificultad", dificultad)
	c.set_value("juego", "mapa", mapa_elegido)
	c.set_value("juego", "sombras", con_sombras)
	c.set_value("juego", "borde", Modelo.borde_activo)
	c.save(OPCIONES)

# --- Mapa ---

func poner_mapa(i: int) -> void:
	numero_mapa = clampi(i, 0, Mapa.LISTA.size() - 1)
	if auto.conductor:
		auto.bajar()
	if mapa:
		mapa.free()
	mapa = Mapa.crear(numero_mapa)
	add_child(mapa)
	move_child(mapa, 0)
	mapa.sombras(con_sombras)
	rompibles.armar(mapa.piezas)
	efectos.sangre.limpiar()
	var sueltas: Array[RID] = []
	for p in rompibles.piezas:
		if p.dato("mueve") or p.tipo in [Pieza.T.CABLE, Pieza.T.TANQUE]:
			sueltas.append(p.get_rid())
	if not red.es_cliente():
		rutas.armar(mapa, sueltas)
	if red.modo == Red.Modo.SERVIDOR:
		red.mapa.rpc(numero_mapa)

func elegir_mapa(i: int) -> void:
	mapa_elegido = i
	if i >= 0 and i != numero_mapa:
		poner_mapa(i)
		reiniciar()
		pausar_bots(not red.en_linea())

func poner_sombras(si: bool) -> void:
	con_sombras = si
	mapa.sombras(si)

# Los lugares sin una persona los ocupa un bot, hasta la cantidad elegida.
func repartir() -> void:
	if red.es_cliente():
		return
	var quedan := 4 if prueba.activa else cantidad_bots
	for i in peleadores.size():
		var si := red.es_humano(i)
		if not si and quedan > 0:
			quedan -= 1
			si = true
		if peleadores[i].activo != si:
			peleadores[i].poner_activo(si)

# --- Combate ---

func atacantes(o: Peleador, menos: Bot) -> int:
	var n := 0
	for b in _bots:
		if b != menos and b.is_physics_processing() and b.atacando == o:
			n += 1
	return n

func es_persona(p: Peleador) -> bool:
	return not prueba.activa and red.es_humano(peleadores.find(p))

func factor_dano(autor: Peleador, victima: Peleador) -> float:
	if not es_persona(autor) and es_persona(victima):
		return Bot.NIVELES[dificultad].dano
	return 1.0

func sonar(nombre: String, pos: Vector3) -> void:
	sonidos.en(nombre, pos)
	if red.modo == Red.Modo.SERVIDOR:
		red.sonar.rpc(nombre, pos)

func golpe(pos: Vector3, fuerte: bool) -> void:
	ver_golpe(pos, fuerte)
	if red.modo == Red.Modo.SERVIDOR:
		red.golpe.rpc(pos, fuerte)

func ver_golpe(pos: Vector3, fuerte: bool) -> void:
	efectos.golpazo(pos, fuerte)
	sonidos.en("golpe", pos)
	jugador.sacudir(pos, 0.5 if fuerte else 0.2, 5.0)

func explotar(pos: Vector3, radio: float, dano: int, autor: Peleador) -> void:
	ver_explosion(pos)
	if red.modo == Red.Modo.SERVIDOR:
		red.explosion.rpc(pos)
	rompibles.explotar(pos, radio, dano, autor)
	var lejos := auto.global_position.distance_to(pos)
	if auto.sano() and auto.conductor == null and lejos < radio:
		auto.danar(ceili(dano * (1.0 - lejos / radio)), autor)
	for p in peleadores:
		if not p.vivo() or p.estado == Peleador.E.MONTADO:
			continue
		var d := p.pecho() - pos
		var k := 1.0 - d.length() / radio
		if k <= 0.0:
			continue
		var lanza := Vector3(d.x, 0, d.z).normalized() * (4.0 + 8.0 * k) + Vector3.UP * (3.0 + 5.0 * k)
		if p.danar(ceili(dano * k), lanza, autor, "explosion") and p.vivo() and p.auto == null:
			if k > 0.35:
				p.soltar_arma(lanza)
			p.imponer(Peleador.E.CAIDO, lanza)

func ver_explosion(pos: Vector3) -> void:
	efectos.explosion(pos)
	sonidos.en("explosion", pos)
	jugador.sacudir(pos, 1.0, 25.0)

# Le confirma al tirador que su bala pegó.
func acierto(autor: Peleador, cabeza: bool, mato: bool, victima: Peleador) -> void:
	if autor == local and not red.dedicado:
		ver_acierto(cabeza, mato, victima)
	else:
		red.avisar_acierto(peleadores.find(autor), cabeza, mato, peleadores.find(victima))

# Solo lo ve quien disparó: cruz, sonido y, por 5 segundos, la silueta del rival tras las paredes.
func ver_acierto(cabeza: bool, mato: bool, victima: Peleador) -> void:
	hud.acierto(cabeza, mato)
	victima.marcado = 0.0 if mato else 5.0

# Le muestra a la víctima de dónde vino el golpe.
func dolor(victima: Peleador, autor: Peleador) -> void:
	var desde := autor.global_position if autor else victima.global_position
	if victima == local and not red.dedicado:
		hud.dolor(desde)
	else:
		red.avisar_dolor(peleadores.find(victima), desde)

# E: baja del auto, cambia de arma o sube al auto.
func usar(p: Peleador) -> void:
	if p.auto:
		p.auto.bajar()
		return
	if not p.vivo():
		return
	var o := objetos.para_agarrar(p)
	if o:
		objetos.agarrar(p, o, true)
	elif auto.sano() and auto.conductor == null and auto.global_position.distance_to(p.global_position) < 4.0:
		auto.subir(p)

func avisar(texto: String, segundos: float) -> void:
	hud.aviso(texto, segundos)
	if red.modo == Red.Modo.SERVIDOR:
		red.aviso.rpc(texto, segundos)

# Direcciones IPv4 de esta PC en la red de casa o en una red privada como Tailscale (100.x).
func direcciones() -> PackedStringArray:
	var lista := PackedStringArray()
	for ip in IP.get_local_addresses():
		if ip.begins_with("192.168.") or ip.begins_with("10.") or ip.begins_with("100."):
			lista.append(ip)
	return lista

func reiniciar() -> void:
	tiempo = DURACION
	terminada = false
	if auto.conductor:
		auto.bajar()
	auto.reponer()
	rompibles.reiniciar()
	if red.modo == Red.Modo.SERVIDOR:
		red.rompibles.rpc(rompibles.empaquetar(), rompibles.empaquetar_zonas())
	objetos.reiniciar()
	misiles.reiniciar()
	for i in peleadores.size():
		peleadores[i].bajas = 0
		peleadores[i].muertes = 0
		peleadores[i].aparecer(mapa.apariciones[i])
		var hacia := mapa.centro - mapa.apariciones[i]
		peleadores[i].giro = atan2(-hacia.x, -hacia.z)
		peleadores[i].inclinacion = 0.0

func mejor_aparicion(quien: Peleador) -> Vector3:
	var mejor := mapa.apariciones[0]
	var record := -1.0
	for punto in mapa.apariciones:
		var cerca := INF
		for o in peleadores:
			if o != quien and o.vivo() and o.visible:
				cerca = minf(cerca, punto.distance_to(o.global_position))
		if cerca > record:
			record = cerca
			mejor = punto
	return mejor

func anotar_baja(autor: Peleador, victima: Peleador) -> void:
	if autor == victima: # se voló a sí mismo
		autor = null
	if autor and autor != victima:
		autor.bajas += 1
	hud.baja(autor.nombre if autor else "", victima.nombre)
	sonidos.baja(autor, victima)
	if red.modo == Red.Modo.SERVIDOR:
		red.baja.rpc(peleadores.find(autor), peleadores.find(victima))
	if autor and autor.bajas >= META_BAJAS and not prueba.activa:
		_terminar()

func _terminar() -> void:
	terminada = true
	_reinicio = 6.0
	var g := peleadores[0]
	for p in peleadores:
		if p.bajas > g.bajas:
			g = p
	avisar("Ganó %s con %d kills. Nueva ronda en 6 s" % [g.nombre, g.bajas], 6.0)

func _process(delta: float) -> void:
	if red.es_cliente():
		return
	if terminada:
		_reinicio -= delta
		if _reinicio <= 0.0:
			if mapa_elegido < 0:
				poner_mapa(1 + numero_mapa % (Mapa.LISTA.size() - 1)) # el Patio queda para elegirlo a mano
			reiniciar()
			avisar("Mapa: " + Mapa.LISTA[numero_mapa][0], 3.0)
	elif (red.en_linea() or not hud.panel_abierto()) and not prueba.activa:
		tiempo -= delta
		if tiempo <= 0.0:
			_terminar()

func _empezar_prueba() -> void:
	prueba.activa = true
	repartir()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.cerrar_panel()
	pausar_bots(false)
	prueba.iniciar()

func jugar() -> void:
	hud.cerrar_panel()
	if not red.es_cliente():
		pausar_bots(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	match e.physical_keycode:
		KEY_F7: sonidos.cambiar_volumen()
		KEY_F10: get_tree().quit()
		KEY_ESCAPE:
			if prueba.activa:
				prueba.cancelar()
				hud.ayuda()
			elif hud.panel_abierto():
				jugar()
			else:
				_mostrar_panel()
				hud.ayuda()
		KEY_F11:
			var llena := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if llena else DisplayServer.WINDOW_MODE_FULLSCREEN)
		KEY_F6:
			if not prueba.activa:
				var escala := get_viewport().scaling_3d_scale
				get_viewport().scaling_3d_scale = 0.75 if escala > 0.9 else (0.5 if escala > 0.6 else 1.0)
		KEY_F5:
			if not prueba.activa and not red.en_linea():
				_empezar_prueba()
		KEY_F1:
			if not prueba.activa:
				_mostrar_panel()
				hud.ayuda()
		KEY_F2:
			if not prueba.activa:
				_mostrar_panel()
				hud.abrir_menu()
		KEY_ENTER, KEY_KP_ENTER:
			if hud.panel_abierto() and get_viewport().gui_get_focus_owner() == null:
				jugar()

func _mostrar_panel() -> void:
	if not red.en_linea():
		pausar_bots(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
