class_name Pieza
extends AnimatableBody3D
# Cosa del mapa que se rompe, se cae o explota. La lógica está en rompibles.gd.
enum T { VIDRIO, CAJA, TABIQUE, LADRILLO, PESADO, BARRIL, BALDE, FUEGO, TANQUE, CABLE, ESTANTE }
# vida y cuánto le hace cada tipo de daño. mueve: cae y se empuja. vuelve: segundos hasta reaparecer (0 = en la próxima ronda).
const DATOS: Array[Dictionary] = [
	{"vida": 1, "bala": 1.0, "melee": 1.0, "patada": 1.0, "auto": 1.0, "explosion": 1.0, "vuelve": 45, "color": Color(0.7, 0.9, 1.0), "sonido": "vidrio"},
	{"vida": 50, "bala": 1.0, "melee": 1.0, "patada": 1.5, "auto": 2.0, "explosion": 2.0, "mueve": true, "vuelve": 40, "color": Color(0.6, 0.42, 0.22), "sonido": "madera"},
	{"vida": 120, "bala": 0.5, "melee": 0.8, "patada": 1.5, "auto": 1.5, "explosion": 2.5, "vuelve": 0, "color": Color(0.55, 0.4, 0.25), "sonido": "madera"},
	{"vida": 100, "bala": 0.0, "melee": 0.0, "patada": 0.0, "auto": 1.0, "explosion": 1.8, "vuelve": 0, "color": Color(0.6, 0.32, 0.25), "sonido": "derrumbe"},
	{"vida": 9999, "bala": 0.0, "melee": 0.0, "patada": 0.0, "auto": 0.0, "explosion": 0.0, "mueve": true, "vuelve": 45, "color": Color(0.45, 0.47, 0.5), "sonido": "metal"},
	{"vida": 24, "bala": 1.0, "melee": 0.5, "patada": 0.5, "auto": 3.0, "explosion": 3.0, "mueve": true, "vuelve": 35, "color": Color(0.85, 0.2, 0.12), "sonido": "metal"},
	{"vida": 60, "bala": 1.0, "melee": 0.0, "patada": 0.0, "auto": 2.0, "explosion": 1.0, "mueve": true, "vuelve": 25, "color": Color(0.62, 0.65, 0.68), "sonido": "metal"},
	{"vida": 12, "bala": 1.0, "melee": 1.5, "patada": 2.0, "auto": 3.0, "explosion": 3.0, "mueve": true, "vuelve": 35, "color": Color(0.35, 0.33, 0.32), "sonido": "metal"},
	{"vida": 70, "bala": 1.0, "melee": 0.7, "patada": 0.7, "auto": 3.0, "explosion": 2.0, "vuelve": 40, "color": Color(0.4, 0.75, 0.2), "sonido": "metal"},
	{"vida": 26, "bala": 1.0, "melee": 1.0, "patada": 1.0, "auto": 1.0, "explosion": 2.0, "vuelve": 45, "color": Color(0.95, 0.42, 0.1), "sonido": "metal"},
	{"vida": 90, "bala": 0.5, "melee": 1.0, "patada": 2.5, "auto": 3.0, "explosion": 2.5, "vuelve": 0, "color": Color(0.85, 0.5, 0.15), "sonido": "derrumbe"},
]
var id := 0
var tipo := T.CAJA
var tam := Vector3.ONE
var origen := Vector3.ZERO
var vida := 1.0
var roto := false
var caido := 0 # estantería: hacia dónde se cayó (1 o -1)
var t_caida := 0.0
var cable := -1 # pieza de la que cuelga
var vel := Vector3.ZERO
var vaiven := Vector2.ZERO # carga colgada: ángulo del cable, en radianes, hacia x y hacia z
var vel_vaiven := Vector2.ZERO
var encima: Array[Peleador] = [] # los que están parados arriba de una carga colgada
var despierta := false
var autor: Peleador # quién la golpeó: se lleva las kills que haga
var vuelve := 0.0
var lugar := 0 # posición en el MultiMesh de su tipo
var vista := Vector3.ZERO # donde se dibuja (en el cliente se suaviza)
var forma: CollisionShape3D

func dato(n: String) -> Variant:
	return DATOS[tipo].get(n)

func caja() -> AABB:
	return AABB(global_position - tam * 0.5, tam)

func distancia(p: Vector3) -> float:
	var c := caja()
	return p.distance_to(p.clamp(c.position, c.end))
