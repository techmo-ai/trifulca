class_name Bocas
extends Node3D
# Por dónde salen los enemigos: un aro rojo con antorchas en el piso y una flecha arriba. Lo ven todos, también en línea.
const MAX := 3
var _todas: Array[MeshInstance3D] = []
var _t := 0.0
var avisa := {} # posición -> cuánto falta para que salgan

func _ready() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(Marcas._disco(), 0, Transform3D(Basis.from_scale(Vector3(1.7, 1, 1.7)), Vector3.UP * 0.07))
	var palo := BoxMesh.new()
	palo.size = Vector3(0.12, 1.1, 0.12)
	for k in 4:
		var g := TAU * (k + 0.5) / 4.0
		st.append_from(palo, 0, Transform3D(Basis(), Vector3(cos(g) * 1.6, 0.55, sin(g) * 1.6)))
	var punta := CylinderMesh.new()
	punta.top_radius = 0.42
	punta.bottom_radius = 0.0
	punta.height = 0.7
	punta.radial_segments = 4
	punta.rings = 1
	st.append_from(punta, 0, Transform3D(Basis(), Vector3.UP * 3.0))
	var malla := st.commit()
	for i in MAX:
		var m := MeshInstance3D.new()
		m.mesh = malla
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = Color(0.9, 0.2, 0.15)
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 70.0
		m.hide()
		add_child(m)
		_todas.append(m)

func poner(lista: Array) -> void:
	for i in MAX:
		_todas[i].visible = i < lista.size()
		if i < lista.size():
			_todas[i].position = lista[i]
	if lista.is_empty():
		avisa.clear()

func avisar(pos: Vector3, seg: float) -> void:
	avisa[pos] = seg

func _process(delta: float) -> void:
	_t += delta
	for q in avisa.keys():
		avisa[q] -= delta
		if avisa[q] <= 0.0:
			avisa.erase(q)
	for m in _todas:
		if m.visible:
			var pronto := avisa.has(m.position)
			m.rotation.y = _t * (3.0 if pronto else 0.7)
			(m.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.75, 0.2) if pronto and fmod(_t, 0.3) < 0.15 else Color(0.9, 0.2, 0.15)
