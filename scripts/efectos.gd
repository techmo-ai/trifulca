class_name Efectos
extends Node3D
# Reserva fija de trazas e impactos: no se crean nodos durante el combate.
const CANTIDAD := 32
var _trazas: Array[MeshInstance3D] = []
var _impactos: Array[MeshInstance3D] = []
var _vida := PackedFloat32Array()
var _i := 0
var sangre: Sangre
# Nubes: polvo, humo, sangre de historieta (chispas rojas) y fuego.
const NUBES := 170
var _nubes: MultiMesh # todas en una sola orden de dibujo
var _datos: Array[Dictionary] = []
var _n := 0

func _ready() -> void:
	sangre = Sangre.new()
	add_child(sangre)
	_vida.resize(CANTIDAD)
	for n in CANTIDAD:
		_trazas.append(Util.caja(self, Vector3(0.035, 0.035, 1), Vector3.ZERO, Color(1, 0.9, 0.5), true))
		_impactos.append(Util.caja(self, Vector3(0.16, 0.16, 0.16), Vector3.ZERO, Color(1, 0.75, 0.3), true))
		_trazas[n].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_impactos[n].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_trazas[n].hide()
		_impactos[n].hide()
	var bola := Modelo.torno([[-0.5, 0.2, 0.2], [-0.22, 0.46, 0.46], [0.22, 0.46, 0.46], [0.5, 0.2, 0.2]], 6)
	_nubes = MultiMesh.new()
	_nubes.transform_format = MultiMesh.TRANSFORM_3D
	_nubes.use_colors = true
	_nubes.mesh = bola
	_nubes.instance_count = NUBES
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = _nubes
	nodo.material_override = Rompibles._material_charco()
	nodo.custom_aabb = AABB(Vector3(-300, -50, -300), Vector3(600, 300, 600))
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)
	for n in NUBES:
		_nubes.set_instance_transform(n, Rompibles.NADA)
		_datos.append({"t": 1.0, "dura": 1.0, "vel": Vector3.ZERO, "tam": 0.1, "pos": Vector3.ZERO})

func _nube(pos: Vector3, vel: Vector3, tam: float, dura: float, color: Color) -> void:
	_nubes.set_instance_color(_n, color)
	_datos[_n] = {"t": 0.0, "dura": dura, "vel": vel, "tam": tam, "pos": pos}
	_n = (_n + 1) % NUBES

func polvo(pos: Vector3) -> void:
	_nube(pos + Vector3.UP * 0.08, Vector3(randf_range(-0.4, 0.4), 0.7, randf_range(-0.4, 0.4)), 0.24, 0.4, Color(0.8, 0.74, 0.68))

func estela(pos: Vector3) -> void:
	_nube(pos, Vector3(randf_range(-0.3, 0.3), 0.3, randf_range(-0.3, 0.3)), 0.34, 0.45, Color(0.86, 0.83, 0.8))

func llama(pos: Vector3, tam: float) -> void:
	_nube(pos, Vector3(randf_range(-0.3, 0.3), 2.0, randf_range(-0.3, 0.3)), tam, 0.5, [Color(1, 0.85, 0.35), Color(1, 0.5, 0.12), Color(0.9, 0.25, 0.1)][_n % 3])

# Llama de la mochila: acompaña al que vuela, así no se le viene encima a la cámara.
func propulsor(pos: Vector3, vel: Vector3, tam: float) -> void:
	_nube(pos, vel, tam, 0.13, [Color(1, 0.9, 0.45), Color(1, 0.55, 0.12), Color(0.95, 0.3, 0.1)][_n % 3])

func espuma(pos: Vector3) -> void:
	_nube(pos, Vector3(randf_range(-0.8, 0.8), 0.6, randf_range(-0.8, 0.8)), 0.42, 0.7, Color(0.9, 0.97, 1.0))

func chapuzon(pos: Vector3) -> void:
	for k in 9:
		var g := TAU * k / 9.0
		_nube(pos, Vector3(cos(g) * 1.8, 3.4, sin(g) * 1.8), 0.3, 0.5, Color(0.85, 0.95, 1.0))

func burbuja(pos: Vector3) -> void:
	_nube(pos, Vector3(0, 0.5, 0), 0.3, 0.6, Color(0.7, 1, 0.4))

func humo(pos: Vector3) -> void:
	_nube(pos, Vector3(randf_range(-0.4, 0.4), 2.2, randf_range(-0.4, 0.4)), 0.6, 0.9, Color(0.3, 0.29, 0.32))

func golpazo(pos: Vector3, fuerte: bool) -> void:
	for k in 8 if fuerte else 5:
		var g := TAU * k / (8.0 if fuerte else 5.0)
		_nube(pos, Vector3(cos(g) * 5.0, sin(g) * 5.0, sin(g * 2.0) * 3.0), 0.26 if fuerte else 0.17, 0.2, Color(1, 0.93, 0.5))

# Chorro del lanzallamas: bolas que salen rápido y se agrandan.
func fuego(desde: Vector3, hasta: Vector3) -> void:
	var d := hasta - desde
	for k in 2:
		var azar := Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)) * (0.4 + d.length() * 0.05)
		_nube(desde + d * 0.08 * k, (d + azar) / 0.42, 0.5 + 0.09 * d.length(), 0.42, [Color(1, 0.88, 0.4), Color(1, 0.55, 0.12), Color(0.95, 0.3, 0.1)][_n % 3])

func explosion(pos: Vector3, escala := 1.0) -> void:
	var colores := [Color(1, 0.95, 0.6), Color(1, 0.62, 0.15), Color(0.9, 0.3, 0.12), Color(0.3, 0.27, 0.3)]
	for k in mini(60, int(22 * escala)):
		var dir := Vector3(randf_range(-1, 1), randf_range(-0.1, 1), randf_range(-1, 1)).normalized()
		_nube(pos + dir * 0.5 * escala, dir * randf_range(3, 7) * escala, randf_range(1.2, 2.4) * escala, (0.8 if k % 4 == 3 else 0.45) * sqrt(escala), colores[k % 4])

# Papelitos de colores que salen para adelante y caen.
func confeti(desde: Vector3, hasta: Vector3) -> void:
	var d := (hasta - desde).limit_length(16.0)
	for k in 2:
		_nube(desde + d * 0.1 * k, d / 0.6 * randf_range(0.5, 1.1) + Vector3(randf_range(-1, 1), randf_range(-1, 2), randf_range(-1, 1)), 0.2, 0.6, [Color(0.95, 0.25, 0.3), Color(1.0, 0.85, 0.25), Color(0.3, 0.75, 0.95), Color(0.7, 0.4, 0.95), Color(0.4, 0.9, 0.45)].pick_random())

# Onda violeta que se abre.
func pulso(desde: Vector3, hasta: Vector3) -> void:
	var d := hasta - desde
	var b := Basis.looking_at(d, Vector3.RIGHT if absf(d.normalized().y) > 0.98 else Vector3.UP)
	for k in 14:
		var g := TAU * k / 14.0
		_nube(desde, d / 0.35 * 0.8 + b * Vector3(cos(g), sin(g), 0) * d.length() * 0.75, 0.5, 0.35, Color(0.8, 0.5, 1.0) if k % 2 else Color(0.95, 0.85, 1.0))

# Estela del que vuela.
func brillo(pos: Vector3, vel: Vector3) -> void:
	_nube(pos, vel, 0.1, 0.14, Color(0.55, 1.0, 0.8) if _n % 2 else Color(1.0, 0.95, 0.6))

# Soga que cruza el aire, y rayo de luz.
func cinta(desde: Vector3, hasta: Vector3, color: Color) -> void:
	var n := clampi(int(desde.distance_to(hasta) / 0.7), 4, 40)
	for k in n:
		_nube(desde.lerp(hasta, (k + 0.5) / n), Vector3.DOWN * 0.6, 0.12, 0.22, color)

func rayo(desde: Vector3, hasta: Vector3, color: Color) -> void:
	var n := clampi(int(desde.distance_to(hasta) / 1.6), 3, 26)
	for k in n:
		_nube(desde.lerp(hasta, (k + 0.5) / n), Vector3.ZERO, 0.2, 0.12, color)
	disparo(desde, hasta)

func disparo(desde: Vector3, hasta: Vector3) -> void:
	var largo := desde.distance_to(hasta)
	if largo < 0.1:
		return
	var dir := (hasta - desde) / largo
	var arriba := Vector3.RIGHT if absf(dir.y) > 0.98 else Vector3.UP
	_trazas[_i].global_transform = Transform3D(Basis.looking_at(dir, arriba) * Basis.from_scale(Vector3(1, 1, largo)), (desde + hasta) * 0.5)
	_trazas[_i].show()
	golpe(hasta)

func golpe(pos: Vector3) -> void:
	_impactos[_i].global_position = pos
	_impactos[_i].show()
	_vida[_i] = 0.1
	_i = (_i + 1) % CANTIDAD

func _process(delta: float) -> void:
	for n in NUBES:
		var d := _datos[n]
		if d.t < 1.0:
			d.t += delta / d.dura
			d.pos += d.vel * delta
			var tam: float = d.tam * sin(minf(1.0, d.t * 0.8 + 0.2) * PI)
			_nubes.set_instance_transform(n, Transform3D(Basis.from_euler(Vector3(n, n * 2.0, 0)).scaled(Vector3.ONE * maxf(0.01, tam)), d.pos) if d.t < 1.0 else Rompibles.NADA)
	for n in CANTIDAD:
		if _vida[n] > 0.0:
			_vida[n] -= delta
			if _vida[n] <= 0.0:
				_trazas[n].hide()
				_impactos[n].hide()
