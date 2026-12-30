class_name Dino
extends Bici
# Dinosaurio de montar. Corre, salta mucho y con Ctrl muerde. No tiene vida: los tiros le pegan al jinete.
var _bicho: Cuerpo
var _t_muerde := 9.0

func _armar() -> void:
	super()
	clase = Clase.DINO
	nombre = "dinosaurio"
	HOMBROS = -1
	masa = 0.6
	asientos = [[Vector3(0, 1.72, 0.62), 0.0, "silla"]]
	ruedas = []
	vida_rueda = []
	veloz_bici = 19.0
	fuerza_bici = 14.0
	manos = Vector3(0.2, 1.75, -0.45)
	camara = [2.6, 7.0]
	_forma.shape.size = Vector3(0.9, 1.6, 2.2)
	_forma.position.y = 0.82
	_chasis.free()
	_chasis = MeshInstance3D.new() # el que lo dibuja es el cuerpo articulado
	_chasis.name = "Chasis"
	add_child(_chasis)
	_bicho = Cuerpo.new("RAPTOR")
	_chasis.add_child(_bicho)
	_bicho.hornear()
	_bicho.scale = Vector3.ONE * 1.5
	_sombra.scale = Vector3(1.6, 1, 1.3)

func trabado() -> bool:
	return not partida.campana.tiene("dino") and not partida.campana.activa

func lugar_para(p: Peleador) -> int:
	return -1 if trabado() else super(p)

func _andar(delta: float) -> void:
	_t_muerde += delta
	if _quiere_willy and conductor and _t_muerde > 0.7:
		_t_muerde = 0.0
		_morder()
	_quiere_willy = false
	super(delta)

func _morder() -> void:
	partida.sonar("chillido", global_position + Vector3.UP)
	var boca := global_transform * Vector3(0, 1.0, -1.9)
	for o in partida.peleadores:
		if o != conductor and o.vivo() and o.auto != self and not o.adentro() and not conductor.aliado(o) and o.pecho().distance_to(boca) < 1.7 * maxf(1.0, o.escala * 0.7):
			if o.danar(45, -basis.z * 5.0, conductor, "melee"):
				partida.golpe(o.pecho(), true)
				partida.acierto(conductor, false, not o.vivo(), o)
				if o.derribable():
					o.derribar(-basis.z * 9.0 + Vector3.UP * 5.0)
	partida.campana.pegar_maquina(conductor, -basis.z, 3.4, 45)

func postura() -> Dictionary:
	return {"alto": 1.86, "pie_plano": 0.6, "torso": Vector3(-14, 0, 0), "cabeza": Vector3(10, 0, 0),
		"pierna_i": Vector3(58, 0, -26), "rodilla_i": Vector3(-74, 0, 0), "pierna_d": Vector3(58, 0, 26), "rodilla_d": Vector3(-74, 0, 0),
		"brazo_i": Vector3(56, 0, -10), "codo_i": Vector3(20, 0, 0), "brazo_d": Vector3(56, 0, 10), "codo_d": Vector3(20, 0, 0)}

func dibujo() -> Transform3D:
	return global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0.05 * absf(sin(fase)) * clampf(absf(rapidez) / 6.0, 0.0, 1.0), 0))

func marcas() -> int:
	return clampi(roundi(_t_muerde * 20.0), 0, 40)

func poner_marcas(m: int) -> void:
	_t_muerde = m / 20.0

func _process(delta: float) -> void:
	super(delta)
	_chasis.global_transform = global_transform
	const A := preload("res://scripts/animaciones.gd")
	var v := absf(rapidez)
	_bicho.posar(A.bestia(fase * 1.3, v, _t_muerde, not is_on_floor() and not partida.red.es_cliente()))
	_bicho.apoyar(true)
	_bicho.copiar_huesos()
