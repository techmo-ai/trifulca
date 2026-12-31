class_name Risas
# Lo que está solo para reírse: muertes graciosas, frases al eliminar a alguien, bailes y premios del final.
# Nada de esto cambia quién gana.
const M := Peleador.M
const CUANTO := 0.45 # de cada muerte, qué chance hay de que sea graciosa
const GRACIOSAS := [M.BALA, M.CABEZA, M.GOLPE, M.CORTE, M.EXPLOSION, M.ATROPELLO, M.CAIDA, M.ESCOPETA, M.FUEGO]

const FRASES := {
	M.BALA: ["Entrega de plomo a domicilio.", "Quedó como un colador.", "Uy, se le escapó.", "Una menos en la fila del kiosco.", "Bala va, vecino viene."],
	M.CABEZA: ["Justo en el peinado nuevo.", "Le voló la idea.", "Peluquería exprés.", "Le entró por un oído y le salió por el otro."],
	M.GOLPE: ["Con la mano abierta.", "Le acomodó las ideas.", "Sin anestesia.", "Eso le va a doler mañana.", "Servicio de masajes gratis."],
	M.CORTE: ["Cortado, con dos medialunas.", "Rebanada fina.", "Corte y confección.", "Una picada para compartir."],
	M.EXPLOSION: ["¡PUM! Y no quedó ni el nombre.", "Salió en vuelo directo, sin escalas.", "Repartido en varios barrios.", "Asado a la explosión."],
	M.ATROPELLO: ["No miró para los dos lados.", "Quedó de alfombra.", "La prioridad era del peatón.", "Seguro no tenía seguro."],
	M.CAIDA: ["El piso ganó otra vez.", "Le faltó un escalón.", "Pensó que volaba.", "La gravedad no perdona."],
	M.ESCOPETA: ["Perdigones para todos.", "Se fue de viaje para atrás.", "Le abrió una ventana."],
	M.FUEGO: ["Vuelta y vuelta.", "Se pasó de cocción.", "Salió crocante.", "¿Alguien trajo chimichurri?"],
	M.ACIDO: ["Sopa del día.", "Se lavó demasiado.", "Quedó más liviano."],
}

static func frase(causa: int) -> String:
	return FRASES.get(causa, FRASES[M.GOLPE]).pick_random()

# --- Bailes: cuatro pasos que van rotando ---

static func bailar(t: float) -> Dictionary:
	var b := t * 9.0 # el ritmo
	var s := sin(b)
	var c := cos(b)
	var p := {"alto": 0.93 + 0.05 * absf(s), "torso": Vector3(-4, 14 * s, 0), "cabeza": Vector3(8 * c, -14 * s, 0),
		"pierna_i": Vector3(10 + 18 * maxf(0, s), 0, -8), "rodilla_i": Vector3(-18 - 44 * maxf(0, s), 0, 0),
		"pierna_d": Vector3(10 + 18 * maxf(0, -s), 0, 8), "rodilla_d": Vector3(-18 - 44 * maxf(0, -s), 0, 0)}
	match int(t / 3.2) % 4:
		0: # los brazos arriba, de lado a lado
			p.merge({"brazo_i": Vector3(160, 0, -20 + 26 * s), "codo_i": Vector3(20, 0, 0), "brazo_d": Vector3(160, 0, 20 + 26 * s), "codo_d": Vector3(20, 0, 0)})
		1: # la gallina
			p.merge({"brazo_i": Vector3(10, 0, -58 - 26 * c), "codo_i": Vector3(118, 0, 0), "brazo_d": Vector3(10, 0, 58 + 26 * c), "codo_d": Vector3(118, 0, 0)})
			p.torso = Vector3(-28 + 12 * c, 0, 0)
			p.cabeza = Vector3(18 * c, 0, 0)
		2: # el que revolea el brazo
			p.merge({"brazo_i": Vector3(24, 0, -30), "codo_i": Vector3(95, 0, 0), "brazo_d": Vector3(110 + 55 * s, 0, 30 * c), "codo_d": Vector3(24, 0, 0)})
		3: # el robot: a los saltitos
			var k := signf(s)
			p.merge({"brazo_i": Vector3(45 + 45 * k, 0, -8), "codo_i": Vector3(90, 0, 0), "brazo_d": Vector3(45 - 45 * k, 0, 8), "codo_d": Vector3(90, 0, 0)})
			p.torso = Vector3(0, 30 * k, 0)
			p.cabeza = Vector3(0, -30 * k, 0)
	return p

# Cuánto gira el cuerpo entero mientras baila.
static func giro_baile(t: float) -> float:
	return TAU * smoothstep(2.4, 3.2, fmod(t, 3.2)) if int(t / 3.2) % 2 == 0 else 0.0

# --- Muertes graciosas. Mueven y deforman solo el dibujo: el cuerpo de verdad queda donde cayó. ---

static func sonido(causa: int) -> String:
	return {M.BALA: "desinfle", M.ESCOPETA: "desinfle", M.EXPLOSION: "silbido", M.GOLPE: "silbido", M.ATROPELLO: "resorte", M.CAIDA: "resorte", M.CABEZA: "trompo", M.CORTE: "trompo", M.FUEGO: "apagar"}.get(causa, "")

static func morir(p: Peleador, c: Cuerpo, causa: int, t: float) -> Dictionary:
	const A := preload("res://scripts/animaciones.gd")
	var ef := p.partida.efectos
	var tam := c.scale.x
	var paso := p.get_process_delta_time()
	match causa:
		M.BALA, M.ESCOPETA: # se infla, y se desinfla dando vueltas por el aire
			var q := A.VOLANDO.duplicate()
			q.brazo_i = Vector3(90, 0, -80)
			q.brazo_d = Vector3(90, 0, 80)
			if t < 0.45:
				c.scale = Vector3(1.0 + t * 1.8, 1.0 + t * 0.5, 1.0 + t * 1.8) * tam
				q.cadera = Vector3.ZERO
				return q
			var k := clampf((t - 0.45) / 1.7, 0.0, 1.0)
			var gira := (t - 0.45) * 11.0
			var r := 1.9 * sin(PI * minf(k * 1.2, 1.0))
			c.position = Vector3(sin(gira) * r, 1.0 + 2.6 * k + 0.7 * sin(gira * 1.7), cos(gira * 0.8) * r * float(not p.partida.mapa.costado))
			c.rotation = Vector3(gira * 1.3, p.rumbo + gira, 0)
			c.scale = Vector3.ONE * maxf(0.02, lerpf(1.5, 0.0, k)) * tam
			if k < 1.0 and fmod(t, 0.06) < paso:
				ef._nube(c.global_position, Vector3(randf_range(-1, 1), -1.5, randf_range(-1, 1)), 0.22, 0.5, Color(1, 1, 1))
			return q
		M.EXPLOSION, M.GOLPE: # sale volando al cielo y queda hecho una estrellita
			var k := clampf(t / 1.15, 0.0, 1.0)
			var atras := Basis(Vector3.UP, p.rumbo) * Vector3.BACK
			c.position = Vector3.UP * (46.0 * k * k + 5.0 * k) + atras * 22.0 * k
			if p.partida.mapa.costado:
				c.position = Vector3(atras.x * 5.0 * k, 26.0 * k * k + 4.0 * k, 0)
			c.rotation = Vector3(t * 15.0, p.rumbo, t * 6.0)
			c.scale = Vector3.ONE * maxf(0.01, 1.0 - k * k * 0.4 if k < 1.0 else 0.0) * tam
			if k < 1.0 and fmod(t, 0.05) < paso:
				ef.humo(c.global_position)
			elif t >= 1.15 and t - paso < 1.15:
				p.partida.sonidos.en("campanita", c.global_position)
				for i in 14:
					ef.brillo(c.global_position, Vector3(cos(TAU * i / 14.0), sin(TAU * i / 14.0), 0) * 9.0)
			var q := A.VOLANDO.duplicate()
			q.brazo_i = Vector3(100 + 50 * sin(t * 30), 0, -40)
			q.brazo_d = Vector3(100 + 50 * cos(t * 26), 0, 40)
			return q
		M.CAIDA, M.ATROPELLO: # chato como un panqueque, y rebota
			var k := 1.0 - exp(-t * 7.0) * cos(t * 26.0)
			c.scale = Vector3(lerpf(1.0, 1.75, k), maxf(0.05, lerpf(1.0, 0.07, k)), lerpf(1.0, 1.75, k)) * tam
			return A.ABIERTO
		M.CABEZA, M.CORTE: # gira como un trompo y se entierra
			var k := clampf(t / 1.8, 0.0, 1.0)
			c.rotation.y = p.rumbo + 40.0 * k * k * k + 6.0 * t
			c.position.y = -2.3 * smoothstep(0.55, 1.0, k) * tam
			if k > 0.5 and k < 1.0 and fmod(t, 0.05) < paso:
				var a := t * 40.0
				ef._nube(p.global_position + Vector3.UP * 0.1, Vector3(cos(a) * 3.0, 2.2, sin(a) * 3.0), 0.3, 0.5, Color(0.55, 0.42, 0.3))
			return A.TROMPO
		M.FUEGO: # queda hecho una estatua de ceniza y se desarma
			var k := smoothstep(1.1, 1.8, t)
			c.scale = Vector3(1.0 + 0.5 * k, maxf(0.03, 1.0 - k), 1.0 + 0.5 * k) * tam
			if k > 0.0 and k < 1.0 and fmod(t, 0.04) < paso:
				ef._nube(p.global_position + Vector3(randf_range(-0.4, 0.4), 1.8 * (1.0 - k), randf_range(-0.4, 0.4)), Vector3(randf_range(-1, 1), 0.6, randf_range(-1, 1)), 0.3, 0.8, Color(0.2, 0.19, 0.2))
			return A.HERIDO
	return A.TIRADO

# --- Premios del final ---

# Suma lo que hizo cada uno. Corre en el servidor.
static func anotar(autor: Peleador, victima: Peleador, causa: int) -> void:
	var v := victima.cuenta
	v.seguidas = 0
	if autor == null:
		v.solo = v.get("solo", 0) + 1
		return
	var a := autor.cuenta
	a.seguidas = a.get("seguidas", 0) + 1
	a.racha = maxi(a.get("racha", 0), a.seguidas)
	var tipo: String = {M.GOLPE: "cuerpo", M.CORTE: "cuerpo", M.CABEZA: "cabeza", M.EXPLOSION: "boom", M.ATROPELLO: "auto", M.FUEGO: "fuego"}.get(causa, "tiros")
	a[tipo] = a.get(tipo, 0) + 1

const PREMIOS := [["robot", 1, "HACE CHATARRA", "%d de daño al robot"],
	 # [qué se cuenta, mínimo, título, texto]
	["racha", 3, "IMPARABLE", "%d seguidas sin caer"],
	["cuerpo", 2, "MANO PESADA", "%d a las piñas y a los golpes"],
	["boom", 2, "PIROTECNIA", "%d por el aire"],
	["cabeza", 2, "PELUQUERÍA", "%d en la cabeza"],
	["auto", 1, "SIN REGISTRO", "%d por atropello"],
	["fuego", 1, "ASADOR", "%d a la parrilla"],
	["solo", 2, "SE ELIMINA SOLO", "%d veces, sin ayuda de nadie"],
	["muertes", 4, "IMÁN DE BALAS", "quedó afuera %d veces"],
	["bailes", 1, "REY DE LA PISTA", "%d bailes en plena pelea"],
]

# Hasta cinco, uno por persona mientras se pueda: [[título, nombre, texto], ...]
static func premios(gente: Array) -> Array:
	var todos := []
	for q in PREMIOS:
		var mejor: Peleador = null
		var n := 0
		for p: Peleador in gente:
			var suyo: int = p.muertes if q[0] == "muertes" else p.cuenta.get(q[0], 0)
			if suyo > n:
				n = suyo
				mejor = p
		if mejor and n >= q[1]:
			todos.append([mejor, q[2], q[3] % n])
	todos.shuffle()
	var ya := {}
	var r := []
	for vuelta in 2:
		for x in todos:
			if r.size() < 5 and (vuelta == 1 or not ya.has(x[0])) and not r.any(func(y): return y[0] == x[1]):
				ya[x[0]] = true
				r.append([x[1], x[0].nombre, x[2]])
	return r
