extends SceneTree
# Cuenta las órdenes de dibujo de una vista general. Tope acordado: 60.
const TOPE := 60

func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.jugador.set_process(false)
	m.jugador.camara.global_position = Vector3(25, 9, 25)
	m.jugador.camara.look_at(Vector3.UP)
	for p in m.peleadores:
		p.proteccion = 0.0
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	var n := root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	print("Órdenes de dibujo 3D: %d (tope %d)" % [n, TOPE])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--foto="):
			root.get_texture().get_image().save_png(a.trim_prefix("--foto="))
	quit(0 if n > 0 and n <= TOPE else 1)
