class_name Encuentro
extends Node
# Junta dos PCs de casas distintas sin tocar ningún router. Cada una averigua cómo la ven desde internet (STUN),
# se pasan esa dirección por un buzón público (cifrada: la llave sale del código) y las dos se mandan paquetes a la
# vez. Cada router cree que la charla la empezó su propia PC, y deja pasar las respuestas.
signal cambio # del lado de quien creó la partida: hay novedades del código
const NOMBRES := {"stun": [["stun.l.google.com", 19302], ["stun.cloudflare.com", 3478]], "buzon": [["broker.emqx.io", 1883], ["broker.hivemq.com", 1883], ["test.mosquitto.org", 1883]]}
const INSISTE := 12.0 # segundos que el dueño le manda paquetes a quien quiere entrar
var red: Red
var codigo := "" # de la partida abierta en esta PC
var yo := {} # cómo se ve esta PC desde internet: v4 y v6 [dirección, puerto], y si cambia de puerto (cerrada)
var router_abierto := false # además, el router dio paso directo (Puerta)
var probando := false # del lado de quien entra
var _turno := 0
var _buzones: Array[Buzon] = []
var _llave := PackedByteArray()
var _tema := ""
var _golpeando := {} # dirección -> {ip, puerto, t}
var _t_golpe := 0.0
var _t_vivo := 0.0
var _servidores := NOMBRES
var _stun: Array = [] # [ip, puerto] ya resueltos
var _marca := ""
var _respuesta := {}

func _ready() -> void:
	for a in OS.get_cmdline_user_args(): # para las pruebas, con servidores propios
		if a.begins_with("--encuentro="):
			var ip := a.trim_prefix("--encuentro=")
			_servidores = {"stun": [[ip, 3478], [ip, 3479]], "buzon": [[ip, 1883]]}

func cerrar() -> void:
	_turno += 1
	codigo = ""
	probando = false
	router_abierto = false
	_golpeando.clear()
	_cerrar_buzones()

func _cerrar_buzones() -> void:
	for b in _buzones:
		b.cerrar()
	_buzones.clear()

func conectado() -> bool:
	return _buzones.any(func(b): return b.listo)

func _process(delta: float) -> void:
	var antes := conectado()
	for b in _buzones:
		b.paso(delta)
	if codigo == "":
		return
	if antes != conectado():
		cambio.emit()
	var h := red.conexion()
	if h == null:
		return
	_t_vivo -= delta
	if _t_vivo <= 0.0: # para que el router no olvide el paso
		_t_vivo = 12.0
		for s in _stun:
			h.socket_send(s[0], s[1], _pregunta(Crypto.new().generate_random_bytes(12)))
	_t_golpe -= delta
	if _t_golpe <= 0.0:
		_t_golpe = 0.15
		for k in _golpeando.keys():
			var g: Dictionary = _golpeando[k]
			g.t -= 0.15
			h.socket_send(g.ip, g.puerto, PackedByteArray([0]))
			if g.t <= 0.0:
				_golpeando.erase(k)

# --- Cómo se ve esta PC desde internet ---

func _resolver(nombre: String, tipo: IP.Type) -> String:
	if nombre.is_valid_ip_address():
		return nombre if (nombre.contains(":")) == (tipo == IP.TYPE_IPV6) else ""
	var q := IP.resolve_hostname_queue_item(nombre, tipo)
	if q == IP.RESOLVER_INVALID_ID:
		return ""
	var t := 0.0
	while IP.get_resolve_item_status(q) == IP.RESOLVER_STATUS_WAITING and t < 3.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	var ip := IP.get_resolve_item_address(q) if IP.get_resolve_item_status(q) == IP.RESOLVER_STATUS_DONE else ""
	IP.erase_resolve_item(q)
	return ip

static func _pregunta(id: PackedByteArray) -> PackedByteArray:
	return PackedByteArray([0, 1, 0, 0, 0x21, 0x12, 0xA4, 0x42]) + id

# Dirección que trae una respuesta STUN: [ip, puerto], o vacío.
static func leer_respuesta(d: PackedByteArray) -> Array:
	if d.size() < 20 or d[0] != 1 or d[1] != 1:
		return []
	var i := 20
	while i + 4 <= d.size():
		var tipo := d[i] << 8 | d[i + 1]
		var largo := d[i + 2] << 8 | d[i + 3]
		var v := d.slice(i + 4, i + 4 + largo)
		if v.size() < largo:
			return []
		if (tipo == 0x20 or tipo == 1) and largo >= 8:
			var x := d.slice(4, 20) if tipo == 0x20 else PackedByteArray() # va mezclada con el encabezado
			x.resize(16)
			var puerto := (v[2] ^ x[0]) << 8 | (v[3] ^ x[1])
			if v[1] == 1:
				return ["%d.%d.%d.%d" % [v[4] ^ x[0], v[5] ^ x[1], v[6] ^ x[2], v[7] ^ x[3]], puerto]
			if v[1] == 2 and largo >= 20:
				var partes := []
				for k in 8:
					partes.append("%x" % ((v[4 + k * 2] ^ x[k * 2]) << 8 | (v[5 + k * 2] ^ x[k * 2 + 1])))
				return [":".join(partes), puerto]
		i += 4 + (largo + 3) / 4 * 4
	return []

# Pregunta desde el mismo puerto que después va a usar el juego. Tarda hasta 2 segundos.
func medir(puerto: int) -> Dictionary:
	var r := {"v4": [], "v6": [], "cerrada": false}
	var s := PacketPeerUDP.new()
	if s.bind(puerto) != OK:
		return r
	_stun.clear()
	for n in _servidores.stun:
		for tipo in [IP.TYPE_IPV4, IP.TYPE_IPV6]:
			var ip: String = await _resolver(n[0], tipo)
			if ip:
				_stun.append([ip, n[1]])
	var ids := {}
	for k in _stun.size():
		ids[Crypto.new().generate_random_bytes(12)] = k
	var vistos := {}
	var t := 0.0
	var otra := 0.0
	while t < 2.0 and vistos.size() < ids.size():
		if otra <= 0.0:
			otra = 0.4
			for id in ids:
				if not vistos.has(ids[id]):
					s.set_dest_address(_stun[ids[id]][0], _stun[ids[id]][1])
					s.put_packet(_pregunta(id))
		await get_tree().process_frame
		t += get_process_delta_time()
		otra -= get_process_delta_time()
		while s.get_available_packet_count() > 0:
			var d := s.get_packet()
			var k: int = ids.get(d.slice(8, 20), -1)
			var x := leer_respuesta(d)
			if k < 0 or x.is_empty() or vistos.has(k):
				continue
			vistos[k] = true
			var cual := "v6" if x[0].contains(":") else "v4"
			if r[cual] and r[cual][1] != x[1]:
				r.cerrada = r.cerrada or cual == "v4"
			else:
				r[cual] = x
		if t > 0.9 and r.v4 and vistos.size() * 2 >= ids.size():
			break
	s.close()
	return r

# --- Sobres cifrados ---

func _preparar(c: String) -> void:
	_llave = c.to_ascii_buffer()
	for k in 3000:
		var h := HashingContext.new()
		h.start(HashingContext.HASH_SHA256)
		h.update(_llave)
		_llave = h.finish()
	_tema = "trifulca/" + (_llave.hex_encode() + "tema").sha256_text().left(24)

static func cifrar(llave: PackedByteArray, d: Dictionary) -> PackedByteArray:
	var t := JSON.stringify(d).to_utf8_buffer()
	var falta := 16 - t.size() % 16
	for k in falta:
		t.append(falta)
	var iv := Crypto.new().generate_random_bytes(16)
	var a := AESContext.new()
	a.start(AESContext.MODE_CBC_ENCRYPT, llave, iv)
	var s := iv + a.update(t)
	a.finish()
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256, llave, s) + s

# Vacío si no lo escribió alguien con el mismo código.
static func descifrar(llave: PackedByteArray, b: PackedByteArray) -> Dictionary:
	if b.size() < 64 or b.size() > 2048 or b.size() % 16 != 0:
		return {}
	var s := b.slice(32)
	if not Crypto.new().constant_time_compare(b.slice(0, 32), Crypto.new().hmac_digest(HashingContext.HASH_SHA256, llave, s)):
		return {}
	var a := AESContext.new()
	a.start(AESContext.MODE_CBC_DECRYPT, llave, s.slice(0, 16))
	var t := a.update(s.slice(16))
	a.finish()
	var falta := t[t.size() - 1]
	if falta < 1 or falta > 16:
		return {}
	var d: Variant = JSON.parse_string(t.slice(0, t.size() - falta).get_string_from_utf8())
	return d if d is Dictionary else {}

# De lo que llega solo se usan direcciones bien escritas: [[ip, puerto], ...]
static func direcciones(d: Dictionary, campo: String) -> Array:
	var r := []
	var l: Variant = d.get(campo)
	if l is Array:
		for x in (l as Array).slice(0, 6):
			if x is Array and x.size() == 2 and x[0] is String and (x[0] as String).is_valid_ip_address() and x[1] is float and x[1] >= 1 and x[1] <= 65535:
				r.append([x[0], int(x[1])])
	return r

func _afuera(quien: Dictionary) -> Array:
	return [quien.v4, quien.v6].filter(func(x): return not x.is_empty())

static func de_casa(puerto: int) -> Array:
	var r := []
	for ip in IP.get_local_addresses():
		if not ip.contains(":") and not Puerta.es_publica(ip) and not ip.begins_with("127.") and not ip.begins_with("169.254."):
			r.append([ip, puerto])
	return r.slice(0, 4)

func _abrir_buzones(escucha: String) -> void:
	_cerrar_buzones()
	var turno := _turno
	for n in _servidores.buzon:
		var ip: String = await _resolver(n[0], IP.TYPE_IPV4)
		if turno != _turno:
			return
		if ip:
			var b := Buzon.new(ip, n[1], escucha)
			b.llego.connect(_llego)
			_buzones.append(b)

# --- Quien crea la partida ---

# Se llama con la partida ya abierta. visto: lo que dio medir() con ese mismo puerto.
func recibir(visto: Dictionary) -> void:
	_turno += 1
	yo = visto
	codigo = Puerta.codigo(visto.v4[0] if visto.v4 else "0.0.0.0", randi() % 1024)
	_t_vivo = 0.0
	_preparar(codigo)
	await _abrir_buzones(_tema + "/a")

func _llego(_tema_de: String, datos: PackedByteArray) -> void:
	var d := descifrar(_llave, datos)
	if d.is_empty():
		return
	if codigo == "": # soy quien entra: es la respuesta del dueño
		if str(d.get("para", "")) == _marca:
			_respuesta = d
		return
	if not d.has("soy") or red.conexion() == null:
		return
	for x in direcciones(d, "afuera"):
		if _golpeando.size() < 16:
			_golpeando[str(x)] = {"ip": x[0], "puerto": x[1], "t": INSISTE}
	var fuera := _afuera(yo)
	if router_abierto and yo.v4 and yo.v4[1] != Red.PUERTO:
		fuera.push_front([yo.v4[0], Red.PUERTO])
	var r := cifrar(_llave, {"para": str(d.soy).left(16), "afuera": fuera, "casa": de_casa(Red.PUERTO), "cerrada": yo.cerrada})
	for b in _buzones:
		b.publicar(_tema + "/b", r)

# --- Quien entra ---

func _esperar(seg: float, listo: Callable, turno: int) -> bool:
	while seg > 0.0 and turno == _turno and not listo.call():
		await get_tree().process_frame
		seg -= get_process_delta_time()
	return turno == _turno and listo.call()

func _pedir() -> void:
	var s := cifrar(_llave, {"soy": _marca, "afuera": _afuera(yo)})
	for b in _buzones:
		b.publicar(_tema + "/a", s)

# Devuelve "" si se conectó, o por qué no. contar: para ir diciendo en qué anda.
func entrar(cual: String, contar: Callable) -> String:
	cerrar()
	var turno := _turno
	probando = true
	_respuesta = {}
	_marca = Crypto.new().generate_random_bytes(8).hex_encode()
	contar.call("Buscando la partida...")
	_preparar(Puerta.prolijo(cual))
	var puerto := randi_range(20000, 60000)
	yo = await medir(puerto)
	if turno != _turno:
		return ""
	_abrir_buzones(_tema + "/b")
	var alguno := await _esperar(9.0, conectado, turno)
	if turno != _turno:
		return ""
	for k in 9:
		if not alguno or _respuesta or turno != _turno:
			break
		_pedir()
		await _esperar(1.0, func(): return not _respuesta.is_empty(), turno)
	if turno != _turno:
		return ""
	var probar := []
	var encontrada := not _respuesta.is_empty()
	if encontrada:
		contar.call("La encontré. Conectando...")
		var fuera := direcciones(_respuesta, "afuera")
		if yo.v4 and fuera.any(func(x): return x[0] == yo.v4[0]): # misma casa: por adentro
			for x in direcciones(_respuesta, "casa"):
				probar.append(x + [2.0])
		for x in fuera:
			if not x[0].contains(":") or yo.v6:
				probar.append(x + [5.0])
		for x in fuera:
			if not x[0].contains(":") or yo.v6:
				probar.append(x + [5.0])
	else: # sin noticias del dueño: el router quizás dio paso directo
		var ip := Puerta.direccion(cual)
		if Puerta.es_publica(ip):
			contar.call("Conectando...")
			probar.append([ip, Red.PUERTO, 6.0])
	for x in probar:
		if encontrada:
			_pedir() # que el dueño siga mandando paquetes
		var par := red.probar(x[0], x[1], puerto)
		if par and await _esperar(x[2], func(): return par.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED, turno):
			probando = false
			_cerrar_buzones()
			return ""
		if turno != _turno:
			return ""
		red.soltar()
		await get_tree().process_frame
	var cerrada: bool = yo.cerrada
	cerrar()
	if encontrada:
		return "Encontré la partida, pero las dos conexiones a internet no dejan unirse directo. Prueben que la cree otra persona del grupo%s." % ("; la tuya es de las más cerradas, así que mejor que no seas tú" if cerrada else "")
	if not alguno:
		return "No pude salir a internet a buscar la partida. Revisa tu conexión, y que el antivirus o el firewall no bloqueen Trifulca."
	return "No encontré ninguna partida con ese código. Revisa que esté bien copiado, que la partida siga abierta y que los dos tengan la última versión."
