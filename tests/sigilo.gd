extends SceneTree
# Campaña, misiones 4 a 6: guardias, máquinas, vehículo jefe, láser y armas nuevas.
#   godot --headless --fixed-fps 60 --path . -s tests/sigilo.gd
var m: Partida
var c: Campana
var yo: Peleador
var fallas := 0

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	if not ok:
		fallas += 1

func cuadros(n: int) -> void:
	for i in n:
		await physics_frame

# Arranca una misión y le saca el guion, para probar con calma.
func _abrir(k: int) -> void:
	c.empezar(k)
	await cuadros(3)
	c.mision.queue_free()
	c.ver("fin_plano", [])
	await cuadros(2)
	c.estado.cine = false
	c._mandar()
	for p in c.enemigos() + c.actores:
		c.retirar(p)
	c.actores.clear()
	m.pausar_bots(true)
	yo = m.peleadores[0]
	yo.proteccion = 0.0

func _guardia(pos: Vector3) -> Peleador:
	var g := c.poner("GUARDIA", pos, Armas.SUBFUSIL)
	g.set_meta("ronda", [pos])
	g.giro = 0.0
	m.pausar_bots(true)
	m._bots[m.peleadores.find(g)].set_physics_process(true)
	return g

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	c = m.campana
	var hechas := c.hechas
	var guardada := c.guardada.duplicate()
	m.hud.cerrar_panel()
	m.jugador.set_physics_process(false)
	m.sonidos.veces.clear()
	seed(5)
	await _sigilo()
	await _maquinas()
	await _camion()
	c.salir()
	await cuadros(5)
	revisar(c.maquinas.is_empty() and not c.estado.sigilo and not c.estado.alarma and c._rayos.is_empty(), "al salir no queda nada de la campaña")
	for s in ["laser", "ballesta", "alarma", "minigun", "aviso"]:
		revisar(m.sonidos.veces.get(s, 0) > 0, "suena: %s" % s)
	c.hechas = hechas
	c.guardada = guardada
	c._guardar()
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)

func _sigilo() -> void:
	await _abrir(4)
	c.cambiar("sigilo", true)
	var o := Vector3(0, 0.1, 53) # patio libre
	var g := _guardia(o)
	yo.aparecer(o + Vector3(0, 0, 4))
	yo.proteccion = 0.0
	yo.agachar = true
	await cuadros(150)
	revisar(yo.agachado and not c.alertado(g), "agachado y atrás, el guardia no lo ve")
	revisar(c.conos.visible, "se ve en el piso lo que mira el guardia")
	yo.agachar = false
	yo.aparecer(Vector3(0, 0.1, 43.5))
	yo.agachar = true
	await cuadros(100)
	revisar(not c.alertado(g), "de lejos y agachado tampoco lo ve")
	yo.agachar = false
	var t := 0
	while not c.alertado(g) and t < 240:
		await physics_frame
		t += 1
	revisar(c.alertado(g) and t > 25, "parado adelante, lo ve (%.1f s)" % (t / 60.0))
	revisar(not c.estado.alarma, "hay un momento para callarlo")
	await cuadros(190)
	revisar(c.estado.alarma, "si no lo callan, suena la alarma")
	c.retirar(g)
	c.cambiar("alarma", false)
	c.cambiar("alertas", [])
	# De atrás, un golpe
	g = _guardia(o)
	yo.aparecer(o + Vector3(0, 0, 1.3))
	yo.giro = 0.0
	yo.slot = 1
	yo.revisar_slot()
	yo.agachar = true
	await cuadros(30)
	yo.atacar = true
	await cuadros(30)
	yo.atacar = false
	revisar(not g.vivo() and not c.estado.alarma, "de atrás cae de un golpe, sin alarma")
	await cuadros(200)
	# Un tiro se escucha; la ballesta, no
	g = _guardia(o)
	yo.agachar = false
	yo.aparecer(o + Vector3(0, 0, 4.5))
	yo.agachar = true
	yo.recibir_arma(Armas.BALLESTA, 1, 5, true)
	yo.slot = 2
	yo.revisar_slot()
	yo.giro = PI
	yo.punto_mira = yo.pecho() + Vector3(0, 1.0, 12)
	await cuadros(40)
	yo.atacar = true
	await cuadros(3)
	yo.atacar = false
	await cuadros(10)
	revisar(m.sonidos.veces.get("ballesta", 0) > 0 and not c.alertado(g), "la ballesta no hace ruido")
	yo.recibir_arma(Armas.PISTOLA, 12, 12, true)
	yo.revisar_slot()
	await cuadros(40)
	yo.atacar = true
	await cuadros(3)
	yo.atacar = false
	await cuadros(5)
	revisar(c.alertado(g), "un tiro lo escucha")
	yo.agachar = false
	c.retirar(g)

func _maquinas() -> void:
	await _abrir(5)
	revisar(c.maquinas.size() == 4 and c.maquinas.all(func(q): return q.sana()), "la fábrica tiene cuatro máquinas")
	var q := c.maquinas[0]
	yo.aparecer(q.global_position + Vector3(0, 0.1, 6))
	yo.recibir_arma(Armas.LASER, 100, 200, true)
	yo.slot = 3
	yo.revisar_slot()
	yo.giro = 0.0
	await cuadros(40)
	yo.punto_mira = q.centro()
	yo.atacar = true
	await cuadros(60)
	yo.atacar = false
	var v := q.vida
	revisar(v < q.vida_max and m.sonidos.veces.get("laser", 0) > 0, "el rifle láser le hace daño a una máquina (%d de %d)" % [v, q.vida_max])
	await cuadros(15)
	revisar(int(c.estado.maquinas[0]) == v, "la vida de la máquina viaja a las demás PCs")
	m.explotar(q.centro() + Vector3(0, 0, q.tam.z * 0.5 + 1.0), 6.0, 100, yo)
	revisar(q.vida < v, "una explosión también")
	v = q.vida
	yo.aparecer(q.global_position + Vector3(0, 0.1, q.tam.z * 0.5 + 0.8))
	yo.giro = 0.0
	yo.slot = 1
	yo.revisar_slot()
	await cuadros(30)
	yo.atacar = true
	await cuadros(30)
	yo.atacar = false
	revisar(q.vida < v, "y a golpes")
	q.danar(9999, yo)
	revisar(not q.sana() and c.maquina_para(yo) != q, "se rompe del todo")
	# El Coloso: blindado adelante
	yo.aparecer(Vector3(0, 0.1, -50))
	yo.proteccion = 0.0
	var j := c.poner("COLOSO", Vector3(0, 0.1, -66))
	m.pausar_bots(true)
	j.giro = PI
	await cuadros(5)
	var antes := j.vida
	j.danar(100, Vector3.ZERO, yo, "bala")
	var frente := antes - j.vida
	j.giro = 0.0
	antes = j.vida
	j.danar(100, Vector3.ZERO, yo, "bala")
	revisar(antes - j.vida > frente * 1.8, "al Coloso le duele más de atrás (%d contra %d)" % [antes - j.vida, frente])
	c._prender_rayo(j, 0.6)
	await cuadros(3)
	revisar(c._rayos.size() == 1, "el láser del Coloso se ve")
	await cuadros(60)
	revisar(c._rayos.is_empty(), "y se apaga")
	j.danar(99999, Vector3.ZERO, yo, "explosion")

func _camion() -> void:
	await _abrir(3)
	var k := m.autos[9] as Camion
	revisar(k != null and k.lugar_para(yo) == -1 and c.maquinas.size() == 5, "La Aplanadora tiene cinco partes y nadie se puede subir")
	k.arrancar()
	var desde := k.global_position
	await cuadros(60 * 12)
	revisar(k.global_position.distance_to(desde) > 60.0, "anda sola por la ruta (%.0f m)" % k.global_position.distance_to(desde))
	k.en_marcha = false
	var motor := c.maquinas[4]
	motor.danar(500, yo)
	revisar(motor.vida == motor.vida_max, "el motor está tapado al principio")
	c.destapar([4])
	motor.danar(50, yo)
	revisar(motor.vida < motor.vida_max, "y después se lo puede romper")
	# Buggy: tira el que maneja
	await cuadros(60)
	var b := m.autos[0] as Buggy
	b.reponer()
	b.global_position = k.global_transform * Vector3(0, 0.3, 24)
	yo.aparecer(b.global_position + Vector3(2, 0, 0))
	await cuadros(10)
	b.subir(yo)
	await cuadros(5)
	revisar(yo.al_volante() and yo.artilla(), "se sube al buggy")
	var v := motor.vida
	yo.punto_mira = motor.centro()
	yo.atacar = true
	await cuadros(60)
	yo.atacar = false
	revisar(motor.vida < v, "manejando, la ametralladora le da al motor (%d de %d)" % [motor.vida, v])
	var vb := b.vida
	var desde_t := b.global_position + Vector3(0, 5, 14)
	for i in 5:
		c.tirar(desde_t, b.global_position + Vector3.UP * 0.7, 10, [], 0.0)
	revisar(b.vida < vb and yo.vida == 100, "los tiros de las torretas le pegan al buggy (%d)" % b.vida)
	yo.auto.bajar(yo)
	yo.aparecer(Vector3(0, 0.1, 50))
	yo.proteccion = 0.0
	await cuadros(5)
	for i in 5:
		c.tirar(yo.global_position + Vector3(0, 3, 12), yo.pecho(), 10, [], 0.0)
	revisar(yo.vida < 100, "y a las personas a pie (%d)" % yo.vida)
	revisar(not b.trabado(), "en la campaña el buggy no está trabado")
