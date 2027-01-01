class_name Peleador
extends CharacterBody3D
# Personaje. Jugador, bot o red solo rellenan las "órdenes"; paso() hace el resto.
# Los estados que uno mismo empieza (golpe, patada, tackle) se predicen en el cliente.
# Los que impone otro (caer, ser agarrado, morir) los decide el servidor: ver imponer().
enum E { NORMAL, GOLPE1, GOLPE2, GOLPE3, BATAZO, PATADA, TACKLE, RODAR, GOLPEADO, CAIDO, AGARRADO, AGARRE, MUERTO, MONTADO, TAJO, BATE2, BATE3, TAJO2, TAJO3, HACHA1, HACHA2, HACHA3, TREPAR, AVISO, EMBISTE, BRINCO, GIRA, ATONTADO, GANCHO, COLUMPIO, ATADO, BAILE }
# Causas de muerte: cada una tiene su animación.
enum M { BALA, CABEZA, GOLPE, CORTE, EXPLOSION, ATROPELLO, CAIDA, ESCOPETA, FUEGO, ACIDO }
const CAUSA := {"bala": M.BALA, "melee": M.GOLPE, "patada": M.GOLPE, "auto": M.ATROPELLO, "explosion": M.EXPLOSION, "misil": M.EXPLOSION, "caida": M.CAIDA, "aplastado": M.CAIDA, "fuego": M.FUEGO, "acido": M.ACIDO}
const CAIDA_LIBRE := 7.0 # metros que se pueden caer sin lastimarse
const DURA := {E.ATADO: 1.9, E.GOLPE1: 0.3, E.GOLPE2: 0.3, E.GOLPE3: 0.44, E.BATAZO: 0.55, E.TAJO: 0.5, E.RODAR: 0.45, E.GOLPEADO: 0.32, E.CAIDO: 1.3, E.AGARRADO: 1.2, E.AGARRE: 1.2, E.BATE2: 0.5, E.BATE3: 0.7, E.TAJO2: 0.46, E.TAJO3: 0.6, E.HACHA1: 0.64, E.HACHA2: 0.6, E.HACHA3: 0.8, E.TREPAR: 0.42}
# Golpes en cadena. estado -> [siguiente, cuándo pega, desde cuándo se encadena, daño, ¿tira al rival?]
const COMBO := {
	E.GOLPE1: [E.GOLPE2, 0.12, 0.22, 1.0, false], E.GOLPE2: [E.GOLPE3, 0.12, 0.22, 1.0, false], E.GOLPE3: [E.GOLPE1, 0.12, 9.0, 1.75, true],
	E.BATAZO: [E.BATE2, 0.2, 0.36, 1.0, false], E.BATE2: [E.BATE3, 0.17, 0.33, 0.85, false], E.BATE3: [E.BATAZO, 0.24, 9.0, 1.2, true],
	E.TAJO: [E.TAJO2, 0.18, 0.32, 1.0, false], E.TAJO2: [E.TAJO3, 0.15, 0.3, 0.8, false], E.TAJO3: [E.TAJO, 0.18, 9.0, 1.15, true],
	E.HACHA1: [E.HACHA2, 0.26, 0.44, 1.0, false], E.HACHA2: [E.HACHA3, 0.24, 0.42, 0.9, false], E.HACHA3: [E.HACHA1, 0.32, 9.0, 1.1, true],
}
const PRIMER_GOLPE := {Armas.PUNOS: E.GOLPE1, Armas.BATE: E.BATAZO, Armas.ESPADA: E.TAJO, Armas.HACHA: E.HACHA1}
const VIDA_MAX := 100
const CHALECO_MAX := 75 # balas y la mitad de las explosiones le pegan primero al chaleco; el casco tapa la cabeza
const RETROCESO := 4.2 # metros por segundo que la minigun lo lleva para atrás
const CORRE_Y_DISPARA := false # true: vuelve a como era antes, correr y disparar a la vez
const LENTO := 3.2 # velocidad mientras dispara
const QUEMA_FUERTE := 2.0 # segundos prendido hasta que el fuego se agranda
const QUEMA_TOTAL := 6.5
const CAMINAR := 5.0
const CORRER := 9.0
const SALTO := 8.5
const GRAVEDAD := 24.0
const ESPERA_REAPARECER := 2.0
const PROTECCION := 2.0

var partida: Partida
var nombre := ""
var color := Color.WHITE
var estilo := "B"
var poder := 0 # ver poderes.gd
var volando := false
var espera_poder := 0.0
var espera_lazo := 0.0
var largo_soga := 0.0
var enlazado: Node3D # a quién o qué tiene agarrado con el lazo
var enlazado_por: Peleador
var t_lazo := 0.0
var _t_poder := 9.0 # hace cuánto lo usó
var _acostado := 0.0
var _t_estela := 0.0
var _nudos: MeshInstance3D
var activo := true # lugar ocupado por alguien o por un bot
# Órdenes
var mover := Vector2.ZERO # x = derecha, y = adelante
var correr := false
var saltar := false
var rodar := false # Shift: tackle si corre, rodada si no
var atacar := false
var apuntar := false # con armas melee: bloquear
var freno := false
var agachar := false
var pide_soltar := false # G: tira el arma que tiene en la mano
var pide_recargar := false
var pide_gancho := false # Q: gancho
var pide_morir := false # T: morir y reaparecer, por si queda trabado
var pide_baile := false
var bailarin := 0.0 # segundos que baila un bot antes de seguir; 0: hasta que quiera
var pide_auto := false # E: agarrar arma o usar el auto
var giro := 0.0
var inclinacion := 0.0
var punto_mira := Vector3.ZERO
# Estado
var encima := false # la cámara está pegada al cuerpo
var primera := false # el jugador local está mirando desde sus ojos
var externo := false # lo mueve la red, no su propio _physics_process
var vida := VIDA_MAX
var vida_max := VIDA_MAX
var _t_voz := 2.0
var rol := {} # enemigo de la campaña: ver enemigos.gd
var escala := 1.0
var vel_embiste := 14.0
var bajas := 0
var muertes := 0
var cuenta := {} # para los premios del final: ver risas.gd
var estado := E.NORMAL
var t_estado := 0.0
var impuestos := 0 # cuántas veces otro le cambió el estado
var rumbo := 0.0 # hacia dónde mira el cuerpo
var slots: Array[int] = [-1, Armas.PUNOS, -1, -1] # arma de cada slot, del 1 al 3
var slot := 1
var arma := Armas.PUNOS
var balas: Array[int] = []
var reservas: Array[int] = []
var recargando := 0.0
var espera_ataque := 0.0
var espera_rodar := 0.0
var espera_gancho := 0.0
var _soga: MeshInstance3D
var reaparece := 0.0
var chaleco := 0
var quema := 0.0 # segundos que lleva prendido fuego; 0 es que no
var _quemo: Peleador = null
var _t_quema := 0.0
var _ignifugo := 0.0 # recién apagado: no se vuelve a prender enseguida
var _t_llama := 0.0
var sobre: Auto = null # vehículo sobre el que está parado
var sobre_pos := Vector3.ZERO # su lugar, visto desde el vehículo
var proteccion := 0.0
var auto: Auto = null
var paracaidas := false
var _tela: MeshInstance3D
var equipo := 0 # 1 azul, 2 rojo; solo cuenta si la partida es por equipos
var agachado := false
var muerte := 0 # causa (M), más 10 si lo mataron por la espalda
var marcado := 0.0 # segundos que el jugador local lo ve a través de las paredes
var _postura := 0.0 # 0 parado, 1 agachado
var _pico := 0.0 # punto más alto de la caída actual
var _ultimo: Peleador = null # quién lo golpeó último: se lleva la kill si se cae
var _t_ultimo := 0.0
var _firme := 0.0 # tiempo sin que lo puedan volver a tirar
var _empuje := Vector3.ZERO
var _dir := Vector3.FORWARD
var _avance := 0.0
var _sigue := -1 # golpe que continúa la cadena si vuelve a atacar pronto
var _t_sigue := 0.0
var _arranque := 0.0 # minigun: cuánto hace que gira
var _barcos_libres: Array[Auto] = [] # los que se mueven, que no frenan al que nada
var trepa_a: Auto # si se está subiendo a un vehículo, _desde y _hasta van medidos desde él
var _desde := Vector3.ZERO # trepar: de dónde a dónde
var _hasta := Vector3.ZERO
var _hecho := false
var _t_tiro := 9.0
const AIRE := 14.0
var aire := AIRE
var nadando := false
var _nadaba := false
var _t_brinco := 0.0
var _burbujas := 0.0
var _forma: CollisionShape3D
var _cuerpo: Cuerpo
var _sombra: MeshInstance3D
var _pose := {}
var _fase := 0.0
var _arma_vista := -1
var _vida_vista := VIDA_MAX
var _estado_visto := E.NORMAL
var _dolor := 0.0
var _destello: StandardMaterial3D
var _estela: MeshInstance3D
var _t_vista := 0.0
var _tapado := false
var _goteo := 0.0
var _vuela := false # la pose de muerte no se apoya en el piso
var _rapida := false
static var _silueta: StandardMaterial3D

func _ready() -> void:
	Partida.suavizar(self)
	collision_layer = 2
	collision_mask = 1 | 4
	platform_floor_layers = 1 # a los vehículos los sigue _seguir_vehiculo
	platform_wall_layers = 0
	_forma = CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.38
	capsula.height = 1.8
	_forma.shape = capsula
	_forma.position.y = 0.9
	add_child(_forma)
	for a in Armas.LISTA:
		balas.append(a.get("cargador", 0))
		reservas.append(a.get("reserva", 0))
	_armar_cuerpo()
	_destello = StandardMaterial3D.new()
	_destello.albedo_color = Color(1, 0.25, 0.2, 0.55)
	_destello.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_destello.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_estela = MeshInstance3D.new()
	_estela.mesh = _malla_estela()
	_estela.material_override = _material_estela()
	_estela.hide()
	add_child(_estela)
	_sombra = Util.sombra(self, Vector2(1.3, 1.3))
	_sombra.top_level = true

# El tamaño y las reglas salen del estilo: así son iguales en todas las PCs.
func _tomar_rol() -> void:
	rol = Poderes.DATOS[poder] if poder else Enemigos.rol(estilo)
	escala = rol.get("escala", 1.0)
	var c: CapsuleShape3D = _forma.shape
	c.height = 1.8 * escala
	c.radius = 0.38 * escala
	_forma.position.y = c.height * 0.5

func _armar_cuerpo() -> void:
	_tomar_rol()
	_cuerpo = Cuerpo.new(rol.get("estilo", estilo) if poder else estilo)
	add_child(_cuerpo)
	_cuerpo.hornear()
	_cabezon = 1.0

func poner_estilo(e: String) -> void:
	if e == estilo or not Cuerpo.ESTILOS.has(e):
		return
	estilo = e
	if _cuerpo:
		_cuerpo.free()
		_armar_cuerpo()
		_arma_vista = -1
		_pose = {}

# Se transforma, o vuelve a ser el de siempre. Las armas que tenía se pierden.
func poner_poder(n: int) -> void:
	if n == poder:
		return
	poder = n
	volando = false
	espera_poder = 0.4
	espera_lazo = 0.0
	enlazado = null
	_t_poder = 9.0
	_acostado = 0.0
	if _cuerpo:
		_cuerpo.free()
		_armar_cuerpo()
		_arma_vista = -1
		_pose = {}
	vida_max = rol.vida if n else VIDA_MAX
	if n:
		if not partida.red.es_cliente():
			vida = vida_max
			chaleco = 0
			apagar()
			slots.assign([-1, Armas.PUNOS, Armas.RAYOS if n == Poderes.COLIBRI else -1, -1])
			slot = 2 if n == Poderes.COLIBRI else 1
			revisar_slot()
		_vida_vista = vida
		partida.efectos.explosion(pecho(), 0.5)
		partida.sonidos.en("rugido" if n >= Poderes.MAMUT else "propulsor", pecho())
		if self == partida.local:
			partida.hud.aviso("¡Ahora sos %s!" % Poderes.nombre(n), 3.0)

func aliado(o: Peleador) -> bool:
	if o == null or o == self:
		return false
	if partida.mapa.gigante: # todos contra el robot
		return (auto is Gigante) == (o.auto is Gigante)
	# Los que comparten vehículo no se lastiman entre ellos, aunque jueguen todos contra todos
	return auto != null and auto == o.auto or partida.con_equipos and equipo > 0 and equipo == o.equipo

# Al que maneja un auto o pilotea nada lo lastima. En la bici, y a los pasajeros, sí.
func adentro() -> bool:
	return auto != null and auto.cerrado and auto.tapado and auto.conductor == self

# Maneja algo con las dos manos: no puede disparar.
func al_volante() -> bool:
	return auto != null and auto.conductor == self and not auto is Bici and not con_mochila()

# Vuela con la mochila y las manos libres: dispara como si fuera a pie.
func con_mochila() -> bool:
	return auto is Cohete and (auto as Cohete).armada()

# Buggy: el que maneja también dispara.
func artilla() -> bool:
	return auto is Buggy and auto.conductor == self

func en_torreta() -> bool:
	return auto is Barco and (auto as Barco).tiene_torreta(self)

# Cuánta agua hay de los pies a la superficie.
func hondura() -> float:
	return maxf(0.0, partida.mapa.agua_en(global_position) - global_position.y) if auto == null else 0.0

func sumergido() -> bool:
	return nadando and hondura() > 2.15

func pilotea() -> bool:
	return adentro() and auto is Helicoptero

func pasajero() -> bool:
	return auto != null and auto.conductor != self

func en_pie() -> bool:
	return vivo() and estado not in [E.CAIDO, E.AGARRADO, E.MONTADO]

func vivo() -> bool:
	return activo and vida > 0

func pecho() -> Vector3:
	return global_position + Vector3(0, 0.5 if en_piso() else (0.75 if agachado else 1.2), 0) * escala

func ojo() -> Vector3:
	return global_position + Vector3(0, 1.62 - 0.62 * _postura, 0)

# Altura hasta donde le pueden pegar.
func alto() -> float:
	return 0.4 if en_piso() else (0.95 if agachado else 1.55) * escala

# Apunta con la mira del arma: tiro exacto desde el ojo.
func en_mira() -> bool:
	return apuntar and poder == 0 and estado == E.NORMAL and not nadando and not al_volante() and not en_torreta() and not Armas.LISTA[arma].melee

func en_piso() -> bool:
	return estado in [E.CAIDO, E.AGARRADO, E.AGARRE, E.MUERTO] and t_estado > 0.3 and t_estado < 0.95

func bloqueando() -> bool:
	return apuntar and poder == 0 and estado == E.NORMAL and Armas.LISTA[arma].melee and auto == null

func derribable() -> bool:
	return vivo() and not rol.has("peso") and not adentro() and _firme <= 0.0 and proteccion <= 0.0 and estado not in [E.CAIDO, E.AGARRADO, E.AGARRE, E.MONTADO] and not (estado == E.RODAR and t_estado < 0.3)

# --- Armas ---

func elegir_slot(n: int) -> void:
	if n < 1 or n > 3 or slots[n] < 0:
		return
	slot = n
	if arma != slots[n]:
		arma = slots[n]
		recargando = 0.0
		if not Armas.LISTA[arma].melee:
			espera_ataque = maxf(espera_ataque, 0.15)

func slot_vecino(paso_: int) -> void:
	for i in range(1, 4):
		var n := posmod(slot - 1 + paso_ * i, 3) + 1
		if slots[n] >= 0:
			elegir_slot(n)
			return

# El slot está vacío: en el 1, eso es pelear a piñas.
func libre(s: int) -> bool:
	return slots[s] <= Armas.PUNOS

func sin_balas() -> bool:
	return not Armas.LISTA[arma].melee and balas[arma] <= 0 and reservas[arma] <= 0

# La mejor arma con balas; si no queda ninguna, el slot de melee.
func slot_con_balas() -> int:
	for s in [3, 2]:
		if slots[s] >= 0 and balas[slots[s]] + reservas[slots[s]] > 0:
			return s
	return 1

func revisar_slot() -> void:
	if slots[slot] < 0:
		slot = 1
	elegir_slot(slot)

# Solo en el servidor o en local. Con las manos vacías, la empuña.
func recibir_arma(n: int, cargadas: int, reserva: int, a_la_mano := false) -> void:
	var s: int = Armas.LISTA[n].slot
	slots[s] = n
	balas[n] = cargadas
	reservas[n] = reserva
	if arma == Armas.PUNOS or a_la_mano:
		slot = s
	revisar_slot()

func soltar_arma(hacia: Vector3) -> void:
	if arma == Armas.PUNOS or poder or partida.red.es_cliente():
		return
	partida.objetos.soltar(arma, balas[arma], reservas[arma], global_position, hacia, self)
	slots[slot] = Armas.PUNOS if slot == 1 else -1
	revisar_slot()

# Un arma sin una sola bala no sirve: se descarta. En línea lo decide el servidor.
func _descartar_vacia() -> void:
	if self == partida.local:
		partida.hud.aviso("%s sin balas: la tiraste" % Armas.LISTA[arma].nombre, 1.5)
	slots[slot] = -1
	slot = slot_con_balas()
	revisar_slot()

func recargar() -> void:
	var a := Armas.LISTA[arma]
	if not a.melee and recargando <= 0.0 and balas[arma] < a.cargador and reservas[arma] > 0:
		recargando = a.recarga

# --- Aparecer, órdenes ---

func aparecer(pos: Vector3) -> void:
	if auto:
		auto.bajar(self)
	poner_poder(0)
	global_position = pos
	velocity = Vector3.ZERO
	_empuje = Vector3.ZERO
	vida_max = partida.campana.vida_de(self) if partida.campana.activa else VIDA_MAX
	vida = vida_max
	proteccion = PROTECCION
	recargando = 0.0
	espera_ataque = 0.0
	espera_rodar = 0.0
	_pico = pos.y
	paracaidas = false
	chaleco = 0
	quema = 0.0
	sobre = null
	_ultimo = null
	slots.assign([-1, Armas.PUNOS, Armas.PISTOLA, -1])
	slot = 2
	partida.sorpresa.armar(self)
	llenar_balas()
	revisar_slot()
	volver_a_pararse()
	activar(activo)
	reset_physics_interpolation()
	partida.dar_mochila(self)

# Un compañero lo levanta: sigue con las armas que tenía.
func levantar(con: int) -> void:
	vida = con
	proteccion = PROTECCION
	_ultimo = null
	velocity = Vector3.ZERO
	_pico = global_position.y
	volver_a_pararse()

var _cabezon := 1.0
func cabezon(k: float) -> void:
	if k != _cabezon and _cuerpo and _cuerpo.esqueleto:
		_cabezon = k
		_cuerpo.esqueleto.set_bone_pose_scale(_cuerpo.esqueleto.find_bone("cabeza"), Vector3.ONE * k)

func volver_a_pararse() -> void:
	estado = E.NORMAL
	t_estado = 0.0
	_firme = 0.0
	marcado = 0.0
	agachado = false
	collision_layer = 2
	_vida_vista = vida

func poner_activo(si: bool) -> void:
	activo = si
	if si:
		aparecer(partida.mejor_aparicion(self))
	else:
		if auto:
			auto.bajar(self)
		activar(false)

func llenar_balas() -> void:
	for i in balas.size():
		balas[i] = Armas.LISTA[i].get("cargador", 0)
		reservas[i] = Armas.LISTA[i].get("reserva", 0)

func soltar_ordenes() -> void:
	mover = Vector2.ZERO
	correr = false
	atacar = false
	apuntar = false
	freno = false
	agachar = false
	_soltar_toques()

func _soltar_toques() -> void:
	saltar = false
	rodar = false
	pide_recargar = false
	pide_auto = false
	pide_soltar = false
	pide_gancho = false
	pide_morir = false
	pide_baile = false

func activar(si: bool) -> void:
	visible = si
	_sombra.visible = si
	_forma.disabled = not si

# --- Daño: solo decide el servidor (o la partida local) ---

# tipo: "bala", "melee", "patada", "auto", "explosion", "misil", "caida", "fuego", "acido", "aplastado". causa: animación de muerte (M). Devuelve false si no le hizo nada.
func danar(cantidad: int, empuje: Vector3, autor: Peleador, tipo := "bala", causa := -1) -> bool:
	if partida.red.es_cliente() or not vivo() or proteccion > 0.0 or (estado == E.RODAR and t_estado < 0.3) or aliado(autor):
		return false
	if partida.campana.activa:
		if partida.campana.en_cine or partida.campana.es_actor(self) or rol.get("modo", "") == "vecino" or (tipo == "fuego" and rol.has("ignifugo")) or (tipo == "caida" and rol.has("peso")):
			return false
		if autor and tipo in ["melee", "patada"] and partida.campana.por_sorpresa(autor, self):
			cantidad = 999
		if rol.has("coraza") and autor and estado not in [E.ATONTADO, E.AVISO] and (Basis(Vector3.UP, giro) * Vector3.FORWARD).dot(autor.global_position - global_position) > 0.0:
			cantidad = ceili(cantidad * 0.45) # de frente casi no le entra
			partida.sonar("metal", pecho())
		if rol.has("peso"):
			if autor and tipo in ["bala", "explosion", "fuego"] and autor.auto == null:
				cantidad = _aguantar(cantidad, autor, causa)
			cantidad = mini(cantidad, 90) * (2 if estado == E.ATONTADO else 1)
			empuje = Vector3.ZERO
	if estado == E.MONTADO and tipo != "misil" and enlazado_por == null:
		return false
	if estado in [E.CAIDO, E.AGARRADO, E.AGARRE] and tipo not in ["explosion", "misil", "caida", "fuego", "acido", "aplastado"]:
		if tipo != "bala":
			return false
		cantidad = ceili(cantidad * 0.5)
	if tipo == "melee" and bloqueando() and empuje.dot(Basis(Vector3.UP, giro) * Vector3.FORWARD) < 0.0:
		partida.golpe(pecho(), false)
		cantidad = ceili(cantidad * 0.15)
		empuje *= 0.3
	if autor and autor != self:
		_ultimo = autor
		_t_ultimo = 4.0
		cantidad = maxi(1, roundi(cantidad * partida.factor_dano(autor, self)))
	if chaleco > 0 and causa == M.CABEZA: # el casco: vale como un tiro al cuerpo
		cantidad = maxi(1, roundi(cantidad / multiplo_cabeza()))
		causa = M.BALA
	if chaleco > 0 and tipo in ["bala", "explosion"]:
		var tapa := mini(chaleco, cantidad if tipo == "bala" else cantidad / 2)
		chaleco -= tapa
		cantidad -= tapa
		empuje *= 0.5
		partida.sonar("metal" if chaleco > 0 else "derrumbe", pecho())
	if adentro(): # todo el daño es para el vehículo, que puede explotar y bajarlo
		auto.danar(cantidad, autor)
		return true
	if partida.sorpresa.cual == Sorpresa.C.LUNA and tipo == "caida":
		return false
	if partida.sorpresa.cual == Sorpresa.C.UN_TOQUE and autor and autor != self:
		cantidad = 999
	vida = maxi(0, vida - cantidad)
	partida.dolor(self, autor)
	if vida == 0:
		_morir(empuje, autor, causa if causa >= 0 else CAUSA.get(tipo, M.EXPLOSION))
	else:
		_empuje += empuje
		if estado == E.BAILE:
			estado = E.NORMAL
	return true

# A los jefes, las armas que tiran sin parar les hacen menos (Armas "jefe"), y en la cabeza un tercio más en vez del
# doble. Lo que se pierde al redondear queda para el próximo tiro.
func multiplo_cabeza() -> float:
	return Armas.CABEZA if partida.campana.activa else Armas.CABEZA_VERSUS

var _resto := 0.0
func _aguantar(cantidad: int, autor: Peleador, causa: int) -> int:
	var real: float = cantidad * Armas.LISTA[autor.arma].get("jefe", 1.0) * (1.35 / Armas.CABEZA if causa == M.CABEZA else 1.0) + _resto
	_resto = real - int(real)
	return int(real)

# Lo que se lastima al salir revoleado por el lazo.
func danar_enlazado(cantidad: int, autor: Peleador) -> void:
	if danar(cantidad, Vector3.ZERO, autor, "misil"):
		partida.acierto(autor, false, not vivo(), self)

# --- Fuego: empieza chico; si no rueda (Shift), a los 2 segundos se agranda y lastima mucho más ---

func prender(autor: Peleador) -> void:
	if partida.red.es_cliente() or not vivo() or adentro() or proteccion > 0.0 or rol.has("ignifugo") or rol.get("modo", "") == "vecino" or partida.campana.en_cine or _ignifugo > 0.0 or estado in [E.RODAR, E.MONTADO] or aliado(autor):
		return
	if autor:
		_quemo = autor
	if quema <= 0.0:
		quema = 0.01
		_t_quema = 0.5
	else: # le siguen echando fuego: no se le pasa
		quema = minf(quema, QUEMA_FUERTE + 1.0)

func apagar() -> void:
	quema = 0.0
	_ignifugo = 0.8
	partida.sonar("apagar", pecho())

func _arder(delta: float) -> void:
	_ignifugo -= delta
	if quema <= 0.0:
		_quemo = null
		return
	if adentro():
		quema = 0.0
	elif estado == E.RODAR and t_estado > 0.12:
		apagar()
	else:
		quema += delta
		_t_quema -= delta
		if quema > QUEMA_TOTAL:
			quema = 0.0
		elif _t_quema <= 0.0:
			_t_quema = 0.5
			danar(3 if quema < QUEMA_FUERTE else 9, Vector3.ZERO, _quemo, "fuego")

# En la campaña no muere (habría que ir a levantarlo a donde está trabado): vuelve al lado del equipo.
func rendirse() -> void:
	if not vivo() or partida.campana.en_cine or partida.terminada:
		return
	if partida.campana.activa:
		if auto:
			auto.bajar(self)
		var lugar := partida.campana.aparicion(self)
		imponer(E.CAIDO, Vector3.ZERO)
		estado = E.NORMAL
		global_position = lugar
		_pico = lugar.y
		proteccion = maxf(proteccion, 1.0)
		return
	vida = 0
	_morir(Vector3.ZERO, self, M.CAIDA)

func _morir(empuje: Vector3, autor: Peleador, causa: int) -> void:
	muertes += 1
	quema = 0.0
	sobre = null
	reaparece = ESPERA_REAPARECER
	if auto:
		auto.bajar(self)
	if partida.campana.es_heroe(self):
		reaparece = 1.0 # lo tiene que levantar un compañero: ver campana.gd
	else:
		if not partida.campana.activa or randf() < 0.45:
			partida.objetos.soltar(Objetos.BOTIQUIN if partida.campana.activa and randf() < 0.35 else Objetos.MUNICION, 0, 0, global_position, -empuje, self)
		soltar_arma(empuje)
	var h := Vector3(empuje.x, 0, empuje.z)
	var fuerza := h.limit_length(9.0) * 1.1
	h = h.normalized()
	var de_atras := h.dot(Basis(Vector3.UP, rumbo) * Vector3.FORWARD) > 0.3
	var vel := Vector3.ZERO
	match causa:
		M.BALA: vel = h * 3.0 + Vector3.UP * 1.2
		M.CABEZA: vel = h * 1.4 + Vector3.UP * 0.6
		M.CORTE: vel = h * 1.0
		M.GOLPE: vel = h * 5.0 + Vector3.UP * 3.8
		M.ESCOPETA: vel = h * 9.0 + Vector3.UP * 3.0
		M.CAIDA, M.FUEGO, M.ACIDO: vel = Vector3.ZERO
		_: vel = fuerza + Vector3.UP * clampf(3.5 + empuje.y * 0.6, 3.5, 9.0)
	imponer(E.MUERTO, vel)
	muerte = causa
	if causa in Risas.GRACIOSAS and not rol.has("peso") and not partida.campana.es_heroe(self) and randf() < partida.risas:
		muerte += 20
		partida.risa(self)
	elif de_atras and causa in [M.BALA, M.CABEZA, M.CORTE]: # por la espalda: cae de cara
		muerte += 10
		rumbo += PI
	collision_layer = 0
	partida.anotar_baja(autor, self)
	partida.campana.murio(self)

# Cambio de estado que decide otro. El cuerpo queda mirando a quien lo empujó.
func imponer(e: E, vel: Vector3, mirando := true) -> void:
	if rol.has("peso") and e in [E.GOLPEADO, E.CAIDO, E.AGARRADO, E.MONTADO]: # a los grandes no los mueve nadie
		return
	if auto and not adentro(): # un golpe lo baja de la bici o de la ventana; un roce no
		if e == E.GOLPEADO:
			return
		auto.bajar(self)
	paracaidas = false
	estado = e
	t_estado = 0.0
	impuestos = (impuestos + 1) % 1000
	velocity = vel
	_empuje = Vector3.ZERO
	recargando = 0.0
	_hecho = true
	if mirando and Vector2(vel.x, vel.z).length() > 0.3:
		rumbo = atan2(vel.x, vel.z)

func derribar(vel: Vector3) -> void:
	if derribable():
		imponer(E.CAIDO, vel)

# --- Simulación ---

func _physics_process(delta: float) -> void:
	if not externo:
		paso(delta)

# Un tic de simulación con las órdenes actuales.
func paso(delta: float) -> void:
	if activo:
		_simular(delta)
		if partida.mapa.costado: # todo pasa en un plano
			global_position.z = 0.0
			velocity.z = 0.0
	_soltar_toques()

func _simular(delta: float) -> void:
	var cliente := partida.red.es_cliente()
	espera_ataque -= delta
	espera_rodar -= delta
	espera_gancho -= delta
	espera_poder -= delta
	if poder == Poderes.BOLEADOR and not cliente:
		Poderes.llevar(self, delta)
	if enlazado_por and (not is_instance_valid(enlazado_por) or enlazado_por.enlazado != self):
		enlazado_por = null
		if estado == E.MONTADO and not cliente:
			imponer(E.CAIDO, Vector3.ZERO)
	proteccion -= delta
	_firme -= delta
	t_estado += delta
	_t_tiro += delta
	_t_ultimo -= delta
	_t_sigue -= delta
	var h := hondura()
	nadando = h > (1.15 if nadando else 1.3)
	_soltar_barcos()
	if h > 0.8 and quema > 0.0 and not cliente:
		apagar()
	_cambiar_postura(delta)
	if not cliente and estado != E.MUERTO:
		_arder(delta)
	_seguir_vehiculo()
	if estado == E.MUERTO:
		if cliente:
			return
		_deslizar(Vector3.ZERO, 14.0 if is_on_floor() else 1.0, delta)
		if partida.campana.es_heroe(self):
			return
		reaparece -= delta
		if reaparece <= 0.0 and partida.campana.activa:
			poner_activo(false)
		elif reaparece <= 0.0 and not partida.terminada:
			aparecer(partida.mejor_aparicion(self))
		return
	if pide_morir and not cliente and not auto is Gigante:
		rendirse()
		return
	if pide_auto and not cliente and estado == E.NORMAL:
		partida.usar(self)
	if pide_soltar and not cliente and estado == E.NORMAL and auto == null:
		soltar_arma(Basis(Vector3.UP, giro) * Vector3.FORWARD)
	if not cliente and estado == E.NORMAL and sin_balas() and espera_ataque <= 0.0:
		_descartar_vacia()
	if pide_recargar:
		recargar()
	if recargando > 0.0:
		recargando -= delta
		if recargando <= 0.0:
			var pone := mini(Armas.LISTA[arma].cargador - balas[arma], reservas[arma])
			balas[arma] += pone
			reservas[arma] -= pone
	if auto:
		_manejando(delta)
		return
	match estado:
		E.NORMAL: _normal(delta)
		E.TREPAR: _trepando()
		E.GANCHO: _colgando(delta)
		E.COLUMPIO: Poderes.columpiarse(self, delta)
		E.EMBISTE: _embistiendo(delta)
		E.BAILE: _bailando(delta)
		E.BRINCO: _deslizar(Vector3(velocity.x, 0, velocity.z), 0.0, delta)
		E.GIRA: _deslizar(_dir * 6.2, 60.0, delta)
		E.PATADA: _pateando(delta)
		E.MONTADO: pass # lo mueve el misil: ver misiles.gd
		E.TACKLE: _tackleando(delta)
		E.RODAR:
			_deslizar(_dir * lerpf(11.5, 7.0, t_estado / DURA[E.RODAR]), 90.0, delta)
			_terminar_estado()
		E.GOLPEADO:
			_deslizar(Vector3.ZERO, 16.0, delta)
			_terminar_estado()
		_ when COMBO.has(estado): _golpeando(delta)
		_:
			var veloz := Vector3(velocity.x, 0, velocity.z)
			if veloz.length() > 4.0:
				partida.rompibles.atravesar(self, veloz.normalized(), true)
				if estado == E.MUERTO: # lo que atravesó explotó
					return
			_deslizar(Vector3.ZERO, 13.0 if is_on_floor() else 1.5, delta)
			if t_estado >= DURA.get(estado, INF):
				_firme = 0.7
			_terminar_estado()
	if global_position.y < -10.0 and not cliente:
		proteccion = 0.0
		vida = 0
		_morir(Vector3.ZERO, culpable(), M.CAIDA)

# Nada: Ctrl se sumerge, soltarlo vuelve a flotar. Solo pistolas y golpes.
func _nadar(dir: Vector3, delta: float) -> void:
	var a := Armas.LISTA[arma]
	if saltar and hondura() < 1.7: # salto de delfín, para salir del agua
		velocity.y = 6.0
		_t_brinco = 0.25
	if dir.length() > 0.3 and hondura() < 1.7 and _buscar_borde(dir.normalized()):
		return
	_deslizar(dir * (6.2 if correr else 4.4) * (0.85 if sumergido() else 1.0), 16.0, delta)
	if atacar and espera_ataque <= 0.0 and recargando <= 0.0 and not sumergido():
		if a.melee:
			_pegar_en_bici(a)
		elif a.slot == 2:
			_disparar(a)
	var veloz := Vector2(velocity.x, velocity.z).length()
	rumbo = lerp_angle(rumbo, atan2(-velocity.x, -velocity.z) if veloz > 1.5 and _t_tiro > 0.5 else giro, 0.2)

func _manejando(delta: float) -> void:
	_pico = global_position.y
	if not pasajero() and not partida.red.es_cliente():
		auto.ordenes(self)
	rumbo = auto.rumbo
	if pilotea():
		if atacar and espera_ataque <= 0.0 and not (auto as Helicoptero).cayendo:
			_ametrallar(auto as Helicoptero)
		if apuntar and partida.mapa.misiles_heli:
			(auto as Helicoptero).tirar_misiles(self)
	elif artilla():
		if atacar and espera_ataque <= 0.0:
			var boca := (auto as Buggy).boca(self)
			espera_ataque = Armas.TORRETA.cadencia * 1.5
			_t_tiro = 0.0
			_tirar(Armas.TORRETA, boca, (punto_mira - boca).normalized(), boca, Armas.TORRETA.dispersion, 0.2)
	elif en_torreta():
		if atacar and espera_ataque <= 0.0:
			var b := auto as Barco
			espera_ataque = Armas.TORRETA.cadencia * 1.3
			_t_tiro = 0.0
			_tirar(Armas.TORRETA, b.boca(self), (punto_mira - b.boca(self)).normalized(), b.boca(self), Armas.TORRETA.dispersion, 0.2)
	elif not al_volante():
		var a := Armas.LISTA[arma]
		_arranque = move_toward(_arranque, 1.0 if atacar else 0.0, delta)
		# Tira para cualquier lado, en todo momento: con mira o sin mira
		if atacar and espera_ataque <= 0.0 and a.melee:
			_pegar_en_bici(a)
		elif atacar and not a.melee and espera_ataque <= 0.0 and recargando <= 0.0 and _arranque >= a.get("arranque", 0.0):
			_disparar(a)

func _pegar_en_bici(a: Dictionary) -> void:
	espera_ataque = 0.45
	_t_tiro = 0.0
	partida.sonidos.en("aire", pecho())
	var o := rival_cercano(a.alcance + 0.5, 0.1)
	if o and not partida.red.es_cliente() and _llega(o) and o.danar(a.dano, _dir * 2.0, self, "melee"):
		partida.golpe(o.pecho(), false)
		if o.vivo() and o.derribable():
			o.imponer(E.GOLPEADO, (o.global_position - global_position).normalized() * 3.0)

# Minigun del helicóptero: no se gasta. Tira adonde apunta la mira, siempre que quede adelante.
func _ametrallar(h: Helicoptero) -> void:
	var desde := h.canon()
	var hacia := (punto_mira - desde).normalized()
	if hacia.dot(-h.global_basis.z) < 0.2:
		return
	espera_ataque = Armas.TORRETA.cadencia
	_t_tiro = 0.0
	_tirar(Armas.TORRETA, desde, hacia, desde, Armas.TORRETA.dispersion, 0.25)

# Parado sobre un vehículo, se mueve con él.
func _seguir_vehiculo() -> void:
	if sobre == null:
		return
	if not is_instance_valid(sobre) or auto or estado == E.MONTADO:
		sobre = null
		return
	var d := sobre.global_transform * sobre_pos - global_position
	if d.length() > 3.0: # el vehículo reapareció en otro lado
		sobre = null
	elif d.length() > 0.0005:
		add_collision_exception_with(sobre)
		move_and_collide(d)
		remove_collision_exception_with(sobre)

func _ver_sobre() -> void:
	sobre = null
	if not is_on_floor():
		return
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_normal().y > 0.6 and c.get_collider() is Auto:
			sobre = c.get_collider()
			sobre_pos = sobre.global_transform.affine_inverse() * global_position

func _terminar_estado() -> void:
	if t_estado >= DURA.get(estado, INF):
		estado = E.NORMAL
		t_estado = 0.0

func _deslizar(meta: Vector3, acel: float, delta: float) -> void:
	var plano := Vector3(velocity.x, 0, velocity.z).move_toward(meta, acel * delta)
	if _empuje != Vector3.ZERO:
		plano += Vector3(_empuje.x, 0, _empuje.z)
		velocity.y += _empuje.y
		_empuje = Vector3.ZERO
	_t_brinco -= delta
	if nadando and _t_brinco <= 0.0:
		var flota := partida.mapa.agua_en(global_position) - (0.55 if estado in [E.MUERTO, E.CAIDO] else 1.4)
		var sube := -3.2 if agachar and estado == E.NORMAL and vivo() else clampf((flota - global_position.y) * 4.0, -3.0, 3.0)
		velocity = Vector3(plano.x, move_toward(velocity.y, sube, (70.0 if velocity.y < -4.0 else 26.0) * delta), plano.z) + partida.mapa.corriente(global_position) * minf(1.0, delta * 8.0)
		_pico = global_position.y
	else:
		velocity = Vector3(plano.x, velocity.y - GRAVEDAD * partida.sorpresa.gravedad() * delta, plano.z)
	move_and_slide()
	_ver_sobre()
	_pico = maxf(_pico, global_position.y)
	if is_on_floor():
		var caida := _pico - global_position.y
		_pico = global_position.y
		if partida.rompibles.pisar(self, caida):
			return
		if caida > CAIDA_LIBRE and vivo():
			_aterrizar(caida)

# El tackle y la rodada absorben cualquier caída. Si te caes o te tiran, duele según la altura.
func _aterrizar(caida: float) -> void:
	partida.efectos.polvo(global_position)
	partida.sonidos.en("golpe", global_position)
	if poder:
		Poderes.aterrizar(self, caida)
		return
	if partida.red.es_cliente() or estado in [E.TACKLE, E.RODAR, E.AGARRE]:
		return
	danar(ceili((caida - CAIDA_LIBRE) * 11.0), Vector3.ZERO, culpable(), "caida")
	if caida > 10.0 and vivo() and estado == E.NORMAL:
		imponer(E.CAIDO, Vector3.ZERO)

# Quién se lleva la kill si se cae, se quema o termina en el ácido.
func culpable() -> Peleador:
	return _ultimo if _t_ultimo > 0.0 else null

func _techo() -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.9, global_position + Vector3.UP * 1.85, 1)
	return not get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func _cambiar_postura(delta: float) -> void:
	agachado = (agachar and not nadando and estado == E.NORMAL and auto == null and (agachado or is_on_floor())) or (agachado and vivo() and auto == null and _techo())
	_postura = move_toward(_postura, float(agachado), delta / 0.15)
	var c: CapsuleShape3D = _forma.shape
	var mide := (1.15 if agachado else 1.8) * escala
	if not is_equal_approx(c.height, mide):
		c.height = mide
		_forma.position.y = c.height * 0.5

func _hacia_ordenes() -> Vector3:
	if partida.mapa.costado: # los bots se mueven también hacia los lados: acá es ir y venir
		return Vector3(clampf(mover.y + mover.x * 0.6, -1.0, 1.0) * (1.0 if sin(giro) < 0.0 else -1.0), 0, 0)
	return (Basis(Vector3.UP, giro) * Vector3(mover.x, 0, -mover.y)).limit_length(1.0)

# Baila en el lugar hasta que haga otra cosa o le peguen.
func _bailando(delta: float) -> void:
	_deslizar(Vector3.ZERO, 40.0, delta)
	var cansado := bailarin > 0.0 and t_estado > bailarin
	if mover.length() > 0.3 or atacar or apuntar or saltar or rodar or agachar or cansado or not is_on_floor():
		estado = E.NORMAL
		t_estado = 0.0
		bailarin = 0.0

func _normal(delta: float) -> void:
	var a := Armas.LISTA[arma]
	var dir := _hacia_ordenes()
	if nadando:
		_nadar(dir, delta)
		return
	if poder and Poderes.paso(self, dir, delta):
		return
	var piso := is_on_floor()
	if pide_baile and piso and mover.length() < 0.3 and not atacar:
		_dir = Basis(Vector3.UP, giro) * Vector3.FORWARD
		_empezar(E.BAILE)
		cuenta.bailes = cuenta.get("bailes", 0) + 1
		return
	var tirando: bool = not CORRE_Y_DISPARA and not a.melee and ((atacar and recargando <= 0.0 and not sin_balas()) or _t_tiro < 0.25)
	var corre := correr and not apuntar and not agachado and not tirando and dir.length() > 0.1
	var veloz := Vector2(velocity.x, velocity.z).length()
	# En el aire también se puede lanzar el tackle, si recién empieza a caer.
	if rodar and poder != Poderes.MAMUT and espera_rodar <= 0.0 and (piso or (corre and veloz > 6.5 and velocity.y > -7.0)):
		_dir = dir.normalized() if dir.length() > 0.1 else Basis(Vector3.UP, giro) * Vector3.FORWARD
		if corre and veloz > 6.5:
			_empezar(E.TACKLE)
			espera_rodar = 1.4
			velocity = _dir * 12.5 + Vector3.UP * 3.4
		else:
			_empezar(E.RODAR)
			espera_rodar = 0.9
		return
	if pide_gancho and poder == 0 and espera_gancho <= 0.0 and partida.campana.tiene("gancho") and _tirar_gancho():
		return
	if a.melee and atacar and espera_ataque <= 0.0 and not a.has("sierra"):
		if not piso and velocity.y > -7.0:
			_buscar_rival(3.6, 0.3)
			_empezar(E.PATADA)
			velocity = _dir * 11.0 + Vector3.UP * clampf(velocity.y, 1.5, 2.5)
			return
		if piso:
			# Si vuelve a pegar enseguida, sigue la cadena en lugar de repetir el mismo golpe
			_empezar_golpe((_sigue if _t_sigue > 0.0 and _sigue >= 0 and _es_golpe_de(arma, _sigue) else PRIMER_GOLPE[arma]) as E)
			return
	if paracaidas:
		_en_paracaidas(dir, delta)
		return
	if a.has("sierra") and atacar and espera_ataque <= 0.0:
		_aserrar(a)
	var rapidez := CORRER if corre else (CAMINAR * (0.55 if bloqueando() or agachado else 1.0))
	rapidez *= rol.get("vel", 1.0) * partida.sorpresa.velocidad()
	if a.has("pesada"):
		rapidez *= 0.72
	if tirando: # en el aire conserva el envión: se puede saltar y tirar
		rapidez = minf(rapidez, LENTO) if piso else clampf(veloz, LENTO, CORRER)
	if poder and not piso and veloz > rapidez and dir.length() > 0.1: # en el aire no pierde el envión
		rapidez = minf(veloz, rol.sigue)
	if saltar and piso:
		velocity.y = (rol.salto if poder else SALTO) + GRAVEDAD * delta
		if sobre:
			velocity -= sobre.global_basis.z * sobre.rapidez * Vector3(1, 0, 1)
	var e := partida.mapa.escalera_en(global_position)
	if e: # sube si va hacia la pared; si no, baja frenando
		_pico = global_position.y
		if dir.dot(e.dir) > 0.3:
			velocity.y = 4.8 + GRAVEDAD * delta
		elif not saltar:
			velocity.y = maxf(velocity.y, -3.5 + GRAVEDAD * delta)
	if not piso and dir.length() > 0.3 and velocity.y < 1.5 and e.is_empty() and poder != Poderes.MAMUT and _buscar_borde(dir.normalized()):
		return
	var atras := Vector3.ZERO
	if a.has("pesada") and atacar and _arranque >= a.arranque and recargando <= 0.0 and balas[arma] > 0: # la minigun lo arrastra; agachado, menos
		atras = Basis(Vector3.UP, giro) * Vector3.BACK * (RETROCESO * 0.4 if agachado else RETROCESO)
	_deslizar(dir * rapidez + atras, 70.0 if piso else 28.0, delta)
	if poder:
		Poderes.limitar(self)
	_arranque = move_toward(_arranque, 1.0 if atacar and recargando <= 0.0 else 0.0, delta)
	if _arranque < a.get("arranque", 0.0):
		pass
	elif not a.melee and atacar and espera_ataque <= 0.0 and recargando <= 0.0:
		_disparar(a)
	# Corriendo, el cuerpo mira hacia donde va; si dispara o camina, hacia donde apunta.
	if corre and veloz > 5.5 and (a.melee or _t_tiro > 0.5):
		rumbo = lerp_angle(rumbo, atan2(-velocity.x, -velocity.z), 0.25)
	else:
		rumbo = lerp_angle(rumbo, giro, 0.35)

# Baja despacio, se dirige con las teclas y puede disparar. Espacio lo suelta.
func _en_paracaidas(dir: Vector3, delta: float) -> void:
	_pico = global_position.y
	velocity.y = move_toward(velocity.y, -4.2, 40.0 * delta) + GRAVEDAD * delta
	_deslizar(dir * 8.5, 11.0, delta)
	var a := Armas.LISTA[arma]
	_arranque = move_toward(_arranque, 1.0 if atacar else 0.0, delta)
	if not a.melee and atacar and espera_ataque <= 0.0 and recargando <= 0.0 and _arranque >= a.get("arranque", 0.0):
		_disparar(a)
	rumbo = lerp_angle(rumbo, giro, 1.0 - exp(-14.0 * delta))
	if is_on_floor() or saltar:
		paracaidas = false

# --- Gancho y motosierra ---

const SOGA := 27.0

# Se clava en una pared y lo lleva; si le pega a un rival, lo trae.
func _tirar_gancho() -> bool:
	var desde := pecho()
	var hacia := (punto_mira - desde).normalized()
	var t := _trazar(desde, hacia, SOGA, 0.3)
	espera_gancho = 0.5
	if t.victima:
		espera_gancho = 1.6
		partida.efectos.disparo(desde, t.fin)
		partida.sonidos.en("gancho", desde)
		var o: Peleador = t.victima
		if not partida.red.es_cliente() and o.danar(6, Vector3.ZERO, self, "patada") and o.derribable():
			o.derribar(-hacia * clampf(desde.distance_to(o.pecho()) * 1.5, 4.0, 17.0) + Vector3.UP * 4.0)
		return false
	if desde.distance_to(t.fin) > SOGA - 0.2 or desde.distance_to(t.fin) < 2.5:
		return false
	espera_gancho = 1.3
	_hasta = t.fin
	_dir = Vector3(hacia.x, 0, hacia.z).normalized()
	_empezar(E.GANCHO)
	partida.sonidos.en("gancho", desde)
	return true

func _colgando(_delta: float) -> void:
	var d := _hasta - pecho()
	_pico = global_position.y
	var antes := global_position
	if d.length() > 1.3 and t_estado < 1.7 and not saltar:
		velocity = d.normalized() * minf(24.0, 9.0 + t_estado * 60.0)
		move_and_slide()
		if t_estado < 0.12 or antes.distance_to(global_position) > 0.05:
			return
	estado = E.NORMAL
	t_estado = 0.0
	velocity = _dir * 4.0 + Vector3.UP * 7.5 # envión para llegar al borde

func _aserrar(a: Dictionary) -> void:
	espera_ataque = a.cadencia
	_t_tiro = 0.0
	partida.sonidos.en("motosierra", pecho())
	var frente := Basis(Vector3.UP, giro) * Vector3.FORWARD
	if partida.red.es_cliente():
		return
	partida.rompibles.pegar(self, frente, a.alcance, a.dano * 2)
	partida.campana.pegar_maquina(self, frente, a.alcance, a.dano)
	for o in partida.peleadores:
		var d := o.global_position - global_position
		if o == self or not o.vivo() or o.adentro() or aliado(o) or absf(d.y) > 1.8:
			continue
		d.y = 0
		if d.length() - 0.38 * (o.escala - 1.0) < a.alcance and (d.length() < 0.8 or frente.dot(d.normalized()) > 0.45) and _llega(o) and o.danar(a.dano, frente * 0.6, self, "melee", M.CORTE):
			partida.golpe(o.pecho(), false)

# Jefe corriendo derecho: rompe lo que encuentra. Contra quién choca lo ve jefe.gd.
func _embistiendo(delta: float) -> void:
	partida.rompibles.atravesar(self, _dir, false)
	_deslizar(_dir * vel_embiste, 70.0, delta)

# --- Trepar: si llega con un salto al borde de algo, se sube ---

func _buscar_borde(dir: Vector3) -> bool:
	var espacio := get_world_3d().direct_space_state
	var arriba := global_position + Vector3.UP * 2.15
	if espacio.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.9, arriba, 1 | 4)):
		return false
	for lejos in [0.6, 0.85]:
		var punta: Vector3 = arriba + dir * lejos
		if espacio.intersect_ray(PhysicsRayQueryParameters3D.create(arriba, punta, 1 | 4)):
			return false
		var r := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(punta, punta + Vector3.DOWN * 1.5, 1 | 4))
		if r.is_empty() or r.normal.y < 0.7 or (r.collider is Auto and absf(r.collider.rapidez) > 2.0):
			continue
		var meta: Vector3 = r.position + dir * 0.12 + Vector3.UP * 0.02
		if partida.mapa.cupula.is_empty() and not partida.mapa.zona.grow(-0.6).has_point(Vector2(meta.x, meta.z)):
			return false
		var q := PhysicsShapeQueryParameters3D.new()
		var c := CapsuleShape3D.new()
		c.radius = 0.34
		c.height = 1.7
		q.shape = c
		q.transform.origin = meta + Vector3.UP * 0.92
		q.collision_mask = 1 | 4
		if not espacio.intersect_shape(q, 1).is_empty():
			continue
		_dir = dir
		_empezar(E.TREPAR)
		_desde = global_position
		_hasta = meta
		trepa_a = r.collider as Auto
		if trepa_a: # el barco sigue andando mientras se sube
			_desde = trepa_a.global_transform.affine_inverse() * _desde
			_hasta = trepa_a.global_transform.affine_inverse() * _hasta
		velocity = Vector3.ZERO
		return true
	return false

# Un barco andando no frena al que nada. En línea se ve un poco atrasado, y el nadador quedaba trabado y a los
# tirones contra un casco que en realidad ya había pasado.
func _soltar_barcos() -> void:
	for a in partida.autos:
		if not a.flota:
			continue
		var libre := nadando and absf(a.rapidez) > 0.8
		if libre and not a in _barcos_libres:
			_barcos_libres.append(a)
			add_collision_exception_with(a)
		elif not libre and a in _barcos_libres:
			_barcos_libres.erase(a)
			remove_collision_exception_with(a)

func correr_trepada(cuanto: Vector3) -> void:
	if trepa_a == null:
		_desde += cuanto
		_hasta += cuanto

func _trepando() -> void:
	var k := clampf(t_estado / DURA[E.TREPAR], 0.0, 1.0)
	var ini := trepa_a.global_transform * _desde if is_instance_valid(trepa_a) else _desde
	var fin := trepa_a.global_transform * _hasta if is_instance_valid(trepa_a) else _hasta
	var plano := ini.lerp(fin, smoothstep(0.5, 1.0, k))
	global_position = Vector3(plano.x, lerpf(ini.y, fin.y, smoothstep(0.0, 0.7, k)), plano.z)
	velocity = Vector3.ZERO
	_pico = global_position.y
	_terminar_estado()

func _es_golpe_de(arma_: int, e: int) -> bool:
	var g: int = PRIMER_GOLPE[arma_]
	for i in 3:
		if g == e:
			return true
		g = COMBO[g][0]
	return false

func _empezar(e: E) -> void:
	estado = e
	t_estado = 0.0
	_hecho = false
	recargando = 0.0
	rumbo = atan2(-_dir.x, -_dir.z)
	partida.sonidos.en("aire", pecho())

# Orienta el ataque hacia el rival más cercano que esté adelante.
func _buscar_rival(lejos: float, cono: float) -> Peleador:
	var frente := Basis(Vector3.UP, giro) * Vector3.FORWARD
	var o := rival_cercano(lejos, cono)
	_dir = frente
	if o:
		var d := o.global_position - global_position
		d.y = 0
		if d.length() > 0.1:
			_dir = d.normalized()
	return o

func rival_cercano(lejos: float, cono: float) -> Peleador:
	var frente := Basis(Vector3.UP, giro) * Vector3.FORWARD
	var mejor: Peleador = null
	var record := lejos
	for o in partida.peleadores:
		if o == self or not o.vivo() or o.adentro() or aliado(o):
			continue
		var d := o.global_position - global_position
		if absf(d.y) > 1.6:
			continue
		d.y = 0
		if d.length() < record and (d.length() < 0.8 or frente.dot(d.normalized()) > cono):
			record = d.length()
			mejor = o
	return mejor

func _empezar_golpe(e: E) -> void:
	var o := _buscar_rival(3.6, 0.25)
	_avance = 2.5
	if o: # da un paso justo hasta quedar a distancia de pegar
		var d := Vector2(o.global_position.x - global_position.x, o.global_position.z - global_position.z).length()
		_avance = clampf((d - 1.15) / 0.13, 0.0, 15.0)
	_empezar(e)

func _golpeando(delta: float) -> void:
	var toque: float = COMBO[estado][1]
	if t_estado < toque + 0.02:
		_deslizar(_dir * _avance, 400.0, delta)
	else:
		_deslizar(_hacia_ordenes() * 2.5, 60.0, delta)
	if not _hecho and t_estado >= toque:
		_hecho = true
		_pegar()
		if not COMBO.has(estado): # lo que rompió lo alcanzó a él
			return
	if atacar and t_estado > COMBO[estado][2]:
		_empezar_golpe(COMBO[estado][0] as E)
	elif t_estado >= DURA[estado]:
		espera_ataque = 0.28 if COMBO[estado][4] else 0.08
		_sigue = COMBO[estado][0]
		_t_sigue = 1.2
		_terminar_estado()

func _pegar() -> void:
	if partida.red.es_cliente():
		return
	var a := Armas.LISTA[arma]
	if not a.get("melee", false): # le cambiaron el arma en medio del golpe
		return
	var dano := roundi(a.dano * COMBO[estado][3] * (rol.fuerza if poder else 1.0))
	var tira: bool = COMBO[estado][4] or poder >= Poderes.MAMUT
	var lejos: float = a.alcance + 0.9 * (escala - 1.0) * float(poder > 0)
	var filo := arma in [Armas.ESPADA, Armas.HACHA]
	partida.rompibles.pegar(self, _dir, lejos, dano * (2 if arma == Armas.HACHA else 1))
	partida.campana.pegar_maquina(self, _dir, a.alcance, dano)
	for v in partida.autos:
		var l := v.global_position - global_position
		if v is Animal and v != auto and absf(l.y) < 1.6 and Vector2(l.x, l.z).length() < lejos + 0.9 and _dir.dot(Vector3(l.x, 0, l.z).normalized()) > 0.35:
			v.recibir(self, _dir, dano)
	for o in partida.peleadores:
		if o == self or not o.vivo() or o.adentro() or aliado(o):
			continue
		var d := o.global_position - global_position
		if absf(d.y) > 1.6:
			continue
		d.y = 0
		# El último hachazo gira y pega para todos lados
		if d.length() - 0.38 * (o.escala - 1.0) > lejos or (estado != E.HACHA3 and d.length() > 0.9 and _dir.dot(d.normalized()) < 0.35) or not _llega(o):
			continue
		if o._le_gana(self):
			partida.golpe(o.pecho(), false)
			if a.prioridad > 0:
				partida.sonar("metal", o.pecho())
			continue
		var tapado := o.bloqueando() and _dir.dot(Basis(Vector3.UP, o.giro) * Vector3.FORWARD) < 0.0
		var fuerte := tira or arma in [Armas.BATE, Armas.HACHA]
		if o.danar(dano, _dir * (4.0 if fuerte else 1.5), self, "melee", M.CORTE if filo else -1):
			if not tapado:
				partida.golpe(o.pecho(), fuerte)
				if o.vivo() and o.derribable():
					if tira:
						o.derribar((_dir * 6.5 + Vector3.UP * 4.0) * (minf(rol.fuerza, 2.2) if poder else 1.0))
					else:
						o.imponer(E.GOLPEADO, _dir * (5.0 if fuerte else 2.2))

# Ya está tirando su golpe contra q, con un arma más fuerte: el de q no lo lastima ni lo corta.
# Después de pegar, o si erra, queda abierto como cualquiera.
func _le_gana(q: Peleador) -> bool:
	if not COMBO.has(estado) or _hecho or Armas.LISTA[arma].get("prioridad", 0) <= Armas.LISTA[q.arma].get("prioridad", 0):
		return false
	var d := q.global_position - global_position
	d.y = 0
	return d.length() < Armas.LISTA[arma].alcance + 0.4 and (estado == E.HACHA3 or d.length() < 0.9 or _dir.dot(d.normalized()) > 0.35)

func _llega(o: Peleador) -> bool:
	var q := PhysicsRayQueryParameters3D.create(pecho(), o.pecho(), 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

# Rompe lo que se lleve por delante, una vez por ataque. El vidrio lo atraviesa.
func _embestir() -> void:
	if partida.rompibles.atravesar(self, _dir, _hecho):
		_hecho = true

func _pateando(delta: float) -> void:
	_embestir()
	_deslizar(_dir * 10.0, 6.0, delta)
	var o := _tocado(1.55)
	if o and o.danar(16, _dir * 6.0 + Vector3.UP * 3.0, self, "patada"):
		partida.golpe(o.pecho(), true)
		if o.vivo():
			o.soltar_arma(_dir)
			o.derribar(_dir * 9.5 + Vector3.UP * 5.0)
		espera_ataque = 0.3
		imponer(E.NORMAL, -_dir * 2.0 + Vector3.UP * 3.0, false)
	elif is_on_floor() and t_estado > 0.08:
		espera_ataque = 0.3
		estado = E.NORMAL
		t_estado = 0.0

func _tackleando(delta: float) -> void:
	_embestir()
	_deslizar(_dir * 12.5, 8.0, delta)
	var o := _tocado(1.4)
	if o and o.danar(8, _dir * 5.0, self, "patada"):
		partida.golpe(o.pecho(), true)
		var vel := _dir * 8.5 + Vector3.UP * 2.0
		soltar_arma(-_dir)
		if o.vivo():
			o.soltar_arma(_dir)
			o.imponer(E.AGARRADO, vel)
		imponer(E.AGARRE, vel, false)
	elif is_on_floor() and t_estado > 0.12: # nadie: tumbacabeza y sigue
		estado = E.RODAR
		t_estado = 0.0

# Rival al que está tocando con el cuerpo, adelante. Solo lo sabe el servidor.
func _tocado(radio: float) -> Peleador:
	if partida.red.es_cliente():
		return null
	for o in partida.peleadores:
		if o == self or not o.derribable() or aliado(o):
			continue
		var d := o.global_position - global_position
		if absf(d.y) < 1.7 and Vector2(d.x, d.z).length() < radio and _dir.dot(d) > -0.2 and _llega(o):
			return o
	return null

func _disparar(a: Dictionary) -> void:
	if balas[arma] <= 0:
		recargar()
		return
	if not partida.sorpresa.sin_limite(arma):
		balas[arma] -= 1
	espera_ataque = a.cadencia
	_t_tiro = 0.0
	var desde := pecho()
	var hacia := (punto_mira - desde).normalized()
	var origen := desde + Basis(Vector3.UP, giro) * Vector3(0.18, 0.12, -0.75)
	var disp: float = a.dispersion
	var ayuda := 0.18 if partida.es_persona(self) else 0.0 # metros que se le perdonan a la puntería
	if en_mira():
		var vista := Basis.from_euler(Vector3(inclinacion, giro, 0))
		desde = ojo()
		hacia = vista * Vector3.FORWARD
		if primera:
			origen = desde + vista * Vector3(0, -0.16, -3.0) # lejos del ojo, para no tapar la mira
		disp = a.get("dispersion_mira", 0.0)
		ayuda = 0.07
	if a.has("misil"):
		if not a.has("granada") and not partida.es_persona(self):
			disp = 0.03 # a los bots se les va un poco
		_lanzar_misil(a, desde, hacia, disp)
		return
	if a.has("pulso"):
		_empujar(a, desde, hacia, origen)
		if balas[arma] == 0:
			recargar()
		return
	if a.has("fuego"):
		_escupir(a, desde, hacia, origen)
		if balas[arma] == 0:
			recargar()
		return
	_tirar(a, desde, hacia, origen, disp, ayuda)
	if balas[arma] == 0:
		recargar()

# Lanzallamas: moja de fuego todo lo que está adelante y deja el piso prendido.
func _escupir(a: Dictionary, desde: Vector3, hacia: Vector3, origen: Vector3) -> void:
	var q := PhysicsRayQueryParameters3D.create(desde, desde + hacia * a.alcance, 1 | 4)
	if auto:
		q.exclude = [auto.get_rid()]
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	var fin: Vector3 = r.position if r else q.to
	partida.efectos.fuego(origen, fin)
	if balas[arma] % 3 == 0:
		partida.sonidos.en(a.sonido, origen)
	partida.red.difundir_ataque(self, origen, PackedVector3Array([fin]))
	if partida.red.es_cliente():
		return
	var largo := desde.distance_to(fin)
	for o in partida.peleadores:
		if o == self or not o.vivo() or o.adentro() or aliado(o):
			continue
		var d := partida.red.posicion_vista(self, o) + (o.pecho() - o.global_position) - desde
		var adelante := d.dot(hacia)
		if adelante > 0.0 and adelante < largo + 0.5 and (d - hacia * adelante).length() < 0.5 + adelante * 0.13 and _llega(o):
			if o.danar(a.dano, Vector3.ZERO, self, "fuego"):
				o.prender(self)
				if balas[arma] % 4 == 0 or not o.vivo():
					partida.acierto(self, false, not o.vivo(), o)
	if r and r.collider is Auto and not (r.collider.conductor and aliado(r.collider.conductor)):
		r.collider.danar(4, self)
	elif r and r.collider is Maquina:
		r.collider.danar(5, self)
	elif r and r.collider.has_meta("id"):
		partida.objetos.golpear(r.collider.get_meta("id"), 4, self)
	elif r and r.collider is Pieza:
		partida.rompibles.golpear(r.collider, 5, "bala", r.position, r.normal, hacia, self)
	if balas[arma] % 5 == 0:
		partida.rompibles._poner_zona(fin - hacia * 0.4 + Vector3.UP * 0.2, 1.1, Rompibles.Z.FUEGO, self, 5.0, 4.0)

# Impulsor: manda a volar todo lo que está adelante, sin apuntar fino. A los jefes solo los frena.
func _empujar(a: Dictionary, desde: Vector3, hacia: Vector3, origen: Vector3) -> void:
	var fin: Vector3 = desde + hacia * a.alcance
	partida.efectos.pulso(origen, origen + hacia * 7.0)
	var versus: float = a.get("versus", 1.0) if not partida.campana.activa else 1.0
	var golpea: float = a.get("fuerza", 1.0) * (0.6 if versus < 1.0 else 1.0)
	partida.sonidos.en(a.sonido, origen)
	partida.red.difundir_ataque(self, origen, PackedVector3Array([origen + hacia * 7.0]))
	if partida.red.es_cliente():
		return
	for o in partida.peleadores:
		if o == self or not o.vivo() or o.adentro() or aliado(o):
			continue
		var d := partida.red.posicion_vista(self, o) + (o.pecho() - o.global_position) - desde
		if d.length() > a.alcance or (d.length() > 1.5 and d.normalized().dot(hacia) < 0.72) or not _llega(o):
			continue
		var fuerza: float = 1.0 - 0.45 * d.length() / a.alcance
		if o.danar(roundi(a.dano * versus) * (3 if o.rol.has("jefe") else 1), Vector3.ZERO, self, "explosion"):
			partida.acierto(self, false, not o.vivo(), o)
			if o.derribable():
				o.derribar((Vector3(hacia.x, 0, hacia.z).normalized() * 15.0 + Vector3.UP * 11.0) * fuerza * golpea)
	for v in partida.autos:
		var d := v.global_position + Vector3.UP - desde
		if v != auto and v.visible and d.length() < a.alcance and d.normalized().dot(hacia) > 0.72 and not (v.conductor and aliado(v.conductor)):
			v.impulso(hacia * 9.0 * golpea / v.masa + Vector3.UP * 4.0, v.global_position)
			v.danar(30, self)
	partida.campana.pegar_maquina(self, hacia, a.alcance, 40)
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(desde, fin, 1))
	if r and r.collider is Pieza:
		partida.rompibles.golpear(r.collider, 60, "explosion", r.position, r.normal, hacia, self)

func _tirar(a: Dictionary, desde: Vector3, hacia: Vector3, origen: Vector3, disp: float, ayuda: float) -> void:
	var fines := PackedVector3Array()
	var pinchazos := [] # [vehículo, rueda]
	var cajas := {}
	var tocados := {} # rival -> [perdigones, en la cabeza]
	var autos := {}
	var maquinas := {}
	var piezas := {} # pieza -> [perdigones, dónde, normal]
	for k in a.get("perdigones", 1):
		var dir := (hacia + Vector3(randfn(0, disp), randfn(0, disp), randfn(0, disp))).normalized() if disp > 0.0 else hacia
		var t := _trazar(desde, dir, a.alcance, ayuda)
		fines.append(t.fin)
		for r in t.piezas:
			if desde.distance_to(r.position) < desde.distance_to(t.fin) + 0.05:
				piezas[r.collider] = [piezas.get(r.collider, [0])[0] + 1, r.position, r.normal]
		if t.victima:
			var n: Array = tocados.get(t.victima, [0, false])
			tocados[t.victima] = [n[0] + 1, n[1] or (t.cabeza and not a.has("perdigones"))]
		else:
			for v in partida.autos:
				var rueda := v.rueda_en(desde, t.fin + dir * (0.5 if t.auto == v else 0.0)) if v != auto else -1
				if rueda >= 0:
					pinchazos.append([v, rueda])
			if t.caja:
				cajas[t.caja] = cajas.get(t.caja, 0) + 1
			if t.maquina:
				maquinas[t.maquina] = maquinas.get(t.maquina, 0) + 1
			if t.auto:
				autos[t.auto] = autos.get(t.auto, 0) + 1
	if desde.distance_to(fines[0]) < desde.distance_to(origen) + 1.0:
		origen = desde.lerp(fines[0], 0.6)
	for fin in fines:
		if poder:
			Poderes.ver(self, origen, fin)
		elif a.has("confeti"):
			partida.efectos.confeti(origen, fin)
		else:
			partida.efectos.disparo(origen, fin)
	partida.sonidos.en(a.sonido, origen)
	partida.red.difundir_ataque(self, origen, fines)
	partida.campana.ruido(self, a)
	for q in cajas:
		partida.objetos.golpear(q.get_meta("id"), a.dano * cajas[q], self)
	for q in maquinas:
		q.danar(maxi(1, roundi(a.dano * maquinas[q] * a.get("jefe", 1.0))), self)
	var justo: float = 1.0 if partida.campana.activa else a.get("versus", Armas.VERSUS)
	for o: Peleador in tocados:
		var n: int = tocados[o][0]
		var cabeza: bool = tocados[o][1]
		if o.danar(maxi(1, roundi(a.dano * n * justo * (multiplo_cabeza() if cabeza else 1.0))), hacia * a.empuje * n, self, "bala", M.CABEZA if cabeza else (M.ESCOPETA if n >= 4 else M.BALA)):
			partida.acierto(self, cabeza, not o.vivo(), o)
			if n >= 6 and o.vivo(): # escopetazo de cerca: lo tira
				o.derribar(hacia * 7.0 + Vector3.UP * 3.5)
	if not partida.red.es_cliente():
		for z: Pieza in piezas:
			partida.rompibles.golpear(z, a.dano * piezas[z][0], "bala", piezas[z][1], piezas[z][2], hacia, self)
	for v: Auto in autos:
		if v.conductor and aliado(v.conductor):
			continue
		if v.conductor and not partida.red.es_cliente():
			partida.acierto(self, false, false, v.conductor)
		v.danar(a.dano * autos[v], self)
	for x in pinchazos:
		if not (x[0].conductor and aliado(x[0].conductor)):
			x[0].pinchar(x[1], a.dano)

# Hasta dónde llega una bala y a quién toca.
func _trazar(desde: Vector3, hacia: Vector3, alcance: float, ayuda: float) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(desde, desde + hacia * alcance, 1 | 4)
	if auto:
		q.exclude = [auto.get_rid()]
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	var piezas: Array[Dictionary] = []
	for k in 4:
		var z := r.get("collider") as Pieza
		if z == null:
			break
		piezas.append(r)
		if z.tipo != Pieza.T.VIDRIO: # la bala atraviesa el vidrio y sigue
			break
		q.exclude = q.exclude + [z.get_rid()]
		r = get_world_3d().direct_space_state.intersect_ray(q)
	var t := {"piezas": piezas, "fin": r.position if r else q.to, "victima": null, "cabeza": false, "auto": r.get("collider") as Auto, "maquina": r.get("collider") as Maquina, "caja": null}
	if r and r.collider.has_meta("id"):
		t.caja = r.collider
	# A los rivales se les apunta donde el tirador los ve, no donde ya están en el servidor.
	for o in partida.peleadores:
		if o == self or not o.vivo() or o.adentro() or aliado(o) or o.sumergido():
			continue
		var pie := partida.red.posicion_vista(self, o)
		var c := Geometry3D.get_closest_points_between_segments(desde, t.fin, pie + Vector3.UP * 0.3, pie + Vector3.UP * o.alto())
		if c[0].distance_to(c[1]) < 0.36 * maxf(1.0, o.escala * 0.85) + ayuda:
			t.victima = o
			t.fin = c[0]
			t.cabeza = partida.es_persona(self) and c[0].y - pie.y > o.alto() - (0.55 if partida.sorpresa.cual == Sorpresa.C.CABEZONES else 0.1) and not o.en_piso()
	return t

func _lanzar_misil(a: Dictionary, desde: Vector3, hacia: Vector3, disp: float) -> void:
	var vista := Basis.looking_at(hacia, Vector3.RIGHT if absf(hacia.y) > 0.98 else Vector3.UP)
	var boca := desde + vista * Vector3(0.18, 0.1, -0.9)
	var meta: Vector3 = _trazar(desde, hacia, a.alcance, 0.0).fin
	# Con una pared pegada, el misil sale desde el cuerpo y no del otro lado.
	if not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(desde, boca, 1 | 4, [auto.get_rid()] if auto else [])).is_empty() or desde.distance_to(meta) < 2.0:
		boca = desde
	var dir := (meta - boca).normalized() if boca.distance_to(meta) > 0.5 else hacia
	dir = (dir + Vector3(randfn(0, disp), randfn(0, disp * 0.6), randfn(0, disp))).normalized()
	if not partida.red.es_cliente():
		partida.misiles.lanzar(self, boca, dir, a.has("granada"), a.has("molotov"), a.has("mina"))
	partida.efectos.humo(desde - hacia * 0.8)
	partida.sonidos.en(a.sonido, boca)
	partida.red.difundir_ataque(self, boca, PackedVector3Array())
	if balas[arma] == 0:
		recargar()

# --- Lo que se ve ---

func _process(delta: float) -> void:
	if not visible:
		return
	if vida < _vida_vista:
		_dolor = 1.0
		var hacia_atras := Basis(Vector3.UP, rumbo) * (Vector3.FORWARD if muerte / 10 == 1 and estado == E.MUERTO else Vector3.BACK)
		var desde := pecho() + Vector3.UP * (0.4 if estado == E.MUERTO and muerte % 10 == M.CABEZA else 0.0)
		if quema <= 0.0:
			partida.efectos.sangre.chorro(desde, hacia_atras, clampi((_vida_vista - vida) / 2, 4, 26))
	_vida_vista = vida
	if externo and estado != _estado_visto and (COMBO.has(estado) or estado in [E.PATADA, E.TACKLE]):
		if partida.red.es_cliente():
			partida.sonidos.en("aire", pecho())
	_estado_visto = estado
	_dolor = move_toward(_dolor, 0.0, delta * 5.0)
	_respirar(delta)
	_cuerpo.malla.material_overlay = _destello if _dolor > 0.55 else (_brasa() if quema > 0.0 else _silueta_mat() if _tras_pared(delta) else null)
	_gotear(delta)
	_ver_fuego(delta)
	_cuerpo.poner_chaleco(chaleco > 0)
	if arma != _arma_vista or estado == E.MUERTO:
		var ve := "" if estado == E.MUERTO else str(Armas.LISTA[arma].get("modelo", ""))
		if arma != _arma_vista or _cuerpo.arma:
			_cuerpo.llevar(ve)
		_arma_vista = arma if estado != E.MUERTO else -1
	_animar(delta)
	_ver_soga()
	_ver_nudos()
	_t_poder += delta
	# Parpadeo mientras dura la protección al reaparecer
	_cuerpo.visible = not primera and not encima and (proteccion <= 0.0 or fmod(proteccion, 0.16) > 0.05)
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.5, global_position + Vector3.DOWN * 12.0, 1)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	_sombra.visible = not r.is_empty() and not partida.con_sombras and auto == null
	if r:
		_sombra.global_position = r.position + Vector3.UP * 0.03

func _ver_soga() -> void:
	var o := enlazado if is_instance_valid(enlazado) else null
	if poder == Poderes.BOLEADOR and partida.red.es_cliente(): # acá no se sabe a quién enlazó: es el que lleva colgado adelante
		for p in partida.peleadores:
			if p != self and p.estado == E.MONTADO and p.global_position.distance_to(global_position) < 5.0:
				o = p
	if estado not in [E.GANCHO, E.COLUMPIO] and o == null:
		if _soga:
			_soga.hide()
		return
	if _soga == null:
		_soga = Util.caja(self, Vector3(0.04, 0.04, 1), Vector3.ZERO, Color(0.85, 0.7, 0.4), true)
		_soga.top_level = true
	var mano: Vector3 = _cuerpo.j.mano_d.global_position
	var fin := _hasta if o == null else o.global_position + Vector3.UP * (1.0 if o is Peleador else 0.0)
	if estado == E.GANCHO and externo and partida.red.es_cliente() and velocity.length() > 2.0:
		fin = _trazar(mano, velocity.normalized(), SOGA, 0.0).fin
	var d := fin - mano
	_soga.visible = d.length() > 0.2
	if _soga.visible:
		_soga.global_transform = Transform3D(Basis.looking_at(d.normalized(), Vector3.RIGHT if absf(d.normalized().y) > 0.98 else Vector3.UP) * Basis.from_scale(Vector3(1, 1, d.length())), mano + d * 0.5)

# Las vueltas de soga del que quedó atado.
func _ver_nudos() -> void:
	if estado != E.ATADO:
		if _nudos:
			_nudos.hide()
		return
	if _nudos == null:
		_nudos = MeshInstance3D.new()
		var n := Node3D.new()
		for y in [0.75, 0.95, 1.15]:
			Modelo.poner(n, Modelo.torno([[y, 0.36, 0.3], [y + 0.08, 0.36, 0.3]], 9), Vector3.ZERO, Poderes.COLOR_SOGA)
		_nudos.mesh = Rompibles._fundir(n)
		_nudos.material_override = Util.material_unido()
		add_child(_nudos)
	_nudos.show()
	_nudos.rotation.y = rumbo
	_nudos.scale = Vector3.ONE * escala

# Bajo el agua dura 14 segundos; después se ahoga.
func _respirar(delta: float) -> void:
	if partida.red.es_cliente() and not partida.es_mio(self): # al propio ya se lo calculó _simular, igual que en el servidor
		nadando = hondura() > (1.15 if nadando else 1.3)
	if nadando != _nadaba:
		_nadaba = nadando
		partida.efectos.chapuzon(global_position + Vector3.UP * hondura())
		partida.sonidos.en("chapuzon", global_position)
	if not sumergido() or not vivo():
		aire = move_toward(aire, AIRE, delta * 6.0)
		return
	aire -= delta
	_burbujas -= delta
	if _burbujas <= 0.0:
		_burbujas = 0.5
		partida.efectos.espuma(global_position + Vector3.UP * hondura())
	if aire <= 0.0:
		aire = 1.0
		danar(20, Vector3.ZERO, culpable(), "acido")

func _animar(delta: float) -> void:
	const A := preload("res://scripts/animaciones.gd")
	var a := Armas.LISTA[arma]
	var plano := Vector3(velocity.x, 0, velocity.z)
	var v := plano.length()
	var piso := is_on_floor() or (externo and absf(velocity.y) < 2.0)
	var t := t_estado
	var pegar_piso := true
	var ritmo := 22.0
	var con_arma: bool = (not a.melee or a.has("sierra")) and _cuerpo.arma != null
	var baja_arma := 0.0
	var p: Dictionary
	_cuerpo.transform = Transform3D(Basis(Vector3.UP, rumbo).scaled(Vector3.ONE * escala), Vector3.ZERO)
	_ver_paracaidas()
	_quejarse(delta)
	if auto and estado == E.NORMAL:
		if auto is Cohete:
			_animar_cohete(a, delta)
		elif pasajero() or al_volante():
			_animar_pasajero(a, delta)
		else:
			_animar_bici(a, delta)
		return
	match estado:
		E.GOLPE1: p = A.secuencia([[0.0, A.GUARDIA], [0.1, A.PINA_D], [0.18, A.PINA_D], [0.3, A.GUARDIA]], t)
		E.GOLPE2: p = A.secuencia([[0.0, A.PINA_D], [0.1, A.PINA_I], [0.18, A.PINA_I], [0.3, A.GUARDIA]], t)
		E.GOLPE3: p = A.secuencia([[0.0, A.GUARDIA], [0.07, A.GANCHO_0], [0.15, A.GANCHO_1], [0.28, A.GANCHO_1], [0.44, A.GUARDIA]], t)
		E.BATAZO:
			p = A.secuencia([[0.0, A.GUARDIA_BATE], [0.09, A.BATE_0], [0.13, A.BATE_0], [0.23, A.BATE_1], [0.38, A.BATE_1], [0.55, A.GUARDIA_BATE]], t)
			ritmo = 45.0
		E.TAJO:
			p = A.secuencia([[0.0, A.GUARDIA_BATE], [0.08, A.TAJO_0], [0.12, A.TAJO_0], [0.21, A.TAJO_1], [0.34, A.TAJO_1], [0.5, A.GUARDIA_BATE]], t)
			ritmo = 45.0
		E.BATE2: # revés
			p = A.secuencia([[0.0, A.BATE_1], [0.08, A.BATE_1], [0.2, A.REVES], [0.34, A.REVES], [0.5, A.GUARDIA_BATE]], t)
			ritmo = 45.0
		E.BATE3, E.HACHA1: # de arriba hacia abajo, con las dos manos
			var d: float = COMBO[estado][1]
			p = A.secuencia([[0.0, A.GUARDIA_BATE], [d * 0.45, A.GARROTE_0], [d * 0.65, A.GARROTE_0], [d + 0.02, A.GARROTE_1], [d + 0.2, A.GARROTE_1], [DURA[estado], A.GUARDIA_BATE]], t)
			ritmo = 45.0
		E.TAJO2: # de abajo hacia arriba
			p = A.secuencia([[0.0, A.TAJO_1], [0.07, A.TAJO_1], [0.17, A.TAJO_0], [0.3, A.TAJO_0], [0.46, A.GUARDIA_BATE]], t)
			ritmo = 45.0
		E.TAJO3: # estocada
			p = A.secuencia([[0.0, A.GUARDIA_BATE], [0.09, A.ESTOCADA_0], [0.13, A.ESTOCADA_0], [0.2, A.ESTOCADA_1], [0.4, A.ESTOCADA_1], [0.6, A.GUARDIA_BATE]], t)
			ritmo = 45.0
		E.HACHA2:
			p = A.secuencia([[0.0, A.GUARDIA_BATE], [0.1, A.BATE_0], [0.16, A.BATE_0], [0.27, A.BATE_1], [0.42, A.BATE_1], [0.6, A.GUARDIA_BATE]], t)
			ritmo = 45.0
		E.HACHA3: # giro completo
			p = A.secuencia([[0.0, A.GUARDIA_BATE], [0.14, A.BATE_0], [0.5, A.BATE_1], [0.8, A.GUARDIA_BATE]], t)
			_cuerpo.rotation.y = rumbo + TAU * smoothstep(0.14, 0.5, t)
			ritmo = 45.0
		E.TREPAR:
			p = A.secuencia([[0.0, A.COLGADO], [0.12, A.COLGADO], [0.28, A.SUBIENDO], [0.42, A.AGACHADO]], t)
			pegar_piso = false
			ritmo = 40.0
		E.MONTADO: # doblado sobre la punta del misil, pataleando
			p = A.DOBLADO.duplicate()
			p.brazo_i = Vector3(100 + 26 * sin(t * 31), 0, -34)
			p.brazo_d = Vector3(100 + 26 * cos(t * 27), 0, 34)
			p.pierna_i = Vector3(66 + 14 * sin(t * 25), 0, -10)
			p.pierna_d = Vector3(56 + 14 * cos(t * 29), 0, 10)
			pegar_piso = false
		E.AVISO: # carga el golpe: brazos arriba, temblando
			p = A.secuencia([[0.0, A.GUARDIA_BATE], [0.25, A.GARROTE_0]], t).duplicate()
			p.torso = p.get("torso", Vector3.ZERO) + Vector3(6, 3.0 * sin(t * 40.0), 0)
		E.EMBISTE:
			_fase += delta * v * 1.1 / escala
			p = A.correr(_fase).duplicate()
			p.torso = Vector3(-34, 0, 0)
			pegar_piso = false
		E.BRINCO:
			p = A.secuencia([[0.0, A.SALTO], [0.35, A.GARROTE_0]], t)
			pegar_piso = false
		E.GIRA:
			p = A.BATE_1
		E.ATONTADO:
			p = A.TAMBALEO.duplicate()
			p.torso = p.get("torso", Vector3.ZERO) + Vector3(8.0 * sin(t * 5.0), 0, 12.0 * cos(t * 4.0))
			p.cabeza = Vector3(10, 25.0 * sin(t * 3.0), 0)
		E.ATADO:
			p = A.TAMBALEO.duplicate()
			p.merge({"brazo_i": Vector3(4, 0, 4), "brazo_d": Vector3(4, 0, -4), "codo_i": Vector3(12, 0, 0), "codo_d": Vector3(12, 0, 0), "torso": Vector3(5, 0, 9.0 * sin(t * 14.0))}, true)
		E.GANCHO, E.COLUMPIO:
			p = A.COLGADO.duplicate()
			p.pierna_i = Vector3(-18, 0, -6)
			p.pierna_d = Vector3(-34, 0, 6)
			pegar_piso = false
			ritmo = 40.0
		E.BAILE:
			p = Risas.bailar(t)
			_cuerpo.rotation.y = rumbo + Risas.giro_baile(t)
			ritmo = 40.0
			if fmod(t, 3.2) < delta:
				partida.sonidos.en("ritmo", pecho())
		E.PATADA:
			p = A.secuencia([[0.0, A.SALTO], [0.08, A.PATADA]], t)
			pegar_piso = false
		E.TACKLE:
			p = A.secuencia([[0.0, A.AGACHADO], [0.12, A.TACKLE]], t)
			pegar_piso = false
		E.RODAR:
			p = A.BOLITA.duplicate()
			p.cadera = Vector3(-360.0 * smoothstep(0.0, 1.0, t / DURA[E.RODAR]), 0, 0)
			ritmo = 1000.0
		E.GOLPEADO: p = A.secuencia([[0.0, A.TAMBALEO], [0.16, A.TAMBALEO], [0.32, A.GUARDIA]], t)
		E.CAIDO, E.AGARRADO:
			var aire := A.VOLANDO if estado == E.CAIDO else A.DOBLADO
			p = A.secuencia([[0.0, aire], [0.3, aire], [0.42, A.TIRADO], [0.78, A.TIRADO], [0.95, A.SENTADO], [1.1, A.AGACHADO], [1.25, A.GUARDIA]], t)
			pegar_piso = t > 0.4
		E.AGARRE:
			p = A.secuencia([[0.0, A.ABRAZO], [0.28, A.ABRAZO], [0.42, A.BOCA_ABAJO], [0.78, A.BOCA_ABAJO], [1.0, A.AGACHADO], [1.2, A.GUARDIA]], t)
			pegar_piso = t > 0.4
		E.MUERTO:
			p = _pose_muerte(t)
			ritmo = 1000.0 if _rapida else 26.0
			pegar_piso = not _vuela
		_:
			if paracaidas:
				p = A.PARACAIDAS.duplicate()
				p.pierna_i += Vector3(7.0 * sin(t * 1.7), 0, 0)
				p.pierna_d += Vector3(7.0 * sin(t * 1.7 + 1.0), 0, 0)
				pegar_piso = false
			elif nadando:
				_fase += delta * (3.0 + v * 1.1)
				var k := clampf((v - 1.0) / 2.5, 0.0, 1.0) * float(_t_tiro > 0.5)
				p = A.nadar(_fase, k)
				_cuerpo.position.y = 0.42 * k
				pegar_piso = false
				if k > 0.5 and hondura() < 1.7 and fmod(_fase, PI) < delta * (3.0 + v * 1.1):
					partida.efectos.espuma(global_position + Vector3.UP * hondura())
				if con_arma and (k > 0.0 or a.slot == 3):
					baja_arma = 1.0
			elif not piso:
				p = A.SALTO
				pegar_piso = false
			elif agachado:
				p = A.AGACHADO.duplicate()
				_fase += delta * v * 2.6
				var paso_ := sin(_fase) * minf(1.0, v / 2.0) * 16.0
				p.pierna_d += Vector3(paso_, 0, 0)
				p.pierna_i -= Vector3(paso_, 0, 0)
				if bloqueando():
					for h in ["brazo_i", "codo_i", "brazo_d", "codo_d"]:
						p[h] = A.BLOQUEO[h]
			elif bloqueando():
				p = A.BLOQUEO
			elif v > 6.3:
				_fase += delta * v * 1.45
				p = A.correr(_fase)
				pegar_piso = false
				ritmo = 40.0
				if con_arma and _t_tiro > 0.5 and not apuntar:
					baja_arma = 1.0
				if fmod(_fase, PI) < delta * v * 1.45:
					partida.efectos.polvo(global_position)
			elif v > 0.6:
				var adelante := 1.0 if plano.dot(Basis(Vector3.UP, rumbo) * Vector3.FORWARD) > -0.3 else -1.0
				_fase += delta * v * 1.9 * adelante
				p = A.caminar(_fase)
				ritmo = 40.0
			else:
				p = A.ARMADO if con_arma else (A.GUARDIA_BATE if arma != Armas.PUNOS else A.GUARDIA)
			if con_arma and baja_arma == 0.0:
				p = p.duplicate()
				var golpe := maxf(0.0, 1.0 - _t_tiro / 0.1) * 5.0
				p.torso = Vector3(rad_to_deg(inclinacion) * 0.85 + golpe, 0, 0)
				p.cabeza = Vector3(rad_to_deg(inclinacion) * 0.15, 0, 0)
	if rol.has("bestia") and estado not in [E.MUERTO, E.CAIDO, E.AGARRADO, E.GOLPEADO, E.ATONTADO]:
		if estado != E.EMBISTE:
			_fase += delta * v * (0.35 if estado == E.NORMAL else 0.0)
		p = A.bestia(_fase * 0.8, v, t if estado in [E.GOLPE1, E.GOLPE2, E.GOLPE3, E.GIRA] else 9.0, not piso)
		if estado == E.AVISO: # ruge con la cabeza en alto
			p.torso = Vector3(13, 5.0 * sin(t * 40.0), 0)
			p.cabeza = Vector3(10, 0, 0)
		pegar_piso = piso
	elif rol.has("zombi") and estado == E.NORMAL and piso: # los brazos para adelante
		p = p.duplicate()
		p.brazo_i = Vector3(84 + 7.0 * sin(_fase), 0, -5)
		p.codo_i = Vector3(8, 0, 0)
		p.brazo_d = Vector3(76 + 7.0 * cos(_fase * 0.8), 0, 5)
		p.codo_d = Vector3(14, 0, 0)
		p.torso = Vector3(-14, 0, 9.0 * sin(_fase * 0.5))
		p.cabeza = Vector3(6, 0, 16)
	if poder and estado == E.NORMAL:
		p = Poderes.animar(self, p, delta)
		pegar_piso = pegar_piso and not volando
	if _dolor > 0.0 and estado == E.NORMAL and not volando:
		p = p.duplicate()
		p.torso = p.get("torso", Vector3.ZERO) + Vector3(16, 14, 0) * _dolor
	_pose = p if _pose.is_empty() else A.mezclar(_pose, p, 1.0 - exp(-ritmo * delta))
	_cuerpo.posar(_pose)
	if not (_dormido_en_aire() and estado == E.MUERTO):
		_cuerpo.apoyar(pegar_piso)
	_ver_estela(t)
	if a.melee and not a.has("sierra") and _cuerpo.arma: # al pegar, el arma se extiende hacia el rival
		if COMBO.has(estado):
			var pega: float = COMBO[estado][1]
			_cuerpo.arma.rotation.x = -1.4 * smoothstep(pega - 0.11, pega - 0.05, t) * (1.0 - smoothstep(pega + 0.18, pega + 0.3, t))
		else:
			_cuerpo.arma.rotation.x = 0.0
		_cuerpo.arma.visible = estado != E.TREPAR
	if con_arma:
		_cuerpo.arma.visible = estado in [E.NORMAL, E.GOLPEADO, E.PATADA, E.TACKLE, E.AVISO, E.EMBISTE, E.GIRA, E.ATONTADO, E.BRINCO]
		if _cuerpo.arma.visible:
			if baja_arma > 0.0 and arma != Armas.BAZOOCA: # la bazooca va siempre al hombro
				_cuerpo.apuntar(a.pos + Vector3(0.02, -0.12, 0.1), a.apoyo, Vector3(-0.5, 0.7, 0))
			else:
				_cuerpo.apuntar(a.pos + Vector3(0, 0, maxf(0.0, 1.0 - _t_tiro / 0.1) * 0.06), a.apoyo)
	_cuerpo.copiar_huesos()

func _animar_bici(a: Dictionary, delta: float) -> void:
	const A := preload("res://scripts/animaciones.gd")
	var b := auto as Bici
	if b == null:
		return
	_estela.visible = false
	var p := b.postura()
	var tira: bool = not a.melee
	if tira:
		p.torso = Vector3(rad_to_deg(inclinacion) * 0.85, rad_to_deg(wrapf(giro - b.rumbo, -PI, PI)), 0)
		p.cabeza = Vector3(rad_to_deg(inclinacion) * 0.15, 0, 0)
	if b.HOMBROS >= 0 and b.pasajeros[b.HOMBROS]: # con alguien en los hombros va derecho
		p.torso.x = clampf(p.torso.x, -14.0, 6.0)
	_pose = p if _pose.is_empty() else A.mezclar(_pose, p, 1.0 - exp(-30.0 * delta))
	_cuerpo.global_transform = b.dibujo()
	_cuerpo.posar(_pose)
	if _cuerpo.arma:
		_cuerpo.arma.visible = tira
	if tira and _cuerpo.arma:
		_cuerpo.apuntar(a.pos + Vector3(0, 0, maxf(0.0, 1.0 - _t_tiro / 0.1) * 0.06), a.apoyo)
	else:
		for s in [["i", -0.26], ["d", 0.26]]:
			_cuerpo.alcanzar(s[0], b.dibujo() * Vector3(signf(s[1]) * b.manos.x, b.manos.y, b.manos.z), b.dibujo().basis * Vector3(s[1] * 3.0, -0.6, 0.3))
	_cuerpo.copiar_huesos()

# Sentado o parado en su asiento: la cadera y las piernas quietas, y el torso gira para donde apunta.
func _animar_pasajero(a: Dictionary, delta: float) -> void:
	const A := preload("res://scripts/animaciones.gd")
	var maneja := al_volante()
	if maneja and auto.puesto.is_empty():
		return
	var lugar: Array = auto.puesto if maneja else auto.asientos[auto.pasajeros.find(self)]
	var fija := maneja or en_torreta()
	_estela.visible = false
	var p: Dictionary = A.ASIENTOS[lugar[2]].duplicate()
	var tira: bool = not a.melee and not fija
	p.torso = Vector3(-8, 0, 0) if maneja else Vector3(rad_to_deg(inclinacion) * 0.7 * float(tira), rad_to_deg(wrapf(giro - auto.rumbo - lugar[1], -PI, PI)), 0)
	p.cabeza = Vector3(rad_to_deg(inclinacion) * 0.3, 0, 0)
	if not tira and _t_tiro < 0.3: # revolea el arma o el puño
		p.brazo_d = Vector3(lerpf(160.0, 30.0, _t_tiro / 0.3), 0, 10)
		p.codo_d = Vector3(20, 0, 0)
	_pose = p if _pose.is_empty() else A.mezclar(_pose, p, 1.0 - exp(-30.0 * delta))
	_cuerpo.global_transform = auto.dibujo() * Transform3D(Basis(Vector3.UP, lugar[1]), lugar[0] + Vector3.DOWN * _cuerpo.pierna_total())
	_cuerpo.posar(_pose)
	if fija: # las manos al volante o a la ametralladora
		var hacia := auto.global_basis if maneja else Basis(Vector3.UP, giro)
		var medio: Vector3 = auto.dibujo() * (Vector3(lugar[0]) + Vector3(0, 0.5, -0.52)) if maneja else (auto as Barco).boca(self) + hacia.z * 1.45
		for s in [["i", -0.15], ["d", 0.15]]:
			_cuerpo.alcanzar(s[0], medio + hacia.x * s[1], hacia * Vector3(s[1] * 3.0, -0.6, 0.3))
	if _cuerpo.arma:
		_cuerpo.arma.visible = not fija
		if tira:
			_cuerpo.apuntar(a.pos + Vector3(0, 0, maxf(0.0, 1.0 - _t_tiro / 0.1) * 0.06), a.apoyo)
	_cuerpo.copiar_huesos()

func _animar_cohete(a: Dictionary, delta: float) -> void:
	const A := preload("res://scripts/animaciones.gd")
	var c := auto as Cohete
	_estela.visible = false
	var p := c.postura()
	var tira: bool = con_mochila() and not a.melee and not c.turbo
	if con_mochila() and not c.turbo: # derecho, mirando adonde apunta
		p.torso = Vector3(rad_to_deg(inclinacion * 0.85 - c._acuesta), 0, 0)
		p.cabeza = Vector3(rad_to_deg(inclinacion) * 0.15, 0, 0)
		if not tira and _t_tiro < 0.3:
			p.brazo_d = Vector3(lerpf(160.0, 30.0, _t_tiro / 0.3), 0, 10)
			p.codo_d = Vector3(20, 0, 0)
	_pose = p if _pose.is_empty() else A.mezclar(_pose, p, 1.0 - exp(-(30.0 if tira else 14.0) * delta))
	_cuerpo.global_transform = c.cuerpo()
	_cuerpo.posar(_pose)
	if _cuerpo.arma:
		_cuerpo.arma.visible = tira
		if tira:
			_cuerpo.apuntar(a.pos + Vector3(0, 0, maxf(0.0, 1.0 - _t_tiro / 0.1) * 0.06), a.apoyo)
	_cuerpo.copiar_huesos()

# Zombis y bestias hacen ruido solos.
func _quejarse(delta: float) -> void:
	if (rol.has("zombi") or rol.has("bestia")) and vivo():
		_t_voz -= delta
		if _t_voz <= 0.0:
			_t_voz = randf_range(3.0, 9.0)
			partida.sonidos.en("quejido" if rol.has("zombi") else ("rugido" if rol.has("jefe") else "chillido"), pecho())

func _ver_paracaidas() -> void:
	if not paracaidas:
		if _tela:
			_tela.hide()
		return
	if _tela == null:
		_tela = Chapa.malla("paracaidas")
		add_child(_tela)
	_tela.show()
	_tela.rotation = Vector3(0.05 * sin(Time.get_ticks_msec() * 0.0017), rumbo, 0.06 * sin(Time.get_ticks_msec() * 0.0013))

# Cada causa de muerte cae distinto.
func _pose_muerte(t: float) -> Dictionary:
	const A := preload("res://scripts/animaciones.gd")
	_vuela = false
	_rapida = false
	var de_cara := muerte / 10 == 1
	var final := A.BOCA_ABAJO if de_cara else A.TIRADO
	if muerte >= 20:
		_vuela = muerte % 10 not in [M.CAIDA, M.ATROPELLO, M.FUEGO]
		_rapida = true
		return Risas.morir(self, _cuerpo, muerte % 10, t)
	match muerte % 10:
		M.BALA: # retrocede, se le aflojan las piernas y cae
			if de_cara:
				return A.secuencia([[0.0, A.PECHAZO], [0.18, A.PECHAZO], [0.4, A.RODILLAS], [0.7, final]], t)
			return A.secuencia([[0.0, A.TAMBALEO], [0.16, A.TAMBALEO], [0.34, A.SENTADO], [0.6, final]], t)
		M.CABEZA: # la cabeza salta hacia atrás y cae duro, como un tronco
			if de_cara:
				return A.secuencia([[0.0, A.PECHAZO], [0.12, A.TIESO_CARA], [0.42, final]], t)
			return A.secuencia([[0.0, A.CABEZAZO], [0.12, A.CABEZAZO], [0.45, A.TIESO]], t)
		M.CORTE: # se agarra la panza, queda de rodillas y se desploma
			return A.secuencia([[0.0, A.HERIDO], [0.3, A.HERIDO], [0.45, A.RODILLAS], [0.85, A.RODILLAS], [1.15, A.BOCA_ABAJO]], t)
		M.GOLPE: # gira en el aire como un trompo
			_cuerpo.rotation.y = rumbo + TAU * smoothstep(0.0, 0.5, t)
			var g := A.secuencia([[0.0, A.VOLANDO], [0.3, A.VOLANDO], [0.5, A.TIRADO]], t)
			if t < 0.32:
				_vuela = true
			return g
		M.ESCOPETA: # sale despedido hacia atrás, sin girar
			var g := A.secuencia([[0.0, A.DOBLADO], [0.32, A.DOBLADO], [0.45, A.TIRADO]], t)
			if t < 0.3:
				_vuela = true
			return g
		M.CAIDA: # queda estampado
			return A.secuencia([[0.0, A.AGACHADO], [0.07, A.BOCA_ABAJO]], t)
		M.FUEGO: # corre en el lugar agitando los brazos y se desploma
			if t > 0.75:
				return A.secuencia([[0.75, A.RODILLAS], [1.0, A.RODILLAS], [1.25, A.BOCA_ABAJO]], t)
			_rapida = true
			var q := A.TAMBALEO.duplicate()
			q.brazo_i = Vector3(150 + 28 * sin(t * 33), 0, -26)
			q.brazo_d = Vector3(150 + 28 * cos(t * 29), 0, 26)
			q.pierna_i = Vector3(24 * sin(t * 26), 0, -6)
			q.pierna_d = Vector3(-24 * sin(t * 26), 0, 6)
			_cuerpo.rotation.y = rumbo + 0.7 * sin(t * 12)
			if fmod(t, 0.08) < 0.02:
				partida.efectos.llama(pecho(), 0.6)
			return q
		M.ACIDO: # se hunde con los brazos en alto
			_vuela = true
			_rapida = true
			var q := A.SALTO.duplicate()
			q.brazo_i = Vector3(168 + 8 * sin(t * 14), 0, -14)
			q.brazo_d = Vector3(168 + 8 * cos(t * 12), 0, 14)
			q["subir"] = -1.5 * smoothstep(0.1, 1.5, t)
			return q
	# Explosión y atropello: da vueltas en el aire
	if t > 0.62:
		return A.TIRADO
	var p := A.VOLANDO.duplicate()
	var vueltas := 808.0 if muerte % 10 == M.EXPLOSION else 448.0
	p.cadera = Vector3(lerpf(40.0, vueltas, t / 0.62), 0, 0)
	p.brazo_i = Vector3(100 + 50 * sin(t * 24), 0, -35)
	p.brazo_d = Vector3(100 + 50 * cos(t * 21), 0, 35)
	_vuela = true
	_rapida = true
	return p

# Abanico semitransparente que barre delante del cuerpo cuando pega con bate o espada.
static func _malla_estela() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		for v in [[i, 0.75], [i, 2.1], [i + 1, 2.1], [i, 0.75], [i + 1, 2.1], [i + 1, 0.75]]:
			var g: float = v[0] / 12.0 * 1.9
			st.set_color(Color(1, 1, 1, (1.0 - v[0] / 12.0) * (0.85 if v[1] > 1.0 else 0.1)))
			st.add_vertex(Vector3(sin(g) * v[1], 0, -cos(g) * v[1]))
	return st.commit()

static var _mat_estela: StandardMaterial3D
static func _material_estela() -> StandardMaterial3D:
	if _mat_estela == null:
		_mat_estela = StandardMaterial3D.new()
		_mat_estela.vertex_color_use_as_albedo = true
		_mat_estela.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_estela.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat_estela.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _mat_estela

func _ver_estela(t: float) -> void:
	var d: float = t - COMBO[estado][1] if COMBO.has(estado) and arma != Armas.PUNOS else 9.0
	_estela.visible = d > -0.09 and d < 0.13
	if not _estela.visible:
		return
	var k := smoothstep(-0.09, 0.04, d)
	_estela.position.y = 1.25
	# Cada golpe barre en su propio plano: 0 es horizontal, -1.5 de arriba hacia abajo. Los reveses van al revés.
	var inclina: float = {E.TAJO: -0.95, E.TAJO2: -0.8, E.TAJO3: -1.5, E.BATE3: -1.5, E.HACHA1: -1.45}.get(estado, -0.12)
	if estado in [E.BATE2, E.TAJO2]:
		k = 1.0 - k
	var plano := Basis.from_euler(Vector3(0, _cuerpo.rotation.y if estado == E.HACHA3 else rumbo, 0)) * Basis(Vector3.BACK, inclina)
	var espejo := Vector3(-1, 1, 1) if estado in [E.BATE2, E.TAJO2] else Vector3.ONE
	_estela.basis = plano * Basis(Vector3.UP, lerpf(-1.3, 1.1, k)) * Basis.from_scale(espejo * (1.0 - 0.6 * smoothstep(0.07, 0.13, d)))

# --- Rival marcado: su silueta se ve a través de las paredes ---

static func _silueta_mat() -> StandardMaterial3D:
	if _silueta == null:
		_silueta = StandardMaterial3D.new()
		_silueta.albedo_color = Color(1, 0.2, 0.12, 0.16)
		_silueta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_silueta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_silueta.no_depth_test = true
		_silueta.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM
		_silueta.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE
		_silueta.stencil_reference = 1
		_silueta.render_priority = 10
		var linea := StandardMaterial3D.new()
		linea.albedo_color = Color(1, 0.25, 0.12)
		linea.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		linea.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		linea.no_depth_test = true
		linea.cull_mode = BaseMaterial3D.CULL_DISABLED
		linea.grow = true
		linea.grow_amount = 0.035
		linea.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM
		linea.stencil_flags = BaseMaterial3D.STENCIL_FLAG_READ
		linea.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_NOT_EQUAL
		linea.stencil_reference = 1
		linea.render_priority = 11
		_silueta.next_pass = linea
	return _silueta

func _tras_pared(delta: float) -> bool:
	marcado -= delta
	if marcado <= 0.0 or not vivo():
		return false
	_t_vista -= delta
	if _t_vista <= 0.0:
		_t_vista = 0.1
		var ojo_ := partida.jugador.camara.global_position
		_tapado = true
		for punto in [pecho(), global_position + Vector3.UP * alto()]:
			if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ojo_, punto, 1)).is_empty():
				_tapado = false
	return _tapado

# Malherido, deja un rastro de sangre. Muerto, un charco.
func _gotear(delta: float) -> void:
	_goteo -= delta
	if _goteo > 0.0 or vida >= 35 or proteccion > 0.0 or adentro():
		return
	if estado == E.MUERTO:
		_goteo = 0.35
		if t_estado > 0.7 and t_estado < 1.7:
			partida.efectos.sangre.charco(global_position, 0.5 + t_estado * 0.5)
	elif Vector2(velocity.x, velocity.z).length() > 1.0:
		_goteo = 0.45
		partida.efectos.sangre.charco(global_position, 0.18)

# Llamas pegadas al cuerpo: pocas al principio, y después lo tapan.
func _ver_fuego(delta: float) -> void:
	if quema <= 0.0 or not vivo():
		return
	_t_llama -= delta
	if _t_llama > 0.0:
		return
	var fuerte := quema > QUEMA_FUERTE
	_t_llama = 0.035 if fuerte else 0.1
	if primera: # en primera persona lo muestra la pantalla
		return
	var alto_ := randf_range(0.1, alto() + 0.2) if fuerte else randf_range(0.5, 1.1)
	partida.efectos.llama(global_position + Vector3(randf_range(-0.28, 0.28), alto_, randf_range(-0.28, 0.28)), 0.62 if fuerte else 0.3)

static var _mat_brasa: StandardMaterial3D
static func _brasa() -> StandardMaterial3D:
	if _mat_brasa == null:
		_mat_brasa = StandardMaterial3D.new()
		_mat_brasa.albedo_color = Color(1, 0.42, 0.05, 0.32)
		_mat_brasa.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_brasa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _mat_brasa

func _dormido_en_aire() -> bool:
	return t_estado < 0.05
