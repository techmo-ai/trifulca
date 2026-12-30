extends "res://scripts/misiones/invitacion.gd"
# Misión 2: qué hay de verdad adentro del frigorífico, y quién lo cuida.

func etapas() -> Array[Callable]:
	return [_playa, _fria, _corte, _matadero]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 50), Vector3(0, 0.1, 25), Vector3(0, 0.1, -0.5), Vector3(0, 0.1, -28.5)][e]

func preparar(e: int) -> void:
	for k in e:
		c.abrir(["playa", "fria", "corte"][k])

func _playa() -> void:
	musica("calle")
	await cine([
		[Vector3(-18, 9, 54), Vector3(0, 3, 28), Vector3(-9, 6, 52), Vector3(0, 4, 28), "H0", "Frigorífico Don Beto. Tres de la mañana y todas las luces prendidas."],
		[Vector3(3, 1.6, 46.5), Vector3(0, 1.4, 50), Vector3(2, 1.6, 46.8), Vector3(0, 1.4, 50), "H2", "Y huele a algo peor que carne. Entremos por la playa de carga."],
	])
	objetivo("Tomen la playa de carga")
	musica("pelea")
	await oleada([["MATARIFE", 5, Armas.HACHA], ["MIMO", 5, Armas.SUBFUSIL], ["MATARIFE", 3]], [Vector3(-20, 0.1, 47), Vector3(20, 0.1, 46), Vector3(-13, 0.1, 31), Vector3(13, 0.1, 30.5), Vector3(5, 0.1, 31)], 7)
	c.abrir("playa")

func _fria() -> void:
	musica("calle")
	decir("H1", "Qué frío. Esas reses cuelgan de un cable: si alguien le tira al cable...")
	objetivo("Crucen la cámara fría", Vector3(0, 0, 17))
	await pasar(20.0)
	musica("pelea")
	await oleada([["MATARIFE", 7, Armas.HACHA], ["MIMO", 4, Armas.ESCOPETA], ["FORZUDO", 1]], [Vector3(-20, 0.1, 5), Vector3(20, 0.1, 5), Vector3(-21, 0.1, 13), Vector3(21, 0.1, 13)], 7)
	c.abrir("fria")

func _corte() -> void:
	musica("calle")
	objetivo("Revisen la sala de corte", Vector3(16, 0, -12))
	await llegar(Vector3(16, 0, -12), 8.0)
	await cine([
		[Vector3(15, 2.6, -8), Vector3(20.5, 0.9, -13), Vector3(16, 2.0, -10), Vector3(20.5, 1.0, -13), "H1", "Esto no es carne. Son frascos, cientos. Y brillan."],
		[Vector3(-14, 2.6, -8), Vector3(-20.5, 0.9, -14), Vector3(-16, 2.0, -10), Vector3(-20.5, 0.8, -14), "H0", "Y de este lado, armas. Con el sello del ejército del General Hierro. Carcajada le vende a un régimen entero."],
		[Vector3(0, 3, -18), Vector3(0, 2.5, -26), Vector3(0, 2.6, -20), Vector3(0, 2.4, -26), "CARNICERO", "¿Quién... anda... tocando... MI CARNE?"],
	])
	musica("pelea")
	objetivo("Resistan en la sala de corte")
	await oleada([["MATARIFE", 8, Armas.HACHA], ["MIMO", 5, Armas.RIFLE], ["FORZUDO", 2]], [Vector3(-21, 0.1, -23), Vector3(21, 0.1, -23), Vector3(-9, 0.1, -1), Vector3(9, 0.1, -1), Vector3(0, 0.1, -23)], 8)
	c.abrir("corte")

func _matadero() -> void:
	musica("calle")
	await objetivo_llegar("Entren al matadero", Vector3(0, 0, -33), 7.0)
	c.cerrar("corte")
	traer(-27.0)
	var a := c.actor("CARNICERO", Vector3(0, 0.1, -58), PI)
	a.recibir_arma(Armas.MOTOSIERRA, 0, 0, true)
	await cine([
		[Vector3(-7, 1.2, -50), Vector3(0, 1.8, -58), Vector3(-3, 1.2, -52.5), Vector3(0, 2.2, -58), "CARNICERO", "Carcajada paga bien. Pero esto... esto lo hago gratis."],
		[Vector3(3, 1.7, -28.5), Vector3(0, 1.4, -33), Vector3(2, 1.7, -29), Vector3(0, 1.4, -33), "H2", "Corre derecho como un toro. ¡Que se estrelle contra las columnas!"],
	])
	c.retirar(a)
	musica("jefe")
	objetivo("Derroten a El Carnicero: atontado recibe el doble")
	var j := await jefe("CARNICERO", Vector3(0, 0.1, -58))
	await caigan([j])
	sin_jefes()
	musica("")
	await limpiar()
	await esperar(1.0)
	await cine([
		[Vector3(4, 3, -40), Vector3(0, 1.2, -45), Vector3(2, 2.2, -41), Vector3(0, 1.2, -45), "H0", "La radio del Carnicero sigue prendida. Escuchen."],
		[Vector3(-4, 2.4, -41), Vector3(0, 1.3, -45), Vector3(-3, 2.0, -42), Vector3(0, 1.3, -45), "P8", "¡Fósforos! Quemen el barrio, que no quede ni un testigo. ¡Y traigan malvaviscos!"],
		[Vector3(0, 2.2, -40), Vector3(0, 1.3, -45), Vector3(0, 1.8, -41), Vector3(0, 1.3, -45), "H1", "Ahí vive gente. ¡Corran!"],
	])
