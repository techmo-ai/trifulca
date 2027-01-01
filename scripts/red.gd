class_name Red
extends Node
# Online: el servidor simula todo; los clientes mandan órdenes y reciben fotos del estado.
# - El jugador propio se predice en su PC y se corrige con la respuesta del servidor.
# - Los demás se dibujan un poco en el pasado, interpolando entre dos fotos.
# Si cambia el formato de los mensajes, subir PROTOCOLO: así no se mezclan versiones.
const PROTOCOLO := 26
const PUERTO := 7777
const RETRASO := 0.1 # segundos hacia atrás con que se ve a los demás
const POR_PELEADOR := 25
const POR_AUTO := 14
const GENERAL := 3 # tiempo, terminada y mapa
const POR_MISIL := 8
const TIRON := 2.5 # error en metros a partir del cual se corrige de golpe
enum Modo { LOCAL, SERVIDOR, CLIENTE }

var partida: Partida
var puerta := Puerta.new()
var encuentro := Encuentro.new()
var modo := Modo.LOCAL
var dedicado := false
var latencia := 0
var ultimo_error := 0.0
var _nombre := ""
var _usado := "" # código con que se entró a la partida de otro
# Servidor
var _lugar_de := {} # id de red -> número de peleador
var _datos := {} # id de red -> Dictionary con cola, crédito y contadores
var _tic := 0
# Cliente
var _yo := -1
var _seq := 0
# Lugar -> lo de cada peleador de esta PC. historia: número de orden -> posición predicha. arriba: número de orden ->
# [vehículo, posición vista desde él]. impuestos: último cambio de estado que mandó el servidor. distinto: fotos seguidas
# en que el poder no coincide. cuentas: cuántas veces apretó cada cosa de TOQUES.
var _mios := {}
const TOQUES := ["saltar", "rodar", "pide_recargar", "pide_auto", "pide_soltar", "pide_gancho", "pide_morir", "pide_baile"]
const PASADO := 0.4 # cuánto retrocede el servidor, como máximo, para juzgar un tiro
var _pasado: Array[Dictionary] = [] # posiciones recientes: {t, pos}
var _pidio := 0.0 # segundos desde que apretó E
var _fotos: Array[Dictionary] = []
var _reloj := 0.0
var _espera_conexion := 0.0

func _ready() -> void:
	add_child(puerta)
	encuentro.red = self
	add_child(encuentro)
	puerta.lista.connect(func(estado, _ip):
		encuentro.router_abierto = estado == Puerta.Estado.ABIERTA
		encuentro.cambio.emit())
	process_physics_priority = -10 # antes que los peleadores
	process_priority = -5 # y antes que los vehículos
	multiplayer.peer_disconnected.connect(_se_fue)
	multiplayer.peer_connected.connect(_sin_freno)
	multiplayer.connected_to_server.connect(func(): saludar.rpc_id(1, PROTOCOLO, _nombre, partida.plantel[0].estilo))
	multiplayer.connection_failed.connect(func(): if not encuentro.probando: salir("No se pudo conectar. Revisa la dirección y que el servidor esté abierto."))
	multiplayer.server_disconnected.connect(func(): salir("Se cortó la conexión con el servidor."))

func es_cliente() -> bool:
	return modo == Modo.CLIENTE

func en_linea() -> bool:
	return modo != Modo.LOCAL

func es_humano(i: int) -> bool:
	match modo:
		Modo.LOCAL: return i == 0 or partida.extras.has(i)
		Modo.SERVIDOR: return (i == 0 and not dedicado) or partida.extras.has(i) or _lugar_de.values().has(i) or _datos.values().any(func(d): return d.extras.has(i))
	return true # en el cliente ningún bot piensa

func limpiar_nombre(n: String) -> String:
	n = n.strip_edges().strip_escapes().left(12)
	return n if n else "Jugador"

# --- Abrir, unirse y salir ---

func crear(nombre: String, solo_servidor := false, puerto := PUERTO) -> String:
	salir()
	var par := ENetMultiplayerPeer.new()
	if par.create_server(puerto, Partida.LUGARES) != OK:
		return "No se pudo abrir el puerto UDP %d. ¿Ya hay otro servidor abierto?" % puerto
	multiplayer.multiplayer_peer = par
	modo = Modo.SERVIDOR
	dedicado = solo_servidor
	partida.jugador.set_physics_process(not dedicado)
	partida.nombres_iniciales()
	if not dedicado:
		partida.local.nombre = limpiar_nombre(nombre)
	partida.acomodar_extras()
	partida.repartir()
	if partida.campana.activa: # sigue la misma etapa, ahora en línea
		partida.campana._intento(partida.campana.etapa)
	else:
		partida.reiniciar()
	partida.pausar_bots(false)
	return ""

func unirse(direccion: String, nombre: String, puerto := PUERTO) -> String:
	salir()
	_usado = ""
	if Puerta.es_codigo(direccion):
		_usado = Puerta.prolijo(direccion)
		_nombre = limpiar_nombre(nombre)
		_entrar(direccion)
		return ""
	if direccion.strip_edges() and not direccion.contains(".") and not direccion.contains(":") and direccion.strip_edges() != "localhost":
		return "Ese código no es correcto. Revisa que esté bien copiado: son 10 letras y números."
	var par := ENetMultiplayerPeer.new()
	if direccion.strip_edges() == "" or par.create_client(direccion.strip_edges(), puerto) != OK:
		return "Dirección no válida."
	_nombre = limpiar_nombre(nombre)
	multiplayer.multiplayer_peer = par
	_espera_conexion = 8.0
	return ""

# Abre la partida para que entren desde cualquier lado. Primero averigua cómo se ve esta PC: el puerto tiene que estar libre.
func abrir(nombre: String, codigo: String) -> String:
	salir()
	var visto := await encuentro.medir(PUERTO)
	var error := crear(nombre)
	if error == "":
		encuentro.recibir(visto, codigo)
		puerta.abrir(PUERTO)
	return error

func _entrar(codigo: String) -> void:
	var error := await encuentro.entrar(codigo, func(t): partida.hud.menu.online(t))
	if error:
		salir()
		partida.hud.abrir_menu(error)
	elif multiplayer.multiplayer_peer is ENetMultiplayerPeer and modo == Modo.LOCAL:
		_espera_conexion = 8.0

func conexion() -> ENetConnection:
	var par := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	return par.host if par and modo == Modo.SERVIDOR else null

func probar(ip: String, puerto: int, desde: int) -> ENetMultiplayerPeer:
	var par := ENetMultiplayerPeer.new()
	if par.create_client(ip, puerto, 0, 0, 0, desde) != OK:
		return null
	multiplayer.multiplayer_peer = par
	return par

func soltar() -> void:
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()

func salir(motivo := "") -> void:
	var estaba := en_linea()
	puerta.cerrar()
	encuentro.cerrar()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	modo = Modo.LOCAL
	dedicado = false
	_espera_conexion = 0.0
	_lugar_de.clear()
	_datos.clear()
	_yo = -1
	_mios.clear()
	partida.extras.clear()
	_fotos.clear()
	_pasado.clear()
	if estaba:
		for p in partida.peleadores:
			p.auto = null
			p.externo = false
		for a in partida.autos:
			a.conductor = null
			a.pasajeros.fill(null)
			a.set_physics_process(true)
		partida.jugador.set_physics_process(true)
		partida.nombres_iniciales()
		partida.elegir_local(0)
		if partida.campana.activa:
			if partida.campana.mision:
				partida.campana.salir()
			else:
				partida.poner_mapa(1)
		partida.repartir()
		partida.reiniciar()
		partida.pausar_bots(true)
	partida.acomodar_extras()
	if motivo:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		partida.hud.abrir_menu(motivo)

# --- Entrada de jugadores ---

@rpc("any_peer", "reliable")
func saludar(protocolo: int, nombre: String, estilo: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if modo != Modo.SERVIDOR or _lugar_de.has(id):
		return
	var lugar := partida.lugar_libre()
	if protocolo != PROTOCOLO:
		_rechazar(id, "Tu versión del juego es distinta a la del servidor. Descarguen los dos la última.")
		return
	if lugar < 0:
		_rechazar(id, "El equipo de la campaña ya tiene 3 personas." if partida.campana.activa else "La partida está llena.")
		return
	_lugar_de[id] = lugar
	_datos[id] = {"cola": [], "credito": 4.0, "seq": 0, "extras": [], "cuentas": [_ceros()]}
	var p := partida.peleadores[lugar]
	if p.auto:
		p.auto.bajar(p)
	p.nombre = limpiar_nombre(nombre)
	p.poner_estilo("B" if partida.campana.activa and estilo == "P8" else estilo)
	p.externo = true
	if partida.campana.activa:
		p.equipo = 1
	p.bajas = 0
	p.soltar_ordenes()
	partida.repartir()
	p.poner_activo(true)
	partida.pausar_bots(false)
	bienvenida.rpc_id(id, lugar, partida.numero_mapa)
	rompibles.rpc_id(id, partida.rompibles.empaquetar(), partida.rompibles.empaquetar_zonas())
	objetos.rpc_id(id, partida.objetos.empaquetar())
	campana_estado.rpc_id(id, partida.campana.para_mandar())
	campana_evento.rpc_id(id, "sorpresa", [partida.sorpresa.cual])
	mandar_plantel()
	partida.avisar("%s entró a la partida" % p.nombre, 3.0)
	print("Entró %s (lugar %d)" % [p.nombre, lugar])

func _rechazar(id: int, motivo: String) -> void:
	rechazo.rpc_id(id, motivo)
	await get_tree().create_timer(1.0).timeout
	if modo == Modo.SERVIDOR and multiplayer.get_peers().has(id):
		multiplayer.multiplayer_peer.disconnect_peer(id)

# Si la demora pega un salto, ENet empieza a tirar paquetes a propósito, a veces todos, y se ve a los tirones.
# Lo que se manda es poco y parejo: que nunca lo haga. (El tercer número es cuánto afloja en cada salto.)
func _sin_freno(id: int) -> void:
	var red := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	var otro := red.get_peer(id) if red and (modo == Modo.SERVIDOR or id == 1) else null
	if otro:
		otro.throttle_configure(5000, ENetPacketPeer.PACKET_THROTTLE_SCALE, 0)

func _se_fue(id: int) -> void:
	if modo != Modo.SERVIDOR or not _lugar_de.has(id):
		return
	var i: int = _lugar_de[id]
	_soltar_extras(id, 0)
	_lugar_de.erase(id)
	_datos.erase(id)
	var p := partida.peleadores[i]
	partida.avisar("%s salió de la partida" % p.nombre, 3.0)
	print("Salió %s" % p.nombre)
	if p.auto:
		p.auto.bajar(p)
	p.externo = false
	p.soltar_ordenes()
	partida.vestir(i)
	partida.repartir()
	partida.pausar_bots(false)
	mandar_plantel()

# Quién es quién: nombre, personaje y equipo de cada lugar.
func mandar_plantel() -> void:
	if modo != Modo.SERVIDOR:
		return
	var nombres := PackedStringArray()
	var estilos := PackedStringArray()
	var equipos := PackedByteArray()
	for p in partida.peleadores:
		nombres.append(p.nombre)
		estilos.append(p.estilo)
		equipos.append(p.equipo)
	plantel.rpc(nombres, estilos, equipos, partida.con_equipos)

@rpc("any_peer", "reliable")
func pedir_cambio(estilo: String, equipo: int, cual := 0) -> void:
	var id := multiplayer.get_remote_sender_id()
	if modo != Modo.SERVIDOR or not _lugar_de.has(id):
		return
	var suyos: Array = [_lugar_de[id]] + _datos[id].extras
	if cual < 0 or cual >= suyos.size():
		return
	var p := partida.peleadores[suyos[cual]]
	if Partida.PERSONAJES.has(estilo) and not (partida.campana.activa and estilo == "P8"):
		p.poner_estilo(estilo)
	p.equipo = 1 if partida.campana.activa else clampi(equipo, 1, 2)
	mandar_plantel()

func _ceros() -> PackedByteArray:
	var c := PackedByteArray()
	c.resize(TOQUES.size())
	return c

# De costado, una PC puede traer hasta tres jugadores: acá pide lugar para los otros dos.
@rpc("any_peer", "reliable")
func pedir_extras(estilos: PackedStringArray) -> void:
	var id := multiplayer.get_remote_sender_id()
	if modo != Modo.SERVIDOR or not _lugar_de.has(id) or estilos.size() > Costado.MAXIMO - 1:
		return
	var cuantos := estilos.size() if partida.mapa.costado else 0
	_soltar_extras(id, cuantos)
	var d: Dictionary = _datos[id]
	while d.extras.size() < cuantos:
		var i := partida.lugar_libre()
		if i < 0:
			break
		var p := partida.peleadores[i]
		p.nombre = "%s %d" % [partida.peleadores[_lugar_de[id]].nombre.left(10), d.extras.size() + 2]
		p.poner_estilo(estilos[d.extras.size()] if Partida.PERSONAJES.has(estilos[d.extras.size()]) else p.estilo)
		p.equipo = partida.peleadores[_lugar_de[id]].equipo
		p.externo = true
		p.bajas = 0
		p.soltar_ordenes()
		d.extras.append(i)
		partida.repartir()
	for k in d.extras.size():
		d.cuentas[k + 1] = PackedByteArray()
	partida.pausar_bots(false)
	tus_extras.rpc_id(id, PackedByteArray(d.extras))
	mandar_plantel()

func _soltar_extras(id: int, quedan: int) -> void:
	var d: Dictionary = _datos[id]
	var antes: int = d.extras.size()
	while d.extras.size() > quedan:
		var i: int = d.extras.pop_back()
		partida.peleadores[i].externo = false
		partida.peleadores[i].soltar_ordenes()
		partida.vestir(i)
	d.cuentas.resize(1)
	for k in quedan:
		d.cuentas.append(PackedByteArray())
	if antes != d.extras.size():
		partida.repartir()

@rpc("authority", "reliable")
func tus_extras(cuales: PackedByteArray) -> void:
	if modo != Modo.CLIENTE:
		return
	partida.extras.clear()
	for i in cuales:
		if i < partida.peleadores.size() and i != _yo:
			partida.extras.append(i)
	for k: int in _mios.keys():
		if k != _yo:
			_mios.erase(k)
	for i in partida.peleadores.size():
		partida.peleadores[i].externo = not partida.es_mio(partida.peleadores[i])
	if partida.mapa.costado and cuales.size() < partida.en_casa - 1:
		partida.hud.aviso("No hay lugar para todos: saquen algún bot", 4.0)
	partida.hud.menu.ver()

@rpc("authority", "reliable")
func rechazo(motivo: String) -> void:
	salir.call_deferred(motivo)

@rpc("authority", "reliable")
func bienvenida(lugar: int, numero: int) -> void:
	modo = Modo.CLIENTE
	partida.poner_mapa(numero)
	_espera_conexion = 0.0
	_yo = lugar
	_seq = 0
	_mios.clear()
	partida.pausar_bots(true)
	for i in partida.peleadores.size():
		partida.peleadores[i].externo = i != lugar
	partida.elegir_local(lugar)
	partida.jugar()

@rpc("authority", "reliable")
func plantel(nombres: PackedStringArray, estilos: PackedStringArray, equipos: PackedByteArray, por_equipos: bool) -> void:
	if modo != Modo.CLIENTE or estilos.size() != nombres.size() or equipos.size() != nombres.size():
		return
	partida.con_equipos = por_equipos
	for i in mini(nombres.size(), partida.peleadores.size()):
		var p := partida.peleadores[i]
		p.nombre = nombres[i]
		p.poner_estilo(estilos[i])
		p.equipo = clampi(equipos[i], 1, 2)
	partida.hud.ver_plantel()
	partida.hud.menu.recordar(_usado, nombres[0])

@rpc("authority", "reliable")
func aviso(texto: String, segundos: float) -> void:
	partida.hud.aviso(texto, segundos)

@rpc("authority", "reliable")
func baja(autor: int, victima: int, causa: int) -> void:
	partida.hud.baja(partida.peleadores[autor].nombre if autor >= 0 else "", partida.peleadores[victima].nombre, causa)
	partida.sonidos.baja(partida.peleadores[autor] if autor >= 0 else null, partida.peleadores[victima])

@rpc("authority", "reliable")
func premios(lista: Array) -> void:
	partida.hud.premios(lista)

@rpc("authority", "reliable")
func risa(quien: int, causa: int) -> void:
	if quien >= 0 and quien < partida.peleadores.size():
		partida.ver_risa(partida.peleadores[quien], causa)

# --- Efectos: el que ataca ya los vio en su pantalla ---

func difundir_ataque(p: Peleador, desde: Vector3, hasta: PackedVector3Array) -> void:
	if modo != Modo.SERVIDOR:
		return
	var i := partida.peleadores.find(p)
	for id in _lugar_de:
		if _lugar_de[id] != i:
			ataque.rpc_id(id, i, desde, hasta)

@rpc("authority", "unreliable")
func ataque(i: int, desde: Vector3, hasta: PackedVector3Array) -> void:
	var p := partida.peleadores[i]
	var a := Armas.LISTA[p.arma]
	if p.poder:
		p._t_poder = 0.0
		p._t_tiro = 0.0
		for fin in hasta:
			p._hasta = fin # de dónde se cuelga el Boleador
			Poderes.ver(p, desde, fin)
		partida.sonidos.en(["", "gancho", "laser", "derrumbe", "aire"][p.poder], desde)
		return
	for fin in hasta:
		if a.has("fuego") and not p.pilotea():
			partida.efectos.fuego(desde, fin)
		elif a.has("pulso"):
			partida.efectos.pulso(desde, fin)
		elif a.has("confeti"):
			partida.efectos.confeti(desde, fin)
		else:
			partida.efectos.disparo(desde, fin)
	p._t_tiro = 0.0
	partida.sonidos.en("minigun" if p.pilotea() or p.artilla() else ("pistola" if a.melee else a.sonido), desde)

@rpc("authority", "unreliable")
func golpe(pos: Vector3, fuerte: bool) -> void:
	partida.ver_golpe(pos, fuerte)

@rpc("authority", "reliable")
func explosion(pos: Vector3, escala: float) -> void:
	partida.ver_explosion(pos, escala)

@rpc("authority", "unreliable")
func sonar(nombre: String, pos: Vector3) -> void:
	if Sonidos.LISTA.has(nombre):
		partida.sonidos.en(nombre, pos)

@rpc("authority", "reliable")
func objetos(f: PackedFloat32Array) -> void:
	if modo == Modo.CLIENTE:
		partida.objetos.desempaquetar(f)

# --- Campaña ---

@rpc("authority", "reliable")
func campana_estado(d: Dictionary) -> void:
	if modo == Modo.CLIENTE:
		partida.campana.recibir(d)

@rpc("authority", "reliable")
func campana_evento(que: String, datos: Array) -> void:
	if modo == Modo.CLIENTE:
		partida.campana.ver(que, datos)

@rpc("any_peer", "reliable")
func saltar_escena() -> void:
	if modo == Modo.SERVIDOR and _lugar_de.has(multiplayer.get_remote_sender_id()):
		partida.campana.saltar = true

# Pasa a todas las personas a los primeros lugares, para que formen el equipo de la campaña.
func acomodar(cupos: int) -> String:
	if modo != Modo.SERVIDOR:
		return ""
	if _lugar_de.size() + int(not dedicado) > cupos:
		return "La campaña es para %d personas como máximo, y hay más en la partida." % cupos
	for id in _lugar_de:
		var i: int = _lugar_de[id]
		if i < cupos:
			continue
		for k in cupos:
			if not es_humano(k):
				var viejo := partida.peleadores[i]
				var p := partida.peleadores[k]
				if viejo.auto:
					viejo.auto.bajar(viejo)
				_lugar_de[id] = k
				p.nombre = viejo.nombre
				p.poner_estilo(viejo.estilo)
				p.externo = true
				p.soltar_ordenes()
				viejo.externo = false
				viejo.soltar_ordenes()
				partida.vestir(i)
				_datos[id].seq = 0
				_datos[id].cuentas[0] = _ceros()
				_datos[id].cola.clear()
				_datos[id].erase("previa")
				bienvenida.rpc_id(id, k, partida.numero_mapa)
				break
	mandar_plantel()
	return ""

# --- Mapa y cosas que se rompen ---

@rpc("authority", "reliable")
func mapa(i: int) -> void:
	if modo == Modo.CLIENTE:
		_fotos.clear()
		partida.poner_mapa(i)

@rpc("authority", "reliable")
func rompibles(f: PackedFloat32Array, z: PackedFloat32Array) -> void:
	if modo == Modo.CLIENTE:
		partida.rompibles.desempaquetar(f)
		partida.rompibles.desempaquetar_zonas(z)

@rpc("authority", "reliable")
func rotura(id: int, dir: Vector3, lado: int) -> void:
	partida.rompibles.ver_rotura(id, dir, lado)

@rpc("authority", "reliable")
func vuelve(id: int) -> void:
	if id >= 0 and id < partida.rompibles.piezas.size():
		partida.rompibles.volver(id)

@rpc("authority", "unreliable")
func grieta(id: int, donde: Vector3, normal: Vector3, vida: float) -> void:
	partida.rompibles.ver_grieta(id, donde, normal, vida)

@rpc("authority", "unreliable_ordered")
func mueven(f: PackedFloat32Array) -> void:
	for i in range(0, f.size() - 3, 4):
		partida.rompibles.mover_a(int(f[i]), Vector3(f[i + 1], f[i + 2], f[i + 3]), false)

@rpc("authority", "reliable")
func quieta(id: int, pos: Vector3) -> void:
	partida.rompibles.mover_a(id, pos, true)

@rpc("authority", "unreliable")
func balanceo(id: int, golpe_: Vector2) -> void:
	partida.rompibles.balancear(id, golpe_)

@rpc("authority", "reliable")
func zonas(f: PackedFloat32Array) -> void:
	if modo == Modo.CLIENTE:
		partida.rompibles.desempaquetar_zonas(f)

func avisar_acierto(tirador: int, cabeza: bool, mato: bool, victima: int) -> void:
	for id in _lugar_de:
		if _lugar_de[id] == tirador:
			acierto.rpc_id(id, cabeza, mato, victima)

@rpc("authority", "unreliable")
func acierto(cabeza: bool, mato: bool, victima: int) -> void:
	if victima < 0:
		partida.hud.acierto(cabeza, mato)
		return
	partida.ver_acierto(cabeza, mato, partida.peleadores[clampi(victima, 0, partida.peleadores.size() - 1)])

# Dónde estaba "o" en la pantalla de quien dispara. Sin esto, online hay que tirar adelantado.
func posicion_vista(tirador: Peleador, o: Peleador) -> Vector3:
	if modo != Modo.SERVIDOR or _pasado.is_empty():
		return o.global_position
	var t := -1.0
	for id in _lugar_de:
		if partida.peleadores[_lugar_de[id]] == tirador:
			t = _datos[id].get("vista", -1.0)
	var ahora: float = _pasado.back().t
	if t < 0.0 or t >= ahora:
		return o.global_position
	t = maxf(t, ahora - PASADO)
	var i := partida.peleadores.find(o)
	for k in range(_pasado.size() - 1, 0, -1):
		if _pasado[k - 1].t <= t:
			var a: Vector3 = _pasado[k - 1].pos[i]
			var b: Vector3 = _pasado[k].pos[i]
			if a.distance_to(b) > 2.0: # reapareció
				return o.global_position
			return a.lerp(b, (t - _pasado[k - 1].t) / maxf(0.001, _pasado[k].t - _pasado[k - 1].t))
	return o.global_position

func _anotar_posiciones() -> void:
	var pos := PackedVector3Array()
	for p in partida.peleadores:
		pos.append(p.global_position)
	_pasado.append({"t": _tic / float(Engine.physics_ticks_per_second), "pos": pos})
	if _pasado.size() > 30:
		_pasado.pop_front()

func avisar_dolor(victima: int, desde: Vector3) -> void:
	for id in _lugar_de:
		if _lugar_de[id] == victima:
			dolor.rpc_id(id, desde)

@rpc("authority", "unreliable")
func dolor(desde: Vector3) -> void:
	partida.hud.dolor(desde)

# --- Órdenes: cliente -> servidor, una por tic de física ---

@rpc("any_peer", "unreliable_ordered")
func orden(seq: int, n: PackedFloat32Array, botones: PackedInt32Array, contadores: PackedByteArray, vista: float) -> void:
	var id := multiplayer.get_remote_sender_id()
	if modo != Modo.SERVIDOR or not _datos.has(id) or botones.is_empty() or botones.size() > Costado.MAXIMO or n.size() != 7 * botones.size() or contadores.size() != TOQUES.size() * botones.size() or not is_finite(vista):
		return
	for v in n:
		if not is_finite(v) or absf(v) > 10000.0:
			return
	var cola: Array = _datos[id].cola
	var ultima: int = cola.back().seq if cola else _datos[id].seq
	if seq <= ultima:
		return
	var o := {"seq": seq, "n": n, "botones": botones, "contadores": contadores, "vista": vista}
	# Si se perdió algún paquete, repite la orden anterior en su lugar. Sin eso el servidor se saltea
	# esos pasos, queda atrás y al jugador se lo corrige de un tirón.
	if _datos[id].has("previa"):
		for s in range(maxi(ultima + 1, seq - 8), seq):
			var falta: Dictionary = _datos[id].previa.duplicate()
			falta.seq = s
			cola.append(falta)
	_datos[id].previa = o
	cola.append(o)
	while cola.size() > 12:
		cola.pop_front()

func _aplicar(p: Peleador, d: Dictionary, o: Dictionary, k := 0) -> void:
	var n: PackedFloat32Array = o.n.slice(k * 7, k * 7 + 7)
	var b: int = o.botones[k]
	p.mover = Vector2(n[0], n[1]).limit_length(1.5)
	p.giro = n[2]
	p.inclinacion = clampf(n[3], -1.3, 1.3)
	p.punto_mira = Vector3(n[4], n[5], n[6])
	p.correr = b & 1
	p.atacar = b & 2 and not partida.terminada
	p.apuntar = b & 4
	p.freno = b & 8
	p.agachar = b & 128
	p.elegir_slot((b >> 4) & 7)
	# Contadores en lugar de "apretó la tecla": si se pierde un paquete, el siguiente lo trae igual.
	var c: PackedByteArray = o.contadores.slice(k * TOQUES.size(), (k + 1) * TOQUES.size())
	if d.cuentas[k].is_empty(): # recién llegado: arranca de lo que ya venía contando
		d.cuentas[k] = c
	for t in TOQUES.size():
		p.set(TOQUES[t], c[t] != d.cuentas[k][t])
	d.cuentas[k] = c

func _physics_process(delta: float) -> void:
	if _espera_conexion > 0.0:
		_espera_conexion -= delta
		if _espera_conexion <= 0.0:
			salir("El servidor no respondió. Revisa la dirección, el puerto y el firewall.")
			return
	if modo == Modo.SERVIDOR:
		_tic += 1
		_anotar_posiciones()
		if _tic % 2 == 0:
			_mandar_foto()
		for id in _datos:
			var d: Dictionary = _datos[id]
			var p := partida.peleadores[_lugar_de[id]]
			# El crédito impide moverse más rápido mandando órdenes de más.
			d.credito = minf(d.credito + 1.0, 8.0)
			var pasos := 2 if d.cola.size() > 3 else 1
			while pasos > 0 and d.credito >= 1.0 and d.cola:
				var o: Dictionary = d.cola.pop_front()
				d.seq = o.seq
				d.vista = o.vista
				_aplicar(p, d, o)
				p.paso(delta)
				for k in d.extras.size(): # los que comparten esa PC
					var q := partida.peleadores[d.extras[k]]
					if o.botones.size() > k + 1:
						_aplicar(q, d, o, k + 1)
					q.paso(delta)
				d.credito -= 1.0
				pasos -= 1
	elif modo == Modo.CLIENTE:
		_mandar_orden()

func _mandar_orden() -> void:
	var p := partida.local
	var m := _mio(_yo)
	_seq += 1
	_anotar(m, p)
	_contar(m, p)
	p.pide_auto = false # subir y bajar lo decide el servidor
	var n := _numeros(p)
	var botones := PackedInt32Array([_botones(p)])
	var contadores: PackedByteArray = m.cuentas.duplicate()
	for i in partida.extras:
		var q := partida.peleadores[i]
		var suyo := _mio(i)
		_anotar(suyo, q)
		_contar(suyo, q)
		q.pide_auto = false
		n.append_array(_numeros(q))
		botones.append(_botones(q))
		contadores.append_array(suyo.cuentas)
	orden.rpc_id(1, _seq, n, botones, contadores, _reloj - RETRASO)

# Lo que se guarda de cada peleador que maneja esta PC, para predecirlo y corregirlo.
func _mio(i: int) -> Dictionary:
	if not _mios.has(i):
		var cuentas := PackedByteArray()
		cuentas.resize(TOQUES.size())
		_mios[i] = {"historia": {}, "arriba": {}, "impuestos": -1, "distinto": 0, "cuentas": cuentas}
	return _mios[i]

func _anotar(m: Dictionary, p: Peleador) -> void:
	m.historia[_seq - 1] = p.global_position
	m.historia.erase(_seq - 121)
	m.arriba.erase(_seq - 121)
	if p.sobre:
		m.arriba[_seq - 1] = [p.sobre, p.sobre_pos]

func _contar(m: Dictionary, p: Peleador) -> void:
	for k in TOQUES.size():
		if p.get(TOQUES[k]):
			m.cuentas[k] = (m.cuentas[k] + 1) % 256

func _numeros(p: Peleador) -> PackedFloat32Array:
	var o := p.punto_mira
	return PackedFloat32Array([p.mover.x, p.mover.y, p.giro, p.inclinacion, o.x, o.y, o.z])

func _botones(p: Peleador) -> int:
	return int(p.correr) | int(p.atacar) << 1 | int(p.apuntar) << 2 | int(p.freno) << 3 | p.slot << 4 | int(p.agachar) << 7

# --- Fotos del estado: servidor -> clientes, 30 por segundo ---

func _mandar_foto() -> void:
	if _lugar_de.is_empty():
		return
	var f := PackedFloat32Array()
	for p: Peleador in partida.peleadores.slice(0, partida.lugares()):
		var x := p.global_position
		var v := p.velocity
		f.append_array([x.x, x.y, x.z, v.x, v.y, v.z, p.giro, p.inclinacion, p.vida, p.arma, p.bajas, p.estado if p.activo else -1, p.t_estado, p.proteccion, p.recargando, p.balas[p.arma], p.reservas[p.arma], p.reaparece, p.impuestos, (p.slots[1] + 1) + (p.slots[2] + 1) * 32 + (p.slots[3] + 1) * 1024, p.rumbo, int(p.agachado) + p.muerte * 2 + int(p.paracaidas) * 64 + p.poder * 128 + int(p.volando) * 1024, p.chaleco, p.quema, partida.autos.find(p.sobre)])
	f.append_array([partida.tiempo, float(partida.terminada), partida.numero_mapa])
	for a in partida.autos:
		var x := a.global_position
		var q := a.global_basis.orthonormalized().get_rotation_quaternion()
		f.append_array([x.x, x.y, x.z, q.x, q.y, q.z, q.w, a.rapidez, a.rumbo, partida.peleadores.find(a.conductor), a.vida, a.marcas(), a.doblar, _pasajeros(a)])
	f.append_array(partida.misiles.empaquetar())
	var t := _tic / float(Engine.physics_ticks_per_second)
	var apretada := _apretar(_resumir(f))
	for id in _lugar_de:
		foto.rpc_id(id, t, _datos[id].seq, apretada)

# Los vehículos quietos no van en todas las fotos, solo una de cada ocho: así entran los 20 del Archipiélago.
# Después de lo general van dos números que dicen cuáles vienen.
var _autos_antes := PackedFloat32Array()
var _frescos: Array[int] = [] # fotos que faltan mandar de cada vehículo desde que cambió
var _autos_vistos := PackedFloat32Array() # en el cliente: lo último que se supo de cada uno
var _mapa_visto := -1

func _resumir(f: PackedFloat32Array) -> PackedFloat32Array:
	var n := partida.autos.size()
	var a := POR_PELEADOR * partida.lugares() + GENERAL
	var autos := f.slice(a, a + n * POR_AUTO)
	if _autos_antes.size() != autos.size():
		_autos_antes = autos
		_frescos.resize(n)
		_frescos.fill(15)
	var cuales := 0
	var lugar := 10 if partida.lugares() <= 10 else 6 # más no entran en el paquete: primero los que alguien maneja, el resto por turno
	for k in n:
		for i in range(k * POR_AUTO, (k + 1) * POR_AUTO):
			if absf(autos[i] - _autos_antes[i]) > 0.002:
				_frescos[k] = 15
				break
		_frescos[k] -= 1
		if partida.autos[k].conductor and lugar > 0:
			lugar -= 1
			cuales |= 1 << k
	for j in n:
		var k := (j + _tic / 2) % n
		if lugar > 0 and not cuales & (1 << k) and (_frescos[k] >= 0 or (_tic / 2 + k) % 8 == 0):
			lugar -= 1
			cuales |= 1 << k
	var van := PackedFloat32Array()
	for k in n:
		if cuales & (1 << k):
			van.append_array(autos.slice(k * POR_AUTO, (k + 1) * POR_AUTO))
	_autos_antes = autos
	var r := f.slice(0, a)
	r.append_array([cuales & 0xFFFF, cuales >> 16])
	r.append_array(van)
	r.append_array(f.slice(a + n * POR_AUTO))
	return r

func _completar(r: PackedFloat32Array) -> PackedFloat32Array:
	var n := partida.autos.size()
	var a := POR_PELEADOR * partida.lugares() + GENERAL
	if r.size() < a + 2 or int(r[a - 1]) != partida.numero_mapa:
		return PackedFloat32Array()
	if _autos_vistos.size() != n * POR_AUTO or _mapa_visto != partida.numero_mapa:
		_mapa_visto = partida.numero_mapa
		_autos_vistos.clear()
		for v in partida.autos:
			var x := v.global_position
			var q := v.global_basis.orthonormalized().get_rotation_quaternion()
			_autos_vistos.append_array([x.x, x.y, x.z, q.x, q.y, q.z, q.w, 0, v.rumbo, -1, v.vida, 0, 0, 0])
	var cuales := int(r[a]) | (int(r[a + 1]) << 16)
	var i := a + 2
	for k in n:
		if cuales & (1 << k) and i + POR_AUTO <= r.size():
			for d in POR_AUTO:
				_autos_vistos[k * POR_AUTO + d] = r[i + d]
			i += POR_AUTO
	var f := r.slice(0, a)
	f.append_array(_autos_vistos)
	f.append_array(r.slice(i))
	return f

# Tres bytes por número en vez de cuatro, para que la foto entre en un solo paquete (1392 bytes). Los de menos de
# 4096 van con precisión de un milésimo; los más grandes son siempre enteros y van tal cual.
const ENTEROS := 0x400000

static func _apretar(f: PackedFloat32Array) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(f.size() * 3)
	var k := 0
	for v in f:
		var n := (roundi(v * 1024.0) if absf(v) < 4096.0 else ENTEROS + clampi(roundi(v), 0, ENTEROS - 1)) & 0xFFFFFF
		b[k] = n & 0xFF
		b[k + 1] = (n >> 8) & 0xFF
		b[k + 2] = n >> 16
		k += 3
	return b

static func _estirar(b: PackedByteArray) -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(b.size() / 3)
	for i in f.size():
		var n := b[i * 3] | (b[i * 3 + 1] << 8) | (b[i * 3 + 2] << 16)
		if n >= 0x800000:
			n -= 0x1000000
		f[i] = float(n - ENTEROS) if n >= ENTEROS else n / 1024.0
	return f

# Hasta cuatro pasajeros en un solo número.
func _pasajeros(a: Auto) -> int:
	var n := 0
	for s in range(a.pasajeros.size() - 1, -1, -1):
		n = n * 16 + partida.peleadores.find(a.pasajeros[s]) + 1
	return n

@rpc("authority", "unreliable_ordered")
func foto(t: float, visto: int, apretada: PackedByteArray) -> void:
	if modo != Modo.CLIENTE:
		return
	var f := _completar(_estirar(apretada))
	var base := POR_PELEADOR * partida.lugares() # después: lo general, los vehículos y los misiles
	var fijo := base + GENERAL + POR_AUTO * partida.autos.size()
	if modo != Modo.CLIENTE or f.size() < fijo or (f.size() - fijo) % POR_MISIL != 0 or int(f[base + 2]) != partida.numero_mapa:
		return
	if absf(_reloj - t) > 0.25:
		_reloj = t
	else:
		_reloj += (t - _reloj) * 0.1
	_fotos.append({"t": t, "f": f})
	if _fotos.size() > 20:
		_fotos.pop_front()
	partida.tiempo = f[base]
	partida.terminada = f[base + 1] > 0.5
	latencia = roundi(multiplayer.multiplayer_peer.get_peer(1).get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME))
	var maneja := {} # peleador -> vehículo
	for k in partida.autos.size():
		var a := partida.autos[k]
		var n := base + GENERAL + POR_AUTO * k
		var i := int(f[n + 9])
		a.conductor = partida.peleadores[i] if i >= 0 and i < partida.peleadores.size() else null
		if a.conductor:
			maneja[i] = a
		var van := int(f[n + 13])
		for s in a.pasajeros.size():
			var q := van % 16 - 1
			van /= 16
			a.pasajeros[s] = partida.peleadores[q] if q >= 0 and q < partida.peleadores.size() else null
			if a.pasajeros[s]:
				maneja[q] = a
		a.vida = int(f[n + 10])
		a.poner_marcas(int(f[n + 11]))
		a.doblar = f[n + 12]
	for i in partida.lugares():
		_aplicar_estado(i, f, visto, maneja.get(i))

func _aplicar_estado(i: int, f: PackedFloat32Array, visto: int, maneja: Auto) -> void:
	var p := partida.peleadores[i]
	var b := i * POR_PELEADOR
	var propio := partida.es_mio(p)
	var m := _mio(i) if propio else {}
	var pos := Vector3(f[b], f[b + 1], f[b + 2])
	var vel := Vector3(f[b + 3], f[b + 4], f[b + 5])
	p.activo = f[b + 11] >= 0.0
	var volvio := p.vida <= 0 and f[b + 8] > 0.0
	var bajo := p.auto != null and not maneja
	p.vida = int(f[b + 8])
	p.bajas = int(f[b + 10])
	p.proteccion = f[b + 13]
	p.reaparece = f[b + 17]
	p.auto = maneja
	p.muerte = int(f[b + 21]) % 64 / 2
	p.paracaidas = int(f[b + 21]) & 64 != 0
	p.chaleco = int(f[b + 22])
	p.quema = f[b + 23]
	if not propio:
		p.agachado = int(f[b + 21]) % 2 == 1
	p.collision_layer = 2 if p.vivo() else 0
	p.poner_poder(int(f[b + 21]) / 128 % 8)
	if not propio:
		p.volando = int(f[b + 21]) & 1024 != 0
	var se_ve := p.activo and not p.adentro()
	if p.visible != se_ve:
		p.activar(se_ve)
	if volvio:
		p.volver_a_pararse()
	_aplicar_slots(p, int(f[b + 19]), propio)
	if not propio:
		p.elegir_slot(Armas.LISTA[clampi(int(f[b + 9]), 0, Armas.LISTA.size() - 1)].slot)
		p.estado = maxi(0, int(f[b + 11])) as Peleador.E
		p.t_estado = f[b + 12]
		p.recargando = f[b + 14]
		return
	if int(f[b + 18]) != m.impuestos: # otro me golpeó, tiró o mató
		var primera: bool = m.impuestos < 0
		m.impuestos = int(f[b + 18])
		if not primera and not volvio:
			p.estado = maxi(0, int(f[b + 11])) as Peleador.E
			p.t_estado = f[b + 12]
			p.velocity = vel
			p.rumbo = f[b + 20]
			p.recargando = 0.0
	if p.estado == Peleador.E.MONTADO: # lo mueve el misil del servidor: ver _process
		p.velocity = vel
		m.historia.clear()
		return
	if maneja and p.arma == int(f[b + 9]) and p.espera_ataque < -0.4 and p.recargando <= 0.0 and f[b + 14] <= 0.0:
		p.balas[p.arma] = int(f[b + 15])
		p.reservas[p.arma] = int(f[b + 16])
	if volvio or bajo or maneja:
		p.global_position = pos
		p.velocity = vel
		m.historia.clear()
		if volvio:
			p.recargando = 0.0
			p.llenar_balas()
			p.elegir_slot(2)
		return
	if not p.vivo():
		p.global_position = p.global_position.lerp(pos, 0.5)
		p.velocity = vel
		m.historia.clear()
		return
	# Munición: manda el servidor, pero solo cuando no se está disparando, para que no titile.
	if p.arma == int(f[b + 9]) and p.espera_ataque < -0.4 and p.recargando <= 0.0 and f[b + 14] <= 0.0:
		p.balas[p.arma] = int(f[b + 15])
		p.reservas[p.arma] = int(f[b + 16])
	if p.poder: # si acá vuela o se hamaca y en el servidor no (o al revés), al rato manda el servidor
		var alla_vuela := int(f[b + 21]) & 1024 != 0
		var hamaca := p.estado == Peleador.E.COLUMPIO and int(f[b + 11]) != Peleador.E.COLUMPIO
		m.distinto = m.distinto + 1 if alla_vuela != p.volando or hamaca else 0
		if m.distinto > 12:
			m.distinto = 0
			p.volando = alla_vuela
			if hamaca:
				p.estado = Peleador.E.NORMAL
	if not m.historia.has(visto):
		return
	var antes: Vector3 = m.historia[visto]
	var k := int(f[b + 24])
	if k >= 0 and k < partida.autos.size():
		# Parado sobre un vehículo: se compara su lugar en el techo, porque acá el vehículo se ve un poco atrasado
		var n := POR_PELEADOR * partida.lugares() + GENERAL + POR_AUTO * k
		var alla := Transform3D(Basis(Quaternion(f[n + 3], f[n + 4], f[n + 5], f[n + 6]).normalized()), Vector3(f[n], f[n + 1], f[n + 2]))
		pos = partida.autos[k].global_transform * (alla.affine_inverse() * pos)
		if m.arriba.has(visto) and m.arriba[visto][0] == partida.autos[k]:
			antes = partida.autos[k].global_transform * m.arriba[visto][1]
	var error: Vector3 = pos - antes
	if partida.mapa.costado: # ahí no hay profundidad: corregirla lo hacía saltar de un lado al otro
		error.z = 0.0
	if i == _yo:
		ultimo_error = error.length()
	if error.length() < 0.02:
		return
	var ajuste := error if error.length() > TIRON else error * 0.25
	p.global_position += ajuste
	if p.estado == Peleador.E.TREPAR: # si no, el paso siguiente deshace la corrección y se queda tironeando
		p.correr_trepada(ajuste)
	for s in m.historia:
		m.historia[s] += ajuste
	for s in m.arriba:
		if is_instance_valid(m.arriba[s][0]):
			m.arriba[s][1] += m.arriba[s][0].global_basis.inverse() * ajuste
	if p.sobre:
		p.sobre_pos += p.sobre.global_basis.inverse() * ajuste

func _aplicar_slots(p: Peleador, codigo: int, propio: bool) -> void:
	var pinas := p.arma == Armas.PUNOS
	for s in [1, 2, 3]:
		var n := codigo % 32 - 1
		codigo /= 32 # hasta 31 armas
		if n >= Armas.LISTA.size() or p.slots[s] == n:
			continue
		p.slots[s] = n
		if n > Armas.PUNOS:
			p.balas[n] = Armas.LISTA[n].get("cargador", 0)
			p.reservas[n] = Armas.LISTA[n].get("reserva", 0)
			if propio and (pinas or _pidio < 1.0):
				p.slot = s
	p.revisar_slot()

func _process(delta: float) -> void:
	if modo != Modo.CLIENTE or _fotos.is_empty():
		return
	_reloj += delta
	_pidio += delta
	var t := _reloj - RETRASO
	while _fotos.size() > 2 and _fotos[1].t <= t:
		_fotos.pop_front()
	var a: Dictionary = _fotos[0]
	var b: Dictionary = _fotos[mini(1, _fotos.size() - 1)]
	var k := clampf((t - a.t) / maxf(0.001, b.t - a.t), 0.0, 1.0)
	for i in partida.lugares():
		var n := i * POR_PELEADOR
		var p := partida.peleadores[i]
		if partida.es_mio(p):
			if p.estado == Peleador.E.MONTADO:
				p.global_position = _mezclar(a.f, b.f, n, k)
				p.rumbo = lerp_angle(a.f[n + 20], b.f[n + 20], k)
			continue
		p.global_position = _mezclar(a.f, b.f, n, k)
		p.velocity = Vector3(b.f[n + 3], b.f[n + 4], b.f[n + 5])
		p.giro = lerp_angle(a.f[n + 6], b.f[n + 6], k)
		p.inclinacion = lerpf(a.f[n + 7], b.f[n + 7], k)
		p.rumbo = lerp_angle(a.f[n + 20], b.f[n + 20], k)
	var c := partida.lugares() * POR_PELEADOR
	for i in partida.autos.size():
		var v := partida.autos[i]
		var n := c + GENERAL + POR_AUTO * i
		var qa := Quaternion(a.f[n + 3], a.f[n + 4], a.f[n + 5], a.f[n + 6]).normalized()
		var qb := Quaternion(b.f[n + 3], b.f[n + 4], b.f[n + 5], b.f[n + 6]).normalized()
		v.global_transform = Transform3D(Basis(qa.slerp(qb, k)), _mezclar(a.f, b.f, n, k, 9.0))
		v.rapidez = b.f[n + 7]
		v.rumbo = lerp_angle(a.f[n + 8], b.f[n + 8], k)
	var misiles: Array[Dictionary] = []
	var fijo := c + GENERAL + POR_AUTO * partida.autos.size()
	for n in range(fijo, b.f.size(), POR_MISIL):
		var pos := Vector3(b.f[n + 1], b.f[n + 2], b.f[n + 3])
		for v in range(fijo, a.f.size(), POR_MISIL):
			if a.f[v] == b.f[n]:
				pos = Vector3(a.f[v + 1], a.f[v + 2], a.f[v + 3]).lerp(pos, k)
		misiles.append({"pos": pos, "dir": Vector3(b.f[n + 4], b.f[n + 5], b.f[n + 6]), "granada": b.f[n + 7] > 0.5, "mina": b.f[n + 7] > 1.5})
	partida.misiles.ver(misiles, delta)

func _mezclar(a: PackedFloat32Array, b: PackedFloat32Array, n: int, k: float, salto := 4.0) -> Vector3:
	var desde := Vector3(a[n], a[n + 1], a[n + 2])
	var hasta := Vector3(b[n], b[n + 1], b[n + 2])
	# Un salto grande es una reaparición: no se desliza por el mapa.
	return hasta if desde.distance_to(hasta) > salto else desde.lerp(hasta, k)
