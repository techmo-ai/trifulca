class_name Campana
extends Node3D
# Modo campaña: tres héroes (personas o bots) contra enemigos y jefes. El servidor corre el guion (mision.gd) y
# manda lo que hay que mostrar: "estado" es lo que sigue siendo cierto y "emitir" lo que pasa una vez.
const HEROES := 3
const TODOS := 14 # héroes y enemigos a la vez
const DESDE := 100 # los mapas de la campaña se numeran a partir de acá
const GUARDADO := "user://campana.cfg"
const VIDA_POR_PERSONAS: Array[float] = [0.75, 0.75, 0.9, 1.05]
const CANTIDAD_POR_PERSONAS: Array[float] = [0.7, 0.7, 0.85, 1.0]
# La dificultad de la campaña va aparte de la de los bots de la partida común.
# cantidad y tanda: cuántos vienen en total y cuántos a la vez; juntos: cuántos le tiran a la vez a la misma persona;
# vida y jefe: vida de los comunes y de los jefes; bocas: por cuántos lugares salen; cura: hasta dónde se recupera solo quien se cubre
const NIVELES: Array[Dictionary] = [
	{"nombre": "fácil", "que": "Pocos enemigos, de a uno y por un solo lugar. Cubierto te vas curando.", "cantidad": 0.65, "tanda": 0.55, "dano": 0.5, "vida": 0.85, "jefe": 1.15, "bocas": 1, "cura": 75, "error": 0.11, "reaccion": 1.1, "rafaga": 0.3, "pausa": 1.5, "juntos": 1, "tecnica": 0.06, "manejo": 0.55},
	{"nombre": "normal", "que": "Salen por uno o dos lugares marcados. Cubierto te curás hasta la mitad.", "cantidad": 0.85, "tanda": 0.75, "dano": 0.66, "vida": 1.0, "jefe": 1.35, "bocas": 2, "cura": 50, "error": 0.085, "reaccion": 0.85, "rafaga": 0.4, "pausa": 1.15, "juntos": 1, "tecnica": 0.15, "manejo": 0.7},
	{"nombre": "difícil", "que": "Más enemigos, con más puntería, y jefes con mucha más vida. Cubrirse casi no cura.", "cantidad": 1.0, "tanda": 0.9, "dano": 0.78, "vida": 1.05, "jefe": 1.75, "bocas": 2, "cura": 25, "error": 0.065, "reaccion": 0.55, "rafaga": 0.6, "pausa": 0.8, "juntos": 2, "tecnica": 0.35, "manejo": 1.0},
]
const CURA_ESPERA := 4.0 # segundos sin que le peguen
const LEVANTAR := 2.2 # segundos al lado de un caído
const MISIONES := [
	{"nombre": "La invitación", "mapa": preload("res://scripts/mapas/parque.gd"), "guion": preload("res://scripts/misiones/invitacion.gd"), "premio": "gancho"},
	{"nombre": "El frigorífico", "mapa": preload("res://scripts/mapas/frigorifico.gd"), "guion": preload("res://scripts/misiones/frigorifico.gd"), "premio": "motosierra"},
	{"nombre": "Barrio en llamas", "mapa": preload("res://scripts/mapas/barrio.gd"), "guion": preload("res://scripts/misiones/barrio.gd"), "premio": "molotov"},
	{"nombre": "Ruta salvaje", "mapa": preload("res://scripts/mapas/ruta.gd"), "guion": preload("res://scripts/misiones/ruta.gd"), "premio": "buggy"},
	{"nombre": "Sin hacer ruido", "mapa": preload("res://scripts/mapas/cuartel.gd"), "guion": preload("res://scripts/misiones/cuartel.gd"), "premio": "ballesta"},
	{"nombre": "La fábrica", "mapa": preload("res://scripts/mapas/fabrica.gd"), "guion": preload("res://scripts/misiones/fabrica.gd"), "premio": "laser"},
	{"nombre": "Pueblo enfermo", "mapa": preload("res://scripts/mapas/pueblo.gd"), "guion": preload("res://scripts/misiones/pueblo.gd"), "premio": "mina"},
	{"nombre": "Mar adentro", "mapa": preload("res://scripts/mapas/yate.gd"), "guion": preload("res://scripts/misiones/yate.gd"), "premio": "mochila"},
	{"nombre": "La isla", "mapa": preload("res://scripts/mapas/isla.gd"), "guion": preload("res://scripts/misiones/isla.gd"), "premio": "dino"},
	{"nombre": "Visita de arriba", "mapa": preload("res://scripts/mapas/observatorio.gd"), "guion": preload("res://scripts/misiones/observatorio.gd"), "premio": "gravedad"},
	{"nombre": "La última risa", "mapa": preload("res://scripts/mapas/palacio.gd"), "guion": preload("res://scripts/misiones/palacio.gd"), "premio": "confeti"},
]
const PREMIOS := {
	"gancho": ["GANCHO", "Q: se clava donde apuntas y te lleva volando"],
	"motosierra": ["MOTOSIERRA", "Mantén apretado el clic. También aparece en los demás mapas"],
	"molotov": ["MOLOTOV", "Prende fuego el piso. También aparece en los demás mapas"],
	"buggy": ["BUGGY ARTILLADO", "El que maneja también dispara. Te espera en el Salar"],
	"ballesta": ["BALLESTA", "Pega muy fuerte y nadie la escucha. También aparece en los demás mapas"],
	"laser": ["RIFLE LÁSER", "Rayo continuo de 100 cargas. También aparece en los demás mapas"],
	"mina": ["MINAS", "Se tiran al piso y explotan cuando alguien pasa cerca. También aparecen en los demás mapas"],
	"mochila": ["MOCHILA COHETE", "Aparece en los mapas: E para ponértela, y volás como un misil"],
	"gravedad": ["IMPULSOR", "Manda a volar todo lo que está adelante. También aparece en los demás mapas"],
	"confeti": ["CAÑÓN DE CONFETI", "La fiesta de Carcajada, ahora de tu lado. También aparece en los demás mapas"],
	"dino": ["PANCHO, EL DINOSAURIO", "Corre, salta y con Ctrl muerde. Te espera en el Salar"],
}
var partida: Partida
var activa := false
var numero := 0
var etapa := 0
var estado := {}
var saltar := false
var caidas := 0 # veces que cayó el equipo en esta etapa: los jefes aflojan un poco cada vez
var hechas := 0 # misiones terminadas en esta PC
var guardada := [0, 0] # misión y etapa por donde iba
var en_cine: bool:
	get: return activa and estado.get("cine", false)
var mision: Mision
var marcas := Marcas.new()
var relato: Relato
var actores: Array[Peleador] = [] # están en escena: no pelean ni reciben daño
var dificultad := 1
var bocas := Bocas.new()
var _sanos: Array[Dictionary] = [{}, {}, {}] # de cada héroe: vida que tenía y hace cuánto no le pegan
var _antes := {} # cómo estaba la partida común
var _firmes: Array[Vector3] = []
var _t_firmes := 0.0
var _t_caidos := 0.0
var _t_fin := 0.0
var _camara: Camera3D
var _plano := []
var _t_plano := 0.0
var _t_trampas := 0.0
var maquinas: Array[Maquina] = []
var conos := Conos.new()
var _sucias := 0.0 # hace cuánto que cambió la vida de una máquina sin avisar
var _t_visto := 0.0 # tiempo para callar al guardia que los vio, antes de la alarma
var _t_lejos := {}
var _rayos: Array[Dictionary] = [] # láseres prendidos: quién, cuánto falta y su dibujo
var _suenan := 0.0

func _ready() -> void:
	process_physics_priority = -20 # el guion va antes que los que pelean
	_firmes.resize(HEROES)
	_vaciar()
	add_child(marcas)
	conos.partida = partida
	add_child(conos)
	add_child(bocas)
	relato = Relato.new()
	relato.c = self
	add_child(relato)
	_camara = Camera3D.new()
	_camara.fov = 60
	add_child(_camara)
	var g := ConfigFile.new()
	if g.load(GUARDADO) == OK:
		hechas = clampi(int(g.get_value("campana", "hechas", 0)), 0, MISIONES.size())
		guardada = [clampi(int(g.get_value("campana", "mision", 0)), 0, MISIONES.size() - 1), maxi(0, int(g.get_value("campana", "etapa", 0)))]
		dificultad = clampi(int(g.get_value("campana", "dificultad", 1)), 0, NIVELES.size() - 1)

func _guardar() -> void:
	var g := ConfigFile.new()
	g.set_value("campana", "hechas", hechas)
	g.set_value("campana", "mision", guardada[0])
	g.set_value("campana", "etapa", guardada[1])
	g.set_value("campana", "dificultad", dificultad)
	g.save(GUARDADO)

func nivel() -> Dictionary:
	return NIVELES[dificultad]

# Se puede cambiar en cualquier momento: vale para los que salgan desde ahí. Un jefe conserva la parte de vida que le quedaba.
func poner_dificultad(i: int) -> void:
	if partida.red.es_cliente():
		return
	dificultad = clampi(i, 0, NIVELES.size() - 1)
	_guardar()
	estado.nivel = dificultad
	if not activa:
		return
	for j in estado.jefes:
		if int(j[0]) >= 0:
			var p := partida.peleadores[int(j[0])]
			var parte := p.vida / maxf(1.0, p.vida_max)
			p.vida_max = vida_de(p)
			j[1] = p.vida_max
			p.vida = ceili(p.vida_max * parte)
	_mandar()

func _vaciar() -> void:
	estado = {"objetivo": "", "meta": Vector3.INF, "jefes": [], "abiertas": [], "musica": "", "cine": false, "quedan": 0, "premios": [], "sigilo": false, "alarma": false, "alertas": [], "maquinas": [], "tapadas": [], "bocas": [], "nivel": dificultad}
	for q in maquinas:
		estado.maquinas.append(q.vida_max)
		if q.tapada:
			estado.tapadas.append(q.id)

func tiene(premio: String) -> bool:
	return premio in estado.premios if activa or partida.red.es_cliente() else premios().has(premio) # en línea valen los del que creó la partida

# Lo que ya ganó esta PC.
func premios() -> Array:
	return MISIONES.slice(0, hechas).map(func(x): return x.premio)

# --- Empezar, ganar, perder y salir. Solo quien hace de servidor ---

func empezar(i: int, desde := 0) -> String:
	if partida.red.es_cliente():
		return "La misión la elige quien creó la partida."
	var error := partida.red.acomodar(HEROES)
	if error:
		return error
	if not activa:
		_antes = {"equipos": partida.con_equipos, "mapa": partida.numero_mapa}
	numero = i
	caidas = 0
	partida.con_equipos = true
	partida.poner_mapa(DESDE + i) # pone activa
	for k in HEROES:
		var p := partida.peleadores[k]
		p.equipo = 1
		if p.estilo == "P8": # el villano no puede ser del equipo
			p.poner_estilo("B")
			if not partida.red.es_humano(k):
				p.nombre = Partida.PERSONAJES[p.estilo]
	_intento(desde)
	return ""

func _intento(desde: int) -> void:
	if mision:
		mision.queue_free()
	mision = null
	marcas.limpiar()
	_plano = []
	partida.jugador.camara.current = true
	for i in range(HEROES, TODOS):
		_retirar(partida.peleadores[i])
	actores.clear()
	_armar_maquinas()
	_vaciar()
	_t_visto = 0.0
	estado.premios = premios()
	if numero > hechas: # jugó con el servidor de otro
		estado.premios = MISIONES.slice(0, numero).map(func(x): return x.premio)
	partida.tiempo = 0.0
	partida.terminada = false
	partida.limpiar_mapa()
	etapa = desde
	_t_caidos = 0.0
	_t_fin = 0.0
	mision = MISIONES[numero].guion.new()
	mision.c = self
	mision.m = partida
	mision.mapa = partida.mapa
	add_child(mision)
	etapa = clampi(desde, 0, mision.etapas().size() - 1)
	mision.preparar(etapa)
	partida.repartir()
	for i in HEROES:
		var p := partida.peleadores[i]
		p.aparecer(mision.inicio(etapa) + Vector3(1.4 * (i - 1), 0, 0).rotated(Vector3.UP, mision.mirada(etapa)))
		p.giro = mision.mirada(etapa)
		p.inclinacion = 0.0
		_firmes[i] = p.global_position
	partida.red.mandar_plantel()
	partida.pausar_bots(false)
	_mandar()
	if etapa == 0:
		emitir("titulo", ["Misión %d" % (numero + 1), MISIONES[numero].nombre])
	mision.correr(etapa)

# Punto de control: levanta a los caídos y guarda.
func llego_a(i: int) -> void:
	if i > etapa:
		emitir("titulo", ["", "Punto de control"])
	if i != etapa:
		caidas = 0
	etapa = i
	guardada = [numero, i]
	_guardar()
	for h in heroes():
		if not h.vivo():
			_levantar(h)
		h.vida = Peleador.VIDA_MAX

func ganar() -> void:
	for i in range(HEROES, TODOS):
		_retirar(partida.peleadores[i])
	var nueva: bool = not (MISIONES[numero].premio in estado.premios)
	hechas = maxi(hechas, numero + 1)
	guardada = [mini(numero + 1, MISIONES.size() - 1), 0]
	_guardar()
	cambiar("musica", "")
	cambiar("objetivo", "")
	cambiar("meta", Vector3.INF)
	emitir("gano", [numero, MISIONES[numero].premio if nueva else ""])
	_t_fin = 9.0

func salir() -> void:
	if not activa or partida.red.es_cliente():
		return
	if mision:
		mision.queue_free()
	mision = null
	partida.con_equipos = _antes.get("equipos", false)
	for i in range(HEROES, TODOS):
		_retirar(partida.peleadores[i])
	partida.poner_mapa(_antes.get("mapa", 1)) # apaga activa
	partida.nombres_iniciales()
	partida.repartir()
	partida.reiniciar()
	partida.red.mandar_plantel()

# La llama Partida al cambiar de mapa, también en los clientes.
func cambio_mapa(n: int) -> void:
	activa = n >= DESDE
	numero = maxi(0, n - DESDE)
	marcas.limpiar()
	actores.clear()
	_plano = []
	partida.jugador.camara.current = true
	_armar_maquinas()
	for r in _rayos:
		r.malla.queue_free()
	_rayos.clear()
	_vaciar()
	if not partida.red.es_cliente():
		estado.premios = premios()
	relato.limpiar()
	if not activa:
		partida.sonidos.musica("")

# --- Mandar a los demás ---

func cambiar(clave: String, valor: Variant) -> void:
	if estado[clave] == valor:
		return
	estado[clave] = valor
	_mandar()

func para_mandar() -> Dictionary:
	if not activa:
		estado.premios = premios()
	return estado

func _mandar() -> void:
	_aplicar()
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.campana_estado.rpc(para_mandar())

func recibir(d: Dictionary) -> void:
	for k in estado:
		if d.has(k) and typeof(d[k]) == typeof(estado[k]):
			estado[k] = d[k]
	_aplicar()

func _aplicar() -> void:
	partida.mapa.abrir(estado.abiertas)
	partida.sonidos.musica(estado.musica)
	for q in maquinas:
		if q.id < estado.maquinas.size():
			q.tapada = q.id in estado.tapadas
			q.poner_vida(int(estado.maquinas[q.id]))
	bocas.poner(estado.bocas if activa else [])
	relato.ver()

func emitir(que: String, datos: Array) -> void:
	ver(que, datos)
	if partida.red.modo == Red.Modo.SERVIDOR:
		partida.red.campana_evento.rpc(que, datos)

func ver(que: String, d: Array) -> void:
	match que:
		"dice": relato.dice(d[0], d[1], d[2])
		"titulo": relato.titulo(d[0], d[1])
		"marca": marcas.poner(d[0], d[1], d[2])
		"boca":
			bocas.avisar(d[0], d[1])
			partida.sonidos.en("aviso", d[0])
		"humo":
			for k in 8:
				partida.efectos.humo(d[0] + Vector3(randf_range(-0.8, 0.8), randf_range(0, 2), randf_range(-0.8, 0.8)))
		"tiro":
			partida.efectos.disparo(d[0], d[1])
			partida.sonidos.en("minigun", d[0])
		"rayo": _prender_rayo(partida.peleadores[clampi(int(d[0]), 0, TODOS - 1)], d[1])
		"plano":
			_plano = d
			_t_plano = 0.0
			_camara.far = partida.mapa.lejos
			_camara.global_transform = Transform3D(Basis.looking_at(d[1] - d[0]), d[0])
			_camara.current = true
		"fin_plano":
			_plano = []
			partida.jugador.camara.current = true
		"gano":
			if partida.red.es_cliente() and int(d[0]) + 1 > hechas:
				hechas = mini(MISIONES.size(), int(d[0]) + 1)
				_guardar()
			relato.gano(MISIONES[int(d[0])].nombre, PREMIOS.get(d[1], []))
			partida.sonidos.propio("triunfo")

func abrir(puerta: String) -> void:
	if not puerta in estado.abiertas:
		cambiar("abiertas", estado.abiertas + [puerta])
		if partida.mapa.portones.has(puerta):
			partida.sonar("metal", partida.mapa.portones[puerta].global_position)

func cerrar(puerta: String) -> void:
	cambiar("abiertas", estado.abiertas.filter(func(x): return x != puerta))

# --- Cuadro a cuadro ---

func _physics_process(delta: float) -> void:
	if not activa or partida.red.es_cliente() or (not partida.red.en_linea() and partida.hud.panel_abierto()):
		return
	partida.tiempo += delta
	if _t_fin > 0.0:
		_t_fin -= delta
		if _t_fin <= 0.0:
			if numero + 1 < MISIONES.size():
				empezar(numero + 1)
			else:
				salir()
				partida.avisar("¡Terminaron la campaña! Las armas y vehículos que ganaron ya están en los mapas", 9.0)
		return
	if mision:
		mision.tic.emit()
	_cuidar_heroes(delta)
	_trampas(delta)
	_acercar_perdidos()
	if _t_visto > 0.0 and not en_cine:
		_t_visto -= delta
		if _t_visto <= 0.0 and enemigos().any(func(p): return alertado(p)):
			dar_alarma()
	if _sucias > 0.0:
		_sucias -= delta
		if _sucias <= 0.0:
			_mandar()

func _process(delta: float) -> void:
	if not activa:
		return
	_ver_rayos(delta)
	if estado.alarma:
		_suenan -= delta
		if _suenan <= 0.0:
			_suenan = 1.3
			partida.sonidos.en("alarma", partida.jugador.camara.global_position + Vector3(0, 6, -8))
	if _plano:
		_t_plano += delta
		var k := smoothstep(0.0, 1.0, clampf(_t_plano / maxf(0.1, _plano[4]), 0.0, 1.0))
		var desde: Vector3 = _plano[0].lerp(_plano[2], k)
		var mira: Vector3 = _plano[1].lerp(_plano[3], k)
		if desde.distance_to(mira) > 0.1:
			_camara.global_transform = Transform3D(Basis.looking_at(mira - desde), desde)
		if _t_plano > _plano[4] + 4.0: # por si se perdió el aviso de fin
			ver("fin_plano", [])
	_t_trampas -= delta
	if _t_trampas <= 0.0: # el fuego de las trampas
		_t_trampas = 0.07
		for l in partida.mapa.llamas: # incendios: de adorno
			if randf() < 0.6 and l.distance_to(partida.jugador.camara.global_position) < 50.0:
				partida.efectos.llama(l + Vector3(randf_range(-1.3, 1.3), randf_range(-0.2, 0.3), randf_range(-1.3, 1.3)), randf_range(0.8, 1.7))
		for t in partida.mapa.trampas:
			var c: AABB = t.caja
			if c.get_center().distance_to(partida.local.global_position) > 45.0:
				continue
			if partida.mapa.trampa_prendida(t, partida.tiempo):
				for k in 2:
					partida.efectos.llama(c.position + Vector3(randf() * c.size.x, 0.2, randf() * c.size.z), 0.7)
			elif partida.mapa.trampa_prendida(t, partida.tiempo + 0.7): # avisa con chispas
				partida.efectos.polvo(c.position + Vector3(randf() * c.size.x, 0.1, randf() * c.size.z))

func _input(e: InputEvent) -> void:
	if en_cine and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and not partida.hud.panel_abierto():
		pedir_salto()

func pedir_salto() -> void:
	if partida.red.es_cliente():
		partida.red.saltar_escena.rpc_id(1)
	else:
		saltar = true

func _trampas(_delta: float) -> void:
	if en_cine or Engine.get_physics_frames() % 12 != 0:
		return
	for t in partida.mapa.trampas:
		if partida.mapa.trampa_prendida(t, partida.tiempo):
			for p in partida.peleadores:
				if p.vivo() and t.caja.has_point(p.global_position + Vector3.UP * 0.3):
					p.danar(7, Vector3.ZERO, null, "fuego")
					p.prender(null)

# --- Héroes ---

func heroes() -> Array[Peleador]:
	var l: Array[Peleador] = []
	for i in HEROES:
		if partida.peleadores[i].activo:
			l.append(partida.peleadores[i])
	return l

func es_heroe(p: Peleador) -> bool:
	return activa and partida.peleadores.find(p) < HEROES

func personas() -> int:
	var n := 0
	for i in HEROES:
		n += int(partida.red.es_humano(i))
	return clampi(n, 1, 3)

func cuantos(n: int) -> int:
	return maxi(1, roundi(n * CANTIDAD_POR_PERSONAS[personas()] * nivel().cantidad))

func tanda(n: int) -> int: # cuántos pueden estar peleando a la vez
	return maxi(2, roundi(n * CANTIDAD_POR_PERSONAS[personas()] * nivel().tanda))

func heroe_al_azar() -> Peleador:
	var l := heroes().filter(func(h): return h.vivo())
	return l.pick_random() if l else partida.peleadores[0]

# A quién siguen los bots compañeros: la persona viva más cercana.
func lider(p: Peleador) -> Peleador:
	var mejor: Peleador = null
	for h in heroes():
		if h != p and h.vivo() and partida.es_persona(h) and (mejor == null or h.global_position.distance_to(p.global_position) < mejor.global_position.distance_to(p.global_position)):
			mejor = h
	return mejor

func a_levantar(p: Peleador) -> Peleador:
	var mejor: Peleador = null
	for h in heroes():
		if h != p and not h.vivo() and (mejor == null or partida.es_persona(h)):
			mejor = h
	return mejor

# Quien se cubre un rato se recupera, hasta donde deje la dificultad.
func _curar(i: int, h: Peleador, delta: float) -> void:
	var s := _sanos[i]
	if h.vida < s.get("vida", 0) or h.quema > 0.0:
		s.t = 0.0
	s.vida = h.vida
	s.t = s.get("t", 0.0) + delta
	if s.t > CURA_ESPERA and h.vida < nivel().cura:
		s.t -= 0.12
		h.vida += 1
		s.vida = h.vida

func _cuidar_heroes(delta: float) -> void:
	_t_firmes -= delta
	var guardar := _t_firmes <= 0.0
	if guardar:
		_t_firmes = 0.4
	var en_pie := 0
	for i in HEROES:
		var h := partida.peleadores[i]
		if not h.activo:
			continue
		if h.vivo():
			en_pie += 1
			_curar(i, h, delta)
			if guardar and h.is_on_floor() and h.auto == null and h.estado == Peleador.E.NORMAL and partida.mapa.peligro_en(h.global_position + Vector3.UP * 0.3) == "":
				_firmes[i] = h.global_position
			continue
		if h.t_estado > 1.0 and (h.global_position.y < _firmes[i].y - 6.0 or partida.mapa.peligro_en(h.global_position + Vector3.UP * 0.3) != ""):
			h.global_position = _firmes[i] # cayó donde nadie lo puede ayudar
			h.velocity = Vector3.ZERO
		var ayuda := heroes().any(func(o): return o != h and o.vivo() and o.auto == null and o.estado == Peleador.E.NORMAL and o.global_position.distance_to(h.global_position) < 2.2)
		h.reaparece = clampf(h.reaparece - delta / LEVANTAR, 0.0, 1.0) if ayuda and h.t_estado > 0.8 else minf(1.0, h.reaparece + delta * 0.3)
		if h.reaparece <= 0.0:
			_levantar(h)
			en_pie += 1
	if en_pie:
		_t_caidos = 0.0
		return
	if _t_caidos == 0.0:
		emitir("titulo", ["", "Cayó todo el equipo"])
	_t_caidos += delta
	if _t_caidos > 3.0:
		caidas += 1
		_intento(etapa)

func _levantar(h: Peleador) -> void:
	h.levantar(50)
	partida.sonar("recarga", h.pecho())

# Dónde entra alguien que se suma o reaparece.
func aparicion(p: Peleador) -> Vector3:
	var l := lider(p)
	if l:
		return lugar_libre(l.global_position, 1.5, 4.0)
	return mision.inicio(etapa) if mision else partida.mapa.apariciones[0]

# --- Enemigos ---

func es_actor(p: Peleador) -> bool:
	return activa and p in actores

# Contra quién vale pelear: los vecinos y los que están en escena no cuentan.
func blanco(p: Peleador) -> bool:
	return not (p in actores) and p.rol.get("modo", "") != "vecino"

func vida_de(p: Peleador) -> int:
	if p.rol.has("jefe"):
		return roundi(p.rol.vida * VIDA_POR_PERSONAS[personas()] * nivel().jefe * maxf(0.55, 1.0 - 0.12 * caidas))
	return roundi(p.rol.vida * nivel().vida) if p.rol.has("vida") and p.rol.get("modo", "") != "vecino" else int(p.rol.get("vida", Peleador.VIDA_MAX))

func poner(estilo: String, pos: Vector3, arma := -1, equipo := 2, giro := 0.0) -> Peleador:
	for i in range(HEROES, TODOS):
		var p := partida.peleadores[i]
		if p.activo:
			continue
		p.soltar_ordenes()
		p.poner_estilo(estilo)
		p.equipo = equipo
		p.nombre = Enemigos.nombre(estilo)
		p.activo = true
		p.aparecer(pos)
		p.proteccion = 0.0
		p.giro = giro
		p.rumbo = giro
		p.slots[2] = -1
		p.slot = 1
		if arma < 0:
			arma = p.rol.get("arma", -1)
		if arma >= 0:
			p.recibir_arma(arma, Armas.LISTA[arma].get("cargador", 0), 999, true)
		p.revisar_slot()
		partida.preparar_bot(i)
		partida.red.mandar_plantel()
		return p
	return null

# Personaje para una escena: se queda quieto y nadie lo toca.
func actor(estilo: String, pos: Vector3, giro := 0.0, equipo := 2) -> Peleador:
	var p := poner(estilo, pos, -1, equipo, giro)
	if p:
		actores.append(p)
	return p

func retirar(p: Peleador) -> void:
	if p:
		_retirar(p)

func _retirar(p: Peleador) -> void:
	actores.erase(p)
	if p.activo:
		p.poner_activo(false)

func enemigos() -> Array[Peleador]:
	var l: Array[Peleador] = []
	for i in range(HEROES, TODOS):
		var p := partida.peleadores[i]
		if p.vivo() and p.equipo == 2 and not (p in actores):
			l.append(p)
	return l

# Elige por dónde van a salir: lugares que estén adelante de las personas, no pegados a nadie y, si son varios, para el mismo lado.
func elegir_bocas(puntos: Array, cuantas: int) -> Array:
	var guias := heroes().filter(func(h): return h.vivo() and partida.es_persona(h))
	if guias.is_empty():
		guias = heroes()
	var yo: Vector3 = guias[0].global_position
	for g in guias: # el que va más adelante
		if g.global_position.z < yo.z:
			yo = g.global_position
	var costo := func(q: Vector3) -> float:
		var d := q - yo
		var l := Vector2(d.x, d.z).length()
		return absf(l - 20.0) + (80.0 if l < 9.0 else 0.0) + (40.0 if d.z > 3.0 else 0.0) + absf(d.y) * 4.0
	var orden := puntos.duplicate()
	orden.sort_custom(func(a, b): return costo.call(a) < costo.call(b))
	var elegidas := [orden.pop_front()]
	var frente: Vector3 = (elegidas[0] - yo) * Vector3(1, 0, 1)
	while elegidas.size() < cuantas and orden:
		var mejor = null
		for q in orden:
			var a: float = frente.angle_to((q - yo) * Vector3(1, 0, 1))
			if a < 1.75 and costo.call(q) < 40.0 and (mejor == null or a < frente.angle_to((mejor - yo) * Vector3(1, 0, 1))):
				mejor = q
		if mejor == null:
			break
		elegidas.append(mejor)
		orden.erase(mejor)
	return elegidas

func lejos_de_todos(puntos: Array) -> Vector3:
	var buenos := puntos.filter(func(q): return heroes().all(func(h): return h.global_position.distance_to(q) > 9.0))
	return (buenos if buenos else puntos).pick_random() + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.8, 0.8))

# Un enemigo a pie que quedó lejísimos vuelve cerca, para que nadie tenga que buscarlo.
func _acercar_perdidos() -> void:
	if en_cine or Engine.get_physics_frames() % 60 != 0:
		return
	for p in enemigos():
		var lejos := heroes().all(func(h): return h.global_position.distance_to(p.global_position) > 60.0)
		_t_lejos[p] = _t_lejos.get(p, 0) + 1 if lejos and p.auto == null and p.rol.get("modo", "") != "guardia" else 0
		if _t_lejos[p] > 7:
			_t_lejos[p] = 0
			p.global_position = lugar_libre(heroe_al_azar().global_position, 18.0, 30.0)
			p.velocity = Vector3.ZERO

func cercano(pos: Vector3) -> Peleador:
	var mejor: Peleador = null
	for h in heroes():
		if h.vivo() and (mejor == null or h.global_position.distance_to(pos) < mejor.global_position.distance_to(pos)):
			mejor = h
	return mejor

# --- Sigilo ---

func alertado(p: Peleador) -> bool:
	return estado.alarma or partida.peleadores.find(p) in estado.alertas

# Un guardia los vio o los escuchó: hay un momento para callarlo antes de que suene la alarma.
func vieron(p: Peleador) -> void:
	if alertado(p):
		return
	cambiar("alertas", estado.alertas + [partida.peleadores.find(p)])
	partida.sonar("aviso", p.pecho())
	if _t_visto <= 0.0:
		_t_visto = 2.6

func dar_alarma() -> void:
	if not estado.alarma and estado.sigilo:
		cambiar("alarma", true)
		emitir("titulo", ["", "¡ALARMA!"])

func ruido(autor: Peleador, a: Dictionary) -> void:
	if activa and estado.sigilo and not a.has("silenciosa") and autor.equipo == 1 and not partida.red.es_cliente():
		_oyen(autor.global_position, 26.0)

func _oyen(pos: Vector3, radio: float) -> void:
	for p in enemigos():
		if p.rol.get("modo", "") == "guardia" and p.global_position.distance_to(pos) < radio:
			vieron(p)

# De atrás y sin que lo haya visto: cae de un golpe.
func por_sorpresa(autor: Peleador, p: Peleador) -> bool:
	return estado.sigilo and p.rol.get("modo", "") == "guardia" and not alertado(p) and (Basis(Vector3.UP, p.giro) * Vector3.FORWARD).dot((autor.global_position - p.global_position).normalized()) < 0.25

# --- Máquinas ---

func _armar_maquinas() -> void:
	for q in maquinas:
		if is_instance_valid(q):
			q.free()
	maquinas.clear()
	for d in partida.mapa.maquinas if activa else []:
		var q := Maquina.new()
		q.partida = partida
		q.id = maquinas.size()
		q.armar(d)
		if d.has("en"):
			q.auto = partida.autos[d.en]
			q.auto.add_child(q)
			q.auto.add_collision_exception_with(q)
		else:
			partida.mapa.add_child(q)
		maquinas.append(q)

func maquinas_cambiaron() -> void:
	for q in maquinas:
		estado.maquinas[q.id] = q.vida
	if _sucias <= 0.0:
		_sucias = 0.15

func toco_maquina(autor: Peleador, rota: bool) -> void:
	if autor == partida.local:
		partida.hud.acierto(false, rota)

func destapar(cuales: Array) -> void:
	cambiar("tapadas", estado.tapadas.filter(func(x): return not x in cuales))

func explotar(pos: Vector3, radio: float, dano: int, autor: Peleador) -> void:
	if not activa or partida.red.es_cliente():
		return
	if estado.sigilo and (autor == null or autor.equipo == 1):
		_oyen(pos, 34.0)
	for q in maquinas:
		if not q.sana() or q.tapada or (autor and autor.equipo == 2):
			continue
		var l := q.global_transform.affine_inverse() * pos
		var d := l.distance_to(l.clamp(Vector3(-q.tam.x, 0, -q.tam.z) * Vector3(0.5, 1, 0.5), Vector3(q.tam.x * 0.5, q.tam.y, q.tam.z * 0.5)))
		if d < radio:
			q.danar(ceili(dano * (1.0 - d / radio)), autor)

func pegar_maquina(p: Peleador, dir: Vector3, alcance: float, dano: int) -> void:
	for q in maquinas:
		if q.sana():
			var l := q.global_transform.affine_inverse() * p.pecho()
			var d := q.global_transform * l.clamp(Vector3(-q.tam.x * 0.5, 0, -q.tam.z * 0.5), Vector3(q.tam.x * 0.5, q.tam.y, q.tam.z * 0.5)) - p.pecho()
			if d.length() < alcance and (d.length() < 0.6 or dir.dot(d.normalized()) > 0.3):
				partida.golpe(p.pecho() + d, false)
				q.danar(dano, p)

# Máquina a la vista para que le tiren los bots.
func maquina_para(p: Peleador) -> Maquina:
	var mejor: Maquina = null
	for q in maquinas:
		if q.sana() and not q.tapada and q.centro().distance_to(p.global_position) < (260.0 if p.artilla() else 48.0) and (mejor == null or q.centro().distance_to(p.global_position) < mejor.centro().distance_to(p.global_position)):
			mejor = q
	return mejor

# Tiro de algo que no es un peleador (una torreta, un helicóptero jefe). Contra un vehículo, le pega al vehículo.
func tirar(desde: Vector3, meta: Vector3, dano: int, sin: Array[RID], error := 0.03) -> void:
	var d := meta - desde
	d += Vector3(randfn(0, error), randfn(0, error * 0.6), randfn(0, error)) * d.length()
	var q := PhysicsRayQueryParameters3D.create(desde, desde + d * 1.15, 1 | 4, sin)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	var fin: Vector3 = r.position if r else q.to
	var real := maxi(1, roundi(dano * nivel().dano))
	for h in heroes():
		if h.vivo() and not h.adentro():
			var c := Geometry3D.get_closest_points_between_segments(desde, fin, h.global_position + Vector3.UP * 0.3, h.global_position + Vector3.UP * h.alto())
			if c[0].distance_to(c[1]) < 0.45:
				fin = c[0]
				r = {}
				h.danar(real, Vector3.ZERO, null, "bala")
				break
	if r and r.collider is Auto and r.collider.conductor in heroes():
		r.collider.danar(real, null)
	emitir("tiro", [desde, fin])

func bomba(pos: Vector3, radio: float, seg: float, dano: int) -> void:
	marcar(pos, radio, seg)
	var m := mision
	await get_tree().create_timer(seg, false, true).timeout
	if is_instance_valid(m) and m == mision and not en_cine:
		partida.explotar(pos + Vector3.UP * 0.4, radio, dano, null, 0.9)

# --- Láser de los jefes ---

func _prender_rayo(p: Peleador, seg: float) -> void:
	var m := Util.caja(self, Vector3.ONE, Vector3.ZERO, Color(1.0, 0.2, 0.15), true)
	m.top_level = true
	_rayos.append({"p": p, "t": seg, "malla": m})
	partida.sonidos.en("laser", p.pecho())

func recta_rayo(p: Peleador) -> Array:
	var desde := p.pecho()
	var hacia := Basis.from_euler(Vector3(p.inclinacion, p.giro, 0)) * Vector3.FORWARD
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(desde, desde + hacia * 60.0, 1))
	return [desde, r.position if r else desde + hacia * 60.0]

func _ver_rayos(delta: float) -> void:
	for r in _rayos.duplicate():
		r.t -= delta
		if r.t <= 0.0 or not r.p.vivo():
			r.malla.queue_free()
			_rayos.erase(r)
			continue
		var x := recta_rayo(r.p)
		var d: Vector3 = x[1] - x[0]
		if d.length() < 0.2:
			continue
		var g := randf_range(0.2, 0.34)
		r.malla.global_transform = Transform3D(Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.98 else Vector3.RIGHT) * Basis.from_scale(Vector3(g, g, d.length())), x[0] + d * 0.5)
		partida.efectos.polvo(x[1])

# --- Lo que usan los jefes ---

func piso(p: Vector3) -> Vector3:
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.2, p + Vector3.DOWN * 20.0, 1))
	return r.position if r else p

func marcar(pos: Vector3, radio: float, seg: float) -> void:
	emitir("marca", [pos, radio, seg])

func humo(pos: Vector3) -> void:
	emitir("humo", [pos])

func golpear_area(autor: Peleador, pos: Vector3, radio: float, dano: int) -> void:
	partida.golpe(pos + Vector3.UP * 0.3, true)
	partida.sonar("derrumbe", pos)
	partida.rompibles.explotar(pos + Vector3.UP * 0.5, radio, dano * 2, autor)
	for h in heroes():
		var d := h.global_position - pos
		if h.vivo() and Vector2(d.x, d.z).length() < radio and absf(d.y) < 1.6:
			var fuera := Vector3(d.x, 0, d.z).normalized()
			if h.danar(dano, fuera * 5.0, autor, "explosion") and h.vivo():
				h.derribar(fuera * 8.0 + Vector3.UP * 6.0)

func puede_invocar() -> bool:
	return enemigos().size() < 5

func invocar(quien: String, n: int) -> void:
	for k in cuantos(n):
		var pos := lugar_libre(heroe_al_azar().global_position, 7.0, 13.0)
		if poner(quien, pos, Armas.PISTOLA if Enemigos.rol(quien).modo == "tirador" else -1):
			humo(pos)

# Algunos enemigos hacen algo al caer.
func murio(p: Peleador) -> void:
	if activa and p.rol.has("papelitos"):
		for k in 12:
			partida.efectos.confeti(p.pecho(), p.pecho() + Vector3(randf_range(-3, 3), randf_range(1, 4), randf_range(-3, 3)))
	if activa and p.rol.has("revienta") and not partida.red.es_cliente():
		bomba(piso(p.global_position), 3.4, 0.7, 30)
		partida.rompibles._poner_zona(p.global_position + Vector3.UP * 0.3, 2.0, Rompibles.Z.ACIDO, null, 5.0)

func cambio_fase(p: Peleador, _fase: int) -> void:
	emitir("titulo", ["", p.nombre + " se enfureció"])

func lugar_libre(centro: Vector3, mini_: float, maxi_: float) -> Vector3:
	var espacio := get_world_3d().direct_space_state
	for k in 24:
		var g := randf() * TAU
		var p := centro + Vector3(cos(g), 0, sin(g)) * randf_range(mini_, maxi_)
		if not partida.mapa.zona.grow(-1.0).has_point(Vector2(p.x, p.z)):
			continue
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.5, p + Vector3.DOWN * 3.0, 1))
		if r.is_empty() or r.normal.y < 0.7 or absf(r.position.y - centro.y) > 1.5 or partida.mapa.peligro_en(r.position + Vector3.UP * 0.3) != "":
			continue
		if espacio.intersect_ray(PhysicsRayQueryParameters3D.create(centro + Vector3.UP * 1.2, r.position + Vector3.UP * 1.2, 1)).is_empty(): # del mismo lado de las paredes
			return r.position + Vector3.UP * 0.05
	return centro + Vector3.UP * 0.05
