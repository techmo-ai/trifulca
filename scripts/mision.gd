class_name Mision
extends Node
# Guion de una misión. Corre solo en el servidor y se escribe con "await", como una lista de cosas que pasan.
# Cada etapa es un punto de control: si caen todos, se repite desde ahí. Un intento nuevo es una Mision nueva;
# la vieja deja de recibir "tic" y se borra, así lo que estaba esperando no sigue.
signal tic
var c: Campana
var m: Partida
var mapa: Mapa

# --- Lo que define cada misión ---
func etapas() -> Array[Callable]:
	return []

func inicio(_etapa: int) -> Vector3: # dónde arranca el equipo en esa etapa
	return mapa.apariciones[0]

func mirada(_etapa: int) -> float: # hacia dónde mira
	return 0.0

func preparar(_etapa: int) -> void: # puertas abiertas y cosas ya hechas, si se arranca de más adelante
	pass

func correr(desde: int) -> void:
	var lista := etapas()
	for i in range(desde, lista.size()):
		c.llego_a(i)
		await lista[i].call()
	c.ganar()

# --- Esperar ---
func esperar(seg: float) -> void:
	while seg > 0.0:
		await tic
		seg -= 1.0 / Engine.physics_ticks_per_second

func hasta(cond: Callable) -> void:
	while not cond.call():
		await tic

func llegar(pos: Vector3, radio: float) -> void:
	await hasta(func(): return c.heroes().any(func(h): return h.vivo() and m.es_persona(h) and Vector2(h.global_position.x - pos.x, h.global_position.z - pos.z).length() < radio and absf(h.global_position.y - pos.y) < 3.5))

# Que alguien haya pasado esa línea: los mapas se recorren hacia -z.
func pasar(z: float) -> void:
	await hasta(func(): return c.heroes().any(func(h): return h.vivo() and m.es_persona(h) and h.global_position.z < z))

func caigan(quienes: Array) -> void:
	await hasta(func(): return quienes.all(func(p): return p == null or not p.vivo()))

# --- Contar ---
func objetivo(texto: String, pos := Vector3.INF) -> void:
	c.cambiar("objetivo", texto)
	c.cambiar("meta", pos)

func decir(quien: String, texto: String) -> void:
	var seg := 1.3 + texto.length() * 0.052
	c.emitir("dice", [quien, texto, seg])
	await _pausa(seg)

func charla(lineas: Array) -> void:
	for l in lineas:
		await decir(l[0], l[1])

func _pausa(seg: float) -> void:
	c.saltar = false
	while seg > 0.0 and not (c.saltar and c.en_cine):
		await tic
		seg -= 1.0 / Engine.physics_ticks_per_second
	c.saltar = false

# planos: [cámara desde, mira a, cámara hasta, mira a, quién habla, qué dice]
func cine(planos: Array) -> void:
	if c.caidas: # ya la vieron
		return
	c.cambiar("cine", true)
	for p in planos:
		var texto: String = p[5]
		var seg := 1.6 + texto.length() * 0.055
		c.emitir("plano", [p[0], p[1], p[2], p[3], seg])
		c.emitir("dice", [p[4], texto, seg])
		await _pausa(seg)
	c.emitir("fin_plano", [])
	c.cambiar("cine", false)

# --- Enemigos ---
# grupos: [estilo, cuántos, arma]. Salen en los puntos, de a "juntos" por vez.
func oleada(grupos: Array, puntos: Array, juntos := 8) -> void:
	var faltan := []
	for g in grupos:
		for k in c.cuantos(g[1]):
			faltan.append([g[0], g[2] if g.size() > 2 else -1])
	faltan.shuffle()
	juntos = c.tanda(juntos)
	var vivos := []
	while faltan or vivos:
		vivos = vivos.filter(func(p): return p.vivo())
		c.cambiar("quedan", faltan.size() + vivos.size())
		if faltan and vivos.size() <= juntos / 3:
			await _tanda(puntos, faltan, juntos - vivos.size(), vivos)
		await esperar(0.35)
	c.cambiar("quedan", 0)
	_cerrar_bocas()

# Salen por lugares fijos y de a tandas: primero avisa por dónde, después aparecen uno atrás del otro.
# Los lugares se mantienen mientras sirvan: solo cambian si las personas ya los pasaron o están encima.
var _bocas := []
var _turno := 0
var _de := [] # de qué lista salieron
func _tanda(puntos: Array, faltan: Array, cuantos: int, vivos: Array, fin := Callable()) -> void:
	var guias := c.heroes().filter(func(h): return h.vivo() and m.es_persona(h))
	var sirve := func(q: Vector3) -> bool: return guias.all(func(h): return h.global_position.distance_to(q) > 7.0) and guias.any(func(h): return q.z < h.global_position.z + 6.0 and h.global_position.distance_to(q) < 42.0)
	if _de != puntos or not _bocas.any(sirve):
		_de = puntos
		_bocas = c.elegir_bocas(puntos, c.nivel().bocas)
		_turno = 0
	c.cambiar("bocas", _bocas.duplicate())
	var buenas := _bocas.filter(sirve)
	var boca: Vector3 = buenas[_turno % buenas.size()] if buenas else _bocas[_turno % _bocas.size()]
	_turno += 1
	c.emitir("boca", [boca, 2.2])
	await esperar(2.2)
	for k in cuantos:
		if faltan.is_empty() or (fin.is_valid() and fin.call()): # si ya no hacen falta, no salen: quedarían encerrados atrás de un portón
			break
		var f = faltan.back()
		var p := c.poner(f[0], boca + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.8, 0.8)), f[1])
		if p == null:
			break
		faltan.pop_back()
		vivos.append(p)
		await esperar(0.5)

func _cerrar_bocas() -> void:
	_bocas = []
	_de = []
	c.cambiar("bocas", [])

func jefe(estilo: String, pos: Vector3) -> Peleador:
	var p := c.poner(estilo, pos)
	while p == null: # espera a que se libere un lugar
		await esperar(0.2)
		p = c.poner(estilo, pos)
	c.cambiar("jefes", c.estado.jefes + [[m.peleadores.find(p), p.vida_max]])
	return p

func rotas(cuales: Array) -> void:
	await hasta(func(): return cuales.all(func(i): return not c.maquinas[i].sana()))

# Enemigos que no paran de llegar hasta que se cumpla algo.
func refuerzos(tipos: Array, puntos: Array, juntos: int, cada: float, fin: Callable) -> void:
	while not fin.call():
		var hay := c.enemigos().filter(func(p): return not p.rol.has("jefe")).size()
		if hay <= c.tanda(juntos) / 3 and not c.en_cine:
			var tanda := []
			for k in c.tanda(juntos) - hay:
				var t: Array = tipos.pick_random()
				tanda.append([t[0], t[1] if t.size() > 1 else -1])
			await _tanda(puntos, tanda, tanda.size(), [], fin)
			var falta := cada + 1.5
			while falta > 0.0 and not fin.call():
				await esperar(0.25)
				falta -= 0.25
		await esperar(0.25)
	if _de == puntos: # si no, las marcas ya son de otra oleada
		_cerrar_bocas()

func guardia(pos: Vector3, ronda: Array, arma := Armas.SUBFUSIL) -> Peleador:
	var p := c.poner("GUARDIA", pos, arma)
	if p:
		p.set_meta("ronda", ronda if ronda else [pos])
	return p

func rendir() -> void:
	for k in 5: # el que justo está rodando esquiva el golpe: se insiste
		for p in c.enemigos():
			p.vida = 1 # a los pesados cada golpe les saca a lo sumo 90
			p.danar(9999, Vector3.UP * 3.0, null, "explosion")
		await esperar(0.5)
		if c.enemigos().is_empty():
			return
	for p in c.enemigos():
		c.retirar(p)

func sin_jefes() -> void:
	c.cambiar("jefes", [])

# Torretas fijas (Maquina): tiran por ráfagas al que tengan cerca, hasta que las rompan.
func torretas(cuales: Array, alcance := 48.0, dano := 6) -> void:
	var gira := 0.0
	while cuales.any(func(i): return c.maquinas[i].sana()):
		for i in cuales:
			var q := c.maquinas[i]
			var o := c.cercano(q.global_position)
			if q.sana() and not q.tapada and not c.en_cine and o and fmod(gira + i * 1.3, 3.2) < 1.0 and o.global_position.distance_to(q.global_position) < alcance:
				c.tirar(q.centro() + (o.pecho() - q.centro()).normalized() * 1.8, o.pecho() + o.velocity * 0.1, dano, [q.get_rid()], 0.05)
		gira += 0.14
		await esperar(0.14)

# Antes de un jefe: los que quedaron del otro lado del portón (z más grande) o caídos entran con el resto.
func traer(z: float) -> void:
	var guia: Peleador = null
	for h in c.heroes():
		if h.vivo() and h.global_position.z < z and (guia == null or m.es_persona(h)):
			guia = h
	if guia == null:
		return
	for h in c.heroes():
		if not h.vivo():
			c._levantar(h)
		elif h.global_position.z < z:
			continue
		if h.auto:
			h.auto.bajar(h)
		h.global_position = c.lugar_libre(guia.global_position, 1.5, 3.5)
		h.velocity = Vector3.ZERO

# Nadie se queda sin vehículo: si pasa un rato a pie (o nadando), le acercan uno de esos. Se llama cada medio segundo.
var _t_pie := {}
func acercar_vehiculo(cuales: Array, espera := 4.0) -> void:
	for h in c.heroes():
		if not h.vivo(): # arriba de algo no lo pueden levantar: al rato vuelve con el que maneja
			_t_pie[h] = _t_pie.get(h, 0.0) + 0.5
			var con := c.lider(h)
			if _t_pie[h] >= 7.0 and con and con.auto and con.auto.lugar_para(h) >= 0:
				_t_pie[h] = 0.0
				c._levantar(h)
				h.global_position = con.global_position
				con.auto.subir(h)
			continue
		if not m.es_persona(h) or not h.vivo() or h.auto or cuales.any(func(i): return m.autos[i].sano() and m.autos[i].lugar_para(h) >= 0 and m.autos[i].global_position.distance_to(h.global_position) < 24.0):
			_t_pie[h] = 0.0
			continue
		_t_pie[h] = _t_pie.get(h, 0.0) + 0.5
		if _t_pie[h] < espera:
			continue
		_t_pie[h] = 0.0
		for i in cuales:
			var a: Auto = m.autos[i]
			if a.ocupantes().is_empty():
				a.reponer()
				if a.flota:
					a.global_position = h.global_position + Vector3(4, 0, 0).rotated(Vector3.UP, randf() * TAU)
					a.global_position.y = 0.1
				else:
					a.global_position = c.lugar_libre(h.global_position, 5.0, 9.0) + Vector3.UP * 0.4
					a.rumbo = mirada(c.etapa)
				c.humo(a.global_position)
				break

func musica(cual: String) -> void:
	c.cambiar("musica", cual)
