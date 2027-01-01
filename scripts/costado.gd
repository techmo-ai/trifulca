class_name Costado
extends Control
# Modo de costado: todo pasa en un plano (z = 0) y una sola cámara encuadra a los jugadores de esta PC, que pueden ser
# hasta tres. Lee los controles de cada uno, mueve la cámara y dibuja nombres, vida y armas.
enum C { MOUSE, WASD, FLECHAS, LETRAS, JOY1, JOY2, JOY3 }
const NOMBRES := ["W A S D y mouse", "Teclas: W A S D", "Teclas: flechas", "Teclas: I J K L", "Joystick 1", "Joystick 2", "Joystick 3"]
const MAXIMO := 3 # jugadores en una misma PC
const COLOR := [Color(1.0, 0.82, 0.2), Color(0.3, 0.85, 1.0), Color(1.0, 0.5, 0.85)]
const FOV := 40.0
# Las teclas van por posición: en un teclado en español, la de la derecha de la L es la Ñ y la de la derecha del punto, el guion.
const TECLAS := {
	C.MOUSE: {"izq": [KEY_A], "der": [KEY_D], "arriba": [KEY_W, KEY_SPACE], "abajo": [KEY_S, KEY_C], "rodar": [KEY_SHIFT], "usar": [KEY_E], "correr": [KEY_CTRL], "bailar": [KEY_B]},
	C.WASD: {"izq": [KEY_A], "der": [KEY_D], "arriba": [KEY_W], "abajo": [KEY_S], "pegar": [KEY_F], "cubrir": [KEY_G], "rodar": [KEY_R], "arma": [KEY_Q], "usar": [KEY_E], "correr": [KEY_CTRL], "bailar": [KEY_V]},
	C.FLECHAS: {"izq": [KEY_LEFT], "der": [KEY_RIGHT], "arriba": [KEY_UP], "abajo": [KEY_DOWN], "pegar": [KEY_ENTER, KEY_KP_1], "cubrir": [KEY_PERIOD, KEY_KP_2], "rodar": [KEY_COMMA, KEY_KP_3], "arma": [KEY_SLASH, KEY_KP_5], "usar": [KEY_SEMICOLON, KEY_KP_6], "correr": [KEY_CTRL, KEY_KP_0], "bailar": [KEY_APOSTROPHE, KEY_KP_7]},
	C.LETRAS: {"izq": [KEY_J], "der": [KEY_L], "arriba": [KEY_I], "abajo": [KEY_K], "pegar": [KEY_H], "cubrir": [KEY_N], "rodar": [KEY_B], "arma": [KEY_U], "usar": [KEY_O], "correr": [KEY_M], "bailar": [KEY_Y]},
}
const AYUDA := [
	"A D moverse, W o Espacio saltar, S agacharse. Mouse: apuntar. Clic: pegar o tirar. Clic derecho: cubrirse o afinar. Ctrl: correr. Shift: rodar. Ruedita: arma. E: agarrar. B: bailar",
	"A D moverse, W saltar, S agacharse. F: pegar o tirar. G: cubrirse o apuntar. Ctrl izquierdo: correr. R: rodar. Q: arma. E: agarrar. V: bailar",
	"Flechas moverse. Enter: pegar o tirar. Punto: cubrirse o apuntar. Coma: rodar. Guion: arma. Ñ: agarrar. (O teclado numérico: 1, 2, 3, 5 y 6)",
	"J L moverse, I saltar, K agacharse. H: pegar o tirar. N: cubrirse o apuntar. M: correr. B: rodar. U: arma. O: agarrar. Y: bailar",
]
const USAR := ["E", "E", "Ñ", "O"]
var partida: Partida
var oido := AudioListener3D.new() # se escucha desde el medio de la pelea, no desde la cámara, que está lejos
var _corre := [false, false, false]
var _anduvo := [0.0, 0.0, 0.0] # con correr tocado: cuánto lleva moviéndose (o quieto, en negativo)
var _antes := [{}, {}, {}] # botones del joystick que ya estaban apretados
var _t_morir := 0.0
var _recien := true
var _cursor := Vector2.ZERO

func _ready() -> void:
	process_physics_priority = -10 # las órdenes se leen antes de mover a los personajes
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	partida.add_child(oido)
	hide()

func prender(si: bool) -> void:
	visible = si
	_recien = true
	if si:
		oido.make_current()
	else:
		oido.clear_current()

func vale() -> bool:
	return visible and not partida.prueba.activa and not partida.hud.panel_abierto() and not partida.terminada

# Qué usa el jugador k. El primero, si está solo y toca el joystick, juega con eso.
func control(k: int) -> int:
	if k == 0 and partida.extras.is_empty() and partida.mando.activo:
		return C.JOY1
	return partida.controles[k]

func disparador(k: int) -> int:
	var j := Input.get_connected_joypads()
	var n := control(k) - C.JOY1
	return j[n] if n >= 0 and n < j.size() else (0 if n == 0 else -1)

func usa_mouse() -> bool:
	for k in partida.mios().size():
		if control(k) == C.MOUSE:
			return true
	return false

func _input(e: InputEvent) -> void:
	if e is InputEventMouse:
		_cursor = e.position
	if not vale():
		return
	var tecla := e as InputEventKey
	var m := e as InputEventMouseButton
	var gente := partida.mios()
	for k in gente.size():
		var p := gente[k]
		var c := control(k)
		if tecla and tecla.pressed and not tecla.echo and TECLAS.has(c):
			for a: String in TECLAS[c]:
				if tecla.physical_keycode in TECLAS[c][a] and not (tecla.physical_keycode == KEY_CTRL and _ctrl_ajeno(c, tecla.location)):
					pulsar(k, a)
			if c == C.MOUSE:
				match tecla.physical_keycode:
					KEY_1, KEY_2, KEY_3: p.elegir_slot(tecla.physical_keycode - KEY_1 + 1)
					KEY_R: p.pide_recargar = true
					KEY_G: p.pide_soltar = true
					KEY_Q: p.slot_vecino(1)
		elif m and m.pressed and c == C.MOUSE and m.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			p.slot_vecino(-1 if m.button_index == MOUSE_BUTTON_WHEEL_UP else 1)

# Si dos del mismo teclado corren con Ctrl, el izquierdo es del de W A S D y el derecho del de las flechas.
func _ctrl_ajeno(c: int, cual: int) -> bool:
	var otro := range(partida.mios().size()).any(func(k): return control(k) != c and TECLAS.get(control(k), {}).get("correr", []).has(KEY_CTRL))
	return otro and cual != KEY_LOCATION_UNSPECIFIED and (cual == KEY_LOCATION_RIGHT) != (c == C.FLECHAS)

# Lo que se hace una vez por cada toque.
func pulsar(k: int, accion: String) -> void:
	var p := partida.mios()[k]
	match accion:
		"correr": # corre hasta que se queda quieto o la vuelve a tocar
			_corre[k] = not _corre[k]
			_anduvo[k] = 0.0
		"bailar": p.pide_baile = true
		"arriba":
			if control(k) == C.MOUSE or not p.en_mira(): # apuntando, es mirar para arriba
				p.saltar = true
		"rodar": p.rodar = true
		"arma": p.slot_vecino(1)
		"usar": p.pide_auto = true

func _tiene(k: int, accion: String) -> bool:
	return TECLAS[control(k)].get(accion, []).any(func(t): return Input.is_physical_key_pressed(t))

func _boton(d: int, b: int) -> bool:
	if b in [Mando.LT, Mando.RT]:
		return Input.get_joy_axis(d, JOY_AXIS_TRIGGER_RIGHT if b == Mando.RT else JOY_AXIS_TRIGGER_LEFT) > 0.4
	return b >= 0 and Input.is_joy_button_pressed(d, b as JoyButton)

func _physics_process(delta: float) -> void:
	if not visible or partida.prueba.activa:
		return
	var gente := partida.mios()
	for k in gente.size():
		if vale() and gente[k].vivo():
			_ordenar(k, gente[k], delta)
		else:
			_corre[k] = false
			gente[k].mover = Vector2.ZERO
			gente[k].atacar = false
			gente[k].apuntar = false
			gente[k].agachar = false
			gente[k].correr = false

func _ordenar(k: int, p: Peleador, delta: float) -> void:
	var c := control(k)
	var x := 0.0
	var y := 0.0
	var pega := false
	var cubre := false
	var mira := Vector2.ZERO # hacia dónde apunta, si lo elige él
	if TECLAS.has(c):
		x = float(_tiene(k, "der")) - float(_tiene(k, "izq"))
		y = float(_tiene(k, "arriba")) - float(_tiene(k, "abajo"))
		if c == C.MOUSE:
			pega = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
			cubre = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
			mira = _raton() - _de_donde(p)
			_t_morir = _t_morir + delta if Input.is_physical_key_pressed(KEY_T) else 0.0
			p.pide_morir = _t_morir > 0.6 and _t_morir - delta <= 0.6
		else:
			pega = _tiene(k, "pegar")
			cubre = _tiene(k, "cubrir")
		if x != 0.0:
			_anduvo[k] = maxf(_anduvo[k], 0.0) + delta
		elif _anduvo[k] != 0.0:
			_anduvo[k] = minf(_anduvo[k], 0.0) - delta
		_corre[k] = _corre[k] and _anduvo[k] > -0.25
	else:
		var d := disparador(k)
		if d >= 0:
			var j: Dictionary = partida.mando.pie
			var v := Vector2(Input.get_joy_axis(d, JOY_AXIS_LEFT_X), -Input.get_joy_axis(d, JOY_AXIS_LEFT_Y))
			x = signf(v.x) if absf(v.x) > 0.35 else 0.0
			y = signf(v.y) if absf(v.y) > 0.55 else 0.0
			_corre[k] = absf(v.x) > 0.92 # a fondo, corre
			var palo := Vector2(Input.get_joy_axis(d, JOY_AXIS_RIGHT_X), -Input.get_joy_axis(d, JOY_AXIS_RIGHT_Y))
			if palo.length() > 0.45:
				mira = palo
			pega = _boton(d, j.atacar)
			cubre = _boton(d, j.apuntar)
			for a in {"saltar": "arriba", "rodar": "rodar", "siguiente": "arma", "usar": "usar"}:
				var si := _boton(d, j[a])
				if si and not _antes[k].get(a, false):
					if a == "saltar":
						p.saltar = true
					else:
						pulsar(k, {"rodar": "rodar", "siguiente": "arma", "usar": "usar"}[a])
				_antes[k][a] = si
			var baila := _boton(d, JOY_BUTTON_DPAD_LEFT)
			if baila and not _antes[k].get("bailar", false):
				pulsar(k, "bailar")
			_antes[k].bailar = baila
	var arma_ := not Armas.LISTA[p.arma].melee as bool
	var lado := 1.0 if sin(p.giro) < 0.0 else -1.0
	if mira.length() > 0.2 and absf(mira.x) > 0.1:
		lado = signf(mira.x)
	elif mira == Vector2.ZERO and x != 0.0:
		lado = signf(x)
	var e := partida.mapa.escalera_en(p.global_position)
	if e and y > 0.0:
		lado = signf(e.dir.x)
		x = lado
		p.saltar = false
	p.giro = -lado * PI * 0.5
	p.mover = Vector2(0, x * lado) # hacia adelante o hacia atrás
	p.correr = _corre[k]
	p.atacar = pega
	p.apuntar = cubre
	p.agachar = y < 0.0 and e.is_empty() and not (c != C.MOUSE and cubre and arma_)
	if mira == Vector2.ZERO:
		mira = Vector2(lado, 0)
		if arma_ and cubre and y != 0.0:
			mira = Vector2(lado * (1.0 if x != 0.0 else 0.3), y)
		elif arma_:
			mira = _al_mas_cercano(p, lado)
	p.inclinacion = clampf(atan2(mira.y, absf(mira.x)), -1.3, 1.3)
	var d3 := _de_donde(p) + mira.normalized() * 40.0
	p.punto_mira = Vector3(d3.x, d3.y, 0)

func _de_donde(p: Peleador) -> Vector2:
	var o := p.ojo() if p.en_mira() else p.pecho()
	return Vector2(o.x, o.y)

# Con teclas no se puede afinar: tira derecho, o al rival que tenga adelante.
func _al_mas_cercano(p: Peleador, lado: float) -> Vector2:
	var mejor := Vector2(lado, 0)
	var cerca := 26.0
	for o in partida.peleadores:
		if o == p or not o.vivo() or not o.visible or p.aliado(o) or o.proteccion > 0.0:
			continue
		var d := Vector2(o.pecho().x, o.pecho().y) - _de_donde(p)
		if d.x * lado > 0.3 and absf(d.y) < absf(d.x) * 0.65 and d.length() < cerca:
			var q := PhysicsRayQueryParameters3D.create(p.pecho(), o.pecho(), 1)
			if partida.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
				cerca = d.length()
				mejor = d
	return mejor

# El punto del plano de la pelea que está debajo del cursor.
func _raton() -> Vector2:
	var cam := partida.jugador.camara
	var m := _cursor
	var desde := cam.project_ray_origin(m)
	var hacia := cam.project_ray_normal(m)
	var r := desde + hacia * (-desde.z / minf(hacia.z, -0.01))
	return Vector2(r.x, r.y)

# --- Cámara: entran los de esta PC, y los rivales que estén cerca ---

func encuadrar(cam: Camera3D, delta: float, sacudon: float) -> void:
	var gente := partida.mios()
	var caja := Rect2(_punto(gente[0]), Vector2.ZERO)
	for p in gente:
		caja = caja.expand(_punto(p))
	var medio := caja.get_center()
	for p in partida.peleadores:
		if p.activo and p.vivo() and _punto(p).distance_to(medio) < 13.0:
			caja = caja.expand(_punto(p))
	var pantalla := get_viewport().get_visible_rect().size
	var forma := pantalla.x / maxf(1.0, pantalla.y)
	var alto := clampf(maxf(caja.size.y + 6.5, (caja.size.x + 9.0) / forma), 11.5, 27.0 * maxf(1.0, 1.7 / forma))
	var c := caja.get_center()
	var z := partida.mapa.zona
	var medio_ancho := alto * forma * 0.5
	if medio_ancho * 2.0 < z.size.x + 4.0: # que no muestre de más por los costados
		c.x = clampf(c.x, z.position.x - 2.0 + medio_ancho, z.end.x + 2.0 - medio_ancho)
	var dist := alto * 0.5 / tan(deg_to_rad(FOV * 0.5))
	var meta := Vector3(c.x, maxf(c.y, 1.0) + 0.7 + dist * 0.07, dist)
	cam.fov = FOV
	if _recien:
		_recien = false
		cam.global_position = meta
	var t := Time.get_ticks_msec() * 0.001
	var tiembla := Vector3(sin(t * 71.0), cos(t * 93.0), 0) * sacudon * sacudon * 0.35
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(-0.07, 0, 0)), cam.global_position.lerp(meta, 1.0 - exp(-4.5 * delta)) + tiembla)
	oido.global_position = Vector3(cam.global_position.x, c.y, 5.0)
	queue_redraw()

func _punto(p: Peleador) -> Vector2:
	var d := p.get_global_transform_interpolated().origin
	return Vector2(d.x, maxf(d.y, -1.0) + 0.9)

# --- Dibujo ---

func _draw() -> void:
	if partida.hud.panel_abierto() or partida.prueba.activa:
		return
	var cam := partida.jugador.camara
	var letra := ThemeDB.fallback_font
	var gente := partida.mios()
	for p in partida.peleadores:
		if not p.activo or not p.vivo() or not p.visible:
			continue
		var k := gente.find(p)
		var c := cam.unproject_position(p.get_global_transform_interpolated().origin + Vector3.UP * (p.alto() + 0.75))
		var color: Color = COLOR[k] if k >= 0 else (Partida.COLORES[p.equipo].lightened(0.3) if partida.con_equipos else Color(1, 1, 1, 0.85))
		draw_rect(Rect2(c + Vector2(-23, -3), Vector2(46, 7)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(c + Vector2(-22, -2), Vector2(44.0 * clampf(p.vida / 100.0, 0, 1), 5)), color)
		_letra(letra, c + Vector2(-60, -8), p.nombre, 120, 15, color)
		if k >= 0:
			draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -36), c + Vector2(8, -36), c + Vector2(0, -26)]), color)
			var o := partida.objetos.para_agarrar(p)
			if o:
				var boton: String = USAR[control(k)] if control(k) < USAR.size() else partida.mando.nombre(partida.mando.pie.usar)
				_letra(letra, c + Vector2(-110, -44), "%s: %s" % [boton, Objetos.nombre(o.tipo)], 220, 16, Color.WHITE)
	# Abajo, una ficha por cada jugador de esta PC
	var ancho := 250.0
	var x := (size.x - ancho * gente.size() - 16.0 * (gente.size() - 1)) * 0.5
	for k in gente.size():
		var p := gente[k]
		var r := Rect2(x + k * (ancho + 16.0), size.y - 78, ancho, 64)
		draw_rect(r, Color(0.04, 0.05, 0.08, 0.72))
		draw_rect(Rect2(r.position, Vector2(5, r.size.y)), COLOR[k])
		draw_string(letra, r.position + Vector2(16, 21), p.nombre, HORIZONTAL_ALIGNMENT_LEFT, 150, 17, COLOR[k])
		draw_string(letra, r.position + Vector2(ancho - 92, 21), "%d kills" % p.bajas, HORIZONTAL_ALIGNMENT_RIGHT, 80, 15)
		draw_rect(Rect2(r.position + Vector2(16, 28), Vector2(ancho - 28, 9)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(r.position + Vector2(16, 28), Vector2((ancho - 28) * clampf(p.vida / 100.0, 0, 1), 9)), Color(0.35, 0.85, 0.35) if p.vida > 35 else Color(0.95, 0.3, 0.2))
		if p.chaleco > 0:
			draw_rect(Rect2(r.position + Vector2(16, 28), Vector2((ancho - 28) * clampf(p.chaleco / 100.0, 0, 1), 3)), Color(0.5, 0.75, 1.0))
		var a := Armas.LISTA[p.arma]
		var t: String = a.nombre + ("" if a.melee else ("  recargando" if p.recargando > 0.0 else "  %d / %d" % [p.balas[p.arma], p.reservas[p.arma]]))
		draw_string(letra, r.position + Vector2(16, 56), t if p.vivo() else "Volvés en %.1f" % maxf(0.0, p.reaparece), HORIZONTAL_ALIGNMENT_LEFT, ancho - 28, 16)

func _letra(f: Font, pos: Vector2, t: String, ancho: float, tam: int, color: Color) -> void:
	draw_string_outline(f, pos, t, HORIZONTAL_ALIGNMENT_CENTER, ancho, tam, 5, Color(0, 0, 0, 0.8))
	draw_string(f, pos, t, HORIZONTAL_ALIGNMENT_CENTER, ancho, tam, color)
