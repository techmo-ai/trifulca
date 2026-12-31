extends "res://scripts/mapas/de_costado.gd"
# "Terminal": colectivos parados, un kiosco y el techo del andén. Casi todo piso firme: el mapa para las piñas.
const ASFALTO := Color(0.36, 0.38, 0.44)
const CREMA := Color(0.92, 0.86, 0.72)
const VERDE := Color(0.24, 0.55, 0.36)
const NARANJA := Color(0.92, 0.5, 0.16)
const METAL := Color(0.58, 0.6, 0.66)

func armar() -> void:
	preparar(44)
	cielo = Color(0.3, 0.34, 0.55)
	ambiente = Color(0.62, 0.64, 0.82)
	plano(-22, 22, 0, ASFALTO, 3.0)
	for k in 11:
		adorno(Vector3(-20 + 4 * k, 0.01, 1.7), Vector3(2.0, 0.02, 0.2), CREMA)
	pared(-21.8, 0, 9, CREMA)
	pared(21.8, 0, 9, CREMA)
	fondo(-22, 22, 0, 5.4, CREMA.darkened(0.15), -4.4)
	ventanas(-20, 20, 3.9, 9, Color(1.0, 0.86, 0.5), Vector2(2.6, 1.2), -4.17)
	for k in 13: # la noche, atrás
		var h := 9.0 + fmod(k * 4.7, 9.0)
		adorno(Vector3(-48 + k * 8, h * 0.5, -24 - (k % 2) * 6), Vector3(6.5, h, 5), Color(0.22, 0.25, 0.42).lightened(0.06 * (k % 3)))
	_colectivo(-10.6, VERDE)
	_colectivo(10.6, NARANJA)
	# El kiosco y el techo del andén
	plano(-2.6, 2.6, 3.0, VERDE.darkened(0.2))
	bloque(Vector3(0, 0, -1.7), Vector3(5.0, 2.7, 0.3), VERDE)
	bloque(Vector3(0, 0, -0.9), Vector3(4.2, 1.0, 0.8), CREMA.darkened(0.3))
	cartel("KIOSCO", Vector3(0, 2.2, -1.5), 0.0, CREMA, 110)
	lampara(Vector3(0, 2.4, 0.4), Color(1, 0.85, 0.6), 10, 1.8)
	for s in [-1.0, 1.0]:
		plano(minf(1.9 * s, 5.2 * s), maxf(1.9 * s, 5.2 * s), 6.2, METAL)
		bloque(Vector3(4.6 * s, 0, -1.8), Vector3(0.3, 5.9, 0.3), METAL.darkened(0.3))
		bloque(Vector3(0.0, 11.0, -0.6 * s), Vector3(9.0, 0.4, 0.3), METAL.darkened(0.25))
		bloque(Vector3(4.6 * s, 5.9, -1.8), Vector3(0.3, 5.1, 0.3), METAL.darkened(0.3))
		bloque(Vector3(18.6 * s, 0, 0), Vector3(2.2, 0.6, 1.2), CREMA.darkened(0.35)) # banco
	colgado(Vector3(0, 5.8, 0), Vector3(1.9, 1.5, 1.9), 11.0) # la carga, entre los dos techos y sobre el kiosco
	cajas([Vector3(-4.6, 0, 0), Vector3(4.6, 0, 0), Vector3(-13.4, 3.0, 0), Vector3(13.4, 3.0, 0)])
	barriles([Vector3(-20.6, 0, 0), Vector3(20.6, 0, 0)])
	baldes([Vector3(-1.6, 3.0, 0), Vector3(16.8, 0, 0)])
	fuegos([Vector3(-16.6, 0, -1.4)])
	recorridos = [[Vector3(-6.8, 3.0, 0), Vector3(-1.6, 3.0, 0)], [Vector3(6.8, 3.0, 0), Vector3(1.6, 3.0, 0)]]
	apariciones = [Vector3(-19.6, 0.8, 0), Vector3(19.6, 0.8, 0), Vector3(-10, 0.2, 0), Vector3(10, 0.2, 0), Vector3(-11, 3.2, 0), Vector3(11, 3.2, 0), Vector3(-3.4, 6.4, 0), Vector3(3.4, 6.4, 0), Vector3(1.5, 0.2, 0)]
	puntos([Vector3(-16.6, 0, 0), Vector3(16, 0, 0), Vector3(-12.4, 0, 0), Vector3(12.4, 0, 0), Vector3(-9, 3.0, 0), Vector3(9, 3.0, 0), Vector3(-2.4, 0, 0), Vector3(2.4, 0, 0), Vector3(0.6, 3.0, 0), Vector3(-4.4, 6.2, 0), Vector3(4.4, 6.2, 0)])
	for p in [Vector3(0, 0, 0), Vector3(-8.4, 0, 0), Vector3(8.4, 0, 0)]:
		objetos.append([Objetos.BOTIQUIN, p])
	objetos.append([Objetos.CHALECO, Vector3(2.6, 6.2, 0)])

func _colectivo(x: float, color: Color) -> void: # se pasa por adentro y se camina por arriba
	plano(x - 4.8, x + 4.8, 3.0, color, 0.3)
	bloque(Vector3(x, 0, -2.0), Vector3(9.6, 2.7, 0.2), color)
	adorno(Vector3(x, 2.0, -1.87), Vector3(8.8, 0.9, 0.06), Color(0.75, 0.9, 1.0), true)
	for s in [-1.0, 1.0]:
		adorno(Vector3(x + 3.1 * s, 0.45, 2.02), Vector3(1.3, 0.9, 0.1), Color(0.08, 0.08, 0.1))
		vidriera(x + 4.7 * s, 0, 2.7)
		bloque(Vector3(x + 2.0 * s, 0, -1.3), Vector3(0.8, 0.9, 0.8), color.darkened(0.4))
	adorno(Vector3(x, 0.3, 2.02), Vector3(9.4, 0.5, 0.06), color.darkened(0.2))
	adorno(Vector3(x, 2.85, 2.03), Vector3(9.6, 0.32, 0.08), CREMA)
