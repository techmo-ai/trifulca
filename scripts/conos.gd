class_name Conos
extends MultiMeshInstance3D
# Lo que ve cada guardia, dibujado en el piso, mientras dura el sigilo. Amarillo: tranquilo. Rojo: ya los vio.
const LARGO := 14.0
const LARGO_AGACHADO := 7.0
const ABRE := 0.58 # radianes para cada lado
var partida: Partida

func _ready() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var punta := func(k: int, r: float) -> Vector3:
		var g := lerpf(-ABRE, ABRE, k / 10.0)
		return Vector3(sin(g) * r, 0, -cos(g) * r)
	for k in 10:
		for v: Vector3 in [punta.call(k, 0.06), punta.call(k, 1.0), punta.call(k + 1, 1.0), punta.call(k, 0.06), punta.call(k + 1, 1.0), punta.call(k + 1, 0.06)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	multimesh.mesh = st.commit()
	multimesh.instance_count = Campana.TODOS
	custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 300, 800))
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

func _process(_delta: float) -> void:
	var c := partida.campana
	visible = c.activa and c.estado.sigilo and not c.en_cine
	if not visible:
		return
	var r := LARGO_AGACHADO if partida.local.agachado else LARGO
	for i in Campana.TODOS:
		var p := partida.peleadores[i]
		var t := Rompibles.NADA
		if p.vivo() and p.rol.get("modo", "") == "guardia" and not c.alertado(p):
			t = Transform3D(Basis(Vector3.UP, p.giro) * Basis.from_scale(Vector3(r, 1, r)), p.global_position + Vector3.UP * 0.07)
			multimesh.set_instance_color(i, Color(1.0, 0.85, 0.2, 0.3))
		multimesh.set_instance_transform(i, t)
