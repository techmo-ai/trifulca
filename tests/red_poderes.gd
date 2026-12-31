extends SceneTree
# Los poderes de la Ciudad jugando online: un servidor y un cliente en esta PC, en tiempo real.
#   godot --headless --path . -s tests/red_poderes.gd
const PUERTO := 7793
var m: Partida
var fallas := 0
var quien := "servidor"

func revisar(ok: bool, que: String) -> void:
	print("%s  [%s] %s" % ["OK   " if ok else "FALLA", quien, que])
	fallas += int(not ok)

func espera(s: float) -> void:
	await create_timer(s).timeout

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	m.elegir_mapa(10)
	await physics_frame
	if "--cliente" in OS.get_cmdline_user_args():
		quien = "Ana"
		await _cliente()
	else:
		await _servidor()
	quit(mini(fallas, 100))

func _servidor() -> void:
	revisar(m.red.crear("", true, PUERTO) == "", "abre el puerto")
	m.pausar_bots(true)
	var otro := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/red_poderes.gd", "--", "--cliente"])
	var limite := 12.0
	while m.red._lugar_de.is_empty() and limite > 0.0:
		await espera(0.1)
		limite -= 0.1
	revisar(not m.red._lugar_de.is_empty(), "entra el cliente")
	if fallas:
		return
	var ana: Peleador = m.peleadores[m.red._lugar_de.values()[0]]
	var yo := m.local
	m.jugador.set_physics_process(false)
	for b in m.find_children("*", "", false, false): # en un servidor dedicado todos los lugares libres son de bots
		if b is Bot:
			b.process_mode = Node.PROCESS_MODE_DISABLED
	for p in m.peleadores:
		if p != ana:
			p.soltar_ordenes()
	for p in m.peleadores:
		if p != ana and p != yo:
			p.aparecer(Vector3(96, 0.2, 96))
	await espera(1.0)
	for n in [1, 2, 3]:
		ana.aparecer(Vector3(24, 0.1, 90))
		yo.aparecer(Vector3(24, 0.1, 78))
		await espera(0.4)
		ana.poner_poder(n)
		await espera(0.4)
		yo.proteccion = 0.0
		var estados := {}
		var vida := yo.vida
		for i in 330:
			await physics_frame
			estados[ana.estado] = true
			estados[yo.estado + 1000] = true
			estados["vuela"] = estados.get("vuela", false) or ana.volando
			estados["alto"] = maxf(estados.get("alto", 0.0), ana.global_position.y)
		match n:
			1: revisar(estados.has(1000 + Peleador.E.ATADO) and estados.has(1000 + Peleador.E.MONTADO) and estados.has(Peleador.E.COLUMPIO), "Ana ata, enlaza y se hamaca")
			2: revisar(estados.vuela and yo.vida < vida, "Ana vuela y tira rayos (vida %d)" % yo.vida)
			3: revisar(estados.alto > 10.0 and yo.vida < vida, "Ana salta %.0f m y aplaude (vida %d)" % [estados.alto, yo.vida])
	ana.aparecer(Vector3(24, 0.1, 90))
	yo.poner_poder(3)
	limite = 10.0
	while OS.is_process_running(otro) and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(OS.get_process_exit_code(otro) == 0, "el cliente terminó sin fallas")

func _toca(orden: String) -> void:
	m.local.set(orden, true)
	await physics_frame
	await physics_frame
	m.local.set(orden, false)

func _poder(n: int) -> bool:
	var limite := 9.0
	while m.local.poder != n and limite > 0.0:
		await espera(0.02)
		limite -= 0.02
	await espera(0.45)
	return m.local.poder == n

func _cliente() -> void:
	m.red.unirse("127.0.0.1", quien, PUERTO)
	var limite := 8.0
	while (not m.red.es_cliente() or m.red._fotos.is_empty()) and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(m.red.es_cliente(), "se conecta")
	if fallas:
		return
	m.jugador.set_physics_process(false)
	var yo := m.local
	var otro := m.peleadores[0]
	# El Boleador
	revisar(await _poder(1) and yo.vida == Poderes.DATOS[1].vida, "se convierte en el Boleador (vida %d)" % yo.vida)
	yo.giro = 0.0
	yo.punto_mira = otro.pecho()
	await _toca("pide_gancho")
	await espera(0.4)
	revisar(otro.estado == Peleador.E.ATADO, "ve atado al otro")
	yo.punto_mira = otro.pecho()
	await _toca("pide_recargar")
	await espera(0.9)
	revisar(otro.estado == Peleador.E.MONTADO and otro.global_position.distance_to(yo.global_position) < 5.0, "lo enlaza y lo trae")
	yo.punto_mira = Vector3(24, 10, 0)
	await _toca("pide_recargar")
	await espera(0.2)
	yo.mover = Vector2(0, 1)
	yo.correr = true
	var error := 0.0
	var veces := 0
	for i in 130:
		yo.punto_mira = yo.pecho() + Vector3(0, 9, -30)
		yo.apuntar = yo.estado == Peleador.E.COLUMPIO or yo.velocity.y < 1.0
		await physics_frame
		veces += int(yo.estado == Peleador.E.COLUMPIO)
		error = maxf(error, m.red.ultimo_error)
	yo.apuntar = false
	yo.correr = false
	yo.mover = Vector2.ZERO
	revisar(veces > 20 and error < 1.0, "se hamaca sin tirones (%d cuadros, corrección máxima %.2f m)" % [veces, error])
	# El Colibrí
	revisar(await _poder(2) and yo.arma == Armas.RAYOS, "se convierte en el Colibrí")
	yo.punto_mira = otro.pecho()
	yo.atacar = true
	await espera(0.6)
	yo.atacar = false
	await _toca("saltar")
	await espera(0.2)
	await _toca("saltar")
	error = 0.0
	yo.freno = true
	yo.mover = Vector2(0, 1)
	for i in 100:
		await physics_frame
		error = maxf(error, m.red.ultimo_error)
	revisar(yo.volando and yo.global_position.y > 5.0 and error < 1.0, "vuela sin tirones (alto %.1f m, corrección máxima %.2f m)" % [yo.global_position.y, error])
	yo.freno = false
	yo.mover = Vector2.ZERO
	# El Mamut
	revisar(await _poder(3) and yo.escala > 1.6, "se convierte en el Mamut")
	yo.punto_mira = otro.pecho()
	await _toca("apuntar")
	await espera(0.5)
	await _toca("saltar")
	error = 0.0
	for i in 100:
		await physics_frame
		error = maxf(error, m.red.ultimo_error)
	revisar(error < 1.0, "salta altísimo sin tirones (corrección máxima %.2f m)" % error)
	revisar(await _poder(0) and yo.vida == 100, "al reaparecer es el de siempre")
	limite = 3.0
	while otro.poder != 3 and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(otro.poder == 3 and otro.escala > 1.6, "ve al otro convertido en Mamut")
	m.red.salir()
