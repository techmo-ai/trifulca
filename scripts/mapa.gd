class_name Mapa
extends Node3D
# Mapa original "El Depósito": patio con contenedores, pasarelas y rampas.
const APARICIONES: Array[Vector3] = [
	Vector3(-24, 0.2, -24), Vector3(24, 0.2, -24), Vector3(-24, 0.2, 24), Vector3(24, 0.2, 24),
	Vector3(0, 4.3, -14), Vector3(0, 0.2, 26), Vector3(-26, 0.2, 0), Vector3(26, 0.2, 0),
]
const OBJETOS := [
	[Armas.BAZOOCA, Vector3(0, 4.0, -14)], [Armas.RIFLE, Vector3(-27, 0, -8)], [Armas.ESCOPETA, Vector3(-14, 0, -20)], [Armas.ESCOPETA, Vector3(10, 0, 24)],
	[Armas.ESPADA, Vector3(26, 0, -6)], [Armas.ESPADA, Vector3(-9, 0, 22)], [Armas.SUBFUSIL, Vector3(-10, 0, 12)], [Armas.SUBFUSIL, Vector3(13, 0, 4)],
	[Armas.BATE, Vector3(0, 0, 9)], [Armas.BATE, Vector3(-18, 0, -5)], [Armas.BATE, Vector3(18, 0, -18)],
	[Armas.PISTOLA, Vector3(-27, 0, 14)], [Armas.PISTOLA, Vector3(27, 0, 14)],
	[Objetos.MUNICION, Vector3(-3, 0, -5)], [Objetos.MUNICION, Vector3(14, 0, -8)], [Objetos.MUNICION, Vector3(-20, 0, 14)], [Objetos.MUNICION, Vector3(20, 0, 16)],
	[Objetos.BOTIQUIN, Vector3(0, 0, -14)], [Objetos.BOTIQUIN, Vector3(24, 0, 20)], [Objetos.BOTIQUIN, Vector3(-26, 0, 24)],
]
const CEMENTO := Color(0.42, 0.43, 0.45)
const LADRILLO := Color(0.55, 0.33, 0.26)
const TEAL := Color(0.16, 0.48, 0.5)
const MOSTAZA := Color(0.82, 0.6, 0.18)
const MADERA := Color(0.52, 0.38, 0.22)

func _ready() -> void:
	_bloque(Vector3(64, 1, 64), Vector3(0, -0.5, 0), CEMENTO)
	for s in [-1, 1]:
		_bloque(Vector3(64, 5, 1), Vector3(0, 2.5, 32 * s), LADRILLO)
		_bloque(Vector3(1, 5, 64), Vector3(32 * s, 2.5, 0), LADRILLO)
		Util.caja(self, Vector3(0.25, 0.02, 44), Vector3(12 * s, 0.01, 0), MOSTAZA)
	# Plataforma del depósito, con una rampa a cada lado
	_bloque(Vector3(16, 0.5, 8), Vector3(0, 3.75, -14), CEMENTO)
	for x in [-7.5, 7.5]:
		for z in [-17.5, -10.5]:
			_bloque(Vector3(0.6, 3.5, 0.6), Vector3(x, 1.75, z), MOSTAZA)
	_rampa(Vector3(-12.6, 1.85, -14), 1)
	_rampa(Vector3(12.6, 1.85, -14), -1)
	_bloque(Vector3(3, 1.1, 0.4), Vector3(-3, 4.55, -11), MADERA)
	_bloque(Vector3(3, 1.1, 0.4), Vector3(4, 4.55, -16), MADERA)
	# Contenedores
	_bloque(Vector3(9, 3, 3), Vector3(-18, 1.5, 9), TEAL)
	_bloque(Vector3(3, 3, 9), Vector3(18, 1.5, 9), LADRILLO)
	_bloque(Vector3(9, 3, 3), Vector3(6, 1.5, 17), MOSTAZA)
	_bloque(Vector3(3, 3, 9), Vector3(-6, 1.5, 15), TEAL)
	_bloque(Vector3(3, 3, 7), Vector3(-22, 1.5, -11), LADRILLO)
	_bloque(Vector3(3, 3, 7), Vector3(22, 1.5, -11), TEAL)
	# Cajas de madera: coberturas y escalones
	for p in [Vector3(-3, 0.6, 2), Vector3(4, 0.6, 4), Vector3(9, 0.6, -3), Vector3(-10, 0.6, -2),
			Vector3(-12.5, 0.6, 9), Vector3(1, 0.6, 15), Vector3(18, 0.6, 3.5), Vector3(-15, 0.6, 20),
			Vector3(13, 0.6, 24), Vector3(0, 0.6, -24)]:
		_bloque(Vector3(1.8, 1.2, 1.8), p, MADERA)
	_unir_por_zonas()
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, 35, 0)
	sol.light_color = Color(1, 0.93, 0.8)
	sol.shadow_enabled = false
	add_child(sol)
	var amb := Environment.new()
	amb.background_mode = Environment.BG_COLOR
	amb.background_color = Color(0.93, 0.66, 0.45)
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color(0.62, 0.66, 0.8)
	amb.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = amb
	add_child(we)

func _bloque(tam: Vector3, pos: Vector3, color: Color) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.position = pos
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = tam
	forma.shape = caja
	cuerpo.add_child(forma)
	Util.caja(cuerpo, tam, Vector3.ZERO, color)
	add_child(cuerpo)
	return cuerpo

func _rampa(pos: Vector3, lado: int) -> void:
	_bloque(Vector3(10.4, 0.4, 5), pos, CEMENTO).rotation.z = lado * atan2(4.0, 9.4)

# Cuatro zonas, una malla cada una: la zona que queda fuera de cámara no se dibuja.
func _unir_por_zonas() -> void:
	var zonas := {}
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var c := to_local(m.global_position)
		var zona := Vector2i(int(c.x > 0), int(c.z > 0))
		if not zonas.has(zona):
			zonas[zona] = [] as Array[MeshInstance3D]
		zonas[zona].append(m)
	for z in zonas:
		Util.unir(self, zonas[z])
