class_name Puerta
extends Node
# Ayuda a Encuentro: le pide al router (UPnP) que deje pasar el puerto del juego. Si no quiere, no importa.
# El router puede tardar: todo va en otro hilo. También arma y lee los códigos de las partidas.
signal lista(estado: Estado, ip: String)
enum Estado { ABIERTA, SIN_ROUTER, NEGADA, COMPARTIDA }
const LETRAS := "0123456789ABCDEFGHJKMNPQRSTVWXYZ" # sin I, L, O ni U, que se confunden
const DURA := 43200 # el router la cierra solo a las 12 horas, por si el juego se corta
var _hilos: Array[Thread] = []
var _turno := Mutex.new() # al router se le habla de a un pedido por vez
var _abierta: UPNP # solo se toca con el turno tomado
var _pedido := 0 # vale el último: los viejos no hacen nada

func abrir(puerto: int) -> void:
	_pedido += 1
	_lanzar(_buscar.bind(puerto, _pedido))

func cerrar() -> void:
	if _pedido == 0:
		return
	_pedido += 1
	_lanzar(_soltar.bind(_pedido))

func _lanzar(f: Callable) -> void:
	var h := Thread.new()
	_hilos.append(h)
	h.start(f)

func _process(_d: float) -> void:
	for h in _hilos.duplicate():
		if not h.is_alive():
			h.wait_to_finish()
			_hilos.erase(h)

func _exit_tree() -> void: # al salir del juego sí espera: no hay que dejar el paso abierto
	cerrar()
	for h in _hilos:
		h.wait_to_finish()
	_hilos.clear()

func _soltar(pedido: int) -> void:
	_turno.lock()
	if pedido == _pedido:
		_quitar()
	_turno.unlock()

func _quitar() -> void:
	if _abierta:
		_abierta.delete_port_mapping(_abierta.get_meta("puerto"), "UDP")
		_abierta = null

func _buscar(puerto: int, pedido: int) -> void:
	_turno.lock()
	if pedido == _pedido:
		_quitar()
		var u := UPNP.new()
		var estado := Estado.SIN_ROUTER
		var ip := ""
		if u.discover(1500, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS and u.get_device_count() > 0 and u.get_gateway() and u.get_gateway().is_valid_gateway():
			ip = u.query_external_address()
			if not es_publica(ip):
				estado = Estado.COMPARTIDA
			elif _pedir(u, puerto, DURA) or _pedir(u, puerto, 0): # algunos routers no aceptan vencimiento
				estado = Estado.ABIERTA
				u.set_meta("puerto", puerto)
				_abierta = u
			else:
				estado = Estado.NEGADA
		elif range(u.get_device_count()).any(func(i): return u.get_device(i).igd_status == UPNPDevice.IGD_STATUS_DISCONNECTED):
			estado = Estado.COMPARTIDA # el router está, pero su dirección no es de internet
		_termino.call_deferred(estado, ip, pedido)
	_turno.unlock()

static func _pedir(u: UPNP, puerto: int, dura: int) -> bool:
	return u.add_port_mapping(puerto, 0, "Trifulca", "UDP", dura) == UPNP.UPNP_RESULT_SUCCESS

func _termino(estado: Estado, ip: String, pedido: int) -> void:
	if pedido == _pedido:
		lista.emit(estado, ip)

# --- Código: los 4 números de la dirección, uno al azar y uno de control, en 10 letras ---

static func es_publica(ip: String) -> bool:
	if not ip.is_valid_ip_address() or ip.contains(":"):
		return false
	var n := ip.split(".")
	var a := int(n[0])
	var b := int(n[1])
	return not (a in [0, 10, 127] or a >= 224 or (a == 100 and b >= 64 and b < 128) or (a == 169 and b == 254) or (a == 172 and b >= 16 and b < 32) or (a == 192 and b == 168))

static func _control(v: int) -> int:
	return ((v * 31 + 7) % 251) & 255

static func codigo(ip: String, azar: int) -> String:
	if not ip.is_valid_ip_address() or ip.contains(":"):
		return ""
	var v := 0
	for n in ip.split("."):
		v = v * 256 + int(n)
	v = v * 1024 + (azar & 1023)
	v = v * 256 + _control(v)
	var t := ""
	for k in 10:
		t = LETRAS[v & 31] + t
		v >>= 5
	return t.left(5) + "-" + t.right(5)

# Como lo escribe el juego, aunque lo hayan copiado con espacios, en minúsculas o con letras parecidas.
static func prolijo(t: String) -> String:
	t = t.to_upper().replace("-", "").replace(" ", "").strip_edges().replace("O", "0").replace("I", "1").replace("L", "1")
	return t.left(5) + "-" + t.substr(5)

# Dirección que guarda un código, o "" si no es un código o está mal escrito.
static func direccion(t: String) -> String:
	t = prolijo(t).replace("-", "")
	if t.length() != 10:
		return ""
	var v := 0
	for l in t:
		var i := LETRAS.find(l)
		if i < 0:
			return ""
		v = v * 32 + i
	if _control(v >> 8) != v & 255:
		return ""
	v >>= 18
	return "%d.%d.%d.%d" % [v >> 24 & 255, v >> 16 & 255, v >> 8 & 255, v & 255]
