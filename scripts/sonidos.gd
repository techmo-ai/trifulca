class_name Sonidos
extends Node3D
# Reserva fija de voces: durante el combate no se crean nodos.
# Los .wav se generan con tools/sonidos.py.
const VOCES := 14
const VOLUMENES: Array[float] = [1.0, 0.5, 0.0]
const LISTA := {
	"pistola": preload("res://sonidos/pistola.wav"),
	"subfusil": preload("res://sonidos/subfusil.wav"),
	"rifle": preload("res://sonidos/rifle.wav"),
	"escopeta": preload("res://sonidos/escopeta.wav"),
	"bazooca": preload("res://sonidos/bazooca.wav"),
	"minigun": preload("res://sonidos/minigun.wav"),
	"lanzagranadas": preload("res://sonidos/lanzagranadas.wav"),
	"lanzallamas": preload("res://sonidos/lanzallamas.wav"),
	"apagar": preload("res://sonidos/apagar.wav"),
	"pinchazo": preload("res://sonidos/pinchazo.wav"),
	"chapuzon": preload("res://sonidos/chapuzon.wav"),
	"aire": preload("res://sonidos/aire.wav"),
	"golpe": preload("res://sonidos/golpe.wav"),
	"dano": preload("res://sonidos/dano.wav"),
	"kill": preload("res://sonidos/kill.wav"),
	"muerte": preload("res://sonidos/muerte.wav"),
	"recarga": preload("res://sonidos/recarga.wav"),
	"cabeza": preload("res://sonidos/cabeza.wav"),
	"pocas": preload("res://sonidos/pocas.wav"),
	"vacia": preload("res://sonidos/vacia.wav"),
	"vidrio": preload("res://sonidos/vidrio.wav"),
	"madera": preload("res://sonidos/madera.wav"),
	"metal": preload("res://sonidos/metal.wav"),
	"derrumbe": preload("res://sonidos/derrumbe.wav"),
	"acierto": preload("res://sonidos/acierto.wav"),
	"explosion": preload("res://sonidos/explosion.wav"),
}
var partida: Partida
var veces := {} # cuántas veces sonó cada uno (lo usan las pruebas)
var _voces: Array[AudioStreamPlayer3D] = []
var _i := 0
var _propios := {} # sonidos sin posición, para el jugador local
var _motor: AudioStreamPlayer3D
var _helice: AudioStreamPlayer3D
var _quien: Peleador
var _vida := 0
var _recargando := false
var volumen := 0

func _ready() -> void:
	for n in VOCES:
		_voces.append(_voz(self))
	for nombre in ["dano", "kill", "recarga", "acierto", "cabeza", "pocas", "vacia"]:
		var v := AudioStreamPlayer.new()
		v.stream = LISTA[nombre]
		add_child(v)
		_propios[nombre] = v
	_motor = _bucle(preload("res://sonidos/motor.wav"))
	_helice = _bucle(preload("res://sonidos/helice.wav"))

func _bucle(son: AudioStreamWAV) -> AudioStreamPlayer3D:
	var v := _voz(self)
	var bucle: AudioStreamWAV = son.duplicate()
	bucle.loop_mode = AudioStreamWAV.LOOP_FORWARD
	bucle.loop_end = roundi(bucle.get_length() * bucle.mix_rate)
	v.stream = bucle
	v.volume_db = -8.0
	return v

# Suena el motor del vehículo en marcha más cercano, uno por tipo.
func _seguir(voz: AudioStreamPlayer3D, heli: bool) -> void:
	var mejor: Auto = null
	var record := 80.0
	for a in partida.autos:
		var anda := a.conductor != null or (heli and a is Helicoptero and (a as Helicoptero).cayendo)
		var lejos := a.global_position.distance_to(partida.local.global_position)
		if anda and a.cerrado and (a is Helicoptero) == heli and lejos < record and not partida.red.dedicado:
			record = lejos
			mejor = a
	if voz.playing != (mejor != null):
		voz.playing = mejor != null
	if mejor:
		voz.global_position = mejor.global_position
		voz.pitch_scale = 0.7 + 0.4 * (mejor as Helicoptero).potencia if heli else 0.8 + absf(mejor.rapidez) / Auto.VEL_MAX * 1.7

func _voz(padre: Node) -> AudioStreamPlayer3D:
	var v := AudioStreamPlayer3D.new()
	v.unit_size = 14.0
	v.max_distance = 70.0
	v.attenuation_filter_cutoff_hz = 20500 # sin filtro por distancia: ahorra CPU
	padre.add_child(v)
	return v

func en(nombre: String, pos: Vector3) -> void:
	if partida.red.dedicado:
		return
	veces[nombre] = veces.get(nombre, 0) + 1
	var v := _voces[_i]
	_i = (_i + 1) % VOCES
	v.stream = LISTA[nombre]
	v.global_position = pos
	v.pitch_scale = randf_range(0.94, 1.06)
	v.play()

func propio(nombre: String) -> void:
	if partida.red.dedicado:
		return
	veces[nombre] = veces.get(nombre, 0) + 1
	_propios[nombre].play()

func baja(autor: Peleador, victima: Peleador) -> void:
	en("muerte", victima.pecho())
	if autor == partida.local and victima != autor:
		propio("kill")

func cambiar_volumen() -> void:
	poner_volumen((volumen + 1) % VOLUMENES.size())
	partida.hud.aviso("Volumen %d%%" % roundi(VOLUMENES[volumen] * 100), 1.5)

func poner_volumen(i: int) -> void:
	volumen = i
	var v := VOLUMENES[i]
	AudioServer.set_bus_mute(0, v == 0.0)
	if v > 0.0:
		AudioServer.set_bus_volume_db(0, linear_to_db(v))

func _process(_delta: float) -> void:
	# Se mira el estado, no el golpe: así suena igual en local y online.
	var p := partida.local
	if p == _quien:
		if p.vida < _vida:
			propio("dano")
		if p.recargando > 0.0 and not _recargando:
			propio("recarga")
	_quien = p
	_vida = p.vida
	_recargando = p.recargando > 0.0
	_seguir(_motor, false)
	_seguir(_helice, true)
