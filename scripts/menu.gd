class_name Menu
extends Control
# Menú principal: a la izquierda las secciones, a la derecha lo que se elige, y JUGAR siempre a la vista.
const ACENTO := Color(1.0, 0.62, 0.16)
const VERDE := Color(0.22, 0.66, 0.3)
const SECCIONES := {"campana": "Campaña", "partida": "Partida", "costado": "De costado (2D)", "personajes": "Personajes", "online": "Jugar online", "opciones": "Opciones", "controles": "Controles"}
const AMIGOS := 6 # cuántas partidas de otros recuerda
const TECLAS := [["W A S D", "Moverse"], ["Ctrl", "Tocarla una vez: correr. De nuevo, o quedarse quieto: dejar de correr"], ["Espacio", "Saltar y trepar bordes"], ["C / B", "Agacharse / bailar"],
	["Shift", "Rodar. Corriendo: tackle. ¡También apaga el fuego!"], ["Clic izquierdo", "Pegar o disparar"], ["Clic derecho", "Apuntar con mira (ruedita o Z: zoom), o bloquear"], ["Salto + clic", "Patada voladora (sin arma de fuego)"],
	["1  2  3", "Golpes, pistola, arma grande"], ["R / T", "Recargar / mantener T: morir y reaparecer"], ["G / Q", "Tirar el arma / gancho"], ["E", "Agarrar un arma, subir o bajar de un vehículo"], ["Ruedita (clic)", "Al manejar, volver a mirar adelante"],
	["Bici", "Espacio: saltar. Ctrl: willy. Clic: disparar"], ["Helicóptero", "Espacio: subir. Ctrl: bajar. Clic: minigun"], ["F6 / F7", "Calidad / volumen"], ["F11 / Esc", "Pantalla completa / este menú"]]
var partida: Partida
var x: Button
var bots_menos: Button
var bots_mas: Button
var niveles: Array[Button] = []
var filas: Array[Dictionary] = []
var elegidos: Array[Button] = [] # un botón por personaje, en el orden de PERSONAJES
var _pestanas := {}
var _paginas := {}
var _titulo: Label
var _jugar: Button
var _mapas: Array[Button] = []
var _sorpresas: Array[Button] = []
var _pilotos: Array[Button] = []
var _modos: Array[Button] = []
var _calidades: Array[Button] = []
var _mandos: Array[Button] = []
var _camaras: Array[Button] = []
var _invertidos: Array[Button] = []
var _ayudas: Array[Button] = []
var _vibras: Array[Button] = []
var _cuales: Array[Button] = []
var _joystick: Label
var _de_joystick: Control
var _grilla: GridContainer
var _cambios: Control # para personalizar los botones del joystick
var _de_botones := [] # [botón, mapa, acción]
var _seccion := "partida"
var _bordes: Array[Button] = []
var _volumenes: Array[Button] = []
var _musicas: Array[Button] = []
var _misiones: Array[Button] = []
var _seguir: Button
var _niveles_campana: Array[Button] = []
var _que_nivel: Label
var _invitar: Button
var _entrar: Button
var _codigo_campana: Button
var _de_costado: Array[Button] = []
var _en_casa_b: Array[Button] = []
var _controles := [] # [fila, botón, ayuda] de cada jugador de esta PC
var _rotar: Button
var _nota_costado: Label
var _equipo: Label
var _de_a_tres: Label
var _dejar: Button
var _aviso_campana: Label
var _pantallas: Array[Button] = []
var _cuantos: Label
var _en_uso: Label
var _mensaje: Label
var _en_casa := ""
var _nombre: LineEdit
var _direccion: LineEdit
var _salir: Button
var _abriendo := false
var _avisado := false
var _codigo: Button # muestra el código y lo copia
var mio := "" # código de esta PC: se inventa una sola vez y no cambia
var amigos: Array = [] # [código, nombre] de las partidas a las que ya se entró, la última primero
var _de_amigos: HFlowContainer
var _ya_sirve := false # los demás ya pueden entrar con el código
var _resultado: Label
var _muestra: SubViewport
var _modelo: Cuerpo
var _mostrado := ""
var _quien: Label
var _pista: Label
var _editando := 0 # lugar al que se le cambia el personaje

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = _tema()
	var fondo := ColorRect.new()
	fondo.color = Color(0.045, 0.055, 0.085, 0.8)
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margen := MarginContainer.new()
	for l in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + l, 24)
	add_child(margen)
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lados := HBoxContainer.new()
	lados.add_theme_constant_override("separation", 34)
	margen.add_child(lados)
	# Izquierda
	var izq := _columna(lados, 10)
	izq.custom_minimum_size.x = 250
	_texto(izq, "TRIFULCA", 50, ACENTO)
	_texto(izq, "versión " + FileAccess.get_file_as_string("res://version.txt").strip_edges(), 16, Color(1, 1, 1, 0.5))
	_hueco(izq, 14)
	for s in SECCIONES:
		var b := _boton(izq, SECCIONES[s], abrir.bind(s))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.custom_minimum_size.y = 50
		_pestanas[s] = b
	var aire := Control.new()
	aire.size_flags_vertical = Control.SIZE_EXPAND_FILL
	izq.add_child(aire)
	_boton(izq, "Salir del juego", func(): get_tree().quit()).alignment = HORIZONTAL_ALIGNMENT_LEFT
	# Derecha
	var der := _columna(lados, 8)
	der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var arriba := HBoxContainer.new()
	der.add_child(arriba)
	_titulo = _texto(arriba, "", 32)
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x = _boton(arriba, " X ", func(): partida.jugar())
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	der.add_child(panel)
	_pagina_campana(panel)
	_pagina_partida(panel)
	_pagina_costado(panel)
	_pagina_personajes(panel)
	_pagina_online(panel)
	_pagina_opciones(panel)
	_pagina_controles(panel)
	_resultado = _texto(panel, "", 21)
	_resultado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_paginas["resultado"] = _resultado
	_jugar = _boton(der, "JUGAR   (Enter)", func(): partida.jugar())
	_jugar.custom_minimum_size = Vector2(320, 54)
	_jugar.size_flags_horizontal = Control.SIZE_SHRINK_END
	_jugar.add_theme_font_size_override("font_size", 28)
	for e in ["normal", "hover", "pressed"]:
		_jugar.add_theme_stylebox_override(e, _caja(VERDE.lightened(0.12) if e == "hover" else VERDE, 10))
	abrir("partida")

# --- Piezas ---

static func _caja(color: Color, radio := 8, margen := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radio)
	s.content_margin_left = margen + 4
	s.content_margin_right = margen + 4
	s.content_margin_top = margen * 0.5
	s.content_margin_bottom = margen * 0.5
	return s

static func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 20
	t.set_stylebox("normal", "Button", _caja(Color(0.17, 0.2, 0.28)))
	t.set_stylebox("hover", "Button", _caja(Color(0.25, 0.29, 0.4)))
	t.set_stylebox("pressed", "Button", _caja(ACENTO))
	t.set_stylebox("hover_pressed", "Button", _caja(ACENTO.lightened(0.15)))
	t.set_stylebox("disabled", "Button", _caja(Color(0.14, 0.15, 0.19, 0.7)))
	for c in ["font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", Color(0.1, 0.07, 0.03))
	var p := _caja(Color(0.09, 0.105, 0.155, 0.94), 12, 22)
	p.set_content_margin_all(18)
	t.set_stylebox("panel", "PanelContainer", p)
	t.set_stylebox("normal", "LineEdit", _caja(Color(0.04, 0.05, 0.08)))
	return t

func _columna(padre: Control, aire: int) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", aire)
	padre.add_child(v)
	return v

func _fila(padre: Control, aire := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", aire)
	padre.add_child(h)
	return h

func _hueco(padre: Control, alto: int) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = alto
	padre.add_child(c)

func _texto(padre: Control, t: String, tam := 20, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	padre.add_child(l)
	return l

func _boton(padre: Control, t: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(accion)
	padre.add_child(b)
	return b

# Título y una fila de botones, con el elegido en naranja.
func _elegir(padre: Control, titulo: String, opciones: Array, accion: Callable, columnas := 0, ancho := 120) -> Array[Button]:
	if titulo:
		_texto(padre, titulo, 18 if ancho == 120 else 15, Color(1, 1, 1, 0.6))
	var caja: Container = HBoxContainer.new() if columnas == 0 else GridContainer.new()
	if columnas:
		(caja as GridContainer).columns = columnas
	for s in ["separation", "h_separation", "v_separation"]:
		caja.add_theme_constant_override(s, 6 if columnas and s == "v_separation" else 10)
	padre.add_child(caja)
	var lista: Array[Button] = []
	for i in opciones.size():
		var b := _boton(caja, opciones[i], func():
			accion.call(i)
			partida.guardar_opciones()
			ver())
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(170 if columnas else ancho, 34 if columnas else 44)
		lista.append(b)
	return lista

# --- Secciones ---

func _pagina_campana(panel: Control) -> void:
	var v := _columna(panel, 9)
	_paginas["campana"] = v
	_niveles_campana = _elegir(v, "DIFICULTAD DE LA CAMPAÑA", Campana.NIVELES.map(func(n): return str(n.nombre).capitalize()), func(i): partida.campana.poner_dificultad(i))
	_que_nivel = _texto(v, "", 18, Color(1, 1, 1, 0.8))
	_de_a_tres = _texto(v, "EQUIPO DE 3: los lugares sin persona los ocupan bots", 18, Color(1, 1, 1, 0.6))
	var eq := _fila(v)
	_invitar = _boton(eq, "Jugarla online con amigos", _abrir_campana)
	_codigo_campana = _boton(eq, "", _copiar)
	_entrar = _boton(eq, "Entrar a la de un amigo", abrir.bind("online"))
	_equipo = _texto(v, "", 18, ACENTO)
	_equipo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_seguir = _boton(v, "", func(): _misionar(partida.campana.guardada[0], partida.campana.guardada[1]))
	_hueco(v, 2)
	_texto(v, "ELEGIR MISIÓN", 18, Color(1, 1, 1, 0.6))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for i in Campana.MISIONES.size():
		var b := _boton(g, "", _misionar.bind(i, 0))
		b.custom_minimum_size = Vector2(292, 36)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_misiones.append(b)
	_hueco(v, 2)
	_dejar = _boton(v, "Salir de la campaña", func(): partida.campana.salir())
	_aviso_campana = _texto(v, "", 19, ACENTO)
	_aviso_campana.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

# Abre la partida en línea sin salir de acá: el código queda a la vista y quien entra se suma al equipo.
func _abrir_campana() -> void:
	if not partida.red.en_linea():
		await _crear()
	if partida.red.en_linea():
		abrir("campana")

func _misionar(i: int, etapa: int) -> void:
	var error := partida.campana.empezar(i, etapa)
	_aviso_campana.text = error
	if error == "":
		partida.jugar()

func _ver_campana(cliente: bool) -> void:
	var c := partida.campana
	for i in _misiones.size():
		var abierta := i <= c.hechas
		_misiones[i].text = " %d.  %s%s" % [i + 1, Campana.MISIONES[i].nombre if abierta else "???", "   ✔" if i < c.hechas else ""]
		_misiones[i].disabled = cliente or not abierta
	_seguir.text = "SEGUIR:  %s%s" % [Campana.MISIONES[c.guardada[0]].nombre, ", punto %d" % (c.guardada[1] + 1) if c.guardada[1] else ""]
	_seguir.disabled = cliente
	_dejar.visible = c.activa and not cliente
	var n: int = clampi(int(c.estado.nivel), 0, 2) if cliente else c.dificultad
	_marcar(_niveles_campana, n, cliente)
	_que_nivel.text = Campana.NIVELES[n].que
	var en_linea := partida.red.en_linea()
	_invitar.visible = not en_linea
	_de_a_tres.visible = not en_linea
	_que_nivel.visible = not en_linea
	_entrar.visible = not en_linea
	_codigo_campana.visible = en_linea and not cliente
	_codigo_campana.text = _codigo.text
	var gente := []
	for i in partida.peleadores.size():
		if partida.peleadores[i].activo and partida.peleadores[i].equipo > 0 and partida.red.es_humano(i) and not cliente:
			gente.append(partida.peleadores[i].nombre)
	_equipo.visible = en_linea and not cliente
	_equipo.text = ("Ya pueden entrar: F2 → Jugar online, con tu código o con el botón que tiene tu nombre." if _ya_sirve else "Preparando la conexión: todavía no pueden entrar...") + "\nEn la partida: %s. Elegí la misión y arranca para todos; también pueden entrar con la misión empezada." % ", ".join(gente)
	if cliente:
		_aviso_campana.text = "La misión la elige quien creó la partida."

func _pagina_partida(panel: Control) -> void:
	var v := _columna(panel, 10)
	_paginas["partida"] = v
	var nombres := ["Ir cambiando"]
	for m in Mapa.LISTA.slice(0, Mapa.DE_COSTADO):
		nombres.append(m[0])
	_mapas = _elegir(v, "MAPA", nombres, func(i): partida.elegir_mapa(i - 1), 5)
	_hueco(v, 6)
	_modos = _elegir(v, "MODO", ["Todos contra todos", "Azules contra rojos", "Contra el robot"], func(i):
		if i == 2:
			partida.elegir_mapa(Mapa.ROBOT)
			return
		if partida.mapa.gigante:
			partida.elegir_mapa(Mapa.CIUDAD)
		partida.poner_equipos(i == 1))
	var dos := _fila(v, 30)
	_sorpresas = _elegir(_columna(dos, 4), "RONDAS SORPRESA Y LLUVIA DE ANIMALES", ["No", "Cada tanto", "En todas"], func(i): partida.sorpresas = i)
	_pilotos = _elegir(_columna(dos, 4), "EL ROBOT GIGANTE LO MANEJA", ["La máquina", "Nosotros, por turnos"], func(i):
		partida.robot_persona = i == 1
		if partida.mapa.gigante:
			partida.reiniciar())
	_hueco(v, 6)
	_texto(v, "BOTS", 18, Color(1, 1, 1, 0.6))
	var h := _fila(v)
	bots_menos = _boton(h, "  -  ", func(): _sumar_bots(-1))
	_cuantos = _texto(h, "", 22)
	_cuantos.custom_minimum_size.x = 260
	_cuantos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bots_mas = _boton(h, "  +  ", func(): _sumar_bots(1))
	_hueco(v, 6)
	niveles = _elegir(v, "DIFICULTAD DE LOS BOTS", Bot.NIVELES.map(func(n): return str(n.nombre).capitalize()), func(i): partida.dificultad = i)

func _pagina_costado(panel: Control) -> void:
	var v := _columna(panel, 8)
	_paginas["costado"] = v
	_texto(v, "Como un juego de peleas en 2D: la cámara mira de costado y entran hasta 3 en la misma PC.", 18, Color(1, 1, 1, 0.8))
	_de_costado = _elegir(v, "MAPA", Mapa.LISTA.slice(Mapa.DE_COSTADO).map(func(m): return m[0]) + ["Volver al 3D"], func(i):
		partida.elegir_mapa(Mapa.DE_COSTADO + i if i < _de_costado.size() - 1 else -1)
		if i == _de_costado.size() - 1 and partida.mapa.costado:
			partida.elegir_mapa(1), 4)
	_rotar = _boton(v, "", func():
		partida.rota_costado = not partida.rota_costado
		partida.guardar_opciones()
		ver())
	_rotar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_hueco(v, 4)
	_en_casa_b = _elegir(v, "CUÁNTOS JUEGAN EN ESTA PC", ["1", "2", "3"], func(i): partida.poner_en_casa(i + 1))
	for k in Costado.MAXIMO:
		var f := _fila(v)
		var quien := _texto(f, "Jugador %d" % (k + 1), 19, Costado.COLOR[k])
		quien.custom_minimum_size.x = 100
		var b := _boton(f, "", func(): _cambiar_control(k))
		b.custom_minimum_size.x = 210
		var t := _texto(f, "", 14, Color(1, 1, 1, 0.75))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_controles.append([f, b, t])
	_nota_costado = _texto(v, "", 15, Color(1, 1, 1, 0.65))
	_nota_costado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

# Pasa al próximo control que nadie esté usando.
func _cambiar_control(k: int) -> void:
	var n := Costado.NOMBRES.size()
	for paso in range(1, n):
		var c := (partida.controles[k] + paso) % n
		if c >= Costado.C.JOY1 + maxi(1, Input.get_connected_joypads().size()):
			continue
		var libre := true
		for o in partida.en_casa:
			var suyo := partida.controles[o]
			if o != k and (suyo == c or (suyo <= Costado.C.WASD and c <= Costado.C.WASD)):
				libre = false
		if libre:
			partida.controles[k] = c
			break
	partida.guardar_opciones()
	ver()

func _ver_costado(cliente: bool) -> void:
	if partida.mapa == null:
		return
	_marcar(_de_costado, partida.numero_mapa - Mapa.DE_COSTADO if partida.mapa.costado else _de_costado.size() - 1, cliente or partida.campana.activa)
	_rotar.text = "Al terminar la ronda: " + ("cambia de mapa" if partida.rota_costado else "sigue en el mismo")
	_rotar.disabled = cliente
	_marcar(_en_casa_b, partida.en_casa - 1)
	for k in _controles.size():
		var c := partida.controles[k]
		_controles[k][0].visible = k < partida.en_casa
		_controles[k][1].text = Costado.NOMBRES[c]
		_controles[k][2].text = Costado.AYUDA[c] if c < Costado.AYUDA.size() else ("Palancas: moverse y apuntar. Los botones, los de Controles" if Input.get_connected_joypads().size() > c - Costado.C.JOY1 else "No está conectado")
	_nota_costado.text = "Doble toque a un costado: correr. Los demás pueden entrar desde otra PC, en la misma red o por internet: Jugar online. " + ("Muchos teclados no registran tantas teclas juntas: si con 3 falla alguna, que uno use joystick. " if partida.en_casa > 2 else "") + ("El mapa lo elige quien creó la partida." if cliente else "Los bots se eligen en Partida.")

func _sumar_bots(n: int) -> void:
	partida.cantidad_bots = clampi(partida.cantidad_bots + n, 0, Partida.LUGARES - 1)
	partida.repartir()
	partida.pausar_bots(not partida.red.en_linea())
	partida.guardar_opciones()
	ver()

func _pagina_personajes(panel: Control) -> void:
	var h := _fila(panel, 24)
	_paginas["personajes"] = h
	var a := _columna(h, 5)
	a.custom_minimum_size.x = 270
	_texto(a, "QUIÉNES JUEGAN", 18, Color(1, 1, 1, 0.6))
	for i in Partida.LUGARES:
		var f := _fila(a, 6)
		var b := _boton(f, "", func():
			_editando = i
			ver())
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.custom_minimum_size = Vector2(190, 38)
		var e := _boton(f, "", func():
			partida.cambiar_lugar(i, partida.peleadores[i].estilo, 3 - partida.peleadores[i].equipo)
			partida.guardar_opciones()
			ver())
		e.custom_minimum_size.x = 74
		filas.append({"fila": f, "boton": b, "equipo": e})
	var c := _columna(h, 8)
	_pista = _texto(c, "", 18, Color(1, 1, 1, 0.6))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	c.add_child(g)
	for e in Partida.PERSONAJES:
		var b := _boton(g, Partida.PERSONAJES[e], func():
			partida.cambiar_lugar(_editando, e, partida.peleadores[_editando].equipo)
			partida.guardar_opciones()
			ver())
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(130, 50)
		elegidos.append(b)
	var d := _columna(h, 4)
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var marco := SubViewportContainer.new()
	marco.custom_minimum_size = Vector2(240, 380)
	marco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	marco.stretch = true
	d.add_child(marco)
	_muestra = SubViewport.new()
	_muestra.own_world_3d = true
	_muestra.transparent_bg = true
	_muestra.render_target_update_mode = SubViewport.UPDATE_DISABLED
	marco.add_child(_muestra)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.0, 3.3)
	cam.fov = 38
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
	_quien = _texto(d, "", 26, ACENTO)
	_quien.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _pagina_online(panel: Control) -> void:
	var v := _columna(panel, 12)
	_paginas["online"] = v
	_mensaje = _texto(v, "", 20)
	_mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hueco(v, 4)
	_nombre = _campo(v, "Tu nombre", 12)
	_boton(v, "Crear una partida en esta PC", _crear)
	_codigo = _boton(v, "", _copiar)
	_hueco(v, 6)
	_de_amigos = HFlowContainer.new()
	_de_amigos.add_theme_constant_override("h_separation", 10)
	v.add_child(_de_amigos)
	_direccion = _campo(v, "Código o dirección de quien creó la partida", 80)
	_boton(v, "Unirme a esa partida", _unirse)
	_hueco(v, 10)
	partida.red.encuentro.cambio.connect(_ver_codigo)
	_salir = _boton(v, "Salir de la partida online", func(): partida.red.salir("Saliste de la partida."))
	var c := ConfigFile.new()
	if c.load("user://online.cfg") == OK:
		_nombre.text = str(c.get_value("online", "nombre", ""))
		_direccion.text = str(c.get_value("online", "direccion", ""))
		mio = str(c.get_value("online", "codigo", ""))
		var l: Variant = c.get_value("online", "amigos", [])
		if l is Array:
			amigos = (l as Array).filter(func(a): return a is Array and a.size() == 2 and Puerta.es_codigo(str(a[0]))).slice(0, AMIGOS)
	if not Puerta.es_codigo(mio):
		mio = Puerta.nuevo_codigo()
		_guardar_datos()
	_codigo.text = _texto_codigo()
	_ver_amigos()

func _texto_codigo() -> String:
	return "TU CÓDIGO:  %s   (siempre el mismo; clic para copiarlo)" % mio

func _ver_amigos() -> void:
	for b in _de_amigos.get_children():
		_de_amigos.remove_child(b)
		b.queue_free()
	for a in amigos:
		_boton(_de_amigos, "Entrar a la partida de " + str(a[1]), func():
			_direccion.text = a[0]
			_unirse())

# Entró a la partida de alguien con su código: la próxima vez alcanza con un botón.
func recordar(codigo: String, nombre: String) -> void:
	if not Puerta.es_codigo(codigo) or codigo == mio or (amigos and amigos[0] == [codigo, nombre]):
		return
	amigos = amigos.filter(func(a): return a[0] != codigo)
	amigos.push_front([codigo, nombre])
	amigos = amigos.slice(0, AMIGOS)
	_guardar_datos()
	_ver_amigos()

func _campo(padre: Control, pista: String, largo: int) -> LineEdit:
	var l := LineEdit.new()
	l.placeholder_text = pista
	l.max_length = largo
	padre.add_child(l)
	return l

func _pagina_opciones(panel: Control) -> void:
	var v := _columna(panel, 8)
	_paginas["opciones"] = v
	_calidades = _elegir(v, "CALIDAD: más baja, más fluido", ["Automática", "Mínima", "Baja", "Media", "Alta"], func(i): partida.poner_calidad(i - 1))
	_en_uso = _texto(v, "", 17, ACENTO)
	var f := _fila(v, 34)
	_bordes = _elegir(_columna(f, 8), "BORDE NEGRO", ["Sí", "No"], func(i): Modelo.poner_borde(i == 0))
	_pantallas = _elegir(_columna(f, 8), "PANTALLA", ["Ventana", "Completa"], func(i): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if i else DisplayServer.WINDOW_MODE_WINDOWED))
	f = _fila(v, 34)
	_volumenes = _elegir(_columna(f, 8), "VOLUMEN", ["100%", "50%", "Nada"], func(i): partida.sonidos.poner_volumen(i))
	_musicas = _elegir(_columna(f, 8), "MÚSICA", ["Sí", "No"], func(i): partida.sonidos.poner_musica(i == 0))
	_mandos = _elegir(v, "SE JUEGA CON", ["Lo que toques", "Teclado y mouse", "Joystick"], func(i): partida.mando.poner_modo(i))
	_joystick = _texto(v, "", 17, ACENTO)
	_de_joystick = _fila(v, 18)
	_camaras = _elegir(_columna(_de_joystick, 8), "CÁMARA", ["Lenta", "Media", "Rápida"], func(i): partida.mando.velocidad = i, 0, 82)
	_invertidos = _elegir(_columna(_de_joystick, 8), "VISTA INVERTIDA", ["Sí", "No"], func(i): partida.mando.invertido = i == 0, 0, 62)
	_ayudas = _elegir(_columna(_de_joystick, 8), "AYUDA AL APUNTAR", ["Sí", "No"], func(i): partida.mando.ayuda = i == 0, 0, 62)
	_vibras = _elegir(_columna(_de_joystick, 8), "VIBRACIÓN", ["Sí", "No"], func(i):
		partida.mando.vibra = i == 0, 0, 62)
	_boton(v, "Medir el rendimiento (F5, tarda 1 minuto)", func():
		if not partida.red.en_linea():
			partida._empezar_prueba()).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

func _pagina_controles(panel: Control) -> void:
	var v := _columna(panel, 8)
	_paginas["controles"] = v
	_cuales = _elegir(v, "", ["Teclado y mouse", "Joystick", "Cambiar botones"], func(i): _ver_teclas(i))
	_grilla = GridContainer.new()
	_grilla.columns = 2
	_grilla.add_theme_constant_override("h_separation", 28)
	_grilla.add_theme_constant_override("v_separation", 3)
	v.add_child(_grilla)
	_cambios = _columna(v, 6)
	_texto(_cambios, "Elegí una acción y después tocá en el joystick el botón que querés. El que abre el menú no se puede usar al manejar.", 16, Color(1, 1, 1, 0.7))
	var f := _fila(_cambios, 30)
	for x in [["A PIE (y en helicóptero)", "pie", Mando.PIE], ["AL MANEJAR", "manejar", Mando.MANEJO]]:
		var c := _columna(f, 4)
		_texto(c, x[0], 15, ACENTO)
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 12)
		g.add_theme_constant_override("v_separation", 3)
		c.add_child(g)
		for accion in x[2]:
			_texto(g, x[2][accion][1], 15)
			var b := _boton(g, "", func():
				partida.mando.espera = [partida.mando.get(x[1]), accion]
				ver_botones())
			b.custom_minimum_size = Vector2(140, 0)
			b.add_theme_font_size_override("font_size", 14)
			for s in ["normal", "hover", "pressed"]:
				var e := get_theme_stylebox(s, "Button").duplicate() as StyleBoxFlat
				e.content_margin_top = 1
				e.content_margin_bottom = 1
				b.add_theme_stylebox_override(s, e)
			_de_botones.append([b, x[1], accion])
		if x[1] == "manejar":
			_hueco(c, 4)
			_boton(c, "Volver a los de fábrica", func(): partida.mando.fabrica())

func ver_botones() -> void:
	var j := partida.mando
	for x in _de_botones:
		var suya: bool = j.espera and is_same(j.espera[0], j.get(x[1])) and j.espera[1] == x[2]
		x[0].text = "Tocá un botón…" if suya else j.nombre(j.get(x[1])[x[2]])
		x[0].add_theme_color_override("font_color", ACENTO if suya else Color.WHITE)

func cambiando() -> bool:
	return visible and _cambios.is_visible_in_tree()

func _ver_teclas(cual: int) -> void:
	_marcar(_cuales, cual)
	partida.mando.espera = []
	_grilla.visible = cual < 2
	_cambios.visible = cual == 2
	if cual == 2:
		ver_botones()
		return
	for c in _grilla.get_children():
		c.free()
	for t in (partida.mando.lista() if cual == 1 else TECLAS):
		_texto(_grilla, t[0], 18, ACENTO)
		_texto(_grilla, t[1], 18)

# Para el joystick: la sección de al lado, y el botón de la que se ve
func vecina(paso: int) -> void:
	var n := SECCIONES.keys()
	abrir(n[posmod(maxi(0, n.find(_seccion)) + paso, n.size())])

func pestana() -> Control:
	return _pestanas.get(_seccion, _jugar)

# --- Abrir, cerrar y poner al día ---

func abrir(seccion: String) -> void:
	_seccion = seccion
	if seccion == "controles":
		_ver_teclas(int(partida.mando.activo))
	for s in _paginas:
		_paginas[s].visible = s == seccion
	for s in _pestanas:
		_pestanas[s].set_pressed_no_signal(s == seccion)
	_titulo.text = SECCIONES.get(seccion, "Resultado de la prueba")
	_muestra.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if seccion == "personajes" else SubViewport.UPDATE_DISABLED
	if seccion == "personajes":
		_editando = partida.peleadores.find(partida.local)
	if seccion == "online" and _mensaje.text == "":
		_mensaje.text = "Hasta 10 entre personas y bots. Uno crea la partida y los demás entran con su código, que es siempre el mismo."
	show()
	ver()

func cerrar() -> void:
	hide()
	_muestra.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for l in [_nombre, _direccion]:
		l.release_focus()

func online(mensaje: String) -> void:
	_mensaje.text = mensaje
	abrir("online")

func resultado(t: String) -> void:
	_resultado.text = t
	abrir("resultado")

static func _marcar(lista: Array[Button], cual: int, trabado := false) -> void:
	for i in lista.size():
		lista[i].set_pressed_no_signal(i == cual)
		lista[i].disabled = trabado

func ver() -> void:
	if not visible or partida.sonidos == null:
		return
	# En una partida ajena, el mapa y los bots los elige quien la creó
	var cliente := partida.red.es_cliente()
	_marcar(_mapas, partida.mapa_elegido + 1, cliente or partida.campana.activa)
	_marcar(_sorpresas, partida.sorpresas, cliente or partida.campana.activa)
	_marcar(_pilotos, int(partida.robot_persona), cliente or partida.campana.activa)
	_marcar(_modos, 2 if partida.mapa and partida.mapa.gigante else int(partida.con_equipos), cliente or partida.campana.activa)
	_marcar(niveles, partida.dificultad, cliente)
	_marcar(_calidades, partida.calidad + 1)
	_marcar(_bordes, 0 if Modelo.borde_activo else 1)
	_marcar(_volumenes, partida.sonidos.volumen)
	_marcar(_pantallas, int(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN))
	bots_menos.disabled = cliente
	bots_mas.disabled = cliente
	_cuantos.text = "Sin bots" if partida.cantidad_bots == 0 else ("1 bot" if partida.cantidad_bots == 1 else "%d bots" % partida.cantidad_bots)
	_en_uso.text = "En uso ahora: %s" % partida.nombre_calidad() + ("  (baja sola si el juego va lento)" if partida.calidad < 0 else "")
	_salir.visible = partida.red.en_linea()
	if partida.red.modo != Red.Modo.SERVIDOR:
		_ya_sirve = false
	_de_amigos.visible = not partida.red.en_linea()
	_ver_campana(cliente)
	_ver_costado(cliente)
	_marcar(_musicas, 0 if Sonidos.con_musica else 1)
	var j := partida.mando
	_marcar(_mandos, j.modo)
	_joystick.text = j.cual() if j.modo != Mando.Modo.TECLADO else ""
	_de_joystick.visible = j.modo == Mando.Modo.JOYSTICK or j.activo or (j.modo == Mando.Modo.AUTO and j.conectado())
	_marcar(_camaras, j.velocidad)
	_marcar(_invertidos, int(not j.invertido))
	_marcar(_ayudas, int(not j.ayuda))
	_marcar(_vibras, int(not j.vibra))
	_jugar.text = "JUGAR   (%s)" % (j.botones().B if j.activo else "Enter")
	if _paginas["personajes"].visible:
		_ver_personajes(cliente)

func _ver_personajes(cliente: bool) -> void:
	if not _se_puede(_editando, cliente):
		_editando = partida.peleadores.find(partida.local)
	for i in filas.size():
		var p := partida.peleadores[i]
		var f := filas[i]
		f.fila.visible = p.activo and i < partida.cupos() # solo los que juegan
		f.boton.text = p.nombre
		f.boton.set_pressed_no_signal(i == _editando)
		f.boton.disabled = not _se_puede(i, cliente)
		f.equipo.visible = partida.con_equipos and not partida.campana.activa
		f.equipo.text = "Azul" if p.equipo == 1 else "Rojo"
		f.equipo.disabled = cliente and not partida.es_mio(p)
		for n in ["font_color", "font_hover_color"]:
			f.equipo.add_theme_color_override(n, Partida.COLORES[p.equipo].lightened(0.3))
	var quien := partida.peleadores[_editando]
	_pista.text = "TU PERSONAJE" if quien == partida.local else "PERSONAJE DEL JUGADOR %d" % (partida.mios().find(quien) + 1) if partida.es_mio(quien) else "PERSONAJE DE ESE BOT"
	_marcar(elegidos, Partida.PERSONAJES.keys().find(quien.estilo))
	_mostrar(quien.estilo)

func _se_puede(i: int, cliente: bool) -> bool:
	var p := partida.peleadores[i]
	return partida.es_mio(p) or (p.activo and not cliente and not p.externo)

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
	_quien.text = Partida.PERSONAJES[e]

func _process(delta: float) -> void:
	if visible and _modelo and _paginas["personajes"].visible:
		_modelo.rotation.y += delta * 0.7

# --- Online ---

func _guardar_datos() -> void:
	var c := ConfigFile.new()
	c.set_value("online", "nombre", _nombre.text)
	c.set_value("online", "direccion", _direccion.text)
	c.set_value("online", "codigo", mio)
	c.set_value("online", "amigos", amigos)
	c.save("user://online.cfg")

func _crear() -> void:
	_guardar_datos()
	if _abriendo:
		return
	_abriendo = true
	online("Abriendo la partida...")
	var error := await partida.red.abrir(_nombre.text, mio)
	_abriendo = false
	var ips := "\n".join(partida.direcciones())
	if ips == "":
		ips = "(no encontré ninguna: revisa la conexión de red)"
	_ya_sirve = false
	if error:
		online(error)
		return
	_en_casa = "En la misma casa entran con esta dirección:  " + ips.replace("\n", "  o  ")
	abrir("online")
	_avisado = false
	_ver_codigo()

# El código sale enseguida, pero sirve recién cuando esta PC está escuchando a los que quieren entrar.
func _ver_codigo() -> void:
	var e := partida.red.encuentro
	if partida.red.modo != Red.Modo.SERVIDOR or e.codigo == "":
		return
	var sirve := e.conectado() or e.router_abierto
	_ya_sirve = sirve
	_codigo.text = _texto_codigo()
	if not sirve:
		_mensaje.text = "Partida abierta.\n%s\n\nTodavía no pueden entrar los que están en otra casa: preparando la conexión... Si no avisa en un minuto, revisa que haya internet y que el firewall no bloquee Trifulca." % _en_casa
		return
	_mensaje.text = "Partida abierta: ya pueden entrar. La primera vez escriben tu código en F2 → Jugar online; después les queda un botón con tu nombre.\n%s" % _en_casa
	if e.yo.cerrada and not e.router_abierto:
		_mensaje.text += "\n\nTu conexión a internet es de las cerradas: si alguien no puede entrar, prueben que la partida la cree otro."
	if not visible and not _avisado:
		partida.hud.aviso("Ya pueden entrar. Tu código: " + mio, 8.0)
	_avisado = true
	ver()

func _copiar() -> void:
	DisplayServer.clipboard_set(mio)
	_codigo.text = "TU CÓDIGO:  %s   ¡copiado!" % mio
	ver()

func _unirse() -> void:
	_guardar_datos()
	var error := partida.red.unirse(_direccion.text, _nombre.text)
	if error:
		online(error)
	elif not partida.red.encuentro.probando:
		online("Conectando...")
