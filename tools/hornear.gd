extends SceneTree
# Calcula de antemano los caminos de los bots en todos los mapas, para que el juego publicado no lo haga al empezar.
# godot --headless --fixed-fps 60 --path . -s tools/hornear.gd        (escribe caminos/; con -- --probar, en user://)
func _initialize() -> void:
	var probar := "--probar" in OS.get_cmdline_user_args()
	var de := "prueba" if probar else Rutas.version()
	if de == "":
		print("version.txt tiene que decir el número de la versión que se publica")
		quit(1)
		return
	if not probar:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://caminos"))
	var m: Partida = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.pausar_bots(true)
	var fallas := 0
	var todos := range(Mapa.LISTA.size()) + [Mapa.ROBOT] + range(Campana.DESDE, Campana.DESDE + Campana.MISIONES.size())
	for k in todos:
		var ruta := "user://caminos_prueba.bin" if probar else Rutas.archivo(k)
		m.poner_mapa(k)
		for i in 6000:
			if m.rutas.lista:
				break
			await physics_frame
		m.rutas.guardar(ruta, de)
		# Lo guardado tiene que dar los mismos caminos
		var copia := Rutas.new()
		copia.armar(m.mapa, [])
		var empezo := Time.get_ticks_usec()
		var bien := m.rutas.lista and copia.cargar(ruta, de) and not copia.cargar(ruta, "otra") and copia.puntos() == m.rutas.puntos() and (copia._mar == null) == (m.rutas._mar == null)
		var tardo := (Time.get_ticks_usec() - empezo) / 1000.0
		var ap := m.mapa.apariciones
		for i in range(1, ap.size()):
			var a := _largo(m.rutas.camino(ap[0], ap[i]))
			bien = bien and absf(a - _largo(copia.camino(ap[0], ap[i]))) < 0.1 + a * 0.05
			if m.rutas._mar:
				bien = bien and m.rutas.camino_mar(ap[0], ap[i]) == copia.camino_mar(ap[0], ap[i])
		copia.free()
		fallas += int(not bien)
		print("%s mapa %d: %d puntos, %d KB, se lee en %.0f ms" % ["OK    " if bien else "FALLA ", k, m.rutas.puntos(), FileAccess.get_file_as_bytes(ruta).size() / 1024, tardo])
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)

func _largo(c: PackedVector3Array) -> float:
	var l := 0.0
	for i in range(1, c.size()):
		l += c[i - 1].distance_to(c[i])
	return l
