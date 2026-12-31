extends SceneTree
# Revisa cada mapa: apariciones y objetos apoyados y alcanzables, y una pelea corta de bots.
#   godot --headless --fixed-fps 60 --path . -s tests/mapas.gd   (agregar -- --mapa=N para uno solo)
var fallas := 0

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	if not ok:
		fallas += 1

func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	m.hud.cerrar_panel()
	m.jugador.set_physics_process(false)
	m.lado.set_physics_process(false)
	seed(5)
	var cuales := range(Mapa.LISTA.size()) + [Mapa.ROBOT] + range(Campana.DESDE, Campana.DESDE + Campana.MISIONES.size())
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mapa="):
			cuales = [int(a.trim_prefix("--mapa="))]
	for k in cuales:
		await _mapa(m, k)
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)

# Recorre los saltos como una persona: corre, salta en el borde y sigue apretando para adelante.
func _saltar(m, nombre: String) -> void:
	var mal := []
	var n := 0
	var quienes: Array = m.peleadores.filter(func(p): return p.activo)
	m.objetos.lista = m.objetos.lista.filter(func(o): return not o.tipo in Objetos.CAJAS) # una caja del cielo justo adonde salta lo deja parado arriba
	m.objetos.cambio()
	m.objetos._t_caja = 9999.0
	var todos := []
	for r in m.mapa.recorridos:
		for i in r.size() - 1:
			todos.append([r[i], r[i + 1]])
	n = todos.size()
	while todos: # varios a la vez, en tramos separados para que no se choquen
		var tanda := {}
		for p in quienes:
			var libres := todos.filter(func(t): return tanda.values().all(func(u): return ((t[0] + t[1]) * 0.5).distance_to((u[0] + u[1]) * 0.5) > 12.0))
			if libres:
				tanda[p] = libres.back()
				todos.erase(tanda[p])
				p.aparecer(tanda[p][0] + Vector3.UP * 0.1)
				p.proteccion = 99.0
			else: # que no quede en el camino
				p.aparecer(m.mapa.apariciones[quienes.find(p)] + Vector3.UP * 0.1)
		for i in 20:
			await physics_frame
		for i in 150:
			for p in tanda:
				var d: Vector3 = tanda[p][1] - p.global_position
				var llego: bool = Vector2(d.x, d.z).length() < 0.9 and absf(d.y) < 0.3
				p.giro = atan2(-d.x, -d.z)
				p.mover = Vector2.ZERO if llego else Vector2(0, 1)
				p.correr = not llego
				var paso := Vector3(d.x, 0, d.z).normalized() * 0.45
				var q := PhysicsRayQueryParameters3D.create(p.global_position + paso + Vector3.UP * 0.5, p.global_position + paso + Vector3.DOWN * 0.6, 1)
				p.saltar = p.is_on_floor() and not llego and (p.is_on_wall() or m.get_world_3d().direct_space_state.intersect_ray(q).is_empty())
			await physics_frame
		for p in tanda:
			var d: Vector3 = tanda[p][1] - p.global_position
			if Vector2(d.x, d.z).length() > 1.8 or absf(d.y) > 0.4:
				mal.append([tanda[p], p.global_position])
			p.soltar_ordenes()
	revisar(mal.is_empty() and (n > 0 or m.mapa.aguas.size() > 0), "%s: %d saltos posibles para llegar a lugares altos %s" % [nombre, n, str(mal) if mal else ""])

# En los mapas con agua: los puntos a los que se llega saliendo a nado, por una playa o trepando un borde bajo.
func _desde_el_agua(m) -> Dictionary:
	var r := {}
	if m.mapa.aguas.is_empty():
		return r
	var a: AStar3D = m.rutas._a
	var cola := []
	for id in a.get_point_ids():
		if a.get_point_position(id).y < m.mapa.aguas[0].end.y + 0.8:
			r[id] = true
			cola.append(id)
	while cola:
		for o in a.get_point_connections(cola.pop_back()):
			if not r.has(o):
				r[o] = true
				cola.append(o)
	return r

func _mapa(m, k: int) -> void:
	var nombre: String = Mapa.nombre_de(k) if k < Campana.DESDE else Campana.MISIONES[k - Campana.DESDE].nombre
	m.campana.hechas = 0 if k < Campana.DESDE else 99 # sin guardar: las armas ganadas también tienen que estar apoyadas
	m.pausar_bots(true)
	m.bot_local.set_physics_process(false) # la pelea del mapa anterior lo deja prendido y con teclas apretadas
	for p in m.peleadores:
		p.soltar_ordenes()
	m.poner_mapa(k)
	m.reiniciar()
	var tics := 0
	while not m.rutas.lista and tics < 400:
		await physics_frame
		tics += 1
	revisar(m.rutas.lista, "%s: caminos listos en %d tics (%d puntos)" % [nombre, tics, m.rutas.puntos()])
	var mal := []
	for p in m.rompibles.piezas:
		if p.despierta:
			mal.append(p.id)
	var techos := 0 # subir más que un salto, sin escalera de mano, es atravesar un techo
	for id in m.rutas._a.get_point_ids():
		var p: Vector3 = m.rutas._a.get_point_position(id)
		for o in m.rutas._a.get_point_connections(id):
			var q: Vector3 = m.rutas._a.get_point_position(o)
			if q.y - p.y > (Rutas.SUBE_SALTANDO if m.mapa.costado else 1.25) and not m.mapa.escaleras.any(func(e): return Vector2(p.x - e.pie.x, p.z - e.pie.z).length() < 0.1):
				techos += 1
	var orilla := _desde_el_agua(m)
	revisar(techos == 0, "%s: ningún camino atraviesa un piso (%d)" % [nombre, techos])
	var ap: Array = m.mapa.apariciones
	for a in ap:
		var q := PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.5, a + Vector3.DOWN * 0.6, 1)
		var forma := PhysicsShapeQueryParameters3D.new()
		forma.shape = CapsuleShape3D.new()
		forma.shape.radius = 0.38
		forma.shape.height = 1.7
		forma.transform.origin = a + Vector3.UP * 0.95
		forma.collision_mask = 1
		if m.get_world_3d().direct_space_state.intersect_ray(q).is_empty() or m.mapa.peligro_en(a) or m.get_world_3d().direct_space_state.intersect_shape(forma, 1):
			mal.append(a)
		for b in ap:
			var c: PackedVector3Array = m.rutas.camino(a, b)
			if orilla.is_empty() and a != b and (c.is_empty() or c[-1].distance_to(b) > 2.0):
				mal.append([a, "->", b])
	if orilla:
		for a in ap:
			if not orilla.has(m.rutas._cerca(a)):
				mal.append(a)
	revisar(mal.is_empty(), "%s: apariciones libres y unidas entre sí %s" % [nombre, str(mal.slice(0, 6)) if mal else ""])
	mal = []
	for a in m.autos.filter(func(x): return not x is Nave and not x is Gigante and not (x is Elevador and x.viaje.y == 0.0)): # esas vuelan solas
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = a._forma.shape
		q.transform = Transform3D(Basis(Vector3.UP, a.giro_inicial), a.lugar) * a._forma.transform
		q.collision_mask = 1
		var abajo := PhysicsRayQueryParameters3D.create(a.lugar + Vector3.UP * 0.3, a.lugar + Vector3.DOWN * 0.8, 1)
		var c: PackedVector3Array = m.rutas.camino(ap[0], a.lugar)
		if orilla:
			if m.get_world_3d().direct_space_state.intersect_shape(q, 1) or (a.flota and m.mapa.agua_en(a.lugar) != a.lugar.y) or (not a.flota and not orilla.has(m.rutas._cerca(a.lugar))):
				mal.append([a.nombre, a.lugar])
			continue
		var saltando: bool = m.mapa.recorridos.any(func(r): return r[-1].distance_to(a.lugar) < 12.0) # se llega solo por los saltos, que se prueban más abajo
		if m.get_world_3d().direct_space_state.intersect_shape(q, 1) or m.get_world_3d().direct_space_state.intersect_ray(abajo).is_empty() or not (saltando or c and c[-1].distance_to(a.lugar) < 4.0):
			mal.append([a.nombre, a.lugar])
	revisar(mal.is_empty(), "%s: %d vehículos libres, apoyados y alcanzables %s" % [nombre, m.autos.size(), str(mal) if mal else ""])
	mal = []
	for o in m.mapa.objetos:
		var q := PhysicsRayQueryParameters3D.create(o[1] + Vector3.UP * 0.6, o[1] + Vector3.DOWN * 0.3, 1)
		var c: PackedVector3Array = m.rutas.camino(ap[0], o[1])
		var vuelta: PackedVector3Array = m.rutas.camino(o[1], ap[0])
		if orilla:
			if m.get_world_3d().direct_space_state.intersect_ray(q).is_empty() or not orilla.has(m.rutas._cerca(o[1])):
				mal.append([Objetos.nombre(o[0]), o[1]])
			continue
		if m.get_world_3d().direct_space_state.intersect_ray(q).is_empty() or c.is_empty() or c[-1].distance_to(o[1]) > 2.2 or vuelta.is_empty():
			mal.append([Objetos.nombre(o[0]), o[1], c.size(), vuelta.size()])
	revisar(mal.is_empty(), "%s: se llega a los %d objetos %s" % [nombre, m.mapa.objetos.size(), str(mal.slice(0, 8)) if mal else ""])
	# Las cosas arrancan apoyadas: despertarlas a todas no tiene que mover casi nada
	for p in m.rompibles.piezas:
		if p.dato("mueve") and p.cable < 0:
			p.despierta = true
	for i in 40:
		await physics_frame
	mal = []
	for p in m.rompibles.piezas:
		if p.roto or p.global_position.distance_to(p.origen) > 0.15:
			mal.append([Pieza.T.keys()[p.tipo], p.origen, p.global_position])
	revisar(mal.is_empty(), "%s: %d cosas rompibles bien apoyadas %s" % [nombre, m.rompibles.piezas.size(), str(mal.slice(0, 8)) if mal else ""])
	if k >= Campana.DESDE or k == Mapa.ROBOT: # su pelea se prueba en tests/campana.gd y tests/robot.gd
		return
	await _saltar(m, nombre)
	m.objetos._t_caja = Objetos.CADA_CAJA
	# Pelea de bots
	m.rompibles.reiniciar()
	m.prueba.activa = true
	m.repartir()
	m.prueba.activa = false
	m.reiniciar()
	m.pausar_bots(false)
	m.bot_local.set_physics_process(true)
	m.rompibles.rotas = 0
	var quieto := 0
	var antes := {}
	var solas := 0
	var seg := 0
	for i in (7200 if m.mapa.pista else 3600): # 25 segundos, o hasta 60 si todavía no hubo dos kills (120 en la pista: corren carreras y se cruzan poco)
		if i >= 1500 and m.peleadores.reduce(func(n, p): return n + p.bajas, 0) >= 2:
			break
		seg = i / 60 + 1
		await physics_frame
		if i % 60 == 0:
			for p in m.peleadores:
				if p.vivo() and antes.has(p) and antes[p].distance_to(p.global_position) < 0.5:
					quieto += 1
				antes[p] = p.global_position
	var bajas := 0
	for p in m.peleadores:
		bajas += p.bajas
		solas += p.muertes
	solas -= bajas
	revisar(bajas >= 2, "%s: los bots se encuentran y pelean (%d kills en %d s, %d muertes solas, %d veces quietos, %d cosas rotas)" % [nombre, bajas, seg, solas, quieto, m.rompibles.rotas])
