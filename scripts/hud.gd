class_name Hud
extends CanvasLayer
var partida: Partida
var _fps: Label
var _estado: Label
var _tabla: Label
var _azules: Label
var _rojos: Label
var _aviso: Label
var _panel: Label
var _bajas: Label
var _mira: ColorRect
var _menu: PanelContainer
var _plantel: PanelContainer # equipos y personajes
var _filas: Array[Dictionary] = []
var _modo: Button
var _cuantos: Label
var _muestra: SubViewport
var _modelo: Cuerpo
var _quien_muestra: Label
var _mostrado := ""
var _consejo := 0.0
var _montaba := false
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
	_azules = _texto(Control.PRESET_TOP_RIGHT, 20)
	_rojos = _texto(Control.PRESET_TOP_RIGHT, 20)
	for l in [_azules, _rojos]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_azules.modulate = Partida.COLORES[1].lightened(0.25)
	_rojos.modulate = Partida.COLORES[2].lightened(0.25)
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
	_armar_plantel(fondo)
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
	_municion.visible = not a.melee and p.vivo() and not p.adentro() and p.estado != Peleador.E.MONTADO and not partida.prueba.activa and not panel_abierto()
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
	resultado("TRIFULCA - versión " + FileAccess.get_file_as_string("res://version.txt").strip_edges() + "\n\nWASD: moverse    Shift: correr    Espacio: saltar (y trepar bordes)    Ctrl: agacharse\nEscaleras: caminar hacia ellas para subir\nC: rodar    Corriendo + C: tackle (no te lastima al caer)    Salto + clic en melee: patada\nClic izquierdo: atacar    Clic derecho: mira en primera persona, o bloquear en melee\n1 melee  2 pistola  3 arma grande    R: recargar    G: tirar el arma    E: agarrar arma o usar vehículo\n\nF2: jugar online\nF5: prueba de rendimiento (1 minuto, automática)\nF6: cambiar calidad 3D    F7: volumen    F11: pantalla completa\nF1: esta ayuda    Esc: abrir o cerrar este menú    F10: salir\n\nEnter: jugar")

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
		partida.cantidad_bots = (partida.cantidad_bots + 1) % Partida.LUGARES
		partida.repartir()
		partida.pausar_bots(not partida.red.en_linea())
		_cambio_opcion())
	_boton(opciones, "  Equipos y personajes  ", abrir_plantel)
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

# --- Equipos y personajes ---

func _armar_plantel(fondo: StyleBoxFlat) -> void:
	_plantel = PanelContainer.new()
	var estilo := fondo.duplicate() as StyleBoxFlat
	estilo.set_content_margin_all(18)
	_plantel.add_theme_stylebox_override("panel", estilo)
	add_child(_plantel)
	_plantel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_plantel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_plantel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var lados := HBoxContainer.new()
	lados.add_theme_constant_override("separation", 24)
	_plantel.add_child(lados)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	lados.add_child(v)
	var arriba := HBoxContainer.new()
	arriba.add_theme_constant_override("separation", 8)
	v.add_child(arriba)
	_modo = _boton(arriba, "", func():
		partida.poner_equipos(not partida.con_equipos)
		_cambio_plantel())
	_boton(arriba, " - ", func(): _sumar_bots(-1))
	_cuantos = Label.new()
	_cuantos.add_theme_font_size_override("font_size", 20)
	arriba.add_child(_cuantos)
	_boton(arriba, " + ", func(): _sumar_bots(1))
	for i in Partida.LUGARES:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		v.add_child(h)
		var n := Label.new()
		n.custom_minimum_size.x = 190
		n.clip_text = true
		n.add_theme_font_size_override("font_size", 19)
		h.add_child(n)
		var menos := _boton(h, " < ", func(): _otro(i, -1))
		var ver := _boton(h, "", func(): _mostrar(partida.peleadores[i].estilo))
		ver.custom_minimum_size.x = 130
		var mas := _boton(h, " > ", func(): _otro(i, 1))
		var e := _boton(h, "", func():
			partida.cambiar_lugar(i, partida.peleadores[i].estilo, 3 - partida.peleadores[i].equipo)
			_cambio_plantel())
		e.custom_minimum_size.x = 100
		_filas.append({"fila": h, "nombre": n, "menos": menos, "ver": ver, "mas": mas, "equipo": e})
	var abajo := HBoxContainer.new()
	abajo.alignment = BoxContainer.ALIGNMENT_CENTER
	abajo.add_theme_constant_override("separation", 16)
	v.add_child(abajo)
	_boton(abajo, "  Jugar  ", func(): partida.jugar())
	_boton(abajo, "  Volver al menú  ", ayuda)
	var der := VBoxContainer.new()
	lados.add_child(der)
	var marco := SubViewportContainer.new()
	marco.custom_minimum_size = Vector2(300, 470)
	marco.stretch = true
	der.add_child(marco)
	_muestra = SubViewport.new()
	_muestra.own_world_3d = true
	_muestra.transparent_bg = true
	_muestra.render_target_update_mode = SubViewport.UPDATE_DISABLED
	marco.add_child(_muestra)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.05, 3.1)
	cam.fov = 40
	_muestra.add_child(cam)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-35, 35, 0)
	_muestra.add_child(sol)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color(0.75, 0.78, 0.9)
	we.environment.ambient_light_energy = 0.7
	_muestra.add_child(we)
	_quien_muestra = Label.new()
	_quien_muestra.add_theme_font_size_override("font_size", 24)
	_quien_muestra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	der.add_child(_quien_muestra)
	_plantel.hide()

func abrir_plantel() -> void:
	_panel.hide()
	_menu.hide()
	_plantel.show()
	_muestra.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	ver_plantel()
	_mostrar(partida.local.estilo)

func _sumar_bots(n: int) -> void:
	partida.cantidad_bots = clampi(partida.cantidad_bots + n, 0, Partida.LUGARES - 1)
	partida.repartir()
	partida.pausar_bots(not partida.red.en_linea())
	_cambio_plantel()

func _otro(i: int, paso: int) -> void:
	var e := partida.otro_personaje(i, paso)
	partida.cambiar_lugar(i, e, partida.peleadores[i].equipo)
	_mostrar(e)
	_cambio_plantel()

func _cambio_plantel() -> void:
	partida.guardar_opciones()
	ver_plantel()

func _mostrar(e: String) -> void:
	if _mostrado == e:
		return
	_mostrado = e
	if _modelo:
		_modelo.free()
	_modelo = Cuerpo.new(e)
	_muestra.add_child(_modelo)
	_modelo.hornear()
	_modelo.posar(Animaciones.GUARDIA)
	_modelo.apoyar(true)
	_modelo.copiar_huesos()
	_modelo.rotation.y = PI + 0.4
	_quien_muestra.text = Partida.PERSONAJES[e]

func ver_plantel() -> void:
	if not _plantel.visible:
		return
	var cliente := partida.red.es_cliente()
	_modo.text = "  Azules contra rojos  " if partida.con_equipos else "  Todos contra todos  "
	_modo.disabled = cliente
	_cuantos.text = "Bots: %d" % partida.cantidad_bots
	for i in _filas.size():
		var f := _filas[i]
		var p := partida.peleadores[i]
		var humano := partida.es_persona(p) and not cliente or p == partida.local
		var suya: bool = p == partida.local or not cliente and not p.externo
		f.nombre.text = ("%s%s" % [p.nombre, "" if humano or cliente else " (bot)"]) if p.activo else "- vacío -"
		f.nombre.modulate = Partida.COLORES[p.equipo].lightened(0.3) if partida.con_equipos and p.activo else (Color.WHITE if p.activo else Color(1, 1, 1, 0.4))
		f.ver.text = Partida.PERSONAJES[p.estilo]
		f.menos.disabled = not suya
		f.mas.disabled = not suya
		f.equipo.text = "Azul" if p.equipo == 1 else "Rojo"
		f.equipo.disabled = not partida.con_equipos or (cliente and p != partida.local)
		for n in ["font_color", "font_hover_color"]:
			f.equipo.add_theme_color_override(n, Partida.COLORES[p.equipo].lightened(0.3))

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

func abrir_menu(mensaje := "JUGAR ONLINE (hasta 10 entre personas y bots)\nUno crea la partida y los demás se unen con su dirección.") -> void:
	_panel.hide()
	_cerrar_plantel()
	_mensaje.text = mensaje
	_salir.visible = partida.red.en_linea()
	_menu.show()

func resultado(t: String) -> void:
	_menu.hide()
	_cerrar_plantel()
	_ver_opciones()
	_panel.text = t
	_panel.show()

func _cerrar_plantel() -> void:
	_plantel.hide()
	_muestra.render_target_update_mode = SubViewport.UPDATE_DISABLED

func cerrar_panel() -> void:
	_cerrar_plantel()
	_panel.hide()
	_menu.hide()
	for l in [_nombre, _direccion]:
		l.release_focus()

func panel_abierto() -> bool:
	return _panel.visible or _menu.visible or _plantel.visible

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
	if _plantel.visible and _modelo:
		_modelo.rotation.y += delta * 0.7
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
	_consejo = 5.0 if (partida.local.auto != null) != _montaba else _consejo - 0.2
	_montaba = partida.local.auto != null
	_fps.text = "FPS %d   (peor cuadro: %d ms)   3D %d%%" % [Engine.get_frames_per_second(), roundi(_peor_visto * 1000), roundi(get_viewport().scaling_3d_scale * 100)]
	if partida.red.es_cliente():
		_fps.text += "   red %d ms" % partida.red.latencia
	var p := partida.local
	var a := Armas.LISTA[p.arma]
	_punto = (p.auto is Helicoptero or not a.melee and not p.adentro()) and p.vivo() and not partida.prueba.activa and not panel_abierto()
	if not p.vivo():
		_estado.text = "Reapareces en %.1f" % maxf(0, p.reaparece)
	elif p.adentro():
		_estado.text = "Vida %d   |   %s %d   |   %d km/h" % [p.vida, p.auto.nombre.capitalize(), ceili(p.auto.vida * 100.0 / p.auto.VIDA_MAX), absf(p.auto.rapidez) * 3.6]
		if p.auto is Helicoptero:
			_estado.text += "   |   altura %d m\nEspacio: subir   Ctrl: bajar   Clic: minigun   E: saltar" % p.auto.global_position.y
			if (p.auto as Helicoptero).cayendo:
				aviso("¡SE CAE! E: saltar en paracaídas")
			elif (p.auto as Helicoptero).en_limite():
				aviso("Hasta acá llega la cúpula")
			elif p.auto.vida < p.auto.VIDA_MAX * 0.25:
				aviso("¡Se prende fuego!")
		elif p.auto.pinchadas():
			_estado.text += "   |   ruedas pinchadas: %d" % p.auto.pinchadas()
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
		elif p.auto:
			if _consejo > 0.0: # solo al principio
				aviso("Clic derecho: apuntar   Espacio: saltar   Ctrl: willy   E: bajar")
		elif p.paracaidas:
			aviso("WASD: dirigir el paracaídas   Espacio: soltarlo")
		elif partida.vehiculo_cerca(p):
			aviso("E: subir (%s)" % partida.vehiculo_cerca(p).nombre)
	var orden := partida.peleadores.filter(func(x): return x.activo)
	orden.sort_custom(func(x, y): return x.bajas > y.bajas)
	var seg := int(maxf(0, partida.tiempo))
	var filas := "%d:%02d   a %d kills\n" % [seg / 60, seg % 60, Partida.META_EQUIPO if partida.con_equipos else Partida.META_BAJAS]
	_azules.visible = partida.con_equipos
	_rojos.visible = partida.con_equipos
	if partida.con_equipos:
		var lados: Array[String] = ["", "AZULES   %d\n" % partida.puntos(1), "ROJOS   %d\n" % partida.puntos(2)]
		for o in orden:
			lados[o.equipo] += "%s   %d\n" % [o.nombre, o.bajas]
		_azules.text = lados[1]
		_rojos.text = lados[2]
		_azules.offset_top = 16 + 32
		_rojos.offset_top = _azules.offset_top + 29 * lados[1].count("\n") + 8
	else:
		for o in orden:
			filas += "%s   %d\n" % [o.nombre, o.bajas]
	_tabla.text = filas
