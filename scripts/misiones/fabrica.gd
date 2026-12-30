extends "res://scripts/misiones/invitacion.gd"
# Misión 6: romper las cuatro máquinas y lo que salió de ellas.

static var _rotas := [] # si cae el equipo, lo que ya rompieron queda roto

func etapas() -> Array[Callable]:
	return [_entrada, _maquinas, _coloso]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 57), Vector3(0, 0.1, 33), Vector3(0, 0.1, -39)][e]

func preparar(e: int) -> void:
	if e >= 1:
		c.abrir("fabrica")
	if e >= 2:
		c.abrir("sala")
		for q in c.maquinas:
			c.estado.maquinas[q.id] = 0
	elif e == 1 and c.caidas > 0:
		for i in _rotas:
			c.maquinas[i].poner_vida(0)
			c.estado.maquinas[i] = 0
	else:
		_rotas = []

func _entrada() -> void:
	musica("calle")
	await cine([
		[Vector3(-24, 14, 60), Vector3(0, 5, 30), Vector3(-14, 9, 58), Vector3(0, 6, 30), "H0", "«Industrias Risa». Al menos no se esforzaron con el nombre."],
		[Vector3(3, 1.7, 53), Vector3(0, 1.4, 57), Vector3(2, 1.7, 53.6), Vector3(0, 1.4, 57), "H2", "Cuatro máquinas hacen los robots y el gas. Sin máquinas, no hay ejército."],
	])
	musica("fabrica")
	objetivo("Entren a la fábrica")
	await oleada([["ROBOT", 5, Armas.PISTOLA], ["SOLDADO", 5, Armas.RIFLE], ["ROBOT", 3, Armas.SUBFUSIL]], [Vector3(-28, 0.1, 40), Vector3(28, 0.1, 40), Vector3(-10, 0.1, 33.5), Vector3(10, 0.1, 33.5)], 6)
	c.abrir("fabrica")

func _maquinas() -> void:
	musica("fabrica")
	decir("H1", "¡Tiros, golpes, lo que tengan! Cuanto antes las rompan, menos robots salen.")
	c.abrir("fabrica")
	refuerzos([["ROBOT", Armas.PISTOLA], ["ROBOT", Armas.SUBFUSIL], ["ROBOT"], ["SOLDADO", Armas.ESCOPETA], ["ROBOT", Armas.PISTOLA]], [Vector3(-28, 0.1, 11), Vector3(28, 0.1, 25), Vector3(-26, 0.1, -13), Vector3(26, 0.1, -31), Vector3(-10, 0.1, -32), Vector3(10, 0.1, 2)], 6, 2.6, func(): return not c.maquinas.any(func(q): return q.sana()))
	while true:
		var vivas := c.maquinas.filter(func(q): return q.sana())
		_rotas = c.maquinas.filter(func(q): return not q.sana()).map(func(q): return q.id)
		if vivas.is_empty():
			break
		var h := c.heroe_al_azar()
		vivas.sort_custom(func(a, b): return a.global_position.distance_to(h.global_position) < b.global_position.distance_to(h.global_position))
		objetivo("Destruyan las máquinas: faltan %d" % vivas.size(), vivas[0].global_position + Vector3(0, 0, 4.0))
		await esperar(0.5)
	decir("P8", "¡Mis máquinas! ¡Mis hermosas máquinas de dar abrazos con balas!")
	objetivo("Terminen con los que quedan")
	await hasta(func(): return c.enemigos().is_empty())
	c.abrir("sala")

func _coloso() -> void:
	musica("calle")
	await objetivo_llegar("Entren a la sala del fondo", Vector3(0, 0, -44), 5.0)
	c.cerrar("sala")
	traer(-37.0)
	var a := c.actor("COLOSO", Vector3(0, 0.1, -72), PI)
	await cine([
		[Vector3(-8, 1.4, -58), Vector3(0, 3, -72), Vector3(-4, 1.2, -61), Vector3(0, 3.6, -72), "P8", "¿Les gustó la fábrica? ¡Entonces van a amar el modelo de lujo!"],
		[Vector3(3, 4.6, -64), Vector3(0, 4.4, -72), Vector3(2, 4.6, -66.5), Vector3(0, 4.6, -72), "COLOSO", "UNIDAD COLOSO. ORDEN: APLASTAR. MODO: CON GANAS."],
		[Vector3(3, 1.7, -40), Vector3(0, 1.4, -44), Vector3(2, 1.7, -40.6), Vector3(0, 1.4, -44), "H1", "De frente es puro blindaje. ¡Péguenle de atrás, o cuando carga un ataque! ¡Y del láser, a las columnas!"],
	])
	c.retirar(a)
	musica("jefe")
	objetivo("Derroten al Coloso: por atrás, o mientras carga")
	var j := await jefe("COLOSO", Vector3(0, 0.1, -70))
	await caigan([j])
	sin_jefes()
	musica("")
	for k in 5:
		m.explotar(j.global_position + Vector3(randf_range(-3, 3), randf_range(1, 4), randf_range(-3, 3)), 3.0, 0, null, 1.8)
		await esperar(0.3)
	await rendir()
	await cine([
		[Vector3(4, 3, -56), Vector3(0, 1.2, -60), Vector3(2.4, 2.2, -56.6), Vector3(0, 1.2, -60), "H2", "Malas noticias. El último camión salió hace dos días, cargado de gas. Destino: Pueblo Alegre."],
		[Vector3(-4, 2.4, -56), Vector3(0, 1.3, -60), Vector3(-3, 2.0, -56.6), Vector3(0, 1.3, -60), "H0", "¿Dos días? Allá hay una escuela, un hospital... Vamos ya."],
	])
