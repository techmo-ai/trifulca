extends "res://scripts/misiones/invitacion.gd"
# Misión 11: el General en su robot, y la última función de Carcajada en tres actos.
var _pista: Vector3

func etapas() -> Array[Callable]:
	return [_avenida, _salon, _titan, _acto1, _acto2, _acto3]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 70), Vector3(0, 0.1, 22), Vector3(0, 0.1, -29), Vector3(0, 0.1, -86), Vector3(0, 0.1, -90), Vector3(0, 0.1, -92)][e]

func preparar(e: int) -> void:
	_pista = m.mapa.CARPA
	for k in e:
		if k < 3:
			c.abrir(["palacio", "patio", "carpa"][k])
	var rotas_ := []
	if e >= 1: rotas_ += [0, 1, 2]
	if e >= 2: rotas_ += [3, 4]
	if e >= 5: rotas_ += [5, 6, 7]
	for i in rotas_:
		c.maquinas[i].poner_vida(0)
		c.estado.maquinas[i] = 0
	if e >= 3:
		c.cerrar("carpa")

func _avenida() -> void:
	musica("palacio")
	await cine([
		[Vector3(-22, 13, 72), Vector3(0, 6, 26), Vector3(-14, 9, 66), Vector3(0, 6, 26), "GENERAL", "¡CIUDADANOS! Por su seguridad, a partir de hoy queda prohibido salir, entrar, preguntar y reírse."],
		[Vector3(3, 1.8, 65.5), Vector3(0, 1.4, 70), Vector3(2, 1.8, 66.4), Vector3(0, 1.4, 70), "H1", "Empezó con una invitación a un torneo. Miren dónde estamos."],
		[Vector3(-3, 1.8, 65.5), Vector3(0, 1.4, 70), Vector3(-2, 1.8, 66.4), Vector3(0, 1.4, 70), "H0", "Y todavía no nos dieron el premio. Vamos a buscarlo."],
	])
	musica("pelea")
	torretas([0, 1, 2], 40.0, 4)
	objetivo("Rompan las torretas y abran paso al palacio")
	refuerzos([["SOLDADO", Armas.RIFLE], ["ROBOT", Armas.SUBFUSIL], ["SOLDADO", Armas.ESCOPETA], ["ROBOT", Armas.PISTOLA]], [Vector3(-23, 0.1, 57), Vector3(23, 0.1, 57), Vector3(-23, 0.1, 31), Vector3(23, 0.1, 31), Vector3(0, 0.1, 30)], 6, 1.8, func(): return not [0, 1, 2].any(func(i): return c.maquinas[i].sana()))
	await rotas([0, 1, 2])
	objetivo("Limpien la avenida")
	await limpiar()
	c.abrir("palacio")

func _salon() -> void:
	musica("palacio")
	c.abrir("palacio")
	c.destapar([3, 4])
	decir("DOCTORA", "¡La puerta del fondo tiene luz propia! Rompan los dos generadores y se abre.")
	refuerzos([["SOLDADO", Armas.SUBFUSIL], ["ROBOT", Armas.PISTOLA], ["SOLDADO", Armas.ESCOPETA], ["ROBOT"], ["PIRO", Armas.LANZALLAMAS]], [Vector3(-36, 0.1, 14), Vector3(36, 0.1, 14), Vector3(-36, 0.1, -22), Vector3(36, 0.1, -22), Vector3(0, 0.1, -23)], 7, 1.8, func(): return not c.maquinas[3].sana() and not c.maquinas[4].sana())
	while c.maquinas[3].sana() or c.maquinas[4].sana():
		var k := 3 if c.maquinas[3].sana() else 4
		objetivo("Rompan los generadores del palacio", c.maquinas[k].global_position + Vector3(0, 0, 3.4))
		await esperar(0.4)
	objetivo("Terminen con la guardia")
	await limpiar()
	c.abrir("patio")

func _titan() -> void:
	musica("calle")
	c.abrir("patio")
	await objetivo_llegar("Salgan al patio de armas", Vector3(0, 0, -36), 5.0)
	c.cerrar("patio")
	traer(-26.5)
	var a := c.actor("TITAN", Vector3(0, 0.1, -66), PI)
	await cine([
		[Vector3(-8, 1.4, -50), Vector3(0, 4, -66), Vector3(-5, 1.2, -53), Vector3(0, 5, -66), "GENERAL", "¡Ustedes tres me costaron una fábrica, un barco, una isla y cuatro bigotes postizos!"],
		[Vector3(5, 5.6, -58), Vector3(0, 4.2, -66), Vector3(3.4, 6.0, -60), Vector3(0, 4.6, -66), "GENERAL", "Pero ahora tengo el Corazón de las estrellas. ¡TITÁN, A LA CARGA!"],
		[Vector3(3, 1.8, -31.5), Vector3(0, 1.4, -36), Vector3(2, 1.8, -32.4), Vector3(0, 1.4, -36), "H2", "Lo violeta de la espalda es el Corazón. De frente es pura chapa: ¡por atrás, o cuando carga!"],
	])
	c.retirar(a)
	musica("jefe")
	objetivo("Derroten al Titán: péguenle al Corazón, en la espalda")
	var j := await jefe("TITAN", Vector3(0, 0.1, -64))
	await caigan([j])
	sin_jefes()
	musica("")
	var o := j.global_position
	for k in 6:
		m.explotar(o + Vector3(randf_range(-3, 3), randf_range(1, 5), randf_range(-3, 3)), 3.0, 0, null, 1.8)
		await esperar(0.3)
	await rendir()
	await limpiar()
	traer(-26.5)
	musica("feria")
	var g := c.actor("GENERAL", Vector3(-1.5, 0.1, -62), PI)
	var p8 := c.actor("P8", Vector3(1.6, 0.1, -66), PI)
	await cine([
		[Vector3(-4, 1.4, -56), Vector3(-1.5, 1.2, -62), Vector3(-3, 1.5, -58), Vector3(-1.5, 1.3, -62), "GENERAL", "¡Me rindo! ¡Pero no me despeinen! ¡Carcajada, hacé algo, para eso te pago!"],
		[Vector3(3, 1.6, -61), Vector3(1.6, 1.5, -66), Vector3(2.4, 1.6, -62.6), Vector3(1.6, 1.5, -66), "P8", "¿Pagarme? ¡Ay, General! Yo no quería su dinero. ¡Quería su público!"],
		[Vector3(-1, 1.6, -61), Vector3(1.6, 1.5, -66), Vector3(0.4, 1.6, -63), Vector3(1.6, 1.5, -66), "P8", "Con un botón, el gas sale por todas las canillas del mundo. Todos riendo. Para siempre. ¡Los espero en mi carpa!"],
	])
	c.humo(p8.global_position)
	c.retirar(p8)
	c.retirar(g)
	c.abrir("carpa")

func _acto1() -> void:
	musica("feria")
	c.abrir("carpa")
	await objetivo_llegar("Entren a la carpa", _pista + Vector3(0, 0, 20), 5.0)
	c.cerrar("carpa")
	traer(-81.0)
	var a := c.actor("CARCAJADA", _pista + Vector3(0, 0.1, -8), PI)
	await cine([
		[_pista + Vector3(-16, 7, 14), _pista + Vector3(0, 2, -8), _pista + Vector3(-9, 4, 8), _pista + Vector3(0, 2, -8), "CARCAJADA", "¡Damas, caballeros y arruinafiestas! Bienvenidos a LA ÚLTIMA FUNCIÓN, en tres actos y sin intervalo."],
		[_pista + Vector3(1.5, 1.8, -4), _pista + Vector3(0, 1.7, -8), _pista + Vector3(0.8, 1.8, -5.4), _pista + Vector3(0, 1.8, -8), "CARCAJADA", "Primer acto: ¿cuál soy yo? Una pista: ¡el que les está pegando!"],
	])
	c.retirar(a)
	musica("final")
	c.emitir("titulo", ["ACTO I", "¿Dónde está el payaso?"])
	objetivo("Encuentren al verdadero: las copias revientan de un golpe")
	var j := await jefe("CARCAJADA", _pista + Vector3(0, 0.1, -8))
	for k in 3:
		c.poner("COPIA", _pista + Vector3(-8 + 8 * k, 0.1, -12), Armas.PISTOLA)
	await caigan([j])
	sin_jefes()
	await limpiar()

func _acto2() -> void:
	musica("feria")
	c.destapar([5, 6])
	traer(-81.0)
	await cine([
		[_pista + Vector3(-7, 2, 4), _pista + Vector3(0, 6, -17), _pista + Vector3(-5, 1.6, 0), _pista + Vector3(0, 7, -17), "P8", "¡Bien, bien! Segundo acto: ¡la caja de sorpresas! La hice con mis manitos y un presupuesto militar."],
		[_pista + Vector3(6, 2, 10), _pista + Vector3(9, 1.4, -14), _pista + Vector3(7, 2, 4), _pista + Vector3(9, 1.4, -14), "H1", "¡Primero los dos cañones! Cuando salte el resorte, ¡a la cabeza!"],
	])
	musica("final")
	c.emitir("titulo", ["ACTO II", "La caja sorpresa"])
	c.cambiar("jefes", [[-1, 0, "La caja sorpresa", [5, 6, 7]]])
	torretas([5, 6], 60.0, 5)
	_sorpresas()
	refuerzos([["COPIA", Armas.PISTOLA], ["COPIA", Armas.BATE], ["MIMO", Armas.SUBFUSIL], ["COPIA", Armas.PISTOLA]], [_pista + Vector3(-18, 0.1, -12), _pista + Vector3(18, 0.1, -12), _pista + Vector3(-22, 0.1, 2), _pista + Vector3(22, 0.1, 2)], 5, 2.4, func(): return not c.maquinas[7].sana())
	objetivo("Rompan los dos cañones")
	await rotas([5, 6])
	c.destapar([7])
	c.emitir("titulo", ["", "¡Saltó el resorte!"])
	objetivo("¡Ahora la caja!")
	await rotas([7])
	sin_jefes()
	for k in 7:
		m.explotar(_pista + Vector3(randf_range(-3, 3), randf_range(1, 8), -17 + randf_range(-2, 2)), 3.0, 0, null, 2.0)
		await esperar(0.25)
	await limpiar()

# La caja tira bombas de a tandas mientras funciona. Cada vez más seguido.
func _sorpresas() -> void:
	while c.maquinas[7].sana():
		await esperar(4.2 if c.maquinas[7].tapada else 3.0)
		if not c.maquinas[7].sana() or c.en_cine:
			continue
		m.sonar("aviso", _pista + Vector3(0, 6, -17))
		for k in 5 if c.maquinas[7].tapada else 7:
			var h := c.heroe_al_azar()
			var q := h.global_position + h.velocity * 0.6 + (Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)) if k > 1 else Vector3.ZERO)
			c.bomba(c.piso(q), 2.8, 1.4 + 0.12 * k, 30)

func _acto3() -> void:
	musica("")
	traer(-81.0)
	var a := c.actor("CARCAJADA", _pista + Vector3(0, 0.1, -12), PI)
	await cine([
		[_pista + Vector3(-2, 1.8, -7), _pista + Vector3(0, 1.6, -12), _pista + Vector3(-1.2, 1.8, -8.6), _pista + Vector3(0, 1.7, -12), "CARCAJADA", "¿Nadie se ríe? ¿NADIE? Entonces me voy a reír yo por todos."],
		[_pista + Vector3(2, 1.8, -7), _pista + Vector3(0, 1.6, -12), _pista + Vector3(1.0, 1.8, -8.8), _pista + Vector3(0, 1.8, -12), "DOCTORA", "¡Se está tomando el gas! ¡Todo el tanque! ¡Aléjense!"],
	])
	var o := a.global_position
	c.retirar(a)
	for k in 5:
		c.humo(o + Vector3(randf_range(-2, 2), k * 0.7, randf_range(-2, 2)))
	m.sonar("rugido", o + Vector3.UP * 3)
	a = c.actor("RISOTADA", o, PI)
	musica("final")
	await cine([
		[_pista + Vector3(-7, 1.2, 2), _pista + Vector3(0, 4, -12), _pista + Vector3(-5, 1.0, -1), _pista + Vector3(0, 5, -12), "RISOTADA", "¡¡TERCER ACTO!! ¡¡EL PÚBLICO SE VA APLASTADO!!"],
	])
	c.retirar(a)
	c.emitir("titulo", ["ACTO III", "La última risa"])
	objetivo("¡Derroten a Carcajada!")
	var j := await jefe("RISOTADA", _pista + Vector3(0, 0.1, -10))
	_amigos(j)
	await caigan([j])
	sin_jefes()
	musica("")
	objetivo("")
	for k in 8:
		c.humo(j.global_position + Vector3(randf_range(-2, 2), randf_range(0, 5), randf_range(-2, 2)))
		await esperar(0.15)
	await rendir()
	await limpiar()
	await esperar(0.8)
	await _final()

# Los que ayudaron en el camino devuelven el favor.
func _amigos(j: Peleador) -> void:
	var quienes := [
		[0.8, "DOCTORA", "¡Acá la doctora Vidal! ¡Les tiro antídoto desde el techo!"],
		[0.55, "ZIRA", "Escuchamos los gritos. Cumplimos lo prometido. ¡Fuego!"],
		[0.3, "PACIENTE", "TUR... NO... NOCHE. ¡YO TE CUBRO, DOCTORA!"],
	]
	for q in quienes:
		await hasta(func(): return not j.vivo() or j.vida < j.vida_max * q[0])
		if not j.vivo():
			return
		decir(q[1], q[2])
		for h in c.heroes():
			if h.vivo():
				h.vida = mini(Peleador.VIDA_MAX, h.vida + 45)
			else:
				c._levantar(h)
			c.humo(h.global_position)
		m.sonar("triunfo", _pista)
		for k in 8:
			if j.vivo():
				c.emitir("tiro", [_pista + Vector3(randf_range(-10, 10), 14, randf_range(-10, 10)), j.pecho()])
				j.danar(22, Vector3.ZERO, c.heroe_al_azar(), "bala")
			await esperar(0.12)

func _final() -> void:
	for p in c.enemigos():
		c.retirar(p)
	traer(-81.0)
	var q := _pista
	c.actor("P8", q + Vector3(0, 0.1, -4), PI, 1)
	c.actor("SOLDADO", q + Vector3(-1.6, 0.1, -4.4), PI, 1)
	c.actor("SOLDADO", q + Vector3(1.6, 0.1, -4.4), PI, 1)
	c.actor("DOCTORA", q + Vector3(-5, 0.1, 2), -PI * 0.75, 1)
	c.actor("ZIRA", q + Vector3(5, 0.1, 2), PI * 0.75, 1)
	c.actor("VISITANTE", q + Vector3(6.4, 0.1, 1), PI * 0.75, 1)
	c.actor("BT", q + Vector3(-6.6, 0.1, 1), -PI * 0.75, 1)
	c.actor("BM", q + Vector3(-7.6, 0.1, 3), -PI * 0.75, 1)
	musica("calle")
	await cine([
		[q + Vector3(-2, 1.6, 0.6), q + Vector3(0, 1.4, -4), q + Vector3(-1, 1.6, -0.6), q + Vector3(0, 1.4, -4), "P8", "Al final... nadie se rió. ¿Tan malo era el espectáculo?"],
		[q + Vector3(2, 1.6, 0.6), q + Vector3(0, 1.4, -4), q + Vector3(1.2, 1.6, -0.4), q + Vector3(0, 1.4, -4), "H0", "La parte en que perdías estuvo buenísima."],
		[q + Vector3(-1, 2, 6), q + Vector3(-5, 1.3, 2), q + Vector3(-2.4, 1.8, 5), q + Vector3(-5, 1.4, 2), "DOCTORA", "El antídoto ya está en el agua de todas las ciudades. Mañana, por primera vez en años, la gente va a poder reírse porque quiere."],
		[q + Vector3(1, 2, 6), q + Vector3(5, 1.3, 2), q + Vector3(2.4, 1.8, 5), q + Vector3(5, 1.4, 2), "ZIRA", "Y nosotros tenemos el Corazón. Volvemos a casa. Si pasan por la tercera luna de Kessa, la comida es horrible, pero los invitamos."],
		[q + Vector3(5, 3.4, 11), q + Vector3(0, 1.2, 0), q + Vector3(3, 3.2, 10), q + Vector3(0, 1.2, 0), "H2", "¿Y el torneo? ¿El de la invitación? ¿Quién ganó, al final?"],
		[q + Vector3(3, 3.2, 10), q + Vector3(0, 1.2, 0), q + Vector3(0, 9, 23), q + Vector3(0, 2, 0), "H1", "Hay una sola forma de saberlo..."],
	])
	musica("feria")
	for t in [["", "TRIFULCA"], ["Una aventura de", "Rulo, Chispa, Cero y compañía"], ["Con la actuación especial de", "Carcajada"], ["Y Pancho, el dinosaurio, como", "él mismo"], ["Gracias por jugar", "FIN"]]:
		c.emitir("titulo", t)
		for k in 6:
			m.explotar(q + Vector3(randf_range(-14, 14), 11, randf_range(-14, 10)), 0.1, 0, null, 0.7)
			await esperar(0.5)
