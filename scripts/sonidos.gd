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
	"rugido": preload("res://sonidos/rugido.wav"),
	"aviso": preload("res://sonidos/aviso.wav"),
	"gancho": preload("res://sonidos/gancho.wav"),
	"motosierra": preload("res://sonidos/motosierra.wav"),
	"triunfo": preload("res://sonidos/triunfo.wav"),
	"laser": preload("res://sonidos/laser.wav"),
	"ballesta": preload("res://sonidos/ballesta.wav"),
	"alarma": preload("res://sonidos/alarma.wav"),
	"chillido": preload("res://sonidos/chillido.wav"),
	"quejido": preload("res://sonidos/quejido.wav"),
	"propulsor": preload("res://sonidos/propulsor.wav"),
	"gravedad": preload("res://sonidos/gravedad.wav"),
	"confeti": preload("res://sonidos/confeti.wav"),
	"muu": preload("res://sonidos/muu.wav"),
	"oinc": preload("res://sonidos/oinc.wav"),
	"desinfle": preload("res://sonidos/desinfle.wav"),
	"silbido": preload("res://sonidos/silbido.wav"),
	"gallina": preload("res://sonidos/gallina.wav"),
	"campanita": preload("res://sonidos/campanita.wav"),
	"resorte": preload("res://sonidos/resorte.wav"),
	"trompo": preload("res://sonidos/trompo.wav"),
	"ritmo": preload("res://sonidos/ritmo.wav"),
}
# Las hace tools/musica.py. Se repiten sin corte.
const MUSICAS := {
	"feria": preload("res://sonidos/musica_feria.wav"),
	"calle": preload("res://sonidos/musica_calle.wav"),
	"pelea": preload("res://sonidos/musica_pelea.wav"),
	"jefe": preload("res://sonidos/musica_jefe.wav"),
	"ruta": preload("res://sonidos/musica_ruta.wav"),
	"sigilo": preload("res://sonidos/musica_sigilo.wav"),
	"fabrica": preload("res://sonidos/musica_fabrica.wav"),
	"pueblo": preload("res://sonidos/musica_pueblo.wav"),
	"mar": preload("res://sonidos/musica_mar.wav"),
	"selva": preload("res://sonidos/musica_selva.wav"),
	"espacio": preload("res://sonidos/musica_espacio.wav"),
	"palacio": preload("res://sonidos/musica_palacio.wav"),
	"final": preload("res://sonidos/musica_final.wav"),
	# Menú y partida común
	"menu": preload("res://sonidos/musica_menu.wav"),
	"patio": preload("res://sonidos/musica_patio.wav"),
	"azoteas": preload("res://sonidos/musica_azoteas.wav"),
	"planta": preload("res://sonidos/musica_planta.wav"),
	"puerto": preload("res://sonidos/musica_puerto.wav"),
	"deposito": preload("res://sonidos/musica_deposito.wav"),
	"base": preload("res://sonidos/musica_base.wav"),
	"salar": preload("res://sonidos/musica_salar.wav"),
	"islas": preload("res://sonidos/musica_islas.wav"),
	"obra": preload("res://sonidos/musica_obra.wav"),
	"circuito": preload("res://sonidos/musica_circuito.wav"),
	"ciudad": preload("res://sonidos/musica_ciudad.wav"),
	"granja": preload("res://sonidos/musica_granja.wav"),
	"puente": preload("res://sonidos/musica_puente.wav"),
	"oficinas": preload("res://sonidos/musica_oficinas.wav"),
	"refineria": preload("res://sonidos/musica_refineria.wav"),
	"andamios": preload("res://sonidos/musica_andamios.wav"),
	"molino": preload("res://sonidos/musica_molino.wav"),
}
const MUSICA_DB := -13.0
const MUSICA_MENU_DB := -15.0
const MUSICA_MAPA_DB := -21.0 # bajita: acá los pasos y los tiros importan más
const DE_MAPA := ["patio", "azoteas", "planta", "puerto", "deposito", "base", "salar", "islas", "obra", "circuito", "ciudad", "granja", "puente", "oficinas", "refineria", "andamios", "molino", "oficinas", "refineria", "puerto"] # en el orden de Mapa.LISTA
static var con_musica := true
var suena := "" # la música que corresponde, aunque esté apagada
var _pedida := "" # la que pide la campaña
var _por_donde := {} # por dónde iba cada tema: al cerrar el menú sigue, no empieza de nuevo
var _musica: AudioStreamPlayer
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
	for nombre in ["dano", "kill", "recarga", "acierto", "cabeza", "pocas", "vacia", "triunfo"]:
		var v := AudioStreamPlayer.new()
		v.stream = LISTA[nombre]
		add_child(v)
		_propios[nombre] = v
	_motor = _bucle(preload("res://sonidos/motor.wav"))
	_helice = _bucle(preload("res://sonidos/helice.wav"))

func musica(cual: String) -> void:
	_pedida = cual

# En la campaña manda el guion. Si no, el menú abierto o el mapa en el que se está jugando.
func _elegir_musica() -> void:
	var cual := _pedida
	if not partida.campana.activa:
		cual = "menu" if partida.hud.panel_abierto() else "jefe" if partida.mapa.gigante else (DE_MAPA[partida.numero_mapa] if partida.numero_mapa < DE_MAPA.size() else "")
	if cual == suena or partida.red.dedicado:
		return
	if _musica and suena in DE_MAPA + ["menu"]:
		_por_donde[suena] = _musica.get_playback_position()
	suena = cual
	_tocar()

func poner_musica(si: bool) -> void:
	con_musica = si
	_tocar()

func _tocar() -> void:
	if _musica:
		_musica.queue_free()
		_musica = null
	if suena == "" or not con_musica or not MUSICAS.has(suena):
		return
	_musica = AudioStreamPlayer.new()
	var son: AudioStreamWAV = MUSICAS[suena].duplicate()
	son.loop_mode = AudioStreamWAV.LOOP_FORWARD
	son.loop_end = roundi(son.get_length() * son.mix_rate)
	_musica.stream = son
	_musica.volume_db = MUSICA_MENU_DB if suena == "menu" else (MUSICA_MAPA_DB if suena in DE_MAPA else MUSICA_DB)
	add_child(_musica)
	_musica.play(_por_donde.get(suena, 0.0))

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
		if anda and (a.cerrado or a.ruge) and (a is Helicoptero) == heli and lejos < record and not partida.red.dedicado:
			record = lejos
			mejor = a
	if voz.playing != (mejor != null):
		voz.playing = mejor != null
	if mejor:
		voz.global_position = mejor.global_position
		voz.pitch_scale = 0.7 + 0.4 * (mejor as Helicoptero).potencia if heli else (0.8 + absf(mejor.rapidez) / Auto.VEL_MAX * 1.7 if mejor.cerrado else 1.3 + absf(mejor.rapidez) / mejor.tope_veloz() * 2.4)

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
	_elegir_musica()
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
