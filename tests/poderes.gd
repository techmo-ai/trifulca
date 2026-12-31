extends SceneTree
# Los tres poderes de la Ciudad: agarrarlos, usarlos y perderlos. godot --headless --path . --fixed-fps 60 -s tests/poderes.gd
var m: Partida
var mal := 0

func revisar(ok: bool, que: String) -> void:
	print(("ok    " if ok else "FALLA ") + que)
	mal += int(not ok)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await pasos(2)
	m.elegir_mapa(10)
	await pasos(5)
	m.pausar_bots(true)
	m.hud.cerrar_panel()
	m.jugador.set_physics_process(false)
	var yo := m.local
	var otro := m.peleadores[1]
	for k in range(2, m.peleadores.size()):
		m.peleadores[k].aparecer(Vector3(96, 0.2, 96 - 3 * k))
	# Se agarran pasando por encima, y cambian el cuerpo
	for n in [1, 2, 3]:
		var o: Dictionary = m.objetos.lista.filter(func(x): return x.tipo == 102 + n)[0]
		yo.aparecer(o.pos + Vector3.UP * 0.1)
		await pasos(45)
		revisar(yo.poder == n and yo.vida == Poderes.DATOS[n].vida and yo._cuerpo != null, "agarra a %s (poder %d, vida %d)" % [Poderes.nombre(n), yo.poder, yo.vida])
	revisar(yo.escala > 1.6 and yo.alto() > 2.7, "el Mamut es enorme (%.1f m)" % yo.alto())

	# El Mamut: súper salto, sacudón al caer, trompada y aplauso
	await _listos(yo, 3, otro, Vector3(24, 0.1, 40), Vector3(24, 0.1, 37))
	var vida := yo.vida
	otro.global_position = Vector3(27, 0.1, 40)
	yo.saltar = true
	await pasos(1)
	yo.saltar = false
	var pico := 0.0
	for i in 200:
		await physics_frame
		pico = maxf(pico, yo.global_position.y)
		if i > 20 and yo.is_on_floor():
			break
	revisar(pico > 11.0 and yo.vida == vida, "súper salto de %.1f m sin lastimarse" % pico)
	revisar(otro.vida < 100 and otro.estado == Peleador.E.CAIDO, "al caer sacude al de al lado (%d)" % otro.vida)
	await _listos(yo, 3, otro, Vector3(24, 0.1, 40), Vector3(24, 0.1, 37.6))
	yo.atacar = true
	await pasos(2)
	yo.atacar = false
	await pasos(30)
	revisar(otro.vida <= 80, "la trompada saca mucho (%d)" % otro.vida)
	await _listos(yo, 3, otro, Vector3(24, 0.1, 40), Vector3(24, 0.1, 32))
	yo.apuntar = true
	await pasos(2)
	yo.apuntar = false
	var v := otro.velocity.length()
	await pasos(40)
	revisar(otro.vida < 100 and otro.global_position.distance_to(Vector3(24, 0, 32)) > 5.0, "el aplauso lo estampa (%.0f m/s, vida %d, %.1f m)" % [v, otro.vida, otro.global_position.distance_to(Vector3(24, 0, 32))])

	# El Boleador: salto, columpio, boleadoras y lazo
	await _listos(yo, 1, otro, Vector3(24, 0.1, 60), Vector3(24, 0.1, 50))
	yo.pide_gancho = true
	await pasos(3)
	yo.pide_gancho = false
	revisar(otro.estado == Peleador.E.ATADO, "las boleadoras lo atan (%d)" % otro.vida)
	otro.mover = Vector2(0, 1)
	var donde := otro.global_position
	await pasos(60)
	revisar(otro.global_position.distance_to(donde) < 0.6, "atado no se mueve")
	await pasos(90)
	revisar(otro.estado != Peleador.E.ATADO, "a los dos segundos se suelta")
	otro.mover = Vector2.ZERO
	await _listos(yo, 1, otro, Vector3(24, 0.1, 60), Vector3(24, 0.1, 50))
	yo.pide_recargar = true
	await pasos(1)
	yo.pide_recargar = false
	await pasos(45)
	revisar(yo.enlazado == otro and otro.global_position.distance_to(yo.global_position) < 5.0, "el lazo lo trae (%.1f m)" % otro.global_position.distance_to(yo.global_position))
	yo.punto_mira = Vector3(24, 12, 0)
	yo.pide_recargar = true
	await pasos(1)
	yo.pide_recargar = false
	await pasos(40)
	revisar(yo.enlazado == null and otro.global_position.z < 50.0 and otro.vida < 100, "y lo lanza (z %.0f, vida %d)" % [otro.global_position.z, otro.vida])
	var caja: Pieza = null
	for p in m.rompibles.piezas:
		if p.dato("mueve") and p.cable < 0 and p.global_position.distance_to(Vector3(-20, 0.6, -80)) < 1.0:
			caja = p
	await _listos(yo, 1, otro, Vector3(-20, 0.1, -72), Vector3(-24, 0.1, -40))
	yo.punto_mira = caja.global_position
	yo.pide_recargar = true
	await pasos(1)
	yo.pide_recargar = false
	await pasos(45)
	revisar(yo.enlazado == caja and caja.global_position.y > 1.2, "enlaza una caja")
	yo.punto_mira = otro.pecho()
	yo.pide_recargar = true
	await pasos(1)
	yo.pide_recargar = false
	var lejos := caja.global_position
	await pasos(25)
	revisar(caja.roto or caja.global_position.distance_to(lejos) > 6.0, "y la lanza")
	await _listos(yo, 1, otro, Vector3(24, 0.1, 100), Vector3(-90, 0.1, -40))
	yo.punto_mira = Vector3(24, 30, 0)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	var veces := 0
	var rapido := 0.0
	var alto := 0.0
	var antes := false
	for i in 600: # suelta y vuelve a tirar cuando empieza a caer
		yo.apuntar = yo.estado == Peleador.E.COLUMPIO or yo.velocity.y < 1.0
		await physics_frame
		var ahora := yo.estado == Peleador.E.COLUMPIO
		veces += int(ahora and not antes)
		antes = ahora
		yo.punto_mira = yo.pecho() + Vector3(0, 9, -30)
		rapido = maxf(rapido, yo.velocity.length())
		alto = maxf(alto, yo.global_position.y)
	revisar(veces >= 3 and rapido > 18.0 and yo.global_position.z < -20.0 and yo.vida == yo.vida_max, "se hamaca por la avenida: %d veces, %.0f m/s, llegó a %.0f m de alto y z %.0f" % [veces, rapido, alto, yo.global_position.z])
	yo.apuntar = false
	yo.correr = false
	yo.mover = Vector2.ZERO

	# El Colibrí: vuela, embiste, choca sin daño y tira rayos
	await _listos(yo, 2, otro, Vector3(24, 0.1, 60), Vector3(24, 0.1, 45))
	revisar(yo.arma == Armas.RAYOS, "tira rayos con las manos")
	yo.atacar = true
	await pasos(30)
	yo.atacar = false
	revisar(otro.vida <= 70, "los rayos pegan (%d)" % otro.vida)
	await _listos(yo, 2, otro, Vector3(24, 0.1, 60), Vector3(24, 0.1, 45))
	yo.apuntar = true
	await pasos(2)
	yo.apuntar = false
	revisar(otro.vida == 100 - roundi(Poderes.RAYO.dano * Armas.VERSUS), "el rayo fuerte saca lo que tiene que sacar (%d)" % otro.vida)
	await _listos(yo, 2, otro, Vector3(24, 0.1, 60), Vector3(24, 0.1, 20))
	yo.saltar = true
	await pasos(1)
	yo.saltar = false
	await pasos(10)
	yo.saltar = true
	await pasos(1)
	yo.saltar = false
	revisar(yo.volando, "salta de nuevo en el aire y vuela")
	yo.freno = true
	await pasos(60)
	yo.freno = false
	await pasos(30)
	var quieto := yo.global_position.y
	await pasos(40)
	revisar(quieto > 7.0 and absf(yo.global_position.y - quieto) < 0.3, "sube y se queda flotando a %.1f m" % quieto)
	yo.inclinacion = atan2(otro.pecho().y - yo.pecho().y, yo.global_position.z - otro.global_position.z)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	rapido = 0.0
	for i in 110:
		await physics_frame
		rapido = maxf(rapido, yo.velocity.length())
	revisar(rapido > 32.0 and otro.vida < 70, "lo embiste a %.0f m/s (vida %d)" % [rapido, otro.vida])
	yo.giro = PI * 0.5
	yo.inclinacion = 0.1
	await pasos(150)
	revisar(yo.vida == yo.vida_max, "choca contra todo y no le pasa nada")
	yo.inclinacion = 1.3
	await pasos(400)
	revisar(yo.global_position.distance_to(m.mapa.cupula.centro) < m.mapa.cupula.radio, "no se escapa de la cúpula")
	yo.correr = false
	yo.mover = Vector2.ZERO

	# Morir lo devuelve a la normalidad
	yo.danar(9999, Vector3.ZERO, null)
	await pasos(300)
	revisar(yo.vivo() and yo.poder == 0 and yo.vida == Peleador.VIDA_MAX and yo.escala < 1.2, "al morir vuelve a ser el de siempre")
	# Los bots también los agarran
	m.pausar_bots(false)
	m.peleadores[2].aparecer(Vector3(14, 0.2, 8.5))
	var bots := 0
	for i in 1500:
		await physics_frame
		for p in m.peleadores:
			bots = maxi(bots, p.poder if p != yo else 0)
	revisar(bots > 0, "los bots los usan")
	print("FALLAS: %d" % mal if mal else "TODO BIEN")
	quit(mal)

func _listos(yo: Peleador, n: int, otro: Peleador, a: Vector3, b: Vector3) -> void:
	yo.aparecer(a)
	otro.aparecer(b)
	yo.poner_poder(n)
	yo.apuntar = false
	yo.giro = 0.0
	yo.rumbo = 0.0
	yo.inclinacion = 0.0
	await pasos(30)
	yo.proteccion = 0.0
	otro.proteccion = 0.0
	yo.punto_mira = otro.pecho()
