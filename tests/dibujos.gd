extends SceneTree
# Cuenta las órdenes de dibujo de una vista general. Tope acordado: 60.
const TOPE := 60

func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.jugador.set_process(false)
	m.hud.cerrar_panel()
	m.calidad = 2 # que la automática no cambie nada en el medio
	var n := 0
	for k in range(Mapa.LISTA.size()) + [Mapa.ROBOT] + range(Campana.DESDE, Campana.DESDE + Campana.MISIONES.size()):
		m.poner_mapa(k)
		m.poner_sombras(false)
		m.reiniciar()
		var v: Vector3 = m.mapa.vista
		m.jugador.camara.global_position = m.mapa.centro + Vector3(v.x * 0.7, v.y, v.x * 0.7)
		m.jugador.camara.look_at(m.mapa.centro + Vector3.UP * v.z)
		for i in 4:
			await process_frame
		for p in m.peleadores:
			p.proteccion = 0.0
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var este := root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		m.poner_sombras(true)
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var sombra := root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME) - este
		n = maxi(n, este)
		print("Órdenes de dibujo 3D en %s: %d (tope %d), más %d de sombras" % [m.mapa.get_script().resource_path.get_file(), este, TOPE, sombra])
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--foto="):
				root.get_texture().get_image().save_png(a.trim_prefix("--foto=") + "%d.png" % k)
	quit(0 if n > 0 and n <= TOPE else 1)
