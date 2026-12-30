class_name MotoAgua
extends Bici
# Moto de agua: la bici del mar. Dos personas, muy rápida, y salta.
var _espuma := 0.0

func _armar() -> void:
	super()
	clase = Clase.MOTO_AGUA
	nombre = "moto de agua"
	flota = true
	HOMBROS = -1
	asientos = [[Vector3(0, 1.0, 0.62), 0.0, "silla"]]
	ruedas = []
	vida_rueda = []
	veloz_bici = 24.0
	fuerza_bici = 16.0
	_atropella_desde = -1.7
	_forma.shape.size = Vector3(0.9, 0.9, 2.4)
	_forma.position.y = 0.2
	_chasis.free()
	_poner_chasis("moto de agua")
	_chasis.name = "Chasis"
	_sombra.hide()

func danar(_cantidad: int, _autor: Peleador) -> void:
	pass

func cerca(p: Peleador) -> bool:
	var d := p.global_position - global_position
	return Vector2(d.x, d.z).length() < 3.0 and absf(d.y) < 2.6 and lugar_para(p) >= 0

func postura() -> Dictionary:
	return {"alto": 1.12, "pie_plano": 0.8, "torso": Vector3(-24, 0, 0), "cabeza": Vector3(16, 0, 0),
		"pierna_i": Vector3(66, 0, -16), "rodilla_i": Vector3(-88, 0, 0), "pierna_d": Vector3(66, 0, 16), "rodilla_d": Vector3(-88, 0, 0),
		"brazo_i": Vector3(70, 0, -10), "codo_i": Vector3(20, 0, 0), "brazo_d": Vector3(70, 0, 10), "codo_d": Vector3(20, 0, 0)}

func _process(delta: float) -> void:
	super(delta)
	_sombra.hide()
	_espuma = espumar(delta, _espuma, 1.2)
