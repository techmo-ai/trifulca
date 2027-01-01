class_name Hud
extends CanvasLayer
var partida: Partida
var menu: Menu
var _barras: Control
var _robot: Control
var _visto := [] # lo que muestran las barras
var _fps: Label
var _estado: Label
var _tabla: Label
var _azules: Label
var _rojos: Label
var _aviso: Label
var _bajas: Label
var _mira: ColorRect
var _reticula: Control # al apuntar: la misma en todas las armas
var _zoom := -1
var _consejo := 0.0
var _montaba := false
var _rojo: ColorRect
var _azul: ColorRect # la cámara está bajo el agua
var _flecha: Polygon2D
var _t_dolor := 0.0
var _punto := false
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
var _premios: HBoxContainer
const COLORES_PREMIO := [Color(1.0, 0.78, 0.2), Color(0.35, 0.8, 1.0), Color(1.0, 0.45, 0.4), Color(0.5, 0.9, 0.45), Color(0.8, 0.55, 1.0)]

func _ready() -> void:
	_marca = _capa(_dibujar_marca)
	_marca.hide()
	_rojo = ColorRect.new()
	_rojo.color = Color(0.8, 0.05, 0.05, 0.0)
	_rojo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rojo)
	_azul = ColorRect.new()
	_azul.color = Color(0.03, 0.3, 0.45, 0.55)
	_azul.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_azul)
	_azul.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_azul.hide()
	_rojo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.95)])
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
	_estado = _texto(Control.PRESET_BOTTOM_LEFT, 24)
	_estado.offset_top -= 40
	_estado.offset_bottom -= 40
	_barras = _capa(_dibujar_barras)
	_robot = _capa(_dibujar_robot)
	_reticula = _capa(_dibujar_reticula)
	_aviso = _texto(Control.PRESET_CENTER_TOP, 26)
	_bajas = _texto(Control.PRESET_BOTTOM_RIGHT, 20)
	_bajas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_premios = HBoxContainer.new()
	_premios.add_theme_constant_override("separation", 14)
	_premios.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_premios.hide()
	add_child(_premios)
	_premios.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_premios.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_premios.grow_vertical = Control.GROW_DIRECTION_BOTH
	_mira = ColorRect.new()
	_mira.size = Vector2(5, 5)
	_mira.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	_mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_mira)
	partida.lado.partida = partida
	add_child(partida.lado)
	menu = Menu.new()
	menu.partida = partida
	add_child(menu)

func _capa(dibujo: Callable) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.draw.connect(dibujo)
	return c

# Punto rojo, aro y rayitas con borde oscuro: se ven sobre cualquier fondo y dejan libre el medio.
func _dibujar_reticula() -> void:
	var c := (_reticula.size * 0.5).round()
	var sombra := Color(0, 0, 0, 0.65)
	_reticula.draw_arc(c, 34.0, 0, TAU, 40, sombra, 4.0)
	_reticula.draw_arc(c, 34.0, 0, TAU, 40, Color(1, 1, 1, 0.9), 1.6)
	for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		_reticula.draw_line(c + d * 15.0, c + d * 34.0, sombra, 4.0)
		_reticula.draw_line(c + d * 16.0, c + d * 34.0, Color(1, 1, 1, 0.9), 1.6)
	_reticula.draw_circle(c, 4.0, sombra)
	_reticula.draw_circle(c, 2.6, Color(1, 0.16, 0.1))
	var texto := "x%d" % Jugador.ZOOM[_zoom]
	_reticula.draw_string_outline(ThemeDB.fallback_font, c + Vector2(42, -22), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Color.BLACK)
	_reticula.draw_string(ThemeDB.fallback_font, c + Vector2(42, -22), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)

# Cruz en el centro cuando la bala pega: blanca, amarilla en la cabeza, roja si elimina.
func _dibujar_marca() -> void:
	var c := _marca.size * 0.5
	for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		_marca.draw_line(c + d * 8.0, c + d * 18.0, Color(0, 0, 0, 0.7), 6.0)
		_marca.draw_line(c + d * 8.0, c + d * 18.0, _color_marca, 3.0)

# Vida y, si lleva, el chaleco.
# La vida del robot, arriba de todo, y dónde hay que pegarle.
func _dibujar_robot() -> void:
	var g := partida.robot()
	if g == null:
		return
	var letra := ThemeDB.fallback_font
	var ancho := minf(620.0, _robot.size.x * 0.5)
	var x := (_robot.size.x - ancho) * 0.5
	_robot.draw_rect(Rect2(x - 3, 93, ancho + 6, 24), Color(0, 0, 0, 0.6))
	_robot.draw_rect(Rect2(x, 96, ancho * g.vida / g.VIDA_MAX, 18), Color(0.92, 0.3, 0.2) if not g.abierto() else Color(1.0, 0.8, 0.2))
	_robot.draw_string(letra, Vector2(x, 111), "EL TOSTATRÓN", HORIZONTAL_ALIGNMENT_CENTER, ancho, 16)
	if partida.local.auto == g or not g.sano():
		return
	var cam := partida.jugador.camara
	for n in ["nucleo"] if g.abierto() else ["rodilla_i", "rodilla_d", "ojo"]:
		var q: Vector3 = g.partes[n].centro()
		if g.rotas.has(n) or cam.is_position_behind(q):
			continue
		var s := cam.unproject_position(q)
		var r := clampf(1700.0 / maxf(8.0, cam.global_position.distance_to(q)), 12.0, 90.0)
		_robot.draw_arc(s, r, 0, TAU, 28, Color(1.0, 0.8, 0.25, 0.8), 3)

func _dibujar_barras() -> void:
	if _visto.is_empty() or not _visto[0]:
		return
	var letra := ThemeDB.fallback_font
	var y := _barras.size.y - 44.0
	var x := 16.0
	for b in [[_visto[1], partida.local.vida_max if partida.local.poder else Peleador.VIDA_MAX, Color(0.86, 0.2, 0.16) if _visto[1] < 35 else Color(0.25, 0.72, 0.3), "Vida"], [_visto[2], Peleador.CHALECO_MAX, Color(0.25, 0.5, 0.9), "Chaleco"]]:
		if b[0] <= 0:
			continue
		var ancho: float = minf(2.4 * b[1], 420.0)
		_barras.draw_rect(Rect2(x - 3, y - 3, ancho + 6, 30), Color(0, 0, 0, 0.6))
		_barras.draw_rect(Rect2(x, y, ancho * b[0] / b[1], 24), b[2])
		_barras.draw_string(letra, Vector2(x + 8, y + 18), "%s %d" % [b[3], b[0]], HORIZONTAL_ALIGNMENT_LEFT, -1, 17)
		x += ancho + 14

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
	var tono := Color(0.72, 0, 0)
	if p.quema > 0.0 and p.vivo(): # prendido fuego: bordes naranjas que titilan
		tono = Color(1, 0.42, 0.05)
		falta = (0.85 if p.quema > Peleador.QUEMA_FUERTE else 0.45) + 0.15 * sin(Time.get_ticks_msec() * 0.03)
	_agonia.visible = falta > 0.01 and not partida.prueba.activa
	_agonia.modulate = Color(tono, falta)
	var ve := p.vivo() and not partida.prueba.activa and not panel_abierto() and not partida.campana.en_cine
	var ahora := [ve, p.vida, p.chaleco]
	if ahora != _visto:
		_visto = ahora
		_barras.queue_redraw()
	var a := Armas.LISTA[p.arma]
	_municion.visible = not partida.campana.en_cine and not a.melee and p.poder == 0 and p.vivo() and not p.al_volante() and not p.en_torreta() and p.estado != Peleador.E.MONTADO and not partida.prueba.activa and not panel_abierto()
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
	menu.abrir("partida")

# Pantalla roja y flecha que señala de dónde vino el golpe.
func dolor(desde: Vector3) -> void:
	_t_dolor = 0.8
	partida.mando.temblar(0.5, 0.15)
	_origen = desde

# --- Menú (ver menu.gd) ---

func abrir_menu(mensaje := "") -> void:
	if mensaje:
		menu.online(mensaje)
	else:
		menu.abrir("online")

func resultado(t: String) -> void:
	menu.resultado(t)

func ver_plantel() -> void:
	menu.ver()

func cerrar_panel() -> void:
	menu.cerrar()

func panel_abierto() -> bool:
	return menu.visible

func aviso(t: String, seg := 0.3) -> void:
	_aviso.text = partida.mando.t(t)
	_t_aviso = seg

func baja(autor: String, victima: String, causa := Peleador.M.GOLPE) -> void:
	if autor == "Vos":
		_bajas.text = "Eliminaste a " + victima
	elif victima == "Vos":
		_bajas.text = "Te eliminó " + autor if autor else "Quedaste afuera"
	else:
		_bajas.text = "%s eliminó a %s" % [autor, victima] if autor else "%s quedó afuera" % victima
	_bajas.text += "\n" + Risas.frase(causa)
	_t_baja = 4.0

# Los premios de la partida que terminó. Vacío: los saca.
func premios(lista: Array) -> void:
	for n in _premios.get_children():
		n.queue_free()
	_premios.visible = not lista.is_empty()
	for i in lista.size():
		var c := PanelContainer.new()
		var s := StyleBoxFlat.new()
		s.bg_color = Color(0.09, 0.08, 0.14, 0.92)
		s.border_color = COLORES_PREMIO[i % COLORES_PREMIO.size()]
		s.border_width_top = 7
		s.set_corner_radius_all(8)
		s.set_content_margin_all(14)
		c.add_theme_stylebox_override("panel", s)
		c.custom_minimum_size = Vector2(214, 0)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var v := VBoxContainer.new()
		c.add_child(v)
		for k in 3:
			var l := Label.new()
			l.text = str(lista[i][k])
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.add_theme_font_size_override("font_size", [18, 28, 16][k])
			l.add_theme_color_override("font_color", [s.border_color, Color.WHITE, Color(0.8, 0.8, 0.86)][k])
			v.add_child(l)
		_premios.add_child(c)
		c.modulate.a = 0.0 # entran de a uno
		create_tween().tween_property(c, "modulate:a", 1.0, 0.35).set_delay(0.5 + 0.45 * i)

var reloj := Cronometro.new()

func _process(delta: float) -> void:
	_t_aviso -= delta
	if reloj.paso(delta, partida.local, partida.mapa):
		aviso("Vuelta: %s%s" % [Cronometro.texto(reloj.ultima), "   ¡TU MEJOR TIEMPO!" if reloj.ultima == reloj.mejor else "   (la mejor: %s)" % Cronometro.texto(reloj.mejor)], 3.0)
	_t_baja -= delta
	_t_marca -= delta
	_ver_vida_y_balas()
	_marca.visible = _t_marca > 0.0
	_mira.visible = _punto and not partida.local.primera
	_reticula.visible = _punto and partida.local.primera
	var costado := partida.mapa.costado # ahí cada jugador tiene su ficha: ver costado.gd
	_barras.visible = not costado
	_robot.visible = partida.robot() != null and not panel_abierto()
	if _robot.visible:
		_robot.queue_redraw()
	_estado.visible = not costado
	if costado:
		_mira.hide()
		_municion.hide()
		_agonia.visible = _agonia.visible and partida.extras.is_empty()
	if _reticula.visible and _zoom != partida.jugador.zoom:
		_zoom = partida.jugador.zoom
		_reticula.queue_redraw()
	_t_dolor = maxf(0.0, _t_dolor - delta)
	_rojo.color.a = _t_dolor * 0.28
	_rojo.visible = _t_dolor > 0.0 # invisible pero dibujada, igual costaba
	var hacia := _origen - partida.local.global_position
	if partida.local.estado == Peleador.E.MONTADO and partida.local.vivo():
		aviso("¡Te lleva un misil! Dirigilo con el mouse")
	_flecha.visible = _t_dolor > 0.0 and hacia.length() > 0.5 and not costado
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
	var ojo := partida.jugador.camara.global_position
	_azul.visible = partida.mapa.agua_en(ojo) > ojo.y
	_consejo = 5.0 if (partida.local.auto != null) != _montaba else _consejo - 0.2
	_montaba = partida.local.auto != null
	_fps.text = "FPS %d   (peor cuadro: %d ms)   3D %d%%" % [Engine.get_frames_per_second(), roundi(_peor_visto * 1000), roundi(get_viewport().scaling_3d_scale * 100)]
	if partida.red.es_cliente():
		_fps.text += "   red %d ms" % partida.red.latencia
	var p := partida.local
	var a := Armas.LISTA[p.arma]
	for l in [_estado, _fps, _tabla, _azules, _rojos, _bajas]: # con el menú abierto, que no se mezclen
		l.modulate.a = 0.0 if panel_abierto() or partida.campana.en_cine else 1.0
	_punto = (p.pilotea() or p.artilla() or p.en_torreta() or p.poder > 0 or p.auto is Gigante or not a.melee and not p.al_volante()) and p.vivo() and not partida.prueba.activa and not panel_abierto() and not partida.campana.en_cine
	if not p.vivo():
		_estado.text = "Te derribaron: un compañero te puede levantar quedándose a tu lado" if partida.campana.activa else "Reapareces en %.1f" % maxf(0, p.reaparece)
	elif p.al_volante():
		_estado.text = "%s %d%%   |   %d km/h" % [p.auto.nombre.capitalize(), ceili(p.auto.vida * 100.0 / p.auto.VIDA_MAX), absf(p.auto.rapidez) * 3.6]
		if p.auto is Cohete:
			_estado.text = "Mochila cohete   |   nafta %d%%   |   %d km/h   |   altura %d m\nW: volar hacia donde mirás   Clic: a fondo   Espacio / Ctrl: subir / bajar   E: sacártela" % [ceili((p.auto as Cohete).nafta * 100.0), p.auto.rapidez * 3.6, maxf(0.0, p.auto.global_position.y)]
			if (p.auto as Cohete).nafta < 0.2:
				aviso("¡Poca nafta! Se recarga quieto en el piso")
			elif (p.auto as Cohete).en_limite():
				aviso("Hasta acá llega la cúpula")
			elif _consejo > 0.0:
				aviso("Chocá gente volando: la tirás lejos")
		elif p.auto is Gigante:
			_estado.text = "W A S D: caminar y girar   Clic: puñetazo (a lo alto, manotazo)\nClic derecho: rayo   Espacio: pisotón   R: tostadas"
		elif p.auto is Pesada:
			_estado.text += "\nClic: %s   E: bajar" % {Auto.Clase.EXCAVADORA: "bajar la pala", Auto.Clase.DEMOLEDORA: "revolear la bola", Auto.Clase.APLANADORA: "acelerón"}[p.auto.clase]
			if p.auto.vida < p.auto.VIDA_MAX * 0.25:
				aviso("¡La máquina está por explotar!")
		if p.artilla():
			_estado.text += "\nClic: ametralladora"
		if p.auto is Helicoptero:
			_estado.text += "   |   altura %d m\nEspacio: subir   Ctrl: bajar   Clic: minigun   E: saltar" % p.auto.global_position.y
			if partida.mapa.misiles_heli:
				var falta := ceili((p.auto as Helicoptero).espera_misiles)
				_estado.text += "\nClic derecho: misiles %s" % ("LISTOS" if falta <= 0 else "en %d s" % falta)
			if (p.auto as Helicoptero).cayendo:
				aviso("¡SE CAE! E: saltar en paracaídas")
			elif (p.auto as Helicoptero).en_limite():
				aviso("Hasta acá llega la cúpula")
			elif p.auto.vida < p.auto.VIDA_MAX * 0.25:
				aviso("¡Se prende fuego!")
		elif p.auto.pinchadas():
			_estado.text += "   |   ruedas pinchadas: %d" % p.auto.pinchadas()
	else:
		_estado.text = "%s %s" % [a.nombre, "" if a.melee else ("recargando" if p.recargando > 0 else "%d / %d" % [p.balas[p.arma], p.reservas[p.arma]])]
		var fila := ""
		for s in range(1, 4):
			var n: String = Armas.LISTA[p.slots[s]].nombre if p.slots[s] >= 0 else "-"
			fila += ("[%d %s]   " if s == p.slot else "%d %s   ") % [s, n]
		_estado.text = fila + "\n" + _estado.text
		if p.auto is MotoGP:
			_estado.text = "%d km/h\n" % roundi(absf(p.auto.rapidez) * 3.6) + _estado.text
		if p.con_mochila():
			_estado.text = "Mochila cohete   |   altura %d m\nEspacio / Ctrl: subir / bajar   Shift: a fondo   E: sacártela\n" % maxf(0.0, p.global_position.y) + _estado.text
		elif partida.mapa.mochila_libre and p.auto == null and not p.poder:
			_estado.text = "E: ponerte la mochila cohete\n" + _estado.text
		if p.en_torreta():
			_estado.text = "Ametralladora fija: balas sin límite"
		if p.nadando:
			if p.aire < Peleador.AIRE:
				_estado.text = "AIRE %d%%\n" % maxi(0, ceili(p.aire * 100.0 / Peleador.AIRE)) + _estado.text
			if a.slot == 3:
				aviso("En el agua solo sirven las pistolas (2) y los golpes (1)")
		if p.pasajero() and p.auto.cerrado:
			_estado.text = "%s %d%%\n" % [p.auto.nombre.capitalize(), ceili(p.auto.vida * 100.0 / p.auto.VIDA_MAX)] + _estado.text
		var o := {} if partida.mapa.costado else partida.objetos.para_agarrar(p)
		if p.quema > 0.0:
			aviso("¡TE ESTÁS QUEMANDO! " + ("Shift: rodar para apagarte" if p.auto == null else "E: bajate y rodá con Shift"))
		elif o:
			aviso("E: agarrar " + Objetos.nombre(o.tipo))
		elif p.auto == null and partida.objetos.caja_cerca(p):
			aviso(Objetos.nombre(partida.objetos.caja_cerca(p).tipo) + ": rompela a golpes o a tiros")
		elif p.auto:
			if _consejo > 0.0 and p.pasajero():
				aviso("Vas con %s   Clic: disparar   E: bajar" % (p.auto.conductor.nombre if p.auto.conductor else "nadie"))
			elif _consejo > 0.0 and p.con_mochila():
				aviso("¡A volar! La mochila no se gasta. Clic: disparar mientras volás")
			elif _consejo > 0.0: # solo al principio
				aviso("Espacio: frenar   Ctrl: willy   E: bajar" if p.auto is MotoGP else "Clic: disparar   Espacio: saltar   Ctrl: %s   E: bajar" % ("embestir" if p.auto is Animal else "morder" if p.auto is Dino else "willy"))
		elif p.paracaidas:
			aviso("WASD: dirigir el paracaídas   Espacio: soltarlo")
		elif partida.autos.any(func(v): return (v is Buggy or v is Dino or v is Cohete) and v.trabado() and v.global_position.distance_to(p.global_position) < 3.5):
			aviso("Esto no está en esta partida")
		elif partida.vehiculo_cerca(p):
			var v := partida.vehiculo_cerca(p)
			aviso(("E: ponértela (%s)" if v is Cohete else "E: subir (%s)") % v.nombre if v.conductor == null else "E: subir con %s (%s)" % [v.conductor.nombre, v.nombre])
	_estado.text = partida.mando.t(_estado.text)
	if reloj.va >= 0.0:
		_estado.text = "VUELTA %s%s\n" % [Cronometro.texto(reloj.va), "   MEJOR %s" % Cronometro.texto(reloj.mejor) if reloj.mejor > 0.0 else ""] + _estado.text
	for l in [_tabla, _azules, _rojos]:
		l.visible = not partida.campana.activa
	if p.poder and p.vivo():
		_estado.text = "%s\n%s" % [Poderes.nombre(p.poder), partida.mando.t(Poderes.DATOS[p.poder].ayuda)]
	elif partida.campana.tiene("gancho") and p.vivo() and p.auto == null:
		_estado.text += partida.mando.t("\nQ: gancho")
	if partida.campana.activa:
		return
	var orden := partida.peleadores.filter(func(x): return x.activo)
	orden.sort_custom(func(x, y): return x.bajas > y.bajas)
	var seg := int(maxf(0, partida.tiempo))
	var filas := "%d:%02d   a %d kills\n" % [seg / 60, seg % 60, Partida.META_EQUIPO if partida.con_equipos else Partida.META_BAJAS] if not partida.mapa.gigante else "%d:%02d   daño al robot\n" % [seg / 60, seg % 60]
	var de_a_equipos := partida.con_equipos and not partida.mapa.gigante
	_azules.visible = de_a_equipos
	_rojos.visible = de_a_equipos
	if partida.sorpresa.cual:
		filas = "%s\n" % Sorpresa.DATOS[partida.sorpresa.cual][0] + filas
	if de_a_equipos:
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
