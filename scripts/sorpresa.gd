class_name Sorpresa
extends Node3D
# Rondas sorpresa: cada tanto cambia una regla para todos. Y la lluvia de animales, que puede caer en cualquier ronda.
# El servidor decide qué toca y dónde cae cada animal; las demás PCs lo repiten ("sorpresa" y "cae" de Campana.ver).
enum C { NADA, LUNA, PINAS, BAZUCAS, CABEZONES, APURADOS, UN_TOQUE, LLUVIA }
const DATOS := [["", ""],
	["GRAVEDAD DE LA LUNA", "Todos saltan altísimo"],
	["A LAS PIÑAS", "Hoy no hay armas de fuego"],
	["BAZUCAS PARA TODOS", "Con misiles sin límite"],
	["CABEZONES", "Es muy fácil pegar en la cabeza"],
	["APURADOS", "Todos corren como locos"],
	["UN TOQUE Y AFUERA", "El primer golpe derriba"],
	["LLUVIA DE ANIMALES", "¡Miren para arriba!"]]
const CADA := 3 # una de cada tres rondas
const CAIDA := 1.5 # segundos que tarda en caer un animal
const QUEDA := 4.2 # y cuándo se va
const DURA_LLUVIA := 14.0
const MAX := 26
var partida: Partida
var cual := C.NADA
var rondas := 0
var falta := 0.0 # para la lluvia de una ronda común
var llueve := 0.0
var _anterior := C.NADA
var _t := 0.0
var _caen: Array[Dictionary] = [] # vaca, pos, giro, t
var _dibujo := {} # vaca o no -> MultiMeshInstance3D

func _ready() -> void:
	for vaca in [true, false]:
		var n := MultiMeshInstance3D.new()
		n.multimesh = MultiMesh.new()
		n.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		n.material_override = Util.material_unido()
		n.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 300, 800))
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.hide()
		add_child(n)
		_dibujo[vaca] = n

func puede() -> bool:
	return not partida.campana.activa and not partida.prueba.activa and not partida.mapa.gigante

# Al arrancar una ronda. "sigue": viene de terminar otra, así que puede tocar una sorpresa.
func empezar(sigue: bool) -> void:
	falta = randf_range(60.0, 200.0) if randf() < 0.6 else 9999.0
	llueve = 0.0
	var toca := C.NADA
	if sigue and puede() and partida.sorpresas > 0:
		rondas += 1
		if partida.sorpresas == 2 or rondas % CADA == CADA - 1:
			while toca == C.NADA or toca == _anterior:
				toca = randi_range(1, C.size() - 1) as C
			_anterior = toca
	poner(toca)

func poner(c: int) -> void:
	if c != cual or c != C.NADA:
		partida.campana.emitir("sorpresa", [c])

func ver(c: int) -> void: # en todas las PCs
	cual = clampi(c, 0, C.size() - 1) as C
	_caen.clear()
	if cual:
		partida.hud.aviso("RONDA SORPRESA: %s\n%s" % DATOS[cual], 6.0)
		partida.sonidos.propio("triunfo")

func gravedad() -> float:
	return 0.34 if cual == C.LUNA else 1.0

func velocidad() -> float:
	return 1.45 if cual == C.APURADOS else 1.0

# Con qué aparece cada uno.
func armar(p: Peleador) -> void:
	if cual == C.PINAS:
		p.slots[2] = -1
		p.slot = 1
	elif cual == C.BAZUCAS:
		p.slots[3] = Armas.BAZOOCA
		p.slot = 3

func deja_agarrar(arma: int) -> bool:
	return cual != C.PINAS or Armas.LISTA[arma].melee

func sin_limite(arma: int) -> bool:
	return cual == C.BAZUCAS and arma == Armas.BAZOOCA

# --- Lluvia de animales ---

func _physics_process(delta: float) -> void:
	if partida.red.es_cliente() or partida.terminada or not puede() or (partida.hud.panel_abierto() and not partida.red.en_linea()):
		return
	falta -= delta
	if falta <= 0.0 and cual == C.NADA:
		falta = 9999.0
		if partida.sorpresas > 0:
			llueve = DURA_LLUVIA
			partida.avisar("¡LLUEVEN VACAS Y GALLINAS! Salgan de los círculos", 4.0)
	llueve -= delta
	if llueve <= 0.0 and cual != C.LLUVIA:
		return
	_t -= delta
	if _t <= 0.0:
		_t = 0.32 if llueve > 0.0 else 0.75
		var gente := partida.peleadores.filter(func(p): return p.vivo())
		if gente:
			var o: Peleador = gente.pick_random()
			tirar(randf() < 0.5, o.global_position + Vector3(randf_range(-8, 8), 0, 0.0 if partida.mapa.costado else randf_range(-8, 8)))

func tirar(vaca: bool, cerca: Vector3) -> void:
	var q := PhysicsRayQueryParameters3D.create(cerca + Vector3.UP * 34.0, cerca + Vector3.DOWN * 40.0, 1) # si hay techo, cae en el techo
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if r and r.normal.y > 0.6 and _caen.size() < MAX:
		partida.campana.emitir("cae", [vaca, r.position, randf_range(-PI, PI)])

func caer(vaca: bool, pos: Vector3, giro: float) -> void: # en todas las PCs
	_caen.append({"vaca": vaca, "pos": pos, "giro": giro, "t": 0.0, "golpeo": false})
	if vaca:
		partida.campana.marcas.poner(pos, 2.0, CAIDA)

func _golpear(m: Dictionary) -> void:
	partida.sonidos.en("muu" if m.vaca else "gallina", m.pos + Vector3.UP)
	if m.vaca:
		partida.sonidos.en("resorte", m.pos)
		partida.jugador.sacudir(m.pos, 0.5, 14.0)
	if not partida.red.dedicado:
		for k in 6:
			partida.efectos._nube(m.pos + Vector3.UP * 0.4, Vector3(randf_range(-3, 3), randf_range(1, 3), randf_range(-3, 3)), 0.6 if m.vaca else 0.25, 0.6, Color(0.75, 0.7, 0.62) if m.vaca else Color(1, 1, 0.95))
	if partida.red.es_cliente():
		return
	var radio := 2.0 if m.vaca else 0.9
	for p in partida.peleadores:
		var d := p.global_position - (m.pos as Vector3)
		if not p.vivo() or absf(d.y) > 2.2 or Vector2(d.x, d.z).length() > radio:
			continue
		if p.adentro():
			p.auto.danar(40 if m.vaca else 3, null)
		elif p.danar(55 if m.vaca else 8, Vector3.ZERO, null, "aplastado") and p.vivo() and m.vaca:
			p.derribar(Vector3(d.x, 0, d.z).normalized() * 6.0 + Vector3.UP * 7.0)

func _process(delta: float) -> void:
	for p in partida.peleadores:
		p.cabezon(2.5 if cual == C.CABEZONES else 1.0)
	if _caen.is_empty() and not _dibujo[true].visible and not _dibujo[false].visible:
		return
	for m in _caen.duplicate():
		m.t += delta
		if m.t >= CAIDA and not m.golpeo:
			m.golpeo = true
			_golpear(m)
		if m.t > QUEDA:
			_caen.erase(m)
			if not partida.red.dedicado:
				for k in 3:
					partida.efectos.humo(_donde(m).origin + Vector3.UP * 0.5)
	for vaca: bool in _dibujo:
		var n: MultiMeshInstance3D = _dibujo[vaca]
		var suyos := _caen.filter(func(x): return x.vaca == vaca)
		n.visible = not suyos.is_empty()
		if not n.visible:
			continue
		if n.multimesh.mesh == null:
			n.multimesh.mesh = malla(vaca)
			n.multimesh.instance_count = MAX
		for i in MAX:
			n.multimesh.set_instance_transform(i, _donde(suyos[i]) if i < suyos.size() else Rompibles.NADA)

# Cae girando, se aplasta, rebota y: la vaca queda mareada, la gallina sale corriendo.
static func _donde(m: Dictionary) -> Transform3D:
	var t: float = m.t - CAIDA
	var pos: Vector3 = m.pos
	if t < 0.0:
		var k: float = m.t / CAIDA
		return Transform3D(Basis(Vector3.UP, m.giro + k * 9.0) * Basis(Vector3.RIGHT, (1.0 - k) * TAU * (2.0 if m.vaca else 3.0)), pos + Vector3.UP * 34.0 * (1.0 - k * k))
	var aplasta := 1.0 - 0.6 * exp(-t * 7.0) * cos(t * 22.0)
	var salta := 1.3 * absf(sin(t * 5.0)) * exp(-t * 2.2)
	if not m.vaca:
		var frente := Vector3(sin(m.giro), 0, cos(m.giro)) * -1.0
		var paso := maxf(0.0, t - 0.5)
		return Transform3D(Basis(Vector3.UP, m.giro + 0.3 * sin(t * 19.0)).scaled(Vector3(1.4, 1.4 * aplasta, 1.4)), pos + frente * paso * 2.6 + Vector3.UP * (salta * 0.6 + 0.14 * absf(sin(t * 16.0))))
	return Transform3D(Basis(Vector3.UP, m.giro + 9.0 + 0.25 * sin(t * 6.0)) * Basis(Vector3.FORWARD, 0.16 * sin(t * 8.0)) * Basis.from_scale(Vector3(1.0 / sqrt(aplasta), aplasta, 1.0 / sqrt(aplasta))), pos + Vector3.UP * salta)

static func malla(vaca: bool) -> Mesh:
	var n := Node3D.new()
	if vaca:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.append_from(Animal.malla(Auto.Clase.VACA), 0, Transform3D())
		var patas: Array = Animal.DATOS[Auto.Clase.VACA].patas
		for i in 4: # tiesas y abiertas
			var s := -1.0 if i % 2 else 1.0
			var a := -1.0 if i < 2 else 1.0
			st.append_from(Animal.malla(-Auto.Clase.VACA), 0, Transform3D(Basis(Vector3.RIGHT, -0.35 * a) * Basis(Vector3.BACK, 0.25 * s), Vector3(patas[0] * s, patas[2], patas[1] * a)))
		return st.commit()
	var blanco := Color(0.97, 0.95, 0.9)
	var rojo := Color(0.88, 0.18, 0.15)
	var naranja := Color(0.98, 0.62, 0.15)
	Modelo.poner(n, Modelo.torno([[-0.3, 0.05, 0.05], [-0.16, 0.17, 0.17], [0.08, 0.2, 0.19], [0.24, 0.08, 0.08]], 8), Vector3(0, 0.36, 0), blanco, Vector3(-78, 0, 0))
	Modelo.caja(n, Vector3(0.16, 0.24, 0.16), Vector3(0, 0.6, -0.2), blanco)
	Modelo.caja(n, Vector3(0.05, 0.1, 0.15), Vector3(0, 0.76, -0.2), rojo)
	Modelo.caja(n, Vector3(0.05, 0.08, 0.04), Vector3(0, 0.52, -0.3), rojo)
	Modelo.caja(n, Vector3(0.07, 0.05, 0.1), Vector3(0, 0.62, -0.32), naranja)
	Modelo.caja(n, Vector3(0.14, 0.26, 0.05), Vector3(0, 0.56, 0.27), blanco.darkened(0.15), Vector3(-25, 0, 0))
	for s in [-1.0, 1.0]:
		Modelo.caja(n, Vector3(0.02, 0.05, 0.05), Vector3(0.085 * s, 0.66, -0.22), Color(0.1, 0.1, 0.1))
		Modelo.caja(n, Vector3(0.05, 0.16, 0.28), Vector3(0.2 * s, 0.4, 0.0), blanco.darkened(0.1), Vector3(0, 0, 14 * s))
		Modelo.caja(n, Vector3(0.035, 0.2, 0.035), Vector3(0.08 * s, 0.12, 0), naranja)
		Modelo.caja(n, Vector3(0.09, 0.03, 0.15), Vector3(0.08 * s, 0.015, -0.04), naranja)
	return Rompibles._fundir(n)
