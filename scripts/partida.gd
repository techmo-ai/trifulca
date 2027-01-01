class_name Partida
extends Node3D
# Reglas: hasta 10 peleadores, todos contra todos o azules contra rojos, 5 minutos o una cantidad de kills.
const META_BAJAS := 20
const META_EQUIPO := 30
const LUGARES := 10
const COLORES: Array[Color] = [Color.WHITE, Color(0.25, 0.55, 1.0), Color(1.0, 0.28, 0.22)]
const DURACION := 300.0
const DURACION_ROBOT := 420.0
const PERSONAJES := {"BR": "Rulo", "P8": "Carcajada", "P3": "Cero", "P5": "Fierro", "P1": "Tano", "P2": "Yuri", "P4": "Bruno", "P6": "Vito", "P7": "Nico", "B": "Chispa", "BT": "Tuerca", "BM": "Mora"}
const OPCIONES := "user://opciones.cfg"
var cantidad_bots := 3
var con_equipos := false
var plantel: Array[Dictionary] = [] # lo elegido en esta PC para cada lugar: estilo y equipo
var dificultad := 0
var mapa_elegido := -1 # -1: cambia en cada ronda
var sorpresa: Sorpresa
var sorpresas := 1 # rondas sorpresa: 0 no, 1 cada tanto, 2 en todas
var robot_persona := false # si al robot gigante lo maneja una persona, por turnos
var _turno := 0
var con_sombras := true
const CALIDADES: Array[Dictionary] = [{"nombre": "mínima", "escala": 0.5}, {"nombre": "baja", "escala": 0.75}, {"nombre": "media", "escala": 1.0}, {"nombre": "alta", "escala": 1.0}]
const FPS_MINIMO := 50.0
var calidad := -1 # -1: automática, baja sola si el juego va lento
var nivel := 2 # la que está en uso
var _t_medida := 0.0
var _medidos := 0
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
var mando := Mando.new()
var lado := Costado.new()
var extras: Array[int] = [] # lugares de los demás jugadores de esta PC, de costado
var rota_costado := false # al terminar la ronda pasa a otro mapa de costado
var en_casa := 1 # cuántos juegan en esta PC
var controles: Array[int] = [Costado.C.MOUSE, Costado.C.FLECHAS, Costado.C.LETRAS] # qué usa cada uno
var ruedas: MultiMesh # las de todos los vehículos, en una sola orden de dibujo
var _nodo_ruedas: MultiMeshInstance3D
var efectos: Efectos
var hud: Hud
var prueba: Prueba
var red: Red
var campana: Campana
var sonidos: Sonidos
var objetos: Objetos
var misiles: Misiles
var tiempo := DURACION
var terminada := false
var risas := Risas.CUANTO # chance de que una muerte sea graciosa
var _reinicio := 0.0
var _bots: Array[Bot] = []
var _insignias: MultiMesh
var _nodo_insignias: MultiMeshInstance3D

func _ready() -> void:
	# Solo se suaviza lo que se mueve por física, entre un paso y el otro: ver Partida.suavizar
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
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
	campana = Campana.new()
	sorpresa = Sorpresa.new()
	campana.partida = self
	objetos = Objetos.new()
	objetos.partida = self
	add_child(objetos)
	misiles = Misiles.new()
	misiles.partida = self
	add_child(misiles)
	for k in Campana.TODOS - plantel.size(): # lugares de más, para los enemigos de la campaña
		plantel.append({"estilo": PERSONAJES.keys()[k], "equipo": 2})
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
	mando.partida = self
	add_child(mando)
	add_child(campana)
	sorpresa.partida = self
	add_child(sorpresa)
	add_child(prueba)
	con_sombras = nivel == 3
	poner_mapa(mapa_elegido if mapa_elegido >= 0 else 1)
	_aplicar_nivel(nivel)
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
	for k in extras.size():
		peleadores[extras[k]].nombre = "Jugador %d" % (k + 2)

# Pone en ese lugar el personaje y el equipo elegidos en esta PC.
# Lugares en uso: en la campaña hay más, porque los enemigos también ocupan uno.
func lugares() -> int:
	return Campana.TODOS if campana.activa else LUGARES

# En cuántos puede entrar una persona.
func cupos() -> int:
	return Campana.HEROES if campana.activa else LUGARES

func preparar_bot(i: int) -> void:
	_bots[i].preparar()
	_bots[i].set_physics_process(true)

func vestir(i: int) -> void:
	var p := peleadores[i]
	p.poner_estilo(plantel[i].estilo)
	p.equipo = plantel[i].equipo
	p.nombre = PERSONAJES[p.estilo]

# Si hay dos bots con el mismo personaje, el segundo es "Rulo 2".
func _renombrar() -> void:
	var veces := {}
	for i in peleadores.size():
		var p := peleadores[i]
		if red.es_humano(i) or not p.activo:
			continue
		if campana.activa and i >= Campana.HEROES:
			break
		var n: String = PERSONAJES[p.estilo]
		veces[n] = veces.get(n, 0) + 1
		p.nombre = n if veces[n] == 1 else "%s %d" % [n, veces[n]]

# Cambios hechos en el menú. En línea, cada uno elige su personaje y quien hace de servidor, los equipos y los bots.
func cambiar_lugar(i: int, estilo: String, equipo: int) -> void:
	var p := peleadores[i]
	if campana.activa: # ahí son un solo equipo, y Carcajada es el villano
		equipo = plantel[i].equipo
		if estilo == "P8":
			hud.aviso("En la campaña Carcajada juega para él mismo", 3.0)
			return
	if red.es_cliente():
		if es_mio(p):
			var k := mios().find(p)
			plantel[k].estilo = estilo
			red.pedir_cambio.rpc_id(1, estilo, equipo, k)
		return
	p.equipo = 1 if campana.activa else equipo
	plantel[i].equipo = equipo
	if not p.externo:
		p.poner_estilo(estilo)
		plantel[i].estilo = estilo
		_renombrar()
	red.mandar_plantel()

# Los vehículos del mapa, en el mismo orden en todas las PCs.
func _armar_vehiculos() -> void:
	for a in autos:
		a.vaciar()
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
	ruedas.use_colors = true
	ruedas.mesh = Chapa.malla("rueda").mesh
	ruedas.instance_count = maxi(1, lista.size() * 4)
	for i in ruedas.instance_count:
		ruedas.set_instance_transform(i, Rompibles.NADA)
		ruedas.set_instance_color(i, Color.WHITE)
	_nodo_ruedas.multimesh = ruedas
	for v in lista:
		var a: Auto
		match v[0]:
			Auto.Clase.BICI: a = Bici.new()
			Auto.Clase.HELICOPTERO: a = Helicoptero.new()
			Auto.Clase.MOTO_AGUA: a = MotoAgua.new()
			Auto.Clase.LANCHA, Auto.Clase.YATE, Auto.Clase.YATE_GRANDE: a = Barco.new()
			Auto.Clase.BUGGY: a = Buggy.new()
			Auto.Clase.CAMION: a = Camion.new()
			Auto.Clase.HALCON, Auto.Clase.PLATILLO, Auto.Clase.MADRE: a = Nave.new()
			Auto.Clase.DINO: a = Dino.new()
			Auto.Clase.MOTO_GP: a = MotoGP.new()
			Auto.Clase.EXCAVADORA, Auto.Clase.DEMOLEDORA, Auto.Clase.APLANADORA: a = Pesada.new()
			Auto.Clase.COHETE: a = Cohete.new()
			Auto.Clase.VACA, Auto.Clase.CHANCHO: a = Animal.new()
			Auto.Clase.ELEVADOR: a = Elevador.new()
			Auto.Clase.GIGANTE: a = Gigante.new()
			_: a = Auto.new()
		a.partida = self
		a.clase = v[0]
		a.lugar = v[1]
		a.giro_inicial = v[2]
		a.primera_rueda = autos.size() * 4
		if a is Elevador and v.size() > 3:
			a.viaje = v[3]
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
	_insignias.instance_count = Campana.TODOS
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
		var se_ve := p != local and p.equipo > 0 and p.vivo() and p.is_visible_in_tree() and not campana.es_actor(p)
		_insignias.set_instance_transform(i, Transform3D(Basis.IDENTITY, p.global_position + Vector3.UP * (p.alto() + 0.3)) if se_ve else Rompibles.NADA)
		_insignias.set_instance_color(i, COLORES[p.equipo])

func elegir_local(i: int) -> void:
	local.primera = false
	local.encima = false
	local = peleadores[i]
	jugador.p = local

# --- Opciones ---

# Con qué calidad arranca la automática. Las sombras cuestan más de la mitad del cuadro: solo con placa de video.
func _nivel_inicial() -> int:
	var cpu := OS.get_processor_name().to_lower()
	if "celeron" in cpu or "pentium" in cpu or "atom" in cpu:
		return 1
	return 2 if "intel" in RenderingServer.get_video_adapter_name().to_lower() else 3

func poner_calidad(c: int) -> void:
	calidad = clampi(c, -1, CALIDADES.size() - 1)
	_aplicar_nivel(calidad if calidad >= 0 else _nivel_inicial())

func _aplicar_nivel(n: int) -> void:
	nivel = n
	_medidos = 0
	_t_medida = -3.0 # recién cambiado: que se acomode antes de medir
	get_viewport().scaling_3d_scale = CALIDADES[n].escala
	poner_sombras(n == 3)

func nombre_calidad() -> String:
	return CALIDADES[nivel].nombre + (" (automática)" if calidad < 0 else "")

# En automática, si no llega a 50 FPS por 3 segundos baja un escalón.
func _cuidar_fps(delta: float) -> void:
	if calidad >= 0 or nivel == 0 or red.dedicado or DisplayServer.get_name() == "headless" or not get_window().has_focus() or (hud.panel_abierto() and not prueba.activa):
		_t_medida = minf(_t_medida, 0.0)
		_medidos = 0
		return
	_t_medida += delta
	if _t_medida < 0.0:
		return
	_medidos += 1
	if _t_medida < 3.0:
		return
	var fps := _medidos / _t_medida
	_t_medida = 0.0
	_medidos = 0
	if fps < FPS_MINIMO:
		_aplicar_nivel(nivel - 1)
		guardar_opciones()
		if prueba.activa:
			prueba.recomenzar()
		else:
			hud.aviso("Bajé la calidad a %s para que vaya más fluido" % CALIDADES[nivel].nombre, 3.0)

func _leer_opciones() -> void:
	nivel = _nivel_inicial()
	for i in LUGARES:
		plantel.append({"estilo": PERSONAJES.keys()[i], "equipo": 1 + i % 2})
	var c := ConfigFile.new()
	if c.load(OPCIONES) == OK:
		cantidad_bots = clampi(int(c.get_value("juego", "bots", 3)), 0, LUGARES - 1)
		con_equipos = bool(c.get_value("juego", "equipos", false))
		for i in LUGARES:
			var e := str(c.get_value("plantel", "estilo%d" % i, plantel[i].estilo))
			if PERSONAJES.has(e):
				plantel[i].estilo = e
			plantel[i].equipo = clampi(int(c.get_value("plantel", "equipo%d" % i, plantel[i].equipo)), 1, 2)
		dificultad = clampi(int(c.get_value("juego", "dificultad", 0)), 0, 2)
		rota_costado = bool(c.get_value("costado", "rota", false))
		en_casa = clampi(int(c.get_value("costado", "en_casa", 1)), 1, Costado.MAXIMO)
		for k in Costado.MAXIMO:
			controles[k] = clampi(int(c.get_value("costado", "control%d" % k, controles[k])), 0, Costado.NOMBRES.size() - 1)
		mapa_elegido = int(c.get_value("juego", "mapa", -1))
		if mapa_elegido != Mapa.ROBOT:
			mapa_elegido = clampi(mapa_elegido, -1, Mapa.LISTA.size() - 1)
		sorpresas = clampi(int(c.get_value("juego", "sorpresas", 1)), 0, 2)
		robot_persona = bool(c.get_value("juego", "robot_persona", false))
		calidad = clampi(int(c.get_value("juego", "calidad", -1)), -1, CALIDADES.size() - 1)
		nivel = calidad if calidad >= 0 else clampi(int(c.get_value("juego", "nivel", nivel)), 0, nivel)
		Sonidos.con_musica = bool(c.get_value("juego", "musica", true))
		Modelo.poner_borde(bool(c.get_value("juego", "borde", true)))
		mando.modo = clampi(int(c.get_value("joystick", "modo", 0)), 0, 2) as Mando.Modo
		mando.velocidad = clampi(int(c.get_value("joystick", "velocidad", 1)), 0, 2)
		mando.invertido = bool(c.get_value("joystick", "invertido", false))
		mando.ayuda = bool(c.get_value("joystick", "ayuda", true))
		mando.vibra = bool(c.get_value("joystick", "vibra", true))
		mando.pie = Mando.leer(c.get_value("joystick", "pie", {}), Mando.PIE)
		mando.manejar = Mando.leer(c.get_value("joystick", "manejar", {}), Mando.MANEJO)
		mando.despejar_menu()

func guardar_opciones() -> void:
	var c := ConfigFile.new()
	c.set_value("juego", "bots", cantidad_bots)
	c.set_value("juego", "dificultad", dificultad)
	c.set_value("juego", "equipos", campana._antes.equipos if campana.activa and campana._antes else con_equipos)
	for i in LUGARES:
		c.set_value("plantel", "estilo%d" % i, plantel[i].estilo)
		c.set_value("plantel", "equipo%d" % i, plantel[i].equipo)
	c.set_value("juego", "mapa", mapa_elegido)
	c.set_value("juego", "sorpresas", sorpresas)
	c.set_value("juego", "robot_persona", robot_persona)
	c.set_value("juego", "calidad", calidad)
	c.set_value("costado", "en_casa", en_casa)
	c.set_value("costado", "rota", rota_costado)
	for k in Costado.MAXIMO:
		c.set_value("costado", "control%d" % k, controles[k])
	c.set_value("juego", "nivel", nivel)
	c.set_value("juego", "musica", Sonidos.con_musica)
	c.set_value("juego", "borde", Modelo.borde_activo)
	for k in ["modo", "velocidad", "invertido", "ayuda", "vibra", "pie", "manejar"]:
		c.set_value("joystick", k, mando.get(k))
	c.save(OPCIONES)

# --- Mapa ---

func poner_mapa(i: int) -> void:
	numero_mapa = i if Mapa.existe(i) else 1
	for a in autos:
		a.vaciar()
	if mapa:
		mapa.free()
	mapa = Mapa.crear(numero_mapa)
	add_child(mapa)
	move_child(mapa, 0)
	mapa.sombras(con_sombras)
	rompibles.armar(mapa.piezas)
	_armar_vehiculos()
	jugador.camara.far = mapa.lejos
	campana.cambio_mapa(numero_mapa)
	lado.prender(mapa.costado)
	if not hud.panel_abierto() and not prueba.activa:
		poner_mouse()
	for k in range(lugares(), peleadores.size()): # los que sobran al volver a la partida común
		if peleadores[k].activo:
			peleadores[k].poner_activo(false)
	_t_medida = -4.0
	_medidos = 0
	efectos.sangre.limpiar()
	var sueltas: Array[RID] = []
	for p in rompibles.piezas:
		if p.dato("mueve") or p.tipo in [Pieza.T.CABLE, Pieza.T.TANQUE] or (mapa.costado and p.tam.y > 1.0): # de costado no hay por dónde rodear un vidrio: lo rompen
			sueltas.append(p.get_rid())
	for b: StaticBody3D in mapa.portones.values(): # se van a abrir: que no corten los caminos
		sueltas.append(b.get_rid())
	if not red.es_cliente():
		rutas.armar(mapa, sueltas, numero_mapa)
	acomodar_extras()
	if red.modo == Red.Modo.SERVIDOR:
		red.mapa.rpc(numero_mapa)
		campana._mandar()

func elegir_mapa(i: int) -> void:
	mapa_elegido = i
	if campana.activa:
		return
	if i >= 0 and i != numero_mapa:
		poner_mapa(i)
		reiniciar()
		pausar_bots(not red.en_linea())

func poner_sombras(si: bool) -> void:
	con_sombras = si
	mapa.sombras(si)

# --- Varios jugadores en esta PC (solo de costado) ---

func mios() -> Array[Peleador]:
	var r: Array[Peleador] = [local]
	for i in extras:
		r.append(peleadores[i])
	return r

func es_mio(p: Peleador) -> bool:
	return p == local or (not extras.is_empty() and extras.has(peleadores.find(p)))

func poner_en_casa(n: int) -> void:
	en_casa = clampi(n, 1, Costado.MAXIMO)
	if en_casa == 1:
		controles[0] = Costado.C.MOUSE
	elif controles[0] == Costado.C.MOUSE:
		controles[0] = Costado.C.WASD
	acomodar_extras()

# Le da un lugar a cada jugador de más, o se lo saca. En la partida de otro, se lo pide al que la creó.
func acomodar_extras() -> void:
	var faltan := en_casa - 1 if mapa.costado and not red.dedicado else 0
	if red.es_cliente():
		if faltan > 0 or extras:
			extras.clear() # hasta que contesten
			for i in peleadores.size():
				peleadores[i].externo = peleadores[i] != local
			var estilos := PackedStringArray()
			for k in faltan:
				estilos.append(plantel[k + 1].estilo)
			red.pedir_extras.rpc_id(1, estilos)
		return
	if extras.size() == faltan:
		return
	while extras.size() > faltan:
		var i: int = extras.pop_back()
		peleadores[i].soltar_ordenes()
		vestir(i)
	while extras.size() < faltan:
		var i := lugar_libre()
		if i < 0:
			break
		extras.append(i)
		peleadores[i].soltar_ordenes()
		peleadores[i].nombre = "Jugador %d" % (extras.size() + 1)
	repartir()
	pausar_bots(hud.panel_abierto() and not red.en_linea())
	red.mandar_plantel()

# Un lugar para una persona: primero uno vacío, si no el de un bot.
func lugar_libre() -> int:
	var lugar := -1
	for i in cupos():
		if not red.es_humano(i) and (lugar < 0 or (peleadores[lugar].activo and not peleadores[i].activo)):
			lugar = i
	return lugar

# El que viene en la rotación, sin mezclar los de costado con los otros. El Patio queda para elegirlo a mano.
func mapa_siguiente() -> int:
	if mapa.costado:
		return Mapa.DE_COSTADO + (numero_mapa - Mapa.DE_COSTADO + 1) % (Mapa.LISTA.size() - Mapa.DE_COSTADO)
	return 1 + numero_mapa % (Mapa.DE_COSTADO - 1)

# Los lugares sin una persona los ocupa un bot, hasta la cantidad elegida.
func repartir() -> void:
	if red.es_cliente():
		return
	if campana.activa:
		for i in Campana.HEROES:
			if not peleadores[i].activo:
				peleadores[i].poner_activo(true)
		_renombrar()
		return
	var quedan := maxi(4, cantidad_bots + 1) if prueba.activa else cantidad_bots
	for i in peleadores.size():
		var si := red.es_humano(i)
		if not si and i < LUGARES and quedan > 0:
			quedan -= 1
			si = true
		if peleadores[i].activo != si:
			peleadores[i].poner_activo(si)
	_renombrar()

# --- Combate ---

func atacantes(o: Peleador, menos: Bot) -> int:
	var n := 0
	for b in _bots:
		if b != menos and b.is_physics_processing() and b.atacando == o:
			n += 1
	return n

func es_persona(p: Peleador) -> bool:
	return not prueba.activa and red.es_humano(peleadores.find(p))

# En la campaña los enemigos usan la dificultad de la campaña, le peguen a quien le peguen.
func nivel_bots(b: Peleador, contra_persona: bool) -> Dictionary:
	if campana.activa and b.equipo == 2:
		return campana.nivel()
	return Bot.NIVELES[dificultad if contra_persona else 2]

func factor_dano(autor: Peleador, victima: Peleador) -> float:
	if campana.activa:
		if autor.equipo == 2:
			return autor.rol.get("dano", 1.0) * campana.nivel().dano
		return 1.0 if es_persona(autor) else 0.6 # los compañeros ayudan, pero no hacen todo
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

func explotar(pos: Vector3, radio: float, dano: int, autor: Peleador, escala := 1.0) -> void:
	ver_explosion(pos, escala)
	if red.modo == Red.Modo.SERVIDOR:
		red.explosion.rpc(pos, escala)
	rompibles.explotar(pos, radio, dano, autor)
	objetos.explotar(pos, radio, dano, autor)
	campana.explotar(pos, radio, dano, autor)
	for a in autos:
		if a is Gigante:
			if autor != a.conductor or autor == null and a.accion == Gigante.A.NADA: # las suyas no lo lastiman
				a.explotar(pos, radio, dano, autor)
			continue
		var lejos := a.global_position.distance_to(pos)
		if lejos < radio: # vuela por el aire, esté entero o roto
			var fuerza := (1.0 - lejos / radio) * dano / 85.0 / a.masa
			var d := a.global_position + Vector3.UP - pos
			a.impulso((Vector3(d.x, 0, d.z).normalized() * 11.0 + Vector3.UP * 7.0) * minf(fuerza, 1.6), pos)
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
		red.explosion.rpc(pos, 1.0)

func ver_explosion(pos: Vector3, escala := 1.0) -> void:
	efectos.explosion(pos, escala)
	sonidos.en("explosion", pos)
	if escala > 2.0:
		sonidos.en("derrumbe", pos)
	jugador.sacudir(pos, minf(1.6, escala), 25.0 * escala)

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
	if p.con_mochila(): # volando también se agarra lo que hay cerca
		var hay := objetos.para_agarrar(p)
		if hay:
			objetos.agarrar(p, hay, true)
			return
	if p.auto:
		p.auto.bajar(p)
		return
	if not p.vivo() or p.poder: # con poderes no usa armas ni vehículos
		return
	var o := objetos.para_agarrar(p)
	if o:
		objetos.agarrar(p, o, true)
	else:
		var a := vehiculo_cerca(p)
		if a:
			a.subir(p)
		else:
			dar_mochila(p)

# En el mapa del robot, cada persona aparece con la mochila puesta, y con E se la saca o se la vuelve a poner.
func dar_mochila(p: Peleador) -> void:
	if not mapa.mochila_libre or red.es_cliente() or not es_persona(p) or not p.activo or p.auto or p.poder:
		return
	for a in autos:
		if a is Cohete and a.conductor == null:
			a.reponer()
			a.global_position = p.global_position + Vector3.UP * 0.05
			a.rumbo = p.giro
			a.subir(p)
			a.reset_physics_interpolation()
			return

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

func limpiar_mapa() -> void:
	for a in autos:
		a.vaciar()
		a.reponer()
	rompibles.reiniciar()
	if red.modo == Red.Modo.SERVIDOR:
		red.rompibles.rpc(rompibles.empaquetar(), rompibles.empaquetar_zonas())
	objetos.reiniciar()
	misiles.reiniciar()

func reiniciar(sigue := false) -> void:
	hud.premios([])
	if red.modo == Red.Modo.SERVIDOR:
		red.premios.rpc([])
	tiempo = DURACION_ROBOT if mapa.gigante else DURACION
	terminada = false
	limpiar_mapa()
	sorpresa.empezar(sigue)
	for i in peleadores.size():
		peleadores[i].bajas = 0
		peleadores[i].muertes = 0
		peleadores[i].cuenta = {}
		var donde := mapa.apariciones[i % mapa.apariciones.size()]
		peleadores[i].aparecer(donde + Vector3(0.9, 0, 0) * floorf(i / float(mapa.apariciones.size())))
		var hacia := mapa.centro - donde
		peleadores[i].giro = atan2(-hacia.x, -hacia.z)
		peleadores[i].inclinacion = 0.0
	if robot():
		_empezar_robot()

# --- Todos contra el robot ---

func robot() -> Gigante:
	return autos[-1] as Gigante if mapa.gigante and autos else null

func _empezar_robot() -> void:
	var g := robot()
	var gente := peleadores.filter(func(p): return p.activo and es_persona(p))
	var bots := peleadores.filter(func(p): return p.activo).size() - gente.size()
	if robot_persona and gente.size() + bots > 1 and gente:
		var p: Peleador = gente[_turno % gente.size()]
		_turno += 1
		gente.erase(p)
		if p.auto:
			p.auto.bajar(p)
			p.paracaidas = false
		g.subir(p)
		avisar("El robot lo maneja: %s. ¡Los demás, a bajarlo!" % p.nombre, 5.0)
	else:
		avisar("¡Llegó El Tostatrón! Rómpanle las dos rodillas y tírenle al pecho", 6.0)
	g.dureza = maxf(0.6, 0.35 + gente.size() * 0.45 + bots * 0.2)

func gano_robot(si: bool, _autor: Peleador = null) -> void:
	terminada = true
	_reinicio = 11.0
	var lista := Risas.premios(peleadores.filter(func(p): return p.activo))
	hud.premios(lista)
	if red.modo == Red.Modo.SERVIDOR:
		red.premios.rpc(lista)
	var c := robot().conductor
	if si:
		avisar("Se acabó el tiempo: ganó %s. Otra vez en 11 s" % (c.nombre if c else "El Tostatrón"), 11.0)
	else:
		var g := peleadores[0]
		for p in peleadores:
			if p.bajas > g.bajas:
				g = p
		avisar("¡LO HICIERON CHATARRA! El que más le pegó: %s. Otra vez en 11 s" % g.nombre, 11.0)
		_festejar(peleadores.filter(func(p): return p.auto == null))

func mejor_aparicion(quien: Peleador) -> Vector3:
	if campana.activa:
		return campana.aparicion(quien)
	var mejor := mapa.apariciones[0]
	var record := -1.0
	for punto in mapa.apariciones: # lejos de los rivales, pero no en la otra punta del mapa
		var cerca := INF
		for o in peleadores:
			if o != quien and o.vivo() and o.visible and not o.aliado(quien):
				cerca = minf(cerca, punto.distance_to(o.global_position))
		if robot():
			cerca = punto.distance_to(robot().global_position)
		cerca = minf(cerca, 45.0) - (maxf(0.0, cerca - 60.0) * 0.5 if cerca < 1000.0 else 0.0) + randf() * 6.0
		if cerca > record:
			record = cerca
			mejor = punto
	return mejor

func anotar_baja(autor: Peleador, victima: Peleador) -> void:
	if autor == victima: # se voló a sí mismo
		autor = null
	if autor and autor != victima:
		autor.bajas += 1
	var causa := victima.muerte % 10
	Risas.anotar(autor, victima, causa)
	hud.baja(autor.nombre if autor else "", victima.nombre, causa)
	sonidos.baja(autor, victima)
	if red.modo == Red.Modo.SERVIDOR:
		red.baja.rpc(peleadores.find(autor), peleadores.find(victima), causa)
	if autor and not terminada and not campana.activa and not es_persona(autor) and randf() < 0.3:
		autor.set_meta("festeja", 0.5) # ver bot.gd
	if autor and not mapa.gigante and (puntos(autor.equipo) >= META_EQUIPO if con_equipos else autor.bajas >= META_BAJAS) and not prueba.activa and not campana.activa:
		_terminar()

func puntos(equipo: int) -> int:
	var n := 0
	for p in peleadores:
		if p.activo and p.equipo == equipo:
			n += p.bajas
	return n

func _terminar() -> void:
	if robot():
		gano_robot(true)
		return
	terminada = true
	_reinicio = 9.0
	var lista := Risas.premios(peleadores.filter(func(p): return p.activo))
	hud.premios(lista)
	if red.modo == Red.Modo.SERVIDOR:
		red.premios.rpc(lista)
	if con_equipos:
		var a := puntos(1)
		var r := puntos(2)
		avisar(("Empate %d a %d" % [a, r] if a == r else "Ganó el equipo %s %d a %d" % ["azul" if a > r else "rojo", maxi(a, r), mini(a, r)]) + ". Nueva ronda en 9 s", 9.0)
		if a != r:
			_festejar(peleadores.filter(func(p): return p.equipo == (1 if a > r else 2)))
		return
	var g := peleadores[0]
	for p in peleadores:
		if p.bajas > g.bajas:
			g = p
	avisar("Ganó %s con %d kills. Nueva ronda en 9 s" % [g.nombre, g.bajas], 9.0)
	_festejar([g])

func _festejar(quienes: Array) -> void:
	for p in quienes:
		if p.activo and p.vivo() and p.auto == null and not p.poder and p.is_on_floor():
			p.imponer(Peleador.E.BAILE, Vector3.ZERO)
			p.bailarin = 0.0

# Una muerte graciosa: su sonido, en todas las PCs.
func risa(p: Peleador) -> void:
	ver_risa(p, p.muerte % 10)
	if red.modo == Red.Modo.SERVIDOR:
		red.risa.rpc(peleadores.find(p), p.muerte % 10)

func ver_risa(p: Peleador, causa: int) -> void:
	var s := Risas.sonido(causa)
	if s:
		sonidos.en(s, p.pecho())

# La física va a 60 pasos por segundo y el monitor a otro ritmo: sin esto se ven cuadros repetidos. Se suaviza el cuerpo;
# lo que lleva adentro se acomoda en cada cuadro, y no hace falta.
static func suavizar(n: Node3D) -> void:
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	n.child_entered_tree.connect(func(h: Node): h.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF)

# En la partida de otro, a los demás y a los vehículos ya los mueve la red en cada cuadro.
func _ver_suave() -> void:
	var cliente := red.es_cliente()
	for p in peleadores:
		_suave(p, not cliente or es_mio(p) and p.auto == null and p.estado != Peleador.E.MONTADO)
	for a in autos:
		_suave(a, not cliente)

func _suave(n: Node3D, si: bool) -> void:
	var modo := Node.PHYSICS_INTERPOLATION_MODE_ON if si else Node.PHYSICS_INTERPOLATION_MODE_OFF
	if n.physics_interpolation_mode != modo:
		n.physics_interpolation_mode = modo
		n.reset_physics_interpolation()

func _process(delta: float) -> void:
	_ver_suave()
	_ver_insignias()
	_cuidar_fps(delta)
	if red.es_cliente() or campana.activa:
		return
	if terminada:
		_reinicio -= delta
		if _reinicio <= 0.0:
			if rota_costado if mapa.costado else mapa_elegido < 0:
				poner_mapa(mapa_siguiente())
			reiniciar(true)
			if sorpresa.cual == Sorpresa.C.NADA:
				avisar("Mapa: " + Mapa.nombre_de(numero_mapa), 3.0)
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
	poner_mouse()

func poner_mouse() -> void:
	if mapa.costado: # el cursor es la mira
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED if lado.usa_mouse() else Input.MOUSE_MODE_HIDDEN
	else:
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
				abrir_panel()
		KEY_F11:
			var llena := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if llena else DisplayServer.WINDOW_MODE_FULLSCREEN)
		KEY_F6:
			if not prueba.activa:
				poner_calidad(calidad + 1 if calidad < CALIDADES.size() - 1 else -1)
				guardar_opciones()
				hud.aviso("Calidad: " + nombre_calidad(), 2.0)
		KEY_F5:
			if not prueba.activa and not red.en_linea() and not campana.activa:
				_empezar_prueba()
		KEY_F1:
			if not prueba.activa:
				_mostrar_panel()
				hud.menu.abrir("controles")
		KEY_F2:
			if not prueba.activa:
				_mostrar_panel()
				hud.abrir_menu()
		KEY_ENTER, KEY_KP_ENTER:
			if hud.panel_abierto() and get_viewport().gui_get_focus_owner() == null:
				jugar()

func abrir_panel() -> void:
	_mostrar_panel()
	hud.ayuda()

func _mostrar_panel() -> void:
	if not red.en_linea():
		pausar_bots(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
