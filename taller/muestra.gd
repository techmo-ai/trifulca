extends Node3D
# Muestra de diseño: no forma parte de la partida.
#   godot --path . res://taller/muestra.tscn -- --lamina=personajes|armas --salida=archivo.png
#   godot --path . --write-movie video.avi --fixed-fps 30 res://taller/muestra.tscn
const A := preload("res://scripts/animaciones.gd")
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
	if "--parte=2" in OS.get_cmdline_user_args():
		_clips_2()
		_siguiente()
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
	var s := Util.sombra(c, Vector2(1.3, 1.3))
	s.position.y = 0.012
	c.set_meta("sombra", s)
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

func _lamina_equipo() -> void:
	escena = Node3D.new()
	add_child(escena)
	_piso()
	cam.fov = 26
	cam.look_at_from_position(Vector3(0, 1.45, 8.0), Vector3(0, 1.0, 0))
	titulo.text = "TRIFULCA · Los cuatro peleadores"
	pie.text = "Todos con el estilo de Chispa: hombros anchos, puños grandes y borde negro"
	var i := 0
	for d in [["B", "Chispa", "espada"], ["BT", "Tuerca", "bazooca"], ["BM", "Mora", "escopeta"], ["BR", "Rulo", ""]]:
		var x := -2.35 + 1.57 * i
		var c := _nuevo(d[0], Vector3(x, 0, 0), 180 - 22 + i * 12)
		var p: Dictionary = A.GUARDIA.duplicate()
		p.torso = Vector3(-3, 0, 0)
		p.cabeza = Vector3(2, 0, 0)
		if d[2] == "espada":
			p = A.GUARDIA_BATE
		c.posar(p)
		c.apoyar(true)
		if d[2]:
			c.empunar(d[2])
		if d[2] == "bazooca":
			c.apuntar(BAZOOCA_POS, BAZOOCA_APOYO)
		elif d[2] == "escopeta":
			c.apuntar(Vector3(0.12, 0.27, -0.3), Vector3(0, 0.03, -0.42))
		var l := _texto(28, Vector2(cam.unproject_position(Vector3(x - 0.28, 0, 0)).x, 640))
		l.text = d[1]
		i += 1

func _lamina_armas2() -> void:
	escena = Node3D.new()
	add_child(escena)
	Modelo.caja(escena, Vector3(20, 12, 0.1), Vector3(0, 0, -1), Color(0.3, 0.33, 0.4))
	cam.fov = 26
	cam.look_at_from_position(Vector3(0, 0, 4.6), Vector3.ZERO)
	titulo.text = "TRIFULCA · Armas nuevas"
	pie.text = "Slot 2: espada    ·    Slot 4: escopeta y bazooca (3 misiles)"
	for d in [["espada", "Espada", Vector3(-0.55, 0.3, 0), 1.15], ["escopeta", "Escopeta", Vector3(0.95, 0.3, 0), 1.15], ["bazooca", "Bazooca", Vector3(-0.75, -0.55, 0), 1.05], ["misil", "Misil", Vector3(0.85, -0.4, 0), 1.5]]:
		var n := Modelo.arma(d[0], 0.007)
		escena.add_child(n)
		n.scale = Vector3.ONE * d[3]
		n.position = d[2]
		n.rotation_degrees = Vector3(0, 68, 0)
		if d[0] == "espada":
			n.rotation_degrees = Vector3(0, 80, 8)
		var l := _texto(28, cam.unproject_position(d[2] + Vector3(-0.35, -0.28, 0)))
		l.text = d[1]

# --- Video, parte 2: bazooca ---
const BAZOOCA_POS := Vector3(0.27, 0.42, -0.22)
const BAZOOCA_APOYO := Vector3(0, -0.02, -0.3)
const RAPIDO := 27.0 # m/s del misil libre
const LLEVADO := 10.0 # m/s mientras arrastra a alguien, para poder dirigirlo
var _humo: Array[MeshInstance3D] = []
var _fuego: Array[MeshInstance3D] = []
var _cartel: Label

func _clips_2() -> void:
	_cartel = _texto(40, Vector2(0, 118))
	_cartel.size = Vector2(1280, 60)
	_cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clips = [
		[4.0, _armar_punteria, _punteria, "Bazooca: 3 misiles", "Rápida, pero se desvía"],
		[4.0, _armar_directo, func(t): _directo(t, false), "Impacto directo", "El misil te lleva y tú lo diriges"],
		[4.6, _armar_directo, func(t): _directo(0.55 + t * 0.42, false), "Impacto directo", "En cámara lenta"],
		[4.8, _armar_directo, func(t): _directo(t, true), "Venganza", "Dirige el misil contra quien te disparó"],
		[3.8, _armar_onda, _onda, "Solo la explosión", "Cerca: daño grande y pierde el arma.  Lejos: empujón"],
	]

func _armar_fx() -> void:
	_humo.clear()
	_fuego.clear()
	var bola := Modelo.torno([[-0.5, 0.2, 0.2], [-0.22, 0.46, 0.46], [0.22, 0.46, 0.46], [0.5, 0.2, 0.2]], 7)
	for i in 30:
		_humo.append(Modelo.poner(escena, bola, Vector3.ZERO, Color(0.86, 0.83, 0.8)))
	for i in 18:
		var m := Modelo.poner(escena, bola, Vector3.ZERO, Color.WHITE)
		m.material_override = Util.material([Color(1, 0.95, 0.6), Color(1, 0.62, 0.15), Color(0.9, 0.3, 0.12), Color(0.3, 0.27, 0.3)][i % 4], true)
		_fuego.append(m)
	_cartel.text = ""

func _ver_explosion(t: float, pos: Vector3, tam := 1.0) -> void:
	for i in _fuego.size():
		var dura := 0.75 if i % 4 == 3 else 0.42
		var e := t / dura
		_fuego[i].visible = e > 0.0 and e < 1.0
		if _fuego[i].visible:
			var g := i * 2.4
			var y := 1.0 - (i + 0.5) / _fuego.size() * 1.4
			var dir := Vector3(cos(g) * sqrt(maxf(0.0, 1 - y * y)), y, sin(g) * sqrt(maxf(0.0, 1 - y * y)))
			_fuego[i].position = pos + dir * tam * (0.25 + 1.25 * sqrt(e)) + Vector3.UP * e * (0.8 if i % 4 == 3 else 0.2)
			_fuego[i].scale = Vector3.ONE * tam * maxf(0.01, 1.25 * (1 - e * e))
			_fuego[i].rotation = Vector3(g, g * 2, 0)

# Estela: una nube cada 0,025 s en el camino recorrido.
func _ver_estela(t: float, fin: float, camino: Callable) -> void:
	var paso := 0.025
	var ultima := floori(minf(t, fin) / paso)
	for k in _humo.size():
		var te := (ultima - k) * paso
		var e := (t - te) / 0.7
		_humo[k].visible = te > 0.0 and e < 1.0
		if _humo[k].visible:
			_humo[k].position = camino.call(te)
			_humo[k].scale = Vector3.ONE * (0.12 + 0.42 * e) * (1.0 - e * e)
			_humo[k].rotation.y = te * 40

func _poner_misil(pos: Vector3, dir: Vector3) -> void:
	_r.misil.global_transform = Transform3D(Basis.looking_at(dir, Vector3.BACK), pos)

func _apuntar_bazooca(c: Cuerpo, tras_tiro: float, eleva := 0.0) -> void:
	var golpe := maxf(0.0, 1.0 - tras_tiro / 0.3) if tras_tiro > 0.0 else 0.0
	var p: Dictionary = A.GUARDIA.duplicate()
	p.torso = Vector3(-4 + golpe * 14 + eleva, 0, 0)
	p.cabeza = Vector3(2, 0, 0)
	c.posar(p)
	c.apoyar(true)
	c.apuntar(BAZOOCA_POS + Vector3(0, 0, golpe * 0.1), BAZOOCA_APOYO)

# Cuerpo que sale volando, gira y queda tirado. "mira" es el giro en Y.
func _despedir(c: Cuerpo, t: float, desde: Vector3, vel: Vector3, mira: float) -> bool:
	var g := 15.0
	var cae := (vel.y + sqrt(vel.y * vel.y + 2 * g * maxf(0.0, desde.y - 0.15))) / g
	c.rotation_degrees = Vector3(0, mira, 0)
	if t < cae:
		var p := A.VOLANDO.duplicate()
		p.cadera = Vector3(lerpf(40, 448, t / cae), 0, 0)
		p.brazo_i = Vector3(100 + 50 * sin(t * 24), 0, -35)
		p.brazo_d = Vector3(100 + 50 * cos(t * 21), 0, 35)
		c.posar(p)
		c.position = Vector3(desde.x + vel.x * t, 0, desde.z + vel.z * t)
		c.j.cadera.position.y = desde.y + vel.y * t - g * t * t / 2
		c.apoyar(false)
		return false
	var d := minf(0.35, t - cae)
	c.position = Vector3(desde.x + vel.x * (cae + d * (1 - d / 0.7) * 0.6), 0, desde.z + vel.z * cae)
	c.posar(A.TIRADO)
	c.apoyar(true)
	return true

func _decorado() -> void:
	_piso()
	Modelo.caja(escena, Vector3(60, 3.2, 0.4), Vector3(0, 1.6, -7), Color(0.55, 0.33, 0.26))
	for d in [[-9.0, 0.16, 0.48, 0.5], [2.5, 0.82, 0.6, 0.18], [13.0, 0.16, 0.48, 0.5]]:
		Modelo.caja(escena, Vector3(5, 2.4, 2), Vector3(d[0], 1.2, -4.6), Color(d[1], d[2], d[3]))
	for x in [-3.5, 6.8, 9.0]:
		Modelo.caja(escena, Vector3(1.1, 1.1, 1.1), Vector3(x, 0.55, -3.0), Color(0.52, 0.38, 0.22))
	for i in 12:
		Modelo.caja(escena, Vector3(1.6, 0.012, 0.14), Vector3(-16 + i * 3, 0.006, 1.6), Color(0.82, 0.6, 0.18))

func _armar_punteria() -> void:
	_decorado()
	_armar_fx()
	_r.a = _nuevo("BT", Vector3(-5.2, 0, 0), -90)
	_r.a.empunar("bazooca")
	Modelo.caja(escena, Vector3(0.5, 4.2, 3.4), Vector3(5.6, 2.1, 0), Color(0.42, 0.44, 0.5))
	for k in 3: # blanco pintado en el costado visible
		Modelo.caja(escena, Vector3(0.02, 1.8 - k * 0.6, 1.8 - k * 0.6), Vector3(5.34 - k * 0.012, 1.55, 0), [Color(0.85, 0.24, 0.2), Color(0.95, 0.93, 0.85), Color(0.85, 0.24, 0.2)][k])
	_r.misil = Modelo.arma("misil", 0.007)
	escena.add_child(_r.misil)

func _punteria(t: float) -> void:
	var tiros := [0.6, 1.7, 2.8]
	var fines := [Vector3(5.2, 3.5, 0.6), Vector3(3.3, 0.05, -0.5), Vector3(5.2, 1.9, 0.9)]
	var n := -1
	for i in 3:
		if t >= tiros[i]:
			n = i
	_apuntar_bazooca(_r.a, t - tiros[n] if n >= 0 else -1.0)
	var boca: Vector3 = _r.a.arma.global_transform * Vector3(0, 0.15, -0.75)
	_r.misil.visible = false
	_ver_estela(-1, 0, func(_x): return Vector3.ZERO)
	_ver_explosion(-1, Vector3.ZERO)
	cam.look_at_from_position(Vector3(-1.2, 2.9, 11.0), Vector3(0.2, 1.7, 0))
	pie.text = "Rápida, pero se desvía.   Misiles: %d" % (2 - n)
	if n < 0:
		return
	var origen := Vector3(-4.3, 1.5, 0.28)
	var dir: Vector3 = (fines[n] - origen).normalized()
	var dura: float = origen.distance_to(fines[n]) / RAPIDO
	var e: float = t - tiros[n]
	var camino := func(x): return origen + dir * RAPIDO * x + Vector3(0, sin(x * 30) * 0.07, cos(x * 26) * 0.07)
	if e < dura:
		_r.misil.visible = true
		_poner_misil(camino.call(e), dir)
	_ver_estela(e, dura, camino)
	_ver_explosion(e - dura, fines[n], 0.9)

func _curva(puntos: Array) -> Curve3D:
	var c := Curve3D.new()
	c.bake_interval = 0.05
	for i in puntos.size():
		var tang: Vector3 = (puntos[mini(i + 1, puntos.size() - 1)] - puntos[maxi(i - 1, 0)]) / 6.0
		c.add_point(puntos[i], -tang, tang)
	return c

func _armar_directo() -> void:
	_decorado()
	_armar_fx()
	_r.a = _nuevo("BT", Vector3(-6.2, 0, 0), -90)
	_r.a.empunar("bazooca")
	_r.b = _nuevo("B", Vector3(-0.6, 0, 0), 90)
	_r.c = _nuevo("BM", Vector3(11.4, 0, 0), 90)
	_r.c.empunar("escopeta")
	_r.misil = Modelo.arma("misil", 0.007)
	escena.add_child(_r.misil)
	_r.ida = _curva([Vector3(-0.9, 1.15, 0.05), Vector3(2.2, 1.3, 0), Vector3(5.2, 2.7, 0), Vector3(8.4, 2.5, 0), Vector3(10.7, 1.25, 0)])
	_r.vuelta = _curva([Vector3(-0.9, 1.15, 0.05), Vector3(1.8, 1.3, 0), Vector3(4.6, 2.5, 0), Vector3(5.2, 4.6, 0), Vector3(3.2, 5.7, 0), Vector3(0.0, 5.1, 0), Vector3(-3.2, 3.3, 0), Vector3(-5.6, 1.35, 0)])

func _directo(t: float, venganza: bool) -> void:
	var tiro := 0.55
	var origen := Vector3(-5.3, 1.5, 0.28)
	var camino: Curve3D = _r.vuelta if venganza else _r.ida
	var enganche: Vector3 = camino.get_point_position(0)
	var choque := tiro + origen.distance_to(enganche) / RAPIDO
	var fin := choque + camino.get_baked_length() / LLEVADO
	var boom: Vector3 = camino.get_point_position(camino.point_count - 1)
	var a: Cuerpo = _r.a
	var b: Cuerpo = _r.b
	var c: Cuerpo = _r.c
	var donde := func(x: float) -> Vector3: # posición del misil, x = segundos desde el tiro
		if x + tiro < choque:
			return origen.lerp(enganche, x / (choque - tiro))
		return camino.sample_baked((x + tiro - choque) * LLEVADO, true)
	# Quien dispara
	if venganza and t > fin:
		a.arma.visible = false
		_despedir(a, t - fin, Vector3(-6.2, 1.0, 0), Vector3(-0.7, 6.4, 1.0), -90)
	else:
		a.arma.visible = true
		a.rotation_degrees = Vector3(0, -90, 0)
		a.position = Vector3(-6.2, 0, 0)
		_apuntar_bazooca(a, t - tiro, 16.0 * smoothstep(choque + 0.7, fin - 0.3, t) if venganza else 0.0)
	# El tercero apunta hasta que le cae el misil encima
	c.visible = not venganza
	if t > fin and not venganza:
		c.arma.visible = false
		_despedir(c, t - fin, Vector3(11.4, 1.0, 0), Vector3(3.4, 5.6, 0.8), 90)
	else:
		c.arma.visible = true
		c.rotation_degrees = Vector3(0, 90, 0)
		c.position = Vector3(11.4, 0, 0)
		c.posar(A.GUARDIA)
		c.apoyar(true)
		c.apuntar(Vector3(0.12, 0.27, -0.3), Vector3(0, 0.03, -0.42))
	b.get_meta("sombra").visible = t < choque or t > fin
	# Misil y persona enganchada
	_r.misil.visible = t > tiro and t < fin
	if t > tiro and t < fin:
		var x := t - tiro
		var dir: Vector3 = (donde.call(x + 0.02) - donde.call(x - 0.005)).normalized()
		_poner_misil(donde.call(x), dir)
	if t < choque:
		b.position = Vector3(-0.6, 0, 0)
		b.rotation_degrees = Vector3(0, 90, 0)
		b.posar(A.GUARDIA)
		b.apoyar(true)
	elif t < fin:
		var x := t - tiro
		var dir: Vector3 = (donde.call(x + 0.03) - donde.call(x)).normalized()
		var p := A.DOBLADO.duplicate()
		p.brazo_i = Vector3(100 + 26 * sin(t * 31), 0, -34)
		p.brazo_d = Vector3(100 + 26 * cos(t * 27), 0, 34)
		p.pierna_i = Vector3(66 + 14 * sin(t * 25), 0, -10)
		p.pierna_d = Vector3(56 + 14 * cos(t * 29), 0, 10)
		p = A.mezclar(A.GUARDIA, p, clampf((t - choque) / 0.07, 0, 1))
		b.posar(p)
		var base := Basis(Vector3.BACK, atan2(dir.y, dir.x)) * Basis(Vector3.UP, PI / 2)
		var panza := Vector3(0, b.j.cadera.position.y + 0.12, -0.12)
		b.transform = Transform3D(base, donde.call(x) + dir * 0.4 - base * panza)
	else:
		_despedir(b, t - fin, boom + Vector3(0, 0.1, 0), Vector3(2.2 if venganza else -2.4, 7.2, 0.9), 90 if venganza else -90)
	_ver_estela(t - tiro, fin - tiro, donde)
	_ver_explosion(t - fin, boom, 1.5)
	_ver_impacto(t - choque, enganche + Vector3(0, 0, 0.4))
	if t > fin + 0.15:
		_cartel.text = "¡VENGANZA!  Chispa se llevó a Tuerca" if venganza else "Tuerca eliminó a Chispa  ·  Chispa eliminó a Mora"
	else:
		_cartel.text = ""
	# Cámara
	var s := maxf(0.0, 1.0 - (t - fin) / 0.35) * 0.12 if t > fin else 0.0
	var temblor := Vector3(sin(t * 95), cos(t * 80), 0) * s
	if venganza:
		cam.look_at_from_position(Vector3(-0.3, 3.4, 13.2) + temblor, Vector3(-0.8, 2.75, 0))
	else:
		var cx := A.valor([[choque, -2.6], [fin, 9.6], [fin + 1, 10.6]], t)
		cam.look_at_from_position(Vector3(cx + 0.4, 2.6, 9.2) + temblor, Vector3(cx, 1.6, 0))

func _armar_onda() -> void:
	_decorado()
	_armar_fx()
	_r.b = _nuevo("BR", Vector3(0.4, 0, 0), 90)
	_r.c = _nuevo("BM", Vector3(3.3, 0, 0), 90)
	_r.c.empunar("escopeta")
	_r.misil = Modelo.arma("misil", 0.007)
	_r.arma = Modelo.arma("espada", 0.007)
	escena.add_child(_r.misil)
	escena.add_child(_r.arma)

func _onda(t: float) -> void:
	var boom := Vector3(-0.75, 0.1, 0)
	var origen := Vector3(-9, 2.4, 0)
	var dir := (boom - origen).normalized()
	var tiro := 0.5
	var fin := tiro + origen.distance_to(boom) / RAPIDO
	var camino := func(x): return origen + dir * RAPIDO * x
	_r.misil.visible = t > tiro and t < fin
	if _r.misil.visible:
		_poner_misil(camino.call(t - tiro), dir)
	_ver_estela(t - tiro, fin - tiro, camino)
	_ver_explosion(t - fin, boom, 1.4)
	var b: Cuerpo = _r.b
	var c: Cuerpo = _r.c
	var e := t - fin
	if e < 0.0:
		b.position = Vector3(0.4, 0, 0)
		b.posar(A.GUARDIA_BATE)
		b.apoyar(true)
		_r.arma.global_transform = b.j.mano_d.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, -0.06, 0))
	else:
		if _despedir(b, minf(e, 1.6), Vector3(0.4, 1.0, 0), Vector3(1.9, 5.8, 1.5), 90) and e > 1.6:
			b.posar(A.secuencia([[1.6, A.TIRADO], [1.95, A.SENTADO], [2.3, A.AGACHADO], [2.6, A.GUARDIA]], e))
			b.apoyar(true)
		var v := minf(e, 1.05)
		var y := maxf(0.05, 1.3 + 5.0 * v - 6.2 * v * v)
		_r.arma.position = Vector3(0.6 + 0.7 * v, y, 0.3 + 1.0 * v)
		_r.arma.rotation = Vector3(v * 17 if y > 0.051 else 0.0, 0.6 + v * 3, 0 if y > 0.051 else PI / 2)
	# Mora, lejos: solo retrocede
	c.position.x = A.valor([[fin, 3.3], [fin + 0.3, 4.2], [fin + 0.5, 4.35], [9, 4.35]], t)
	var tambaleo := {"alto": 0.92, "torso": Vector3(20, -10, 0), "cabeza": Vector3(-14, 0, 0), "pierna_i": Vector3(34, 0, -5), "rodilla_i": Vector3(-14, 0, 0), "pierna_d": Vector3(-26, 0, 6), "rodilla_d": Vector3(-20, 0, 0)}
	c.posar(A.secuencia([[fin, A.GUARDIA], [fin + 0.1, tambaleo], [fin + 0.35, tambaleo], [fin + 0.7, A.GUARDIA]], t))
	c.apoyar(true)
	c.apuntar(Vector3(0.12, 0.27, -0.3), Vector3(0, 0.03, -0.42))
	var s := maxf(0.0, 1.0 - e / 0.35) * 0.1 if e > 0.0 else 0.0
	cam.look_at_from_position(Vector3(1.6 + sin(t * 95) * s, 2.3 + cos(t * 80) * s, 9.0), Vector3(1.3, 1.4, 0))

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
	_ver_polvo(-1, [])
	_ver_impacto(-1, Vector3.ZERO)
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
