extends "res://scripts/misiones/invitacion.gd"
# Misión 10: no todos los que vienen de lejos son malos. Pero estos llegaron enojados.
static var _listas := []

func etapas() -> Array[Callable]:
	return [_ruta, _antenas, _platillos, _madre]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 71), Vector3(0, 0.1, 26), Vector3(0, 0.1, 8), Vector3(0, 0.1, -38)][e]

func preparar(e: int) -> void:
	for a in m.autos:
		a.vaciar()
		a.reponer()
	if e >= 1:
		c.abrir("base")
	if e != 1 or c.caidas == 0:
		_listas = []
	if e >= 3:
		for i in 3:
			c.maquinas[i].poner_vida(0)
			c.estado.maquinas[i] = 0

func _ruta() -> void:
	musica("espacio")
	await cine([
		[Vector3(26, 8, 60), Vector3(15, 1, 41), Vector3(22, 5, 52), Vector3(15, 1, 41), "H2", "No era una luna. Las lunas no se estacionan al costado de la ruta."],
		[Vector3(-3, 1.8, 66), Vector3(0, 1.5, 71), Vector3(-2, 1.8, 67), Vector3(0, 1.5, 71), "DOCTORA", "¡Chicos, soy la doctora Vidal! En el observatorio hay tres antenas. Con eso quizás les podamos preguntar qué quieren."],
		[Vector3(3, 1.8, 66), Vector3(0, 1.5, 71), Vector3(2, 1.8, 67), Vector3(0, 1.5, 71), "H1", "Por cómo vienen corriendo, creo que quieren pegarnos."],
	])
	musica("pelea")
	objetivo("Resistan a los visitantes")
	await oleada([["VISITANTE", 4, Armas.LASER], ["SALTON", 6], ["CUSTODIO", 1]], [Vector3(24, 0.1, 40), Vector3(-26, 0.1, 42), Vector3(0, 0.1, 35), Vector3(-34, 0.1, 58), Vector3(36, 0.1, 56)], 4)
	c.abrir("base")

# Cada antena se prende quedándose cerca de su consola. Lo que avanzó no se pierde.
func _antenas() -> void:
	musica("espacio")
	c.abrir("base")
	decir("DOCTORA", "Párense al lado de cada antena hasta que apunte para arriba. A los acorazados, por la espalda: ¡el cristal rosa!")
	refuerzos([["VISITANTE", Armas.LASER], ["SALTON"], ["SALTON"], ["VISITANTE", Armas.LASER], ["CUSTODIO"]], [Vector3(-37, 0.1, -30), Vector3(37, 0.1, -31), Vector3(-37, 0.1, 20), Vector3(36, 0.1, 26), Vector3(0, 0.1, -33)], 8, 1.8, func(): return _listas.size() >= 3)
	var va := [0.0, 0.0, 0.0]
	for i in _listas:
		va[i] = 1.0
	while _listas.size() < 3:
		var faltan := range(3).filter(func(i): return not i in _listas)
		var h := c.lider(m.peleadores[1]) if c.lider(m.peleadores[1]) else c.heroe_al_azar()
		faltan.sort_custom(func(a, b): return m.mapa.ANTENAS[a].distance_to(h.global_position) < m.mapa.ANTENAS[b].distance_to(h.global_position))
		var texto := ""
		for i in faltan:
			var p: Vector3 = m.mapa.ANTENAS[i]
			if c.heroes().any(func(x): return x.vivo() and Vector2(x.global_position.x - p.x, x.global_position.z - p.z).length() < 6.0):
				va[i] += 0.25 / 13.0
				texto = "Antena %d%%" % mini(100, int(va[i] * 10) * 10)
				if va[i] >= 1.0:
					_listas.append(i)
					m.sonar("triunfo", p + Vector3.UP * 3)
					decir(["H0", "H1", "H2"][_listas.size() - 1], ["Una. Hola, espacio, ¿me copian?", "¡Dos! Me parece que alguien cortó.", "¡Tres! ¿Qué se dice en estos casos? ¿«Buenas»?"][_listas.size() - 1])
		objetivo("Prendan las antenas (%d de 3)   %s" % [_listas.size(), texto], m.mapa.ANTENAS[faltan[0]] + Vector3(0, 0, 3.6))
		await esperar(0.25)
	objetivo("Limpien la base")
	await hasta(func(): return c.enemigos().size() <= 2)
	await limpiar()

func _platillos() -> void:
	musica("calle")
	var donde := [Vector3(-34, 24, -50), Vector3(0, 28, -60), Vector3(34, 24, -50)]
	for k in 3:
		m.autos[2 + k].salir(donde[k])
		m.autos[2 + k].tranquila = true
		m.autos[2 + k].quieta = donde[k] + Vector3(0, -8, 14)
	await cine([
		[Vector3(-8, 2, 14), Vector3(0, 22, -50), Vector3(-6, 1.6, 10), Vector3(0, 18, -44), "VISITANTE", "¡LADRONES! ¡DEVUELVAN EL CORAZÓN!"],
		[Vector3(3, 1.8, 4), Vector3(0, 1.5, 8), Vector3(2, 1.8, 5), Vector3(0, 1.5, 8), "H0", "¿Qué corazón? ¡Yo no le robé nada a nadie! Esta semana."],
		[Vector3(-20, 5, 6), Vector3(-14, 1.6, -2), Vector3(-18, 4, 4), Vector3(-14, 1.6, -2), "H1", "Hay dos helicópteros con misiles. Y bazoocas para los que se marean."],
	])
	musica("ruta")
	for k in 3:
		var n: Nave = m.autos[2 + k]
		n.quieta = Vector3.INF
		n.alrededor = Vector3([-14, 0, 14][k], 0, [4, -14, 0][k])
		n.tranquila = false
	c.destapar([0, 1, 2])
	c.cambiar("jefes", [[-1, 0, "Los platillos", [0, 1, 2]]])
	refuerzos([["VISITANTE", Armas.LASER], ["SALTON"]], [Vector3(-37, 0.1, -30), Vector3(37, 0.1, -31), Vector3(0, 0.1, -33)], 3, 5.0, func(): return not [0, 1, 2].any(func(i): return c.maquinas[i].sana()))
	while [0, 1, 2].any(func(i): return c.maquinas[i].sana()):
		objetivo("Bajen los platillos: faltan %d. Helicóptero (E) o bazooca" % [0, 1, 2].filter(func(i): return c.maquinas[i].sana()).size())
		for i in 2: # los helicópteros vuelven solos
			var a: Auto = m.autos[i]
			if not a.sano() and not a.visible:
				a.reponer()
		await esperar(0.4)
	sin_jefes()
	await limpiar()
	await esperar(2.0)

func _madre() -> void:
	musica("calle")
	var n: Nave = m.autos[5]
	n.salir(Vector3(0, 70, -130))
	n.tranquila = true
	n.quieta = Vector3(0, 21, -58)
	n.velocity = Vector3(0, -6, 8)
	await cine([
		[Vector3(-14, 2, -24), Vector3(0, 40, -90), Vector3(-10, 1.6, -28), Vector3(0, 26, -66), "H2", "Bueno. Los platillos eran los hijos."],
		[Vector3(3, 1.8, -42), Vector3(0, 1.5, -38), Vector3(2, 1.8, -41.2), Vector3(0, 1.5, -38), "DOCTORA", "¡Tiene un escudo que tapa nuestra señal! Rompan los cuatro núcleos rosas de abajo y después el del medio. ¡No la quieren derribar, solo tienen que escucharnos!"],
	])
	musica("jefe")
	n.tranquila = false
	c.destapar([3, 4, 5, 6])
	c.cambiar("jefes", [[-1, 0, "El escudo de la nave madre", [3, 4, 5, 6, 7]]])
	objetivo("Rompan los cuatro núcleos de abajo de la nave")
	refuerzos([["VISITANTE", Armas.LASER], ["SALTON"], ["SALTON"]], [Vector3(-10, 0.1, -58), Vector3(10, 0.1, -58), Vector3(0, 0.1, -74), Vector3(-26, 0.1, -54), Vector3(27, 0.1, -54)], 3, 4.5, func(): return not c.maquinas[7].sana())
	_helis()
	await rotas([3, 4, 5, 6])
	c.destapar([7])
	c.emitir("titulo", ["", "¡El inhibidor quedó al aire!"])
	objetivo("¡Rompan el núcleo grande del medio!")
	n.d = n.d.duplicate()
	n.d.pausa = 2.4
	await rotas([7])
	sin_jefes()
	n.tranquila = true
	objetivo("")
	musica("")
	for p in c.enemigos():
		c.humo(p.global_position)
		c.retirar(p)
	await esperar(1.0)
	musica("calle")
	var z := c.actor("ZIRA", Vector3(0, 0.1, -50), PI, 1)
	for k in 2:
		c.actor("VISITANTE", Vector3(-1.8 + 3.6 * k, 0.1, -51), PI, 1)
	traer(-30.0)
	await cine([
		[Vector3(-6, 3, -42), Vector3(0, 1.4, -50), Vector3(-3, 1.9, -45), Vector3(0, 1.6, -50), "ZIRA", "Los escuchamos. ¿Ustedes... no robaron el Corazón? Es el motor de nuestra nave capitana. Sin él, ochocientos no pueden volver a casa."],
		[Vector3(3, 1.8, -46.6), Vector3(0, 1.6, -50), Vector3(1.8, 1.8, -47.4), Vector3(0, 1.6, -50), "ZIRA", "La señal viene de la capital. De un robot muy grande, verde, con un señor de bigote adentro."],
		[Vector3(-4, 2.0, -45), Vector3(0, 1.4, -40), Vector3(-3, 1.9, -44), Vector3(0, 1.4, -40), "H0", "Hierro. Siempre Hierro. Señora, le vamos a devolver ese corazón."],
		[Vector3(4, 2.0, -46), Vector3(0, 1.4, -50), Vector3(3, 1.9, -47), Vector3(0, 1.4, -50), "ZIRA", "Entonces lleven esto. No lastima: convence. Y si gritan muy fuerte... quizás vengamos."],
	])

func _helis() -> void:
	while c.maquinas[7].sana():
		for i in 2:
			var a: Auto = m.autos[i]
			if not a.sano() and not a.visible:
				a.reponer()
		await esperar(1.0)
