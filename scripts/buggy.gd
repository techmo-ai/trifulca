class_name Buggy
extends Auto
# Buggy artillado: el que maneja también dispara, para cualquier lado, con la ametralladora del techo.
var _arma: MeshInstance3D

func _armar() -> void:
	nombre = "buggy artillado"
	VIDA_MAX = 380
	masa = 1.2
	camara = [2.9, 8.5]
	_forma.shape.size = Vector3(1.9, 1.0, 3.7)
	_forma.position.y = 0.62
	_techo(Vector3(1.3, 0.6, 1.5), Vector3(0, 1.4, 0.1))
	asientos = [[Vector3(0.5, 1.15, 1.45), 0.0, "techo"], [Vector3(-0.5, 1.15, 1.45), 0.0, "techo"]]
	ruedas = [Vector3(-0.98, 0.46, -1.35), Vector3(0.98, 0.46, -1.35), Vector3(-0.98, 0.5, 1.3), Vector3(0.98, 0.5, 1.3)]
	tam_rueda = Vector3(0.36, 0.48, 0.48)
	_poner_chasis("buggy")
	_arma = Chapa.malla("torreta")
	_arma.scale = Vector3.ONE * 0.62
	_arma.position = Vector3(0, 1.68, 0.1)
	_chasis.add_child(_arma)
	_sombra = Util.sombra(self, Vector2(3.0, 4.8))
	_sombra.position.y = 0.04

func boca(p: Peleador) -> Vector3:
	var arriba := global_transform * Vector3(0, 2.3, 0.1)
	return arriba + (p.punto_mira - arriba).normalized() * 0.9

func _process(delta: float) -> void:
	super(delta)
	if conductor and sano():
		_arma.rotation = Vector3(clampf(conductor.inclinacion, -0.3, 0.5), conductor.giro - rumbo, 0)

# En la partida común es un premio: ver Campana.premios().
func trabado() -> bool:
	return not partida.campana.tiene("buggy") and not partida.campana.activa

func lugar_para(p: Peleador) -> int:
	return -1 if trabado() else super(p)
