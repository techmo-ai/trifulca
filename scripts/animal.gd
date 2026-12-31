class_name Animal
extends Bici
# Vacas y chanchos de la Granja. Pasean solos, se asustan con los tiros y los golpes, y se los puede montar.
# Asustados se llevan por delante al que esté en el camino. La vaca patea al que la golpea de atrás.
const DATOS := {
	Clase.VACA: {"nombre": "vaca", "voz": "muu", "veloz": 13.0, "masa": 0.8, "tam": Vector3(0.95, 1.5, 2.3), "lomo": 1.52, "patas": [0.3, 0.72, 0.8], "tope": 26, "lanza": 17.0},
	Clase.CHANCHO: {"nombre": "chancho", "voz": "oinc", "veloz": 17.0, "masa": 0.4, "tam": Vector3(0.72, 0.95, 1.5), "lomo": 0.96, "patas": [0.2, 0.42, 0.42], "tope": 14, "lanza": 10.0},
}
const CORCOVO := 8.0 # segundos que el chancho aguanta a alguien arriba
static var _mallas := {}
var d: Dictionary
var _patas: MultiMesh
var _susto := 0.0
var _piensa := 0.0
var _hacia := 0.0
var _pasea := 0.0
var _t_embiste := 9.0
var _t_voz := 0.0
var _montado := 0.0

func _armar() -> void:
	var que := clase
	super()
	clase = que
	d = DATOS[clase]
	nombre = d.nombre
	HOMBROS = -1
	masa = d.masa
	collision_layer = 4 # macizo: se le puede saltar al lomo y le pegan las balas
	asientos = [[Vector3(0, d.lomo + 0.1, 0.55), 0.0, "silla"]] if clase == Clase.VACA else []
	ruedas = []
	vida_rueda = []
	veloz_bici = d.veloz
	fuerza_bici = 15.0
	manos = Vector3(0.2, d.lomo + 0.12, -0.5)
	camara = [2.4, 6.4]
	_forma.shape.size = d.tam
	_forma.position.y = d.tam.y * 0.5 + 0.02
	_chasis.free()
	_chasis = MeshInstance3D.new()
	_chasis.name = "Chasis"
	_chasis.mesh = malla(clase)
	_chasis.material_override = Util.material_unido()
	_chasis.visibility_range_end = 90.0
	add_child(_chasis)
	_patas = MultiMesh.new()
	_patas.transform_format = MultiMesh.TRANSFORM_3D
	_patas.mesh = malla(-clase)
	_patas.instance_count = 4
	var m := MultiMeshInstance3D.new()
	m.multimesh = _patas
	m.material_override = Util.material_unido()
	m.visibility_range_end = 60.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(-Vector3.ONE * 1.5, Vector3.ONE * 3.0)
	_chasis.add_child(m)
	_sombra.scale = Vector3(1.5, 1, 1.2) if clase == Clase.VACA else Vector3(1.1, 1, 0.8)
	_t_voz = randf_range(2.0, 14.0)

# El cuerpo, o con el número en negativo una pata.
static func malla(cual: int) -> Mesh:
	if _mallas.has(cual):
		return _mallas[cual]
	var n := Node3D.new()
	var blanco := Color(0.95, 0.93, 0.88)
	var negro := Color(0.16, 0.14, 0.15)
	var rosa := Color(0.95, 0.62, 0.62)
	match cual:
		Clase.VACA:
			Modelo.poner(n, Modelo.torno([[-1.0, 0.3, 0.3], [-0.85, 0.45, 0.42], [0.2, 0.47, 0.46], [0.8, 0.42, 0.4], [0.98, 0.24, 0.26]], 8), Vector3(0, 1.08, 0), blanco, Vector3(-90, 0, 0))
			for m in [[Vector3(0.36, 1.28, -0.3), Vector3(0.3, 0.42, 0.6)], [Vector3(-0.34, 1.2, 0.35), Vector3(0.34, 0.5, 0.62)], [Vector3(0.36, 1.05, 0.62), Vector3(0.26, 0.34, 0.34)], [Vector3(-0.1, 1.46, -0.5), Vector3(0.5, 0.14, 0.4)]]:
				Modelo.caja(n, m[1], m[0], negro)
			Modelo.poner(n, Modelo.torno([[0.0, 0.22, 0.2], [0.5, 0.19, 0.18]], 7), Vector3(0, 1.15, -0.8), blanco, Vector3(-55, 0, 0))
			Modelo.caja(n, Vector3(0.36, 0.38, 0.46), Vector3(0, 1.52, -1.28), negro)
			Modelo.caja(n, Vector3(0.14, 0.39, 0.47), Vector3(0, 1.52, -1.285), blanco)
			Modelo.caja(n, Vector3(0.32, 0.24, 0.2), Vector3(0, 1.41, -1.56), rosa)
			for s in [-1.0, 1.0]:
				Modelo.caja(n, Vector3(0.05, 0.06, 0.02), Vector3(0.08 * s, 1.43, -1.665), negro)
				Modelo.caja(n, Vector3(0.03, 0.1, 0.1), Vector3(0.18 * s, 1.6, -1.38), Color.WHITE)
				Modelo.caja(n, Vector3(0.02, 0.06, 0.06), Vector3(0.2 * s, 1.59, -1.4), negro)
				Modelo.caja(n, Vector3(0.24, 0.05, 0.14), Vector3(0.28 * s, 1.62, -1.16), negro, Vector3(0, 0, -16 * s))
				Modelo.caja(n, Vector3(0.06, 0.2, 0.06), Vector3(0.14 * s, 1.78, -1.2), Color(0.86, 0.8, 0.62), Vector3(0, 0, -24 * s))
			Modelo.poner(n, Modelo.torno([[-0.1, 0.12, 0.12], [0.08, 0.2, 0.2]], 7), Vector3(0, 0.64, 0.5), rosa) # ubre
			Modelo.caja(n, Vector3(0.05, 0.7, 0.05), Vector3(0, 1.0, 1.04), blanco, Vector3(-10, 0, 0))
			Modelo.caja(n, Vector3(0.12, 0.2, 0.12), Vector3(0, 0.6, 1.1), negro)
			Modelo.caja(n, Vector3(0.14, 0.16, 0.1), Vector3(0, 1.2, -1.3), Color(0.92, 0.72, 0.2)) # cencerro
		Clase.CHANCHO:
			Modelo.poner(n, Modelo.torno([[-0.62, 0.2, 0.2], [-0.45, 0.33, 0.31], [0.25, 0.36, 0.34], [0.58, 0.24, 0.23]], 8), Vector3(0, 0.64, 0), rosa, Vector3(-90, 0, 0))
			Modelo.caja(n, Vector3(0.3, 0.02, 0.36), Vector3(0.04, 0.97, 0.1), Color(0.5, 0.34, 0.24)) # barro
			Modelo.caja(n, Vector3(0.42, 0.4, 0.36), Vector3(0, 0.76, -0.68), rosa)
			Modelo.poner(n, Modelo.torno([[0.0, 0.13, 0.11], [0.14, 0.12, 0.1]], 8), Vector3(0, 0.7, -0.84), rosa.darkened(0.12), Vector3(-90, 0, 0))
			for s in [-1.0, 1.0]:
				Modelo.caja(n, Vector3(0.04, 0.06, 0.02), Vector3(0.045 * s, 0.7, -0.985), negro)
				Modelo.caja(n, Vector3(0.07, 0.08, 0.02), Vector3(0.14 * s, 0.85, -0.865), negro)
				Modelo.caja(n, Vector3(0.16, 0.18, 0.04), Vector3(0.15 * s, 1.0, -0.66), rosa.darkened(0.15), Vector3(30, 0, -14 * s))
			for k in 3: # cola enrulada
				Modelo.caja(n, Vector3(0.05, 0.05, 0.1), Vector3(0.05 * sin(k * 2.0), 0.76 + 0.06 * k, 0.62 + 0.05 * k), rosa.darkened(0.1), Vector3(20 * k, 50 * k, 0))
		-Clase.VACA:
			Modelo.poner(n, Modelo.torno([[-0.68, 0.085, 0.085], [-0.4, 0.09, 0.09], [0.04, 0.14, 0.15]], 6), Vector3.ZERO, blanco)
			Modelo.poner(n, Modelo.torno([[-0.8, 0.12, 0.12], [-0.66, 0.095, 0.095]], 6), Vector3.ZERO, negro)
		_:
			Modelo.poner(n, Modelo.torno([[-0.32, 0.08, 0.08], [0.04, 0.12, 0.12]], 6), Vector3.ZERO, rosa)
			Modelo.poner(n, Modelo.torno([[-0.42, 0.09, 0.09], [-0.31, 0.08, 0.08]], 6), Vector3.ZERO, Color(0.45, 0.3, 0.28))
	_mallas[cual] = Rompibles._fundir(n)
	return _mallas[cual]

func cerca(p: Peleador) -> bool:
	return global_position.distance_to(p.global_position) < 2.7 and lugar_para(p) >= 0

func subir(p: Peleador) -> void:
	super(p)
	_susto = 0.0
	_montado = 0.0

func bajar(p: Peleador = null) -> void:
	super(p) # queda parado en el lomo
	var q := p if p else null
	for o in partida.peleadores:
		if o == q or (q == null and o.global_position.distance_to(global_position) < 0.3 and o.auto == null):
			o.global_position = global_position + Vector3.UP * (d.tam.y + 0.15)
			o._pico = o.global_position.y

func _andar(delta: float) -> void:
	_solo = 0.0 # nadie lo devuelve a su lugar: pasea
	_t_embiste += delta
	_susto -= delta
	_t_voz -= delta
	if _t_voz <= 0.0:
		_t_voz = randf_range(9.0, 24.0)
		partida.sonar(d.voz, global_position + Vector3.UP)
	if conductor:
		if _quiere_willy and _t_embiste > 1.1:
			_embestir()
		_quiere_willy = false
		if _t_embiste < 0.35:
			rapidez = maxf(rapidez, d.veloz * 1.25)
		_montado += delta
		super(delta)
		if clase == Clase.CHANCHO and _montado > CORCOVO and conductor:
			_corcovear()
		return
	_pasear(delta)
	_avanzar(delta, 12.0)
	_atropellar(delta, 6.0, 1.3)

func _pasear(delta: float) -> void:
	_piensa -= delta
	if _susto > 0.0:
		rapidez = move_toward(rapidez, d.veloz * 0.85, 26.0 * delta)
		if is_on_wall():
			_hacia = atan2(-get_wall_normal().x, -get_wall_normal().z) + randf_range(-0.9, 0.9)
	else:
		if _piensa <= 0.0:
			_piensa = randf_range(2.0, 6.0)
			_pasea = 1.5 if randf() < 0.55 else 0.0
			var casa := lugar - global_position
			_hacia = atan2(-casa.x, -casa.z) if Vector2(casa.x, casa.z).length() > 9.0 else randf_range(-PI, PI)
		rapidez = move_toward(rapidez, _pasea, 9.0 * delta)
		if _pasea > 0.0 and is_on_wall():
			_hacia = atan2(-get_wall_normal().x, -get_wall_normal().z) + randf_range(-0.7, 0.7)
	if absf(rapidez) > 0.3:
		rumbo = rotate_toward(rumbo, _hacia, (6.0 if _susto > 0.0 else 1.6) * delta)

func asustar(desde: Vector3) -> void:
	if partida.red.es_cliente() or conductor:
		return
	var v := global_position - desde
	if _susto <= 0.0:
		partida.sonar(d.voz, global_position + Vector3.UP)
		_t_voz = 6.0
	_susto = 3.5
	_hacia = atan2(-v.x, -v.z) + randf_range(-0.4, 0.4)

# Las balas no lo lastiman: lo espantan.
func danar(_cantidad: int, autor: Peleador) -> void:
	asustar(autor.global_position if autor else global_position + Vector3(randf() - 0.5, 0, randf() - 0.5))

func impulso(v: Vector3, donde: Vector3) -> void:
	super(v, donde)
	asustar(global_position - v)

# Una piña, una patada o un batazo.
func recibir(p: Peleador, hacia: Vector3, dano: int) -> void:
	var l := to_local(p.global_position)
	if clase == Clase.VACA and l.z > 0.7 and not conductor and p.poder == 0:
		partida.sonar(d.voz, global_position + Vector3.UP)
		partida.golpe(p.pecho(), true)
		if p.danar(12, Vector3.ZERO, null, "patada") and p.derribable():
			p.derribar(basis.z * 13.0 + Vector3.UP * 9.0)
		return
	partida.golpe(global_position + Vector3.UP * d.lomo * 0.7, false)
	impulso(hacia * minf(4.0 + dano * 0.25, 14.0) + Vector3.UP * minf(2.0 + dano * 0.12, 8.0), p.global_position)

func _embestir() -> void:
	_t_embiste = 0.0
	partida.sonar(d.voz, global_position + Vector3.UP)
	var boca := global_transform * Vector3(0, 0.9, -d.tam.z * 0.5 - 0.5)
	for o in partida.peleadores:
		if o != conductor and o.vivo() and o.auto != self and not o.adentro() and not conductor.aliado(o) and o.pecho().distance_to(boca) < 1.8 * maxf(1.0, o.escala * 0.7):
			if o.danar(d.tope, -basis.z * 5.0, conductor, "melee"):
				partida.golpe(o.pecho(), true)
				partida.acierto(conductor, false, not o.vivo(), o)
				if o.derribable():
					o.derribar(-basis.z * d.lanza + Vector3.UP * 9.0)
	partida.rompibles.pegar(conductor, -basis.z, d.tam.z * 0.5 + 1.0, 60)

# El chancho se cansa y lo tira al barro.
func _corcovear() -> void:
	var p := conductor
	partida.sonar(d.voz, global_position + Vector3.UP)
	vaciar()
	p.imponer(Peleador.E.CAIDO, basis.x * 4.0 + Vector3.UP * 9.0)
	asustar(p.global_position)

func postura() -> Dictionary:
	return {"alto": d.lomo + 0.12, "pie_plano": 0.6, "torso": Vector3(-10, 0, 0), "cabeza": Vector3(8, 0, 0),
		"pierna_i": Vector3(48, 0, -34), "rodilla_i": Vector3(-62, 0, 0), "pierna_d": Vector3(48, 0, 34), "rodilla_d": Vector3(-62, 0, 0),
		"brazo_i": Vector3(56, 0, -10), "codo_i": Vector3(20, 0, 0), "brazo_d": Vector3(56, 0, 10), "codo_d": Vector3(20, 0, 0)}

func dibujo() -> Transform3D:
	var k := clampf(absf(rapidez) / 7.0, 0.0, 1.0)
	var cabeceo := sin(fase * 1.6) * 0.09 * k - (0.3 * sin(PI * clampf(_t_embiste / 0.4, 0.0, 1.0)))
	return global_transform * Transform3D(Basis(Vector3.RIGHT, cabeceo), Vector3(0, 0.09 * absf(sin(fase * 1.6)) * k, 0))

func marcas() -> int:
	return clampi(roundi(_t_embiste * 20.0), 0, 40)

func poner_marcas(m: int) -> void:
	_t_embiste = m / 20.0

func _process(delta: float) -> void:
	super(delta)
	if not is_visible_in_tree():
		return
	var v := absf(rapidez)
	var abre := clampf(v * 0.16, 0.0, 0.75)
	var f := fase * (2.6 if v < 3.0 else 1.6)
	for i in 4:
		var s := -1.0 if i % 2 else 1.0
		var ade := -1.0 if i < 2 else 1.0
		var g := sin(f + (0.0 if (i == 0 or i == 3) == (v < 5.0) else PI)) if v < 5.0 else sin(f + (0.4 * s if ade < 0.0 else PI + 0.4 * s)) # camina en cruz, galopa de a dos
		_patas.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, g * abre), Vector3(d.patas[0] * s, d.patas[2], d.patas[1] * ade)))
