extends "res://scripts/misiones/invitacion.gd"
# Misión 7: un pueblo entero intoxicado, un antídoto y el primero que probó el gas.
const COSAS := [
	[Vector3(-24, 0, 20), "la farmacia: suero", "Suero... suero... ¡acá! Y unas pastillas para mi rodilla."],
	[Vector3(30, 0, 14), "la escuela: cobre del laboratorio", "Lo tengo. En la pizarra dice «mañana, prueba». Zafaron."],
	[Vector3(3.6, 0, -9), "el camión: una muestra del gas", "Muestra lista. No la respiren. Lo digo por vos, el que se estaba acercando."],
]
static var _junto := []

func etapas() -> Array[Callable]:
	return [_calle, _ingredientes, _laboratorio, _paciente]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 56), Vector3(0, 0.1, 30), Vector3(0, 0.1, -26), Vector3(0, 0.1, -51)][e]

func preparar(e: int) -> void:
	for k in e:
		c.abrir(["calle", "hospital", "patio"][k])
	if e != 1 or c.caidas == 0:
		_junto = []

func _calle() -> void:
	musica("pueblo")
	var quieto := c.actor("ENFERMO", Vector3(0, 0.1, 40), 0.0)
	await cine([
		[Vector3(-13, 8, 62), Vector3(0, 4, 44), Vector3(-5, 5, 58), Vector3(0, 4, 44), "H0", "Pueblo Alegre. Ni un perro ladrando. No me gusta."],
		[Vector3(3, 1.8, 46), Vector3(0, 1.4, 40), Vector3(1.4, 1.6, 43.4), Vector3(0, 1.5, 40), "H1", "Disculpe, señor. ¿Se siente bien? Tiene la cara un poquito... verde."],
		[Vector3(-1.6, 1.7, 37.6), Vector3(0, 1.5, 40), Vector3(-1.0, 1.6, 38.3), Vector3(0, 1.6, 40), "ENFERMO", "Jaaa... jaaa... jaaaaa..."],
		[Vector3(-3, 1.7, 52), Vector3(0, 1.4, 56), Vector3(-2, 1.7, 52.6), Vector3(0, 1.4, 56), "DOCTORA", "¡Por la radio! Soy la doctora Vidal, desde el hospital. ¡No están muertos, están intoxicados! Un buen golpe los duerme un rato. ¡Yo los puedo curar!"],
	])
	c.retirar(quieto)
	musica("pelea")
	objetivo("Duerman a los intoxicados")
	await oleada([["ENFERMO", 13], ["CORREDOR", 4]], [Vector3(-36, 0.1, 58), Vector3(36, 0.1, 40), Vector3(-34, 0.1, 40), Vector3(-6, 0.1, 37), Vector3(6, 0.1, 37), Vector3(36, 0.1, 56)], 9)
	c.abrir("calle")

func _ingredientes() -> void:
	musica("pueblo")
	c.abrir("calle")
	decir("DOCTORA", "Para el antídoto me faltan tres cosas. ¡Y cuidado con los inflados: revientan!")
	refuerzos([["ENFERMO"], ["ENFERMO"], ["CORREDOR"], ["ENFERMO"], ["INFLADO"]], [Vector3(-36, 0.1, 30), Vector3(36, 0.1, 28), Vector3(-36, 0.1, -4), Vector3(36, 0.1, -4), Vector3(-14, 0.1, -19), Vector3(14, 0.1, -19), Vector3(-8, 0.1, 30)], 9, 1.5, func(): return _junto.size() >= COSAS.size())
	while _junto.size() < COSAS.size():
		var faltan := range(COSAS.size()).filter(func(i): return not i in _junto)
		var h := c.lider(m.peleadores[1]) if c.lider(m.peleadores[1]) else c.heroe_al_azar()
		faltan.sort_custom(func(a, b): return COSAS[a][0].distance_to(h.global_position) < COSAS[b][0].distance_to(h.global_position))
		var k: int = faltan[0]
		objetivo("Busquen en %s   (%d de 3)" % [COSAS[k][1], _junto.size()], COSAS[k][0])
		for i in faltan: # sirve cualquiera, no solo la marcada
			if c.heroes().any(func(x): return x.vivo() and m.es_persona(x) and Vector2(x.global_position.x - COSAS[i][0].x, x.global_position.z - COSAS[i][0].z).length() < 3.2):
				_junto.append(i)
				m.sonar("recarga", COSAS[i][0] + Vector3.UP)
				decir("H%d" % (_junto.size() % 3), COSAS[i][2])
		await esperar(0.25)
	objetivo("Limpien la plaza")
	await hasta(func(): return c.enemigos().size() <= 1)
	await limpiar()
	c.abrir("hospital")

# El antídoto avanza mientras haya alguien cuidando el laboratorio.
func _laboratorio() -> void:
	musica("pueblo")
	c.abrir("hospital")
	var dra := c.poner("DOCTORA", Vector3(0, 0.1, -38.5), -1, 1, 0.0)
	await objetivo_llegar("Lleven todo al laboratorio", Vector3(0, 0, -34), 4.5)
	c.cerrar("hospital")
	traer(-23.0)
	await cine([
		[Vector3(3.4, 1.8, -33), Vector3(0, 1.5, -38.5), Vector3(2.2, 1.7, -34.6), Vector3(0, 1.5, -38.5), "DOCTORA", "¡Vinieron! Necesito un par de minutos. El ruido de la mezcladora los va a atraer a todos."],
		[Vector3(-3, 1.8, -40), Vector3(0, 1.4, -34), Vector3(-2.4, 1.7, -39), Vector3(0, 1.4, -34), "H2", "¿A todos, todos? ¿Cuánta gente vive en este pueblo?"],
	])
	musica("pelea")
	var va := [0.0]
	var puntos := [Vector3(-38, 0.1, -24), Vector3(38, 0.1, -24), Vector3(-38, 0.1, -46), Vector3(38, 0.1, -46), Vector3(-10, 0.1, -24), Vector3(10, 0.1, -46)]
	refuerzos([["ENFERMO"], ["CORREDOR"], ["ENFERMO"], ["CORREDOR"], ["INFLADO"]], puntos, 9, 1.0, func(): return va[0] >= 1.0)
	var avisos := [[0.3, "DOCTORA", "¡Treinta por ciento! ¡No me tiren los frascos!"], [0.6, "DOCTORA", "¡Está cambiando de color! Eso es bueno. Creo."], [0.85, "DOCTORA", "¡Ya casi! ¿Y ese ruido en el patio?"]]
	while va[0] < 1.0:
		var alguien := c.heroes().any(func(h): return h.vivo() and Vector2(h.global_position.x, h.global_position.z + 35).length() < 12.0)
		if alguien:
			va[0] += 0.25 / 60.0
		objetivo("Defiendan el laboratorio: antídoto %d%%" % mini(99, int(va[0] * 100)) if alguien else "¡Vuelvan al laboratorio! Sin nadie, la mezcla se detiene", Vector3.INF if alguien else Vector3(0, 0, -35))
		if avisos and va[0] > avisos[0][0]:
			decir(avisos[0][1], avisos[0][2])
			avisos.pop_front()
		await esperar(0.25)
	await limpiar()
	c.retirar(dra)
	c.abrir("patio")

func _paciente() -> void:
	musica("pueblo")
	c.abrir("patio")
	await objetivo_llegar("Vean qué hay en el patio", Vector3(0, 0, -55), 5.0)
	c.cerrar("patio")
	traer(-49.0)
	var a := c.actor("PACIENTE", Vector3(0, 0.1, -68), PI)
	await cine([
		[Vector3(-6, 1.2, -57), Vector3(0, 2.4, -68), Vector3(-3, 1.2, -60), Vector3(0, 3.0, -68), "DOCTORA", "Ese es Ramón, el enfermero. Carcajada probó el gas en él. Le decimos Paciente Cero."],
		[Vector3(3, 3.2, -62), Vector3(0, 3.0, -68), Vector3(1.8, 3.2, -63.6), Vector3(0, 3.2, -68), "PACIENTE", "TUR... NO... NOCHEEEE..."],
		[Vector3(-16, 3, -56), Vector3(-24, 1.6, -60), Vector3(-18, 2.6, -57), Vector3(-24, 1.6, -60), "DOCTORA", "¡Los tanques verdes lo curan! ¡Rómpanlos primero, y no lo lastimen de más!"],
	])
	c.retirar(a)
	musica("jefe")
	c.destapar([0, 1, 2])
	objetivo("Rompan los tanques verdes: mientras quede uno, se cura")
	var j := await jefe("PACIENTE", Vector3(0, 0.1, -66))
	var seg := 0.0
	var aviso := false
	while j.vivo():
		var sanos := c.maquinas.filter(func(q): return q.sana()).size()
		if sanos == 0 and not aviso:
			aviso = true
			objetivo("¡Ya no se cura! Duerman al Paciente Cero")
			decir("DOCTORA", "¡Ahora sí! ¡Buenas noches, Ramón!")
		seg += 0.25
		if sanos and seg >= 1.0:
			seg = 0.0
			j.vida = mini(j.vida_max, j.vida + 4 * sanos)
		await esperar(0.25)
	sin_jefes()
	musica("")
	await limpiar()
	await esperar(1.0)
	for k in 7: # el pueblo se despierta
		var p := c.actor(["P1", "BM", "BT", "P7", "P5", "P3", "P2"][k], Vector3(-7.5 + 2.5 * k, 0.1, 27 - 1.5 * (k % 2)), PI, 1)
		if p:
			p.nombre = "Vecino"
	musica("calle")
	await cine([
		[Vector3(6, 4.5, 38), Vector3(0, 1.2, 27), Vector3(3, 2.4, 35), Vector3(0, 1.3, 27), "DOCTORA", "Lo largamos por los regadores de la plaza. ¡Miren! ¡Se están despertando!"],
		[Vector3(-4, 1.8, 31), Vector3(-2, 1.4, 27), Vector3(-2, 1.7, 30.4), Vector3(0, 1.4, 27), "BT", "¿Qué hago en la calle en ojotas? ¿Y por qué tengo ganas de morder a mi cuñado?"],
		[Vector3(4, 2.4, -56), Vector3(0, 1.3, -60), Vector3(2.6, 2.0, -56.6), Vector3(0, 1.3, -60), "H1", "En la ropa de Ramón había un recibo: el gas se carga en un barco. «La Carcajada de los Mares»."],
		[Vector3(-4, 2.4, -56), Vector3(0, 1.3, -60), Vector3(-3, 2.0, -56.6), Vector3(0, 1.3, -60), "H0", "Un barco. Espero que alguno sepa nadar."],
	])
	for p in c.actores.duplicate():
		c.retirar(p)
