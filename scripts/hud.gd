class_name Hud
extends CanvasLayer
var partida: Partida
var _fps: Label
var _estado: Label
var _tabla: Label
var _aviso: Label
var _panel: Label
var _bajas: Label
var _mira: ColorRect
var _menu: PanelContainer
var _nombre: LineEdit
var _direccion: LineEdit
var _mensaje: Label
var _salir: Button
var _t := 0.0
var _peor := 0.0
var _seg := 0.0
var _peor_visto := 0.0
var _t_aviso := 0.0
var _t_baja := 0.0

func _ready() -> void:
	_fps = _texto(Control.PRESET_TOP_LEFT, 18)
	_tabla = _texto(Control.PRESET_TOP_RIGHT, 20)
	_tabla.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_estado = _texto(Control.PRESET_BOTTOM_LEFT, 28)
	_aviso = _texto(Control.PRESET_CENTER_TOP, 26)
	_bajas = _texto(Control.PRESET_BOTTOM_RIGHT, 20)
	_panel = _texto(Control.PRESET_CENTER, 22)
	_panel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.06, 0.07, 0.1, 0.88)
	fondo.set_content_margin_all(26)
	_panel.add_theme_stylebox_override("normal", fondo)
	_mira = ColorRect.new()
	_mira.size = Vector2(5, 5)
	_mira.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	_mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_mira)
	_botones_panel()
	_armar_menu(fondo)
	ayuda()

func _texto(zona: Control.LayoutPreset, tam: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	add_child(l)
	l.set_anchors_and_offsets_preset(zona, Control.PRESET_MODE_MINSIZE, 16)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH if zona in [Control.PRESET_CENTER, Control.PRESET_CENTER_TOP] else (Control.GROW_DIRECTION_BEGIN if zona in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT] else Control.GROW_DIRECTION_END)
	l.grow_vertical = Control.GROW_DIRECTION_BOTH if zona == Control.PRESET_CENTER else (Control.GROW_DIRECTION_BEGIN if zona in [Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT] else Control.GROW_DIRECTION_END)
	return l

func ayuda() -> void:
	resultado("TRIFULCA - versión " + FileAccess.get_file_as_string("res://version.txt").strip_edges() + "\n\nWASD: moverse    Shift: correr    Espacio: saltar    C: rodar\nClic izquierdo: atacar    Clic derecho: apuntar    R: recargar\n1 a 5 o rueda: cambiar arma    E: subir o bajar del auto\n\nF2: jugar online\nF5: prueba de rendimiento (1 minuto, automática)\nF6: cambiar calidad 3D    F7: volumen    F11: pantalla completa\nF1: esta ayuda    Esc: abrir o cerrar este menú    F10: salir\n\nEnter: jugar")

# X arriba a la derecha y dos botones debajo del texto.
func _botones_panel() -> void:
	var x := _boton(_panel, " X ", func(): partida.jugar())
	x.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
	x.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 16)
	_panel.add_child(fila)
	fila.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	fila.offset_top = 10
	fila.offset_bottom = 54
	_boton(fila, "  Jugar  ", func(): partida.jugar())
	_boton(fila, "  Salir del juego  ", func(): get_tree().quit())

func _armar_menu(fondo: StyleBoxFlat) -> void:
	_menu = PanelContainer.new()
	_menu.add_theme_stylebox_override("panel", fondo)
	add_child(_menu)
	_menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_menu.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_menu.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 560
	v.add_theme_constant_override("separation", 12)
	_menu.add_child(v)
	_boton(v, " X ", func(): partida.jugar()).size_flags_horizontal = Control.SIZE_SHRINK_END
	_mensaje = Label.new()
	_mensaje.add_theme_font_size_override("font_size", 20)
	_mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_mensaje)
	_nombre = _campo(v, "Tu nombre", 12)
	_direccion = _campo(v, "Dirección del servidor (para unirse)", 80)
	_boton(v, "Crear partida en esta PC", _crear)
	_boton(v, "Unirse a la dirección", _unirse)
	_salir = _boton(v, "Salir de la partida online", func(): partida.red.salir("Saliste de la partida."))
	_boton(v, "Volver al juego", func(): partida.jugar())
	_boton(v, "Salir del juego", func(): get_tree().quit())
	var c := ConfigFile.new()
	if c.load("user://online.cfg") == OK:
		_nombre.text = str(c.get_value("online", "nombre", ""))
		_direccion.text = str(c.get_value("online", "direccion", ""))
	_menu.hide()

func _campo(padre: Control, pista: String, largo: int) -> LineEdit:
	var l := LineEdit.new()
	l.placeholder_text = pista
	l.max_length = largo
	l.add_theme_font_size_override("font_size", 20)
	padre.add_child(l)
	return l

func _boton(padre: Control, texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(accion)
	padre.add_child(b)
	return b

func _guardar_datos() -> void:
	var c := ConfigFile.new()
	c.set_value("online", "nombre", _nombre.text)
	c.set_value("online", "direccion", _direccion.text)
	c.save("user://online.cfg")

func _crear() -> void:
	_guardar_datos()
	var error := partida.red.crear(_nombre.text)
	var ips := "\n".join(partida.direcciones())
	if ips == "":
		ips = "(no encontré ninguna: revisa la conexión de red)"
	abrir_menu(error if error else "Partida abierta en el puerto UDP %d.\nTus compañeros se unen con una de estas direcciones:\n%s\n\n192.168 o 10: misma casa.   100: Tailscale." % [Red.PUERTO, ips])

func _unirse() -> void:
	_guardar_datos()
	var error := partida.red.unirse(_direccion.text, _nombre.text)
	abrir_menu(error if error else "Conectando...")

func abrir_menu(mensaje := "JUGAR ONLINE (hasta 4)\nUno crea la partida y los demás se unen con su dirección.") -> void:
	_panel.hide()
	_mensaje.text = mensaje
	_salir.visible = partida.red.en_linea()
	_menu.show()

func resultado(t: String) -> void:
	_menu.hide()
	_panel.text = t
	_panel.show()

func cerrar_panel() -> void:
	_panel.hide()
	_menu.hide()
	for l in [_nombre, _direccion]:
		l.release_focus()

func panel_abierto() -> bool:
	return _panel.visible or _menu.visible

func aviso(t: String, seg := 0.3) -> void:
	_aviso.text = t
	_t_aviso = seg

func baja(autor: String, victima: String) -> void:
	_bajas.text = "%s eliminó a %s" % [autor, victima] if autor else "%s se cayó" % victima
	_t_baja = 3.0

func _process(delta: float) -> void:
	_t_aviso -= delta
	_t_baja -= delta
	_aviso.visible = _t_aviso > 0.0
	_bajas.visible = _t_baja > 0.0
	_peor = maxf(_peor, delta)
	_seg += delta
	if _seg > 2.0:
		_peor_visto = _peor
		_peor = 0.0
		_seg = 0.0
	# El texto se rehace 5 veces por segundo: rehacerlo en cada cuadro cuesta CPU.
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.2
	_fps.text = "FPS %d   (peor cuadro: %d ms)   3D %d%%" % [Engine.get_frames_per_second(), roundi(_peor_visto * 1000), roundi(get_viewport().scaling_3d_scale * 100)]
	if partida.red.es_cliente():
		_fps.text += "   red %d ms" % partida.red.latencia
	var p := partida.local
	_mira.visible = p.vivo() and p.auto == null and not partida.prueba.activa and not panel_abierto()
	var a := Armas.LISTA[p.arma]
	if not p.vivo():
		_estado.text = "Reapareces en %.1f" % maxf(0, p.reaparece)
	elif p.auto:
		_estado.text = "Vida %d   |   %d km/h" % [p.vida, absf(p.auto.rapidez) * 3.6]
	else:
		_estado.text = "Vida %d   |   %s %s" % [p.vida, a.nombre, "" if a.melee else ("recargando" if p.recargando > 0 else "%d / %d" % [p.balas[p.arma], a.cargador])]
		if partida.auto.conductor == null and partida.auto.global_position.distance_to(p.global_position) < 4.0:
			aviso("E: subir al auto")
	var orden := partida.peleadores.duplicate()
	orden.sort_custom(func(x, y): return x.bajas > y.bajas)
	var seg := int(maxf(0, partida.tiempo))
	var filas := "%d:%02d   a %d kills\n" % [seg / 60, seg % 60, Partida.META_BAJAS]
	for o in orden:
		filas += "%s   %d\n" % [o.nombre, o.bajas]
	_tabla.text = filas
