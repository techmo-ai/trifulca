extends Mapa
# "Patio": contenedores, pasarela y rampas. El primer mapa; lo usan las pruebas.
const CEMENTO := Color(0.42, 0.43, 0.45)
const LADRILLO := Color(0.55, 0.33, 0.26)
const TEAL := Color(0.16, 0.48, 0.5)
const MOSTAZA := Color(0.82, 0.6, 0.18)
const MADERA := Color(0.52, 0.38, 0.22)

func armar() -> void:
	vehiculos = [[Auto.Clase.BICI, Vector3(-24, 0.3, 18), 0.0], [Auto.Clase.BICI, Vector3(22, 0.3, -21), PI], [Auto.Clase.COHETE, Vector3(4, 0.1, 26), 0.0]]
	vista = Vector3(25, 9, 1)
	apariciones = [Vector3(-24, 0.2, -24), Vector3(24, 0.2, -24), Vector3(-24, 0.2, 24), Vector3(24, 0.2, 24),
		Vector3(0, 4.3, -14), Vector3(0, 0.2, 26), Vector3(-26, 0.2, 0), Vector3(26, 0.2, 0)]
	objetos = [
		[Armas.BAZOOCA, Vector3(0, 4.0, -14)], [Armas.RIFLE, Vector3(-27, 0, -8)], [Armas.ESCOPETA, Vector3(-14, 0, -20)], [Armas.ESCOPETA, Vector3(10, 0, 24)],
		[Armas.ESPADA, Vector3(26, 0, -6)], [Armas.ESPADA, Vector3(-9, 0, 22)], [Armas.SUBFUSIL, Vector3(-10, 0, 12)], [Armas.SUBFUSIL, Vector3(13, 0, 4)],
		[Armas.BATE, Vector3(0, 0, 9)], [Armas.BATE, Vector3(-18, 0, -5)], [Armas.HACHA, Vector3(18, 0, -18)], [Armas.LANZALLAMAS, Vector3(-16, 0, -18)], [Objetos.CHALECO, Vector3(-20, 0, 16)], [Objetos.CHALECO, Vector3(20, 0, 14)],
		[Armas.PISTOLA, Vector3(-27, 0, 14)], [Armas.PISTOLA, Vector3(27, 0, 14)],
		[Objetos.MUNICION, Vector3(-3, 0, -5)], [Objetos.MUNICION, Vector3(14, 0, -8)], [Objetos.MUNICION, Vector3(-20, 0, 14)], [Objetos.MUNICION, Vector3(20, 0, 16)],
		[Objetos.BOTIQUIN, Vector3(0, 0, -14)], [Objetos.BOTIQUIN, Vector3(24, 0, 20)], [Objetos.BOTIQUIN, Vector3(-26, 0, 24)]]
	piso(-32, -32, 32, 32, 0, CEMENTO, [], 1.0)
	for s in [-1, 1]:
		bloque(Vector3(0, 0, 32 * s), Vector3(64, 5, 1), LADRILLO)
		bloque(Vector3(32 * s, 0, 0), Vector3(1, 5, 64), LADRILLO)
		adorno(Vector3(12 * s, 0.01, 0), Vector3(0.25, 0.02, 44), MOSTAZA)
	piso(-8, -18, 8, -10, 4, CEMENTO)
	for x in [-7.5, 7.5]:
		for z in [-17.5, -10.5]:
			bloque(Vector3(x, 0, z), Vector3(0.6, 3.5, 0.6), MOSTAZA)
	rampa(Vector3(-17.2, 0, -14), Vector3(-8, 4, -14), 5, CEMENTO)
	rampa(Vector3(17.2, 0, -14), Vector3(8, 4, -14), 5, CEMENTO)
	for p in [Vector3(-3, 4, -11), Vector3(4, 4, -16)]:
		pieza(T.TABIQUE, p, Vector3(3, 1.1, 0.4))
	bloque(Vector3(-18, 0, 9), Vector3(9, 3, 3), TEAL)
	bloque(Vector3(18, 0, 9), Vector3(3, 3, 9), LADRILLO)
	bloque(Vector3(6, 0, 17), Vector3(9, 3, 3), MOSTAZA)
	bloque(Vector3(-6, 0, 15), Vector3(3, 3, 9), TEAL)
	bloque(Vector3(-22, 0, -11), Vector3(3, 3, 7), LADRILLO)
	bloque(Vector3(22, 0, -11), Vector3(3, 3, 7), TEAL)
	# De los contenedores al mirador del medio
	saltos([Vector3(-15, 3, 9), Vector3(-10.5, 4.4, 6.5), Vector3(-6, 5.6, 3.5)], MOSTAZA)
	saltos([Vector3(17.5, 3, 5.6), Vector3(14.6, 4.4, 1.6), Vector3(9.4, 5.6, 0.4)], MOSTAZA)
	bloque(Vector3(0, 0, 0), Vector3(0.8, 6.4, 0.8), CEMENTO)
	bloque(Vector3(1.2, 6.4, 0), Vector3(8.4, 0.4, 4), MOSTAZA)
	recorridos.append([Vector3(-6, 5.6, 3.5), Vector3(-1.5, 6.8, 0.5)])
	recorridos.append([Vector3(9.4, 5.6, 0.4), Vector3(3, 6.8, 0.4)])
	for p in [Vector3(-3, 0, 2), Vector3(4, 0, 4), Vector3(9, 0, -3), Vector3(-10, 0, -2), Vector3(-12.5, 0, 9),
			Vector3(0.5, 0, 15), Vector3(18, 0, 3.5), Vector3(-15, 0, 20), Vector3(13, 0, 24), Vector3(0, 0, -24)]:
		pieza(T.CAJA, p, Vector3(1.8, 1.2, 1.8))
	barriles([Vector3(-5.5, 0, 1.5), Vector3(20.5, 0, 3), Vector3(-24, 0, -6), Vector3(15.5, 0, 24.5), Vector3(5, 4, -12)])
	baldes([Vector3(-8, 0, 5), Vector3(11, 0, 1), Vector3(-2, 0, -22), Vector3(3, 1.2, 4)])
	fuegos([Vector3(-28, 0, 28), Vector3(28, 0, -28)])
