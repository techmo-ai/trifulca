extends "res://scripts/mapas/de_costado.gd"
# "Dos torres": la alta con su departamento y la petisa con oficinas, separadas por un vacío mortal. Se cruza de un
# salto, por la caja colgada o por arriba, caminando sobre el cartel.
const LADRILLO := Color(0.6, 0.33, 0.26)
const REVOQUE := Color(0.86, 0.78, 0.64)
const TEAL := Color(0.2, 0.5, 0.54)
const PISO := Color(0.55, 0.42, 0.32)
const LOSA := Color(0.5, 0.52, 0.56)
const ROJO := Color(0.8, 0.24, 0.2)

func armar() -> void:
	preparar(42)
	cielo = Color(0.98, 0.72, 0.5)
	ambiente = Color(0.75, 0.68, 0.74)
	_alta()
	_petisa()
	_cartel()
	for k in 11: # la ciudad, atrás
		var h := 6.0 + fmod(k * 5.3, 11.0)
		var x := -45.0 + k * 9.0
		adorno(Vector3(x, h * 0.5 - 14, -26 - (k % 3) * 5), Vector3(7.5, h + 14, 5), Color(0.62, 0.45, 0.5).lerp(cielo, 0.35 + 0.12 * (k % 3)))
	cajas([Vector3(-18, 3.2, 0), Vector3(12.5, 0, 0), Vector3(18.6, 3.2, 0)])
	barriles([Vector3(-19.6, 6.4, 0), Vector3(19.4, 0, 0)])
	baldes([Vector3(3.2, 6.4, 0), Vector3(-11, 0, 0)])
	recorridos = [[Vector3(1.5, 3.2, 0), Vector3(6.2, 3.2, 0)], [Vector3(-15.4, 6.4, 0), Vector3(-10.6, 6.4, 0)]]
	apariciones = [Vector3(-19, 0.2, 0), Vector3(-13, 3.4, 0), Vector3(-17, 6.6, 0), Vector3(1, 0.2, 0), Vector3(11.5, 0.2, 0), Vector3(14.4, 0.2, 0), Vector3(1.5, 3.4, 0), Vector3(16, 3.4, 0), Vector3(-1, 6.6, 0)]
	puntos([Vector3(-15, 0, 0), Vector3(-10.4, 3.2, 0), Vector3(-15.8, 3.2, 0), Vector3(-18, 6.4, 0), Vector3(-9.4, 6.4, 0), Vector3(0, 6.4, 0), Vector3(5.4, 0, 0), Vector3(13.6, 0, 0), Vector3(-0.4, 3.2, 0), Vector3(8, 3.2, 0), Vector3(13.4, 3.2, 0)])
	for p in [Vector3(-17.4, 0, 0), Vector3(16.0, 0, 0), Vector3(17.4, 3.2, 0)]:
		objetos.append([Objetos.BOTIQUIN, p])
	objetos.append([Objetos.CHALECO, Vector3(-14, 3.2, 0)])

func _alta() -> void:
	bloque(Vector3(-14.5, -16, -0.2), Vector3(13, 15.7, 4.4), LADRILLO)
	plano(-21, -6.6, 0, PISO, 0.4)
	plano(-18.4, -8, 3.2, PISO)
	plano(-21, -14.4, 6.4, LOSA)
	plano(-11.8, -8, 6.4, LOSA)
	pared(-20.8, 0, 7.4, LADRILLO)
	fondo(-21, -8, -0.4, 7.4, REVOQUE)
	ventanas(-17.5, -9, 1.9, 3, Color(1.0, 0.85, 0.55))
	ventanas(-17.5, -9, 5.0, 3, Color(0.65, 0.85, 1.0))
	vidriera(-8.1, 0)
	vidriera(-8.1, 3.2)
	bloque(Vector3(-13.4, 0, 0), Vector3(2.4, 0.8, 1.6), TEAL) # el sillón
	adorno(Vector3(-13.4, 1.1, -0.7), Vector3(2.4, 0.7, 0.35), TEAL.darkened(0.2))
	adorno(Vector3(-7, 0.5, 1.9), Vector3(1.8, 0.9, 0.08), Color(0.3, 0.3, 0.34))

func _petisa() -> void:
	bloque(Vector3(9.8, -16, -0.2), Vector3(22, 15.7, 4.4), TEAL.darkened(0.25))
	plano(-1.4, 21, 0, LOSA, 0.4)
	plano(-1.4, 2.4, 3.2, LOSA)
	plano(5.0, 14.6, 3.2, LOSA)
	plano(17.2, 21, 3.2, LOSA)
	pieza(T.VIDRIO, Vector3(15.9, 3.06, 0), Vector3(2.6, 0.14, 4)) # la claraboya: aguanta hasta que la rompen
	pared(20.8, 0, 4.2, TEAL)
	fondo(-1.4, 21, -0.4, 3.2, REVOQUE.lerp(TEAL, 0.25))
	ventanas(0, 20, 1.8, 6, Color(0.7, 0.9, 1.0))
	vidriera(-1.1, 0)
	pieza(T.TABIQUE, Vector3(7.4, 0, 0), Vector3(0.3, 2.85, 4))
	for x in [9.6, 17.6]:
		bloque(Vector3(x, 0, 0), Vector3(1.8, 0.85, 1.4), PISO)
		adorno(Vector3(x, 1.15, -0.2), Vector3(0.8, 0.5, 0.1), Color(0.1, 0.12, 0.16))
	for x in [1.0, 13.0]:
		lampara(Vector3(x, 2.5, 0), Color(1, 0.93, 0.8), 9, 1.4)

func _cartel() -> void:
	plano(-8, 5.6, 6.4, ROJO.darkened(0.25), 0.25)
	fondo(-5.8, 7.8, 6.6, 10.4, ROJO, -2.3)
	cartel("MATES DON PEPE", Vector3(1, 8.6, -2.0), 0.0, Color(1, 0.93, 0.7), 150)
	for x in [-0.6, 5.0]:
		bloque(Vector3(x, 3.2, -1.7), Vector3(0.3, 3.0, 0.3), LOSA.darkened(0.3))
	colgado(Vector3(-4.0, -0.9, 0), Vector3(1.8, 1.2, 1.8), 6.15) # para cruzar
	pescante(Vector3(9.4, 6.0, 0), Vector3(1.9, 1.5, 1.9), Vector3(13.2, 3.2, -1.7), 4.0) # para aplastar a los del techo
