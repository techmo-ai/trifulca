extends SceneTree
# En un monitor que no va a 60, la cámara y el cuerpo avanzan parejos. godot --headless --fixed-fps 75 --path . -s tests/suave.gd
var fallas := 0

func _initialize() -> void:
	var m: Partida = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.cantidad_bots = 0
	m.risas = 0.0
	m.elegir_mapa(Mapa.ROBOT)
	m.jugar()
	m.hud.cerrar_panel()
	m.jugador.set_physics_process(false)
	m.robot().set_physics_process(false)
	m.objetos._t_caja = 9999.0
	var yo := m.peleadores[0]
	var camara := m.jugador.camara
	for caso in ["a pie", "volando", "en auto"]:
		if yo.auto:
			yo.auto.bajar(yo)
		yo.paracaidas = false
		if caso == "a pie":
			yo.global_position = Vector3(24, 0.1, 70)
		elif caso == "volando":
			m.dar_mochila(yo)
			yo.auto.global_position = Vector3(24, 58, 80)
		else:
			m.autos[0].global_position = Vector3(24, 0.3, 80)
			m.autos[0].rumbo = 0.0
			m.autos[0].subir(yo)
		yo.giro = 0.0
		yo.mover = Vector2(0, 1)
		for i in 60:
			await process_frame
		var cuerpo: Node3D = yo.auto._chasis if caso == "en auto" else yo._cuerpo
		var antes := camara.global_position
		var junto := cuerpo.get_global_transform_interpolated().origin - antes
		var paso := 0.0
		var peor := 1.0 # lo que avanza un cuadro contra el anterior
		var tiembla := 0.0
		for i in 60:
			await process_frame
			var a := antes.distance_to(camara.global_position)
			if paso > 0.0:
				peor = minf(peor, minf(a, paso) / maxf(a, paso))
			paso = a
			antes = camara.global_position
			var d := cuerpo.get_global_transform_interpolated().origin - antes
			tiembla = maxf(tiembla, d.distance_to(junto))
			junto = d
		var bien := paso > 0.05 and peor > 0.85 and tiembla < 0.03
		fallas += int(not bien)
		print("%s %s: %.2f m por cuadro, el más desparejo al %d%%, y el cuerpo tiembla %.3f m" % ["OK    " if bien else "FALLA ", caso, paso, peor * 100, tiembla])
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)
