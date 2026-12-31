extends SceneTree
# Muertes graciosas, frases, bailes, premios y cajas. godot --headless --fixed-fps 60 --path . -s tests/risas.gd
var m: Partida
var fallas := 0
const M := Peleador.M
const E := Peleador.E

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	fallas += int(not ok)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await pasos(2)
	m.mando.modo = Mando.Modo.TECLADO
	m.cantidad_bots = 3
	m.elegir_mapa(0)
	m.jugar()
	m.pausar_bots(true)
	m.objetos._t_caja = 9999.0
	await pasos(30)
	var yo := m.peleadores[0]
	var otro := m.peleadores[1]
	# Muertes
	m.risas = 1.0
	for c in Risas.GRACIOSAS:
		yo.aparecer(m.mapa.apariciones[1])
		otro.aparecer(m.mapa.apariciones[0])
		await pasos(12)
		var donde := otro.global_position
		otro.proteccion = 0.0
		otro.danar(900, Vector3.ZERO, yo, "bala", c)
		var raro := 0
		var bien: bool = otro.muerte == 20 + c
		for i in 150:
			await process_frame
			raro += int(not otro._cuerpo.transform.is_finite() or otro._cuerpo.scale.y <= 0.0)
		revisar(bien and raro == 0 and otro.global_position.distance_to(donde) < 9.0, "muerte graciosa %d: se dibuja bien y el cuerpo no se va lejos" % c)
		revisar(Risas.frase(c) != "" and Risas.sonido(c) in Sonidos.LISTA, "tiene frase y sonido")
	for s in ["desinfle", "silbido", "campanita", "resorte", "trompo", "apagar"]:
		revisar(m.sonidos.veces.get(s, 0) > 0, "suena: %s" % s)
	otro.aparecer(m.mapa.apariciones[0])
	await pasos(12)
	revisar(otro.vivo() and otro._cuerpo.scale.is_equal_approx(Vector3.ONE) and otro._cuerpo.position.length() < 0.01, "al volver queda entero y en su lugar")
	m.risas = 0.0
	otro.proteccion = 0.0
	otro.danar(900, Vector3.ZERO, yo)
	revisar(otro.muerte < 20, "las comunes siguen estando")
	# Baile
	yo.aparecer(m.mapa.apariciones[0])
	await pasos(15)
	yo.soltar_ordenes()
	yo.proteccion = 0.0
	m.jugador.set_physics_process(false)
	yo.pide_baile = true
	await pasos(30)
	revisar(yo.estado == E.BAILE and yo.cuenta.bailes > 0, "baila")
	await pasos(60)
	revisar(m.sonidos.veces.get("ritmo", 0) > 0, "suena: ritmo")
	yo.mover = Vector2(0, 1)
	await pasos(2)
	revisar(yo.estado == E.NORMAL, "al moverse deja de bailar")
	yo.mover = Vector2.ZERO
	await pasos(20)
	yo.pide_baile = true
	await pasos(5)
	yo.danar(5, Vector3.ZERO, m.peleadores[2])
	revisar(yo.estado == E.NORMAL, "si le pegan, también")
	# Premios
	m.peleadores[0].cuenta = {"racha": 6, "cuerpo": 4}
	m.peleadores[1].cuenta = {"solo": 3}
	m.peleadores[2].muertes = 9
	var l := Risas.premios(m.peleadores.filter(func(p): return p.activo))
	revisar(l.size() >= 4 and l.any(func(x): return x[0] == "IMPARABLE" and x[1] == yo.nombre and "6" in x[2]) and l.size() <= 5, "premios: %s" % str(l))
	m._terminar()
	revisar(m.hud._premios.visible and m.hud._premios.get_child_count() >= 4, "se ven al terminar")
	await pasos(60 * 10)
	revisar(not m.terminada and not m.hud._premios.visible and yo.cuenta.get("racha", 0) == 0, "arranca otra ronda y se borran")
	# Cajas
	m.objetos._t_caja = 0.0
	await pasos(3)
	var caja: Dictionary = m.objetos.lista.filter(func(o): return o.tipo in Objetos.CAJAS).back()
	var n: Node3D = m.objetos._vistas[caja.id]
	revisar(n.get_node("Tela").visible, "la caja baja en paracaídas")
	await pasos(60 * 6)
	revisar(not is_instance_valid(n) or not n.get_node("Tela").visible, "y al tocar el piso lo suelta")
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)
