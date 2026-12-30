class_name Buzon
extends RefCounted
# Cliente mínimo de MQTT 3.1.1: deja y recibe mensajes cortos en un servidor público. Solo sirve para que dos
# PCs se pasen su dirección, y va todo cifrado (Encuentro). La partida no pasa por acá.
signal llego(tema: String, datos: PackedByteArray)
var listo := false # ya está escuchando
var _tcp := StreamPeerTCP.new()
var _entra := PackedByteArray()
var _tema := ""
var _saludo := false
var _t := 0.0
var _ping := 0.0
var _ip := ""
var _puerto := 0

func _init(ip: String, puerto: int, tema: String) -> void:
	_ip = ip
	_puerto = puerto
	_tema = tema
	_conectar()

func _conectar() -> void:
	listo = false
	_saludo = false
	_t = 0.0
	_entra.clear()
	_tcp.disconnect_from_host()
	_tcp.connect_to_host(_ip, _puerto)

func cerrar() -> void:
	listo = false
	_tcp.disconnect_from_host()

func paso(delta: float) -> void:
	_t += delta
	_tcp.poll()
	if _tcp.get_status() != StreamPeerTCP.STATUS_CONNECTED or (not listo and _t > 8.0):
		if _t > 8.0: # no contestó, o se cortó: prueba de nuevo
			_conectar()
		return
	if not _saludo:
		_saludo = true
		_tcp.set_no_delay(true)
		_mandar(0x10, _texto("MQTT") + PackedByteArray([4, 2, 0, 60]) + _texto("tr" + Crypto.new().generate_random_bytes(8).hex_encode()))
	_ping += delta
	if listo and _ping > 25.0:
		_ping = 0.0
		_mandar(0xC0, PackedByteArray())
	var n := _tcp.get_available_bytes()
	if n > 0:
		_entra.append_array(_tcp.get_partial_data(mini(n, 4096))[1])
	_leer()

func publicar(tema: String, datos: PackedByteArray) -> void:
	if listo:
		_mandar(0x30, _texto(tema) + datos)

func _leer() -> void:
	while _entra.size() >= 2:
		var largo := 0
		var i := 1
		var paso_ := 0
		while true: # el largo viene de a 7 bits
			if i >= _entra.size():
				return
			largo |= (_entra[i] & 127) << paso_
			paso_ += 7
			i += 1
			if not _entra[i - 1] & 128:
				break
			if paso_ > 21:
				_conectar()
				return
		if largo > 8192:
			_conectar()
			return
		if _entra.size() < i + largo:
			return
		var tipo := _entra[0] >> 4
		var q := _entra.slice(i, i + largo)
		_entra = _entra.slice(i + largo)
		match tipo:
			2: # lo aceptaron: a escuchar
				if largo >= 2 and q[1] == 0:
					_mandar(0x82, PackedByteArray([0, 1]) + _texto(_tema) + PackedByteArray([0]))
			9:
				listo = largo >= 3 and q[2] < 128
			3:
				var t := (q[0] << 8 | q[1]) if largo >= 2 else 9999
				if 2 + t <= largo:
					llego.emit(q.slice(2, 2 + t).get_string_from_ascii(), q.slice(2 + t))

func _mandar(tipo: int, cuerpo: PackedByteArray) -> void:
	var m := PackedByteArray([tipo])
	var n := cuerpo.size()
	while true:
		m.append((n & 127) | (128 if n > 127 else 0))
		n >>= 7
		if n == 0:
			break
	_tcp.put_data(m + cuerpo)

static func _texto(t: String) -> PackedByteArray:
	var b := t.to_ascii_buffer()
	return PackedByteArray([b.size() >> 8, b.size() & 255]) + b
