class_name Partida
extends Node3D
# Reglas: hasta 10 peleadores, todos contra todos o azules contra rojos, 5 minutos o una cantidad de kills.
const META_BAJAS := 20
const META_EQUIPO := 30
const LUGARES := 10
const COLORES: Array[Color] = [Color.WHITE, Color(0.25, 0.55, 1.0), Color(1.0, 0.28, 0.22)]
const DURACION := 300.0
const PERSONAJES := {"BR": "Rulo", "P8": "Carcajada", "P3": "Cero", "P5": "Fierro", "P1": "Tano", "P2": "Yuri", "P4": "Bruno", "P6": "Vito", "P7": "Nico", "B": "Chispa", "BT": "Tuerca", "BM": "Mora"}
const OPCIONES := "user://opciones.cfg"
var cantidad_bots := 3
var con_equipos := false
var plantel: Array[Dictionary] = [] # lo elegido en esta PC para cada lugar: estilo y equipo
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
var auto: Auto # el primer auto del mapa, si hay
var autos: Array[Auto] = []
var ruedas: MultiMesh # las de todos los vehículos, en una sola orden de dibujo
var _nodo_ruedas: MultiMeshInstance3D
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
var _insignias: MultiMesh
var _nodo_insignias: MultiMeshInstance3D

func _ready() -> void:
	_leer_opciones()
	efectos = Efectos.new()
	add_child(efectos)
	rompibles = Rompibles.new()
	rompibles.partida = self
	add_child(rompibles)
	rutas = Rutas.new()
	add_child(rutas)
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
	for d in plantel:
		var p := Peleador.new()
		p.partida = self
		p.estilo = d.estilo
		p.equipo = d.equipo
		p.nombre = PERSONAJES[d.estilo]
		add_child(p)
		peleadores.append(p)
		var b := Bot.new()
		b.p = p
		add_child(b)
		_bots.append(b)
	local = peleadores[0]
	local.nombre = "Vos"
	_armar_insignias()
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
		vestir(i)
	if not red.dedicado:
		peleadores[0].nombre = "Vos"

# Pone en ese lugar el personaje y el equipo elegidos en esta PC.
func vestir(i: int) -> void:
	var p := peleadores[i]
	p.poner_estilo(plantel[i].estilo)
	p.equipo = plantel[i].equipo
	p.nombre = PERSONAJES[p.estilo]

# Pasa al siguiente personaje que no esté usando otro.
func otro_personaje(i: int, paso := 1) -> String:
	var todos := PERSONAJES.keys()
	var k := todos.find(peleadores[i].estilo)
	for n in todos.size():
		k = posmod(k + paso, todos.size())
		if not peleadores.any(func(p): return p != peleadores[i] and p.estilo == todos[k]):
			break
	return todos[k]

# Cambios hechos en el menú. En línea, cada uno elige su personaje y quien hace de servidor, los equipos y los bots.
func cambiar_lugar(i: int, estilo: String, equipo: int) -> void:
	var p := peleadores[i]
	if red.es_cliente():
		if p == local:
			plantel[0].estilo = estilo
			red.pedir_cambio.rpc_id(1, estilo, equipo)
		return
	p.equipo = equipo
	plantel[i].equipo = equipo
	if not p.externo:
		p.poner_estilo(estilo)
		plantel[i].estilo = estilo
		if not es_persona(p):
			p.nombre = PERSONAJES[estilo]
	red.mandar_plantel()

# Los vehículos del mapa, en el mismo orden en todas las PCs.
func _armar_vehiculos() -> void:
	for a in autos:
		if a.conductor:
			a.bajar()
		a.free()
	autos.clear()
	auto = null
	var lista: Array = mapa.vehiculos.duplicate()
	if mapa.con_auto:
		lista.push_front([Auto.Clase.AUTO, mapa.lugar_auto, 0.0])
	if _nodo_ruedas == null:
		_nodo_ruedas = MultiMeshInstance3D.new()
		_nodo_ruedas.material_override = Util.material_unido()
		_nodo_ruedas.custom_aabb = AABB(Vector3(-300, -50, -300), Vector3(600, 300, 600))
		add_child(_nodo_ruedas)
	ruedas = MultiMesh.new()
	ruedas.transform_format = MultiMesh.TRANSFORM_3D
	ruedas.mesh = Chapa.malla("rueda").mesh
	ruedas.instance_count = maxi(1, lista.size() * 4)
	for i in ruedas.instance_count:
		ruedas.set_instance_transform(i, Rompibles.NADA)
	_nodo_ruedas.multimesh = ruedas
	for v in lista:
		var a: Auto = Bici.new() if v[0] == Auto.Clase.BICI else (Helicoptero.new() if v[0] == Auto.Clase.HELICOPTERO else Auto.new())
		a.partida = self
		a.clase = v[0]
		a.lugar = v[1]
		a.giro_inicial = v[2]
		a.primera_rueda = autos.size() * 4
		add_child(a)
		a.set_physics_process(not red.es_cliente())
		autos.append(a)
		if auto == null and a.cerrado:
			auto = a

func vehiculo_cerca(p: Peleador) -> Auto:
	var mejor: Auto = null
	for a in autos:
		if a.cerca(p) and (mejor == null or a.global_position.distance_to(p.global_position) < mejor.global_position.distance_to(p.global_position)):
			mejor = a
	return mejor

func poner_equipos(si: bool) -> void:
	con_equipos = si
	red.mandar_plantel()

# Rombos sobre las cabezas: una sola orden de dibujo para todos.
func _armar_insignias() -> void:
	_insignias = MultiMesh.new()
	_insignias.transform_format = MultiMesh.TRANSFORM_3D
	_insignias.use_colors = true
	_insignias.mesh = Modelo.torno([[0.0, 0.01, 0.01], [0.2, 0.13, 0.13], [0.24, 0.06, 0.06]], 4)
	_insignias.instance_count = LUGARES
	_nodo_insignias = MultiMeshInstance3D.new()
	_nodo_insignias.multimesh = _insignias
	_nodo_insignias.material_override = Rompibles._material_charco()
	_nodo_insignias.custom_aabb = AABB(Vector3(-300, -50, -300), Vector3(600, 300, 600))
	_nodo_insignias.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_nodo_insignias)

func _ver_insignias() -> void:
	_nodo_insignias.visible = con_equipos
	if not con_equipos:
		return
	for i in peleadores.size():
		var p := peleadores[i]
		var se_ve := p != local and p.equipo > 0 and p.vivo() and p.is_visible_in_tree()
		_insignias.set_instance_transform(i, Transform3D(Basis.IDENTITY, p.global_position + Vector3.UP * (p.alto() + 0.3)) if se_ve else Rompibles.NADA)
		_insignias.set_instance_color(i, COLORES[p.equipo])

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
	for i in LUGARES:
		plantel.append({"estilo": PERSONAJES.keys()[i], "equipo": 1 + i % 2})
	var c := ConfigFile.new()
	if c.load(OPCIONES) == OK:
		cantidad_bots = clampi(int(c.get_value("juego", "bots", 3)), 0, LUGARES - 1)
		con_equipos = bool(c.get_value("juego", "equipos", false))
		var usados := []
		for i in LUGARES:
			var e := str(c.get_value("plantel", "estilo%d" % i, plantel[i].estilo))
			if PERSONAJES.has(e) and not usados.has(e):
				plantel[i].estilo = e
			usados.append(plantel[i].estilo)
			plantel[i].equipo = clampi(int(c.get_value("plantel", "equipo%d" % i, plantel[i].equipo)), 1, 2)
		dificultad = clampi(int(c.get_value("juego", "dificultad", 0)), 0, 2)
		mapa_elegido = clampi(int(c.get_value("juego", "mapa", -1)), -1, Mapa.LISTA.size() - 1)
		con_sombras = bool(c.get_value("juego", "sombras", _pc_rapida()))
		Modelo.poner_borde(bool(c.get_value("juego", "borde", true)))

func guardar_opciones() -> void:
	var c := ConfigFile.new()
	c.set_value("juego", "bots", cantidad_bots)
	c.set_value("juego", "dificultad", dificultad)
	c.set_value("juego", "equipos", con_equipos)
	for i in LUGARES:
		c.set_value("plantel", "estilo%d" % i, plantel[i].estilo)
		c.set_value("plantel", "equipo%d" % i, plantel[i].equipo)
	c.set_value("juego", "mapa", mapa_elegido)
	c.set_value("juego", "sombras", con_sombras)
	c.set_value("juego", "borde", Modelo.borde_activo)
	c.save(OPCIONES)

# --- Mapa ---

func poner_mapa(i: int) -> void:
	numero_mapa = clampi(i, 0, Mapa.LISTA.size() - 1)
	for a in autos:
		if a.conductor:
			a.bajar()
	if mapa:
		mapa.free()
	mapa = Mapa.crear(numero_mapa)
	add_child(mapa)
	move_child(mapa, 0)
	mapa.sombras(con_sombras)
	rompibles.armar(mapa.piezas)
	_armar_vehiculos()
	jugador.camara.far = mapa.lejos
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
	var quedan := maxi(4, cantidad_bots + 1) if prueba.activa else cantidad_bots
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
	for a in autos:
		var lejos := a.global_position.distance_to(pos)
		if a.cerrado and a.sano() and lejos < radio and not (a.conductor and a.conductor.aliado(autor)):
			a.danar(ceili(dano * (1.0 - lejos / radio)), autor)
	for p in peleadores:
		if not p.vivo() or p.adentro() or p.estado == Peleador.E.MONTADO:
			continue
		var d := p.pecho() - pos
		var k := 1.0 - d.length() / radio
		if k <= 0.0:
			continue
		var lanza := Vector3(d.x, 0, d.z).normalized() * (4.0 + 8.0 * k) + Vector3.UP * (3.0 + 5.0 * k)
		if p.danar(ceili(dano * k), lanza, autor, "explosion") and p.vivo():
			if k > 0.35:
				p.soltar_arma(lanza)
			p.imponer(Peleador.E.CAIDO, lanza)

# La que avisa que el helicóptero quedó sin control: se ve, pero no lastima.
func ver_explosion_chica(pos: Vector3) -> void:
	ver_explosion(pos)
	if red.modo == Red.Modo.SERVIDOR:
		red.explosion.rpc(pos)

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
	else:
		var a := vehiculo_cerca(p)
		if a:
			a.subir(p)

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
	for a in autos:
		if a.conductor:
			a.bajar()
		a.reponer()
	rompibles.reiniciar()
	if red.modo == Red.Modo.SERVIDOR:
		red.rompibles.rpc(rompibles.empaquetar(), rompibles.empaquetar_zonas())
	objetos.reiniciar()
	misiles.reiniciar()
	for i in peleadores.size():
		peleadores[i].bajas = 0
		peleadores[i].muertes = 0
		var donde := mapa.apariciones[i % mapa.apariciones.size()]
		peleadores[i].aparecer(donde + Vector3(0.9, 0, 0) * floorf(i / float(mapa.apariciones.size())))
		var hacia := mapa.centro - donde
		peleadores[i].giro = atan2(-hacia.x, -hacia.z)
		peleadores[i].inclinacion = 0.0

func mejor_aparicion(quien: Peleador) -> Vector3:
	var mejor := mapa.apariciones[0]
	var record := -1.0
	for punto in mapa.apariciones:
		var cerca := INF
		for o in peleadores:
			if o != quien and o.vivo() and o.visible and not o.aliado(quien):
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
	if autor and (puntos(autor.equipo) >= META_EQUIPO if con_equipos else autor.bajas >= META_BAJAS) and not prueba.activa:
		_terminar()

func puntos(equipo: int) -> int:
	var n := 0
	for p in peleadores:
		if p.activo and p.equipo == equipo:
			n += p.bajas
	return n

func _terminar() -> void:
	terminada = true
	_reinicio = 6.0
	if con_equipos:
		var a := puntos(1)
		var r := puntos(2)
		avisar(("Empate %d a %d" % [a, r] if a == r else "Ganó el equipo %s %d a %d" % ["azul" if a > r else "rojo", maxi(a, r), mini(a, r)]) + ". Nueva ronda en 6 s", 6.0)
		return
	var g := peleadores[0]
	for p in peleadores:
		if p.bajas > g.bajas:
			g = p
	avisar("Ganó %s con %d kills. Nueva ronda en 6 s" % [g.nombre, g.bajas], 6.0)

func _process(delta: float) -> void:
	_ver_insignias()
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
