class_name Mando
extends Node
# Joystick: para jugar, y para usar todo el menú sin mouse ni teclado.
# En automático manda lo último que se tocó. Las órdenes terminan en las mismas variables del Peleador que con el
# teclado, así que online no cambia nada.
enum Modo { AUTO, TECLADO, JOYSTICK }
const MUERTA := 0.2 # los sticks gastados no vuelven justo al centro
const GIRO := 3.3 # radianes por segundo con la palanca a fondo
const LENTITUD := [0.65, 1.0, 1.5]
const XBOX := {"A": "A", "B": "B", "X": "X", "Y": "Y", "LB": "LB", "RB": "RB", "LT": "LT", "RT": "RT", "START": "Start", "BACK": "Back"}
const PLAY := {"A": "Cruz", "B": "Círculo", "X": "Cuadrado", "Y": "Triángulo", "LB": "L1", "RB": "R1", "LT": "L2", "RT": "R2", "START": "Options", "BACK": "Share"}
# Los gatillos se numeran como si fueran dos botones más.
const LT := 100
const RT := 101
# Lo que se puede personalizar: acción -> [botón de fábrica, qué hace]. Start no se usa: en algunos joysticks llega
# junto con el gatillo izquierdo, y al apuntar se abría el menú.
const NADA := -1 # acción sin botón
const PIE := {"atacar": [RT, "Pegar o disparar"], "apuntar": [LT, "Apuntar o bloquear"], "saltar": [JOY_BUTTON_A, "Saltar"], "rodar": [JOY_BUTTON_B, "Rodar o tackle"],
	"recargar": [JOY_BUTTON_X, "Recargar"], "usar": [JOY_BUTTON_Y, "Agarrar o subirse"], "siguiente": [JOY_BUTTON_RIGHT_SHOULDER, "Cambiar de arma"], "gancho": [JOY_BUTTON_LEFT_SHOULDER, "Gancho"],
	"correr": [JOY_BUTTON_LEFT_STICK, "Correr"], "agachar": [JOY_BUTTON_RIGHT_STICK, "Agacharse"], "golpes": [JOY_BUTTON_DPAD_LEFT, "Golpes / menos zoom"], "pistola": [NADA, "Elegir pistola"],
	"grande": [JOY_BUTTON_DPAD_RIGHT, "Arma grande / más zoom"], "soltar": [JOY_BUTTON_DPAD_DOWN, "Tirar el arma"], "menu": [JOY_BUTTON_DPAD_UP, "Abrir el menú"], "reaparecer": [JOY_BUTTON_BACK, "Reaparecer (mantener)"]}
const MANEJO := {"acelerar": [RT, "Acelerar"], "frenar": [LT, "Frenar y atrás"], "atacar": [JOY_BUTTON_RIGHT_SHOULDER, "Disparar o trabajar"], "apuntar": [JOY_BUTTON_LEFT_SHOULDER, "Apuntar"],
	"saltar": [JOY_BUTTON_A, "Saltar, subir o freno"], "bajar": [JOY_BUTTON_B, "Willy o bajar"], "usar": [JOY_BUTTON_Y, "Bajarse"], "adelante": [JOY_BUTTON_RIGHT_STICK, "Mirar adelante"],
	"recargar": [JOY_BUTTON_X, "Recargar"], "golpes": [JOY_BUTTON_DPAD_LEFT, "Elegir golpes"], "pistola": [NADA, "Elegir pistola"], "grande": [JOY_BUTTON_DPAD_RIGHT, "Elegir arma grande"],
	"reaparecer": [JOY_BUTTON_BACK, "Reaparecer (mantener)"]}
var partida: Partida
var modo := Modo.AUTO
var velocidad := 1 # de la cámara
var invertido := false
var ayuda := true # para apuntar
var vibra := true
var pie := de_fabrica(PIE) # acción -> botón
var manejar := de_fabrica(MANEJO)
var espera := [] # [mapa, acción] que está esperando que toquen un botón
var _gatillos := {LT: false, RT: false}
var _soltar_cruz := false
var activo := false # se está jugando con joystick
var corre := false
var agacha := false
var _disp := 0
var _con_foco := true
var _sel: Control # botón marcado en el menú
var _marco: Panel
var _teclado: PanelContainer # para escribir el nombre y el código
var _escribe: LineEdit
var _muestra: Label
var _t_repite := 0.0
var _yendo := Vector2.ZERO
var _acelera := 0.0

func _ready() -> void:
	process_priority = -8
	var j := Input.get_connected_joypads()
	if j:
		_disp = j[0]
	Input.joy_connection_changed.connect(_enchufe)
	_marco = Panel.new()
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.set_border_width_all(4)
	s.set_corner_radius_all(10)
	s.border_color = Color.WHITE
	_marco.add_theme_stylebox_override("panel", s)
	_marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marco.z_index = 20
	_marco.hide()
	partida.hud.menu.add_child(_marco)
	poner_modo(modo)

func _notification(que: int) -> void: # con el juego atrás de otra ventana no hace caso
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_con_foco = false
	elif que == NOTIFICATION_APPLICATION_FOCUS_IN:
		_con_foco = true

static func de_fabrica(acciones: Dictionary) -> Dictionary:
	var r := {}
	for a in acciones:
		r[a] = acciones[a][0]
	return r

# Lo guardado en la PC. Si le falta algo o repite un botón, quedan los de fábrica.
static func leer(guardado: Variant, acciones: Dictionary) -> Dictionary:
	if not guardado is Dictionary:
		return de_fabrica(acciones)
	var g: Dictionary = guardado.duplicate()
	if acciones.has("menu") and not g.has("menu"): # guardado antes de que el menú se pudiera cambiar
		g["menu"] = acciones.menu[0]
		for a in g:
			if a != "menu" and g[a] == g.menu:
				g[a] = NADA
	var r := {}
	for a in acciones:
		var b: Variant = g.get(a)
		if not b is int or (b != NADA and (not _sirve(b) or b in r.values())) or (b == NADA and a == "menu"):
			return de_fabrica(acciones)
		r[a] = b
	return r

# El menú se abre también manejando: ahí su botón no puede hacer otra cosa.
func despejar_menu() -> void:
	var otra: Variant = manejar.find_key(pie.menu)
	if otra != null:
		manejar[otra] = NADA

static func _sirve(b: int) -> bool:
	return b in [LT, RT] or (b >= JOY_BUTTON_A and b <= JOY_BUTTON_DPAD_RIGHT and b not in [JOY_BUTTON_START, JOY_BUTTON_GUIDE])

# Si otra acción ya usaba ese botón, se queda con el que tenía esta.
func _cambiar(b: int) -> void:
	var mapa: Dictionary = espera[0]
	var accion: String = espera[1]
	if not _sirve(b) or (b == pie.menu and (is_same(mapa, manejar) or mapa[accion] == NADA)): # nunca queda sin menú
		return
	espera = []
	var otra: Variant = mapa.find_key(b)
	if otra != null:
		mapa[otra] = mapa[accion]
	mapa[accion] = b
	despejar_menu()
	partida.guardar_opciones()
	_soltar_cruz = true
	partida.hud.menu.ver_botones()

func fabrica() -> void:
	espera = []
	pie = de_fabrica(PIE)
	manejar = de_fabrica(MANEJO)
	partida.guardar_opciones()
	partida.hud.menu.ver_botones()

func poner_modo(m: int) -> void:
	modo = m as Modo
	activo = modo == Modo.JOYSTICK
	corre = false
	agacha = false

func conectado() -> bool:
	return Input.get_connected_joypads().has(_disp)

func cual() -> String:
	if not conectado():
		return "No hay ningún joystick conectado."
	return "Conectado: " + Input.get_joy_name(_disp) + ("" if Input.is_joy_known(_disp) else "  (no lo conozco: los botones pueden salir cambiados)")

func _enchufe(d: int, puesto: bool) -> void:
	if puesto:
		if not conectado():
			_disp = d
		if modo != Modo.TECLADO:
			partida.hud.aviso("Joystick conectado", 2.5)
	elif d == _disp:
		var jugaba := activo
		if modo == Modo.AUTO:
			activo = false
		var j := Input.get_connected_joypads()
		if j:
			_disp = j[0]
		elif jugaba and not partida.hud.panel_abierto() and not partida.prueba.activa:
			partida.abrir_panel()
			partida.hud.aviso("Se desconectó el joystick", 4.0)
	partida.hud.menu.ver()

# --- Leer ---

func _usar(d: int) -> bool:
	if modo == Modo.TECLADO or not _con_foco:
		return false
	if not activo:
		activo = true
		partida.hud.menu.ver()
	_disp = d
	return true

func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton:
		if e.pressed:
			_pulsar(e.button_index, e.device)
	elif e is InputEventJoypadMotion:
		if e.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			var g := LT if e.axis == JOY_AXIS_TRIGGER_LEFT else RT
			if e.axis_value > 0.5 and not _gatillos[g]:
				_gatillos[g] = true
				_pulsar(g, e.device)
			elif e.axis_value < 0.3:
				_gatillos[g] = false
		elif absf(e.axis_value) > 0.5:
			_usar(e.device)
	elif activo and modo == Modo.AUTO and (e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 6.0)):
		activo = false
		corre = false
		agacha = false
		partida.hud.menu.ver()

func _pulsar(b: int, d: int) -> void:
	if espera and _con_foco and partida.hud.panel_abierto():
		_cambiar(b)
	elif _usar(d):
		_boton(b)

func _palanca(x: JoyAxis, y: JoyAxis) -> Vector2:
	var v := Vector2(Input.get_joy_axis(_disp, x), Input.get_joy_axis(_disp, y))
	var l := v.length()
	return Vector2.ZERO if l < MUERTA else v / l * minf(1.0, (l - MUERTA) / (0.95 - MUERTA))

func _vale() -> bool:
	return activo and _con_foco

func aprieta(b: int) -> bool:
	return fuerza(b) > 0.25

# Un gatillo aprieta de a poco; un botón, todo o nada.
func fuerza(b: int) -> float:
	if b in [LT, RT]:
		return gatillo(b == RT)
	return float(_vale() and Input.is_joy_button_pressed(_disp, b as JoyButton))

func gatillo(derecho: bool) -> float:
	return clampf((Input.get_joy_axis(_disp, JOY_AXIS_TRIGGER_RIGHT if derecho else JOY_AXIS_TRIGGER_LEFT) - 0.12) / 0.8, 0.0, 1.0) if _vale() else 0.0

# Va al volante de algo que acelera: los gatillos son los pedales. En el helicóptero disparan.
func pedales(p: Peleador) -> bool:
	return p.auto != null and p.auto.conductor == p and not p.auto is Helicoptero and not p.con_mochila()

func mover(p: Peleador) -> Vector2:
	if not _vale():
		return Vector2.ZERO
	var v := _palanca(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
	v.y = -v.y
	if v.length() < 0.35 or p.auto:
		corre = false
	if p.auto or p.nadando or corre:
		agacha = false
	if pedales(p):
		if not p.auto is Cohete and absf(v.y) < 0.6: # que doblar no acelere sin querer
			v.y = 0.0
		v.y = clampf(v.y + fuerza(manejar.acelerar) - fuerza(manejar.frenar), -1.0, 1.0)
	return v

func ataca(p: Peleador) -> bool:
	return aprieta(manejar.atacar if pedales(p) else pie.atacar)

func apunta(p: Peleador) -> bool:
	return aprieta(manejar.apuntar if pedales(p) else pie.apuntar)

func frena(p: Peleador) -> bool:
	return aprieta(manejar.saltar if pedales(p) else pie.saltar)

func reaparece(p: Peleador) -> bool:
	return aprieta(manejar.reaparecer if pedales(p) else pie.reaparecer)

func baja(p: Peleador) -> bool:
	if pedales(p):
		return aprieta(manejar.bajar)
	return aprieta(pie.rodar) if p.auto or p.nadando or p.volando else agacha and _vale()

# --- Jugar ---

func _boton(b: int) -> void:
	var hud := partida.hud
	if partida.prueba.activa:
		if b == pie.menu or b == JOY_BUTTON_B:
			partida.prueba.cancelar()
			hud.ayuda()
		return
	if hud.panel_abierto():
		_boton_menu(b)
		return
	if b == pie.menu:
		_soltar_cruz = true
		partida.abrir_panel()
		return
	if partida.mapa.costado: # cada uno tiene su joystick: los lee costado.gd
		return
	if partida.campana.en_cine:
		if b == JOY_BUTTON_A:
			partida.campana.pedir_salto()
		return
	var p := partida.local
	var accion: Variant = (manejar if pedales(p) else pie).find_key(b)
	if p.en_mira() and accion in ["grande", "golpes"]:
		partida.jugador.acercar(1 if accion == "grande" else -1)
		return
	match accion:
		"saltar":
			p.saltar = not p.adentro()
			agacha = false
		"rodar": p.rodar = p.auto == null and not p.volando
		"recargar": p.pide_recargar = true
		"usar": p.pide_auto = true
		"gancho": p.pide_gancho = p.auto == null
		"siguiente": p.slot_vecino(1)
		"correr": corre = p.auto == null and not corre
		"agachar", "adelante":
			if p.auto:
				partida.jugador.mirar_adelante()
			else:
				agacha = not agacha
		"golpes":
			if p.slot == 1 and p.auto == null: # ya tenía los puños: baila
				p.pide_baile = true
			p.elegir_slot(1)
		"pistola": p.elegir_slot(2)
		"grande": p.elegir_slot(3)
		"soltar": p.pide_soltar = p.auto == null

# Mueve la vista. Devuelve true si se tocó la palanca.
func mirar(p: Peleador, delta: float) -> bool:
	if not _vale():
		return false
	var v := _palanca(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
	var fuerza := v.length()
	var suave := v * fuerza # despacio cerca del centro, para afinar la puntería
	_acelera = move_toward(_acelera, 1.0 if fuerza > 0.92 else 0.0, delta * 3.0) # a fondo un rato, da vuelta más rápido
	var k: float = GIRO * LENTITUD[velocidad] * partida.jugador.lentitud()
	if ayuda:
		k *= _ayudar(p, delta, fuerza > 0.0)
	p.giro -= suave.x * k * (1.0 + 0.45 * _acelera) * delta
	p.inclinacion = clampf(p.inclinacion - suave.y * k * 0.6 * (-1.0 if invertido else 1.0) * delta, -1.2, 1.1)
	return fuerza > 0.0

# Con la mira cerca de un rival, la vista va más lenta; y si apunta o dispara, lo acompaña un poco. Devuelve el freno.
func _ayudar(p: Peleador, delta: float, mueve: bool) -> float:
	if not p.vivo() or p.al_volante() and not p.artilla() and not p.pilotea() or (Armas.LISTA[p.arma].melee and p.auto == null):
		return 1.0
	var desde := partida.jugador.camara.global_position
	var frente := Basis.from_euler(Vector3(p.inclinacion, p.giro, 0)) * Vector3.FORWARD
	var mejor: Peleador = null
	var menos := 0.14
	for o in partida.peleadores:
		if o == p or not o.vivo() or not o.visible or o.aliado(p) or o.adentro() or o.proteccion > 0.0:
			continue
		var d := o.pecho() - desde
		var l := d.length()
		if l < 2.0 or l > 70.0:
			continue
		var a := maxf(0.0, frente.angle_to(d) - 0.35 * o.escala / l) # el ancho del cuerpo no cuenta
		if a < menos:
			menos = a
			mejor = o
	if mejor == null:
		return 1.0
	var q := PhysicsRayQueryParameters3D.create(desde, mejor.pecho(), 1)
	if partida.get_world_3d().direct_space_state.intersect_ray(q):
		return 1.0
	var tira := gatillo(false) > 0.25 or gatillo(true) > 0.25 or aprieta(JOY_BUTTON_RIGHT_SHOULDER)
	if tira and (mueve or p.mover.length() > 0.2):
		var d := mejor.pecho() - desde
		var falta := wrapf(atan2(-d.x, -d.z) - p.giro, -PI, PI)
		var paso := 0.35 * delta * (1.0 - menos / 0.14)
		p.giro += clampf(falta, -paso, paso)
		p.inclinacion += clampf(asin(clampf(d.normalized().y, -1.0, 1.0)) - p.inclinacion, -paso * 0.6, paso * 0.6)
	return lerpf(0.5, 1.0, menos / 0.14)

func temblar(fuerza: float, seg: float) -> void:
	if vibra and _vale() and not partida.hud.panel_abierto():
		Input.start_joy_vibration(_disp, clampf(fuerza * 0.7, 0.0, 1.0), clampf(fuerza, 0.0, 1.0), seg)

# --- Textos: las teclas que nombra el juego, con el botón que corresponde ---

func botones() -> Dictionary:
	var n := Input.get_joy_name(_disp).to_lower()
	return PLAY if n.contains("ps") or n.contains("sony") or n.contains("dualshock") or n.contains("dualsense") or n == "wireless controller" else XBOX

func nombre(b: int) -> String:
	if b == NADA:
		return "Sin botón"
	var n := botones()
	return {JOY_BUTTON_A: n.A, JOY_BUTTON_B: n.B, JOY_BUTTON_X: n.X, JOY_BUTTON_Y: n.Y, JOY_BUTTON_LEFT_SHOULDER: n.LB, JOY_BUTTON_RIGHT_SHOULDER: n.RB, LT: n.LT, RT: n.RT, JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
		JOY_BUTTON_BACK: n.BACK, JOY_BUTTON_DPAD_LEFT: "Cruceta izq.", JOY_BUTTON_DPAD_RIGHT: "Cruceta der.", JOY_BUTTON_DPAD_UP: "Cruceta arriba", JOY_BUTTON_DPAD_DOWN: "Cruceta abajo"}.get(b, "Botón %d" % b)

func t(texto: String) -> String:
	if not activo or texto == "":
		return texto
	var p := partida.local
	var maneja := pedales(p)
	var m := manejar if maneja else pie
	var salta := nombre(m.saltar)
	var baja := nombre(manejar.bajar if maneja else (pie.rodar if p.auto or p.poder == Poderes.COLIBRI else pie.agachar))
	var clic := nombre(m.atacar)
	for c in [["Clic derecho", nombre(m.apuntar)], ["Q: gancho", nombre(pie.gancho) + ": gancho"], ["Clic:", clic + ":"], [": clic", ": " + clic], ["el clic", "el " + nombre(pie.atacar)], ["W: volar", nombre(manejar.acelerar) + ": volar"], ["WASD", "Palanca izquierda"],
			["Espacio / Ctrl", salta + " / " + baja], ["Espacio", salta], ["Ctrl", baja], ["con C", "con " + baja], ["C para", baja + " para"], ["Shift: rodar", nombre(pie.rodar) + ": rodar"], ["rodá con Shift", "rodá con " + nombre(pie.rodar)], ["E:", nombre(m.usar) + ":"], ["(E)", "(" + nombre(m.usar) + ")"],
			["Q: bolear", nombre(pie.gancho) + ": bolear"], ["R: enlazar", nombre(pie.recargar) + ": enlazar"], ["Shift", nombre(pie.correr)], ["Mantené T", "Mantené " + nombre(m.reaparecer)], ["Enter:", botones().A + ":"], ["con el mouse", "con la palanca derecha"], ["pistolas (2)", "pistolas"], ["golpes (1)", "golpes"]]:
		texto = texto.replace(c[0], c[1])
	return texto

func lista() -> Array:
	var b := botones()
	var p := {}
	var m := {}
	for a in pie:
		p[a] = nombre(pie[a])
	for a in manejar:
		m[a] = nombre(manejar[a])
	var armas := ["Cruceta", "Izquierda: golpes (de nuevo: bailar). Derecha: arma grande. Abajo: tirarla"]
	if ["golpes", "pistola", "grande", "soltar"].any(func(a): return pie[a] != PIE[a][0]):
		armas = ["Armas", "%s: golpes. %s: pistola. %s: grande. %s: tirarla" % [p.golpes, p.pistola, p.grande, p.soltar]]
	return [["Palanca izquierda", "Moverse. %s: correr" % p.correr], ["Palanca derecha", "Mirar. %s: agacharse" % p.agachar], [p.atacar, "Pegar o disparar"], [p.apuntar, "Apuntar con mira (%s y %s: zoom), o bloquear" % [p.golpes, p.grande]],
		[p.saltar, "Saltar y trepar bordes"], [p.rodar, "Rodar. Corriendo: tackle. ¡También apaga el fuego!"], [p.recargar, "Recargar"], [p.usar, "Agarrar un arma, subir o bajar de un vehículo"],
		[p.siguiente + " / " + p.gancho, "Cambiar de arma / gancho"], armas,
		["Al manejar", "%s: acelerar. %s: frenar y atrás. %s: disparar. %s: mirar adelante" % [m.acelerar, m.frenar, m.atacar, m.adelante]], ["Motos y bici", "%s: saltar (moto GP: frenar). %s: willy" % [m.saltar, m.bajar]],
		["Helicóptero", "%s: subir. %s: bajar. %s: minigun. %s: misiles" % [p.saltar, p.rodar, p.atacar, p.apuntar]], ["Mochila cohete", "%s: volar. %s: a fondo. %s / %s: subir y bajar" % [m.acelerar, m.atacar, m.saltar, m.bajar]],
		[p.menu + " / " + p.reaparecer, "Este menú / mantener: morir y reaparecer"], ["En el menú", "Cruceta: moverse. %s: elegir. %s: volver. %s / %s: cambiar de sección" % [b.A, b.B, b.LB, b.RB]]]

# --- Menú ---

func _opciones() -> Array[Control]:
	var r: Array[Control] = []
	var de: Node = _teclado if _teclado else partida.hud.menu
	for c: Control in de.find_children("*", "Control", true, false):
		if (c is Button or c is LineEdit) and c.is_visible_in_tree() and not (c is Button and c.disabled) and (_teclado or not _es_de_teclado(c)):
			r.append(c)
	return r

func _es_de_teclado(c: Control) -> bool:
	return _teclado != null and _teclado.is_ancestor_of(c)

func _boton_menu(b: int) -> void:
	var menu := partida.hud.menu
	match b:
		JOY_BUTTON_DPAD_LEFT: _ir(Vector2.LEFT)
		JOY_BUTTON_DPAD_RIGHT: _ir(Vector2.RIGHT)
		JOY_BUTTON_DPAD_UP: _ir(Vector2.UP)
		JOY_BUTTON_DPAD_DOWN: _ir(Vector2.DOWN)
		JOY_BUTTON_A: _elegir()
		JOY_BUTTON_B:
			if _teclado:
				_cerrar_teclado()
			else:
				partida.jugar()
		JOY_BUTTON_X:
			if _teclado:
				_borrar()
		JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
			if _teclado == null:
				menu.vecina(1 if b == JOY_BUTTON_RIGHT_SHOULDER else -1)
				_sel = null

# El más cercano para ese lado; pesa más el que está derecho.
func _ir(dir: Vector2) -> void:
	_t_repite = 0.4
	_yendo = dir
	var hay := _opciones()
	if not hay.has(_sel):
		_sel = _primero(hay)
		return
	var yo := _sel.get_global_rect()
	var mejor: Control = null
	var menos := INF
	for c in hay:
		if c == _sel:
			continue
		var r := c.get_global_rect()
		var lejos := 0.0
		var corrido := 0.0
		if dir.x != 0.0:
			lejos = r.position.x - yo.end.x if dir.x > 0.0 else yo.position.x - r.end.x
			corrido = maxf(0.0, maxf(r.position.y - yo.end.y, yo.position.y - r.end.y)) + absf(r.get_center().y - yo.get_center().y) * 0.1
		else:
			lejos = r.position.y - yo.end.y if dir.y > 0.0 else yo.position.y - r.end.y
			corrido = maxf(0.0, maxf(r.position.x - yo.end.x, yo.position.x - r.end.x)) + absf(r.position.x - yo.position.x) * 0.1
		if lejos < -4.0:
			continue
		var n := lejos + corrido * 2.5
		if n < menos:
			menos = n
			mejor = c
	if mejor:
		_sel = mejor

func _primero(hay: Array[Control]) -> Control:
	var s: Control = partida.hud.menu.pestana()
	return s if _teclado == null and hay.has(s) else (hay[0] if hay else null)

func _elegir() -> void:
	if not _opciones().has(_sel):
		return
	if _sel is Button:
		(_sel as Button).pressed.emit()
	elif _sel is LineEdit:
		_abrir_teclado(_sel as LineEdit)

func _process(delta: float) -> void:
	if espera and not partida.hud.menu.cambiando():
		espera = []
	var viendo := activo and partida.hud.panel_abierto()
	if not viendo:
		_marco.hide()
		if _teclado and not partida.hud.panel_abierto():
			_cerrar_teclado()
		return
	var hay := _opciones()
	if not hay.has(_sel):
		_sel = _primero(hay)
	if _sel:
		var r := _sel.get_global_rect().grow(4)
		_marco.show()
		_marco.global_position = r.position
		_marco.size = r.size
		_marco.move_to_front()
	# La palanca también sirve, y si se deja apretado sigue solo
	var v := _palanca(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y) if _con_foco else Vector2.ZERO
	var dir := Vector2.ZERO
	if v.length() > 0.55:
		dir = Vector2(signf(v.x), 0) if absf(v.x) > absf(v.y) else Vector2(0, signf(v.y))
	for x in [[JOY_BUTTON_DPAD_LEFT, Vector2.LEFT], [JOY_BUTTON_DPAD_RIGHT, Vector2.RIGHT], [JOY_BUTTON_DPAD_UP, Vector2.UP], [JOY_BUTTON_DPAD_DOWN, Vector2.DOWN]]:
		if aprieta(x[0]):
			dir = x[1]
	if dir == Vector2.ZERO:
		_yendo = dir
		_soltar_cruz = false
	elif _soltar_cruz: # el botón que recién se eligió no mueve el menú
		pass
	elif dir != _yendo:
		_ir(dir)
	else:
		_t_repite -= delta
		if _t_repite <= 0.0:
			_ir(dir)
			_t_repite = 0.12

# --- Teclado en pantalla ---

func _abrir_teclado(l: LineEdit) -> void:
	_escribe = l
	_teclado = PanelContainer.new()
	var menu := partida.hud.menu
	menu.add_child(_teclado)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_teclado.add_child(v)
	_muestra = Label.new()
	_muestra.add_theme_font_size_override("font_size", 28)
	v.add_child(_muestra)
	var g := GridContainer.new()
	g.columns = 10
	v.add_child(g)
	for x in "1234567890QWERTYUIOPASDFGHJKLÑZXCVBNM-._":
		_tecla(g, x, func(): _escribir(x))
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 10)
	v.add_child(f)
	_tecla(f, "Espacio", func(): _escribir(" "))
	_tecla(f, "Borrar", _borrar)
	_tecla(f, "Pegar", func(): _escribir(DisplayServer.clipboard_get().strip_edges()))
	_tecla(f, "LISTO", _cerrar_teclado)
	_escribir("")
	_teclado.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_teclado.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_teclado.grow_vertical = Control.GROW_DIRECTION_BOTH
	_sel = null

func _tecla(padre: Control, texto: String, accion: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(58, 52)
	b.pressed.connect(accion)
	padre.add_child(b)

func _escribir(x: String) -> void:
	_escribe.text = (_escribe.text + x).left(_escribe.max_length)
	_muestra.text = _escribe.placeholder_text + ":  " + _escribe.text + "_"

func _borrar() -> void:
	_escribe.text = _escribe.text.left(-1)
	_escribir("")

func _cerrar_teclado() -> void:
	if _teclado:
		_teclado.queue_free()
		_teclado = null
		_sel = _escribe
