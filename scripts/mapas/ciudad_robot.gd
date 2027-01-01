extends "res://scripts/mapas/ciudad.gd"
# La Ciudad para el modo "Todos contra el robot": las mismas calles con torres más bajas, así se sube a pelear desde
# los techos y al robot se lo ve entero. Ver gigante.gd.

func armar() -> void:
	altura = 0.6
	super()
	gigante = true
	con_cohetes = true
	mochila_libre = true
	bots_manejan = false # a pie: en auto no le apuntan

func _lugares() -> void:
	super()
	for p in [Vector3(-48, 0.1, 21), Vector3(50, 0.1, 21), Vector3(-50, 0.1, -21), Vector3(50, 0.1, -21), Vector3(21, 0.1, 52), Vector3(-21, 0.1, 52), Vector3(21, 0.1, -56), Vector3(-21, 0.1, -56), Vector3(75, 0.1, 0), Vector3(-75, 0.1, 0)]:
		vehiculos.append([Auto.Clase.COHETE, p, 0.0])
	vehiculos.append([Auto.Clase.GIGANTE, Vector3(-24, 0, -72), PI])
	var P := Objetos.PODERES
	objetos = objetos.filter(func(o): return not o[0] in P)
	objetos.append_array([[P[1], Vector3(72, 0, -72)], [P[0], Vector3(-72, 0, 72)], [Armas.BAZOOCA, Vector3(24, 0, 36)], [Armas.BAZOOCA, Vector3(-24, 0, 36)], [Armas.RIFLE, Vector3(0, 0, 26)],
		[Armas.RIFLE, Vector3(48, 0, 26)], [Armas.MINIGUN, Vector3(-48, 0, 26)], [Armas.LASER, Vector3(8.5, 0, 8.5)], [Armas.LANZAGRANADAS, Vector3(24, 0, -30)], [Objetos.MUNICION, Vector3(24, 0, 60)],
		[Objetos.MUNICION, Vector3(-24, 0, 12)], [Objetos.BOTIQUIN, Vector3(24, 0, 0)], [Objetos.CHALECO, Vector3(-24, 0, 24)]])
	apariciones = apariciones.filter(func(a): return a.y < 1.0)
