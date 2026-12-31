extends SceneTree
# Rondas sorpresa y lluvia de animales. godot --headless --fixed-fps 60 --path . -s tests/sorpresa.gd
const C := Sorpresa.C
var fallas := 0
var m: Partida

func revisar(bien: bool, que: String) -> void:
	print(("OK     " if bien else "FALLA  ") + que)
	fallas += int(not bien)

func pasos(n: int) -> void:
	for i in n:
		await physics_frame

func ronda(c: int) -> void:
	m.reiniciar()
	m.sorpresa.poner(c)
	for p in m.peleadores:
		if p.activo:
			p.soltar_ordenes()
			p.aparecer(p.global_position)
			p.proteccion = 0.0
	await pasos(20)

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.risas = 0.0
	m.sorpresas = 1
	m.cantidad_bots = 3
	m.con_equipos = false
	m.elegir_mapa(1)
	m.jugar()
	m.pausar_bots(true)
	m.jugador.set_physics_process(false)
	m.objetos._t_caja = 9999.0
	var yo := m.peleadores[0]
	var otro := m.peleadores[1]
	# Cuándo tocan
	revisar(m.sorpresa.cual == C.NADA, "la primera ronda es común")
	var tocaron := []
	for k in 30:
		m.reiniciar(true)
		tocaron.append(m.sorpresa.cual)
	revisar(tocaron.filter(func(x): return x != 0).size() == 10, "una de cada tres es sorpresa")
	var seguidas := tocaron.filter(func(x): return x != 0)
	var repite := range(1, seguidas.size()).any(func(k): return seguidas[k] == seguidas[k - 1])
	revisar(not repite, "y no se repite la misma dos veces seguidas")
	m.sorpresas = 0
	for k in 6:
		m.reiniciar(true)
		revisar(m.sorpresa.cual == C.NADA, "si se apagan, no tocan") if k == 5 or m.sorpresa.cual else null
	# Luna
	var saltos := []
	for c in [C.NADA, C.LUNA]:
		await ronda(c)
		var y0 := yo.global_position.y
		var alto := 0.0
		yo.saltar = true
		await pasos(2)
		yo.saltar = false
		for k in 80:
			await physics_frame
			alto = maxf(alto, yo.global_position.y - y0)
		saltos.append(alto)
	revisar(saltos[1] > saltos[0] * 2.2, "en la luna se salta mucho más (%.1f y %.1f m)" % saltos)
	# Apurados
	var fue := []
	for c in [C.NADA, C.APURADOS]:
		await ronda(c)
		var desde := yo.global_position
		yo.giro = atan2(yo.global_position.x - m.mapa.centro.x, yo.global_position.z - m.mapa.centro.z)
		yo.mover = Vector2(0, 1)
		await pasos(25)
		yo.mover = Vector2.ZERO
		fue.append(yo.global_position.distance_to(desde))
	revisar(fue[1] > fue[0] * 1.25, "apurados van más rápido (%.1f y %.1f m)" % fue)
	# A las piñas
	await ronda(C.PINAS)
	revisar(yo.slots[2] == -1 and Armas.LISTA[yo.arma].melee, "a las piñas: aparece sin pistola")
	m.objetos.lista.clear()
	m.objetos._agregar(Armas.RIFLE, yo.global_position, yo.global_position, 30, 30, -2)
	revisar(m.objetos.para_agarrar(yo).is_empty(), "y no puede agarrar un rifle")
	m.objetos.agarrar(yo, m.objetos.lista[0], true)
	revisar(yo.slots[3] == -1, "de ninguna forma")
	# Bazucas
	await ronda(C.BAZUCAS)
	revisar(yo.arma == Armas.BAZOOCA, "bazucas: aparece con una en la mano")
	var tenia := yo.balas[Armas.BAZOOCA]
	yo.punto_mira = yo.pecho() + Vector3(0, 30, 0.5)
	yo.atacar = true
	await pasos(5)
	yo.atacar = false
	revisar(m.misiles.lista.size() > 0 and yo.balas[Armas.BAZOOCA] == tenia, "tira y no gasta")
	# Cabezones
	await ronda(C.CABEZONES)
	var h := yo._cuerpo.esqueleto.find_bone("cabeza")
	revisar(yo._cuerpo.esqueleto.get_bone_pose_scale(h).x > 2.0, "cabezones: se ve la cabeza grande")
	# Un toque
	await ronda(C.UN_TOQUE)
	otro.danar(3, Vector3.ZERO, yo)
	revisar(not otro.vivo(), "un toque y afuera")
	await ronda(C.NADA)
	revisar(yo._cuerpo.esqueleto.get_bone_pose_scale(h).x < 1.01 and yo.arma == Armas.PISTOLA, "en la siguiente vuelve todo a lo normal")
	otro.danar(3, Vector3.ZERO, yo)
	revisar(otro.vivo(), "y un toque no derriba")
	# Lluvia
	m.sorpresa.falta = 9999.0
	yo.aparecer(m.mapa.apariciones[0])
	yo.proteccion = 0.0
	await pasos(20)
	yo.proteccion = 0.0
	m.sorpresa.tirar(true, yo.global_position)
	revisar(m.sorpresa._caen.size() == 1 and not m.campana.marcas.adentro(m.sorpresa._caen[0].pos).is_empty(), "la vaca avisa dónde cae")
	var techo: bool = m.sorpresa._caen[0].pos.y > yo.global_position.y + 1.0
	var vida := yo.vida
	await pasos(100)
	revisar(techo or yo.vida < vida, "y al que no se corre lo aplasta (%d a %d)" % [vida, yo.vida])
	var donde: Vector3 = m.sorpresa._caen[0].pos
	revisar(m.sorpresa._dibujo[true].visible and Sorpresa._donde(m.sorpresa._caen[0]).origin.distance_to(donde) < 2.0, "se la ve en el piso")
	m.sorpresa.tirar(false, otro.global_position)
	await pasos(60 * 5)
	revisar(m.sorpresa._caen.is_empty() and not m.sorpresa._dibujo[true].visible and m.sonidos.veces.get("muu", 0) > 0 and m.sonidos.veces.get("gallina", 0) > 0, "después se van, y sonaron las dos")
	m.sorpresas = 1
	m.sorpresa.falta = 0.0
	var hubo := 0
	for k in 60 * 10:
		await physics_frame
		hubo = maxi(hubo, m.sorpresa._caen.size())
	revisar(hubo > 5 and hubo <= Sorpresa.MAX, "la lluvia de una ronda común trae varios a la vez (%d)" % hubo)
	# Los bots juegan todas sin trabarse
	for c in range(1, C.size()):
		await ronda(c)
		m.pausar_bots(false)
		await pasos(60 * 6)
		m.pausar_bots(true)
		revisar(m.peleadores.all(func(p): return p.global_position.is_finite()), "bots en: " + Sorpresa.DATOS[c][0])
	m.elegir_mapa(Mapa.ROBOT)
	m.reiniciar(true)
	m.reiniciar(true)
	m.reiniciar(true)
	revisar(m.sorpresa.cual == C.NADA, "contra el robot no hay sorpresas")
	print("FALLAS: %d" % fallas)
	quit(1 if fallas else 0)
