class_name Prueba
extends Node
# Prueba automática de rendimiento (F5): siempre la misma cámara y los mismos bots.
const PREPARACION := 3.0
var duracion := 60.0
var partida: Partida
var activa := false
var _t := 0.0
var _cuadros := PackedFloat32Array()
var _antes := 0

func iniciar() -> void:
	activa = true
	_t = 0.0
	_cuadros.clear()
	seed(12345)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	partida.reiniciar()
	partida.auto.global_position = Vector3(12, 0.3, 14)
	partida.auto.rumbo = 0.0
	partida.bot_local.set_physics_process(true)
	_antes = Time.get_ticks_usec()

func _process(delta: float) -> void:
	if not activa:
		return
	var ahora := Time.get_ticks_usec()
	var ms := (ahora - _antes) / 1000.0
	_antes = ahora
	_t += delta
	if _t > PREPARACION:
		_cuadros.append(ms)
	var ang := _t * 0.2
	var cam := partida.jugador.camara
	cam.fov = 72
	cam.global_position = Vector3(cos(ang) * 25, 9, sin(ang) * 25)
	cam.look_at(Vector3(0, 1, 0))
	partida.auto.acelerar = 0.6
	partida.auto.doblar = sin(_t * 0.7)
	partida.hud.aviso("PRUEBA DE RENDIMIENTO: %d s" % ceili(maxf(0, duracion + PREPARACION - _t)))
	if _t >= duracion + PREPARACION:
		_terminar()

func cancelar() -> void:
	activa = false
	partida.auto.acelerar = 0.0
	partida.auto.doblar = 0.0
	partida.pausar_bots(true)
	partida.reiniciar()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)

func _terminar() -> void:
	cancelar()
	var orden := _cuadros.duplicate()
	orden.sort()
	var suma := 0.0
	var tirones := 0
	for c in _cuadros:
		suma += c
		if c > 50.0:
			tirones += 1
	var peor := 0.0
	var n := maxi(1, orden.size() / 100)
	for i in n:
		peor += orden[orden.size() - 1 - i]
	var tam := DisplayServer.window_get_size()
	var texto := "RESULTADO\nFPS promedio: %.1f\nFPS en el peor 1%%: %.1f\nTirones (más de 50 ms): %d\nEscala 3D: %d%%\nVentana: %dx%d\nProcesador: %s\nGráfico: %s\nControlador: %s\nSistema: %s" % [
		1000.0 * _cuadros.size() / suma, 1000.0 * n / peor, tirones, roundi(partida.get_viewport().scaling_3d_scale * 100), tam.x, tam.y,
		OS.get_processor_name(), RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), OS.get_distribution_name() + " " + OS.get_version()]
	print(texto)
	var archivo := FileAccess.open("user://resultado.txt", FileAccess.WRITE)
	if archivo:
		archivo.store_string(texto)
	partida.hud.resultado(texto + "\n\nSácale una foto a esto.  Enter: cerrar")
