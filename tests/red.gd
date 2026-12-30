extends SceneTree
# Prueba del online en una sola PC: abre un servidor y dos clientes sin ventana.
#   godot --headless --path . -s tests/red.gd
# Va en tiempo real (sin --fixed-fps). Con --puerto-cliente=N los clientes usan otro puerto.
const PUERTO := 7791
var m: Partida
var fallas := 0
var quien := "servidor"

func revisar(ok: bool, que: String) -> void:
	print("%s  [%s] %s" % ["OK   " if ok else "FALLA", quien, que])
	if not ok:
		fallas += 1

func espera(s: float) -> void:
	await create_timer(s).timeout

func opcion(nombre: String, defecto: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % nombre):
			return a.get_slice("=", 1)
	return defecto

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	quien = opcion("cliente", "servidor")
	if quien == "servidor":
		await _servidor()
	else:
		await _cliente()
	quit(mini(fallas, 100))

func _servidor() -> void:
	revisar(m.red.crear("", true, PUERTO) == "", "abre el puerto")
	m.pausar_bots(true)
	for b in m.find_children("*", "", false, false):
		if b is Bot:
			b.process_mode = Node.PROCESS_MODE_DISABLED
	var puerto := opcion("puerto-cliente", str(PUERTO))
	var procesos: Array[int] = []
	for n in ["Ana", "Beto"]:
		procesos.append(OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/red.gd", "--", "--cliente=" + n, "--puerto-cliente=" + puerto]))
	var limite := 10.0
	while m.red._lugar_de.size() < 2 and limite > 0.0:
		await espera(0.1)
		limite -= 0.1
	revisar(m.red._lugar_de.size() == 2, "entran dos clientes")
	var ana: Peleador
	var beto: Peleador
	for p in m.peleadores:
		if p.nombre == "Ana": ana = p
		if p.nombre == "Beto": beto = p
	if ana == null or beto == null:
		return
	ana.aparecer(Vector3(0, 0.1, 10))
	beto.aparecer(Vector3(0, 0.1, 2))
	await espera(0.8)
	var inicio := ana.global_position
	await espera(2.2)
	revisar(ana.global_position.distance_to(inicio) > 2.0, "Ana se mueve (%.1f m)" % ana.global_position.distance_to(inicio))
	limite = 8.0
	while ana.bajas == 0 and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(ana.bajas == 1, "Ana elimina a Beto")
	m.auto.global_position = ana.global_position + Vector3(2.5, 0.5, 0)
	limite = 12.0
	var manejo := false
	while m.red._lugar_de.size() > 0 and limite > 0.0:
		manejo = manejo or (m.auto.conductor == ana and m.auto.rapidez > 5.0)
		await espera(0.05)
		limite -= 0.05
	revisar(manejo, "Ana maneja el auto")
	revisar(m.red._lugar_de.is_empty() and ana.nombre != "Ana", "al salir, los bots ocupan su lugar")
	for p in procesos:
		while OS.is_process_running(p):
			await espera(0.05)
		revisar(OS.get_process_exit_code(p) == 0, "el cliente terminó sin fallas")

func _cliente() -> void:
	m.red.unirse("127.0.0.1", quien, int(opcion("puerto-cliente", str(PUERTO))))
	var limite := 8.0
	while (not m.red.es_cliente() or not _estan()) and limite > 0.0:
		await espera(0.05)
		limite -= 0.05
	revisar(m.red.es_cliente(), "se conecta (%d ms)" % m.red.latencia)
	if not m.red.es_cliente():
		return
	m.jugador.set_physics_process(false)
	var yo := m.local
	var otro: Peleador
	for p in m.peleadores:
		if p.nombre == ("Beto" if quien == "Ana" else "Ana"): otro = p
	revisar(yo.nombre == quien, "recibe su lugar y los nombres")
	# Espera la colocación que hace el servidor
	limite = 5.0
	while absf(yo.global_position.x) > 0.5 and limite > 0.0:
		await espera(0.02)
		limite -= 0.02
	await espera(0.9)
	if quien == "Ana":
		var antes := yo.global_position
		yo.giro = 0.0
		yo.mover = Vector2(1, 0)
		await espera(0.05)
		revisar(yo.global_position.x > antes.x + 0.02, "el control responde al instante")
		await espera(0.45)
		yo.saltar = true
		var correccion := 0.0
		for i in 60:
			await physics_frame
			correccion = maxf(correccion, m.red.ultimo_error)
		yo.mover = Vector2.ZERO
		await espera(0.8)
		var real: PackedFloat32Array = m.red._fotos.back().f
		var b: int = m.red._yo * Red.POR_PELEADOR
		var dif := yo.global_position.distance_to(Vector3(real[b], real[b + 1], real[b + 2]))
		revisar(dif < 0.1, "posición igual a la del servidor (diferencia %.3f m)" % dif)
		revisar(correccion < 0.6, "correcciones chicas al moverse (máxima %.3f m)" % correccion)
		yo.elegir_arma(2)
		yo.apuntar = true
		limite = 6.0
		while yo.bajas == 0 and limite > 0.0:
			yo.punto_mira = otro.pecho()
			yo.atacar = true
			await espera(0.03)
			limite -= 0.03
		yo.atacar = false
		revisar(yo.bajas == 1 and not otro.vivo(), "ve su kill")
		revisar(m.sonidos.veces.has("kill"), "escucha su kill")
		await espera(2.6)
		revisar(otro.vivo(), "ve reaparecer a Beto")
		yo.pide_auto = true
		await espera(0.5)
		revisar(yo.auto != null, "sube al auto")
		yo.mover = Vector2(0, 1)
		await espera(0.8)
		yo.mover = Vector2.ZERO
		yo.freno = true
		await espera(1.0)
		yo.pide_auto = true
		await espera(0.5)
		revisar(yo.auto == null and yo.visible, "baja del auto")
	else:
		var x := otro.global_position.x
		var movido := 0.0
		limite = 9.0
		while yo.vivo() and limite > 0.0:
			movido = maxf(movido, absf(otro.global_position.x - x))
			await espera(0.02)
			limite -= 0.02
		revisar(movido > 2.0, "ve moverse a Ana (%.1f m)" % movido)
		revisar(not yo.vivo(), "se entera de que lo eliminaron")
		revisar(m.sonidos.veces.has("pistola") and m.sonidos.veces.has("dano"), "escucha los disparos de Ana y su propio daño")
		await espera(2.6)
		revisar(yo.vivo() and yo.visible and yo.vida == 100, "reaparece")
	m.red.salir()
	revisar(m.red.modo == Red.Modo.LOCAL and m.local == m.peleadores[0], "vuelve al juego local")

func _estan() -> bool:
	var n := []
	for p in m.peleadores:
		n.append(p.nombre)
	return n.has("Ana") and n.has("Beto") and not m.red._fotos.is_empty()

