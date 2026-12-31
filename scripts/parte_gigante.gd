class_name ParteGigante
extends Maquina
# Un pedazo del robot gigante, al que se le puede pegar. Las partes de "floja" se rompen; el resto es coraza.
var g: Gigante
var floja := ""

func _process(_delta: float) -> void:
	pass

func centro() -> Vector3:
	return global_position

func danar(cantidad: int, autor: Peleador) -> void:
	g.herir(self, cantidad, autor)
