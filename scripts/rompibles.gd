class_name Rompibles
extends Node3D
# Todo lo que se rompe, cae, aplasta, explota o quema. Decide el servidor; los clientes reciben los cambios.
# Un MultiMesh por tipo: cien cajas cuestan una sola orden de dibujo.
const T := Pieza.T
const GRIETAS := 60
const PEDAZOS := 90
const ZONAS := 36
const ALEJARSE := 4.0 # no reaparece nada con alguien a esta distancia
enum Z { FUEGO, ACIDO }
var partida: Partida
var piezas: Array[Pieza] = []
var zonas: Array[Dictionary] = [] # pos, radio, tipo, t, autor
var rotas := 0 # lo usan las pruebas
var _mm: Array[MultiMesh] = []
var _cola: Array[Dictionary] = [] # explosiones en cadena, con un instante entre una y otra
var _seg := 0.0
var _tic := 0
var _dano := 0.0
var _llama := 0.0
var _grietas: MultiMesh
var _de_quien := PackedInt32Array()
var _g := 0
var _pedazos: MultiMesh
var _vuelan: Array[Dictionary] = []
var _p := 0
var _charcos: MultiMesh
static var _mallas := {}

func _ready() -> void:
	var raya := Node3D.new()
	for k in 5:
		Util.caja(raya, Vector3(0.035, 0.012, 0.3 + 0.09 * (k % 3)), Vector3(sin(k * 1.256) * 0.14, 0, cos(k * 1.256) * 0.14), Color(0.07, 0.06, 0.06)).rotation.y = k * 1.256 + 0.25 * (k % 2)
	_grietas = _multi(_fundir(raya), GRIETAS, Util.material(Color(0.07, 0.06, 0.06), true), false)
	_de_quien.resize(GRIETAS)
	_de_quien.fill(-1)
	var trozo := BoxMesh.new()
	trozo.size = Vector3(0.3, 0.1, 0.2)
	_pedazos = _multi(trozo, PEDAZOS, Util.material_unido(), true)
	for i in PEDAZOS:
		_vuelan.append({"t": 9.0})
	_charcos = _multi(Modelo.torno([[0.0, 1.0, 1.0], [0.03, 0.94, 0.94]], 12), ZONAS, _material_charco(), true)

static func _material_charco() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _multi(malla: Mesh, n: int, material: Material, colores: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colores
	mm.mesh = malla
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, NADA)
		if colores:
			mm.set_instance_color(i, Color.WHITE)
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = mm
	nodo.material_override = material
	nodo.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 200, 400))
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)
	return mm

const NADA := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)

static func _fundir(n: Node3D) -> Mesh:
	var partes: Array[MeshInstance3D] = []
	partes.assign(n.get_children())
	Util.unir(n, partes)
	var malla: Mesh = (n.get_child(n.get_child_count() - 1) as MeshInstance3D).mesh
	n.free()
	return malla

# Mallas de 1 metro: cada pieza las estira a su tamaño.
static func _malla(tipo: int) -> Mesh:
	if _mallas.has(tipo):
		return _mallas[tipo]
	var n := Node3D.new()
	var c: Color = Pieza.DATOS[tipo].color
	match tipo:
		T.CAJA:
			Util.caja(n, Vector3.ONE * 0.94, Vector3.ZERO, c)
			for s in [-1, 1]:
				for e in [-1, 1]:
					Util.caja(n, Vector3(0.13, 1, 0.13), Vector3(0.435 * s, 0, 0.435 * e), c.darkened(0.3))
					Util.caja(n, Vector3(1, 0.13, 0.13), Vector3(0, 0.435 * s, 0.435 * e), c.darkened(0.25))
					Util.caja(n, Vector3(0.13, 0.13, 1), Vector3(0.435 * s, 0.435 * e, 0), c.darkened(0.25))
				Util.caja(n, Vector3(0.11, 1.1, 0.02), Vector3(0, 0, 0.475 * s), c.darkened(0.2)).rotation.z = 0.78
				Util.caja(n, Vector3(0.02, 1.1, 0.11), Vector3(0.475 * s, 0, 0), c.darkened(0.2)).rotation.x = 0.78
		T.TABIQUE:
			for k in 6:
				Util.caja(n, Vector3(1, 0.155, 0.8), Vector3(0, -0.417 + k / 6.0, 0), c.darkened(0.12 * (k % 3)))
			for s in [-0.42, 0.42]:
				Util.caja(n, Vector3(0.07, 1, 1), Vector3(s, 0, 0), c.darkened(0.35))
		T.LADRILLO:
			Util.caja(n, Vector3(1, 1, 0.9), Vector3.ZERO, Color(0.45, 0.4, 0.38))
			for f in 6:
				for k in 4:
					var x := -0.375 + k * 0.25 + (0.0 if f % 2 else 0.06)
					Util.caja(n, Vector3(0.22, 0.145, 1), Vector3(minf(x, 0.39), -0.417 + f / 6.0, 0), c.darkened(0.08 * ((f * 3 + k) % 4)))
		T.PESADO:
			Util.caja(n, Vector3(0.96, 0.96, 0.96), Vector3.ZERO, Color(0.78, 0.3, 0.16))
			for k in 6:
				Util.caja(n, Vector3(0.06, 0.86, 1), Vector3(-0.4 + k * 0.16, 0, 0), Color(0.62, 0.22, 0.12))
			for s in [-1, 1]:
				for e in [-1, 1]:
					Util.caja(n, Vector3(1, 0.07, 0.07), Vector3(0, 0.465 * s, 0.465 * e), Color(0.32, 0.3, 0.32))
					Util.caja(n, Vector3(0.05, 1, 0.07), Vector3(0.475 * s, 0, 0.465 * e), Color(0.32, 0.3, 0.32))
		T.VIDRIO:
			Util.caja(n, Vector3.ONE, Vector3.ZERO, c)
		T.CABLE:
			Util.caja(n, Vector3(0.5, 1, 0.5), Vector3.ZERO, Color(1.0, 0.36, 0.08))
		T.ESTANTE:
			for x in [-0.48, 0.0, 0.48]:
				for z in [-0.44, 0.44]:
					Util.caja(n, Vector3(0.025, 1, 0.1), Vector3(x, 0, z), Color(0.2, 0.35, 0.6))
			for y in [-0.42, -0.1, 0.22, 0.48]:
				Util.caja(n, Vector3(1, 0.035, 1), Vector3(0, y, 0), c)
			for k in 12:
				var y: float = [-0.29, 0.03, 0.34][k % 3]
				Util.caja(n, Vector3(0.12 + 0.02 * (k % 4), 0.19 - 0.02 * (k % 2), 0.7), Vector3(-0.42 + 0.076 * k, y, 0), [Color(0.62, 0.46, 0.27), Color(0.5, 0.56, 0.6), Color(0.68, 0.3, 0.2)][(k * 5) % 3])
		_: # barriles, baldes y tanques: cilindros con aros
			var aro := c.darkened(0.35)
			var cil: Array = [[-0.5, 0.46, 0.46], [0.5, 0.46, 0.46]]
			if tipo in [T.BALDE]:
				cil = [[-0.5, 0.34, 0.34], [0.5, 0.48, 0.48]]
			_torno(n, cil, c)
			for y in ([-0.47, -0.16, 0.16, 0.47] if tipo != T.BALDE else [0.46]):
				_torno(n, [[y - 0.03, 0.5, 0.5], [y + 0.03, 0.5, 0.5]], aro)
			if tipo == T.BARRIL:
				_torno(n, [[-0.1, 0.475, 0.475], [0.1, 0.475, 0.475]], Color(1.0, 0.82, 0.2))
			elif tipo == T.TANQUE:
				_torno(n, [[-0.12, 0.475, 0.475], [0.12, 0.475, 0.475]], Color(0.12, 0.13, 0.12))
			elif tipo == T.FUEGO:
				_torno(n, [[0.44, 0.4, 0.4], [0.52, 0.36, 0.36]], Color(1.0, 0.5, 0.1))
			elif tipo == T.BALDE:
				_torno(n, [[0.4, 0.42, 0.42], [0.505, 0.42, 0.42]], Color(0.2, 0.21, 0.23))
	_mallas[tipo] = _fundir(n)
	return _mallas[tipo]

static func _torno(n: Node3D, perfil: Array, color: Color) -> void:
	var m := MeshInstance3D.new()
	m.mesh = Modelo.torno(perfil, 9)
	m.material_override = Util.material(color)
	n.add_child(m)

static func _vidrio() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.6, 0.85, 1.0, 0.3)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

# --- Armar y reponer ---

# lista: {tipo, pos (centro), tam, cable} en el mismo orden en todas las PCs: el número es el id.
func armar(lista: Array[Dictionary]) -> void:
	for p in piezas:
		p.free()
	piezas.clear()
	for mm in _mm:
		if mm:
			for h in get_children():
				if h is MultiMeshInstance3D and h.multimesh == mm:
					h.free()
	_mm.clear()
	_mm.resize(T.size())
	var cuantas := PackedInt32Array()
	cuantas.resize(T.size())
	for d in lista:
		var p := Pieza.new()
		p.id = piezas.size()
		p.tipo = d.tipo
		p.tam = d.tam
		p.origen = d.pos
		p.cable = d.get("cable", -1)
		p.sync_to_physics = false
		p.collision_layer = 1
		p.collision_mask = 1
		p.forma = CollisionShape3D.new()
		p.forma.shape = BoxShape3D.new()
		p.forma.shape.size = p.tam
		p.add_child(p.forma)
		p.position = d.pos
		p.lugar = cuantas[p.tipo]
		cuantas[p.tipo] += 1
		add_child(p)
		piezas.append(p)
	for t in T.size():
		if cuantas[t]:
			_mm[t] = _multi(_malla(t), cuantas[t], _vidrio() if t == T.VIDRIO else Util.material_unido(), true)
			(get_child(get_child_count() - 1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if t in [T.VIDRIO, T.CABLE] else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	reiniciar()

func reiniciar() -> void:
	_cola.clear()
	zonas.clear()
	for p in piezas:
		_reponer(p)
	for i in PEDAZOS:
		_vuelan[i].t = 9.0
		_pedazos.set_instance_transform(i, NADA)
	_ver_zonas()

func _reponer(p: Pieza) -> void:
	p.vida = p.dato("vida")
	p.roto = false
	p.caido = 0
	p.t_caida = 0.0
	p.vel = Vector3.ZERO
	p.despierta = false
	p.autor = null
	p.vaiven = Vector2.ZERO
	p.vel_vaiven = Vector2.ZERO
	p.rotation = Vector3.ZERO
	p.vuelve = 0.0
	p.global_position = p.origen
	p.vista = p.origen
	p.forma.shape.size = p.tam
	p.forma.position = Vector3.ZERO
	p.forma.disabled = false
	_borrar_grietas(p.id)
	_dibujar(p)

func _dibujar(p: Pieza) -> void:
	var t := NADA
	if not p.roto:
		t = Transform3D(p.basis * Basis.from_scale(p.tam), p.vista)
		if p.caido:
			var g := minf(1.0, p.t_caida / 0.7)
			var pie := p.origen + Vector3(0, -p.tam.y * 0.5, p.tam.z * 0.5 * p.caido)
			t = Transform3D(Basis.IDENTITY, pie) * Transform3D(Basis(Vector3.RIGHT, g * g * PI * 0.5 * p.caido), Vector3.ZERO) * Transform3D(Basis.from_scale(p.tam), p.origen - pie)
	_mm[p.tipo].set_instance_transform(p.lugar, t)
	var gasto := clampf(p.vida / float(p.dato("vida")), 0.0, 1.0)
	_mm[p.tipo].set_instance_color(p.lugar, Color.WHITE.darkened(0.45 * (1.0 - gasto)))

# --- Daño: solo el servidor o la partida local ---

func golpear(p: Pieza, dano: float, tipo: String, donde: Vector3, normal: Vector3, dir: Vector3, autor: Peleador) -> void:
	if partida.red.es_cliente() or p.roto or p.caido:
		return
	if autor:
		p.autor = autor
	if p.dato("mueve") and tipo in ["melee", "patada", "auto", "explosion"] and p.cable < 0 and (tipo != "melee" or p.tipo in [T.BALDE, T.PESADO]):
		var liviano := p.tipo == T.BALDE
		var fuerza := 13.0 if liviano else (3.0 if p.tipo == T.PESADO else 4.0)
		if tipo == "explosion":
			fuerza *= 2.0
		empujar(p, Vector3(dir.x, 0.0, dir.z).normalized() * fuerza + Vector3.UP * (4.0 if liviano or tipo == "explosion" else 0.0))
	if p.cable >= 0 and tipo != "melee" or p.tipo == T.CABLE:
		_empujon(p, dir * (0.0035 * dano if tipo == "bala" else 0.012 * dano))
	var real := dano * float(p.dato(tipo))
	if real <= 0.0:
		if tipo != "explosion":
			partida.sonar("metal" if p.tipo != T.LADRILLO else "golpe", donde)
		return
	p.vida -= real
	if p.vida <= 0.0:
		romper(p, dir)
		return
	if tipo != "explosion":
		partida.sonar(p.dato("sonido") if p.tipo != T.LADRILLO else "golpe", donde)
	ver_grieta(p.id, donde, normal, p.vida)
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.grieta.rpc(p.id, donde, normal, p.vida)

func empujar(p: Pieza, vel: Vector3) -> void:
	p.vel += vel
	p.despierta = true

# --- Cargas colgadas: se hamacan como un péndulo. Todas las PCs calculan lo mismo a partir del mismo empujón ---

func _empujon(p: Pieza, fuerza: Vector3) -> void:
	if p.tipo == T.CABLE:
		for o in piezas:
			if o.cable == p.id:
				p = o
				break
	if p.cable < 0:
		return
	var v := Vector2(fuerza.x, fuerza.z).limit_length(0.9)
	balancear(p.id, v)
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.balanceo.rpc(p.id, v)

func balancear(id: int, v: Vector2) -> void:
	if id >= 0 and id < piezas.size() and piezas[id].cable >= 0:
		piezas[id].vel_vaiven = (piezas[id].vel_vaiven + v).limit_length(1.3)

func _hamacar(p: Pieza, delta: float) -> void:
	var cable := piezas[p.cable]
	var techo := cable.origen + Vector3.UP * cable.tam.y * 0.5
	var largo := techo.y - p.origen.y
	# El que está parado encima la inclina con su peso
	var peso := Vector2.ZERO
	for o in partida.peleadores:
		var d := o.global_position - p.global_position
		if o.vivo() and absf(d.y - p.tam.y * 0.5) < 0.4 and absf(d.x) < p.tam.x * 0.5 + 0.3 and absf(d.z) < p.tam.z * 0.5 + 0.3:
			peso += Vector2(d.x, d.z) * 0.12
			if not p.encima.has(o): # cayó arriba: la carga sigue para donde venía saltando
				p.encima.append(o)
				p.vel_vaiven = (p.vel_vaiven + Vector2(o.velocity.x, o.velocity.z) * 0.07 + Vector2(d.x, d.z) * 0.25).limit_length(1.3)
		elif d.y > 3.0 or Vector2(d.x, d.z).length() > 3.5 or d.y < 0.0:
			p.encima.erase(o)
	if peso == Vector2.ZERO and p.vel_vaiven.length() < 0.004 and p.vaiven.length() < 0.002:
		if p.vaiven != Vector2.ZERO: # se quedó quieta
			p.vaiven = Vector2.ZERO
			p.vel_vaiven = Vector2.ZERO
			_colocar_colgada(p, cable, techo, largo)
		return
	p.vel_vaiven += (peso - p.vaiven * 14.0 / largo) * delta
	p.vel_vaiven *= exp(-0.45 * delta)
	p.vaiven = (p.vaiven + p.vel_vaiven * delta).limit_length(0.5)
	_colocar_colgada(p, cable, techo, largo)

func _colocar_colgada(p: Pieza, cable: Pieza, techo: Vector3, largo: float) -> void:
	var b := Basis.from_euler(Vector3(-p.vaiven.y, 0, p.vaiven.x))
	p.basis = b
	p.global_position = techo + b * Vector3.DOWN * largo
	p.vista = p.global_position
	cable.basis = b
	cable.global_position = techo + b * Vector3.DOWN * cable.tam.y * 0.5
	cable.vista = cable.global_position
	_dibujar(p)
	_dibujar(cable)

func romper(p: Pieza, dir: Vector3) -> void:
	if p.roto or p.caido:
		return
	var lado := 0
	if p.tipo == T.ESTANTE:
		lado = 1 if dir.z >= 0.0 else -1
	ver_rotura(p.id, dir, lado)
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.rotura.rpc(p.id, dir, lado)
	p.vuelve = p.dato("vuelve")
	match p.tipo:
		T.BARRIL:
			_cola.append({"t": 0.12, "pos": p.global_position, "autor": p.autor})
		T.FUEGO:
			_poner_zona(p.global_position, 2.3, Z.FUEGO, p.autor)
		T.TANQUE:
			_poner_zona(p.global_position, 3.4, Z.ACIDO, p.autor)
	for o in piezas: # lo que estaba apoyado o colgado se cae
		if not o.roto and o.dato("mueve") and (o.cable == p.id or (o.cable < 0 and _apoyado(o, p))):
			o.cable = -1 if o.cable == p.id else o.cable
			o.autor = p.autor
			o.vel = Vector3(o.vel_vaiven.x, 0, o.vel_vaiven.y) * 3.0
			o.despierta = true

func _apoyado(arriba: Pieza, abajo: Pieza) -> bool:
	return arriba.global_position.y > abajo.global_position.y and arriba.caja().grow(0.12).intersects(abajo.caja())

func explotar(pos: Vector3, radio: float, dano: int, autor: Peleador) -> void:
	for p in piezas:
		if p.roto or p.caido:
			continue
		var d := p.distancia(pos)
		if d < radio:
			var dir := (p.global_position - pos).normalized()
			golpear(p, dano * (1.0 - d / radio), "explosion", p.global_position, Vector3.UP, dir, autor)

# Golpe de puño, bate o espada: la pieza más cercana que esté adelante.
func pegar(quien: Peleador, dir: Vector3, alcance: float, dano: int) -> void:
	partida.objetos.pegar(quien, dir, alcance, dano)
	var desde := quien.pecho()
	var mejor: Pieza = null
	var record := alcance * 0.75
	for p in piezas:
		if p.roto or p.caido:
			continue
		var c := p.caja()
		var cerca := desde.clamp(c.position - Vector3.UP * 0.3, c.end + Vector3.UP * 0.9)
		var d := cerca - desde
		if d.length() < record and (d.length() < 0.5 or dir.dot(d.normalized()) > 0.4):
			record = d.length()
			mejor = p
	if mejor:
		var c := mejor.caja()
		var punto := desde.clamp(c.position, c.end)
		partida.golpe(punto, false)
		golpear(mejor, dano, "melee", punto, _normal(mejor, desde), dir, quien)

func _normal(p: Pieza, desde: Vector3) -> Vector3:
	var d := (desde - p.global_position) / p.tam
	var a := d.abs()
	if a.x > a.y and a.x > a.z:
		return Vector3(signf(d.x), 0, 0)
	return Vector3(0, 0, signf(d.z)) if a.z > a.y else Vector3(0, signf(d.y), 0)

# Cuerpo que choca con fuerza (patada, tackle o alguien que sale volando). El vidrio también se predice en el cliente.
func atravesar(quien: Peleador, dir: Vector3, solo_vidrio: bool) -> bool:
	var punto := quien.global_position + Vector3.UP * 0.9 + dir * 0.6
	for p in piezas:
		if p.roto or p.caido or p.distancia(punto) > 0.55:
			continue
		if p.tipo == T.VIDRIO:
			if partida.red.es_cliente():
				ver_rotura(p.id, dir, 0)
			else:
				p.autor = quien
				romper(p, dir)
		elif not solo_vidrio and not partida.red.es_cliente():
			partida.golpe(punto, true)
			golpear(p, 40, "patada", punto, -dir, dir, quien)
			return true
	return false

# Alguien cae encima: el vidrio se rompe y frena la caída.
func pisar(quien: Peleador, caida: float) -> bool:
	if caida < 1.9 or partida.red.es_cliente():
		return false
	for p in piezas:
		if not p.roto and p.tipo == T.VIDRIO and p.distancia(quien.global_position) < 0.35:
			p.autor = quien
			romper(p, Vector3.DOWN)
			return true
	return false

# El fuego que cae sobre fuego lo aviva en lugar de sumar otro.
func _poner_zona(pos: Vector3, radio: float, tipo: int, autor: Peleador, dura := 0.0, hondo := 15.0) -> void:
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pos, pos + Vector3.DOWN * hondo, 1))
	if r.is_empty():
		return
	if dura <= 0.0:
		dura = 8.0 if tipo == Z.FUEGO else 11.0
	for z in zonas:
		if z.tipo == tipo and z.radio >= radio and z.pos.distance_to(r.position) < z.radio * 0.6:
			z.t = maxf(z.t, dura)
			z.autor = autor
			return
	if zonas.size() >= ZONAS:
		zonas.pop_front()
	zonas.append({"pos": r.position, "radio": radio, "tipo": tipo, "t": dura, "autor": autor})
	_cambio_zonas()

func _cambio_zonas() -> void:
	_ver_zonas()
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.zonas.rpc(empaquetar_zonas())

# --- Simulación del servidor ---

func _physics_process(delta: float) -> void:
	for p in piezas:
		if p.cable >= 0 and not p.roto and not p.despierta and not piezas[p.cable].roto:
			_hamacar(p, delta)
		elif p.despierta and p.basis != Basis.IDENTITY: # se endereza mientras cae
			p.basis = Basis.IDENTITY if p.basis.is_equal_approx(Basis.IDENTITY) else p.basis.slerp(Basis.IDENTITY, minf(1.0, 6.0 * delta))
	if partida.red.es_cliente():
		return
	for c in _cola.duplicate():
		c.t -= delta
		if c.t <= 0.0:
			_cola.erase(c)
			partida.explotar(c.pos, 4.8, 85, c.autor)
			_poner_zona(c.pos, 1.6, Z.FUEGO, c.autor)
	var movidas := PackedFloat32Array()
	for p in piezas:
		if p.caido and p.t_caida < 0.7:
			_volcar(p, delta)
		if p.despierta and not p.roto:
			_mover(p, delta)
			movidas.append_array([p.id, p.global_position.x, p.global_position.y, p.global_position.z])
	_tic += 1
	if _tic % 3 == 0 and movidas and partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.mueven.rpc(movidas)
	_dano -= delta
	if _dano <= 0.0:
		_dano = 0.25
		_quemar()
	_seg -= delta
	if _seg <= 0.0:
		_seg = 1.0
		_reaparecer()

func _mover(p: Pieza, delta: float) -> void:
	p.vel.y -= 24.0 * delta
	var cae := p.vel.y
	_aplastar(p)
	var antes := p.global_position
	var c := p.move_and_collide(p.vel * delta)
	if c:
		var n := c.get_normal()
		if n.y > 0.6:
			var otra := c.get_collider() as Pieza
			if cae < -7.0:
				partida.golpe(p.global_position + Vector3.DOWN * p.tam.y * 0.5, p.tipo == T.PESADO)
				partida.sonar("derrumbe" if p.tipo == T.PESADO else p.dato("sonido"), p.global_position)
				if otra and (p.tipo == T.PESADO or otra.tipo == T.VIDRIO):
					otra.autor = p.autor
					romper(otra, Vector3.DOWN)
				if p.tipo in [T.BARRIL, T.FUEGO, T.CAJA] and cae < -11.0:
					romper(p, Vector3.DOWN)
					return
			elif otra and otra.tipo == T.VIDRIO and p.tipo == T.PESADO:
				romper(otra, Vector3.DOWN)
			p.vel.y = 0.0
			p.vel = p.vel.move_toward(Vector3.ZERO, (9.0 if p.tipo == T.BALDE else 14.0) * delta)
			# Sigue deslizando por el piso
			var resto := Vector3(p.vel.x, 0, p.vel.z) * delta
			if resto.length() > 0.001:
				p.move_and_collide(resto + Vector3.UP * 0.001)
			if p.vel.length() < 0.15:
				_dormir(p)
		elif n.y < -0.6:
			p.vel.y = minf(p.vel.y, 0.0)
		else:
			p.vel = p.vel.bounce(n) * 0.25
			p.vel.y = cae
	if p.global_position.y < -12.0:
		ver_rotura(p.id, Vector3.ZERO, 0)
		if partida.red.modo == Red.Modo.SERVIDOR:
			partida.red.rotura.rpc(p.id, Vector3.ZERO, 0)
		p.vuelve = p.dato("vuelve")
	elif antes.distance_to(p.global_position) > 0.02: # lo que estaba apoyado encima se cae con ella
		for o in piezas:
			if o != p and not o.roto and not o.despierta and o.dato("mueve") and o.cable < 0 and _apoyado(o, p):
				o.despierta = true
	p.vista = p.global_position
	_dibujar(p)

func _dormir(p: Pieza) -> void:
	p.despierta = false
	p.basis = Basis.IDENTITY
	p.vel = Vector3.ZERO
	p.vuelve = p.dato("vuelve") if p.global_position.distance_to(p.origen) > 0.6 else 0.0
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.quieta.rpc(p.id, p.global_position)

func _aplastar(p: Pieza) -> void:
	var rapido := p.vel.length()
	if rapido < 5.0:
		return
	var c := p.caja().grow(0.25)
	if p.vel.y < 0.0:
		c.position.y += p.vel.y / 60.0
		c.size.y -= p.vel.y / 60.0
	for o in partida.peleadores:
		if not o.vivo() or o.adentro() or not c.intersects(AABB(o.global_position + Vector3(-0.3, 0, -0.3), Vector3(0.6, o.alto(), 0.6))):
			continue
		var pesa := p.tipo == T.PESADO
		if pesa and p.vel.y < -4.0:
			o.danar(999, Vector3.ZERO, p.autor, "aplastado")
			continue
		if o == p.autor and p.vel.y > -4.0: # no se pega con lo que él mismo empujó
			continue
		if o.estado in [Peleador.E.CAIDO, Peleador.E.GOLPEADO]:
			continue
		var h := Vector3(p.vel.x, 0, p.vel.z).normalized()
		if o.danar(40 if pesa else (15 if p.tipo == T.BALDE else 25), h * 5.0, p.autor, "melee") and o.vivo():
			partida.golpe(o.pecho(), true)
			o.derribar(h * 6.0 + Vector3.UP * 3.0)
	if p.tipo == T.PESADO and p.vel.y < -4.0:
		for a in partida.autos:
			if a.cerrado and a.sano() and c.has_point(a.global_position + Vector3.UP * 0.9):
				a.danar(999, p.autor)

# La estantería gira sobre su base y aplasta todo lo que agarra al llegar al piso.
func _volcar(p: Pieza, delta: float) -> void:
	var antes := p.t_caida
	p.t_caida += delta
	if antes < 0.45 and p.t_caida >= 0.45:
		_acostar(p)
		var c := _caja_caida(p)
		for o in partida.peleadores:
			if o.vivo() and not o.adentro() and c.has_point(o.pecho()):
				o.danar(999, Vector3.ZERO, p.autor, "aplastado")
		for q in piezas:
			if q != p and not q.roto and not q.caido and c.intersects(q.caja()):
				q.autor = p.autor
				if q.tipo == T.ESTANTE: # efecto dominó
					romper(q, Vector3(0, 0, p.caido))
				else:
					golpear(q, 80, "explosion", q.global_position, Vector3.UP, Vector3(0, 0, p.caido), p.autor)

func _caja_caida(p: Pieza) -> AABB:
	var base := p.origen.y - p.tam.y * 0.5
	var z := p.origen.z + p.tam.z * 0.5 * p.caido
	return AABB(Vector3(p.origen.x - p.tam.x * 0.5, base, z if p.caido > 0 else z - p.tam.y), Vector3(p.tam.x, p.tam.z, p.tam.y))

func _quemar() -> void:
	var vencida := false
	for z in zonas.duplicate():
		z.t -= 0.25
		if z.t <= 0.0:
			zonas.erase(z)
			vencida = true
			continue
		for o in partida.peleadores:
			var d := o.global_position - z.pos as Vector3
			if o.vivo() and not o.adentro() and absf(d.y) < 1.2 and Vector2(d.x, d.z).length() < z.radio:
				if z.tipo == Z.FUEGO:
					o.prender(z.autor)
					o.danar(3, Vector3.ZERO, z.autor, "fuego")
				else:
					o.danar(9, Vector3.ZERO, z.autor, "acido")
		if z.tipo == Z.FUEGO: # el fuego hace explotar los barriles
			for p in piezas:
				if not p.roto and p.tipo in [T.BARRIL, T.CAJA, T.FUEGO] and p.distancia(z.pos) < z.radio:
					golpear(p, 5, "bala", p.global_position + Vector3.UP * p.tam.y * 0.5, Vector3.UP, Vector3.UP, z.autor)
	if vencida:
		_cambio_zonas()
	if partida.campana.en_cine:
		return
	for p in piezas: # los tachos con fuego queman a quien los toca
		if p.tipo == T.FUEGO and not p.roto:
			for o in partida.peleadores:
				if o.vivo() and not o.adentro() and p.distancia(o.pecho()) < 0.55:
					o.prender(null)
					o.danar(3, Vector3.ZERO, null, "fuego")
	for o in partida.peleadores:
		if o.vivo() and not o.adentro() and o.estado != Peleador.E.MONTADO:
			var m := partida.mapa.peligro_en(o.global_position + Vector3.UP * 0.3)
			if m == "agua":
				o.proteccion = 0.0
				o.danar(999, Vector3.ZERO, o.culpable(), "acido")
			elif m:
				o.proteccion = 0.0
				o.danar(13, Vector3.ZERO, o.culpable(), m)

func _reaparecer() -> void:
	for p in piezas:
		if p.vuelve <= 0.0 or p.despierta:
			continue
		p.vuelve -= 1.0
		if p.vuelve > 0.0:
			continue
		var libre := true
		for o in partida.peleadores:
			if o.vivo() and (o.global_position.distance_to(p.origen) < ALEJARSE + p.tam.length() * 0.5 or o.global_position.distance_to(p.global_position) < 2.5):
				libre = false
		if not libre:
			p.vuelve = 3.0
			continue
		volver(p.id)
		if partida.red.modo == Red.Modo.SERVIDOR:
			partida.red.vuelve.rpc(p.id)

func volver(id: int) -> void:
	var p := piezas[id]
	_reponer(p)
	if p.tipo == T.PESADO:
		p.cable = partida.mapa.piezas[id].get("cable", -1)
		if p.cable >= 0 and piezas[p.cable].roto:
			_reponer(piezas[p.cable])
			if partida.red.modo == Red.Modo.SERVIDOR:
				partida.red.vuelve.rpc(p.cable)

# --- Red ---

func empaquetar() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	for p in piezas:
		if p.roto or p.caido or p.global_position.distance_to(p.origen) > 0.02 or p.vida < p.dato("vida"):
			f.append_array([p.id, float(p.roto), p.caido, p.global_position.x, p.global_position.y, p.global_position.z, p.vida])
	return f

func desempaquetar(f: PackedFloat32Array) -> void:
	reiniciar()
	for i in range(0, f.size() - 6, 7):
		var id := int(f[i])
		if id < 0 or id >= piezas.size():
			continue
		var p := piezas[id]
		p.vida = f[i + 6]
		p.global_position = Vector3(f[i + 3], f[i + 4], f[i + 5])
		p.vista = p.global_position
		if p.cable >= 0 and p.global_position.y < p.origen.y - 1.0:
			p.cable = -1
		if p.cable >= 0 or p.tipo == T.CABLE: # colgada: arranca quieta
			p.global_position = p.origen
			p.vista = p.origen
		if f[i + 1] > 0.5:
			p.roto = true
			p.forma.disabled = true
		elif f[i + 2] != 0.0:
			p.caido = int(f[i + 2])
			p.t_caida = 0.7
			_acostar(p)
		_dibujar(p)

func empaquetar_zonas() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	for z in zonas:
		f.append_array([z.pos.x, z.pos.y, z.pos.z, z.radio, z.tipo])
	return f

func desempaquetar_zonas(f: PackedFloat32Array) -> void:
	zonas.clear()
	for i in range(0, mini(f.size() - 4, ZONAS * 5), 5):
		zonas.append({"pos": Vector3(f[i], f[i + 1], f[i + 2]), "radio": f[i + 3], "tipo": int(f[i + 4]), "t": 1.0, "autor": null})
	_ver_zonas()

func mover_a(id: int, pos: Vector3, ya: bool) -> void:
	if id < 0 or id >= piezas.size():
		return
	var p := piezas[id]
	p.global_position = pos
	if p.cable >= 0 and not ya and pos.y < p.origen.y - 0.3: # se cortó el cable
		p.cable = -1
	p.despierta = not ya
	if ya:
		p.basis = Basis.IDENTITY

# --- Lo que se ve y suena, igual en todas las PCs ---

func ver_rotura(id: int, dir: Vector3, lado: int) -> void:
	if id < 0 or id >= piezas.size() or piezas[id].roto or piezas[id].caido:
		return
	var p := piezas[id]
	rotas += 1
	_borrar_grietas(id)
	partida.sonidos.en(p.dato("sonido"), p.global_position)
	if lado:
		p.caido = lado
		p.t_caida = 0.0
		p.forma.set_deferred("disabled", true) # mientras cae no empuja a nadie: aplasta
	else:
		p.roto = true
		p.despierta = false
		p.forma.set_deferred("disabled", true)
		p.forma.disabled = true
	_dibujar(p)
	var color: Color = p.dato("color")
	var n := clampi(roundi(p.tam.x * p.tam.y * p.tam.z * 3.0) + 5, 6, 18)
	for k in n:
		var pos := p.vista + p.tam * Vector3(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5), randf_range(-0.5, 0.5))
		var vel := dir * randf_range(1.0, 6.0) + Vector3(randf_range(-2.5, 2.5), randf_range(1.0, 5.0), randf_range(-2.5, 2.5))
		_vuelan[_p] = {"t": 0.0, "pos": pos, "vel": vel, "piso": p.vista.y - p.tam.y * 0.5, "giro": randf() * TAU, "tam": randf_range(0.6, 1.8)}
		_pedazos.set_instance_color(_p, color.lightened(randf() * 0.25).darkened(randf() * 0.25))
		_p = (_p + 1) % PEDAZOS
	for k in 3:
		partida.efectos.polvo(p.vista + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6)))

func _acostar(p: Pieza) -> void:
	var c := _caja_caida(p)
	p.forma.shape.size = c.size
	p.forma.position = c.get_center() - p.origen
	p.forma.disabled = false

func ver_grieta(id: int, donde: Vector3, normal: Vector3, vida: float) -> void:
	if id < 0 or id >= piezas.size() or piezas[id].roto or normal.length() < 0.5:
		return
	piezas[id].vida = vida
	_dibujar(piezas[id])
	normal = normal.normalized()
	var lado := normal.cross(Vector3.RIGHT if absf(normal.x) < 0.9 else Vector3.UP).normalized()
	var b := Basis(lado, normal, lado.cross(normal)).rotated(normal, randf() * TAU)
	_grietas.set_instance_transform(_g, Transform3D(b * Basis.from_scale(Vector3.ONE * randf_range(0.7, 1.3)), donde + normal * 0.015))
	_de_quien[_g] = id
	_g = (_g + 1) % GRIETAS

func _borrar_grietas(id: int) -> void:
	for i in GRIETAS:
		if _de_quien[i] == id:
			_de_quien[i] = -1
			_grietas.set_instance_transform(i, NADA)

func _ver_zonas() -> void:
	for i in ZONAS:
		if i >= zonas.size():
			_charcos.set_instance_transform(i, NADA)
			continue
		var z := zonas[i]
		_charcos.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(z.radio, 1, z.radio)), z.pos + Vector3.UP * (0.01 + 0.002 * i)))
		_charcos.set_instance_color(i, Color(0.8, 0.3, 0.07) if z.tipo == Z.FUEGO else Color(0.45, 0.95, 0.15))

func _process(delta: float) -> void:
	for i in PEDAZOS:
		var d := _vuelan[i]
		if d.t > 1.6:
			continue
		d.t += delta
		d.vel.y -= 18.0 * delta
		d.pos += d.vel * delta
		if d.pos.y < d.piso + 0.05:
			d.pos.y = d.piso + 0.05
			d.vel = Vector3(d.vel.x * 0.4, 0, d.vel.z * 0.4)
		var tam: float = d.tam * (1.0 - smoothstep(1.2, 1.6, d.t))
		_pedazos.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(d.giro + d.t * 5.0, d.giro, 0)) * Basis.from_scale(Vector3.ONE * maxf(tam, 0.001)), d.pos))
	var cliente := partida.red.es_cliente()
	for p in piezas:
		if p.caido and p.t_caida < 0.7:
			if cliente:
				if p.t_caida < 0.45 and p.t_caida + delta >= 0.45:
					_acostar(p)
				p.t_caida += delta
			_dibujar(p)
		elif cliente and not p.roto and p.vista != p.global_position:
			p.vista = p.vista.lerp(p.global_position, 1.0 - exp(-22.0 * delta))
			if p.vista.distance_to(p.global_position) < 0.005:
				p.vista = p.global_position
			_dibujar(p)
	_llama -= delta
	if _llama > 0.0:
		return
	_llama = 0.09
	var ojo := partida.jugador.camara.global_position
	for z in zonas:
		if z.pos.distance_to(ojo) < 40.0:
			var g := randf() * TAU
			var r: float = sqrt(randf()) * z.radio * 0.9
			var pos: Vector3 = z.pos + Vector3(cos(g) * r, 0.15, sin(g) * r)
			if z.tipo == Z.FUEGO:
				if zonas.size() < 12 or randf() < 12.0 / zonas.size():
					partida.efectos.llama(pos + Vector3.UP * 0.15, randf_range(0.7, 1.1))
			elif randf() < 0.4:
				partida.efectos.burbuja(pos)
	for p in piezas:
		if p.tipo == T.FUEGO and not p.roto and randf() < 0.4 and p.vista.distance_to(ojo) < 30.0:
			partida.efectos.llama(p.vista + Vector3.UP * p.tam.y * 0.55, 0.4)
