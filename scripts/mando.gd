class_name Mando
extends Node
# Joystick: para jugar, y para usar todo el menú sin mouse ni teclado.
# En automático manda lo último que se tocó. Las órdenes terminan en las mismas variables del Peleador que con el
# teclado, así que online no cambia nada.
enum Modo { AUTO, TECLADO, JOYSTICK }
const MUERTA := 0.2 # los sticks gastados no vuelven justo al centro
const GIRO := 3.3 # radianes por segundo con la palanca a fondo
const LENTITUD := [0.65, 1.0, 1.5]
const XBOX := {"A": "A", "B": "B", "X": "X", "Y": "Y", "LB": "LB", "RB": "RB", "LT": "LT", "RT": "RT", "START": "Start"}
const PLAY := {"A": "Cruz", "B": "Círculo", "X": "Cuadrado", "Y": "Triángulo", "LB": "L1", "RB": "R1", "LT": "L2", "RT": "R2", "START": "Options"}
var partida: Partida
var modo := Modo.AUTO
var velocidad := 1 # de la cámara
var invertido := false
var ayuda := true # para apuntar
var vibra := true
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
		if e.pressed and _usar(e.device):
			_boton(e.button_index)
	elif e is InputEventJoypadMotion:
		if absf(e.axis_value) > 0.5:
			_usar(e.device)
	elif activo and modo == Modo.AUTO and (e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 6.0)):
		activo = false
		corre = false
		agacha = false
		partida.hud.menu.ver()

func _palanca(x: JoyAxis, y: JoyAxis) -> Vector2:
	var v := Vector2(Input.get_joy_axis(_disp, x), Input.get_joy_axis(_disp, y))
	var l := v.length()
	return Vector2.ZERO if l < MUERTA else v / l * minf(1.0, (l - MUERTA) / (0.95 - MUERTA))

func _vale() -> bool:
	return activo and _con_foco

func aprieta(b: JoyButton) -> bool:
	return _vale() and Input.is_joy_button_pressed(_disp, b)

func gatillo(derecho: bool) -> float:
	return clampf((Input.get_joy_axis(_disp, JOY_AXIS_TRIGGER_RIGHT if derecho else JOY_AXIS_TRIGGER_LEFT) - 0.12) / 0.8, 0.0, 1.0) if _vale() else 0.0

# Va al volante de algo que acelera: los gatillos son los pedales. En el helicóptero disparan.
func pedales(p: Peleador) -> bool:
	return p.auto != null and p.auto.conductor == p and not p.auto is Helicoptero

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
		v.y = clampf(v.y + gatillo(true) - gatillo(false), -1.0, 1.0)
	return v

func ataca(p: Peleador) -> bool:
	return aprieta(JOY_BUTTON_RIGHT_SHOULDER) if pedales(p) else gatillo(true) > 0.25

func apunta(p: Peleador) -> bool:
	return aprieta(JOY_BUTTON_LEFT_SHOULDER) if pedales(p) else gatillo(false) > 0.25

func frena() -> bool:
	return aprieta(JOY_BUTTON_A)

func baja(p: Peleador) -> bool:
	return (aprieta(JOY_BUTTON_B) if p.auto or p.nadando else agacha) and _vale()

# --- Jugar ---

func _boton(b: int) -> void:
	var hud := partida.hud
	if partida.prueba.activa:
		if b == JOY_BUTTON_START or b == JOY_BUTTON_B:
			partida.prueba.cancelar()
			hud.ayuda()
		return
	if hud.panel_abierto():
		_boton_menu(b)
		return
	if b == JOY_BUTTON_START:
		partida.abrir_panel()
		return
	if partida.campana.en_cine:
		if b == JOY_BUTTON_A:
			partida.campana.pedir_salto()
		return
	var p := partida.local
	if p.en_mira() and b in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
		partida.jugador.acercar(1 if b == JOY_BUTTON_DPAD_UP else -1)
		return
	match b:
		JOY_BUTTON_A:
			p.saltar = not p.adentro()
			agacha = false
		JOY_BUTTON_B: p.rodar = p.auto == null
		JOY_BUTTON_X: p.pide_recargar = true
		JOY_BUTTON_Y: p.pide_auto = true
		JOY_BUTTON_LEFT_SHOULDER: p.pide_gancho = p.auto == null
		JOY_BUTTON_RIGHT_SHOULDER:
			if not pedales(p):
				p.slot_vecino(1)
		JOY_BUTTON_LEFT_STICK: corre = p.auto == null and not corre
		JOY_BUTTON_RIGHT_STICK:
			if p.auto:
				partida.jugador.mirar_adelante()
			else:
				agacha = not agacha
		JOY_BUTTON_DPAD_LEFT: p.elegir_slot(1)
		JOY_BUTTON_DPAD_UP: p.elegir_slot(2)
		JOY_BUTTON_DPAD_RIGHT: p.elegir_slot(3)
		JOY_BUTTON_DPAD_DOWN: p.pide_soltar = p.auto == null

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

func t(texto: String) -> String:
	if not activo or texto == "":
		return texto
	var b := botones()
	var p := partida.local
	var maneja := pedales(p)
	for c in [["Clic derecho", b.LB if maneja else b.LT], ["Q: gancho", b.LB + ": gancho"], ["Clic:", (b.RB if maneja else b.RT) + ":"], [": clic", ": " + (b.RB if maneja else b.RT)], ["el clic", "el " + b.RT], ["W: volar", b.RT + ": volar"], ["WASD", "Palanca izquierda"],
			["Espacio / Ctrl", b.A + " / " + b.B], ["Espacio", b.A], ["Ctrl", b.B if p.auto else "R3"], ["C: rodar", b.B + ": rodar"], ["rodá con C", "rodá con " + b.B], ["E:", b.Y + ":"], ["(E)", "(" + b.Y + ")"],
			["Enter:", b.A + ":"], ["con el mouse", "con la palanca derecha"], ["pistolas (2)", "pistolas"], ["golpes (1)", "golpes"]]:
		texto = texto.replace(c[0], c[1])
	return texto

func lista() -> Array:
	var b := botones()
	return [["Palanca izquierda", "Moverse. Apretándola (L3): correr"], ["Palanca derecha", "Mirar. Apretándola (R3): agacharse"], [b.RT, "Pegar o disparar"], [b.LT, "Apuntar con mira (cruceta arriba y abajo: zoom), o bloquear"],
		[b.A, "Saltar y trepar bordes"], [b.B, "Rodar. Corriendo: tackle. ¡También apaga el fuego!"], [b.X, "Recargar"], [b.Y, "Agarrar un arma, subir o bajar de un vehículo"],
		[b.RB + " / " + b.LB, "Cambiar de arma / gancho"], ["Cruceta", "Izquierda: golpes. Arriba: pistola. Derecha: arma grande. Abajo: tirarla"],
		["Al manejar", "%s: acelerar. %s: frenar y atrás. %s: disparar. R3: mirar adelante" % [b.RT, b.LT, b.RB]], ["Motos y bici", "%s: saltar (moto GP: frenar). %s: willy" % [b.A, b.B]],
		["Helicóptero", "%s: subir. %s: bajar. %s: minigun. %s: misiles" % [b.A, b.B, b.RT, b.LT]], ["Mochila cohete", "%s: volar. %s: a fondo. %s / %s: subir y bajar" % [b.RT, b.RB, b.A, b.B]],
		[b.START, "Este menú"], ["En el menú", "Cruceta: moverse. %s: elegir. %s: volver. %s / %s: cambiar de sección" % [b.A, b.B, b.LB, b.RB]]]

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
		JOY_BUTTON_START:
			if _teclado:
				_cerrar_teclado()
			else:
				partida.jugar()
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
