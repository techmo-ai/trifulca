extends "res://scripts/mapas/de_costado.gd"
# "Dulcería": una fábrica de dulce de leche. En el medio hierve la olla: el que se cae, no sale.
const PARED := Color(0.9, 0.84, 0.7)
const AZULEJO := Color(0.45, 0.68, 0.7)
const METAL := Color(0.6, 0.62, 0.68)
const COBRE := Color(0.8, 0.45, 0.24)
const DULCE := Color(0.72, 0.38, 0.12)

func armar() -> void:
	preparar(40)
	cielo = Color(0.99, 0.9, 0.7)
	ambiente = Color(0.82, 0.76, 0.68)
	plano(-20, -8.4, 0, AZULEJO.darkened(0.2), 3.0)
	plano(8.4, 20, 0, AZULEJO.darkened(0.2), 3.0)
	bloque(Vector3(0, -5, 0), Vector3(17, 2, 4), METAL.darkened(0.3))
	acido(-8.4, -2, 8.4, 2, -1.2, -3.0, "acido", DULCE)
	pared(-19.8, 0, 12, PARED)
	pared(19.8, 0, 12, PARED)
	fondo(-20, 20, -3, 11, PARED)
	fondo(-20, 20, 0, 1.4, AZULEJO, -2.1)
	for k in 5: # ollas y caños
		var x := -14.0 + k * 7.0
		tronco(Vector3(x, 1.6, -4.6), 2.4, 2.4, 6.4, COBRE, COBRE.lightened(0.2), 12)
		adorno(Vector3(x, 5.2, -1.95), Vector3(3.6, 3.0, 0.08), COBRE)
		adorno(Vector3(x, 5.2, -1.9), Vector3(2.9, 2.3, 0.08), COBRE.lightened(0.18))
		adorno(Vector3(x, 9.4, -1.9), Vector3(5.0, 0.35, 0.3), METAL)
	bloque(Vector3(0, -3, 0), Vector3(3.0, 3.5, 2), METAL)
	plano(-4.6, 4.6, 0.8, METAL)
	for s in [-1.0, 1.0]:
		plano(minf(16.4 * s, 4.9 * s), maxf(16.4 * s, 4.9 * s), 3.2, METAL)
		for x in [9.0, 15.8]:
			bloque(Vector3(x * s, 0, -1.7), Vector3(0.3, 2.9, 0.3), METAL.darkened(0.3))
		colgado(Vector3(6.3 * s, -0.5, 0), Vector3(1.9, 1.2, 1.9), 2.9) # escalones sobre la olla
		bloque(Vector3(9.0 * s, 10.4, 0), Vector3(5, 0.5, 0.6), METAL.darkened(0.2))
		colgado(Vector3(8.4 * s, 5.9, 0), Vector3(1.9, 1.5, 1.9), 10.4) # para aplastar a los de la pasarela
		bloque(Vector3(17.9 * s, 0, 0), Vector3(1.4, 1.2, 2.4), PARED.darkened(0.25))
		lampara(Vector3(12 * s, 2.6, 0.5), Color(1, 0.88, 0.7), 9, 1.4)
	plano(-4.8, 4.8, 6.4, METAL)
	cartel("DULCE DE LECHE", Vector3(0, 8.3, -1.95), 0.0, DULCE.darkened(0.3), 150)
	cajas([Vector3(-13, 0, 0), Vector3(13, 0, 0), Vector3(-14.6, 3.2, 0), Vector3(14.6, 3.2, 0)])
	barriles([Vector3(-10.4, 0, 0), Vector3(10.4, 0, 0)])
	baldes([Vector3(-3.8, 6.4, 0), Vector3(3.8, 6.4, 0)])
	recorridos = [[Vector3(-6.4, 3.2, 0), Vector3(-1.8, 0.8, 0)], [Vector3(6.4, 3.2, 0), Vector3(1.8, 0.8, 0)]]
	apariciones = [Vector3(-17.9, 1.4, 0), Vector3(17.9, 1.4, 0), Vector3(-15.4, 0.2, 0), Vector3(15.4, 0.2, 0), Vector3(-12.6, 3.4, 0), Vector3(12.6, 3.4, 0), Vector3(-2.6, 6.6, 0), Vector3(2.6, 6.6, 0), Vector3(0, 1.0, 0)]
	puntos([Vector3(-15.8, 0, 0), Vector3(-11.6, 0, 0), Vector3(11.6, 0, 0), Vector3(15.8, 0, 0), Vector3(-12, 3.2, 0), Vector3(-7, 3.2, 0), Vector3(7, 3.2, 0), Vector3(12, 3.2, 0), Vector3(-1.6, 0.8, 0), Vector3(1.6, 0.8, 0), Vector3(0, 6.4, 0)])
	for p in [Vector3(0, 0.8, 0), Vector3(-16, 3.2, 0), Vector3(16, 3.2, 0)]:
		objetos.append([Objetos.BOTIQUIN, p])
	objetos.append([Objetos.CHALECO, Vector3(-1.4, 6.4, 0)])
