extends Control
# Lo primero que corre: busca una versión nueva, la descarga y abre el juego.
# No usar aquí clases del juego (Partida, Hud...): se cargarían antes de actualizar.
# Sin internet, o si algo falla, se abre la última versión que ya funciona.
const ORIGEN := "https://github.com/techmo-ai/trifulca/releases/download/ultima/"
const PAQUETE := "user://trifulca.pck"
const DATOS := "user://version.json"
const MOTOR := "4.6"
var _texto: Label
var _origen := ORIGEN

func _ready() -> void:
	_texto = Label.new()
	_texto.add_theme_font_size_override("font_size", 26)
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_texto)
	_texto.set_anchors_preset(Control.PRESET_FULL_RECT)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--origen="): # solo para las pruebas
			_origen = a.trim_prefix("--origen=")
	var incluida := int(FileAccess.get_file_as_string("res://version.txt"))
	if incluida > 0: # 0 = proyecto abierto desde el editor
		await _actualizar(incluida)
	get_tree().change_scene_to_file.call_deferred("res://main.tscn")

func _actualizar(incluida: int) -> void:
	var guardada := _leer(FileAccess.get_file_as_string(DATOS))
	if not _valida(guardada, PAQUETE):
		guardada = {}
	var actual := maxi(incluida, int(guardada.get("version", 0)))
	_texto.text = "Buscando actualizaciones..."
	var nueva := _leer((await _bajar("version.json", "", 6.0)).get_string_from_utf8())
	if int(nueva.get("version", 0)) > actual and str(nueva.get("motor", "")) == MOTOR:
		_texto.text = "Descargando la versión %d..." % int(nueva.version)
		var parcial := PAQUETE + ".tmp"
		await _bajar("trifulca.pck", parcial, 120.0)
		if _valida(nueva, parcial) and DirAccess.rename_absolute(parcial, PAQUETE) == OK:
			var f := FileAccess.open(DATOS, FileAccess.WRITE)
			f.store_string(JSON.stringify(nueva))
			f.close()
			guardada = nueva
		else:
			print("La descarga llegó mal: se usa la versión anterior.")
	if int(guardada.get("version", 0)) > incluida:
		ProjectSettings.load_resource_pack(PAQUETE)

func _leer(t: String) -> Dictionary:
	var j := JSON.new()
	return j.data if t and j.parse(t) == OK and j.data is Dictionary else {}

# El paquete tiene que coincidir con la huella publicada junto a la versión.
func _valida(datos: Dictionary, archivo: String) -> bool:
	return FileAccess.file_exists(archivo) and str(datos.get("sha256", "")) == FileAccess.get_sha256(archivo)

func _bajar(nombre: String, destino: String, espera: float) -> PackedByteArray:
	var h := HTTPRequest.new()
	h.timeout = espera
	h.download_file = destino
	add_child(h)
	var cuerpo := PackedByteArray()
	if h.request(_origen + nombre) == OK:
		var r: Array = await h.request_completed
		if r[0] == HTTPRequest.RESULT_SUCCESS and r[1] == 200:
			cuerpo = r[3]
	h.queue_free()
	return cuerpo
