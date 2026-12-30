extends SceneTree
# Prueba de humo: godot --path . -s tests/humo.gd  (agregar -- --fotos=CARPETA para capturas)
var fallas := 0

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	if not ok:
		fallas += 1

func tecla(k: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = true
	root.push_input(e, true)

func cuadros(n: int) -> void:
	for i in n:
		await physics_frame

func foto(nombre: String) -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fotos="):
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(a.trim_prefix("--fotos=").path_join(nombre + ".png"))

# Los enfrenta a esa distancia, sin protección y mirando hacia -Z.
func poner(yo, otro, lejos: float) -> void:
	for p in [yo, otro]:
		p.soltar_ordenes()
		p.correr = false
	yo.aparecer(Vector3(1.5, 0.1, 11))
	otro.aparecer(Vector3(1.5, 0.1, 11 - lejos))
	yo.giro = 0.0
	yo.rumbo = 0.0
	yo.inclinacion = 0.0
	await cuadros(10)
	yo.proteccion = 0.0
	otro.proteccion = 0.0

# Trepar, combos, armas nuevas, equipos y cargas que se hamacan.
func _pelea(m, yo, otro) -> void:
	# Combos: tres golpes distintos y el último tira
	for w in [Armas.BATE, Armas.ESPADA, Armas.HACHA]:
		await poner(yo, otro, 1.6)
		yo.recibir_arma(w, 0, 0)
		yo.elegir_slot(1)
		yo.atacar = true
		var golpes := []
		for i in 110:
			if otro.vivo():
				otro.vida = maxi(otro.vida, 60)
			await cuadros(1)
			if Peleador.COMBO.has(yo.estado) and (golpes.is_empty() or golpes[-1] != yo.estado):
				golpes.append(yo.estado)
				if golpes.size() == 3:
					yo.atacar = false
		revisar(golpes.size() == 3 and golpes[0] != golpes[2], "%s: combo de %d golpes distintos" % [Armas.LISTA[w].nombre, golpes.size()])
		revisar(otro.vida < 100, "%s: pega (vida %d)" % [Armas.LISTA[w].nombre, otro.vida])
	# Trepar
	var pared := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(6, 3, 4)
	pared.add_child(forma)
	m.add_child(pared)
	pared.global_position = Vector3(1.5, 1.5, 5)
	await poner(yo, otro, 22.0)
	yo.mover = Vector2(0, 1)
	await cuadros(30)
	revisar(yo.global_position.y < 0.2, "sin saltar no trepa")
	yo.saltar = true
	var trepo := false
	for i in 90:
		await cuadros(1)
		trepo = trepo or yo.estado == Peleador.E.TREPAR
	yo.mover = Vector2.ZERO
	await cuadros(10)
	revisar(trepo and yo.global_position.y > 2.9 and yo.is_on_floor(), "con un salto llega al borde de 3 m y se sube (y %.2f)" % yo.global_position.y)
	forma.shape.size.y = 6.0
	pared.global_position.y = 3.0
	await poner(yo, otro, 22.0)
	yo.mover = Vector2(0, 1)
	yo.saltar = true
	await cuadros(90)
	revisar(yo.global_position.y < 0.2, "a 6 m no llega")
	yo.mover = Vector2.ZERO
	pared.free()
	# Minigun
	await poner(yo, otro, 7.0)
	yo.recibir_arma(Armas.MINIGUN, 200, 200, true)
	yo.punto_mira = otro.pecho()
	yo.atacar = true
	await cuadros(10)
	revisar(yo.balas[Armas.MINIGUN] == 200, "la minigun primero gira")
	for i in 80:
		yo.punto_mira = otro.pecho()
		await cuadros(1)
	yo.atacar = false
	revisar(yo.balas[Armas.MINIGUN] < 190 and otro.vida < 100, "y después escupe balas (quedan %d, vida %d)" % [yo.balas[Armas.MINIGUN], otro.vida])
	# Lanzagranadas
	await poner(yo, otro, 10.0)
	yo.recibir_arma(Armas.LANZAGRANADAS, 10, 20, true)
	await cuadros(20)
	yo.punto_mira = otro.pecho() + Vector3.UP * 0.4
	yo.atacar = true
	await cuadros(1)
	yo.atacar = false
	var alto := 0.0
	for i in 90:
		await cuadros(1)
		for g in m.misiles.lista:
			alto = maxf(alto, g.pos.y)
	revisar(m.misiles.lista.is_empty() and otro.vida < 60 and yo.balas[Armas.LANZAGRANADAS] == 9, "la granada vuela en curva y explota (vida %d, altura %.1f)" % [otro.vida, alto])
	# Equipos
	m.con_equipos = true
	yo.equipo = 1
	otro.equipo = 1
	await poner(yo, otro, 1.6)
	revisar(not otro.danar(30, Vector3.ZERO, yo) and otro.vida == 100, "a un compañero no se lo lastima")
	otro.equipo = 2
	revisar(otro.danar(30, Vector3.ZERO, yo) and otro.vida == 70, "a un rival sí")
	var bajas_antes: int = m.puntos(1)
	otro.danar(500, Vector3.ZERO, yo)
	revisar(m.puntos(1) == bajas_antes + 1, "la kill suma para el equipo")
	m.con_equipos = false
	# Carga que se hamaca
	var R = m.rompibles
	m.poner_mapa(4)
	await cuadros(5)
	var carga: Pieza = R.piezas.filter(func(p): return p.cable >= 0)[0]
	R.golpear(carga, 20, "bala", carga.global_position, Vector3.BACK, Vector3.RIGHT, yo)
	var lejos := 0.0
	for i in 60:
		await cuadros(1)
		lejos = maxf(lejos, absf(carga.global_position.x - carga.origen.x))
	revisar(lejos > 0.03 and lejos < 1.5 and not carga.despierta, "un tiro hace hamacar la carga (%.2f m)" % lejos)
	m.explotar(carga.global_position + Vector3(2.5, 0, 0), Misiles.RADIO, Misiles.DANO, yo)
	lejos = 0.0
	for i in 60:
		await cuadros(1)
		lejos = maxf(lejos, absf(carga.global_position.x - carga.origen.x))
	revisar(lejos > 0.4, "una explosión, mucho más (%.2f m)" % lejos)
	# Diez a la vez
	m.elegir_mapa(0)
	var tenia: int = m.cantidad_bots
	m.cantidad_bots = 9
	m.repartir()
	m.reiniciar()
	await cuadros(30)
	revisar(m.peleadores.filter(func(p): return p.vivo() and p.is_on_floor()).size() == 10, "entran 10 peleadores")
	var estilos := {}
	for p in m.peleadores:
		estilos[p.estilo] = true
	revisar(estilos.size() == 10, "cada uno con un personaje distinto")
	m.cantidad_bots = tenia
	m.repartir()

func _initialize() -> void:
	_correr()

func _correr() -> void:
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	m.elegir_mapa(0) # las medidas de esta prueba son del Patio
	await cuadros(30)
	await foto("1_ayuda")
	var yo = m.peleadores[0]
	var otro = m.peleadores[1]
	revisar(yo.is_on_floor(), "el jugador se apoya en el piso")
	var x: Button = m.hud._panel.get_child(0)
	for apretado in [true, false]:
		var clic := InputEventMouseButton.new()
		clic.button_index = MOUSE_BUTTON_LEFT
		clic.pressed = apretado
		clic.position = x.get_global_rect().get_center()
		clic.global_position = clic.position
		root.push_input(clic, true)
	revisar(not m.hud.panel_abierto(), "la X cierra el menú")
	tecla(KEY_ESCAPE)
	revisar(m.hud.panel_abierto() and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Esc abre el menú y suelta el mouse")
	m._empezar_prueba()
	tecla(KEY_ESCAPE)
	revisar(not m.prueba.activa and m.hud.panel_abierto(), "Esc cancela la prueba de rendimiento")
	# Opciones (se dejan como estaban)
	var bots_antes: int = m.cantidad_bots
	m.hud._bots.pressed.emit()
	while m.cantidad_bots != 0:
		m.hud._bots.pressed.emit()
	revisar(m.peleadores.filter(func(p): return p.activo).size() == 1, "con 0 bots queda solo el jugador")
	while m.cantidad_bots != 3:
		m.hud._bots.pressed.emit()
	revisar(m.peleadores.filter(func(p): return p.activo).size() == 4, "con 3 bots son 4 en total")
	var nivel_antes: int = m.dificultad
	m.hud._nivel.pressed.emit()
	revisar(m.dificultad == (nivel_antes + 1) % 3, "cambia la dificultad")
	m.dificultad = nivel_antes
	m.cantidad_bots = bots_antes
	m.guardar_opciones()
	m.hud.cerrar_panel()
	m.jugador.set_physics_process(false)
	m.reiniciar()
	m.peleadores[2].aparecer(Vector3(-27, 0.1, 27))
	m.peleadores[3].aparecer(Vector3(27, 0.1, -27))
	for capa in [m.hud._rojo, m.hud._marca]:
		revisar(capa.size.x > 100.0, "la capa de pantalla ocupa toda la ventana")
	# Disparo
	await poner(yo, otro, 4.0)
	yo.apuntar = true
	yo.punto_mira = otro.pecho()
	yo.inclinacion = -0.12
	yo.atacar = true
	var tics := 0
	while otro.vivo() and tics < 400:
		await physics_frame
		tics += 1
		if tics == 3:
			await foto("2_disparo")
	yo.atacar = false
	yo.apuntar = false
	revisar(tics > 70 and tics < 200, "con la pistola se tarda %.1f s en matar" % (tics / 60.0))
	revisar(yo.bajas == 1 and not otro.vivo(), "la baja suma una kill")
	revisar(m.objetos.lista.any(func(o): return o.lugar < 0 and o.tipo == Armas.PISTOLA), "al morir se le cae el arma")
	await cuadros(20)
	await foto("6_muerte")
	await cuadros(110)
	revisar(otro.vivo() and otro.vida == 100, "reaparece a los 2 segundos")
	otro.danar(50, Vector3.ZERO, yo)
	revisar(otro.vida == 100, "al reaparecer está protegido")
	# Mira en primera persona
	for caso in [[Armas.PISTOLA, 20.0, 0.0], [Armas.RIFLE, 25.0, 0.0], [Armas.SUBFUSIL, 6.0, -0.07]]:
		await poner(yo, otro, caso[1])
		if caso[0] != Armas.PISTOLA:
			yo.recibir_arma(caso[0], 20, 20, true)
		yo.inclinacion = caso[2]
		yo.apuntar = true
		await cuadros(20)
		revisar(yo.primera and m.jugador.camara.global_position.distance_to(yo.ojo()) < 0.05, "al apuntar, la cámara va al ojo (%s)" % Armas.LISTA[caso[0]].nombre)
		revisar(m.jugador._vista.visible and m.jugador.camara.fov > 45.0, "se ve el arma con su mira, sin lente (fov %d)" % m.jugador.camara.fov)
		await foto("mira_%d" % caso[0])
		yo.atacar = true
		await cuadros(1)
		yo.atacar = false
		var d: int = Armas.LISTA[caso[0]].dano
		revisar(otro.vida == 100 - (roundi(d * Armas.CABEZA) if caso[2] == 0.0 else d), "el tiro va justo al centro de la mira, a %d m (vida %d)" % [caso[1], otro.vida])
		revisar(m.hud._t_marca > 0.0, "avisa que la bala pegó")
		yo.apuntar = false
		await cuadros(15)
		revisar(not yo.primera and not m.jugador._vista.visible, "al soltar, vuelve a tercera persona")
	yo.inclinacion = 0.0
	# Escopeta: de cerca destroza, de lejos apenas toca
	var dano_cerca := 0
	for lejos in [2.5, 22.0]:
		await poner(yo, otro, lejos)
		yo.recibir_arma(Armas.ESCOPETA, 5, 10, true)
		yo.inclinacion = -0.1 if lejos < 5 else -0.03
		yo.apuntar = true
		await cuadros(12)
		yo.atacar = true
		await cuadros(1)
		yo.atacar = false
		if lejos < 5:
			dano_cerca = 100 - otro.vida
			await cuadros(2)
			await foto("escopeta")
			revisar(dano_cerca >= 36 and otro.estado == Peleador.E.CAIDO, "la escopeta de cerca hace mucho daño y tira (%d)" % dano_cerca)
		else:
			revisar(100 - otro.vida < dano_cerca * 0.7, "de lejos hace bastante menos (%d)" % (100 - otro.vida))
	# Espada
	await poner(yo, otro, 1.8)
	yo.recibir_arma(Armas.ESPADA, 0, 0)
	yo.elegir_slot(1)
	yo.atacar = true
	await cuadros(16)
	yo.atacar = false
	await foto("espada")
	revisar(otro.vida == 68, "la espada hace más daño que el bate (vida %d)" % otro.vida)
	# Bazooca: se lo lleva, lo dirige y explota
	await poner(yo, otro, 8.0)
	yo.recibir_arma(Armas.BAZOOCA, 1, 2, true)
	yo.inclinacion = -0.05
	yo.apuntar = true
	await cuadros(12)
	var antes: int = yo.bajas
	yo.atacar = true
	await cuadros(1)
	yo.atacar = false
	yo.apuntar = false
	tics = 0
	while otro.estado != Peleador.E.MONTADO and tics < 60:
		await cuadros(1)
		tics += 1
	revisar(otro.estado == Peleador.E.MONTADO and tics < 30, "el misil llega rápido y se lo lleva (%.2f s)" % (tics / 60.0))
	otro.inclinacion = 0.7
	otro.giro = PI / 2
	await cuadros(50)
	await foto("montado")
	revisar(otro.global_position.y > 1.5 and otro.global_position.x < 0.0, "el que va arriba lo dirige (%s)" % otro.global_position)
	tics = 0
	while otro.vivo() and tics < 200:
		await cuadros(1)
		tics += 1
	revisar(not otro.vivo() and yo.bajas == antes + 1 and m.misiles.lista.is_empty(), "al explotar muere y la kill es de quien disparó")
	revisar(yo.balas[Armas.BAZOOCA] == 1 and yo.reservas[Armas.BAZOOCA] == 1, "la bazooca se recarga sola")
	# Venganza: el que va arriba vuelve contra quien le disparó
	await poner(yo, otro, 8.0)
	antes = otro.bajas
	yo.vida = 50
	m.misiles.lanzar(yo, yo.pecho() + Vector3.FORWARD, Vector3.FORWARD)
	tics = 0
	while otro.vivo() and tics < 300:
		var hacia: Vector3 = yo.pecho() - otro.pecho()
		otro.giro = atan2(-hacia.x, -hacia.z)
		# primero sube, para pasar por arriba de las cajas
		otro.inclinacion = 0.6 if tics < 60 else atan2(hacia.y, Vector2(hacia.x, hacia.z).length())
		await cuadros(1)
		tics += 1
	await foto("venganza")
	revisar(not yo.vivo() and otro.bajas == antes + 1, "venganza: se lleva puesto al que le disparó y la kill es suya")
	await cuadros(130)
	# El misil también golpea al auto vacío
	m.misiles.lanzar(yo, m.auto.global_position + Vector3(0, 0.7, 6), Vector3.FORWARD)
	await cuadros(30)
	revisar(m.auto.vida < 100, "el misil casi destruye el auto (vida %d)" % m.auto.vida)
	m.auto.reponer()
	# Combo: tres golpes desde lejos, el tercero tira
	await poner(yo, otro, 3.0)
	yo.elegir_slot(1)
	yo.atacar = true
	await cuadros(12)
	revisar(otro.vida == 92 and otro.estado == Peleador.E.GOLPEADO, "la primera piña llega desde 3 m y hace tambalear (vida %d)" % otro.vida)
	await foto("7_pina")
	await cuadros(33)
	yo.atacar = false
	revisar(otro.vida == 70 and otro.estado == Peleador.E.CAIDO, "el tercer golpe del combo lo tira (vida %d)" % otro.vida)
	otro.danar(20, Vector3.ZERO, yo, "melee")
	revisar(otro.vida == 70, "no se puede rematar a golpes al que está en el piso")
	await foto("8_caido")
	await cuadros(100)
	revisar(otro.estado == Peleador.E.NORMAL, "se levanta solo")
	# Bloqueo
	await poner(yo, otro, 1.5)
	yo.elegir_slot(1)
	otro.elegir_slot(1)
	otro.giro = PI
	otro.apuntar = true
	yo.atacar = true
	await cuadros(12)
	yo.atacar = false
	otro.apuntar = false
	revisar(otro.vida == 98 and otro.estado == Peleador.E.NORMAL, "bloquear frena la piña (vida %d)" % otro.vida)
	# Bate
	await poner(yo, otro, 1.6)
	yo.recibir_arma(Armas.BATE, 0, 0)
	yo.elegir_slot(1)
	yo.atacar = true
	await cuadros(20)
	yo.atacar = false
	revisar(otro.vida == 74, "el bate hace daño (vida %d)" % otro.vida)
	# Patada voladora: tira y desarma
	await poner(yo, otro, 3.6)
	yo.elegir_slot(1)
	yo.saltar = true
	await cuadros(8)
	yo.atacar = true
	await cuadros(8)
	await foto("9_patada")
	await cuadros(8)
	yo.atacar = false
	revisar(otro.vida == 84 and otro.estado == Peleador.E.CAIDO, "la patada voladora lo tira (vida %d)" % otro.vida)
	revisar(otro.slots[2] < 0 and otro.arma == Armas.PUNOS, "la patada voladora lo desarma")
	# Tackle que pega
	await poner(yo, otro, 6.0)
	yo.elegir_slot(1)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	await cuadros(20)
	await foto("10_correr")
	yo.rodar = true
	await cuadros(10)
	yo.mover = Vector2.ZERO
	await cuadros(8)
	revisar(yo.estado == Peleador.E.AGARRE and otro.estado == Peleador.E.AGARRADO, "el tackle se lo lleva puesto y los dos caen")
	await foto("11_tackle")
	yo.atacar = true
	await cuadros(30)
	revisar(yo.estado == Peleador.E.AGARRE, "después del tackle no se puede atacar por un momento")
	yo.atacar = false
	await cuadros(60)
	revisar(yo.estado == Peleador.E.NORMAL and otro.estado == Peleador.E.NORMAL, "los dos se levantan")
	# Tackle al aire: tumbacabeza y sigue
	await poner(yo, otro, -9.0)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	await cuadros(20)
	yo.rodar = true
	var rodo := false
	for i in 60:
		await physics_frame
		rodo = rodo or yo.estado == Peleador.E.RODAR
	revisar(rodo and yo.estado == Peleador.E.NORMAL and yo.velocity.length() > 7.0, "el tackle errado termina en tumbacabeza y sigue corriendo")
	yo.mover = Vector2.ZERO
	yo.correr = false
	# Agacharse: baja la altura, pasa las balas por arriba y no se para si hay techo
	await poner(yo, otro, 6.0)
	otro.agachar = true
	await cuadros(15)
	revisar(otro.agachado and otro._forma.shape.height < 1.3, "Ctrl agacha y achica el cuerpo")
	var tiro := func(y: float) -> void:
		yo.balas[yo.arma] = 12
		yo.espera_ataque = 0.0
		yo.apuntar = true
		var h: Vector3 = Vector3(otro.global_position.x, y, otro.global_position.z) - yo.ojo()
		yo.giro = atan2(-h.x, -h.z)
		yo.inclinacion = atan2(h.y, Vector2(h.x, h.z).length())
		yo.punto_mira = yo.ojo() + h
	yo.elegir_slot(2)
	tiro.call(1.6)
	yo.atacar = true
	await cuadros(3)
	yo.atacar = false
	revisar(otro.vida == 100, "la bala a la altura de la cabeza pasa por arriba del agachado")
	var techo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(3, 0.2, 3)
	techo.add_child(forma)
	m.add_child(techo)
	techo.global_position = otro.global_position + Vector3.UP * 1.5
	await cuadros(3)
	otro.agachar = false
	await cuadros(15)
	revisar(otro.agachado, "con un techo bajo sigue agachado")
	techo.free()
	await cuadros(15)
	revisar(not otro.agachado and otro._forma.shape.height > 1.7, "sin techo se para")
	# Rival marcado: solo después de acertarle, y a través de la pared
	revisar(otro.marcado <= 0.0, "errarle no marca al rival")
	await cuadros(20)
	tiro.call(1.0)
	yo.atacar = true
	await cuadros(3)
	yo.atacar = false
	revisar(otro.vida < 100 and otro.marcado > 4.5, "acertarle lo marca 5 segundos")
	yo.apuntar = false
	# Caídas
	for alto in [2.5, 6.0]:
		await poner(yo, otro, 9.0)
		yo.global_position.y = alto
		yo._pico = alto
		await cuadros(90)
		revisar(yo.vida == 100 if alto < 3.0 else yo.vida < 80, "caer de %.1f m deja vida %d" % [alto, yo.vida])
	await poner(yo, otro, 9.0)
	yo.global_position.y = 9.0
	yo._pico = 9.0
	yo.velocity = Vector3(0, 0, -9)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	yo.rodar = true
	await cuadros(3)
	revisar(yo.estado == Peleador.E.TACKLE, "se puede tirar en tackle desde el aire")
	await cuadros(110)
	yo.soltar_ordenes()
	revisar(yo.vida == 100 and yo.is_on_floor(), "caer 9 m con tackle no lastima")
	await poner(yo, otro, 9.0)
	otro.danar(5, Vector3.ZERO, yo, "patada")
	otro.global_position.y = 25.0
	otro._pico = 25.0
	var antes_caida: int = yo.bajas
	await cuadros(100)
	revisar(yo.bajas == antes_caida + 1, "si lo tiran y muere de la caída, la kill es de quien lo tiró")
	# Cada muerte, su animación
	for c in [["bala", -1, 0], ["bala", Peleador.M.CABEZA, 1], ["melee", -1, 2], ["melee", Peleador.M.CORTE, 3], ["explosion", -1, 4], ["bala", Peleador.M.ESCOPETA, 7]]:
		await poner(yo, otro, 3.0)
		otro.rumbo = PI
		otro.danar(500, Vector3.FORWARD * 4.0, yo, c[0], c[1])
		revisar(otro.estado == Peleador.E.MUERTO and otro.muerte == c[2], "muerte por %s: animación %d" % [c[0], otro.muerte])
	await poner(yo, otro, 3.0)
	otro.rumbo = 0.0
	otro.danar(500, Vector3.FORWARD * 4.0, yo)
	revisar(otro.muerte == 10, "por la espalda cae de cara")
	revisar(m.efectos.sangre.manchadas > 10, "deja manchas de sangre (%d)" % m.efectos.sangre.manchadas)
	# Munición
	await poner(yo, otro, 9.0)
	m.objetos.lista = m.objetos.lista.filter(func(o): return o.lugar >= 0)
	yo.balas[Armas.PISTOLA] = 1
	yo.atacar = true
	await cuadros(3)
	yo.atacar = false
	revisar(yo.balas[Armas.PISTOLA] == 0 and yo.recargando > 0.0, "al vaciar el cargador recarga sola")
	yo.recargando = 0.0
	yo.reservas[Armas.PISTOLA] = 0
	yo.espera_ataque = 0.1
	yo.atacar = true
	for i in 45:
		await cuadros(1)
		m.jugador._cuidar_balas()
		yo.atacar = i < 5
	revisar(yo.arma == Armas.PUNOS and yo.slots[2] < 0, "sin una sola bala, el arma se va del inventario")
	yo.recibir_arma(Armas.PISTOLA, 0, 0)
	yo.elegir_slot(1)
	m.objetos._agregar(Objetos.MUNICION, yo.global_position, yo.global_position, 0, 0, -1)
	await cuadros(40)
	revisar(yo.reservas[Armas.PISTOLA] == 48, "la caja de munición llena la reserva")
	yo.elegir_slot(2)
	yo.balas[Armas.PISTOLA] = 4
	yo.espera_ataque = 0.0
	yo.atacar = true
	for i in 20:
		m.jugador._cuidar_balas()
		await cuadros(1)
	yo.atacar = false
	# Un solo slot de melee, y G para tirar
	yo.recibir_arma(Armas.BATE, 0, 0)
	yo.elegir_slot(1)
	revisar(yo.arma == Armas.BATE, "con el bate, el slot 1 es el bate y no las piñas")
	tecla(KEY_G)
	await cuadros(3)
	revisar(yo.arma == Armas.PUNOS and yo.slot == 1, "G tira el bate y quedan las piñas")
	# --- Cosas que se rompen, caen, explotan y queman ---
	var R = m.rompibles
	var T := Pieza.T
	var sala: Array[Dictionary] = []
	var agregar := func(tipo: int, pos: Vector3, tam: Vector3, cable := -1) -> int:
		sala.append({"tipo": tipo, "pos": pos + Vector3.UP * tam.y * 0.5, "tam": tam, "cable": cable})
		return sala.size() - 1
	var vidrio: int = agregar.call(T.VIDRIO, Vector3(1.5, 0, 8), Vector3(3, 2.6, 0.12))
	var caja: int = agregar.call(T.CAJA, Vector3(-26, 0, 20), Vector3.ONE * 1.2)
	var arriba: int = agregar.call(T.CAJA, Vector3(-26, 1.2, 20), Vector3.ONE * 1.2)
	var barril: int = agregar.call(T.BARRIL, Vector3(26, 0, 27), Vector3(0.8, 1.15, 0.8))
	var barril2: int = agregar.call(T.BARRIL, Vector3(28.5, 0, 27), Vector3(0.8, 1.15, 0.8))
	var cable: int = agregar.call(T.CABLE, Vector3(-26, 7.4, -20), Vector3(0.34, 3, 0.34))
	var carga: int = agregar.call(T.PESADO, Vector3(-26, 5, -20), Vector3(2.4, 2.4, 2.4), cable)
	var ladrillo: int = agregar.call(T.LADRILLO, Vector3(27, 0, -20), Vector3(3, 3, 0.4))
	var balde: int = agregar.call(T.BALDE, Vector3(-1.5, 0, 20), Vector3.ONE * 0.5)
	var tanque: int = agregar.call(T.TANQUE, Vector3(-28, 0, 4), Vector3(1.5, 2.2, 1.5))
	var est1: int = agregar.call(T.ESTANTE, Vector3(28, 0, -8), Vector3(5, 4, 1.4))
	var est2: int = agregar.call(T.ESTANTE, Vector3(28, 0, -4.6), Vector3(5, 4, 1.4))
	m.mapa.piezas = sala
	R.armar(sala)
	# Vidrio: la bala lo rompe y sigue
	await poner(yo, otro, 5.0)
	yo.elegir_slot(2)
	yo.punto_mira = otro.pecho()
	yo.atacar = true
	await cuadros(3)
	yo.atacar = false
	revisar(R.piezas[vidrio].roto and otro.vida < 100, "la bala rompe el vidrio y le pega al de atrás (vida %d)" % otro.vida)
	R.volver(vidrio)
	otro.aparecer(Vector3(20, 0.1, 20))
	yo.aparecer(Vector3(1.5, 0.1, 13))
	yo.mover = Vector2(0, 1)
	yo.correr = true
	await cuadros(14)
	yo.rodar = true
	await cuadros(25)
	yo.soltar_ordenes()
	yo.correr = false
	revisar(R.piezas[vidrio].roto and yo.global_position.z < 7.0, "el tackle atraviesa el vidrio (z %.1f)" % yo.global_position.z)
	# Cajas: se rompen a golpes y la de arriba cae
	await cuadros(40)
	yo.aparecer(Vector3(-26, 0.1, 21.4))
	yo.giro = 0.0
	yo.recibir_arma(Armas.BATE, 0, 0)
	yo.elegir_slot(1)
	yo.atacar = true
	await cuadros(75)
	yo.atacar = false
	revisar(R.piezas[caja].roto, "el bate rompe la caja de madera")
	await cuadros(40)
	revisar(R.piezas[arriba].global_position.y < 0.7 or R.piezas[arriba].roto, "la caja de arriba se cae (y %.2f)" % R.piezas[arriba].global_position.y)
	# Barriles en cadena
	otro.aparecer(Vector3(26, 0.1, 25.8))
	otro.vida = 60
	otro.proteccion = 0.0
	var antes_barril: int = yo.bajas
	R.golpear(R.piezas[barril], 30, "bala", Vector3(26, 0.6, 26.6), Vector3.FORWARD, Vector3.BACK, yo)
	await cuadros(3)
	await foto("13_barril")
	await cuadros(27)
	revisar(R.piezas[barril].roto and R.piezas[barril2].roto, "un barril hace explotar al otro")
	revisar(not otro.vivo() and yo.bajas == antes_barril + 1, "la explosión mata y la kill es de quien disparó")
	revisar(R.zonas.size() >= 1, "queda fuego en el piso")
	# Carga colgada
	otro.aparecer(Vector3(-26, 0.1, -20))
	otro.proteccion = 0.0
	revisar(not R.piezas[carga].despierta and R.piezas[carga].global_position.y > 6.0, "la carga cuelga quieta")
	R.golpear(R.piezas[cable], 30, "bala", Vector3(-26, 8, -20), Vector3.FORWARD, Vector3.BACK, yo)
	await cuadros(60)
	revisar(not otro.vivo() and otro.muerte == Peleador.M.CAIDA and absf(R.piezas[carga].global_position.y - 1.2) < 0.1, "romper el cable la hace caer y aplasta al de abajo (y %.2f)" % R.piezas[carga].global_position.y)
	# Ladrillo
	R.golpear(R.piezas[ladrillo], 500, "bala", Vector3(27, 1, -19.8), Vector3.BACK, Vector3.FORWARD, yo)
	revisar(not R.piezas[ladrillo].roto, "las balas no rompen el ladrillo")
	m.explotar(Vector3(27, 1.5, -18.8), Misiles.RADIO, Misiles.DANO, yo)
	revisar(R.piezas[ladrillo].roto, "la bazooca sí")
	# Balde
	yo.aparecer(Vector3(-1.5, 0.1, 21.2))
	yo.giro = 0.0
	otro.aparecer(Vector3(-1.5, 0.1, 16))
	otro.elegir_slot(1)
	yo.proteccion = 0.0
	otro.proteccion = 0.0
	yo.elegir_slot(1)
	yo.atacar = true
	await cuadros(10)
	yo.atacar = false
	await cuadros(35)
	revisar(R.piezas[balde].global_position.z < 18.5 and otro.vida < 100, "el balde sale volando y golpea (z %.1f, vida %d)" % [R.piezas[balde].global_position.z, otro.vida])
	# Tanque de ácido
	otro.aparecer(Vector3(-26.5, 0.1, 5.5))
	otro.proteccion = 0.0
	R.golpear(R.piezas[tanque], 90, "bala", Vector3(-28, 1, 4.7), Vector3.BACK, Vector3.FORWARD, yo)
	await cuadros(250)
	revisar(not otro.vivo() and otro.muerte == Peleador.M.ACIDO, "el ácido derramado mata (muerte %d)" % otro.muerte)
	# Estanterías en cadena
	otro.aparecer(Vector3(28, 0.1, -1.5))
	otro.proteccion = 0.0
	R.golpear(R.piezas[est1], 200, "patada", Vector3(28, 1, -8.7), Vector3.FORWARD, Vector3.BACK, yo)
	await cuadros(70)
	revisar(R.piezas[est2].caido == 1 and not otro.vivo(), "una estantería tira a la otra y aplasta")
	# Todo vuelve solo, menos si hay alguien cerca
	yo.aparecer(Vector3(0, 0.1, 0))
	R.piezas[caja].vuelve = 1.0
	await cuadros(130)
	revisar(not R.piezas[caja].roto, "la caja reaparece")
	# Escalera de mano
	m.mapa.escalera(Vector3(-18, 0, 11.15), 3, Vector3.FORWARD)
	yo.aparecer(Vector3(-18, 0.1, 12))
	yo.giro = 0.0
	yo.mover = Vector2(0, 1)
	await cuadros(75)
	yo.soltar_ordenes()
	revisar(yo.global_position.y > 2.9 and yo.is_on_floor(), "sube la escalera (y %.1f)" % yo.global_position.y)
	m.mapa.escaleras.clear()
	m.elegir_mapa(1)
	m.elegir_mapa(0)
	await cuadros(20)
	revisar(m.auto.sano() and yo.is_on_floor(), "cambiar de mapa deja todo en su lugar")
	otro.aparecer(Vector3(20, 0.1, 20))
	# Slots y objetos
	yo.recibir_arma(Armas.SUBFUSIL, 30, 60)
	yo.aparecer(Vector3(5, 0.1, 20))
	yo.recibir_arma(Armas.SUBFUSIL, 30, 60)
	m.objetos._agregar(Armas.RIFLE, yo.global_position, yo.global_position, 20, 20, -1)
	yo.pide_auto = true
	await cuadros(2)
	revisar(yo.slots[3] == Armas.RIFLE and yo.arma == Armas.RIFLE, "E cambia el subfusil por el rifle (mismo slot)")
	revisar(m.objetos.lista.any(func(o): return o.lugar < 0 and o.tipo == Armas.SUBFUSIL), "el subfusil queda en el piso")
	yo.punto_mira = Vector3(5, 3, -20)
	yo.atacar = true
	await cuadros(15)
	yo.atacar = false
	yo.proteccion = 0.0
	yo.danar(60, Vector3.ZERO, null)
	m.objetos._agregar(Objetos.BOTIQUIN, yo.global_position, yo.global_position, 0, 0, -1)
	await cuadros(45)
	revisar(yo.vida == 90, "el botiquín cura 50 (vida %d)" % yo.vida)
	# Rampa
	yo.aparecer(Vector3(-20, 0.1, -14))
	yo.giro = -PI / 2
	yo.mover = Vector2(0, 1)
	await cuadros(190)
	yo.mover = Vector2.ZERO
	revisar(yo.global_position.y > 3.5, "se sube la rampa a pie (altura %.1f)" % yo.global_position.y)
	# Auto
	yo.aparecer(m.auto.global_position + Vector3(-2, 0, 0))
	otro.aparecer(m.auto.global_position + Vector3(0, 0, -14))
	await cuadros(70)
	m.auto.subir(yo)
	yo.proteccion = 0.0
	yo.danar(50, Vector3.ZERO, null)
	revisar(yo.vida == 90 and m.auto.vida == 260, "el auto absorbe el 80%% del daño (vida %d, auto %d)" % [yo.vida, m.auto.vida])
	await cuadros(3)
	revisar(m.sonidos._motor.playing, "suena el motor del auto")
	yo.mover = Vector2(0, 1)
	await cuadros(45)
	await foto("3_auto")
	await cuadros(60)
	revisar(not otro.vivo() or otro.vida < 100, "el auto atropella (vida %d)" % otro.vida)
	yo.mover = Vector2.ZERO
	m.auto.bajar()
	await cuadros(5)
	revisar(yo.visible and yo.auto == null, "el jugador baja del auto")
	yo.aparecer(Vector3(-27, 0.1, -27))
	otro.aparecer(m.auto.global_position + Vector3(3, 0, 0))
	otro.proteccion = 0.0
	m.auto.danar(300, yo)
	await cuadros(2)
	await foto("12_explosion")
	revisar(not m.auto.visible and otro.vida < 100, "el auto explota y lastima al que está cerca (vida %d)" % otro.vida)
	m.auto._vuelve = 0.0
	await cuadros(2)
	revisar(m.auto.visible and m.auto.vida == 300, "el auto vuelve")
	await _pelea(m, yo, otro)
	# Combate automático entre los 4
	m.prueba.duracion = 25.0
	m._empezar_prueba()
	await cuadros(700)
	await foto("4_combate")
	while m.prueba.activa:
		var total := 0
		for p in m.peleadores:
			total += p.bajas
		set_meta("bajas", total)
		await physics_frame
	revisar(get_meta("bajas", 0) > 0, "los bots pelean solos (%d kills)" % get_meta("bajas", 0))
	await cuadros(15)
	await foto("5_resultado")
	yo.recargar()
	await cuadros(3)
	for s in Sonidos.LISTA:
		revisar(m.sonidos.veces.get(s, 0) > 0, "suena: %s (%d)" % [s, m.sonidos.veces.get(s, 0)])
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)
