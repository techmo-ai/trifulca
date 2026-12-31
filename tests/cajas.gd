extends SceneTree
# Cajas del cielo, casco, daño de los tiros y retroceso de la minigun. godot --headless --fixed-fps 60 --path . -s tests/cajas.gd
var m: Partida
var fallas := 0
var yo: Peleador
var otro: Peleador

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	fallas += int(not ok)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func _poner(p: Peleador, pos: Vector3, giro := 0.0) -> void:
	p.soltar_ordenes()
	p.aparecer(pos)
	p.giro = giro
	p.rumbo = giro
	p.inclinacion = 0.0
	await pasos(15)
	p.proteccion = 0.0

func _cajas() -> Array:
	return m.objetos.lista.filter(func(o): return o.tipo in Objetos.CAJAS)

func _una(cual: int, pos: Vector3, alto := 0.0) -> Dictionary:
	m.objetos._agregar(Objetos.CAJAS[cual], pos, pos + Vector3.UP * alto, Objetos.VIDA_CAJA, 0, -2)
	m.objetos.cambio()
	return m.objetos.lista[-1]

func _tiro(w: int, cabeza: bool) -> int:
	otro.vida = 100
	otro.chaleco = 0
	otro._empuje = Vector3.ZERO
	otro.velocity = Vector3.ZERO
	yo.recibir_arma(w, 9, 0, true)
	yo.punto_mira = otro.pecho() + Vector3.UP * (0.62 if cabeza else -0.1)
	yo._tirar(Armas.LISTA[w].merged({"dispersion": 0.0}, true), yo.ojo(), (yo.punto_mira - yo.ojo()).normalized(), yo.ojo(), 0.0, 0.0)
	return 100 - otro.vida

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await pasos(2)
	m.jugador.set_physics_process(false)
	seed(5)
	m.elegir_mapa(0)
	await pasos(5)
	m.pausar_bots(true)
	m.hud.cerrar_panel()
	yo = m.local
	otro = m.peleadores[1]
	for i in range(2, mini(m.peleadores.size(), m.mapa.apariciones.size())):
		m.peleadores[i].aparecer(m.mapa.apariciones[i])
	revisar(_cajas().size() == 3, "la partida arranca con 3 cajas en el aire")
	revisar(not m.objetos.lista.any(func(o): return o.tipo < Objetos.BOTIQUIN), "no hay armas sueltas en el mapa")
	await pasos(60 * 60)
	revisar(_cajas().size() == Objetos.TOPE_CAJAS, "nunca hay más de %d (%d)" % [Objetos.TOPE_CAJAS, _cajas().size()])
	# De qué calidad salen
	var cuenta := [0, 0, 0, 0]
	for k in 600:
		m.objetos.lista.clear()
		m.objetos._tirar_caja()
		cuenta[m.objetos.lista[0].tipo - 110] += 1
	revisar(cuenta[0] > cuenta[1] and cuenta[1] > cuenta[2] and cuenta[2] > cuenta[3] and cuenta[3] > 10, "las mejores salen menos %s" % str(cuenta))
	m.objetos.lista.clear()
	m.objetos.cambio()
	# Cae, se rompe a golpes y trae algo de su calidad
	await _poner(yo, Vector3(0, 0.1, 22))
	var caja := _una(3, Vector3(0, 0, 20.4), 11.0)
	await pasos(20)
	var alto: float = m.objetos._vistas[caja.id].position.y
	await pasos(60)
	revisar(alto > 5.0 and absf(m.objetos._vistas[caja.id].position.y) < 0.01, "cae del cielo (%.1f m y después al piso)" % alto)
	yo.elegir_slot(1)
	var golpes := 0
	while caja in m.objetos.lista and golpes < 12:
		golpes += 1
		yo.atacar = true
		await pasos(4)
		yo.atacar = false
		await pasos(36)
	revisar(golpes <= 5, "se rompe a piñas (%d golpes)" % golpes)
	revisar(yo.slots[3] in Objetos.CALIDAD[3].trae or m.objetos.lista.any(func(o): return o.tipo in Objetos.CALIDAD[3].trae), "la dorada trae una de las mejores")
	# A tiros
	m.objetos.lista.clear()
	await _poner(yo, Vector3(0, 0.1, 24))
	caja = _una(0, Vector3(0, 0, 19))
	await pasos(5)
	var tiros := 0
	while caja in m.objetos.lista and tiros < 12:
		tiros += 1
		yo.balas[Armas.PISTOLA] = 9
		yo._tirar(Armas.LISTA[Armas.PISTOLA], yo.pecho(), (Vector3(0, 0.6, 19) - yo.pecho()).normalized(), yo.pecho(), 0.0, 0.0)
	revisar(tiros == 3, "se rompe a tiros (%d de pistola)" % tiros)
	caja = _una(1, Vector3(0, 0, 19))
	await pasos(5)
	m.explotar(Vector3(1, 0.5, 19), 6.0, 80, yo)
	revisar(not caja in m.objetos.lista, "una explosión la rompe")
	# Los bots también
	m.objetos.lista.clear()
	m.objetos.cambio()
	await _poner(yo, Vector3(-26, 0.1, 27))
	await _poner(otro, Vector3(0, 0.1, 26))
	caja = _una(1, Vector3(0, 0, 21))
	for b in m.find_children("*", "", false, false):
		if b is Bot and b.p == otro:
			b.process_mode = Node.PROCESS_MODE_INHERIT
			b.set_physics_process(true)
	m.pausar_bots(false)
	for i in range(2, m.peleadores.size()):
		m.peleadores[i].activar(false)
	yo.activar(false)
	var t := 0
	while caja in m.objetos.lista and t < 900:
		t += 1
		await physics_frame
	revisar(t < 900, "un bot va y la rompe (%.1f s)" % (t / 60.0))
	m.pausar_bots(true)
	yo.activar(true)
	m.objetos.lista.clear()
	m.objetos.cambio()
	# Daño de los tiros
	await _poner(yo, Vector3(0, 0.1, 26))
	await _poner(otro, Vector3(0, 0.1, 20), PI)
	var saca := {}
	for w in [Armas.PISTOLA, Armas.SUBFUSIL, Armas.RIFLE, Armas.BALLESTA, Armas.LASER]:
		saca[Armas.LISTA[w].nombre] = [_tiro(w, false), _tiro(w, true)]
	revisar(saca["Pistola"] == [10, 16] and saca["Rifle"] == [12, 19] and saca["Ballesta"][1] < 50 and saca["Rifle láser"][0] == 3, "lo que saca cada tiro, al cuerpo y a la cabeza: %s" % str(saca))
	otro.vida = 100
	otro.chaleco = 75
	yo._tirar(Armas.LISTA[Armas.BALLESTA], yo.ojo(), (otro.pecho() + Vector3.UP * 0.62 - yo.ojo()).normalized(), yo.ojo(), 0.0, 0.0)
	revisar(otro.vida == 100 and otro.chaleco < 75 and otro.chaleco > 35, "con casco, un tiro a la cabeza no le saca vida (chaleco %d)" % otro.chaleco)
	# Minigun
	otro.aparecer(Vector3(26, 0.1, 26))
	var fue := []
	for agachado in [false, true]:
		await _poner(yo, Vector3(0, 0.1, 18))
		yo.recibir_arma(Armas.MINIGUN, 200, 0, true)
		yo.agachar = agachado
		yo.atacar = true
		await pasos(90)
		yo.atacar = false
		fue.append(yo.global_position.z - 18.0)
		yo.agachar = false
	revisar(fue[0] > 3.0 and fue[1] > 0.5 and fue[1] < fue[0] * 0.6, "la minigun lo arrastra para atrás: %.1f m parado, %.1f agachado" % fue)
	print("FALLAS: %d" % fallas)
	quit(mini(fallas, 100))
