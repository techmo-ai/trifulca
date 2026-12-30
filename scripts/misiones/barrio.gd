extends "res://scripts/misiones/invitacion.gd"
# Misión 3: sacar a los vecinos de las casas en llamas y frenar a los hermanos Fósforo.
const REFUGIO := Vector3(0, 0.1, 50)
const GENTE := ["P1", "BM", "P7", "BT"]
const GRACIAS := ["¡Gracias! ¡Pensé que no venía nadie!", "¡Al fin! ¡Esos dos están locos!", "¡Mi casa! Bueno, por lo menos salí yo.", "¡Tienen un camión lleno de nafta en la plaza!"]

func etapas() -> Array[Callable]:
	return [_primeros, _ultimos, _plaza]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 48), Vector3(0, 0.1, 22), Vector3(0, 0.1, -15)][e]

func preparar(e: int) -> void:
	if e >= 2:
		c.abrir("plaza")

func _primeros() -> void:
	musica("calle")
	await cine([
		[Vector3(-14, 12, 52), Vector3(-4, 2, 20), Vector3(-4, 9, 50), Vector3(0, 2, 10), "H0", "Llegamos tarde. Está todo prendido fuego."],
		[Vector3(-11, 2.4, 44), Vector3(-20, 1.5, 38), Vector3(-11.5, 1.9, 41), Vector3(-20, 1.6, 38), "H1", "¡Hay gente adentro! Pasen cuando baja la llama. Y si se prenden fuego, ¡a rodar!"],
	])
	decir("H2", "Yo me encargo de los que tienen lanzallamas. O lo intento.")
	musica("pelea")
	await rescatar([0, 1], [["PIRO", 4, Armas.LANZALLAMAS], ["MIMO", 5, Armas.SUBFUSIL]], [Vector3(-34, 0.1, 18), Vector3(34, 0.1, 18), Vector3(-8, 0.1, 12), Vector3(8, 0.1, 5)])

func _ultimos() -> void:
	musica("pelea")
	decir("H0", "Quedan dos casas más adelante. ¡Vamos!")
	await rescatar([2, 3], [["PIRO", 6, Armas.LANZALLAMAS], ["MIMO", 5, Armas.RIFLE], ["FORZUDO", 1]], [Vector3(-36, 0.1, 12), Vector3(36, 0.1, 10), Vector3(-10, 0.1, -16), Vector3(12, 0.1, -16), Vector3(0, 0.1, -17)])
	c.abrir("plaza")

func rescatar(cuales: Array, grupos: Array, puntos: Array) -> void:
	var quedan := cuales.duplicate()
	var gente := {}
	for k in cuales:
		var p := c.poner(GENTE[k], mapa.casas[k], -1, 1)
		p.nombre = "Vecino"
		p.vida = p.vida_max
		p.rol = {"modo": "vecino"}
		p.remove_meta("va") if p.has_meta("va") else null
		gente[k] = p
	m.red.mandar_plantel()
	oleada(grupos, puntos, 6)
	while quedan:
		var cerca := Vector3.INF
		for k in quedan.duplicate():
			var p: Peleador = gente[k]
			if p.has_meta("va"):
				if p.global_position.z > REFUGIO.z - 12.0:
					quedan.erase(k)
					p.remove_meta("va")
					c.retirar(p)
				continue
			if c.heroes().any(func(h): return h.vivo() and h.global_position.distance_to(p.global_position) < 2.6):
				p.set_meta("va", REFUGIO + Vector3(k, 0, 0))
				c.emitir("dice", [GENTE[k], GRACIAS[k], 3.0])
			elif cerca == Vector3.INF:
				cerca = p.global_position
		objetivo("Saquen a los vecinos de las casas" if cerca != Vector3.INF else "Cubran a los vecinos hasta la salida", cerca)
		await esperar(0.2)
	objetivo("Terminen con los pirómanos")
	await hasta(func(): return c.enemigos().is_empty() and c.estado.quedan == 0)

func _plaza() -> void:
	musica("calle")
	await objetivo_llegar("Los hermanos Fósforo están en la plaza", Vector3(0, 0, -27), 7.0)
	c.cerrar("plaza")
	traer(-21.0)
	var el := c.actor("FOSFORO", Vector3(-1.6, 0.1, -36), PI)
	var ella := c.actor("FOSFORA", Vector3(1.6, 0.1, -36), PI)
	await cine([
		[Vector3(0, 1.4, -30), Vector3(0, 1.8, -36), Vector3(-1, 1.5, -31.5), Vector3(-1.2, 1.9, -36), "FOSFORO", "¿Oyeron, hermanita? Vinieron los bomberos."],
		[Vector3(3.4, 1.7, -32), Vector3(1.6, 1.8, -36), Vector3(2.6, 1.7, -32.6), Vector3(1.6, 1.8, -36), "FOSFORA", "¡Qué lindo! Siempre quise ver cómo se quema un héroe."],
		[Vector3(2.5, 1.7, -23), Vector3(0, 1.4, -27), Vector3(1.8, 1.7, -23.6), Vector3(0, 1.4, -27), "H1", "Están en una estación de servicio y tiran fuego. Alguien les tiene que decir."],
	])
	c.retirar(el)
	c.retirar(ella)
	musica("jefe")
	objetivo("Derroten a los hermanos Fósforo")
	var a := await jefe("FOSFORO", Vector3(-8, 0.1, -34))
	var b := await jefe("FOSFORA", Vector3(8, 0.1, -49))
	await caigan([a, b])
	sin_jefes()
	musica("")
	await limpiar()
	await esperar(1.0)
	await cine([
		[Vector3(4, 2.6, -34), Vector3(0, 1.3, -30), Vector3(3, 2.2, -33.6), Vector3(0, 1.3, -30), "H2", "Mapa, llaves y una ruta marcada en rojo: el convoy del General sale al mediodía."],
		[Vector3(-4, 2.4, -34), Vector3(0, 1.3, -30), Vector3(-3, 2.0, -33.6), Vector3(0, 1.3, -30), "H0", "Entonces nosotros también. Pero esta vez, sobre ruedas."],
	])
