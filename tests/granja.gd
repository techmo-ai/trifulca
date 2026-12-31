extends SceneTree
# Animales, choclo gigante, elevador y cargas del puente. godot --headless --fixed-fps 60 --path . -s tests/granja.gd
var m: Partida
var fallas := 0

func revisar(ok: bool, que: String) -> void:
	print("%s  %s" % ["OK   " if ok else "FALLA", que])
	fallas += int(not ok)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func _mapa(k: int) -> void:
	m.elegir_mapa(k)
	await pasos(5)
	m.pausar_bots(true)
	m.hud.cerrar_panel()
	for i in range(2, mini(m.peleadores.size(), m.mapa.apariciones.size())):
		m.peleadores[i].aparecer(m.mapa.apariciones[i])

func _poner(p: Peleador, pos: Vector3) -> void:
	p.aparecer(pos)
	p.giro = 0.0
	p.rumbo = 0.0
	await pasos(12)
	p.proteccion = 0.0

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await pasos(2)
	m.jugador.set_physics_process(false)
	seed(3)
	await _mapa(11)
	var yo := m.local
	var otro := m.peleadores[1]
	var vaca: Animal = m.autos[3]
	var chancho: Animal = m.autos[7]
	var antes := m.autos.map(func(a): return a.global_position)
	await pasos(700)
	var pasearon := 0
	for i in m.autos.size():
		pasearon += int(m.autos[i].global_position.distance_to(antes[i]) > 1.0)
	revisar(pasearon >= 5, "pasean solos (%d de %d)" % [pasearon, m.autos.size()])
	# Los tiros los espantan
	var de := vaca.global_position
	vaca.danar(10, yo)
	await pasos(90)
	revisar(vaca.global_position.distance_to(de) > 6.0 and vaca.sano(), "un tiro la espanta (%.1f m) y no la mata" % vaca.global_position.distance_to(de))
	# De atrás, patea
	vaca._susto = 0.0
	vaca.global_position = Vector3(0, 0.1, 20)
	vaca.rumbo = 0.0
	vaca.basis = Basis()
	vaca.rapidez = 0.0
	vaca._piensa = 99.0
	vaca._pasea = 0.0
	await _poner(yo, Vector3(0, 0.1, 22.1))
	yo.elegir_slot(1)
	yo.atacar = true
	await pasos(3)
	yo.atacar = false
	await pasos(30)
	revisar(yo.vida < 100 and yo.global_position.z > 24.0, "pegarle de atrás es mala idea (vida %d, a %.1f m)" % [yo.vida, yo.global_position.z - 22.1])
	# Se la monta, corre y embiste
	vaca.global_position = Vector3(0, 0.1, 20)
	vaca._susto = 0.0
	await _poner(yo, Vector3(1.8, 0.1, 20))
	vaca.rapidez = 0.0
	vaca.rumbo = 0.0
	revisar(m.vehiculo_cerca(yo) == vaca, "se ofrece subir")
	vaca.subir(yo)
	otro.aparecer(Vector3(0, 0.1, -2))
	await pasos(12)
	otro.proteccion = 0.0
	yo.mover = Vector2(0, 1)
	for i in 200:
		yo.agachar = vaca.global_position.z - otro.global_position.z < 3.2 and otro.vida == 100
		await physics_frame
		if otro.vida < 100:
			break
	yo.agachar = false
	revisar(yo.auto == vaca and otro.vida < 100, "la monta y embiste (vida del otro %d)" % otro.vida)
	yo.mover = Vector2.ZERO
	await pasos(40)
	vaca.bajar(yo)
	await pasos(5)
	revisar(yo.auto == null and yo.global_position.y > vaca.global_position.y + 1.0, "al bajar queda parado en el lomo")
	# El chancho se cansa
	chancho._susto = 0.0
	chancho.global_position = Vector3(-6, 0.1, 10)
	chancho.subir(yo)
	await pasos(500)
	revisar(yo.auto == null and yo.vivo(), "el chancho lo tira")
	# El choclo
	await _poner(yo, Vector3(-22, 0.1, 21.5))
	yo.global_position = Vector3(-22, 0.1, 20.6)
	await pasos(50)
	revisar(yo.poder == Poderes.GRANDOTE and yo.vida == 300 and yo.escala > 1.5 and yo._cuerpo != null, "el choclo lo agranda (vida %d)" % yo.vida)
	yo.poner_poder(0)
	await _correr(yo, 0)
	var normal := await _correr(yo, 0)
	var lento := await _correr(yo, Poderes.GRANDOTE)
	revisar(lento < normal * 0.85, "corre más lento (%.1f contra %.1f)" % [lento, normal])

	# El puente: elevador y cargas
	await _mapa(12)
	yo = m.local
	otro = m.peleadores[1]
	var e: Elevador = m.autos[0]
	await _poner(yo, Vector3(-38.6, 0.4, 0))
	var alto := 0.0
	var bajo := 9.0
	for i in 700:
		await physics_frame
		alto = maxf(alto, yo.global_position.y)
		if alto > 5.0:
			bajo = minf(bajo, yo.global_position.y)
	revisar(alto > 5.2 and bajo < 0.6 and yo.vida == 100, "el elevador sube y baja con uno arriba (%.1f a %.1f m)" % [bajo, alto])
	e._k = 5.0
	e._quieta = 0.0
	e._sube = -1.0
	await _poner(yo, Vector3(-38.6, 0.1, 0))
	await pasos(240)
	revisar(yo.vivo() and e.global_position.y > yo.global_position.y + 1.6, "con alguien abajo, espera")
	var mal := []
	for p in m.rompibles.piezas.filter(func(z): return z.tipo == Pieza.T.CABLE):
		if p.origen.x > -10 and p.origen.x < 0:
			await _poner(otro, Vector3(p.origen.x, 0.1, 0))
			await _poner(yo, Vector3(p.origen.x - 9.0, 0.1, 0))
			var tiros := 0
			while not p.roto and tiros < 12: # con el rifle
				tiros += 1
				m.rompibles.golpear(p, Armas.LISTA[Armas.RIFLE].dano, "bala", p.global_position, Vector3.RIGHT, Vector3.LEFT, yo)
				await pasos(8)
			await pasos(110)
			if otro.vivo() or yo.bajas == 0:
				mal.append([p.origen, tiros, otro.vida, yo.bajas])
	revisar(mal.is_empty(), "cortar el cable aplasta al de abajo y cuenta como kill %s" % str(mal))
	await _poner(otro, Vector3(-4, 0.1, 0))
	otro.global_position = Vector3(-4, 0.1, 2.6)
	await pasos(200)
	revisar(not otro.vivo(), "caerse al ácido mata")
	print("FALLAS: %d" % fallas)
	quit(mini(fallas, 100))

func _correr(p: Peleador, poder: int) -> float:
	await _poner(p, Vector3(1, 0.1, 30))
	p.poner_poder(poder)
	p.mover = Vector2(0, 1)
	p.correr = true
	await pasos(50)
	var v := Vector2(p.velocity.x, p.velocity.z).length()
	p.correr = false
	p.mover = Vector2.ZERO
	return v
