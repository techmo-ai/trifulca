class_name Maquina
extends StaticBody3D
# Cosa grande que se destruye a tiros en la campaña: máquinas de la fábrica y partes de los vehículos jefe.
# La vida la lleva el servidor y viaja en Campana.estado.
static var _mallas := {}
var partida: Partida
var id := 0
var tipo := ""
var nombre := ""
var vida := 100
var vida_max := 100
var tapada := false # todavía no se le puede hacer daño
var tam := Vector3.ONE
var auto: Auto # si va montada en un vehículo
var _malla: MeshInstance3D
var _humo := 0.0
var _sacude := 0.0

func armar(d: Dictionary) -> void:
	tipo = d.tipo
	nombre = d.get("nombre", tipo)
	tam = d.tam
	vida_max = d.vida
	vida = d.vida
	tapada = d.get("tapada", false)
	collision_layer = 4
	collision_mask = 0
	var f := CollisionShape3D.new()
	f.shape = BoxShape3D.new()
	f.shape.size = tam
	f.position.y = tam.y * 0.5
	add_child(f)
	_malla = malla(tipo, tam)
	add_child(_malla)
	position = d.pos
	rotation.y = d.get("giro", 0.0)

func centro() -> Vector3:
	return global_transform * Vector3(0, tam.y * 0.5, 0)

func sana() -> bool:
	return vida > 0

var _resto := 0.0
func danar(cantidad: int, autor: Peleador) -> void:
	if partida.red.es_cliente() or not sana() or partida.campana.en_cine or (autor and autor.equipo == 2):
		return
	if tapada:
		partida.sonar("metal", centro())
		return
	_resto += cantidad / float(partida.campana.nivel().jefe) # más dura según la dificultad
	poner_vida(vida - int(_resto))
	_resto -= int(_resto)
	if autor and partida.es_persona(autor):
		partida.campana.toco_maquina(autor, vida <= 0)
	if vida <= 0:
		partida.explotar(centro(), 5.0, 40, autor, 1.5)
	partida.campana.maquinas_cambiaron()

func poner_vida(v: int) -> void:
	v = maxi(0, v)
	if v < vida:
		_sacude = 0.15
	if (v > 0) != (vida > 0):
		_malla.material_override = Util.material_unido() if v > 0 else _hollin()
	vida = v

static func _hollin() -> StandardMaterial3D:
	if Auto._hollin == null:
		Auto._hollin = Util.material_unido().duplicate()
		Auto._hollin.albedo_color = Color(0.13, 0.115, 0.11)
	return Auto._hollin

func _process(delta: float) -> void:
	_sacude = maxf(0.0, _sacude - delta)
	_malla.position = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * _sacude * 0.3
	if tipo == "torreta" and sana(): # mira al héroe más cercano
		var o := partida.campana.cercano(global_position)
		if o:
			var d := global_transform.affine_inverse() * o.pecho()
			_malla.rotation.y = lerp_angle(_malla.rotation.y, atan2(-d.x, -d.z), minf(1.0, 5.0 * delta))
	if vida > vida_max * 0.5 or tapada:
		return
	_humo -= delta
	if _humo <= 0.0 and centro().distance_to(partida.local.global_position) < 70.0:
		_humo = 0.3 if vida > 0 else 0.2
		partida.efectos.humo(centro() + Vector3(randf_range(-0.4, 0.4) * tam.x, tam.y * 0.4, 0))
		if vida <= 0 and randf() < 0.5:
			partida.efectos.llama(centro() + Vector3(randf_range(-0.4, 0.4) * tam.x, tam.y * 0.3, randf_range(-0.4, 0.4) * tam.z), 1.0)

static func malla(tipo_: String, t: Vector3) -> MeshInstance3D:
	var clave := tipo_ + str(t)
	if not _mallas.has(clave):
		var n := Node3D.new()
		var gris := Color(0.4, 0.43, 0.48)
		var oscuro := Color(0.17, 0.18, 0.21)
		var rojo := Color(0.85, 0.2, 0.15)
		var aviso := Color(0.95, 0.72, 0.15)
		match tipo_:
			"torreta":
				Modelo.poner(n, Modelo.torno([[0.0, 0.5 * t.x, 0.5 * t.x], [0.35 * t.y, 0.42 * t.x, 0.42 * t.x], [0.36 * t.y, 0.1, 0.1]], 10), Vector3.ZERO, oscuro)
				Modelo.caja(n, Vector3(t.x * 0.62, t.y * 0.5, t.z * 0.75), Vector3(0, t.y * 0.65, 0), gris)
				Modelo.caja(n, Vector3(t.x * 0.3, t.y * 0.16, 0.1), Vector3(0, t.y * 0.75, -t.z * 0.38), rojo)
				for x in [-0.16, 0.16]:
					Modelo.caja(n, Vector3(0.14, 0.14, t.z * 0.9), Vector3(x * t.x, t.y * 0.55, -t.z * 0.7), oscuro)
			"tanque":
				Modelo.poner(n, Modelo.torno([[-t.z * 0.5, 0.1, 0.1], [-t.z * 0.46, t.y * 0.48, t.x * 0.48], [t.z * 0.46, t.y * 0.48, t.x * 0.48], [t.z * 0.5, 0.1, 0.1]], 10), Vector3(0, t.y * 0.5, 0), rojo, Vector3(90, 0, 0))
				for z in [-0.28, 0.28]:
					Modelo.poner(n, Modelo.torno([[-0.1, t.y * 0.51, t.x * 0.51], [0.1, t.y * 0.51, t.x * 0.51]], 10), Vector3(0, t.y * 0.5, z * t.z), aviso, Vector3(90, 0, 0))
			"motor":
				Modelo.caja(n, t, Vector3(0, t.y * 0.5, 0), oscuro)
				for k in 5:
					Modelo.caja(n, Vector3(t.x * 1.04, t.y * 0.07, t.z * 1.04), Vector3(0, t.y * (0.14 + 0.18 * k), 0), Color(1.0, 0.45, 0.12) if k % 2 else gris)
			"generador": # columna con anillos brillantes
				Modelo.caja(n, Vector3(t.x, t.y * 0.2, t.z), Vector3(0, t.y * 0.1, 0), oscuro)
				Modelo.poner(n, Modelo.torno([[t.y * 0.2, t.x * 0.34, t.z * 0.34], [t.y * 0.92, t.x * 0.34, t.z * 0.34], [t.y, t.x * 0.2, t.z * 0.2]], 10), Vector3.ZERO, gris)
				for k in 3:
					Modelo.poner(n, Modelo.torno([[0.0, t.x * 0.43, t.z * 0.43], [t.y * 0.07, t.x * 0.43, t.z * 0.43]], 10), Vector3(0, t.y * (0.32 + 0.2 * k), 0), Color(0.35, 1.0, 0.45))
			"prensa":
				for x in [-0.42, 0.42]:
					Modelo.caja(n, Vector3(t.x * 0.16, t.y, t.z * 0.8), Vector3(x * t.x, t.y * 0.5, 0), aviso)
				Modelo.caja(n, Vector3(t.x, t.y * 0.22, t.z), Vector3(0, t.y * 0.88, 0), gris)
				Modelo.caja(n, Vector3(t.x * 0.6, t.y * 0.3, t.z * 0.7), Vector3(0, t.y * 0.62, 0), rojo)
				Modelo.caja(n, Vector3(t.x, t.y * 0.24, t.z), Vector3(0, t.y * 0.12, 0), oscuro)
				Modelo.caja(n, Vector3(t.x * 0.4, t.y * 0.14, t.z * 0.5), Vector3(0, t.y * 0.31, 0), Color(0.6, 0.65, 0.72))
			"turbina": # al costado de una nave
				Modelo.poner(n, Modelo.torno([[-t.z * 0.5, t.y * 0.36, t.x * 0.36], [-t.z * 0.4, t.y * 0.48, t.x * 0.48], [t.z * 0.3, t.y * 0.48, t.x * 0.48], [t.z * 0.5, t.y * 0.3, t.x * 0.3]], 10), Vector3(0, t.y * 0.5, 0), gris, Vector3(90, 0, 0))
				Modelo.poner(n, Modelo.torno([[t.z * 0.42, t.y * 0.3, t.x * 0.3], [t.z * 0.52, t.y * 0.24, t.x * 0.24]], 10), Vector3(0, t.y * 0.5, 0), Color(1.0, 0.5, 0.15), Vector3(90, 0, 0))
				for z in [-0.2, 0.1]:
					Modelo.poner(n, Modelo.torno([[-0.05, t.y * 0.5, t.x * 0.5], [0.05, t.y * 0.5, t.x * 0.5]], 10), Vector3(0, t.y * 0.5, z * t.z), rojo, Vector3(90, 0, 0))
			"nucleo": # bola de energía entre dos aros
				Modelo.poner(n, Modelo.torno([[0.0, t.x * 0.1, t.z * 0.1], [t.y * 0.25, t.x * 0.36, t.z * 0.36], [t.y * 0.5, t.x * 0.44, t.z * 0.44], [t.y * 0.75, t.x * 0.36, t.z * 0.36], [t.y, t.x * 0.1, t.z * 0.1]], 9), Vector3.ZERO, Color(1.0, 0.45, 0.85))
				for y in [0.3, 0.7]:
					Modelo.poner(n, Modelo.torno([[t.y * (y - 0.05), t.x * 0.5, t.z * 0.5], [t.y * (y + 0.05), t.x * 0.5, t.z * 0.5]], 10), Vector3.ZERO, oscuro)
			"caja": # caja sorpresa gigante
				Modelo.caja(n, Vector3(t.x, t.y * 0.42, t.z), Vector3(0, t.y * 0.21, 0), Color(0.55, 0.25, 0.75))
				for k in 4:
					var g := k * PI / 2
					Modelo.caja(n, Vector3(t.x * 0.5, t.y * 0.26, 0.12), Vector3(sin(g), 0, cos(g)) * t.x * 0.5 + Vector3(0, t.y * 0.21, 0), Color(1.0, 0.82, 0.25), Vector3(0, rad_to_deg(g), 45))
				for y in [0.0, 0.42]:
					Modelo.caja(n, Vector3(t.x * 1.06, t.y * 0.04, t.z * 1.06), Vector3(0, t.y * y, 0), Color(0.95, 0.25, 0.3))
				for k in 5: # resorte
					Modelo.poner(n, Modelo.torno([[0.0, t.x * 0.2, t.z * 0.2], [t.y * 0.035, t.x * 0.2, t.z * 0.2]], 9), Vector3(0, t.y * (0.45 + 0.055 * k), 0), Color(0.75, 0.78, 0.82), Vector3(8 if k % 2 else -8, 0, 0))
				Modelo.poner(n, Modelo.torno([[t.y * 0.72, t.x * 0.1, t.z * 0.1], [t.y * 0.78, t.x * 0.28, t.z * 0.28], [t.y * 0.88, t.x * 0.3, t.z * 0.3], [t.y * 0.98, t.x * 0.14, t.z * 0.14]], 10), Vector3.ZERO, Color(0.97, 0.95, 0.92))
				for s in [-1.0, 1.0]:
					Modelo.poner(n, Modelo.torno([[-t.x * 0.1, 0.05, 0.05], [0.0, t.x * 0.13, t.x * 0.13], [t.x * 0.1, 0.05, 0.05]], 7), Vector3(t.x * 0.3 * s, t.y * 0.9, 0), Color(0.3, 0.8, 0.4))
					Modelo.caja(n, Vector3(t.x * 0.07, t.y * 0.04, 0.08), Vector3(t.x * 0.1 * s, t.y * 0.88, -t.z * 0.29), oscuro)
				Modelo.poner(n, Modelo.torno([[-t.x * 0.06, 0.03, 0.03], [0.0, t.x * 0.07, t.x * 0.07], [t.x * 0.06, 0.03, 0.03]], 7), Vector3(0, t.y * 0.85, -t.z * 0.31), rojo)
				Modelo.caja(n, Vector3(t.x * 0.3, t.y * 0.03, 0.08), Vector3(0, t.y * 0.79, -t.z * 0.28), rojo)
			"incubadora": # cápsula con un huevo adentro
				Modelo.poner(n, Modelo.torno([[0.0, t.x * 0.5, t.z * 0.5], [t.y * 0.2, t.x * 0.5, t.z * 0.5], [t.y * 0.21, t.x * 0.4, t.z * 0.4]], 10), Vector3.ZERO, oscuro)
				Modelo.poner(n, Modelo.torno([[t.y * 0.2, t.x * 0.16, t.z * 0.16], [t.y * 0.36, t.x * 0.3, t.z * 0.3], [t.y * 0.6, t.x * 0.22, t.z * 0.22], [t.y * 0.74, t.x * 0.04, t.z * 0.04]], 9), Vector3.ZERO, Color(0.95, 0.9, 0.72))
				for k in 5:
					Modelo.caja(n, Vector3(t.x * 0.1, t.y * 0.09, 0.05), Vector3((k - 2) * t.x * 0.09, t.y * (0.36 + 0.07 * (k % 3)), -t.z * 0.27), Color(0.45, 0.6, 0.35))
				for k in 6:
					Modelo.caja(n, Vector3(t.x * 0.06, t.y * 0.66, t.z * 0.06), Vector3(cos(k * PI / 3) * t.x * 0.43, t.y * 0.52, sin(k * PI / 3) * t.z * 0.43), Color(0.5, 0.9, 1.0))
				Modelo.poner(n, Modelo.torno([[t.y * 0.84, t.x * 0.5, t.z * 0.5], [t.y, t.x * 0.3, t.z * 0.3]], 10), Vector3.ZERO, aviso)
			_: # tanque de veneno
				Modelo.poner(n, Modelo.torno([[0.0, t.x * 0.5, t.z * 0.5], [t.y * 0.16, t.x * 0.5, t.z * 0.5], [t.y * 0.17, t.x * 0.42, t.z * 0.42]], 12), Vector3.ZERO, oscuro)
				Modelo.poner(n, Modelo.torno([[t.y * 0.17, t.x * 0.42, t.z * 0.42], [t.y * 0.85, t.x * 0.42, t.z * 0.42]], 12), Vector3.ZERO, Color(0.45, 1.0, 0.25))
				Modelo.poner(n, Modelo.torno([[t.y * 0.85, t.x * 0.5, t.z * 0.5], [t.y, t.x * 0.4, t.z * 0.4]], 12), Vector3.ZERO, gris)
				for k in 4:
					Modelo.caja(n, Vector3(t.x * 0.1, t.y * 0.75, t.z * 0.1), Vector3(cos(k * PI / 2 + 0.78) * t.x * 0.44, t.y * 0.5, sin(k * PI / 2 + 0.78) * t.z * 0.44), gris)
		_mallas[clave] = Rompibles._fundir(n)
	var m := MeshInstance3D.new()
	m.mesh = _mallas[clave]
	m.material_override = Util.material_unido()
	return m
