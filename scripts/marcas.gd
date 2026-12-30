class_name Marcas
extends MultiMeshInstance3D
# Círculos rojos en el piso: avisan dónde va a pegar un ataque. Se llenan hasta que cae.
const MAX := 24
var _lista: Array[Dictionary] = []

func _ready() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = _disco()
	multimesh.instance_count = MAX * 2
	custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 300, 800))
	material_override = Rompibles._material_charco()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

static func _disco() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 20:
		var a := Vector3(cos(TAU * k / 20.0), 0, sin(TAU * k / 20.0))
		var b := Vector3(cos(TAU * (k + 1) / 20.0), 0, sin(TAU * (k + 1) / 20.0))
		for v in [a, b, b * 0.86, a, b * 0.86, a * 0.86]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()

func poner(pos: Vector3, radio: float, seg: float) -> void:
	if _lista.size() < MAX:
		_lista.append({"pos": pos, "radio": radio, "t": 0.0, "seg": maxf(0.05, seg)})
	show()

# De qué círculo hay que salir, si está adentro de alguno.
func adentro(p: Vector3) -> Dictionary:
	for m in _lista:
		if absf(p.y - m.pos.y) < 2.0 and Vector2(p.x - m.pos.x, p.z - m.pos.z).length() < m.radio + 0.4:
			return m
	return {}

func limpiar() -> void:
	_lista.clear()

func _process(delta: float) -> void:
	if not visible:
		return
	for m in _lista.duplicate():
		m.t += delta
		if m.t >= m.seg:
			_lista.erase(m)
	for i in MAX:
		var t := Rompibles.NADA
		var u := Rompibles.NADA
		if i < _lista.size():
			var m := _lista[i]
			t = Transform3D(Basis.from_scale(Vector3(m.radio, 1, m.radio)), m.pos + Vector3.UP * 0.09)
			var r: float = m.radio * m.t / m.seg
			u = Transform3D(Basis.from_scale(Vector3(r, 1, r)), m.pos + Vector3.UP * 0.1)
			multimesh.set_instance_color(i * 2, Color(1.0, 0.15, 0.1))
			multimesh.set_instance_color(i * 2 + 1, Color(1.0, 0.6, 0.15))
		multimesh.set_instance_transform(i * 2, t)
		multimesh.set_instance_transform(i * 2 + 1, u)
	visible = not _lista.is_empty()
