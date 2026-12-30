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
var _quien: Peleador
var _vida := 0
var _recargando := false
var _volumen := 0

func _ready() -> void:
	for n in VOCES:
		_voces.append(_voz(self))
	for nombre in ["dano", "kill", "recarga", "acierto", "cabeza", "pocas", "vacia"]:
		var v := AudioStreamPlayer.new()
		v.stream = LISTA[nombre]
		add_child(v)
		_propios[nombre] = v
	_motor = _voz(partida.auto)
	var bucle: AudioStreamWAV = preload("res://sonidos/motor.wav").duplicate()
	bucle.loop_mode = AudioStreamWAV.LOOP_FORWARD
	bucle.loop_end = roundi(bucle.get_length() * bucle.mix_rate)
	_motor.stream = bucle
	_motor.volume_db = -8.0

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
	_volumen = (_volumen + 1) % VOLUMENES.size()
	var v := VOLUMENES[_volumen]
	AudioServer.set_bus_mute(0, v == 0.0)
	if v > 0.0:
		AudioServer.set_bus_volume_db(0, linear_to_db(v))
	partida.hud.aviso("Volumen %d%%" % roundi(v * 100), 1.5)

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
	var andando := partida.auto.conductor != null and not partida.red.dedicado
	if andando != _motor.playing:
		_motor.playing = andando
	if andando:
		_motor.pitch_scale = 0.8 + absf(partida.auto.rapidez) / Auto.VEL_MAX * 1.7
