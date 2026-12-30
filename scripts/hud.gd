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
	resultado("TRIFULCA - prueba 2\n\nWASD: moverse    Shift: correr    Espacio: saltar    C: rodar\nClic izquierdo: atacar    Clic derecho: apuntar    R: recargar\n1 a 5 o rueda: cambiar arma    E: subir o bajar del auto\n\nF5: prueba de rendimiento (1 minuto, automática)\nF6: cambiar calidad 3D    F11: pantalla completa\nF1: esta ayuda    Esc: soltar el mouse    F10: salir\n\nEnter: jugar")

func resultado(t: String) -> void:
	_panel.text = t
	_panel.show()

func cerrar_panel() -> void:
	_panel.hide()

func panel_abierto() -> bool:
	return _panel.visible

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
	var p := partida.local
	_mira.visible = p.vivo() and p.auto == null and not partida.prueba.activa and not _panel.visible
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
