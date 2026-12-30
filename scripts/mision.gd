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
	juntos = maxi(3, c.cuantos(juntos))
	var vivos := []
	while faltan or vivos:
		vivos = vivos.filter(func(p): return p.vivo())
		if faltan and vivos.size() < juntos:
			var f = faltan.back()
			var p := c.poner(f[0], c.lejos_de_todos(puntos), f[1])
			if p:
				faltan.pop_back()
				vivos.append(p)
		c.cambiar("quedan", faltan.size() + vivos.size())
		await esperar(0.35)
	c.cambiar("quedan", 0)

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
		if c.enemigos().size() < c.cuantos(juntos):
			var t: Array = tipos.pick_random()
			c.poner(t[0], c.lejos_de_todos(puntos), t[1] if t.size() > 1 else -1)
		await esperar(cada)

func guardia(pos: Vector3, ronda: Array, arma := Armas.SUBFUSIL) -> Peleador:
	var p := c.poner("GUARDIA", pos, arma)
	if p:
		p.set_meta("ronda", ronda if ronda else [pos])
	return p

func rendir() -> void:
	for p in c.enemigos():
		p.danar(9999, Vector3.UP * 3.0, null, "explosion")
	await esperar(0.5)

func sin_jefes() -> void:
	c.cambiar("jefes", [])

func musica(cual: String) -> void:
	c.cambiar("musica", cual)
