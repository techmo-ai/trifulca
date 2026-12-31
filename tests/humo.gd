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

# Ruedas, choques, bici, helicóptero y paracaídas.
func _vehiculos(m, yo, otro) -> void:
	m.pausar_bots(true)
	var auto: Auto = m.auto
	m.reiniciar()
	for p in m.peleadores:
		if p != yo and p != otro:
			p.aparecer(Vector3(-28, 0.1, 28))
	otro.aparecer(Vector3(-28, 0.1, -28))
	# Cámara al manejar: libre, sin volver sola
	auto.subir(yo)
	for i in 60:
		m.jugador._process(1.0 / 60)
	revisar(absf(wrapf(yo.giro - auto.rumbo, -PI, PI)) < 0.05, "al subir, la vista queda hacia adelante")
	yo.giro += PI * 0.9 # como si girara el mouse
	yo.inclinacion = 0.3
	for i in 300:
		m.jugador._process(1.0 / 60)
	revisar(absf(wrapf(yo.giro - auto.rumbo - PI * 0.9, -PI, PI)) < 0.01 and yo.inclinacion == 0.3, "manejando se mira para atrás y la vista no vuelve sola")
	auto.rumbo += 0.5
	m.jugador._process(1.0 / 60)
	revisar(absf(wrapf(yo.giro - auto.rumbo - PI * 0.9, -PI, PI)) < 0.01, "la vista dobla junto con el auto")
	auto.bajar(yo)
	auto.reponer()
	m.jugador._process(1.0 / 60)
	# Rueda: hay que darle justo
	yo.aparecer(auto.global_position + Vector3(6, 0, -1.3))
	await cuadros(20)
	yo.punto_mira = auto.global_transform * Vector3(0.9, 0.95, 0.0)
	for tiro in 2:
		yo.espera_ataque = 0.0
		yo._disparar(Armas.LISTA[Armas.PISTOLA].merged({"dispersion": 0.0}, true))
	revisar(auto.pinchadas() == 0 and auto.vida < 300, "un tiro a la puerta no pincha")
	yo.punto_mira = auto.global_transform * auto.ruedas[1]
	for tiro in 2:
		yo._disparar(Armas.LISTA[Armas.PISTOLA].merged({"dispersion": 0.0}, true))
	revisar(auto.pinchadas() == 1 and auto.vida_rueda[1] <= 0, "dos tiros justo en la rueda la pinchan")
	auto.global_position = Vector3(20, 0.2, 26)
	auto.vida = 300
	auto.subir(yo)
	yo.mover = Vector2(0, 1)
	await cuadros(75)
	revisar(auto.rapidez > 12.0 and absf(wrapf(auto.rumbo, -PI, PI)) > 0.05, "pinchado se sigue manejando, pero tira para un costado (%.0f m/s, %.2f rad)" % [auto.rapidez, auto.rumbo])
	# Choque
	for caso in [300, 60]:
		if yo.auto:
			auto.bajar()
		auto.reponer()
		auto.vida = caso
		yo.vida = 100
		auto.global_position = Vector3(26, 0.2, 22)
		auto.subir(yo)
		auto.rapidez = 23.0
		var tics := 0
		while auto.vida == caso and tics < 170:
			await cuadros(1)
			tics += 1
		if caso == 300:
			revisar(auto.vida < 250 and auto.vida > 100 and yo.vida == 100, "chocar abolla el auto y no lastima al que maneja (auto %d)" % auto.vida)
		else:
			revisar(not auto.sano() and yo.auto == null, "un auto dañado explota al chocar")
	yo.mover = Vector2.ZERO
	# Bici
	var bici: Auto = m.autos.filter(func(a): return a is Bici)[0]
	yo.aparecer(Vector3(26, 0.1, 26))
	await cuadros(5)
	bici.global_position = Vector3(26, 0.1, 25)
	revisar(m.vehiculo_cerca(yo) == bici, "se puede subir a la bici")
	bici.rumbo = 0.0
	bici.subir(yo)
	yo.giro = 0.0
	yo.mover = Vector2(0, 1)
	await cuadros(50)
	revisar(bici.rapidez > 6.0 and yo.visible and yo.global_position.distance_to(bici.global_position) < 0.1, "la bici anda con la persona a la vista (%.1f m/s)" % bici.rapidez)
	yo.saltar = true
	var alto := 0.0
	for i in 40:
		await cuadros(1)
		alto = maxf(alto, yo.global_position.y)
	revisar(alto > 1.6 and alto < 2.3, "la bici salta alto (%.2f m, a pie son 1,5)" % alto)
	yo.agachar = true
	await cuadros(25)
	revisar((bici as Bici).willy > 0.5, "hace willy")
	yo.agachar = false
	yo.mover = Vector2.ZERO
	bici.global_position = Vector3(26, 0.1, 20)
	bici.rapidez = 0.0
	otro.aparecer(Vector3(18.5, 0.1, 21))
	await cuadros(10)
	otro.proteccion = 0.0
	yo.proteccion = 0.0
	yo.elegir_slot(2)
	yo.giro = -PI * 0.6
	yo.punto_mira = otro.pecho()
	yo.inclinacion = 0.0
	var h: Vector3 = otro.pecho() - yo.ojo()
	yo.giro = atan2(-h.x, -h.z)
	yo.inclinacion = atan2(h.y, Vector2(h.x, h.z).length())
	for w in [Armas.PISTOLA, Armas.SUBFUSIL, Armas.ESCOPETA, Armas.MINIGUN]:
		otro.aparecer(Vector3(18.5, 0.1, 21)) # la escopeta a veces lo tira lejos
		otro.proteccion = 0.0
		yo.recibir_arma(w, 9, 0, true)
		yo.espera_ataque = 0.0
		otro.vida = 100
		yo.atacar = true
		await cuadros(40 if w == Armas.MINIGUN else 20)
		yo.atacar = false
		revisar(otro.vida < 100 and yo.auto == bici, "en la bici dispara para el costado sin apuntar: %s (vida %d)" % [Armas.LISTA[w].nombre, otro.vida])
	otro.vida = 100
	otro.danar(10, Vector3.ZERO, null)
	yo.danar(10, Vector3.ZERO, otro)
	revisar(yo.vida < 100 and yo.auto == bici, "en la bici, los tiros le pegan a la persona (vida %d)" % yo.vida)
	# Lo bajan de una patada
	otro.aparecer(Vector3(26, 0.1, 23))
	otro.giro = 0.0
	await cuadros(10)
	otro.elegir_slot(1)
	otro.saltar = true
	otro.mover = Vector2(0, 1)
	await cuadros(6)
	otro.atacar = true
	await cuadros(2)
	otro.atacar = false
	otro.mover = Vector2.ZERO
	await cuadros(15)
	revisar(yo.auto == null and yo.estado == Peleador.E.CAIDO, "una patada lo baja de la bici")
	# Atropella con poco daño, y chocar no tira a nadie
	yo.aparecer(Vector3(26, 0.1, 26))
	await cuadros(5)
	bici.global_position = Vector3(26, 0.1, 26)
	bici.rumbo = 0.0
	bici.subir(yo)
	yo.mover = Vector2(0, 1)
	otro.aparecer(Vector3(26, 0.1, 18))
	otro.proteccion = 0.0
	otro.vida = 100
	await cuadros(75)
	revisar(otro.vida < 100 and otro.vida > 80, "la bici atropella con poco daño (vida %d)" % otro.vida)
	yo.vida = 100
	yo.proteccion = 0.0
	for caso in [[-PI / 2, 9.0, "de frente pero despacio"], [-PI / 2 + 0.9, 13.8, "a fondo pero de costado"]]:
		bici.global_position = Vector3(26, 0.1, 27)
		bici.rumbo = caso[0]
		bici.basis = Basis(Vector3.UP, bici.rumbo)
		yo.mover = Vector2.ZERO
		bici.rapidez = caso[1]
		await cuadros(30)
		revisar(yo.auto == bici and yo.vida == 100, "chocar %s no lo tira" % caso[2])
	yo.mover = Vector2(0, 1)
	bici.global_position = Vector3(26, 0.1, 27)
	bici.rumbo = -PI / 2
	bici.basis = Basis(Vector3.UP, bici.rumbo)
	bici.rapidez = 13.8
	await cuadros(30)
	revisar(yo.auto == bici and yo.vida == 100, "chocar a fondo tampoco lo tira ni le duele (vida %d)" % yo.vida)
	bici.bajar()
	yo.mover = Vector2.ZERO
	# Un bazucazo a un helicóptero en vuelo
	m.mapa.vehiculos = [[Auto.Clase.HELICOPTERO, Vector3(24, 0.1, 20), 0.0]]
	m._armar_vehiculos()
	var blanco: Helicoptero = m.autos[1]
	otro.aparecer(Vector3(24, 0.1, 26))
	yo.aparecer(Vector3(24, 0.1, -5))
	await cuadros(3)
	blanco.global_position = Vector3(24, 14, 18)
	blanco.subir(otro)
	yo.proteccion = 9.0
	yo.recibir_arma(Armas.BAZOOCA, 1, 2, true)
	yo.elegir_slot(Armas.LISTA[Armas.BAZOOCA].slot)
	for tiro in 3: # el misil se desvía un poco al azar
		if blanco.vida < 420:
			break
		yo.balas[Armas.BAZOOCA] = 1
		yo.apuntar = true # a 30 m, sin mira el misil se desvía y a veces pasa de largo
		await cuadros(30)
		var hv: Vector3 = blanco.global_position + Vector3.UP - yo.ojo()
		yo.giro = atan2(-hv.x, -hv.z)
		yo.inclinacion = atan2(hv.y, Vector2(hv.x, hv.z).length())
		yo.punto_mira = blanco.global_position + Vector3.UP
		yo.atacar = true
		await cuadros(2)
		yo.atacar = false
		yo.apuntar = false
		await cuadros(70)
	revisar(blanco.vida < 420 and otro.vida == 100, "la bazooca le pega al helicóptero en el aire (%d)" % blanco.vida)
	# Helicóptero
	m.mapa.vehiculos = [[Auto.Clase.HELICOPTERO, Vector3(24, 0.1, 20), 0.0]]
	m._armar_vehiculos()
	var heli: Helicoptero = m.autos[1]
	yo.aparecer(Vector3(26.5, 0.1, 20))
	otro.aparecer(Vector3(24, 0.1, -4))
	yo.giro = 0.0
	await cuadros(5)
	m.usar(yo)
	revisar(yo.auto == heli and not yo.visible, "sube al helicóptero")
	yo.freno = true
	await cuadros(190)
	yo.freno = false
	revisar(heli.global_position.y > 9.0, "despega (altura %.1f)" % heli.global_position.y)
	yo.mover = Vector2(0, 1)
	await cuadros(45)
	yo.mover = Vector2.ZERO
	revisar(heli.global_position.z < 17.5, "avanza (z %.1f)" % heli.global_position.z)
	await foto("heli")
	heli.velocity = Vector3.ZERO
	otro.aparecer(Vector3(heli.global_position.x, 0.1, heli.global_position.z - 14))
	await cuadros(10)
	otro.proteccion = 0.0
	var tenia: int = yo.balas[yo.arma]
	yo.atacar = true
	for i in 70:
		yo.punto_mira = otro.pecho()
		await cuadros(1)
	yo.atacar = false
	revisar(otro.vida < 100 and yo.balas[yo.arma] == tenia, "la minigun del helicóptero pega y no gasta balas (vida %d)" % otro.vida)
	otro.aparecer(Vector3(heli.global_position.x + 2, 0.1, heli.global_position.z - 4))
	await cuadros(10)
	otro.punto_mira = heli.global_position + Vector3.UP
	var vida_heli := heli.vida
	otro._disparar(Armas.LISTA[Armas.PISTOLA])
	revisar(heli.vida < vida_heli and yo.vida == 100, "un tiro de pistola le saca vida al helicóptero y no al piloto (%d)" % heli.vida)
	otro.aparecer(Vector3(-28, 0.1, -28))
	heli.danar(1000, otro)
	revisar(heli.cayendo and heli.sano() and yo.auto == heli, "sin vida no explota: queda sin control")
	var giro_antes := heli.rumbo
	await cuadros(25)
	revisar(absf(heli.rumbo - giro_antes) > 0.6 and heli.velocity.y < -2.0, "cae en picada girando")
	yo.vida = 100
	m.usar(yo)
	await cuadros(3)
	revisar(yo.paracaidas and yo.visible and yo.auto == null, "salta con paracaídas (altura %.1f)" % yo.global_position.y)
	await foto("paracaidas")
	var x: float = yo.global_position.x
	yo.global_position.y = maxf(yo.global_position.y, 9.0)
	yo.proteccion = 0.0
	yo.giro = 0.0
	yo.mover = Vector2(1, 0)
	yo.elegir_slot(2)
	tenia = yo.balas[Armas.PISTOLA]
	yo.atacar = true
	await cuadros(60)
	yo.atacar = false
	yo.mover = Vector2.ZERO
	revisar(yo.global_position.x > x + 3.0 and yo.balas[Armas.PISTOLA] < tenia and yo.velocity.y > -5.0, "el paracaídas se dirige y deja disparar (%.1f m)" % (yo.global_position.x - x))
	await cuadros(300)
	revisar(yo.is_on_floor() and not yo.paracaidas and yo.vida == 100, "aterriza sin lastimarse (vida %d)" % yo.vida)
	revisar(not heli.sano() and heli._roto and heli.is_on_floor(), "el helicóptero se estrella y queda roto en el piso (y %.1f)" % heli.global_position.y)
	m.poner_mapa(0)
	m.reiniciar()
	m.pausar_bots(true)

# Vehículos como cuerpos, fuego, chaleco, personajes repetidos y disparar caminando.
func _novedades(m, yo, otro) -> void:
	m.pausar_bots(true)
	m.reiniciar()
	for p in m.peleadores:
		if p != yo:
			p.aparecer(Vector3(-28, 0.1, 28))
	m.mapa.vehiculos = [[Auto.Clase.MILITAR, Vector3(26, 0.1, 10), 0.0]]
	m._armar_vehiculos()
	var a: Auto = m.auto
	var b: Auto = m.autos[1]
	# Choque entre dos
	a.global_position = Vector3(26, 0.1, 25)
	a.rumbo = 0.0
	b.global_position = Vector3(26, 0.1, 10)
	yo.aparecer(Vector3(24, 0.1, 27))
	await cuadros(5)
	a.subir(yo)
	yo.mover = Vector2(0, 1)
	a.rapidez = 18.0
	await cuadros(45)
	yo.mover = Vector2.ZERO
	await cuadros(20)
	revisar(b.global_position.z < 8.5 and a.vida < 300 and b.vida < 450 and a.global_position.z > b.global_position.z + 3.0, "un auto choca y empuja a otro (z %.1f, vidas %d y %d)" % [b.global_position.z, a.vida, b.vida])
	a.bajar()
	# Pararse encima y viajar
	a.reponer()
	a.global_position = Vector3(26, 0.1, 25)
	a.rumbo = 0.0
	a.basis = Basis.IDENTITY
	yo.aparecer(Vector3(26, 2.2, 25.4))
	await cuadros(30)
	revisar(yo.is_on_floor() and yo.sobre == a and yo.global_position.y > 1.3, "se para en el techo del auto (y %.2f)" % yo.global_position.y)
	otro.aparecer(Vector3(24, 0.1, 25))
	await cuadros(5)
	a.subir(otro)
	otro.mover = Vector2(0, 0.5)
	await cuadros(60)
	otro.mover = Vector2.ZERO
	revisar(a.global_position.z < 21.0 and yo.sobre == a and absf(yo.global_position.z - a.global_position.z - 0.4) < 0.3, "viaja parado en el techo (auto %.1f, persona %.1f)" % [a.global_position.z, yo.global_position.z])
	a.rapidez = 0.0
	a.bajar()
	# Explota: queda roto y negro, y se puede usar de cubierta
	yo.aparecer(Vector3(0, 0.1, 27))
	otro.aparecer(Vector3(-28, 0.1, 28))
	await cuadros(3)
	a.danar(999, yo)
	await cuadros(90)
	revisar(a._roto and a.visible and not a._forma.disabled and a._chasis.material_override == Auto._hollin and a.is_on_floor(), "el auto roto queda negro en el lugar")
	revisar(not a.cerca(yo) and m.rompibles.zonas.size() > 0, "al roto no se puede subir, y deja fuego en el piso")
	await foto("roto")
	var donde := a.global_position
	m.explotar(a.global_position + Vector3(2.5, 0.5, 0), 5.0, 90, yo)
	await cuadros(40)
	revisar(a.global_position.distance_to(donde) > 0.7, "una explosión corre al auto roto (%.1f m)" % a.global_position.distance_to(donde))
	m.rompibles.reiniciar()
	# Lanzallamas
	await poner(yo, otro, 5.0)
	yo.recibir_arma(Armas.LANZALLAMAS, 90, 90, true)
	yo.punto_mira = otro.pecho()
	yo.atacar = true
	await cuadros(25)
	yo.atacar = false
	await foto("lanzallamas")
	revisar(otro.quema > 0.0 and otro.vida < 100, "el lanzallamas lo prende fuego (vida %d)" % otro.vida)
	m.rompibles.reiniciar()
	otro.vida = 100
	otro.quema = 0.02
	await cuadros(115)
	var chico: int = 100 - otro.vida
	await cuadros(120)
	var grande: int = 100 - otro.vida - chico
	revisar(chico > 0 and grande > chico * 2, "si no rueda, se quema cada vez más (%d y después %d)" % [chico, grande])
	await foto("quemado")
	otro.rodar = true
	await cuadros(15)
	revisar(otro.quema <= 0.0 and otro.vivo(), "rodar lo apaga")
	await cuadros(30)
	otro.vida = 100
	m.rompibles._poner_zona(otro.global_position, 1.5, Rompibles.Z.FUEGO, yo, 3.0)
	await cuadros(60)
	revisar(otro.quema > 0.0 and m.rompibles.zonas.size() == 1, "pisar el fuego del piso lo prende")
	await cuadros(140)
	revisar(m.rompibles.zonas.is_empty(), "el fuego del piso se apaga a los segundos")
	otro.apagar()
	# Chaleco
	await poner(yo, otro, 5.0)
	m.objetos._agregar(Objetos.CHALECO, otro.global_position, otro.global_position, 0, 0, -1)
	await cuadros(45)
	revisar(otro.chaleco == Peleador.CHALECO_MAX, "se pone el chaleco al pasar")
	await foto("chaleco")
	otro.danar(40, Vector3.ZERO, yo, "bala")
	revisar(otro.vida == 100 and otro.chaleco == 35, "el chaleco frena las balas (chaleco %d)" % otro.chaleco)
	otro.danar(50, Vector3.ZERO, yo, "bala")
	revisar(otro.vida == 85 and otro.chaleco == 0, "cuando se gasta, pasa el resto (vida %d)" % otro.vida)
	otro.chaleco = 50
	otro.danar(10, Vector3.ZERO, yo, "bala", Peleador.M.CABEZA)
	revisar(otro.vida == 85 and otro.chaleco == 44, "el casco tapa la cabeza, y vale como un tiro al cuerpo (chaleco %d)" % otro.chaleco)
	# Golpes cruzados: gana el arma más fuerte, pegue quien pegue primero en la lista
	for par in [[Armas.BATE, Armas.PUNOS], [Armas.ESPADA, Armas.PUNOS], [Armas.HACHA, Armas.PUNOS], [Armas.ESPADA, Armas.BATE], [Armas.HACHA, Armas.BATE], [Armas.HACHA, Armas.ESPADA]]:
		for quien in [[yo, otro], [otro, yo]]:
			await poner(yo, otro, 1.6)
			for i in 2:
				var p: Peleador = quien[i]
				p.vida = 100
				p.chaleco = 0
				p.giro = 0.0 if p == yo else PI
				p.slots[1] = par[i]
				p.elegir_slot(1)
				p.espera_ataque = 0.0
				p._sigue = Peleador.PRIMER_GOLPE[par[i]]
				p.atacar = true
			await cuadros(3)
			yo.atacar = false
			otro.atacar = false
			await cuadros(27)
			revisar(quien[0].vida == 100 and quien[1].vida < 100, "pegan a la vez y %s le gana a %s (vidas %d y %d)" % [Armas.LISTA[par[0]].nombre, Armas.LISTA[par[1]].nombre, quien[0].vida, quien[1].vida])
	await poner(yo, otro, 1.6)
	yo.vida = 100
	yo.giro = 0.0
	otro.giro = PI
	yo.slots[1] = Armas.HACHA
	yo.elegir_slot(1)
	otro.slots[1] = Armas.PUNOS
	otro.elegir_slot(1)
	otro.espera_ataque = 0.0
	otro.atacar = true
	await cuadros(12)
	otro.atacar = false
	revisar(yo.vida < 100, "al que tiene hacha pero no está pegando, la piña le entra")
	yo.slots[1] = Armas.PUNOS
	await cuadros(30)
	# Disparar es caminando
	await poner(yo, otro, -20.0)
	yo.recibir_arma(Armas.RIFLE, 20, 60, true)
	yo.punto_mira = Vector3(1.5, 6, -20)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	await cuadros(25)
	var corria: float = yo.velocity.length()
	yo.atacar = true
	await cuadros(15)
	var tirando: float = yo.velocity.length()
	yo.saltar = true
	var tenia: int = yo.balas[Armas.RIFLE]
	await cuadros(12)
	revisar(corria > 8.0 and tirando < 3.6 and tirando > 2.5, "si dispara no corre: camina lento (%.1f y %.1f m/s)" % [corria, tirando])
	revisar(not yo.is_on_floor() and yo.balas[Armas.RIFLE] < tenia, "saltando puede disparar")
	yo.soltar_ordenes()
	yo.correr = false
	# Personajes repetidos
	var eran := [m.plantel[0].estilo, m.plantel[1].estilo]
	m.cambiar_lugar(0, "P1", 1)
	m.cambiar_lugar(1, "P1", 2)
	m.cambiar_lugar(2, "P1", 2)
	revisar(yo.estilo == "P1" and otro.estilo == "P1" and otro.nombre == "Tano" and m.peleadores[2].nombre == "Tano 2", "los personajes se pueden repetir (%s y %s)" % [otro.nombre, m.peleadores[2].nombre])
	m.cambiar_lugar(0, eran[0], 1)
	m.cambiar_lugar(1, eran[1], 2)
	m.poner_mapa(0)
	m.reiniciar()
	m.pausar_bots(true)

# Varios en un mismo vehículo, disparando todos.
func _pasajeros(m, yo, otro) -> void:
	m.pausar_bots(true)
	m.reiniciar()
	var p := [] # cuatro que viajan, y un blanco
	var estaban := []
	for k in 6:
		estaban.append(m.peleadores[k].activo)
		m.peleadores[k].poner_activo(true)
		if k != 1:
			p.append(m.peleadores[k])
	for q in m.peleadores:
		q.aparecer(Vector3(-28, 0.1, 28))
	m.mapa.vehiculos = [[Auto.Clase.BICI, Vector3(0, 0.1, 20), 0.0], [Auto.Clase.HELICOPTERO, Vector3(24, 0.1, 20), 0.0]]
	m._armar_vehiculos()
	var bici: Auto = m.autos[1]
	var heli: Helicoptero = m.autos[2]
	var auto: Auto = m.auto
	for caso in [[bici, 3], [auto, 4], [heli, 5]]:
		var v: Auto = caso[0]
		for k in caso[1]:
			p[k].aparecer(v.global_position + Vector3(2.0, 0, 0))
			p[k].recibir_arma(Armas.RIFLE, 30, 60, true)
			p[k].giro = 0.0
		await cuadros(3)
		for k in caso[1]:
			m.usar(p[k])
		revisar(v.conductor == p[0] and v.ocupantes().size() == caso[1] and p.slice(1, caso[1]).all(func(q): return q.auto == v and q.visible), "suben %d (%s) y se ve a los pasajeros" % [caso[1], v.nombre])
		if caso[1] < 5:
			p[caso[1]].aparecer(v.global_position + Vector3(2.0, 0, 0))
			m.usar(p[caso[1]])
			revisar(p[caso[1]].auto == null, "completo no deja subir a otro (%s)" % v.nombre)
			p[caso[1]].aparecer(Vector3(-28, 0.1, 28))
		p[0].mover = Vector2(0, 1) if v != heli else Vector2.ZERO
		p[0].freno = v == heli
		await cuadros(100 if v == heli else 40)
		p[0].mover = Vector2.ZERO
		p[0].freno = false
		revisar(p.slice(1, caso[1]).all(func(q): return q.global_position.distance_to(v.global_position) < 2.2) and v.global_position.distance_to(v.lugar) > 2.0, "viajan con el vehículo (%s)" % v.nombre)
		for k in caso[1]:
			if k == 0 and v.cerrado:
				continue # el que maneja, no dispara; el piloto usa la minigun
			for q in p:
				q.proteccion = 0.0
			otro.aparecer(v.global_position + Vector3(0, 0.3 if v != heli else -v.global_position.y + 0.1, -7))
			otro.proteccion = 0.0
			p[k].espera_ataque = 0.0
			p[k].punto_mira = otro.pecho()
			p[k].atacar = true
			for i in 20:
				p[k].punto_mira = otro.pecho()
				await physics_frame
			p[k].atacar = false
			revisar(otro.vida < 100, "el número %d le pega a un rival desde el vehículo (%s, vida %d)" % [k + 1, v.nombre, otro.vida])
		revisar(p.slice(0, caso[1]).all(func(q): return q.vida == 100 and q.auto == v) and v.vida == v.VIDA_MAX, "y no se lastiman entre ellos ni al vehículo (%s)" % v.nombre)
		if v == bici: # el misil de un pasajero no explota contra los suyos
			otro.aparecer(Vector3(-28, 0.1, 28))
			p[1].recibir_arma(Armas.BAZOOCA, 1, 0, true)
			p[1].punto_mira = v.global_position + Vector3(0, 9, 30)
			p[1].atacar = true
			await cuadros(12)
			p[1].atacar = false
			revisar(p.slice(0, 3).all(func(q): return q.vida == 100), "tira la bazooca por encima de los otros sin volarlos")
			m.misiles.reiniciar()
		# A un pasajero sí le pueden dar
		p[1].danar(30, Vector3.ZERO, otro)
		revisar(p[1].vida == 70 and p[1].auto == v, "a un pasajero le pueden dar (%s)" % v.nombre)
		if v == heli:
			m.usar(p[1])
			revisar(p[1].auto == null and p[1].paracaidas and not heli.cayendo, "un pasajero salta en paracaídas y el helicóptero sigue")
			m.usar(p[0])
			revisar(p[0].paracaidas and not heli.cayendo and heli.conductor == p[2] and not p[2].visible, "si salta el piloto, un pasajero toma los mandos")
			heli.danar(9999, otro)
			revisar(heli.cayendo, "derribado, cae con los que quedan")
			var tics := 0
			while heli.cayendo and tics < 600:
				await physics_frame
				tics += 1
			revisar(p.slice(2, 5).all(func(q): return not q.vivo()), "los que no saltaron mueren al estrellarse")
			continue
		m.usar(p[0])
		revisar(p[0].auto == null and v.conductor == p[1] and p[1].visible == not v.cerrado, "si baja el que maneja, sigue un pasajero (%s)" % v.nombre)
		if v == auto:
			v.danar(9999, otro)
			revisar(v.ocupantes().is_empty() and p[1].visible, "al explotar el auto quedan todos afuera")
		else:
			v.vaciar()
			revisar(v.ocupantes().is_empty() and p.all(func(q): return q.auto == null), "bajan todos (%s)" % v.nombre)
		for q in p:
			q.aparecer(Vector3(-28, 0.1, 28))
	# Por equipos: solo suben compañeros, y los bots amigos acompañan
	m.reiniciar()
	m.con_equipos = true
	for q in m.peleadores:
		q.aparecer(Vector3(-28, 0.1, 28))
	var eran: Array = m.peleadores.map(func(q): return q.equipo)
	for q in m.peleadores:
		q.equipo = 1
	otro.equipo = 2
	yo.aparecer(auto.global_position + Vector3(2, 0, 0))
	otro.aparecer(auto.global_position + Vector3(-2, 0, 0))
	m.usar(yo)
	m.usar(otro)
	revisar(auto.conductor == yo and otro.auto == null, "un rival no puede subirse con el otro equipo")
	p[1].aparecer(auto.global_position + Vector3(2, 0, 1))
	var b: Bot = m._bots[m.peleadores.find(p[1])]
	b._acompanar()
	revisar(p[1].auto == auto, "un bot compañero se sube a acompañar")
	auto.bajar(yo)
	b._acompanar()
	revisar(auto.ocupantes().is_empty(), "y baja si se queda sin quien maneje")
	m.con_equipos = false
	for k in m.peleadores.size():
		m.peleadores[k].equipo = eran[k]
	for k in 6:
		m.peleadores[k].poner_activo(estaban[k])
	m.poner_mapa(0)
	m.reiniciar()
	m.pausar_bots(true)

# Bots que manejan y misiles del helicóptero, en el mapa abierto.
func _choferes(m, yo, otro) -> void:
	m.poner_mapa(6)
	m.reiniciar()
	m.pausar_bots(true)
	for q in m.peleadores:
		q.aparecer(Vector3(0, 0.1, 150))
	while not m.rutas.lista:
		await physics_frame
	var auto: Auto = m.auto
	var k: int = m.peleadores.find(otro)
	var bot: Bot = m._bots[k]
	otro.aparecer(auto.global_position + Vector3(6, 0, 0))
	yo.aparecer(Vector3(125, 0.1, -10))
	bot.chofer._espera = 0.0
	bot.set_physics_process(true)
	var tics := 0
	while (otro.auto == null or otro.auto.rapidez < 9.0) and tics < 700:
		await physics_frame
		tics += 1
	revisar(otro.auto != null and otro.auto.conductor == otro and otro.auto.rapidez >= 9.0, "un bot busca un vehículo y sale a manejar (%.1f s)" % (tics / 60.0))
	tics = 0
	yo.proteccion = 0.0
	while yo.vivo() and tics < 1500:
		await physics_frame
		tics += 1
	revisar(not yo.vivo(), "y persigue a su rival hasta alcanzarlo (%.1f s)" % (tics / 60.0))
	bot.set_physics_process(false)
	m.reiniciar()
	var heli: Helicoptero = m.autos.filter(func(a): return a is Helicoptero)[0]
	heli.global_position = Vector3(0, 40, 90)
	yo.aparecer(heli.global_position)
	heli.subir(yo)
	heli.rumbo = 0.0
	yo.giro = 0.0
	await cuadros(4)
	yo.punto_mira = heli.canon() + Vector3(0, 0, -60)
	yo.apuntar = true
	await cuadros(3)
	revisar(m.misiles.lista.size() == 2 and heli.espera_misiles > 4.0, "clic derecho en el helicóptero: salen dos misiles")
	await cuadros(30)
	revisar(m.misiles.lista.size() == 2 and heli.vida == heli.VIDA_MAX, "hay que esperar para volver a tirarlos, y no lo lastiman")
	yo.apuntar = false
	m.misiles.reiniciar()
	m.poner_mapa(0)
	m.reiniciar()
	m.pausar_bots(true)

# Motos GP, máquinas de la obra y mochila cohete.
func _maquinas(m, yo, otro) -> void:
	m.poner_mapa(9)
	m.reiniciar()
	m.pausar_bots(true)
	for q in m.peleadores:
		q.aparecer(Vector3(0, 0.1, 30))
	await cuadros(5)
	var moto: MotoGP = m.autos[0]
	yo.aparecer(moto.global_position)
	moto.subir(yo)
	yo.giro = moto.rumbo
	yo.mover = Vector2(0, 1)
	var a_fondo := 0.0
	for i in 240:
		await physics_frame
		a_fondo = maxf(a_fondo, moto.rapidez * 3.6)
	revisar(a_fondo > 196.0 and a_fondo < 215.0, "la moto GP llega a doscientos (%.0f km/h)" % a_fondo)
	await cuadros(140)
	revisar(yo.auto == moto and yo.vida == 100, "y chocar de frente a fondo no te baja ni te lastima (vida %d)" % yo.vida)
	moto.bajar()
	yo.mover = Vector2.ZERO
	# Una vuelta entera, para el cronómetro
	yo.vida = 100
	yo.aparecer(Vector3(0, 0.1, 76))
	moto.reponer()
	moto.subir(yo)
	var reloj := Cronometro.new()
	var vueltas := 0
	for k in m.mapa.pista.size() * 2 + 20:
		moto.global_position = m.mapa.pista[k % m.mapa.pista.size()] + Vector3.UP * 0.1
		yo.global_position = moto.global_position
		vueltas += int(reloj.paso(0.25, yo, m.mapa))
	revisar(vueltas == 1 and absf(reloj.ultima - m.mapa.pista.size() * 0.25) < 1.0, "cuenta el tiempo de una vuelta (%d, %.1f s)" % [vueltas, reloj.ultima])
	moto.bajar(yo)
	# Mochila
	var coh: Cohete = m.autos.filter(func(a): return a is Cohete)[0]
	yo.aparecer(coh.global_position)
	await cuadros(3)
	coh.subir(yo)
	yo.giro = PI * 0.5
	yo.inclinacion = 0.0
	yo.freno = true
	await cuadros(50)
	yo.freno = false
	revisar(coh.global_position.y > 10.0 and coh.nafta < 1.0, "la mochila sube y gasta (%.1f m)" % coh.global_position.y)
	otro.aparecer(Vector3(-36, 5.1, 57))
	otro.proteccion = 0.0
	otro.vida = 100
	yo.mover = Vector2(0, 1)
	for i in 150:
		var d: Vector3 = otro.pecho() - yo.pecho()
		yo.giro = atan2(-d.x, -d.z)
		yo.inclinacion = atan2(d.y, Vector2(d.x, d.z).length())
		await physics_frame
		if otro.vida < 100:
			break
	revisar(otro.vida < 60 and yo.auto == coh, "volando como un misil embiste a otro (le deja %d)" % otro.vida)
	yo.inclinacion = 0.3
	yo.atacar = true
	await cuadros(50)
	revisar(coh.rapidez > 44.0, "con clic acelera más (%.0f m/s)" % coh.rapidez)
	yo.atacar = false
	yo.mover = Vector2.ZERO
	coh.bajar(yo)
	revisar(yo.paracaidas and yo.auto == null, "al sacársela en el aire abre el paracaídas")
	coh.reponer()
	yo.aparecer(coh.global_position)
	yo.vida = 100
	yo.proteccion = 0.0
	coh.subir(yo)
	coh.global_position = Vector3(-36, 3, 20)
	coh.nafta = 0.02
	yo.inclinacion = 0.0
	yo.mover = Vector2(0, 1)
	await cuadros(60)
	revisar(yo.auto == null and coh.conductor == null, "sin nafta se suelta sola")
	coh.reponer()
	yo.aparecer(coh.global_position)
	yo.vida = 100
	yo.proteccion = 0.0
	coh.subir(yo)
	coh.global_position = Vector3(-90, 2, 20)
	yo.giro = PI * 0.5 # contra el paredón del costado
	await cuadros(400)
	revisar(yo.vida == 100, "de cabeza contra una pared rebota y no se lastima (vida %d)" % yo.vida)
	if yo.auto:
		coh.bajar()
	yo.mover = Vector2.ZERO
	# Máquinas
	m.poner_mapa(8)
	m.reiniciar()
	m.pausar_bots(true)
	for q in m.peleadores:
		q.aparecer(Vector3(0, 0.1, 86))
	await cuadros(5)
	var blanco: Auto = m.autos[8]
	for k in [0, 2, 4]:
		var x: Pesada = m.autos[k]
		revisar(x.VIDA_MAX >= 1000, "%s: %d de vida" % [x.nombre, x.VIDA_MAX])
		x.global_position = Vector3(-60, 0.1, 54)
		x.rumbo = PI
		x.torre = PI
		blanco.reponer()
		blanco.global_position = Vector3(-60, 0.3, 61 if k < 4 else 68)
		otro.vida = 100
		otro.aparecer(Vector3(-58.6 if k < 4 else -60.6, 0.1, 59.5))
		otro.proteccion = 0.0
		yo.vida = 100
		yo.aparecer(Vector3(-56, 0.1, 54))
		x.subir(yo)
		yo.giro = PI
		await cuadros(5)
		yo.atacar = true
		yo.mover = Vector2(0, 1 if k == 4 else 0)
		await cuadros(120)
		yo.atacar = false
		yo.mover = Vector2.ZERO
		revisar(otro.vida < 30 and blanco.vida < blanco.VIDA_MAX * 0.7, "%s aplasta gente y autos (%d, %d)" % [x.nombre, otro.vida, blanco.vida])
		x.bajar(yo)
		x.reponer()
		await cuadros(5)
	m.poner_mapa(0)
	m.reiniciar()
	m.pausar_bots(true)

func boton(b: JoyButton, seg := 0) -> void:
	for apretado in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = apretado
		Input.parse_input_event(e)
		await cuadros(2 + (seg if apretado else 0))

func eje(a: JoyAxis, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = v
	Input.parse_input_event(e)

# Todo con joystick: menú, pelea y manejo.
func _joystick(m, yo, otro) -> void:
	var j: Mando = m.mando
	var antes := [j.modo, j.ayuda, m.numero_mapa]
	var menu: Menu = m.hud.menu
	m.poner_mapa(0)
	m.reiniciar()
	m.pausar_bots(true)
	m.jugador.set_physics_process(true)
	m.jugador.set_process(true)
	j.poner_modo(Mando.Modo.TECLADO)
	m.hud.cerrar_panel()
	await boton(JOY_BUTTON_DPAD_UP)
	revisar(not m.hud.panel_abierto() and not j.activo, "en modo teclado el joystick no hace nada")
	j.poner_modo(Mando.Modo.AUTO)
	await boton(JOY_BUTTON_DPAD_UP)
	revisar(m.hud.panel_abierto() and j.activo, "en automático alcanza con tocarlo, y la flecha de arriba abre el menú")
	menu.abrir("partida")
	await cuadros(3)
	var vistas := 0
	var todas := Menu.SECCIONES.size()
	for i in todas:
		await boton(JOY_BUTTON_RIGHT_SHOULDER)
		vistas += int(menu._paginas[Menu.SECCIONES.keys()[(i + 2) % todas]].visible)
	revisar(vistas == todas, "RB recorre todas las secciones (%d)" % vistas)
	# Se llega con la cruceta a todos los botones de cada sección
	var faltan := []
	for s in Menu.SECCIONES:
		menu.abrir(s)
		await cuadros(2)
		var hay := j._opciones()
		var llega := {menu.pestana(): true}
		var cola := [menu.pestana()]
		while cola:
			var de: Control = cola.pop_back()
			for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				j._sel = de
				j._ir(d)
				if not llega.has(j._sel):
					llega[j._sel] = true
					cola.append(j._sel)
		for c in hay:
			if not llega.has(c):
				faltan.append([s, c.text])
	revisar(faltan.is_empty(), "con la cruceta se llega a todo el menú %s" % [faltan])
	# Personalizar: cambia, intercambia el repetido, se guarda y vuelve a los de fábrica
	menu.abrir("controles")
	menu._ver_teclas(2)
	await cuadros(3)
	var casillas: Array = menu._de_botones.map(func(x): return x[0])
	var se_llega := {casillas[0]: true}
	var faltan_ver := [casillas[0]]
	while faltan_ver:
		var de: Control = faltan_ver.pop_back()
		for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			j._sel = de
			j._ir(d)
			if not se_llega.has(j._sel):
				se_llega[j._sel] = true
				faltan_ver.append(j._sel)
	revisar(casillas.all(func(x): return se_llega.has(x)), "con la cruceta se llega a todas las acciones para cambiar")
	j.fabrica()
	j._sel = casillas[Mando.PIE.keys().find("saltar")]
	await boton(JOY_BUTTON_A)
	var pidio: bool = j.espera.size() == 2
	eje(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await cuadros(2)
	eje(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await cuadros(2)
	revisar(pidio and j.pie.saltar == Mando.RT and j.pie.atacar == JOY_BUTTON_A and j.manejar == Mando.de_fabrica(Mando.MANEJO), "se cambia un botón y el que lo usaba se queda con el otro")
	var c := ConfigFile.new()
	c.load(Partida.OPCIONES)
	revisar(Mando.leer(c.get_value("joystick", "pie"), Mando.PIE) == j.pie and Mando.leer({"saltar": 0}, Mando.PIE) == Mando.de_fabrica(Mando.PIE), "queda guardado, y lo guardado a medias no rompe nada")
	m.hud.cerrar_panel()
	m.reiniciar()
	m.pausar_bots(true)
	for q in m.peleadores:
		q.aparecer(Vector3(-27, 0.1, 27))
	yo.aparecer(Vector3(0, 0.1, 20))
	await cuadros(20)
	eje(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await cuadros(8)
	eje(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	revisar(yo.global_position.y > 0.4, "con el botón cambiado, RT salta")
	await cuadros(50)
	yo.proteccion = 3.0
	await boton(JOY_BUTTON_BACK, 4)
	revisar(yo.vivo(), "un toque a Back no lo mata")
	await boton(JOY_BUTTON_BACK, 45)
	revisar(not yo.vivo(), "manteniendo Back se muere")
	await cuadros(140)
	revisar(yo.vivo() and yo.vida == 100, "y reaparece")
	menu.abrir("controles")
	menu._ver_teclas(2)
	j.fabrica()
	revisar(j.pie == Mando.de_fabrica(Mando.PIE), "vuelve a los de fábrica")
	menu.abrir("partida")
	await cuadros(2)
	var bots: int = m.cantidad_bots
	j._sel = menu.bots_mas if bots < 5 else menu.bots_menos
	await boton(JOY_BUTTON_A)
	revisar(absi(m.cantidad_bots - bots) == 1, "A aprieta el botón marcado")
	j._sel = menu.bots_menos if m.cantidad_bots > bots else menu.bots_mas
	await boton(JOY_BUTTON_A)
	menu.abrir("online")
	await cuadros(2)
	var campo: LineEdit = menu._direccion
	var decia := campo.text
	campo.text = ""
	j._sel = campo
	await boton(JOY_BUTTON_A)
	await cuadros(3)
	var tecla_1 := j._sel
	await boton(JOY_BUTTON_A)
	await boton(JOY_BUTTON_DPAD_RIGHT)
	await boton(JOY_BUTTON_A)
	revisar(tecla_1 is Button and campo.text == "12", "escribe con el teclado en pantalla (%s)" % campo.text)
	await boton(JOY_BUTTON_X)
	await boton(JOY_BUTTON_B)
	revisar(campo.text == "1" and m.hud.panel_abierto() and j._teclado == null, "X borra y B cierra solo el teclado")
	campo.text = decia
	await boton(JOY_BUTTON_START)
	revisar(m.hud.panel_abierto(), "Start no hace nada")
	await boton(JOY_BUTTON_B)
	revisar(not m.hud.panel_abierto(), "y B vuelve a jugar")
	m.pausar_bots(true)
	# Pelea
	m.reiniciar()
	for q in m.peleadores:
		q.aparecer(Vector3(-27, 0.1, 27))
	yo.aparecer(Vector3(0, 0.1, 20))
	yo.proteccion = 0.0
	yo.giro = 0.0
	yo.inclinacion = 0.0
	await cuadros(5)
	eje(JOY_AXIS_LEFT_Y, 0.12)
	await cuadros(10)
	revisar(yo.mover == Vector2.ZERO, "un stick gastado no mueve al personaje")
	eje(JOY_AXIS_LEFT_X, 1.0)
	eje(JOY_AXIS_LEFT_Y, 0.0)
	var x0: float = yo.global_position.x
	await cuadros(40)
	var lento: float = yo.velocity.length()
	await boton(JOY_BUTTON_LEFT_STICK)
	await cuadros(30)
	revisar(yo.global_position.x > x0 + 2.0 and yo.velocity.length() > lento * 1.2, "la palanca camina y L3 corre (%.1f y %.1f m/s)" % [lento, yo.velocity.length()])
	eje(JOY_AXIS_LEFT_X, 0.0)
	await cuadros(20)
	await boton(JOY_BUTTON_A)
	await cuadros(6)
	revisar(yo.global_position.y > 0.4, "A salta")
	await cuadros(60)
	await boton(JOY_BUTTON_RIGHT_STICK)
	await cuadros(6)
	var bajo: bool = yo.agachado
	await boton(JOY_BUTTON_RIGHT_STICK)
	await cuadros(6)
	revisar(bajo and not yo.agachado, "R3 agacha y levanta")
	eje(JOY_AXIS_RIGHT_X, 1.0)
	await cuadros(20)
	eje(JOY_AXIS_RIGHT_X, 0.0)
	await cuadros(2)
	revisar(yo.giro < -0.6 and yo.giro > -2.5, "la palanca derecha gira la vista (%.2f)" % yo.giro)
	yo.elegir_slot(1)
	await boton(JOY_BUTTON_RIGHT_SHOULDER)
	revisar(yo.slot == 2, "RB cambia de arma")
	eje(JOY_AXIS_TRIGGER_LEFT, 1.0) # hay joysticks que con el gatillo mandan también Start
	await boton(JOY_BUTTON_START)
	await cuadros(10)
	m.jugador.zoom = 0
	await boton(JOY_BUTTON_DPAD_RIGHT)
	revisar(yo.en_mira() and not m.hud.panel_abierto() and m.jugador.zoom == 1, "el gatillo izquierdo solo apunta, y la cruceta hace zoom")
	eje(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await cuadros(10)
	var viejo := Mando.de_fabrica(Mando.PIE)
	viejo.erase("menu")
	viejo.pistola = JOY_BUTTON_DPAD_UP
	viejo.saltar = JOY_BUTTON_X
	viejo.recargar = JOY_BUTTON_A
	var leido := Mando.leer(viejo, Mando.PIE)
	revisar(leido.menu == JOY_BUTTON_DPAD_UP and leido.pistola == Mando.NADA and leido.saltar == JOY_BUTTON_X, "lo personalizado en la versión anterior se conserva")
	# Puntería: con ayuda, moviéndose de costado, sigue al rival
	var error := [0.0, 0.0]
	for con in 2:
		j.ayuda = con == 1
		yo.aparecer(Vector3(0, 0.1, 20))
		otro.aparecer(Vector3(0, 0.1, 8))
		otro.proteccion = 0.0
		otro.vida = 100
		await cuadros(20)
		var d: Vector3 = otro.pecho() - m.jugador.camara.global_position
		yo.giro = atan2(-d.x, -d.z) + 0.05
		yo.inclinacion = asin(d.normalized().y)
		eje(JOY_AXIS_TRIGGER_LEFT, 1.0)
		eje(JOY_AXIS_LEFT_X, 0.4)
		await cuadros(35)
		d = otro.pecho() - m.jugador.camara.global_position
		error[con] = absf(wrapf(atan2(-d.x, -d.z) - yo.giro, -PI, PI))
		revisar(yo.apuntar, "LT apunta")
		eje(JOY_AXIS_LEFT_X, 0.0)
	revisar(error[1] < error[0] * 0.8, "la ayuda acompaña al rival (%.3f contra %.3f)" % [error[1], error[0]])
	var balas: int = yo.balas[yo.arma]
	eje(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await cuadros(10)
	eje(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	eje(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await cuadros(3)
	revisar(yo.balas[yo.arma] < balas and not yo.atacar and not yo.apuntar, "RT dispara")
	# Manejo
	otro.aparecer(Vector3(-27, 0.1, 27))
	var auto: Auto = m.auto
	auto.reponer()
	yo.aparecer(auto.global_position + auto.global_basis.x * 2.2)
	await cuadros(6)
	await boton(JOY_BUTTON_Y)
	await cuadros(4)
	revisar(yo.auto == auto, "Y sube al auto")
	eje(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await cuadros(30)
	var iba := auto.rapidez
	eje(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	eje(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await cuadros(60)
	revisar(iba > 3.0 and auto.rapidez < iba - 3.0, "RT acelera y LT frena (%.1f y %.1f m/s)" % [iba, auto.rapidez])
	eje(JOY_AXIS_TRIGGER_LEFT, 0.0)
	revisar(j.t("Clic: disparar   E: bajar") == "%s: disparar   %s: bajar" % [j.botones().RB, j.botones().Y], "los carteles nombran los botones del joystick")
	await boton(JOY_BUTTON_Y)
	tecla(KEY_SHIFT)
	revisar(not j.activo and j.t("E: subir") == "E: subir", "al tocar el teclado vuelve al teclado")
	yo.soltar_ordenes()
	j.poner_modo(antes[0])
	j.ayuda = antes[1]
	m.guardar_opciones()
	m.jugador.set_physics_process(false)
	m.poner_mapa(0)
	m.reiniciar()
	m.pausar_bots(true)

func _agua(m, yo, otro) -> void:
	m.poner_mapa(7)
	m.reiniciar()
	m.pausar_bots(true)
	for q in m.peleadores:
		q.aparecer(Vector3(0, 1.3, -88))
	for q in [yo, otro]:
		q.recibir_arma(Armas.PISTOLA, 12, 60, true)
	yo.aparecer(Vector3(-36, 3.0, 60))
	otro.aparecer(Vector3(-36, 0.0, 54))
	await cuadros(130)
	yo.proteccion = 0.0
	otro.proteccion = 0.0
	revisar(yo.nadando and absf(yo.hondura() - 1.4) < 0.15 and yo.vida == 100, "cae al agua sin lastimarse y flota (%.2f m)" % yo.hondura())
	yo.giro = 0.0
	yo.punto_mira = otro.global_position + Vector3.UP * 1.3
	yo.atacar = true
	await cuadros(20)
	yo.atacar = false
	revisar(otro.vida < 100, "nadando dispara con la pistola")
	otro.vida = 100
	otro.agachar = true
	await cuadros(90)
	revisar(otro.sumergido(), "agachado se sumerge (%.1f m)" % otro.hondura())
	yo.punto_mira = otro.global_position + Vector3.UP * 1.3
	yo.atacar = true
	await cuadros(20)
	yo.atacar = false
	revisar(otro.vida == 100, "bajo el agua no le llegan las balas")
	otro.aire = 0.05
	await cuadros(80)
	revisar(otro.vida < 100 and otro.vivo(), "sin aire empieza a ahogarse (vida %d)" % otro.vida)
	otro.agachar = false
	await cuadros(150)
	revisar(not otro.sumergido() and otro.hondura() < 1.6, "al soltar vuelve a la superficie")
	yo.aparecer(Vector3(-27, -1.4, 58))
	yo.giro = 0.0
	yo.mover = Vector2(0, 1)
	for i in 120:
		await physics_frame
		if yo.global_position.y > 0.6 and yo.is_on_floor():
			break
	revisar(yo.global_position.y > 0.6, "del agua se trepa al muelle (%.1f m)" % yo.global_position.y)
	yo.mover = Vector2.ZERO
	# Embarcaciones
	var por := func(c: int) -> Auto: return m.autos.filter(func(a): return a.clase == c)[0]
	var moto: Auto = por.call(Auto.Clase.MOTO_AGUA)
	moto.global_position = Vector3(-60, 0, 100)
	yo.aparecer(moto.global_position + Vector3(1.5, -1.4, 0))
	yo.pide_auto = true
	await cuadros(3)
	revisar(yo.auto == moto and yo.visible, "sube nadando a la moto de agua")
	moto.rumbo = 0.0
	yo.mover = Vector2(0, 1)
	await cuadros(100)
	revisar(moto.rapidez > 18.0 and absf(moto.global_position.y) < 0.4, "va rápido sobre el agua (%d km/h)" % (moto.rapidez * 3.6))
	yo.saltar = true
	await cuadros(14)
	revisar(moto.global_position.y > 1.0, "y salta (%.1f m)" % moto.global_position.y)
	yo.mover = Vector2.ZERO
	yo.auto.bajar(yo)
	var todos: Array = m.peleadores.filter(func(p): return p.activo)
	for c in [[Auto.Clase.LANCHA, 4], [Auto.Clase.YATE, 6], [Auto.Clase.YATE_GRANDE, 6]]:
		var b: Auto = por.call(c[0])
		b.global_position = Vector3(-60, 0, 100)
		b.rumbo = 0.0
		var lugares := 1 + b.asientos.size()
		for p in todos:
			b.subir(p)
		revisar(lugares == c[1] and b.ocupantes().size() == mini(lugares, todos.size()), "en %s entran %d" % [b.nombre, lugares])
		b.conductor.mover = Vector2(0, 1)
		var z := b.global_position.z
		await cuadros(150)
		revisar(z - b.global_position.z > 6.0 and absf(b.global_position.y) < 0.3, "y navega (%.0f m en 2,5 s)" % (z - b.global_position.z))
		if b.torretas:
			var t: Peleador = b.pasajeros[0]
			var blanco: Auto = m.autos.filter(func(a): return a.clase == Auto.Clase.LANCHA)[1]
			blanco.global_position = b.global_position + Vector3(25, 0, 0)
			t.punto_mira = blanco.global_position + Vector3.UP * 0.2
			t.giro = -PI / 2
			t.atacar = true
			await cuadros(40)
			t.atacar = false
			revisar(blanco.vida < blanco.VIDA_MAX, "la ametralladora fija le pega a una lancha (vida %d)" % blanco.vida)
		b.vaciar()
	var grande: Auto = por.call(Auto.Clase.YATE_GRANDE)
	for p in todos:
		p.soltar_ordenes()
		p.aparecer(Vector3(0, 1.3, -88))
	grande.reponer()
	grande.global_position = Vector3(-60, 0, 100)
	otro.aparecer(grande.global_position)
	grande.subir(otro)
	yo.aparecer(grande.global_transform * Vector3(0, 1.8, 1.0))
	otro.mover = Vector2(0.3, 1)
	await cuadros(10)
	var l0 := grande.to_local(yo.global_position)
	await cuadros(150)
	revisar(grande.to_local(yo.global_position).distance_to(l0) < 0.6 and grande.rapidez > 4.0, "se puede estar parado en la sala mientras navega (se corrió %.2f m)" % grande.to_local(yo.global_position).distance_to(l0))
	otro.mover = Vector2.ZERO
	grande.rapidez = 0.0
	await cuadros(60)
	yo.aparecer(grande.global_transform * Vector3(0, -1.4, 13.2))
	yo.giro = grande.rumbo
	yo.mover = Vector2(0, 1)
	await cuadros(260)
	revisar(grande.to_local(yo.global_position).y > 1.5, "se aborda nadando por atrás y se sube a cubierta (%.1f m)" % grande.to_local(yo.global_position).y)
	yo.mover = Vector2.ZERO
	grande.danar(9999, yo)
	await cuadros(400)
	revisar(grande.global_position.y < -1.5, "destruido, se hunde")
	for p in todos:
		p.soltar_ordenes()
	m.poner_mapa(0)
	m.reiniciar()
	m.pausar_bots(true)

func _codigos(m) -> void:
	var varios := {}
	for k in 200:
		varios[Puerta.nuevo_codigo()] = true
	revisar(varios.size() == 200 and varios.keys().all(func(c): return c.length() == 11 and Puerta.es_codigo(c) and Puerta.es_codigo(" " + c.to_lower().replace("-", " "))), "los códigos salen distintos y se entienden como los escriban")
	var bien := Puerta.nuevo_codigo().replace("-", "")
	var pasan := 0
	for k in 10: # una letra mal escrita se nota
		for l in Puerta.LETRAS:
			if l != bien[k] and Puerta.es_codigo(bien.left(k) + l + bien.substr(k + 1)):
				pasan += 1
	revisar(pasan <= 8, "un código con una letra mal no sirve (se escapan %d de 310)" % pasan)
	revisar(not Puerta.es_codigo("192.168.0.5") and not Puerta.es_codigo("localhost"), "una dirección común no se toma por código")
	# El código de esta PC es siempre el mismo, y las partidas de los amigos quedan con un botón
	var menu: Menu = m.hud.menu
	var antes := menu.amigos.duplicate(true)
	menu.amigos = []
	var ana := Puerta.nuevo_codigo()
	menu.recordar(ana, "Ana")
	menu.recordar(Puerta.nuevo_codigo(), "Beto")
	menu.recordar(ana, "Anita")
	menu.recordar(menu.mio, "Yo")
	menu.recordar("", "Nadie")
	var otra: Partida = load("res://main.tscn").instantiate() # como si se volviera a abrir el juego
	root.add_child(otra)
	await cuadros(3)
	var nuevo: Menu = otra.hud.menu
	revisar(Puerta.es_codigo(menu.mio) and nuevo.mio == menu.mio and nuevo.mio in nuevo._codigo.text, "al volver a abrir el juego, el código es el mismo")
	revisar(nuevo.amigos.map(func(a): return a[1]) == ["Anita", "Beto"] and nuevo._de_amigos.get_child_count() == 2, "recuerda las partidas de los amigos, sin repetir %s" % str(nuevo.amigos.map(func(a): return a[1])))
	otra.queue_free()
	await cuadros(3)
	menu.amigos = antes
	menu._guardar_datos()
	menu._ver_amigos()
	revisar(not ["10.0.0.1", "192.168.1.1", "100.70.1.1", "172.20.0.1", ""].any(Puerta.es_publica) and Puerta.es_publica("181.45.7.230"), "distingue una conexión compartida")
	revisar(m.red.unirse("ABCDE-FGHJX", "x") != "", "avisa si el código está mal")
	var llave := "x".sha256_buffer()
	var sobre := Encuentro.cifrar(llave, {"afuera": [["181.45.7.230", 40000], ["ñandú", 5], ["1.2.3.4", 99999]]})
	revisar(Encuentro.direcciones(Encuentro.descifrar(llave, sobre), "afuera") == [["181.45.7.230", 40000]], "la dirección viaja cifrada, y lo mal escrito se descarta")
	sobre[40] = sobre[40] ^ 1
	revisar(Encuentro.descifrar(llave, sobre).is_empty() and Encuentro.descifrar("y".sha256_buffer(), sobre).is_empty(), "un sobre tocado o de otro código no se abre")
	# Respuestas de ejemplo de la norma (RFC 5769)
	var cab := "0101003c2112a442b7e7a701bc34d686fa87dfae"
	revisar(Encuentro.leer_respuesta((cab + "002000080001a147e112a643").hex_decode()) == ["192.0.2.1", 32853], "entiende cómo se ve la PC desde internet")
	var v6 := Encuentro.leer_respuesta((cab + "002000140002a1470113a9faa5d3f179bc25f4b5bed2b9d9").hex_decode())
	revisar(v6.size() == 2 and v6[0] == "2001:db8:1234:5678:11:2233:4455:6677" and v6[1] == 32853, "también con direcciones nuevas (%s)" % str(v6))
	var f := PackedFloat32Array([0.0, -1.0, 3.14159, -142.337, 4095.0, 4096.0, 4097.0, 65535.0, 0.5, -0.0312])
	var g := Red._estirar(Red._apretar(f))
	revisar(range(f.size()).all(func(i): return absf(f[i] - g[i]) < 0.001) and int(g[7]) == 65535 and g[1] == -1.0, "los mensajes apretados llegan iguales")

func _initialize() -> void:
	_correr()

func _correr() -> void:
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	m.risas = 0.0 # las muertes graciosas se prueban en risas.gd
	await physics_frame
	m.elegir_mapa(0) # las medidas de esta prueba son del Patio
	await cuadros(30)
	var solo := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--solo="):
			solo = a.trim_prefix("--solo=")
	if solo:
		m.hud.cerrar_panel()
		m.jugador.set_physics_process(false)
		await call("_" + solo, m, m.peleadores[0], m.peleadores[1])
		print("FALLAS: %d" % fallas)
		quit(1 if fallas else 0)
		return
	await foto("1_ayuda")
	var yo = m.peleadores[0]
	var otro = m.peleadores[1]
	revisar(yo.is_on_floor(), "el jugador se apoya en el piso")
	var x: Button = m.hud.menu.x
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
	m.hud.abrir_menu()
	while m.cantidad_bots != 0:
		m.hud.menu.bots_menos.pressed.emit()
	revisar(m.peleadores.filter(func(p): return p.activo).size() == 1, "con 0 bots queda solo el jugador")
	m.hud.menu.abrir("personajes")
	revisar(m.hud.menu.filas.filter(func(f): return f.fila.visible).size() == 1, "sin bots, en Personajes aparece solo el jugador")
	while m.cantidad_bots != 3:
		m.hud.menu.bots_mas.pressed.emit()
	revisar(m.peleadores.filter(func(p): return p.activo).size() == 4, "con 3 bots son 4 en total")
	var nivel_antes: int = m.dificultad
	m.hud.menu.niveles[(nivel_antes + 1) % 3].pressed.emit()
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
		var lejos_fov: float = m.jugador.camara.fov
		m.jugador.zoom = 0
		m.jugador.acercar(1)
		m.jugador.acercar(1)
		await cuadros(10)
		revisar(absf(tan(deg_to_rad(lejos_fov) * 0.5) / tan(deg_to_rad(m.jugador.camara.fov) * 0.5) - 4.0) < 0.05 and m.jugador.lentitud() < 0.2 and m.hud._reticula.visible, "zoom x4 con la mira a la vista (fov %.1f)" % m.jugador.camara.fov)
		yo.atacar = true
		await cuadros(1)
		yo.atacar = false
		var d: int = Armas.LISTA[caso[0]].dano
		var saca := d * Armas.VERSUS * (Armas.CABEZA_VERSUS if caso[2] == 0.0 else 1.0)
		revisar(otro.vida == 100 - roundi(saca), "el tiro va justo al centro de la mira, a %d m (vida %d)" % [caso[1], otro.vida])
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
	revisar(otro.estado == Peleador.E.MONTADO and tics < 9, "el misil llega rápido y se lo lleva (%.2f s)" % (tics / 60.0))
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
	revisar(otro.agachado and otro._forma.shape.height < 1.3, "agacharse achica el cuerpo")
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
	for alto in [6.0, 10.0]:
		await poner(yo, otro, 9.0)
		yo.global_position.y = alto
		yo._pico = alto
		await cuadros(90)
		revisar(yo.vida == 100 if alto < 7.0 else yo.vida < 80, "caer de %.1f m deja vida %d" % [alto, yo.vida])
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
	await cuadros(16) # recién disparó: todavía no puede correr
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
	# Sin pared atrás: se sube por los dos lados y no se la traspasa
	for lado in [1.0, -1.0]:
		m.mapa.escaleras.clear()
		m.mapa.escalera(Vector3(0, 0, 20), 3, Vector3.FORWARD)
		await cuadros(3)
		yo.aparecer(Vector3(0, 0.1, 19.6 + 1.6 * lado))
		yo.giro = 0.0 if lado > 0 else PI
		yo.mover = Vector2(0, 1)
		var alto_max := 0.0
		var paso_abajo := false
		for i in 70:
			await physics_frame
			alto_max = maxf(alto_max, yo.global_position.y)
			paso_abajo = paso_abajo or ((yo.global_position.z - 19.6) * lado < 0.0 and yo.global_position.y < 2.0 and alto_max < 2.5)
		yo.soltar_ordenes()
		revisar(alto_max > 2.8 and not paso_abajo, "escalera sin pared, lado %d: sube a %.1f m y no la traspasa" % [lado, alto_max])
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
	# Auto. Sin cajas del cielo: si cae una justo adelante, el auto choca con ella (se prueban en cajas.gd)
	m.objetos.lista = m.objetos.lista.filter(func(o): return not o.tipo in Objetos.CAJAS)
	m.objetos.cambio()
	m.objetos._t_caja = 9999.0
	yo.aparecer(m.auto.global_position + Vector3(-2, 0, 0))
	otro.aparecer(m.auto.global_position + Vector3(0, 0, -14))
	await cuadros(70)
	m.auto.subir(yo)
	yo.proteccion = 0.0
	yo.danar(50, Vector3.ZERO, null)
	revisar(yo.vida == 100 and m.auto.vida == 250, "adentro del auto, todo el daño es para el auto (vida %d, auto %d)" % [yo.vida, m.auto.vida])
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
	revisar(not m.auto.sano() and m.auto.visible and m.auto._roto and otro.vida < 100, "el auto explota, queda roto y lastima al que está cerca (vida %d)" % otro.vida)
	m.auto._vuelve = -41.0 # con alguien al lado espera más
	await cuadros(2)
	revisar(not m.auto._roto and m.auto.vida == 300, "el auto vuelve entero")
	await _codigos(m)
	await _pelea(m, yo, otro)
	await _vehiculos(m, yo, otro)
	await _novedades(m, yo, otro)
	await _pasajeros(m, yo, otro)
	await _choferes(m, yo, otro)
	await _maquinas(m, yo, otro)
	await _joystick(m, yo, otro)
	await _agua(m, yo, otro)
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
	for s in Sonidos.LISTA.keys().filter(func(x): return not x in ["aviso", "gancho", "motosierra", "rugido", "triunfo", "laser", "ballesta", "alarma", "chillido", "quejido", "propulsor", "gravedad", "confeti", "muu", "oinc", "gallina", "desinfle", "silbido", "campanita", "resorte", "trompo", "ritmo"]): # esos son de la campaña, y los de muertes graciosas y bailes se prueban en risas.gd
		revisar(m.sonidos.veces.get(s, 0) > 0, "suena: %s (%d)" % [s, m.sonidos.veces.get(s, 0)])
	# Música: el menú, cada mapa y la campaña tienen la suya
	revisar(Sonidos.DE_MAPA.size() == Mapa.LISTA.size() and Sonidos.DE_MAPA.all(func(x): return Sonidos.MUSICAS.has(x)), "cada mapa tiene su música")
	m.hud.cerrar_panel()
	await cuadros(30)
	var del_mapa: String = m.sonidos.suena
	revisar(del_mapa == Sonidos.DE_MAPA[m.numero_mapa] and m.sonidos._musica.playing, "suena la del mapa (%s)" % del_mapa)
	m.hud.menu.abrir("partida")
	await cuadros(3)
	revisar(m.sonidos.suena == "menu" and m.sonidos._musica.volume_db > Sonidos.MUSICA_MAPA_DB, "al abrir el menú suena la del menú")
	m.hud.cerrar_panel()
	await cuadros(3)
	revisar(m.sonidos.suena == del_mapa and m.sonidos._por_donde.has(del_mapa), "al cerrarlo sigue la del mapa")
	var otro_mapa: int = (m.numero_mapa + 1) % Mapa.LISTA.size()
	m.poner_mapa(otro_mapa)
	await cuadros(3)
	revisar(m.sonidos.suena == Sonidos.DE_MAPA[otro_mapa], "al cambiar de mapa cambia la música")
	var con: bool = Sonidos.con_musica
	m.sonidos.poner_musica(false)
	await cuadros(3)
	revisar(m.sonidos._musica == null, "se puede apagar")
	m.sonidos.poner_musica(true)
	await cuadros(3)
	revisar(m.sonidos._musica != null, "y volver a prender")
	var hechas: int = m.campana.hechas
	var guardada: Array = m.campana.guardada.duplicate()
	m.campana.empezar(0)
	await cuadros(10)
	var de_campana: String = m.sonidos.suena
	m.hud.menu.abrir("campana")
	await cuadros(3)
	revisar(de_campana == m.campana.estado.musica and not de_campana in Sonidos.DE_MAPA and m.sonidos.suena == de_campana, "en la campaña manda la historia (%s)" % de_campana)
	m.hud.cerrar_panel()
	m.campana.salir()
	await cuadros(3)
	revisar(m.sonidos.suena in Sonidos.DE_MAPA, "al salir de la campaña vuelve la del mapa (%s)" % m.sonidos.suena)
	m.campana.hechas = hechas
	m.campana.guardada = guardada
	m.campana._guardar()
	Sonidos.con_musica = con
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)
