extends "res://scripts/misiones/invitacion.gd"
# Misión 8: alcanzar el barco del gas en lancha, tomarlo y bajar a La Almirante de su helicóptero.
const LANCHAS := [4, 5, 6]
var _halcon: Nave

func etapas() -> Array[Callable]:
	return [_muelle, _mar, _cubierta, _almirante]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 1.3, 99), Vector3(0, 0.9, 70), Vector3(0, 0.8, 11), Vector3(0, 4.1, -44)][e]

func preparar(e: int) -> void:
	_halcon = m.autos[7]
	_halcon.reponer()
	for i in 7:
		m.autos[i].vaciar()
		m.autos[i].reponer()
	if e >= 3:
		c.abrir("salon")
		c.abrir("proa")
		for i in 4:
			c.maquinas[i].poner_vida(0)
			c.estado.maquinas[i] = 0

func _muelle() -> void:
	musica("calle")
	await cine([
		[Vector3(-30, 14, 78), Vector3(0, 4, -30), Vector3(-18, 10, 74), Vector3(0, 4, -30), "H0", "Ahí está: «La Carcajada de los Mares». Es más grande que mi barrio."],
		[Vector3(3, 2.8, 94), Vector3(0, 2.6, 99), Vector3(2, 2.8, 95), Vector3(0, 2.6, 99), "H1", "Y nosotros vamos a perseguirlo en una lancha que dice «pesca deportiva». Me encanta."],
	])
	musica("pelea")
	objetivo("Tomen el muelle")
	_sacar_del_agua()
	await oleada([["MARINERO", 5, Armas.PISTOLA], ["MARINERO", 3, Armas.RIFLE], ["MARINERO", 3, Armas.BATE]], [Vector3(0, 0.9, 68), Vector3(-9, 1.3, 88), Vector3(9, 1.3, 88), Vector3(-14, 1.3, 97), Vector3(14, 1.3, 98), Vector3(0, 1.3, 114)], 7)

# El marinero que se cae nadando abajo del muelle no se puede alcanzar, y la parte no terminaba nunca.
func _sacar_del_agua() -> void:
	var t := {}
	while c.etapa == 0:
		for p in c.enemigos():
			t[p] = t.get(p, 0.0) + 0.5 if p.vivo() and p.nadando else 0.0
			if t[p] > 3.0:
				t[p] = 0.0
				p.global_position = Vector3(-2.0 if p.global_position.x < 0 else 2.0, 0.9, 67)
				p.velocity = Vector3.ZERO
		await esperar(0.5)

func _mar() -> void:
	musica("mar")
	objetivo("Súbanse a una lancha (E)", Vector3(-4, 0, 66))
	await hasta(func(): return c.heroes().any(func(h): return m.es_persona(h) and h.auto != null))
	decir("H2", "¡Uno maneja y los demás tiran! ¡Vienen tres lanchas!")
	torretas([0, 1], 60.0, 3)
	var tripulan := {}
	for k in 3:
		var v: Auto = m.autos[LANCHAS[k]]
		v.global_position = [Vector3(-55, 0, 20), Vector3(55, 0, 20), Vector3(-30, 0, -100)][k]
		tripulan[v] = []
		for n in 2:
			var p := c.poner("MARINERO", v.global_position + Vector3(n * 2 - 1, 0.5, 0), [Armas.PISTOLA, Armas.SUBFUSIL][n])
			if p:
				v.subir(p)
				tripulan[v].append(p)
		await esperar(1.0)
	var quedan := 3
	while quedan > 0:
		quedan = 0
		for v: Auto in tripulan:
			var gente: Array = tripulan[v].filter(func(p): return p.vivo())
			if gente.is_empty():
				continue
			if not v.sano() or gente.all(func(p): return p.auto == null): # hundida: los que quedaron en el agua se van
				for p in gente:
					p.danar(9999, Vector3.UP * 4.0, null, "explosion")
				continue
			quedan += 1
		c.cambiar("quedan", quedan)
		objetivo("Hundan las lanchas: faltan %d" % quedan)
		acercar_vehiculo([0, 1, 2, 3], 5.0)
		await esperar(0.5)
	c.cambiar("quedan", 0)
	decir("H0", "¡Camino libre! ¡A la popa, por la rampa de atrás!")
	objetivo("Suban al barco por atrás", Vector3(0, 0.6, 11))
	while not c.heroes().any(func(h): return h.vivo() and m.es_persona(h) and h.auto == null and absf(h.global_position.x) < 9.0 and h.global_position.z < 17.5 and h.global_position.z > -80 and h.global_position.y > 0.3):
		acercar_vehiculo([0, 1, 2, 3], 7.0)
		await esperar(0.5)

# El que cae al agua vuelve a la cubierta: los bots enseguida, las personas si no encuentran la escalera.
func _rescatar() -> void:
	var t := {}
	while true:
		for p in c.heroes() + c.enemigos():
			t[p] = t.get(p, 0.0) + 0.5 if p.vivo() and p.nadando else 0.0
			if t[p] > (9.0 if m.es_persona(p) else 1.5):
				t[p] = 0.0
				var con := c.lider(p) if p.equipo == 1 else null
				var z := -52.0 if c.etapa == 3 else clampf(p.global_position.z, -26.0, -4.0)
				p.global_position = c.lugar_libre(con.global_position, 1.5, 4.0) if con and not con.nadando else Vector3(-1.5 if p.global_position.x < 0 else 1.5, 4.1, z)
				p.velocity = Vector3.ZERO
		await esperar(0.5)

func _cubierta() -> void:
	musica("mar")
	decir("P8", "¡Polizones! ¡Avisen a la cocina que hay tres platos más para los tiburones!")
	objetivo("Tomen la cubierta")
	torretas([0, 1], 40.0, 5)
	_rescatar()
	await oleada([["MARINERO", 6, Armas.SUBFUSIL], ["MARINERO", 4, Armas.ESCOPETA], ["MARINERO", 3, Armas.ESPADA], ["FORZUDO", 1]], [Vector3(-7, 4.1, -27), Vector3(7, 4.1, -27), Vector3(0, 4.1, -28), Vector3(-6.5, 4.1, -14.5), Vector3(6.5, 4.1, -14.5)], 8)
	c.abrir("salon")
	await objetivo_llegar("Entren al salón", Vector3(0, 4, -33.5), 5.0)
	c.destapar([2, 3])
	musica("pelea")
	decir("H1", "¡Los motores están acá! Sin motores, este barco es un hotel.")
	refuerzos([["MARINERO", Armas.PISTOLA], ["MARINERO", Armas.ESPADA], ["MARINERO", Armas.ESCOPETA]], [Vector3(-3, 4.1, -45), Vector3(3, 4.1, -45), Vector3(0, 4.1, -44)], 5, 2.4, func(): return not c.maquinas[2].sana() and not c.maquinas[3].sana())
	objetivo("Rompan los dos motores", Vector3(0, 4, -38))
	await rotas([2, 3])
	await limpiar()
	c.abrir("proa")

func _almirante() -> void:
	musica("calle")
	await objetivo_llegar("Salgan a la proa", Vector3(0, 4, -52), 4.0)
	c.cerrar("proa")
	traer(-47.5)
	_rescatar()
	_halcon.salir(Vector3(26, 16, -84))
	_halcon.tranquila = true
	_halcon.quieta = Vector3(14, 10, -78)
	await cine([
		[Vector3(-3, 5.4, -55), Vector3(16, 11, -80), Vector3(-1, 5.6, -57), Vector3(14, 11, -78), "ALMIRANTE", "Yo hundí cuarenta barcos. Cuarenta y uno, contando este, que por su culpa ya hace agua."],
		[Vector3(3, 5.8, -56), Vector3(0, 5.4, -52), Vector3(2, 5.7, -55), Vector3(0, 5.4, -52), "H2", "Tiene un helicóptero dorado. ¿Por qué los malos siempre tienen la mejor movilidad?"],
		[Vector3(-4, 5.2, -56), Vector3(-6.6, 4.6, -53), Vector3(-4.6, 5.0, -55), Vector3(-6.6, 4.6, -53), "H0", "Hay bazoocas en la cubierta. ¡A las turbinas de los costados!"],
	])
	musica("jefe")
	_halcon.alrededor = Vector3(0, 4, -64)
	_halcon.quieta = Vector3.INF
	_halcon.tranquila = false
	c.destapar([4, 5])
	objetivo("Rompan las dos turbinas de El Halcón")
	c.cambiar("jefes", [[-1, 0, "El Halcón", [4, 5]]])
	var puntos := [Vector3(-7, 4.1, -48.6), Vector3(7, 4.1, -48.6)]
	refuerzos([["MARINERO", Armas.PISTOLA]], puntos, 2, 6.0, func(): return _halcon.cayendo or _halcon.rendida)
	await hasta(func(): return _halcon.cayendo or _halcon.rendida)
	sin_jefes()
	objetivo("")
	await hasta(func(): return _halcon.rendida)
	await limpiar()
	var a := c.actor("ALMIRANTE", Vector3(0, 4.1, -70), PI)
	await cine([
		[Vector3(-3, 4.8, -63), Vector3(0, 5.6, -70), Vector3(-1.6, 4.9, -65), Vector3(0, 5.8, -70), "ALMIRANTE", "Era un regalo de mi madre. Saquen los sables. Esto ahora es personal."],
	])
	c.retirar(a)
	objetivo("Derroten a La Almirante")
	var j := await jefe("ALMIRANTE", Vector3(0, 4.1, -68))
	await caigan([j])
	sin_jefes()
	musica("")
	await limpiar()
	for k in 5:
		m.explotar(Vector3(randf_range(-8, 8), 5, randf_range(-40, -5)), 3.0, 0, null, 1.8)
		await esperar(0.3)
	await cine([
		[Vector3(4, 6.4, -58), Vector3(0, 5.2, -62), Vector3(3, 6.0, -58.6), Vector3(0, 5.2, -62), "H1", "Miren este mapa: una isla que no figura en ningún lado. «Criadero». ¿Criadero de qué?"],
		[Vector3(-50, 24, 30), Vector3(0, 4, -30), Vector3(-60, 26, 34), Vector3(0, 4, -30), "H0", "¡Lo vemos en el bote! ¡Esto se hunde! ¡Mujeres, niños y nosotros primero!"],
	])
