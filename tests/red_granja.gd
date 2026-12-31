extends SceneTree
# Los animales y el elevador jugando online: un servidor y un cliente en esta PC, en tiempo real.
#   godot --headless --path . -s tests/red_granja.gd
const PUERTO := 7794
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
	m.elegir_mapa(12)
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
	var otro := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/red_granja.gd", "--", "--cliente"])
	var limite := 12.0
	while m.red._lugar_de.is_empty() and limite > 0.0:
		await espera(0.1)
		limite -= 0.1
	revisar(not m.red._lugar_de.is_empty(), "entra el cliente")
	if fallas:
		return
	for b in m.find_children("*", "", false, false):
		if b is Bot:
			b.process_mode = Node.PROCESS_MODE_DISABLED
	var ana: Peleador = m.peleadores[m.red._lugar_de.values()[0]]
	for p in m.peleadores:
		if p != ana:
			p.soltar_ordenes()
	m.autos[0].reponer()
	ana.aparecer(Vector3(-38.6, 0.4, 0))
	await espera(10.5)
	m.elegir_mapa(11)
	await espera(1.5)
	for p in m.peleadores:
		if p != ana:
			p.soltar_ordenes()
	var vaca: Animal = m.autos[3]
	ana.aparecer(Vector3(0, 0.2, 24))
	vaca.global_position = Vector3(-1.8, 0.1, 24)
	vaca.rumbo = 0.0
	vaca.rapidez = 0.0
	vaca._piensa = 9.0
	vaca._pasea = 0.0
	limite = 6.0
	while ana.auto == null and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(ana.auto == vaca, "Ana monta la vaca")
	await espera(3.0)
	if ana.auto:
		ana.auto.bajar(ana)
	ana.poner_poder(Poderes.GRANDOTE)
	await espera(1.0)
	ana.aparecer(Vector3(5, 0.2, 29)) # lejos de la vaca
	ana.poner_poder(Poderes.GRANDOTE)
	await espera(0.5)
	var lugar := Vector3(5, 0, 27.2)
	m.objetos._agregar(Objetos.CAJAS[3], lugar, lugar + Vector3.UP * 12.0, Objetos.VIDA_CAJA, 0, -2)
	m.objetos.cambio()
	limite = 8.0
	while m.objetos.lista.any(func(o): return o.tipo == Objetos.CAJAS[3] and o.pos == lugar) and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(limite > 0.0, "Ana rompe la caja que cayó")
	limite = 10.0
	while OS.is_process_running(otro) and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(OS.get_process_exit_code(otro) == 0, "el cliente terminó sin fallas")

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
	limite = 5.0
	while absf(yo.global_position.x + 38.6) > 0.3 and limite > 0.0:
		await espera(0.02)
		limite -= 0.02
	await espera(0.3)
	var alto := 0.0
	var vuelve := 9.0
	var salto := 0.0
	var separa := 0.0
	var antes := yo.global_position
	for i in 520:
		await physics_frame
		alto = maxf(alto, yo.global_position.y)
		salto = maxf(salto, yo.global_position.distance_to(antes))
		if alto > 5.2:
			vuelve = minf(vuelve, yo.global_position.y)
		if i > 10:
			separa = maxf(separa, absf(yo.global_position.y - m.autos[0].global_position.y - 0.32))
		antes = yo.global_position
	revisar(alto > 5.2 and vuelve < 0.8 and salto < 0.25 and separa < 0.35, "viaja en el elevador sin tirones (sube a %.1f m, vuelve a %.1f, paso máximo %.2f, separación %.2f)" % [alto, vuelve, salto, separa])
	limite = 9.0
	while (m.numero_mapa != 11 or yo.global_position.distance_to(Vector3(0, 0, 24)) > 1.0) and limite > 0.0:
		await espera(0.02)
		limite -= 0.02
	revisar(m.numero_mapa == 11 and m.autos.size() == 8, "pasa a la granja con sus animales")
	await espera(0.5)
	yo.pide_auto = true
	await espera(0.5)
	revisar(yo.auto is Animal and yo.visible, "sube a la vaca")
	antes = yo.global_position
	yo.giro = 0.0
	yo.mover = Vector2(0, 1)
	await espera(1.6)
	yo.mover = Vector2.ZERO
	revisar(yo.global_position.distance_to(antes) > 5.0, "y galopa (%.1f m)" % yo.global_position.distance_to(antes))
	limite = 6.0
	while yo.poder != Poderes.GRANDOTE and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(yo.poder == Poderes.GRANDOTE and yo.vida == 300, "se agranda")
	limite = 4.0
	while not m.objetos.lista.any(func(o): return o.tipo == Objetos.CAJAS[3] and o.pos.distance_to(yo.global_position) < 3.0) and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(limite > 0.0, "ve caer la caja dorada")
	var cual: Array = m.objetos.lista.filter(func(o): return o.tipo == Objetos.CAJAS[3] and o.pos.distance_to(yo.global_position) < 3.0).map(func(o): return o.id)
	await espera(1.4)
	limite = 5.0
	while cual and m.objetos.lista.any(func(o): return o.id == cual[0]) and limite > 0.0:
		yo.giro = 0.0
		yo.atacar = fmod(limite, 0.4) < 0.2
		await espera(0.05)
		limite -= 0.05
	yo.atacar = false
	revisar(limite > 0.0, "la rompe a trompadas")
	await espera(0.4)
	m.red.salir()
