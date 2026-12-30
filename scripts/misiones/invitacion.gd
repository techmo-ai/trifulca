extends Mision
# Misión 1: una invitación a un torneo que es una trampa.

func etapas() -> Array[Callable]:
	return [_entrada, _kermes, _espejos, _carpa]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 53), Vector3(0, 0.1, 30), Vector3(0, 0.1, 2), Vector3(0, 0.1, -28.5)][e]

func preparar(e: int) -> void:
	for k in e:
		c.abrir(["entrada", "espejos", "carpa"][k])

func _entrada() -> void:
	musica("feria")
	var payaso := c.actor("P8", Vector3(0, 1.4, 25), PI)
	await cine([
		[Vector3(-16, 9, 56), Vector3(0, 5, 33), Vector3(-6, 6, 50), Vector3(0, 6, 33), "H0", "Es acá. «Gran Torneo de Trifulcas. Premio: un millón. Firmado: Carcajada»."],
		[Vector3(3, 1.6, 49), Vector3(-1, 1.5, 53), Vector3(2, 1.7, 49.5), Vector3(0, 1.4, 53), "H1", "Un millón por pelear. O es mi día de suerte, o es una trampa."],
		[Vector3(-3, 1.8, 50), Vector3(0, 1.4, 53), Vector3(-2, 2.6, 51), Vector3(0, 5, 33), "H2", "Un parque vacío, de noche y con música. ¿Qué puede salir mal?"],
	])
	await objetivo_llegar("Entren al parque", Vector3(0, 0, 38), 7.0)
	c.abrir("entrada")
	await cine([
		[Vector3(0, 3.2, 31), Vector3(0, 2.8, 25), Vector3(0, 2.8, 28.6), Vector3(0, 2.9, 25), "P8", "¡Bienvenidos, bienvenidos! ¡Qué puntuales! Los perdedores siempre llegan temprano."],
		[Vector3(4, 2.4, 28.5), Vector3(0, 2.8, 25), Vector3(3, 2.6, 28), Vector3(0, 2.9, 25), "P8", "¿El premio? Seguir respirando. ¿Las reglas? ¡No hay! ¡Muchachos, que empiece la función!"],
	])
	c.humo(payaso.global_position)
	c.retirar(payaso)
	c.cerrar("entrada")
	musica("pelea")
	objetivo("Era una trampa: derroten a los mimos")
	decir("H0", "Trampa. Definitivamente era una trampa.")
	await oleada([["MIMO", 4, Armas.PISTOLA], ["MIMO", 4]], [Vector3(-20, 0.1, 36), Vector3(20, 0.1, 36), Vector3(-20, 0.1, 54), Vector3(20, 0.1, 54)], 6)
	c.abrir("entrada")

func objetivo_llegar(texto: String, pos: Vector3, radio: float) -> void:
	objetivo(texto, pos)
	await pasar(pos.z + radio * 0.7)
	objetivo("")

func _kermes() -> void:
	musica("calle")
	decir("H1", "La salida está cerrada. Hay que cruzar todo el parque. Ojo con esas rejillas del piso.")
	await objetivo_llegar("Crucen la kermés", Vector3(0, 0, 21), 7.0)
	decir("P8", "¡Pasen y prueben! ¡Tres tiros por un hueso roto!")
	musica("pelea")
	objetivo("Limpien la kermés. Ojo con el fuego del piso")
	var lados := [Vector3(-18.5, 0.1, 17.5), Vector3(18.5, 0.1, 17.5), Vector3(-12, 0.1, 2.5), Vector3(12, 0.1, 2.5), Vector3(-19, 0.1, 22), Vector3(19, 0.1, 22)]
	await oleada([["MIMO", 6, Armas.PISTOLA], ["MIMO", 3, Armas.BATE], ["FORZUDO", 1]], lados, 7)
	decir("H2", "¿Ese tipo levantaba pesas o autos?")
	await oleada([["MIMO", 4, Armas.SUBFUSIL], ["MIMO", 3], ["FORZUDO", 2]], lados, 7)
	c.abrir("espejos")

func _espejos() -> void:
	musica("calle")
	decir("H0", "La casa de los espejos. Rompan lo que haga falta.")
	objetivo("Atraviesen la casa de los espejos", Vector3(0, 0, -23))
	await pasar(-2.5)
	decir("P8", "¿Cuál de todos soy yo? ¿Este? ¿Aquel? ¡Ja, ja, ja!")
	oleada([["MIMO", 4, Armas.ESCOPETA], ["MIMO", 5, Armas.PISTOLA]], [Vector3(-19, 0.1, -9.5), Vector3(20, 0.1, -9.5), Vector3(-19, 0.1, -16.5), Vector3(18, 0.1, -16.5), Vector3(-1, 0.1, -16.5)], 5)
	await llegar(Vector3(0, 0, -23), 4.5)
	objetivo("Terminen con los que quedan")
	await hasta(func(): return c.enemigos().is_empty() and c.estado.quedan == 0)
	c.abrir("carpa")

func _carpa() -> void:
	musica("feria")
	await objetivo_llegar("Entren a la carpa", Vector3(0, 0, -36), 7.0)
	c.cerrar("carpa")
	var payaso := c.actor("P8", Vector3(3, 2.1, -62), PI)
	var mago := c.actor("MAGO", Vector3(-1, 2.1, -61), PI)
	await cine([
		[Vector3(0, 6, -40), Vector3(0, 3, -62), Vector3(0, 4, -50), Vector3(0, 3, -62), "P8", "¡Damas y caballeros! ¡Con ustedes, mi alumno favorito!"],
		[Vector3(-4, 3.4, -57), Vector3(-1, 3.8, -61), Vector3(-2.4, 3.4, -57.6), Vector3(-1, 3.9, -61), "MAGO", "Nada por aquí, nada por allá... ¡y ustedes, bajo tierra!"],
		[Vector3(5, 3.2, -58.5), Vector3(3, 3.4, -62), Vector3(4.2, 3.3, -59), Vector3(3, 3.5, -62), "P8", "Yo los dejo, tengo un negocio que atender. ¡El frigorífico no se cuida solo!"],
	])
	c.humo(payaso.global_position)
	c.retirar(payaso)
	c.actores.erase(mago)
	c.retirar(mago)
	musica("jefe")
	objetivo("Derroten a El Gran Bufón")
	var j := await jefe("MAGO", Vector3(0, 0.1, -52))
	await caigan([j])
	sin_jefes()
	musica("")
	await limpiar()
	await esperar(1.0)
	await cine([
		[Vector3(4, 3, -40), Vector3(0, 1.2, -45), Vector3(2, 2.2, -41), Vector3(0, 1.2, -45), "H1", "Se le cayó algo. Un remito: «Frigorífico Don Beto. Entregar la mercadería antes del amanecer»."],
		[Vector3(-4, 2.4, -41), Vector3(0, 1.3, -45), Vector3(-3, 2.0, -42), Vector3(0, 1.3, -45), "H0", "¿Un payaso con un frigorífico? Acá hay algo más que un torneo falso. Vamos."],
	])

# Sin jefe, los que quedan se rinden.
func limpiar() -> void:
	for p in c.enemigos():
		p.danar(9999, Vector3.UP * 3.0, null, "explosion")
	await esperar(0.5)
