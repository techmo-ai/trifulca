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
var _bots: Button
var _nivel: Button
var _borde: Button
var _rojo: ColorRect
var _flecha: Polygon2D
var _t_dolor := 0.0
var _punto := false
var _mapa: Button
var _sombras: Button
var _agonia: TextureRect # bordes rojos: más fuertes cuanta menos vida queda
var _municion: Label
var _balas_vistas := ""
var _marca: Control
var _t_marca := 0.0
var _color_marca := Color.WHITE
var _origen := Vector3.ZERO
var _t := 0.0
var _peor := 0.0
var _seg := 0.0
var _peor_visto := 0.0
var _t_aviso := 0.0
var _t_baja := 0.0

func _ready() -> void:
	_marca = _capa(_dibujar_marca)
	_marca.hide()
	_rojo = ColorRect.new()
	_rojo.color = Color(0.8, 0.05, 0.05, 0.0)
	_rojo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rojo)
	_rojo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.75, 0, 0, 0), Color(0.75, 0, 0, 0.12), Color(0.7, 0, 0, 0.95)])
	g.offsets = PackedFloat32Array([0.35, 0.62, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 1.0)
	tex.width = 128
	tex.height = 128
	_agonia = TextureRect.new()
	_agonia.texture = tex
	_agonia.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_agonia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_agonia)
	_agonia.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_municion = _texto(Control.PRESET_CENTER, 34)
	_municion.grow_horizontal = Control.GROW_DIRECTION_END
	_municion.offset_left = 90
	_municion.offset_top = 150
	_flecha = Polygon2D.new()
	_flecha.polygon = PackedVector2Array([Vector2(-26, -120), Vector2(0, -158), Vector2(26, -120), Vector2(0, -130)])
	_flecha.color = Color(1, 0.2, 0.15)
	_flecha.hide()
	add_child(_flecha)
	_fps = _texto(Control.PRESET_TOP_LEFT, 18)
	_tabla = _texto(Control.PRESET_TOP_RIGHT, 20)
	_tabla.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_estado = _texto(Control.PRESET_BOTTOM_LEFT, 28)
	_aviso = _texto(Control.PRESET_CENTER_TOP, 26)
	_bajas = _texto(Control.PRESET_BOTTOM_RIGHT, 20)
	_panel = _texto(Control.PRESET_CENTER, 20)
	_panel.anchor_top = 0.38 # más arriba del centro: debajo van tres filas de botones
	_panel.anchor_bottom = 0.38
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

func _capa(dibujo: Callable) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.draw.connect(dibujo)
	return c

# Cruz en el centro cuando la bala pega: blanca, amarilla en la cabeza, roja si elimina.
func _dibujar_marca() -> void:
	var c := _marca.size * 0.5
	for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		_marca.draw_line(c + d * 8.0, c + d * 18.0, Color(0, 0, 0, 0.7), 6.0)
		_marca.draw_line(c + d * 8.0, c + d * 18.0, _color_marca, 3.0)

func acierto(cabeza: bool, mato: bool) -> void:
	_color_marca = Color(1, 0.2, 0.15) if mato else (Color(1, 0.85, 0.2) if cabeza else Color.WHITE)
	_t_marca = 0.3 if mato else 0.15
	_marca.show()
	_marca.queue_redraw()
	partida.sonidos.propio("cabeza" if cabeza else "acierto")

func _ver_vida_y_balas() -> void:
	var p := partida.local
	var falta := clampf(1.0 - p.vida / 70.0, 0.0, 1.0) if p.vivo() else 1.0
	if p.vida < 25 and p.vivo(): # late cuando está por morir
		falta *= 0.8 + 0.2 * sin(Time.get_ticks_msec() * 0.008)
	_agonia.visible = falta > 0.01 and not partida.prueba.activa
	_agonia.modulate.a = falta
	var a := Armas.LISTA[p.arma]
	_municion.visible = not a.melee and p.vivo() and p.auto == null and p.estado != Peleador.E.MONTADO and not partida.prueba.activa and not panel_abierto()
	if not _municion.visible:
		return
	var n := p.balas[p.arma]
	var t := "RECARGANDO" if p.recargando > 0.0 else ("SIN BALAS" if p.sin_balas() else "%d / %d" % [n, p.reservas[p.arma]])
	if t == _balas_vistas:
		return
	_balas_vistas = t
	_municion.text = t
	var k: float = n / float(a.cargador)
	_municion.modulate = Color(1, 0.3, 0.2) if k <= 0.25 and a.cargador > 1 or p.sin_balas() else (Color(1, 0.85, 0.25) if k <= 0.5 and a.cargador > 1 or p.recargando > 0.0 else Color.WHITE)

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
	resultado("TRIFULCA - versión " + FileAccess.get_file_as_string("res://version.txt").strip_edges() + "\n\nWASD: moverse    Shift: correr    Espacio: saltar    Ctrl: agacharse\nEscaleras: caminar hacia ellas para subir\nC: rodar    Corriendo + C: tackle (no te lastima al caer)    Salto + clic en melee: patada\nClic izquierdo: atacar    Clic derecho: mira en primera persona, o bloquear en melee\n1 melee  2 pistola  3 arma grande    R: recargar    G: tirar el arma    E: agarrar arma o usar auto\n\nF2: jugar online\nF5: prueba de rendimiento (1 minuto, automática)\nF6: cambiar calidad 3D    F7: volumen    F11: pantalla completa\nF1: esta ayuda    Esc: abrir o cerrar este menú    F10: salir\n\nEnter: jugar")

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
	var opciones := HBoxContainer.new()
	opciones.alignment = BoxContainer.ALIGNMENT_CENTER
	opciones.add_theme_constant_override("separation", 16)
	_panel.add_child(opciones)
	opciones.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	opciones.offset_top = 62
	opciones.offset_bottom = 106
	_bots = _boton(opciones, "", func():
		partida.cantidad_bots = (partida.cantidad_bots + 1) % 4
		partida.repartir()
		partida.pausar_bots(not partida.red.en_linea())
		_cambio_opcion())
	_nivel = _boton(opciones, "", func():
		partida.dificultad = (partida.dificultad + 1) % 3
		_cambio_opcion())
	var visual := HBoxContainer.new()
	visual.alignment = BoxContainer.ALIGNMENT_CENTER
	visual.add_theme_constant_override("separation", 16)
	_panel.add_child(visual)
	visual.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	visual.offset_top = 114
	visual.offset_bottom = 158
	_mapa = _boton(visual, "", func():
		var i := partida.mapa_elegido + 1
		partida.elegir_mapa(i if i < Mapa.LISTA.size() else -1)
		_cambio_opcion())
	_sombras = _boton(visual, "", func():
		partida.poner_sombras(not partida.con_sombras)
		_cambio_opcion())
	_borde = _boton(visual, "", func():
		Modelo.poner_borde(not Modelo.borde_activo)
		_cambio_opcion())

func _cambio_opcion() -> void:
	partida.guardar_opciones()
	_ver_opciones()

func _ver_opciones() -> void:
	_bots.text = "  Bots: %d  " % partida.cantidad_bots
	_nivel.text = "  Dificultad: %s  " % Bot.NIVELES[partida.dificultad].nombre
	_mapa.text = "  Mapa: %s  " % ("cambia en cada ronda" if partida.mapa_elegido < 0 else Mapa.LISTA[partida.mapa_elegido][0])
	_mapa.disabled = partida.red.es_cliente()
	_sombras.text = "  Sombras: %s  " % ("sí" if partida.con_sombras else "no")
	_borde.text = "  Borde negro: %s  " % ("sí" if Modelo.borde_activo else "no")
	# En una partida online, los bots los elige quien hace de servidor.
	_bots.disabled = partida.red.es_cliente()
	_nivel.disabled = partida.red.es_cliente()

# Pantalla roja y flecha que señala de dónde vino el golpe.
func dolor(desde: Vector3) -> void:
	_t_dolor = 0.8
	_origen = desde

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
	_ver_opciones()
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
	if autor == "Vos":
		_bajas.text = "Eliminaste a " + victima
	elif victima == "Vos":
		_bajas.text = "Te eliminó " + autor if autor else "Quedaste afuera"
	else:
		_bajas.text = "%s eliminó a %s" % [autor, victima] if autor else "%s quedó afuera" % victima
	_t_baja = 3.0

func _process(delta: float) -> void:
	_t_aviso -= delta
	_t_baja -= delta
	_t_marca -= delta
	_ver_vida_y_balas()
	_marca.visible = _t_marca > 0.0
	_mira.visible = _punto and not partida.local.primera
	_t_dolor = maxf(0.0, _t_dolor - delta)
	_rojo.color.a = _t_dolor * 0.28
	var hacia := _origen - partida.local.global_position
	if partida.local.estado == Peleador.E.MONTADO and partida.local.vivo():
		aviso("¡Te lleva un misil! Dirigilo con el mouse")
	_flecha.visible = _t_dolor > 0.0 and hacia.length() > 0.5
	if _flecha.visible:
		_flecha.position = _rojo.size * 0.5
		_flecha.rotation = partida.local.giro - atan2(-hacia.x, -hacia.z)
		_flecha.modulate.a = _t_dolor / 0.8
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
	var a := Armas.LISTA[p.arma]
	_punto = not a.melee and p.vivo() and p.auto == null and not partida.prueba.activa and not panel_abierto()
	if not p.vivo():
		_estado.text = "Reapareces en %.1f" % maxf(0, p.reaparece)
	elif p.auto:
		_estado.text = "Vida %d   |   Auto %d   |   %d km/h" % [p.vida, ceili(p.auto.vida * 100.0 / Auto.VIDA_MAX), absf(p.auto.rapidez) * 3.6]
	else:
		_estado.text = "Vida %d   |   %s %s" % [p.vida, a.nombre, "" if a.melee else ("recargando" if p.recargando > 0 else "%d / %d" % [p.balas[p.arma], p.reservas[p.arma]])]
		var fila := ""
		for s in range(1, 4):
			var n: String = Armas.LISTA[p.slots[s]].nombre if p.slots[s] >= 0 else "-"
			fila += ("[%d %s]   " if s == p.slot else "%d %s   ") % [s, n]
		_estado.text = fila + "\n" + _estado.text
		var o := partida.objetos.para_agarrar(p)
		if o:
			aviso("E: agarrar " + Objetos.nombre(o.tipo))
		elif partida.auto.sano() and partida.auto.conductor == null and partida.auto.global_position.distance_to(p.global_position) < 4.0:
			aviso("E: subir al auto")
	var orden := partida.peleadores.filter(func(x): return x.activo)
	orden.sort_custom(func(x, y): return x.bajas > y.bajas)
	var seg := int(maxf(0, partida.tiempo))
	var filas := "%d:%02d   a %d kills\n" % [seg / 60, seg % 60, Partida.META_BAJAS]
	for o in orden:
		filas += "%s   %d\n" % [o.nombre, o.bajas]
	_tabla.text = filas
