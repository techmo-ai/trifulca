class_name Mapa
extends Node3D
# Herramientas para armar mapas. Cada mapa está en scripts/mapas/ y define armar().
# Las cajas quietas se unen en una malla por zona; lo que se rompe va en "piezas".
const T := Pieza.T
const LISTA := [
	["Patio", preload("res://scripts/mapas/patio.gd")],
	["Azoteas", preload("res://scripts/mapas/azoteas.gd")],
	["Planta química", preload("res://scripts/mapas/planta.gd")],
	["Puerto", preload("res://scripts/mapas/puerto.gd")],
	["Depósito", preload("res://scripts/mapas/deposito.gd")],
	["Base militar", preload("res://scripts/mapas/base.gd")],
	["Salar", preload("res://scripts/mapas/salar.gd")],
	["Archipiélago", preload("res://scripts/mapas/archipielago.gd")],
	["Obra", preload("res://scripts/mapas/obra.gd")],
	["Circuito", preload("res://scripts/mapas/circuito.gd")],
	["Ciudad", preload("res://scripts/mapas/ciudad.gd")],
	["Granja", preload("res://scripts/mapas/granja.gd")],
	["Puente ácido", preload("res://scripts/mapas/puente.gd")],
	["Oficinas", preload("res://scripts/mapas/oficinas.gd")],
	["Refinería", preload("res://scripts/mapas/refineria.gd")],
	["Andamios", preload("res://scripts/mapas/andamios.gd")],
	["Molino", preload("res://scripts/mapas/molino.gd")],
	["Dos torres", preload("res://scripts/mapas/lado_torres.gd")],
	["Dulcería", preload("res://scripts/mapas/lado_dulce.gd")],
	["Terminal", preload("res://scripts/mapas/lado_terminal.gd")],
]
const ROBOT := 90 # la Ciudad con el robot gigante: ver gigante.gd
const CIUDAD := 10
const DE_COSTADO := 17 # desde este número, los de LISTA se juegan de costado: ver costado.gd
# Los de la campaña van aparte: se numeran desde Campana.DESDE.
var portones := {} # nombre -> cuerpo que se corre cuando la historia lo abre
var trampas: Array[Dictionary] = [] # caja, ciclo, prendida, desfase: fuego que sale del piso
var llamas: Array[Vector3] = [] # incendios que se ven pero no queman
var maquinas: Array[Dictionary] = [] # tipo, pos, tam, vida, nombre, en (vehículo que la lleva), tapada: ver maquina.gd
var circuito: Array = [] # por dónde anda La Aplanadora
var pista := PackedVector3Array() # el medio del asfalto, cada pocos metros; el punto 0 es la largada
var con_cohetes := false # si la mochila cohete está aunque no la hayas ganado
var mochila_libre := false # todos vuelan con mochila: sin nafta, y disparando. Ver Partida.dar_mochila
var techo := 75.0 # hasta dónde sube esa mochila
var lado_zona := 28.0 # tamaño de cada zona
var baldosa := 3.0 # las caras grandes se parten para que las luces se noten
var zona := Rect2(-32, -32, 64, 64) # x, z
var gigante := false # todos contra el robot
var costado := false # todo pasa en el plano z = 0
var centro := Vector3.ZERO
var vista := Vector3(25, 9, 0) # radio, altura y altura a la que mira la cámara de la prueba F5
var lugar_auto := Vector3(12, 0.3, 14)
var con_auto := true
var bots_manejan := false # si hay lugar para que los bots usen los vehículos
var misiles_heli := false # el helicóptero de este mapa tira misiles con el clic derecho
var veloz := 1.0 # cuánto más rápido andan los autos y las bicis en este mapa
var paso_rutas := 1.5 # separación de los puntos por donde caminan los bots
var vehiculos: Array = [] # [clase de Auto.Clase, posición, giro]; el auto de lugar_auto se agrega solo
var cupula := {} # centro y radio del límite para volar
var recorridos: Array = [] # puntos por los que se salta de uno a otro: los revisa tests/mapas.gd
var lejos := 120.0 # hasta dónde dibuja la cámara
var apariciones: Array[Vector3] = []
var objetos: Array = []
var piezas: Array[Dictionary] = []
var escaleras: Array[Dictionary] = [] # pie, alto, dir (hacia la pared), caja
var peligros: Array[Dictionary] = [] # caja, tipo
var aguas: Array[AABB] = [] # se nada: la cara de arriba es la superficie
var limite_mar := 0.0 # pasado este radio, la corriente devuelve
var cielo := Color(0.93, 0.66, 0.45)
var ambiente := Color(0.62, 0.66, 0.8)
var fuerza_ambiente := 0.7
var sol_color := Color(1, 0.93, 0.8)
var sol_fuerza := 1.0
var sol_giro := Vector3(-52, 35, 0)
var _sol: DirectionalLight3D
var _solido: StaticBody3D
var _partes := {} # zona -> [puntos, normales, colores]
var _brillo := [PackedVector3Array(), PackedVector3Array(), PackedColorArray()]

static func crear(i: int) -> Mapa:
	if i == ROBOT:
		return preload("res://scripts/mapas/ciudad_robot.gd").new()
	return Campana.MISIONES[i - Campana.DESDE].mapa.new() if i >= Campana.DESDE else LISTA[i][1].new()

static func nombre_de(i: int) -> String:
	return "Ciudad, contra el robot" if i == ROBOT else LISTA[i][0]

static func existe(i: int) -> bool:
	return i == ROBOT or (i >= 0 and i < LISTA.size()) or (i >= Campana.DESDE and i < Campana.DESDE + Campana.MISIONES.size())

func armar() -> void:
	pass

func _ready() -> void:
	_solido = StaticBody3D.new()
	add_child(_solido)
	armar()
	for k in _partes:
		_malla(_partes[k], Util.material_unido(), true)
	if _brillo[0].size():
		_malla(_brillo, Rompibles._material_charco(), false)
	_partes.clear()
	_sol = DirectionalLight3D.new()
	_sol.rotation_degrees = sol_giro
	_sol.light_color = sol_color
	_sol.light_energy = sol_fuerza
	_sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sol.directional_shadow_max_distance = 45.0
	_sol.shadow_opacity = 0.75
	add_child(_sol)
	var amb := Environment.new()
	amb.background_mode = Environment.BG_COLOR
	amb.background_color = cielo
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = ambiente
	amb.ambient_light_energy = fuerza_ambiente
	var we := WorldEnvironment.new()
	we.environment = amb
	add_child(we)

func sombras(si: bool) -> void:
	_sol.shadow_enabled = si

func _malla(p: Array, material: Material, sombra: bool) -> void:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p[0]
	a[Mesh.ARRAY_NORMAL] = p[1]
	a[Mesh.ARRAY_COLOR] = p[2]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = material
	if not sombra:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

# --- Campaña: portones y trampas ---

func porton(nombre: String, pos: Vector3, tam: Vector3, color := Color(0.75, 0.2, 0.2)) -> void:
	var b := StaticBody3D.new()
	var f := CollisionShape3D.new()
	f.shape = BoxShape3D.new()
	f.shape.size = tam
	b.add_child(f)
	b.position = pos + Vector3.UP * tam.y * 0.5
	var n := Node3D.new()
	Modelo.caja(n, tam, Vector3.ZERO, color)
	var largo_x := tam.x > tam.z
	for k in 5: # franjas de peligro
		var x := (k - 2) * (tam.x if largo_x else tam.z) / 5.0
		for s in [-1.0, 1.0]:
			var p := Vector3(x, 0, s * tam.z * 0.52) if largo_x else Vector3(s * tam.x * 0.52, 0, x)
			Modelo.caja(n, Vector3(0.35, tam.y * 0.85, 0.05) if largo_x else Vector3(0.05, tam.y * 0.85, 0.35), p, Color(0.95, 0.8, 0.2))
	var m := MeshInstance3D.new()
	m.mesh = Rompibles._fundir(n)
	m.material_override = Util.material_unido()
	b.add_child(m)
	add_child(b)
	portones[nombre] = b

func abrir(cuales: Array) -> void:
	for n in portones:
		var si: bool = n in cuales
		var b: StaticBody3D = portones[n]
		if b.visible == si:
			b.visible = not si
			(b.get_child(0) as CollisionShape3D).set_deferred("disabled", si)

func trampa(x0: float, z0: float, x1: float, z1: float, y: float, ciclo := 4.0, prendida := 1.6, desfase := 0.0) -> void:
	trampas.append({"caja": AABB(Vector3(x0, y - 0.3, z0), Vector3(x1 - x0, 2.6, z1 - z0)), "ciclo": ciclo, "prendida": prendida, "desfase": desfase})
	adorno(Vector3((x0 + x1) * 0.5, y + 0.02, (z0 + z1) * 0.5), Vector3(x1 - x0, 0.05, z1 - z0), Color(0.16, 0.14, 0.15))
	for k in int(x1 - x0) + 1:
		adorno(Vector3(lerpf(x0, x1, (k + 0.5) / (int(x1 - x0) + 1)), y + 0.05, (z0 + z1) * 0.5), Vector3(0.12, 0.04, z1 - z0), Color(0.95, 0.45, 0.12))

func trampa_prendida(t: Dictionary, tiempo: float) -> bool:
	return fmod(tiempo + t.desfase, t.ciclo) < t.prendida

func peligro_en(p: Vector3) -> String:
	for d in peligros:
		if d.caja.has_point(p):
			return d.tipo
	return ""

# Altura de la superficie si ahí hay agua, o -1000.
func agua_en(p: Vector3) -> float:
	for c in aguas:
		if p.x > c.position.x and p.z > c.position.z and p.x < c.end.x and p.z < c.end.z and p.y > c.position.y:
			return c.end.y
	return -1000.0

func corriente(p: Vector3) -> Vector3:
	if limite_mar <= 0.0:
		return Vector3.ZERO
	var d := Vector3(p.x - centro.x, 0, p.z - centro.z)
	return -d.normalized() * minf(30.0, maxf(0.0, d.length() - limite_mar) * 1.2)

# Agua para nadar y navegar. No es transparente: el que se sumerge se esconde. orillas: [centro, radio] más claras.
func agua(x0: float, z0: float, x1: float, z1: float, y: float, fondo: float, orillas: Array = [], celda := 6.0, hondo := Color(0.08, 0.42, 0.62), claro := Color(0.32, 0.8, 0.78)) -> void:
	aguas.append(AABB(Vector3(x0, fondo, z0), Vector3(x1 - x0, y - fondo, z1 - z0)))
	var nx := maxi(1, int((x1 - x0) / celda))
	var nz := maxi(1, int((z1 - z0) / celda))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in nz + 1:
		for i in nx + 1:
			var p := Vector3(lerpf(x0, x1, i / float(nx)), y, lerpf(z0, z1, j / float(nz)))
			var k := 0.0
			for o in orillas:
				k = maxf(k, 1.0 - clampf((Vector2(p.x - o[0].x, p.z - o[0].z).length() - o[1]) / 14.0, 0.0, 1.0))
			st.set_color(hondo.lerp(claro, k))
			st.add_vertex(p)
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for v in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				st.add_index(v)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var s := ShaderMaterial.new()
	s.shader = preload("res://scripts/agua.gdshader")
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

# Isla o cerro redondo de una pieza: abajo mide r0 y arriba r1.
func tronco(pos: Vector3, r0: float, r1: float, alto: float, color: Color, tapa: Color, lados := 12, giro := 0.0) -> void:
	var puntos := PackedVector3Array()
	var p := _parte(Vector2i(floori(pos.x / lado_zona), floori(pos.z / lado_zona)))
	for k in lados:
		var a := Vector3(cos(TAU * k / lados + giro), 0, sin(TAU * k / lados + giro))
		var b := Vector3(cos(TAU * (k + 1) / lados + giro), 0, sin(TAU * (k + 1) / lados + giro))
		puntos.append_array([a * r0, a * r1 + Vector3.UP * alto])
		var arriba := Vector3.UP * alto
		for t in [[a * r0, a * r1 + arriba, b * r1 + arriba, color], [a * r0, b * r1 + arriba, b * r0, color], [arriba, a * r1 + arriba, b * r1 + arriba, tapa]]:
			var n: Vector3 = (t[2] - t[0]).cross(t[1] - t[0]).normalized()
			if n.dot(Vector3.UP * 0.2 + (t[0] + t[1] + t[2]) * Vector3(1, 0, 1)) < 0.0: # siempre para afuera
				n = -n
				t = [t[0], t[2], t[1], t[3]]
			for i in 3:
				p[0].append(pos + t[i])
				p[1].append(n)
				p[2].append(t[3])
	var f := CollisionShape3D.new()
	f.shape = ConvexPolygonShape3D.new()
	f.shape.points = puntos
	f.position = pos
	_solido.add_child(f)

# Qué punto de la pista tiene más cerca. antes: el que tenía hace un momento, o -1 para buscar en todos.
func lugar_en_pista(p: Vector3, antes := -1) -> int:
	var n := pista.size()
	var mejor := antes
	var record := INF
	for k in range(-3, 6) if antes >= 0 else range(n):
		var i: int = posmod(antes + k, n) if antes >= 0 else k
		var d := pista[i].distance_squared_to(p)
		if d < record:
			record = d
			mejor = i
	return mejor

func escalera_en(p: Vector3) -> Dictionary:
	for e in escaleras:
		if e.caja.has_point(p) or (e.atras.caja.has_point(p) and _sin_pared(e)):
			return e if (p - e.pie).dot(e.dir) < 0.4 else e.atras
	return {}

# Si atrás de la escalera no hay pared, también se sube por el otro lado.
func _sin_pared(e: Dictionary) -> bool:
	if not e.has("libre"):
		var medio: Vector3 = e.pie + e.dir * 0.47 + Vector3.UP * minf(1.2, e.alto * 0.5)
		e["libre"] = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(medio, medio + e.dir * 0.8, 1)).is_empty()
	return e.libre

# --- Piezas quietas ---

# Asfalto que sigue una línea cerrada de puntos.
func cinta(puntos: PackedVector3Array, desde: float, hasta: float, alto: float, color: Color, otro := Color.TRANSPARENT, cada := 1) -> void:
	var n := puntos.size()
	var lado := PackedVector3Array()
	for i in n:
		lado.append((puntos[(i + 1) % n] - puntos[(i - 1 + n) % n]).normalized().cross(Vector3.UP))
	for i in n:
		var j := (i + 1) % n
		var p := _parte(Vector2i(floori(puntos[i].x / lado_zona), floori(puntos[i].z / lado_zona)))
		var y := Vector3.UP * alto
		var q := [puntos[i] + lado[i] * desde + y, puntos[i] + lado[i] * hasta + y, puntos[j] + lado[j] * hasta + y, puntos[j] + lado[j] * desde + y]
		var c := otro if otro.a > 0.0 and (i / cada) % 2 else color
		for k in ([0, 2, 1, 0, 3, 2] if (q[1] - q[0]).cross(q[2] - q[0]).y > 0.0 else [0, 1, 2, 0, 2, 3]):
			p[0].append(q[k])
			p[1].append(Vector3.UP)
			p[2].append(c)

# Dibuja una caja sin choque. brilla: no le afecta la luz (ventanas, carteles, ácido).
func dibujo(tam: Vector3, t: Transform3D, color: Color, brilla := false) -> void:
	var p: Array = _brillo
	if not brilla:
		var k := Vector2i(floori(t.origin.x / lado_zona), floori(t.origin.z / lado_zona))
		if maxf(tam.x, tam.z) <= lado_zona:
			_cara_caja(_parte(k), tam, t, color, false)
			return
		# Las cajas enormes se reparten entre zonas para poder descartar lo que no se ve
		var nx := ceili(tam.x / lado_zona)
		var nz := ceili(tam.z / lado_zona)
		for ix in nx:
			for iz in nz:
				var parte := Vector3(tam.x / nx, tam.y, tam.z / nz)
				var c := t * Vector3((ix + 0.5) * parte.x - tam.x * 0.5, 0, (iz + 0.5) * parte.z - tam.z * 0.5)
				_cara_caja(_parte(Vector2i(floori(c.x / lado_zona), floori(c.z / lado_zona))), parte, Transform3D(t.basis, c), color, false)
		return
	_cara_caja(p, tam, t, color, true)

func _parte(k: Vector2i) -> Array:
	if not _partes.has(k):
		_partes[k] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray()]
	return _partes[k]

func _cara_caja(p: Array, tam: Vector3, t: Transform3D, color: Color, brilla: bool) -> void:
	var m := tam * 0.5
	for eje in 3:
		for s in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[eje] = s
			var u := (eje + 1) % 3
			var v := (eje + 2) % 3
			var nu := 1 if brilla else maxi(1, ceili(tam[u] / baldosa))
			var nv := 1 if brilla else maxi(1, ceili(tam[v] / baldosa))
			for iu in nu:
				for iv in nv:
					var q: Array[Vector3] = []
					for e in [[0, 0], [1, 0], [1, 1], [0, 1]]:
						var c := Vector3.ZERO
						c[eje] = m[eje] * s
						c[u] = -m[u] + tam[u] * (iu + e[0]) / nu
						c[v] = -m[v] + tam[v] * (iv + e[1]) / nv
						q.append(t * c)
					# Cada baldosa varía apenas de tono, y las paredes se oscurecen cerca del piso
					var tono := color
					if not brilla:
						tono = color.lightened(0.025) if (iu * 7 + iv * 13 + int(absf(t.origin.x + t.origin.z))) % 3 == 0 else (color.darkened(0.02) if (iu + iv) % 2 else color)
					for i in ([0, 2, 1, 0, 3, 2] if s > 0.0 else [0, 1, 2, 0, 2, 3]):
						p[0].append(q[i])
						p[1].append((t.basis * n).normalized())
						var abajo := not brilla and eje != 1 and tam.y > 1.5 and q[i].y < t.origin.y - m.y + 0.1
						p[2].append(tono.darkened(0.22) if abajo else tono)

# Caja con choque. pos es el centro de la base.
func bloque(pos: Vector3, tam: Vector3, color: Color, giro := 0.0) -> void:
	bloque_t(tam, Transform3D(Basis(Vector3.UP, giro), pos + Vector3.UP * tam.y * 0.5), color)

func bloque_t(tam: Vector3, t: Transform3D, color: Color, se_ve := true) -> void:
	var f := CollisionShape3D.new()
	f.shape = BoxShape3D.new()
	f.shape.size = tam
	f.transform = t
	_solido.add_child(f)
	if se_ve:
		dibujo(tam, t, color)

func adorno(pos: Vector3, tam: Vector3, color: Color, brilla := false, giro := Vector3.ZERO) -> void:
	dibujo(tam, Transform3D(Basis.from_euler(giro), pos), color, brilla)

# Piso con huecos rectangulares (Rect2 en x, z). y es la altura donde se pisa.
func piso(x0: float, z0: float, x1: float, z1: float, y: float, color: Color, huecos: Array = [], grosor := 0.5) -> void:
	var xs := [x0, x1]
	var zs := [z0, z1]
	for h: Rect2 in huecos:
		xs.append_array([h.position.x, h.end.x])
		zs.append_array([h.position.y, h.end.y])
	xs.sort()
	zs.sort()
	for j in zs.size() - 1:
		if zs[j + 1] - zs[j] < 0.01:
			continue
		var desde: float = x0
		for i in xs.size():
			var tapa := i == xs.size() - 1
			if not tapa and xs[i + 1] - xs[i] > 0.01:
				var c := Vector2((xs[i] + xs[i + 1]) * 0.5, (zs[j] + zs[j + 1]) * 0.5)
				tapa = huecos.any(func(h: Rect2): return h.has_point(c))
			if tapa:
				if xs[i] - desde > 0.01:
					bloque(Vector3((desde + xs[i]) * 0.5, y - grosor, (zs[j] + zs[j + 1]) * 0.5), Vector3(xs[i] - desde, grosor, zs[j + 1] - zs[j]), color)
				if i < xs.size() - 1:
					desde = xs[i + 1]

# Pared recta de a hasta b (x, z). huecos: [desde, ancho, abajo, arriba, tipo de pieza o -1], en metros desde a.
func muro(a: Vector2, b: Vector2, y: float, alto: float, color: Color, huecos: Array = [], grosor := 0.4) -> void:
	var largo := a.distance_to(b)
	var d := (b - a) / largo
	var en_x := absf(d.x) > 0.5
	var tramo := func(desde: float, hasta: float, y0: float, y1: float, tipo: int) -> void:
		if hasta - desde < 0.02 or y1 - y0 < 0.02:
			return
		var c := a + d * (desde + hasta) * 0.5
		var tam := Vector3(hasta - desde, y1 - y0, grosor) if en_x else Vector3(grosor, y1 - y0, hasta - desde)
		if tipo < 0:
			bloque(Vector3(c.x, y + y0, c.y), tam, color)
		else:
			if tipo == T.VIDRIO:
				tam = Vector3(tam.x, tam.y, 0.12) if en_x else Vector3(0.12, tam.y, tam.z)
			pieza(tipo, Vector3(c.x, y + y0, c.y), tam)
	huecos = huecos.duplicate()
	huecos.sort_custom(func(p, q): return p[0] < q[0])
	var x := 0.0
	for h in huecos:
		tramo.call(x, h[0], 0.0, alto, -1)
		tramo.call(h[0], h[0] + h[1], 0.0, h[2], -1)
		tramo.call(h[0], h[0] + h[1], minf(h[3], alto), alto, -1)
		if h[4] >= 0:
			var partes := maxi(1, roundi(h[1] / 2.5)) # los paños largos se rompen por partes
			for k in partes:
				tramo.call(h[0] + h[1] * k / partes, h[0] + h[1] * (k + 1) / partes, h[2], minf(h[3], alto), h[4])
		x = h[0] + h[1]
	tramo.call(x, largo, 0.0, alto, -1)

# Rampa cuya superficie va de a hasta b.
func rampa(a: Vector3, b: Vector3, ancho: float, color: Color) -> void:
	var d := b - a
	var frente := d.normalized()
	var lado := Vector3.UP.cross(frente).normalized()
	var arriba := frente.cross(lado)
	var t := Transform3D(Basis(lado, arriba, frente), (a + b) * 0.5 - arriba * 0.15)
	bloque_t(Vector3(ancho, 0.3, d.length() + 0.12), t, color)
	for k in int(d.length() / 0.8): # listones: se lee como escalera
		adorno(a + d * (k + 0.5) * 0.8 / d.length() + arriba * 0.015, Vector3(ancho * 0.92, 0.04, 0.12), color.darkened(0.25), false, t.basis.get_euler())

# Loma de una sola pieza, sin juntas donde se trabe una rueda. largo y tapa: del centro a cada punta, sobre z.
func loma(pos: Vector3, giro: float, ancho: float, largo: float, tapa: float, alto: float, color: Color) -> void:
	var t := Transform3D(Basis(Vector3.UP, giro), pos)
	var puntos := PackedVector3Array()
	for x in [-ancho * 0.5, ancho * 0.5]:
		for q in [[-largo, 0.0], [-tapa, alto], [tapa, alto], [largo, 0.0], [-largo, -0.5], [largo, -0.5]]:
			puntos.append(Vector3(x, q[1], q[0]))
	var f := CollisionShape3D.new()
	f.shape = ConvexPolygonShape3D.new()
	f.shape.points = puntos
	f.transform = t
	_solido.add_child(f)
	var sube := Vector3(0, alto, largo - tapa)
	var ang := atan2(alto, largo - tapa)
	dibujo(Vector3(ancho, alto, tapa * 2.0), t * Transform3D(Basis.IDENTITY, Vector3.UP * alto * 0.5), color)
	for s in [-1.0, 1.0]:
		var b := Basis(Vector3.RIGHT, ang * s)
		var medio := Vector3(0, alto * 0.5, (largo + tapa) * 0.5 * s)
		dibujo(Vector3(ancho, 0.4, sube.length()), t * Transform3D(b, medio - b.y * 0.2), color.lightened(0.06))
		for k in 5: # franjas claras: se ve de lejos hacia dónde sube
			dibujo(Vector3(ancho * 0.8, 0.03, 0.5), t * Transform3D(b, medio + b.z * (k - 2) * 2.4), color.lightened(0.4))
		for k in 4: # costados, en escalones
			var z: float = lerpf(tapa, largo, (k + 0.5) / 4.0) * s
			var h: float = alto * (1.0 - (k + 1.0) / 4.0)
			if h > 0.1:
				dibujo(Vector3(ancho * 0.98, h, (largo - tapa) / 4.0), t * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.5, z)), color.darkened(0.1))

# Escalera de mano. pie: al frente de la pared; dir: hacia la pared.
func escalera(pie: Vector3, alto: float, dir: Vector3, color := Color(0.75, 0.62, 0.25)) -> void:
	var lado := Vector3.UP.cross(dir)
	var pared := pie + dir * 0.4
	for s in [-0.45, 0.45]:
		adorno(pared + lado * s + Vector3.UP * (alto + 0.4) * 0.5, Vector3(0.09, alto + 0.4, 0.09), color)
	for k in int(alto / 0.4) + 1:
		adorno(pared + Vector3.UP * (0.2 + k * 0.4), lado.abs() * 0.9 + Vector3(0.06, 0.06, 0.06), color.darkened(0.1))
	# Se choca contra ella: así no se la traspasa, y se puede subir aunque no haya pared atrás
	bloque_t(lado.abs() * 0.95 + dir.abs() * 0.08 + Vector3.UP * (alto - 0.05), Transform3D(Basis.IDENTITY, pared + Vector3.UP * (alto - 0.05) * 0.5), color, false)
	var tam := lado.abs() * 1.6 + dir.abs() * 1.3
	var caja := AABB(pie - tam * 0.5 + Vector3.DOWN * 0.2, tam + Vector3.UP * (alto + 0.35))
	var del_otro := AABB(caja.position + dir * 0.8, caja.size)
	escaleras.append({"pie": pie, "alto": alto, "dir": dir, "caja": caja, "atras": {"pie": pie + dir * 0.8, "alto": alto, "dir": -dir, "caja": del_otro}})

# Recorrido de saltos: el primer punto ya existe, y en los demás pone una tarima sobre un poste.
# Entre bordes, hasta 3 m de hueco y 2 m de subida. base: dónde apoyan los postes.
func saltos(puntos: Array, color: Color, base := 0.0, lado := 2.4) -> void:
	recorridos.append(puntos)
	for p: Vector3 in puntos.slice(1):
		bloque(Vector3(p.x, base, p.z), Vector3(0.6, p.y - 0.4 - base, 0.6), color.darkened(0.35))
		bloque(Vector3(p.x, p.y - 0.4, p.z), Vector3(lado, 0.4, lado), color)

# Andamio: parantes, cruces en X a los costados y un piso arriba de cada nivel.
func andamio(pos: Vector3, tam: Vector2, alto: float, niveles: int, metal := Color(0.62, 0.64, 0.68), tabla := Color(0.66, 0.5, 0.3)) -> void:
	var h := alto / niveles
	for x in [-0.5, 0.5]:
		for z in [-0.5, 0.5]:
			bloque(pos + Vector3(x * (tam.x - 0.2), 0, z * (tam.y - 0.2)), Vector3(0.16, alto - 0.2, 0.16), metal)
	for k in niveles:
		bloque(pos + Vector3.UP * (h * (k + 1) - 0.2), Vector3(tam.x, 0.2, tam.y), tabla)
		for s in [-1.0, 1.0]:
			for g in [-1.0, 1.0]:
				adorno(pos + Vector3(0, h * (k + 0.5), s * (tam.y * 0.5 - 0.1)), Vector3(Vector2(tam.x, h).length() * 0.94, 0.07, 0.07), metal.darkened(0.15), false, Vector3(0, 0, g * atan2(h, tam.x)))

func baranda(a: Vector3, b: Vector3, color := Color(0.85, 0.7, 0.2)) -> void:
	var d := b - a
	var giro := Vector3(0, atan2(-d.z, d.x), 0)
	for y in [0.5, 1.0]:
		adorno((a + b) * 0.5 + Vector3.UP * y, Vector3(d.length(), 0.07, 0.07), color, false, giro)
	var n := maxi(1, int(d.length() / 2.5))
	for k in n + 1:
		adorno(a + d * k / n + Vector3.UP * 0.5, Vector3(0.08, 1.0, 0.08), color)

func lampara(pos: Vector3, color: Color, alcance := 12.0, fuerza := 2.2) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = fuerza
	l.omni_range = alcance
	l.light_specular = 0.0
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 10.0
	add_child(l)
	adorno(pos + Vector3.UP * 0.18, Vector3(1.0, 0.14, 0.45), Color(0.2, 0.2, 0.22))
	adorno(pos + Vector3.UP * 0.09, Vector3(0.86, 0.06, 0.32), color.lightened(0.5), true)

func cartel(texto: String, pos: Vector3, giro: float, color: Color, tam := 180) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = tam
	l.pixel_size = 0.01
	l.modulate = color
	l.outline_size = 24
	l.outline_modulate = color.darkened(0.75)
	l.position = pos
	l.rotation.y = giro
	l.visibility_range_end = 90.0
	add_child(l)

# Cúpula para volar: una red que se ve desde lejos, y una pared al ras del piso para los que van a pie.
func poner_cupula(c: Vector3, radio: float) -> void:
	cupula = {"centro": c, "radio": radio}
	var ras := sqrt(radio * radio - c.y * c.y)
	for k in 48:
		var g := TAU * k / 48.0
		bloque_t(Vector3(2, 16, TAU * ras / 48.0 + 1.0), Transform3D(Basis(Vector3.UP, -g), Vector3(c.x + cos(g) * (ras + 0.5), 7, c.z + sin(g) * (ras + 0.5))), Color.WHITE, false)
	# Esfera de triángulos: se parte un octaedro
	var caras: Array = []
	for x in [-1, 1]:
		for z in [-1, 1]:
			caras.append([Vector3.UP, Vector3(x, 0, 0), Vector3(0, 0, z)])
			caras.append([Vector3.DOWN, Vector3(x, 0, 0), Vector3(0, 0, z)])
	for n in 3:
		var mas: Array = []
		for t in caras:
			var a: Vector3 = (t[0] + t[1]).normalized()
			var b: Vector3 = (t[1] + t[2]).normalized()
			var d: Vector3 = (t[2] + t[0]).normalized()
			mas.append_array([[t[0], a, d], [a, t[1], b], [d, b, t[2]], [a, b, d]])
		caras = mas
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hechas := {}
	for i in caras.size():
		var t: Array = caras[i]
		if maxf(t[0].y, maxf(t[1].y, t[2].y)) * radio + c.y < 0.0:
			continue
		st.set_color(cielo.lerp(Color(0.9, 0.99, 1.0), 0.75 if cielo.get_luminance() > 0.15 else 0.2)) # sólida: lo transparente a pantalla completa es caro
		for k in 3:
			var a: Vector3 = t[k]
			var b: Vector3 = t[(k + 1) % 3]
			var clave := (a + b).snapped(Vector3.ONE * 0.001)
			if hechas.has(clave):
				continue
			hechas[clave] = true
			var l := a.cross(b).normalized() * 0.22
			for p in [a * radio - l, a * radio + l, b * radio + l, a * radio - l, b * radio + l, b * radio - l]:
				st.add_vertex(c + p)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

# Edificios lejanos con ventanas encendidas: puro decorado, una sola malla.
func ciudad(radio: float, base: float, color: Color, luz: Color) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for k in 34:
		var g := TAU * k / 34.0
		var lejos := radio + r.randf_range(0, 45)
		var tam := Vector3(r.randf_range(12, 20), r.randf_range(26, 62), 12)
		var t := Transform3D(Basis(Vector3.UP, -g + PI * 0.5), centro + Vector3(cos(g) * lejos, base + tam.y * 0.5, sin(g) * lejos))
		dibujo(tam, t, color.darkened(r.randf() * 0.3), true)
		for n in 9:
			var v := Vector3((r.randi_range(0, 4) - 2) * tam.x * 0.18, tam.y * r.randf_range(-0.1, 0.46), 0)
			for s in [-1, 1]:
				dibujo(Vector3(1.3, 1.7, 0.1), t * Transform3D(Basis.IDENTITY, v + Vector3(0, 0, 6.05 * s)), luz.darkened(r.randf() * 0.5), true)

# --- Piezas que se rompen, caen o explotan. pos: centro de la base ---

func pieza(tipo: int, pos: Vector3, tam: Vector3) -> int:
	piezas.append({"tipo": tipo, "pos": pos + Vector3.UP * tam.y * 0.5, "tam": tam})
	return piezas.size() - 1

# Parapetos: agachado tapan entero y parado se tira por arriba.
func parapetos(lista: Array, color: Color, y := 0.0) -> void:
	for i in lista.size():
		var g := 0.12 if i % 2 else -0.12
		var p := Vector3(lista[i][0], y, lista[i][1])
		bloque(p, Vector3(3.0, 1.15, 0.9), color, g)
		adorno(p + Vector3.UP * 1.17, Vector3(3.1, 0.1, 1.0), color.lightened(0.25), false, Vector3(0, g, 0))

func cajas(lista: Array, lado := 1.2) -> void:
	for p in lista:
		pieza(T.CAJA, p, Vector3.ONE * lado)

func barriles(lista: Array) -> void:
	for p in lista:
		pieza(T.BARRIL, p, Vector3(0.8, 1.15, 0.8))

func baldes(lista: Array) -> void:
	for p in lista:
		pieza(T.BALDE, p, Vector3(0.5, 0.5, 0.5))

func fuegos(lista: Array) -> void:
	for p in lista:
		pieza(T.FUEGO, p, Vector3(0.75, 1.0, 0.75))

func tanques(lista: Array) -> void:
	for p in lista:
		pieza(T.TANQUE, p, Vector3(1.5, 2.2, 1.5))

func pesadas(lista: Array) -> void:
	for p in lista:
		pieza(T.PESADO, p, Vector3(1.5, 1.5, 1.5))

# Carga colgada de un cable: si se rompe el cable, cae y aplasta.
# Carga colgada: tiene que quedar a la altura de una pasarela y a un salto de ella (tests/mapas.gd lo prueba).
func colgado(pos: Vector3, tam: Vector3, y_techo: float) -> void:
	var y := pos.y + tam.y
	var c := pieza(T.CABLE, Vector3(pos.x, y, pos.z), Vector3(0.4, y_techo - y, 0.4))
	piezas[pieza(T.PESADO, pos, tam)]["cable"] = c

# Lo mismo, con una viga y su poste para donde no hay techo. pie: dónde se apoya el poste.
func pescante(pos: Vector3, tam: Vector3, pie: Vector3, alto := 6.0, color := Color(0.88, 0.62, 0.14)) -> void:
	var y := pos.y + tam.y + alto
	var d := Vector3(pos.x - pie.x, 0, pos.z - pie.z)
	bloque(pie, Vector3(0.5, y - pie.y + 0.5, 0.5), color)
	bloque_t(Vector3(0.4, 0.5, d.length() + 0.5), Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), Vector3(pie.x, y + 0.25, pie.z) + d * 0.5), color)
	colgado(pos, tam, y)

func arma(tipo: int, pos: Vector3) -> void:
	objetos.append([tipo, pos])

func acido(x0: float, z0: float, x1: float, z1: float, y: float, fondo: float, tipo := "acido", color := Color(0.42, 0.95, 0.16)) -> void:
	dibujo(Vector3(x1 - x0, 0.1, z1 - z0), Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5)), color, true)
	for k in int((x1 - x0) * (z1 - z0) / 14.0): # manchas más claras: que se lea como líquido
		var g := fmod(k * 0.618, 1.0)
		var h := fmod(k * 0.377 + 0.2, 1.0)
		dibujo(Vector3(1.6 + g, 0.02, 0.25), Transform3D(Basis.IDENTITY, Vector3(lerpf(x0 + 1.5, x1 - 1.5, g), y + 0.06, lerpf(z0 + 0.5, z1 - 0.5, h))), color.lightened(0.4), true)
	peligros.append({"caja": AABB(Vector3(x0, fondo, z0), Vector3(x1 - x0, y + 0.1 - fondo, z1 - z0)), "tipo": tipo})
