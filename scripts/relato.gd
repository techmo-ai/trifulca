class_name Relato
extends CanvasLayer
# Lo que se ve de la historia: objetivo, flecha, vida de los jefes, diálogos, títulos y franjas de cine.
const COLORES := {"ZIRA": Color(0.8, 0.65, 1.0), "VISITANTE": Color(0.8, 0.65, 1.0), "TITAN": Color(0.85, 0.75, 0.4), "CARCAJADA": Color(0.8, 0.5, 1.0), "RISOTADA": Color(0.7, 1.0, 0.4), "DOCTORA": Color(0.5, 0.95, 0.9), "ALMIRANTE": Color(0.6, 0.75, 1.0), "PACIENTE": Color(0.6, 1.0, 0.4), "P8": Color(0.8, 0.5, 1.0), "CARNICERO": Color(1.0, 0.55, 0.5), "FOSFORO": Color(1.0, 0.6, 0.2), "FOSFORA": Color(1.0, 0.8, 0.25), "COLOSO": Color(1.0, 0.4, 0.3), "GENERAL": Color(0.85, 0.75, 0.4), "MAGO": Color(1.0, 0.45, 0.45)}
var c: Campana
var _lienzo: Control
var _objetivo: Label
var _dialogo: PanelContainer
var _quien: Label
var _texto: Label
var _t_dialogo := 0.0
var _letras := 0.0
var _grande: Label
var _chico: Label
var _t_titulo := 0.0
var _cine := 0.0

func _ready() -> void:
	layer = 2
	_lienzo = Control.new()
	_lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lienzo)
	_lienzo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lienzo.draw.connect(_dibujar)
	_objetivo = _letra(22, Control.PRESET_TOP_LEFT)
	_objetivo.position = Vector2(16, 46)
	_grande = _letra(54, Control.PRESET_HCENTER_WIDE)
	_chico = _letra(26, Control.PRESET_HCENTER_WIDE)
	for l in [_grande, _chico]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dialogo = PanelContainer.new()
	var caja := StyleBoxFlat.new()
	caja.bg_color = Color(0.04, 0.05, 0.08, 0.86)
	caja.set_corner_radius_all(10)
	caja.set_content_margin_all(14)
	_dialogo.add_theme_stylebox_override("panel", caja)
	_dialogo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogo.custom_minimum_size = Vector2(620, 96)
	add_child(_dialogo)
	_dialogo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 92)
	_dialogo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dialogo.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var v := VBoxContainer.new()
	_dialogo.add_child(v)
	_quien = Label.new()
	_quien.add_theme_font_size_override("font_size", 20)
	v.add_child(_quien)
	_texto = Label.new()
	_texto.add_theme_font_size_override("font_size", 24)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size.x = 590
	v.add_child(_texto)
	limpiar()

func _letra(tam: int, zona: Control.LayoutPreset) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	l.set_anchors_and_offsets_preset(zona)
	return l

func limpiar() -> void:
	_t_dialogo = 0.0
	_t_titulo = 0.0
	_dialogo.hide()
	_grande.hide()
	_chico.hide()
	ver()

func ver() -> void:
	visible = c.activa
	var t: String = c.estado.objetivo
	if t and c.estado.quedan > 0:
		t += "   (quedan %d)" % c.estado.quedan
	_objetivo.text = "► " + c.partida.mando.t(t) if t else ""

# "H0" a "H2" son los héroes, con el nombre del personaje que eligió cada uno.
func nombre(quien: String) -> String:
	if quien.length() == 2 and quien[0] == "H":
		return Partida.PERSONAJES.get(c.partida.peleadores[clampi(int(quien[1]), 0, 2)].estilo, "")
	return Enemigos.nombre(quien)

func dice(quien: String, texto: String, seg: float) -> void:
	_quien.text = nombre(quien).to_upper()
	_quien.add_theme_color_override("font_color", COLORES.get(quien, Color(0.5, 0.85, 1.0)))
	_texto.text = c.partida.mando.t(texto)
	_texto.visible_characters = 0
	_letras = 0.0
	_t_dialogo = seg
	_dialogo.show()
	_dialogo.reset_size()

func titulo(chico: String, grande: String) -> void:
	_chico.text = chico
	_grande.text = grande
	_grande.modulate = Color.WHITE
	_t_titulo = 3.2
	_acomodar(-150)

func gano(nombre_mision: String, premio: Array) -> void:
	_grande.text = "¡MISIÓN CUMPLIDA!"
	_grande.modulate = Color(1.0, 0.85, 0.3)
	_chico.text = nombre_mision + ("\n\nNUEVO:  %s\n%s" % premio if premio else "")
	_t_titulo = 8.5
	_acomodar(-130)

func _acomodar(y: float) -> void:
	_grande.offset_top = y
	_chico.offset_top = y + 74 if _t_titulo > 5.0 else y - 34
	_grande.visible = true
	_chico.visible = true

func _process(delta: float) -> void:
	if not visible:
		return
	var tapa := c.partida.hud.panel_abierto()
	_t_dialogo -= delta
	_letras += delta * 45.0
	_texto.visible_characters = int(_letras)
	_dialogo.visible = _t_dialogo > 0.0 and not tapa
	_t_titulo -= delta
	for l in [_grande, _chico]:
		l.visible = _t_titulo > 0.0 and not tapa
		l.modulate.a = clampf(_t_titulo * 2.0, 0.0, 1.0)
	_objetivo.visible = not tapa and not c.en_cine
	_cine = move_toward(_cine, float(c.en_cine), delta * 3.0)
	_lienzo.visible = not tapa
	_lienzo.queue_redraw()

func _dibujar() -> void:
	var t := _lienzo.size
	var letra := ThemeDB.fallback_font
	if _cine > 0.0:
		_lienzo.draw_rect(Rect2(0, 0, t.x, 74 * _cine), Color.BLACK)
		_lienzo.draw_rect(Rect2(0, t.y - 74 * _cine, t.x, 74 * _cine), Color.BLACK)
		_lienzo.draw_string(letra, Vector2(t.x - 190, t.y - 28), c.partida.mando.t("Enter: saltar"), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.6 * _cine))
	if c.en_cine:
		return
	var y := 24.0
	if c.estado.sigilo:
		var alarma: bool = c.estado.alarma
		_lienzo.draw_string_outline(letra, Vector2(0, 40), "¡ALARMA!" if alarma else ("AGACHADO: casi no los ven" if c.partida.local.agachado else c.partida.mando.t("SIGILO: Ctrl para agacharse")), HORIZONTAL_ALIGNMENT_CENTER, t.x, 22, 6, Color(0, 0, 0, 0.8))
		_lienzo.draw_string(letra, Vector2(0, 40), "¡ALARMA!" if alarma else ("AGACHADO: casi no los ven" if c.partida.local.agachado else c.partida.mando.t("SIGILO: Ctrl para agacharse")), HORIZONTAL_ALIGNMENT_CENTER, t.x, 22, Color(1.0, 0.35, 0.3) if alarma else Color(1.0, 0.9, 0.5))
	for j in c.estado.jefes: # barras de vida de los jefes
		var nombre_jefe: String
		var parte := 0.0
		var color := Color(0.85, 0.16, 0.14)
		if int(j[0]) < 0: # hecho de partes: la barra suma lo que queda de todas
			nombre_jefe = j[2]
			var entero := 0.0
			for q in c.maquinas:
				if j.size() < 4 or q.id in j[3]:
					parte += q.vida
					entero += q.vida_max
			parte /= maxf(1.0, entero)
			if parte <= 0.0 and j.size() > 3:
				continue
		else:
			var p: Peleador = c.partida.peleadores[clampi(int(j[0]), 0, c.partida.peleadores.size() - 1)]
			if not p.vivo():
				continue
			nombre_jefe = p.nombre
			parte = p.vida / maxf(1.0, j[1])
			if p.estado == Peleador.E.ATONTADO:
				color = Color(1.0, 0.8, 0.2)
		var ancho := t.x * 0.42
		var x := (t.x - ancho) * 0.5
		_lienzo.draw_rect(Rect2(x - 4, y - 4, ancho + 8, 26), Color(0, 0, 0, 0.7))
		_lienzo.draw_rect(Rect2(x, y, ancho * clampf(parte, 0.0, 1.0), 18), color)
		for k in [0.33, 0.66]:
			_lienzo.draw_rect(Rect2(x + ancho * k - 1, y, 2, 18), Color(0, 0, 0, 0.7))
		_lienzo.draw_string_outline(letra, Vector2(x, y + 42), nombre_jefe.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, ancho, 20, 6, Color(0, 0, 0, 0.8))
		_lienzo.draw_string(letra, Vector2(x, y + 42), nombre_jefe.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, ancho, 20)
		y += 54
	var cam := c.partida.jugador.camara
	var yo := c.partida.local
	if c.estado.meta != Vector3.INF:
		_senal(cam, c.estado.meta + Vector3.UP * 1.6, Color(1.0, 0.82, 0.25), "%d m" % yo.global_position.distance_to(c.estado.meta), letra)
	for q in c.estado.bocas: # por dónde salen
		var pronto: bool = c.bocas.avisa.has(q)
		if pronto or q.distance_to(yo.global_position) < 40.0:
			_senal(cam, q + Vector3.UP * 3.2, Color(1.0, 0.7, 0.15) if pronto and fmod(c.bocas._t, 0.4) < 0.25 else Color(1.0, 0.5, 0.42), "¡VIENEN POR ACÁ!" if pronto else "Salen por acá", letra)
	for q in c.maquinas: # lo que hay que romper, con su vida
		var lejos := q.centro().distance_to(yo.global_position)
		if q.sana() and not q.tapada and lejos < 75.0 and not cam.is_position_behind(q.centro()):
			var s := cam.unproject_position(q.centro())
			var g := clampf(900.0 / maxf(8.0, lejos), 14.0, 60.0)
			_lienzo.draw_arc(s, g, 0, TAU, 28, Color(1.0, 0.45, 0.2, 0.75), 3)
			_lienzo.draw_arc(s, g + 6, -PI / 2, -PI / 2 + TAU * q.vida / q.vida_max, 28, Color(1.0, 0.85, 0.3), 4)
	if c.estado.sigilo and not c.estado.alarma:
		for p in c.enemigos():
			if p.global_position.distance_to(yo.global_position) < 2.8 and c.por_sorpresa(yo, p):
				_senal(cam, p.global_position + Vector3.UP * 1.9, Color(0.5, 1.0, 0.6), "Golpe: derribo silencioso", letra)
	for h in c.heroes():
		if h != yo and not h.vivo():
			_senal(cam, h.global_position + Vector3.UP * 1.2, Color(1.0, 0.35, 0.3), "¡Ayuda a %s!" % h.nombre, letra)
			_circulo(cam, h, h.reaparece)

func _circulo(cam: Camera3D, h: Peleador, falta: float) -> void:
	var q := h.global_position + Vector3.UP * 0.6
	if falta < 0.99 and not cam.is_position_behind(q):
		_lienzo.draw_arc(cam.unproject_position(q), 30, -PI / 2, -PI / 2 + TAU * (1.0 - falta), 32, Color(0.4, 1.0, 0.5), 7)

# Rombo sobre el lugar; si queda fuera de la pantalla, en el borde.
func _senal(cam: Camera3D, pos: Vector3, color: Color, texto: String, letra: Font) -> void:
	var t := _lienzo.size
	var q := cam.unproject_position(pos)
	if cam.is_position_behind(pos):
		q = Vector2(t.x - q.x, t.y)
	q = q.clamp(Vector2(60, 110), t - Vector2(60, 110))
	var r := 11.0
	_lienzo.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -r - 3), q + Vector2(r + 3, 0), q + Vector2(0, r + 3), q + Vector2(-r - 3, 0)]), Color(0, 0, 0, 0.7))
	_lienzo.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -r), q + Vector2(r, 0), q + Vector2(0, r), q + Vector2(-r, 0)]), color)
	_lienzo.draw_string_outline(letra, q + Vector2(-100, 34), texto, HORIZONTAL_ALIGNMENT_CENTER, 200, 17, 5, Color(0, 0, 0, 0.8))
	_lienzo.draw_string(letra, q + Vector2(-100, 34), texto, HORIZONTAL_ALIGNMENT_CENTER, 200, 17, color)
