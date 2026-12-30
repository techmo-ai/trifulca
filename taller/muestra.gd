extends Node3D
# Muestra de diseño: no forma parte de la partida.
#   godot --path . res://taller/muestra.tscn -- --lamina=personajes|armas --salida=archivo.png
#   godot --path . --write-movie video.avi --fixed-fps 30 res://taller/muestra.tscn
const A := preload("res://taller/animaciones.gd")
const NOMBRES := {"A": "A · Tuerca (cabezón)", "B": "B · Chispa (historieta)", "C": "C · Mora (estilizada)"}
var cam: Camera3D
var titulo: Label
var pie: Label
var capa: CanvasLayer
var escena: Node3D
var clips: Array = [] # [duración, armar, actualizar]
var _n := -1
var _t := 0.0
var _r := {} # nodos del clip actual
var _polvo: Array[MeshInstance3D] = []
var _chispas: Array[MeshInstance3D] = []

func _ready() -> void:
	var amb := Environment.new()
	amb.background_mode = Environment.BG_COLOR
	amb.background_color = Color(0.93, 0.66, 0.45)
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color(0.68, 0.7, 0.85)
	amb.ambient_light_energy = 0.75
	var we := WorldEnvironment.new()
	we.environment = amb
	add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, 32, 0)
	sol.light_color = Color(1, 0.95, 0.85)
	add_child(sol)
	cam = Camera3D.new()
	cam.fov = 38
	add_child(cam)
	cam.current = true
	capa = CanvasLayer.new()
	add_child(capa)
	titulo = _texto(34, Vector2(40, 26))
	pie = _texto(22, Vector2(40, 74))
	var lamina := ""
	var salida := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lamina="): lamina = a.get_slice("=", 1)
		if a.begins_with("--salida="): salida = a.get_slice("=", 1)
	if lamina:
		set_process(false)
		call("_lamina_" + lamina)
		for i in 5:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(salida)
		get_tree().quit()
		return
	clips = [
		[4.0, _armar_marcha, _marcha, "Caminar", "Cuerpo derecho, pasos cortos"],
		[4.5, _armar_marcha, _corrida, "Correr", "Inclinado, zancadas largas, rodillas altas y polvo"],
		[3.1, _armar_patada, _patada, "Patada voladora", "Lo tira y le hace soltar el arma"],
		[3.4, _armar_patada, _patada_lenta, "Patada voladora", "En cámara lenta"],
		[3.4, _armar_tackle, _tackle, "Tackle con C: engancha", "Los dos caen y dejan de pelear"],
		[3.8, _armar_tackle, _tackle_lento, "Tackle con C: engancha", "En cámara lenta"],
		[2.6, _armar_fallo, _fallo, "Tackle con C: falla", "Toca el piso, tumbacabeza y sigue corriendo"],
		[3.6, _armar_fallo, _fallo_lento, "Tackle con C: falla", "En cámara lenta"],
	]
	_siguiente()

func _texto(tam: int, pos: Vector2) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.1))
	capa.add_child(l)
	return l

func _piso(color := Color(0.42, 0.43, 0.46)) -> void:
	Modelo.caja(escena, Vector3(60, 0.1, 30), Vector3(0, -0.05, 0), color)

func _nuevo(e: String, pos: Vector3, giro: float) -> Cuerpo:
	var c := Cuerpo.new(e)
	c.position = pos
	c.rotation_degrees.y = giro
	escena.add_child(c)
	Util.sombra(c, Vector2(1.3, 1.3)).position.y = 0.012
	return c

# --- Láminas ---

func _lamina_personajes() -> void:
	escena = Node3D.new()
	add_child(escena)
	_piso()
	cam.fov = 26
	cam.look_at_from_position(Vector3(0, 1.45, 8.0), Vector3(0, 1.0, 0))
	titulo.text = "TRIFULCA · 3 estilos de personaje"
	pie.text = "Diseños originales. La ropa y los accesorios se pueden combinar."
	var i := 0
	for e in ["A", "B", "C"]:
		var x: float = [-2.75, 0.0, 2.75][i]
		var frente := _nuevo(e, Vector3(x * 0.74 - 0.4, 0, 0.3), 180 - 24)
		var atras := _nuevo(e, Vector3(x * 0.74 + 0.52, 0, -0.5), 38)
		var p: Dictionary = A.GUARDIA.duplicate()
		p.torso = Vector3(-3, 0, 0)
		p.cabeza = Vector3(2, 0, 0)
		if e == "B":
			p = A.GUARDIA_BATE
		frente.posar(p)
		frente.apoyar(true)
		if e == "B":
			frente.empunar("bate")
		elif e == "A":
			frente.empunar("pistola")
			frente.apuntar(Vector3(0.05, 0.27, -0.42), Vector3(-0.03, -0.05, 0.05))
		else:
			frente.empunar("rifle")
			frente.apuntar(Vector3(0.1, 0.33, -0.27), Vector3(0, 0.04, -0.34))
		atras.posar({"brazo_i": Vector3(4, 0, -10), "brazo_d": Vector3(4, 0, 10), "codo_i": Vector3(14, 0, 0), "codo_d": Vector3(14, 0, 0), "pierna_i": Vector3(0, 0, -4), "pierna_d": Vector3(0, 0, 4)})
		atras.apoyar(true)
		var l := _texto(28, Vector2(cam.unproject_position(Vector3(x * 0.74 - 0.75, 0, 0.3)).x, 640))
		l.text = NOMBRES[e]
		print(NOMBRES[e], ": ", Modelo.triangulos(atras), " triángulos")
		i += 1

func _lamina_armas() -> void:
	escena = Node3D.new()
	add_child(escena)
	Modelo.caja(escena, Vector3(20, 12, 0.1), Vector3(0, 0, -1), Color(0.3, 0.33, 0.4))
	cam.fov = 26
	cam.look_at_from_position(Vector3(0, 0, 4.6), Vector3.ZERO)
	titulo.text = "TRIFULCA · Armas"
	pie.text = "Diseños originales, con silueta fácil de reconocer de lejos"
	for d in [["pistola", "Pistola", Vector3(-1.0, 0.33, 0), 1.7], ["subfusil", "Subfusil", Vector3(0.78, 0.33, 0), 1.25], ["rifle", "Rifle", Vector3(-0.75, -0.5, 0), 1.1], ["bate", "Bate", Vector3(0.75, -0.42, 0), 1.1]]:
		var n := Modelo.arma(d[0])
		escena.add_child(n)
		n.scale = Vector3.ONE * d[3]
		n.position = d[2]
		n.rotation_degrees = Vector3(0, 68, 0)
		var l := _texto(28, cam.unproject_position(d[2] + Vector3(-0.35, -0.36, 0)))
		l.text = d[1]
		print(d[1], ": ", Modelo.triangulos(n), " triángulos")

# --- Video ---

func _siguiente() -> void:
	_n += 1
	if escena:
		escena.queue_free()
	if _n >= clips.size():
		set_process(false)
		get_tree().quit()
		return
	_t = 0.0
	_r = {}
	_polvo.clear()
	_chispas.clear()
	escena = Node3D.new()
	add_child(escena)
	titulo.text = clips[_n][3]
	pie.text = clips[_n][4]
	for i in 14:
		_polvo.append(Modelo.poner(escena, Modelo.torno([[-0.1, 0.05, 0.05], [0, 0.12, 0.12], [0.1, 0.05, 0.05]], 6), Vector3.ZERO, Color(0.8, 0.74, 0.68)))
		_chispas.append(Modelo.caja(escena, Vector3(0.05, 0.05, 0.34), Vector3.ZERO, Color(1, 0.93, 0.5)))
	clips[_n][1].call()
	clips[_n][2].call(0.0)

func _process(delta: float) -> void:
	_t += delta
	if _t >= clips[_n][0]:
		_siguiente()
		return
	clips[_n][2].call(_t)

# Nubes de polvo: [[segundo, posición], ...]
func _ver_polvo(t: float, lista: Array) -> void:
	for i in _polvo.size():
		_polvo[i].visible = false
	for i in mini(lista.size(), _polvo.size()):
		var e: float = (t - lista[i][0]) / 0.45
		if e > 0.0 and e < 1.0:
			_polvo[i].visible = true
			_polvo[i].position = lista[i][1] + Vector3(0, 0.08 + e * 0.25, 0)
			_polvo[i].scale = Vector3.ONE * sin(e * PI) * 1.3
			_polvo[i].rotation.y = i * 1.7

func _ver_impacto(t: float, pos: Vector3) -> void:
	for i in _chispas.size():
		var e := t / 0.16
		_chispas[i].visible = e > 0.0 and e < 1.0 and i < 10
		if _chispas[i].visible:
			var g := TAU * i / 10.0
			var dir := Vector3(cos(g), sin(g), 0.35 * sin(i * 2.4)).normalized()
			_chispas[i].global_transform = Transform3D(Basis.looking_at(dir, Vector3.BACK) * Basis.from_scale(Vector3(1, 1, 1.4 - e)), pos + dir * (0.18 + 0.45 * e))

func _armar_marcha() -> void:
	_piso()
	cam.look_at_from_position(Vector3(1.1, 1.5, 6.2), Vector3(0, 0.85, 0))
	_r.lineas = []
	for i in 14:
		_r.lineas.append(Modelo.caja(escena, Vector3(0.12, 0.012, 7), Vector3(0, 0.006, 0), Color(0.82, 0.6, 0.18)))
	var i := 0
	for e in ["A", "B", "C"]:
		_r[e] = _nuevo(e, Vector3([-1.75, 0.0, 1.75][i], 0, 0), -90)
		i += 1

func _mover_piso(t: float, v: float) -> void:
	for i in _r.lineas.size():
		_r.lineas[i].position.x = fposmod(i * 1.5 - t * v + 10.5, 21.0) - 10.5

func _marcha(t: float) -> void:
	_mover_piso(t, 1.9)
	for e in ["A", "B", "C"]:
		var c: Cuerpo = _r[e]
		c.posar(A.caminar(t * 1.9 / (c.pierna_total() * 1.75) * PI + c.position.x))
		c.apoyar(true)
	_ver_polvo(-1, [])
	_ver_impacto(-1, Vector3.ZERO)

func _corrida(t: float) -> void:
	_mover_piso(t, 6.2)
	for e in ["A", "B", "C"]:
		var c: Cuerpo = _r[e]
		c.posar(A.correr(_fase(t, c)))
		c.apoyar(false)
	_ver_impacto(-1, Vector3.ZERO)
	# Una nube por pisada, que queda atrás
	var k := 0
	for e in ["A", "B", "C"]:
		var c: Cuerpo = _r[e]
		var cada := PI / _ritmo(c)
		for a in 4:
			var ult := floorf(t / cada) * cada - a * cada
			var ed := (t - ult) / 0.4
			_polvo[k].visible = ed < 1.0 and ult >= 0.0
			_polvo[k].position = Vector3(c.position.x - 0.15 - (t - ult) * 3.2, 0.06 + ed * 0.18, 0.05)
			_polvo[k].scale = Vector3.ONE * sin(clampf(ed, 0, 1) * PI) * 0.8
			k += 1

func _ritmo(c: Cuerpo) -> float:
	return lerpf(17.0, 12.5, clampf((c.pierna_total() - 0.55) / 0.4, 0, 1))

func _fase(t: float, c: Cuerpo) -> float:
	return t * _ritmo(c)

func _armar_patada() -> void:
	_piso()
	_r.a = _nuevo("A", Vector3.ZERO, -90)
	_r.b = _nuevo("B", Vector3.ZERO, 90)
	_r.bate = Modelo.arma("bate", 0.007)
	escena.add_child(_r.bate)

# Micropausa: congela la acción en el momento del golpe.
func _pausa(t: float, en: float, dura: float) -> float:
	return t if t < en else maxf(en, t - dura)

func _patada_lenta(t: float) -> void:
	_dibujar_patada(0.42 + t * 0.3)

func _patada(t: float) -> void:
	_dibujar_patada(_pausa(t, 0.86, 0.09))

func _dibujar_patada(t: float) -> void:
	var a: Cuerpo = _r.a
	var b: Cuerpo = _r.b
	var golpe := 0.86
	a.position.x = A.valor([[0.0, -3.9], [0.5, -1.35], [golpe, 0.12], [1.15, 0.55], [1.4, 0.7], [3, 0.7]], t)
	var pose := A.correr(_fase(t, a)) if t < 0.45 else A.secuencia([[0.45, A.correr(_fase(0.45, a))], [0.6, A.SALTO], [0.78, A.PATADA], [0.98, A.PATADA], [1.18, A.AGACHADO], [1.5, A.GUARDIA]], t)
	a.posar(pose)
	a.apoyar(t > 1.15)
	if t > 0.5 and t < 1.15:
		var k := (t - 0.5) / 0.65
		a.j.cadera.position.y += 4.0 * k * (1.0 - k) * 0.75
	# Chispa: guardia con bate, sale despedida, queda tirada y se levanta
	b.position.x = A.valor([[golpe, 1.0], [1.25, 2.55], [1.6, 3.1], [1.75, 3.15], [3, 3.15]], t)
	b.posar(A.secuencia([[golpe, A.GUARDIA_BATE], [golpe + 0.09, A.VOLANDO], [1.2, A.VOLANDO], [1.36, A.TIRADO], [1.85, A.TIRADO], [2.15, A.SENTADO], [2.45, A.AGACHADO], [2.75, A.GUARDIA]], t))
	if t > golpe and t < 1.3:
		var k := (t - golpe) / 0.44
		b.j.cadera.position.y += 4.0 * k * (1.0 - k) * 0.42
	b.apoyar(t <= golpe or t > 1.3)
	var mano: Node3D = b.j.mano_d
	if t < golpe:
		_r.bate.global_transform = mano.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, -0.06, 0))
		_r.inicio = _r.bate.global_position
	else:
		var v := minf(t - golpe, 0.95)
		var ini: Vector3 = _r.get("inicio", Vector3(0.8, 1.1, 0.3))
		var y := maxf(0.06, ini.y + 3.6 * v - 5.6 * v * v)
		_r.bate.global_position = Vector3(ini.x - 0.5 * v, y, ini.z + 0.75 * v)
		_r.bate.rotation = Vector3(0, 0.5 + v * 4.0, 0) if y <= 0.061 else Vector3(v * 15.0, 0.5 + v * 4.0, 0)
	_ver_impacto(t - golpe + 0.001, Vector3(0.78, 1.12, 0.35))
	_ver_polvo(t, [[0.5, Vector3(-1.4, 0, 0)], [1.15, Vector3(0.5, 0, 0.2)], [1.16, Vector3(0.7, 0, -0.2)], [1.3, Vector3(2.7, 0, 0.3)], [1.32, Vector3(3.0, 0, -0.2)], [1.4, Vector3(3.3, 0, 0.2)]])
	_camara(Vector3(0.35, 0.85, 0), t - golpe)

func _camara(centro: Vector3, tras_golpe: float) -> void:
	var s := maxf(0.0, 1.0 - tras_golpe / 0.22) * 0.045 if tras_golpe > 0.0 else 0.0
	cam.look_at_from_position(centro + Vector3(0.5 + sin(tras_golpe * 90) * s, 0.75 + cos(tras_golpe * 70) * s, 5.9), centro)

func _armar_tackle() -> void:
	_piso()
	_r.a = _nuevo("C", Vector3.ZERO, -90)
	_r.b = _nuevo("A", Vector3.ZERO, 90)

func _tackle_lento(t: float) -> void:
	_dibujar_tackle(0.45 + t * 0.3)

func _tackle(t: float) -> void:
	_dibujar_tackle(_pausa(t, 0.8, 0.07))

func _dibujar_tackle(t: float) -> void:
	var a: Cuerpo = _r.a
	var b: Cuerpo = _r.b
	var toque := 0.8
	a.position.x = A.valor([[0.0, -4.2], [0.5, -1.5], [toque, 0.0], [1.15, 1.5], [1.5, 2.25], [1.7, 2.35], [2.1, 2.3], [2.6, 1.7], [4, 1.7]], t)
	b.position.x = A.valor([[toque, 0.98], [1.15, 2.42], [1.5, 3.2], [1.7, 3.3], [2.1, 3.3], [2.6, 3.4], [4, 3.4]], t)
	a.posar(A.correr(_fase(t, a)) if t < 0.45 else A.secuencia([[0.45, A.correr(_fase(0.45, a))], [0.64, A.TACKLE], [toque, A.TACKLE], [0.92, A.ABRAZO], [1.2, A.ABRAZO], [1.45, A.BOCA_ABAJO], [1.95, A.BOCA_ABAJO], [2.3, A.AGACHADO], [2.7, A.GUARDIA]], t))
	a.j.cadera.position.y = A.valor([[0.45, a.j.cadera.position.y], [0.64, 0.92], [toque, 0.8], [1.15, 0.5], [1.4, 0.16], [1.95, 0.16], [2.0, a.j.cadera.position.y]], t)
	a.apoyar(t < 0.45 or t > 2.0)
	b.posar(A.secuencia([[toque, A.GUARDIA], [0.92, A.DOBLADO], [1.12, A.DOBLADO], [1.34, A.TIRADO], [1.95, A.TIRADO], [2.25, A.SENTADO], [2.5, A.AGACHADO], [2.8, A.GUARDIA]], t))
	if t > toque and t < 1.3:
		b.j.cadera.position.y += 4.0 * (t - toque) / 0.5 * (1.0 - (t - toque) / 0.5) * 0.12
	b.apoyar(t <= toque or t > 1.3)
	_ver_impacto(t - toque + 0.001, Vector3(0.72, 0.72, 0.4))
	_ver_polvo(t, [[0.45, Vector3(-1.8, 0, 0)], [1.28, Vector3(2.2, 0, 0.3)], [1.32, Vector3(2.7, 0, -0.2)], [1.38, Vector3(2.4, 0, 0.35)], [1.44, Vector3(2.9, 0, 0.3)], [1.5, Vector3(3.2, 0, 0)], [1.4, Vector3(1.6, 0, 0.3)]])
	_camara(Vector3(0.75, 0.75, 0), t - toque)

func _armar_fallo() -> void:
	_piso()
	_r.a = _nuevo("B", Vector3.ZERO, -90)

func _fallo_lento(t: float) -> void:
	_dibujar_fallo(0.45 + t * 0.35)

func _fallo(t: float) -> void:
	_dibujar_fallo(t)

func _dibujar_fallo(t: float) -> void:
	var a: Cuerpo = _r.a
	a.position.x = A.valor([[0.0, -4.4], [0.5, -1.7], [0.92, 0.1], [1.45, 1.9], [1.7, 2.5], [2.6, 7.0]], t)
	var pose: Dictionary
	if t < 0.45:
		pose = A.correr(_fase(t, a))
	elif t < 1.45:
		pose = A.secuencia([[0.45, A.correr(_fase(0.45, a))], [0.64, A.TACKLE], [0.82, A.TACKLE], [1.0, A.BOLITA], [1.35, A.BOLITA], [1.45, A.AGACHADO]], t)
	else:
		pose = A.mezclar(A.AGACHADO, A.correr(_fase(t, a)), smoothstep(1.45, 1.72, t))
	pose = pose.duplicate()
	if t > 0.86 and t < 1.45: # vuelta completa hacia adelante
		pose.cadera = Vector3(lerpf(-74, -360, smoothstep(0.86, 1.42, t)), 0, 0)
	a.posar(pose)
	if t > 0.45 and t < 0.92:
		a.j.cadera.position.y = A.valor([[0.45, a.pierna_total()], [0.64, 1.0], [0.92, 0.5]], t)
	a.apoyar(t < 0.45 or (t > 0.95 and t < 1.6))
	_ver_impacto(-1, Vector3.ZERO)
	_ver_polvo(t, [[0.45, Vector3(-2.0, 0, 0)], [0.9, Vector3(0.7, 0, 0.3)], [0.94, Vector3(0.9, 0, -0.2)], [1.2, Vector3(1.1, 0, 0.3)], [1.45, Vector3(1.8, 0, 0.2)], [1.75, Vector3(2.4, 0, 0.1)], [2.0, Vector3(3.7, 0, 0.1)]])
	_camara(Vector3(0.2, 0.8, 0), -1)
