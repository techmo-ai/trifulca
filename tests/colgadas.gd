extends SceneTree
# Correr con doble toque, rodar con Shift, caídas, y las cargas colgadas de cada mapa: que se pueda saltar arriba,
# que se hamaquen y que cortarles el cable aplaste. godot --headless --fixed-fps 60 --path . -s tests/colgadas.gd
var m: Partida
var yo: Peleador
var otro: Peleador
var fallas := 0

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	fallas += int(not ok)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func tecla(k: Key, abajo: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = abajo
	Input.parse_input_event(e)
	await pasos(2)

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await pasos(2)
	seed(5)
	m.elegir_mapa(0)
	m.hud.cerrar_panel()
	await pasos(5)
	m.pausar_bots(true)
	yo = m.local
	otro = m.peleadores[1]
	await _controles()
	await _caidas()
	for k in Mapa.LISTA.size():
		if k in [5, 6, 7, 9, 10, 0]: # no tienen
			continue
		await _mapa(k)
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)

func _controles() -> void:
	m.mando.modo = Mando.Modo.JOYSTICK # sin pantalla no se puede atrapar el mouse; así hace caso igual
	m.mando.activo = true
	await tecla(KEY_W, true)
	revisar(not yo.correr and yo.mover.y == 1.0, "W camina")
	await tecla(KEY_W, false)
	await tecla(KEY_W, true)
	revisar(not yo.correr, "dos toques de W ya no corren")
	await tecla(KEY_CTRL, true)
	await tecla(KEY_CTRL, false)
	revisar(yo.correr and not yo.agachar, "un toque de Ctrl: corre, y no se agacha")
	await pasos(20)
	revisar(yo.correr, "sigue corriendo sin tenerla apretada")
	await tecla(KEY_CTRL, true)
	await tecla(KEY_CTRL, false)
	revisar(not yo.correr, "otro toque: deja de correr")
	await tecla(KEY_CTRL, true)
	await tecla(KEY_CTRL, false)
	await tecla(KEY_W, false)
	await pasos(6)
	await tecla(KEY_D, true)
	revisar(yo.correr, "cambiar de dirección no lo frena")
	await tecla(KEY_D, false)
	await pasos(30)
	revisar(not yo.correr, "al quedarse quieto deja de correr")
	await tecla(KEY_CTRL, true)
	await tecla(KEY_CTRL, false)
	await pasos(60)
	await tecla(KEY_W, true)
	revisar(yo.correr, "tocarla parado también vale: arranca corriendo")
	await tecla(KEY_W, false)
	await pasos(30)
	yo.aparecer(m.mapa.apariciones[0])
	await pasos(10)
	await tecla(KEY_C, true)
	revisar(yo.agachar and yo.estado == Peleador.E.NORMAL, "la C agacha")
	await tecla(KEY_C, false)
	m.mando.modo = Mando.Modo.TECLADO
	m.mando.activo = false
	await tecla(KEY_SHIFT, true)
	revisar(yo.estado in [Peleador.E.RODAR, Peleador.E.TACKLE] and not yo.correr, "Shift rueda")
	await tecla(KEY_SHIFT, false)
	m.jugador.set_physics_process(false)
	m.lado.set_physics_process(false)
	yo.soltar_ordenes()
	await pasos(60)

func _caidas() -> void:
	var vidas := []
	for alto in [6.0, 10.0, 25.0]:
		yo.aparecer(m.mapa.apariciones[0] + Vector3.UP * alto)
		yo.vida = 100
		yo.proteccion = 0.0
		await pasos(110)
		vidas.append(yo.vida)
	revisar(vidas[0] == 100 and vidas[1] < 100 and vidas[1] > 40 and vidas[2] <= 0, "caer 6 m no duele, 10 m un poco y 25 m mata %s" % str(vidas))

# Los puntos a los que se llega caminando desde la primera aparición, y los de los saltos.
func _puntos() -> Array:
	var a: AStar3D = m.rutas._a
	var cola := [m.rutas._cerca(m.mapa.apariciones[0])]
	var vistos := {cola[0]: true}
	while cola:
		for o in a.get_point_connections(cola.pop_back()):
			if not vistos.has(o):
				vistos[o] = true
				cola.append(o)
	var r := vistos.keys().map(func(id): return a.get_point_position(id))
	for camino in m.mapa.recorridos:
		r.append_array(camino)
	return r

func _mapa(k: int) -> void:
	m.poner_mapa(k)
	m.reiniciar()
	m.pausar_bots(true)
	for i in 500:
		if m.rutas.lista:
			break
		await physics_frame
	var puntos := _puntos()
	var cargas := m.rompibles.piezas.filter(func(p): return p.cable >= 0)
	var suben := 0
	var hamaca := 0
	var mal := []
	for p: Pieza in cargas:
		if await _subir(p, puntos):
			suben += 1
			hamaca += int(p.vaiven.length() > 0.02)
		else:
			mal.append(p.origen)
	revisar(suben * 2 >= cargas.size() and suben > 0 and hamaca == suben, "%s: se puede saltar a %d de %d cargas, y se hamacan (sin: %s)" % [Mapa.LISTA[k][0], suben, cargas.size(), str(mal)])
	# La que se cae, con alguien abajo
	var p: Pieza = cargas[0]
	yo.aparecer(m.mapa.apariciones[1])
	var q := PhysicsRayQueryParameters3D.create(p.origen, p.origen + Vector3.DOWN * 40, 1, [p.get_rid()])
	var piso := m.get_world_3d().direct_space_state.intersect_ray(q)
	if piso.is_empty() or m.mapa.peligro_en(piso.position + Vector3.UP * 0.3):
		return
	otro.aparecer(piso.position + Vector3.UP * 0.05)
	p.vaiven = Vector2(0.01, 0) # quieta
	p.vel_vaiven = Vector2.ZERO
	await pasos(10)
	otro.proteccion = 0.0
	otro.vida = 100
	var antes := yo.bajas
	var cable := m.rompibles.piezas[p.cable]
	var tiros := 0
	while not cable.roto and tiros < 20: # a pistola
		tiros += 1
		m.rompibles.golpear(cable, Armas.LISTA[Armas.PISTOLA].dano * Armas.VERSUS, "bala", cable.global_position, Vector3.FORWARD, Vector3.BACK, yo)
	await pasos(90)
	revisar(tiros <= 3 and not otro.vivo() and yo.bajas == antes + 1, "%s: %d tiros de pistola al cable y aplasta al de abajo %s" % [Mapa.LISTA[k][0], tiros, "" if not otro.vivo() else str([otro.global_position, p.global_position])])

func _subir(p: Pieza, puntos: Array) -> bool:
	var arriba := p.origen.y + p.tam.y * 0.5
	var cerca := []
	for q in puntos:
		var d: float = Vector2(q.x - p.origen.x, q.z - p.origen.z).length() - p.tam.x * 0.5
		if q.y > arriba - 1.2 and q.y < arriba + 2.5 and d > 0.3 and d < 7.0:
			cerca.append([d, q])
	cerca.sort()
	for c in cerca.slice(0, 5):
		yo.aparecer(c[1] + Vector3.UP * 0.1)
		yo.proteccion = 99.0
		await pasos(12)
		var salto := false
		for i in 100:
			var d := p.global_position - yo.global_position
			var plano := Vector3(d.x, 0, d.z)
			yo.giro = atan2(-d.x, -d.z)
			yo.mover = Vector2(0, 1 if plano.length() > 0.7 else 0)
			yo.correr = true
			if not salto and yo.is_on_floor() and i > 2:
				var pie := yo.global_position + plano.normalized() * 0.55
				var r := m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pie + Vector3.UP * 0.3, pie + Vector3.DOWN * 0.6, 1))
				if r.is_empty() or plano.length() - p.tam.x * 0.5 < 0.9:
					yo.saltar = true
					salto = true
			await physics_frame
		yo.soltar_ordenes()
		if absf(yo.global_position.y - p.global_position.y - p.tam.y * 0.5) < 0.6 and Vector2(yo.global_position.x - p.global_position.x, yo.global_position.z - p.global_position.z).length() < p.tam.x:
			return true
	return false
