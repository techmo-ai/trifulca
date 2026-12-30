extends "res://scripts/misiones/invitacion.gd"
# Misión 9: el criadero de dinosaurios, la huida en auto y el Tiranosaurio.
const LLEGADA := -682.0
const CARGA := 18.0 # segundos entre descargas de una torre
static var _le_queda := 1.0 # lo que se le sacó durante la huida, no vuelve

func etapas() -> Array[Callable]:
	return [_playa, _criadero, _huida, _crater]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 80), Vector3(0, 0.1, 28), Vector3(0, 0.1, -14), Vector3(0, 0.1, -697)][e]

func preparar(e: int) -> void:
	for i in m.autos.size():
		m.autos[i].vaciar()
		m.autos[i].reponer()
	if e >= 2:
		for i in 4:
			c.maquinas[i].poner_vida(0)
			c.estado.maquinas[i] = 0
	if e >= 1:
		c.abrir("cerca")
	if e >= 3:
		c.abrir("crater")
	else:
		_le_queda = 1.0

func _playa() -> void:
	musica("selva")
	await cine([
		[Vector3(-34, 18, 96), Vector3(0, 3, 40), Vector3(-22, 12, 94), Vector3(0, 3, 44), "H1", "La isla que no está en los mapas. Tiene palmeras, arena blanca... y huesos del tamaño de un colectivo."],
		[Vector3(-3, 1.8, 84), Vector3(0, 1.5, 80), Vector3(-2, 1.8, 83.2), Vector3(0, 1.5, 80), "H0", "Seguro que son de vaca."],
		[Vector3(3, 1.8, 84), Vector3(0, 1.5, 80), Vector3(2, 1.8, 83.2), Vector3(0, 1.5, 80), "H2", "¿De qué vaca?"],
	])
	musica("pelea")
	objetivo("¡Raptores! Aguanten en la playa")
	await oleada([["RAPTOR", 12]], [Vector3(-26, 0.1, 58), Vector3(26, 0.1, 57), Vector3(0, 0.1, 46), Vector3(-32, 0.1, 76), Vector3(33, 0.1, 80)], 6)
	decir("H1", "No era de vaca.")
	c.abrir("cerca")

func _criadero() -> void:
	musica("selva")
	await objetivo_llegar("Entren al criadero", Vector3(0, 0, 25), 5.0)
	await cine([
		[Vector3(-8, 4, 24), Vector3(-18, 1.5, 12), Vector3(-11, 3, 21), Vector3(-18, 1.5, 12), "P8", "¿Les gusta mi granja? El General quería soldados que no pidan sueldo. ¡Estos se conforman con comerse al cartero!"],
		[Vector3(8, 4, 24), Vector3(18, 1.5, 12), Vector3(11, 3, 21), Vector3(18, 1.5, 12), "H0", "Cuatro incubadoras. Ni un huevo más para este payaso."],
	])
	musica("pelea")
	var listas := func(): return [0, 1, 2, 3].all(func(i): return not c.maquinas[i].sana())
	refuerzos([["RAPTOR"], ["SOLDADO", Armas.SUBFUSIL], ["RAPTOR"], ["SOLDADO", Armas.ESCOPETA], ["RAPTOR"]], [Vector3(-32, 0.1, 20), Vector3(32, 0.1, 24), Vector3(-32, 0.1, -6), Vector3(32, 0.1, -7), Vector3(0, 0.1, -8)], 5, 2.8, listas)
	while not listas.call():
		var faltan := range(4).filter(func(i): return c.maquinas[i].sana())
		var cerca: Vector3 = c.maquinas[faltan[0]].global_position
		objetivo("Rompan las incubadoras: faltan %d" % faltan.size(), cerca)
		await esperar(0.4)
	objetivo("Limpien el criadero")
	await limpiar()

# El Tiranosaurio los corre por el cañón.
func _huida() -> void:
	musica("selva")
	var a := c.actor("REX", Vector3(0, 0.1, 6), 0.0)
	await cine([
		[Vector3(-7, 2, -16), Vector3(0, 3, -10), Vector3(-6, 1.6, -17), Vector3(0, 3.5, -10), "H2", "¿Escuchan? Pum... pum... Alguien camina muy pesado del otro lado del portón."],
		[Vector3(5, 1.8, -18), Vector3(0, 1.4, -14), Vector3(4, 1.8, -17.5), Vector3(0, 1.4, -14), "H0", "Tranquilos. El cartel dice «no abrir nunca». Mientras no lo abramos..."],
	])
	c.abrir("norte")
	for k in 4:
		m.explotar(Vector3(-4.5 + 3 * k, 2.5, -10), 2.0, 0, null, 1.8)
	m.sonar("rugido", Vector3(0, 3, -4))
	await cine([
		[Vector3(-4, 1.2, -13), Vector3(0, 3.4, 4), Vector3(-3, 1.0, -9), Vector3(0, 3.6, 4), "H1", "¡¡A LOS AUTOS!!"],
	])
	var donde := a.global_position if a else Vector3(0, 0.1, 6)
	c.retirar(a)
	musica("ruta")
	objetivo("¡Suban a algo y escapen por el cañón! (E)", Vector3(0, 0, -19))
	var rex: Peleador = null
	while rex == null:
		rex = c.poner("REX", donde)
		await esperar(0.1)
	rex.set_meta("caza", 0.0) # primero ruge: les da un momento para subir
	rex.proteccion = 5.0
	c.cambiar("jefes", [[m.peleadores.find(rex), rex.vida_max]])
	await esperar(3.5)
	rex.set_meta("caza", 1.0)
	decir("H2", "¡El que no maneja, que le tire! ¡Todo lo que le saquen ahora, después no lo tiene!")
	var mojon := -80.0
	var piso_vida := int(rex.vida_max * 0.5)
	var tirar := 0.0
	while true:
		var primero := INF
		for h in c.heroes():
			if h.vivo() and m.es_persona(h):
				primero = minf(primero, h.global_position.z)
		if primero < LLEGADA + 90.0:
			c.abrir("crater")
		if primero < LLEGADA:
			break
		objetivo("¡Escapen! Faltan %d m" % maxi(0, roundi(primero - LLEGADA) if primero < INF else 0), Vector3(0, 0, LLEGADA - 4.0))
		acercar_vehiculo([0, 1, 2, 3, 4], 3.0)
		rex.vida = maxi(rex.vida, piso_vida) # cae recién en el cráter
		if primero < INF and rex.global_position.z > primero + 45.0: # quedó muy atrás
			var z := primero + 26.0
			rex.global_position = Vector3(m.mapa.eje(z), 0.2, z)
		if primero < mojon:
			mojon -= 62.0
			var z := primero - 45.0
			if z > LLEGADA + 20.0: # derrumbes adelante y raptores a los costados
				for k in 4:
					c.bomba(Vector3(m.mapa.eje(z - 7 * k) + randf_range(-6, 6), 0, z - 7 * k), 2.6, 1.9 + 0.3 * k, 26)
				for l in [-1.0, 1.0]:
					if c.enemigos().size() < c.cuantos(5):
						c.poner("RAPTOR", Vector3(m.mapa.eje(z) + 9.0 * l, 0.1, z))
		await esperar(0.25)
	_le_queda = clampf(rex.vida / float(rex.vida_max), 0.5, 1.0)
	sin_jefes()
	rex.remove_meta("caza")
	for p in c.enemigos():
		c.retirar(p)
	c.abrir("crater")

func _crater() -> void:
	musica("")
	c.abrir("crater")
	await objetivo_llegar("Entren al cráter", Vector3(0, 0, -706), 6.0)
	var a := c.actor("REX", Vector3(0, 0.1, -695), 0.0)
	c.cerrar("crater")
	traer(-693.0)
	m.sonar("rugido", Vector3(0, 3, -695))
	await cine([
		[Vector3(-7, 1.4, -708), Vector3(0, 3.6, -695), Vector3(-5, 1.2, -704), Vector3(0, 3.8, -695), "H0", "No hay salida. Y nos siguió. Me cae mal este bicho."],
		[Vector3(-6, 3, -722), Vector3(-15, 5, -712), Vector3(-9, 2.6, -719), Vector3(-15, 6, -712), "H1", "¡Las torres eléctricas! Si se arrima a una con luz... ¡llévenlo hasta ahí!"],
	])
	c.retirar(a)
	musica("jefe")
	objetivo("Lleven al Tiranosaurio a las torres: el rayo lo atonta")
	var j := await jefe("REX", Vector3(0, 0.1, -700))
	j.vida = int(j.vida_max * _le_queda)
	var listas := [0.0, 0.0, 0.0, 0.0]
	while j.vivo():
		for i in 4:
			listas[i] -= 0.2
			var t: Vector3 = m.mapa.TORRES[i]
			if listas[i] <= 0.0 and Vector2(j.global_position.x - t.x, j.global_position.z - t.z).length() < 6.5:
				listas[i] = CARGA
				c.emitir("tiro", [t + Vector3.UP * 7.6, j.pecho()])
				c.emitir("tiro", [t + Vector3.UP * 7.4, j.pecho() + Vector3.UP])
				m.sonar("laser", t)
				m.sonar("rugido", j.pecho())
				j.danar(90, Vector3.ZERO, c.cercano(t), "rayo")
				if j.vivo():
					m._bots[m.peleadores.find(j)].jefe.atontar(2.4)
		var llenas := listas.filter(func(x): return x <= 0.0).size()
		objetivo("Lleven al Tiranosaurio a las torres: %d cargadas" % llenas)
		await esperar(0.2)
	sin_jefes()
	musica("")
	await limpiar()
	musica("calle")
	var amigo: Auto = m.autos[4]
	amigo.reponer()
	amigo.global_position = Vector3(3, 0.1, -720)
	amigo.rumbo = PI * 0.6
	await cine([
		[Vector3(-3, 1.8, -715), Vector3(3, 1.2, -720), Vector3(-1, 1.6, -717), Vector3(3, 1.2, -720), "H2", "Miren a este. Tiene montura y todo. ¿Nos lo quedamos? Le pongo Pancho."],
		[Vector3(6, 2.4, -716), Vector3(3, 1.2, -720), Vector3(5, 2.0, -717.5), Vector3(3, 1.2, -720), "H0", "Pancho viene con nosotros. Votación cerrada."],
		[Vector3(-14, 3, -730), Vector3(0, 14, -760), Vector3(-10, 2, -732), Vector3(0, 30, -760), "H1", "Eh... ¿desde cuándo hay tres lunas? ¿Y por qué una viene para acá?"],
	])
