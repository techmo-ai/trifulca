extends Mapa
# Base de los mapas que se juegan de costado: todo pasa en z = 0. Los pisos miden 4 de fondo, atrás hay una pared o
# un paisaje, y adelante no va nada porque ahí está la cámara. Los pisos van cada 3,2 m: de un salto se llega al borde.
const NIVEL := 3.2

func preparar(ancho: float) -> void: # ancho: de una punta a la otra
	costado = true
	con_auto = false
	paso_rutas = 1.0
	lado_zona = 120.0
	lejos = 160.0
	zona = Rect2(-ancho * 0.5, -4, ancho, 8)
	centro = Vector3.ZERO
	vista = Vector3(26, 9, 3)
	sol_giro = Vector3(-42, 24, 0)

func plano(x0: float, x1: float, y: float, color: Color, grosor := 0.3) -> void:
	piso(x0, -2, x1, 2, y, color, [], grosor)

func pared(x: float, y: float, alto: float, color: Color, grosor := 0.4) -> void:
	bloque(Vector3(x, y, 0), Vector3(grosor, alto, 4), color)

func fondo(x0: float, x1: float, y0: float, y1: float, color: Color, z := -2.2) -> void:
	bloque(Vector3((x0 + x1) * 0.5, y0, z), Vector3(x1 - x0, y1 - y0, 0.4), color)

func ventanas(x0: float, x1: float, y: float, cuantas: int, color: Color, tam := Vector2(1.5, 1.5), z := -1.97) -> void:
	for k in cuantas:
		var x := lerpf(x0, x1, (k + 0.5) / cuantas)
		adorno(Vector3(x, y, z), Vector3(tam.x + 0.2, tam.y + 0.2, 0.06), color.darkened(0.55))
		adorno(Vector3(x, y, z + 0.03), Vector3(tam.x, tam.y, 0.06), color, true)

func vidriera(x: float, y: float, alto := 2.9) -> void: # tapa el paso hasta que la rompen
	pieza(T.VIDRIO, Vector3(x, y, 0), Vector3(0.14, alto, 4))

func puntos(lista: Array) -> void: # dónde caen las cajas de armas
	for p in lista:
		objetos.append([Armas.PISTOLA, p])
