extends "res://scripts/misiones/invitacion.gd"
# Misión 4: a la caza del convoy, y del camión que lo cuida.
var _camion: Camion
var _t := {}

func etapas() -> Array[Callable]:
	return [_parador, _persecucion, _aplanadora]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 47), Vector3(0, 0.1, 54), Vector3(0, 0.1, 54)][e]

func mirada(_e: int) -> float:
	return PI

func preparar(_e: int) -> void:
	_camion = m.autos[9]
	_camion.reponer()
	_camion.en_marcha = false

func _parador() -> void:
	musica("calle")
	await cine([
		[Vector3(-30, 16, 84), Vector3(0, 2, 40), Vector3(-16, 9, 74), Vector3(0, 2, 42), "H2", "El parador El Topo. Por esta ruta pasa todo lo que el General Hierro no quiere que nadie vea."],
		[Vector3(-6, 1.7, 52), Vector3(-10, 1, 59), Vector3(-5, 2.0, 53), Vector3(-9, 1, 59), "H0", "Mirá qué lindos esos buggies. Y con ametralladora de regalo."],
		[Vector3(4, 1.7, 51), Vector3(0, 1.4, 47), Vector3(3, 1.7, 50.5), Vector3(0, 1.4, 47), "H1", "Los dueños no parecen muy contentos de vernos."],
	])
	musica("pelea")
	objetivo("Peleen con los forajidos del parador")
	await oleada([["FORAJIDO", 5, Armas.PISTOLA], ["FORAJIDO", 3, Armas.ESCOPETA], ["FORAJIDO", 3, Armas.BATE]], [Vector3(-26, 0.1, 58), Vector3(26, 0.1, 58), Vector3(-22, 0.1, 37), Vector3(22, 0.1, 37), Vector3(0, 0.1, 70)], 7)

func _persecucion() -> void:
	musica("ruta")
	objetivo("Súbanse a un buggy (E)", Vector3(-9, 0, 58))
	await _hasta_subir()
	decir("H1", "¡Los demás suban atrás! Desde ahí también se tira.")
	objetivo("Destruyan a la escolta. Al que maneja también le andan las balas: clic")
	# Autos enemigos con gente arriba, que llegan por la ruta
	var gente := []
	var tandas := [[4, 2, Vector3(-60, 0.4, 74), -PI * 0.5], [5, 2, Vector3(60, 0.4, 74), PI * 0.5], [7, 1, Vector3(74, 0.4, 66), PI * 0.5], [6, 2, Vector3(-80, 0.4, 66), -PI * 0.5], [8, 1, Vector3(80, 0.4, 70), PI * 0.5]]
	for t in tandas.slice(0, maxi(3, c.cuantos(5))):
		var v: Auto = m.autos[t[0]]
		v.reponer()
		v.global_position = t[2]
		v.rumbo = t[3]
		for k in t[1]:
			var p := c.poner("FORAJIDO", t[2] + Vector3(0, 0, 3 + k), Armas.SUBFUSIL if k else Armas.PISTOLA)
			if p:
				v.subir(p)
				gente.append(p)
		await esperar(5.0)
	while gente.any(func(p): return p.vivo()):
		c.cambiar("quedan", gente.filter(func(p): return p.vivo()).size())
		_auxilio()
		await esperar(0.4)
	c.cambiar("quedan", 0)

func _hasta_subir() -> void:
	await hasta(func(): return c.heroes().any(func(h): return h.auto != null and m.es_persona(h)))

func _aplanadora() -> void:
	musica("calle")
	await cine([
		[Vector3(-18, 3, -60), Vector3(0, 3, -74), Vector3(-15, 2.0, -66), Vector3(0, 3, -74), "GENERAL", "¿Unos callejeros pararon mi convoy? Suelten a La Aplanadora."],
		[Vector3(16, 7, -62), Vector3(2, 3, -74), Vector3(12, 5, -64), Vector3(0, 3, -74), "H0", "Eso no es un camión. Es un edificio con ruedas."],
		[Vector3(12, 3, -80), Vector3(4, 3, -74), Vector3(10, 4, -82), Vector3(5, 3, -74), "H2", "Torretas arriba, tanques a los costados y el motor atrás. ¡Rompan todo, en ese orden o en cualquiera!"],
	])
	musica("jefe")
	objetivo("Rompan las torretas y los tanques de La Aplanadora")
	c.cambiar("jefes", [[-1, 0, "La Aplanadora"]])
	_camion.arrancar()
	_disparar_torretas()
	while not [0, 1, 2, 3].all(func(i): return not c.maquinas[i].sana()):
		_auxilio()
		await esperar(0.4)
	c.destapar([4])
	c.emitir("titulo", ["", "¡El motor quedó al aire!"])
	objetivo("¡Al motor, atrás del camión!")
	while c.maquinas[4].sana():
		_auxilio()
		await esperar(0.4)
	_camion.en_marcha = false
	sin_jefes()
	musica("")
	for k in 6:
		m.explotar(_camion.global_transform * Vector3(randf_range(-2, 2), 3, randf_range(-5, 6)), 3.0, 0, null, 1.6)
		await esperar(0.35)
	await esperar(1.0)
	var o := _camion.global_position
	await cine([
		[o + Vector3(12, 5, 12), o + Vector3(0, 2, 0), o + Vector3(9, 4, 9), o + Vector3(0, 2, 0), "H1", "En la cabina hay un pase. «Archivo Central. Acceso de noche. Prohibido hablar»."],
		[o + Vector3(-9, 3, 11), o + Vector3(0, 2, 0), o + Vector3(-7, 3, 9), o + Vector3(0, 2, 0), "H0", "Ahí tienen que estar los planos de lo que están armando. Esta vez entramos sin hacer ruido."],
	])

func _disparar_torretas() -> void:
	var gira := 0.0
	while c.maquinas[0].sana() or c.maquinas[1].sana():
		for i in 2:
			var q := c.maquinas[i]
			var o := c.cercano(q.global_position)
			if q.sana() and o and fmod(gira + i * 1.3, 2.8) < 1.1 and o.global_position.distance_to(q.global_position) < 48.0:
				c.tirar(q.global_transform * Vector3(0, 1.1, 0) + (o.pecho() - q.centro()).normalized() * 1.8, o.pecho() + o.velocity * 0.1, 7, [q.get_rid(), _camion.get_rid()], 0.05)
		gira += 0.14
		await esperar(0.14)

# Nadie se queda a pie: si pasa un rato sin vehículo a mano, le acercan uno.
func _auxilio() -> void:
	for h in c.heroes():
		if not m.es_persona(h) or not h.vivo() or h.auto or m.autos.slice(0, 4).any(func(a): return a.sano() and a.conductor == null and a.global_position.distance_to(h.global_position) < 26.0):
			_t[h] = 0.0
			continue
		_t[h] = _t.get(h, 0.0) + 0.4
		if _t[h] < 4.0:
			continue
		_t[h] = 0.0
		for a in m.autos.slice(0, 4):
			if a.ocupantes().is_empty():
				a.reponer()
				a.global_position = c.lugar_libre(h.global_position, 5.0, 9.0) + Vector3.UP * 0.4
				c.humo(a.global_position)
				c.emitir("dice", ["H1", "¡Ahí te dejo otro! No lo choques.", 2.5])
				break
