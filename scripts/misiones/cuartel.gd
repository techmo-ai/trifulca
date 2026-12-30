extends "res://scripts/misiones/invitacion.gd"
# Misión 5: robar los planos. Si los ven, llega gente; cuando se calma, se puede seguir en silencio.
const REFUERZO := [Vector3(-28, 0.1, 56), Vector3(28, 0.1, 54), Vector3(-29, 0.1, 16), Vector3(24, 0.1, 18), Vector3(-6, 0.1, -27), Vector3(6, 0.1, -27)]

func etapas() -> Array[Callable]:
	return [_patio, _archivo, _escape]

func inicio(e: int) -> Vector3:
	return [Vector3(0, 0.1, 55), Vector3(0, 0.1, 14.5), Vector3(0, 0.1, -25)][e]

func preparar(e: int) -> void:
	for k in e:
		c.abrir(["archivo", "playa"][k])

func _patio() -> void:
	musica("sigilo")
	await cine([
		[Vector3(-26, 14, 58), Vector3(4, 0, 26), Vector3(-18, 10, 56), Vector3(0, 0, 26), "H2", "El Archivo Central. Los guardias hacen siempre la misma ronda: miren las luces del piso, eso es lo que ven."],
		[Vector3(3, 1.4, 51.5), Vector3(0, 1.2, 55), Vector3(2, 1.4, 52), Vector3(0, 1.2, 55), "H1", "Agachados casi no nos ven. Y de atrás, un golpe y a dormir."],
		[Vector3(-2, 1.6, 51), Vector3(0, 1.4, 55), Vector3(-1.4, 1.6, 51.6), Vector3(0, 1.4, 55), "H0", "Nada de tiros. Por una vez."],
	])
	c.cambiar("sigilo", true)
	_vigilar_alarma()
	guardia(Vector3(-14, 0.1, 41), [Vector3(-14, 0, 41), Vector3(-14, 0, 31), Vector3(-26, 0, 38)])
	guardia(Vector3(3, 0.1, 36), [Vector3(3, 0, 36), Vector3(14, 0, 38), Vector3(4, 0, 45)])
	guardia(Vector3(19, 0.1, 22), [Vector3(19, 0, 22), Vector3(28, 0, 30), Vector3(10, 0, 22)])
	guardia(Vector3(-15, 0.1, 23), [Vector3(-15, 0, 23), Vector3(-2, 0, 23), Vector3(-26, 0, 20)])
	if c.personas() > 1:
		guardia(Vector3(0, 0.1, 15), [Vector3(0, 0, 15), Vector3(18, 0, 15), Vector3(-18, 0, 15)])
	objetivo("Lleguen a la puerta del archivo sin que los vean", Vector3(0, 0, 13.5))
	await llegar(Vector3(0, 0, 13.5), 3.0)
	await _calma()
	c.abrir("archivo")

func _archivo() -> void:
	musica("sigilo")
	if not c.estado.sigilo:
		c.cambiar("sigilo", true)
		_vigilar_alarma()
	for p in c.enemigos():
		c.retirar(p)
	guardia(Vector3(0, 0.1, -3), [Vector3(0, 0, -3), Vector3(0, 0, -14), Vector3(6, 0, 6)])
	guardia(Vector3(-18, 0.1, 0), [Vector3(-18, 0, 8), Vector3(-18, 0, -26), Vector3(-24, 0, -10)])
	guardia(Vector3(18, 0.1, -10), [Vector3(18, 0, -26), Vector3(18, 0, 8), Vector3(24, 0, -10)])
	guardia(Vector3(5, 0.1, -25), [Vector3(5, 0, -25), Vector3(-6, 0, -25), Vector3(-7, 0, -15)])
	objetivo("Roben los planos de la mesa azul", Vector3(0, 0, -19))
	await llegar(Vector3(0, 0, -20), 3.2)
	await _calma()
	c.cambiar("sigilo", false)
	c.cambiar("alarma", false)
	for p in c.enemigos():
		c.retirar(p)
	await cine([
		[Vector3(2.4, 2.6, -18.5), Vector3(0, 1.0, -21), Vector3(1.2, 2.2, -19.4), Vector3(0, 1.0, -21), "H0", "«Proyecto Risa». Una fábrica de robots, y un gas que deja a la gente sin voluntad. Carcajada lo inventó y el General lo paga."],
		[Vector3(-2, 1.8, -17.6), Vector3(0, 1.6, -20.5), Vector3(-1.4, 1.8, -18), Vector3(0, 1.6, -20.5), "H1", "Quieren que el mundo entero obedezca riéndose. Ya tenemos la dirección de la fábrica."],
		[Vector3(0, 3.8, -24), Vector3(0, 3.0, -30), Vector3(0, 3.6, -25), Vector3(0, 2.6, -30), "GENERAL", "Y yo tengo la de ustedes. ¡Soldados, que no salga nadie!"],
	])
	c.abrir("playa")

func _escape() -> void:
	musica("pelea")
	c.emitir("titulo", ["", "¡A los tiros, entonces!"])
	objetivo("Ábranse paso hasta la playa de salida")
	await oleada([["SOLDADO", 6, Armas.RIFLE], ["SOLDADO", 6, Armas.SUBFUSIL], ["SOLDADO", 3, Armas.ESCOPETA]], [Vector3(-26, 0.1, -62), Vector3(26, 0.1, -62), Vector3(0, 0.1, -66), Vector3(-28, 0.1, -40), Vector3(28, 0.1, -40)], 8)
	c.abrir("salida")
	musica("ruta")
	objetivo("¡Al buggy y a la salida!", Vector3(0, 0, -69))
	refuerzos([["SOLDADO", Armas.SUBFUSIL], ["SOLDADO", Armas.PISTOLA]], [Vector3(-20, 0.1, -33), Vector3(20, 0.1, -33)], 4, 1.6, func(): return false)
	await pasar(-67.0)
	musica("")
	await rendir()

# Llegaron, pero con la alarma sonando no se puede: hay que pelear primero.
func _calma() -> void:
	if c.estado.alarma or c._t_visto > 0.0:
		objetivo("Terminen con los guardias que los vieron")
	await hasta(func(): return not c.estado.alarma and c._t_visto <= 0.0)

func _vigilar_alarma() -> void:
	while c.estado.sigilo:
		if c.estado.alarma:
			musica("pelea")
			var vienen := range(c.cuantos(4)).map(func(_k): return ["SOLDADO", [Armas.SUBFUSIL, Armas.PISTOLA, Armas.ESCOPETA].pick_random()])
			await _tanda(REFUERZO.slice(0, 4) if c.etapa == 0 else REFUERZO, vienen, vienen.size(), [])
			_cerrar_bocas()
			await hasta(func(): return c.enemigos().filter(func(p): return p.global_position.distance_to(c.cercano(p.global_position).global_position if c.cercano(p.global_position) else p.global_position) < 45.0).is_empty())
			c.cambiar("alertas", [])
			c.cambiar("alarma", false)
			c.emitir("titulo", ["", "Se calmó. Sigan en silencio"])
			musica("sigilo")
		await tic
