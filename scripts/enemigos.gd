class_name Enemigos
# Datos de los personajes que solo están en la campaña. El estilo define todo: así cada PC sabe quién es quién.
# vida; escala del cuerpo; vel: multiplica la velocidad; dano: multiplica sus golpes; peso: no se lo puede tirar;
# modo: "zombi" va derecho a pegar, "tirador" pelea como un bot; ataques: los de jefe.gd
const TIPOS := {
	"MIMO": {"nombre": "Mimo", "vida": 50, "dano": 0.45, "modo": "tirador"},
	"FORZUDO": {"nombre": "Forzudo", "vida": 230, "escala": 1.3, "vel": 0.75, "dano": 1.1, "peso": true, "modo": "zombi"},
	"MATARIFE": {"nombre": "Matarife", "vida": 75, "modo": "zombi", "vel": 0.95, "dano": 0.5},
	"PIRO": {"nombre": "Pirómano", "vida": 65, "dano": 0.5, "modo": "tirador", "ignifugo": true},
	"FORAJIDO": {"nombre": "Forajido", "vida": 60, "dano": 0.45, "modo": "tirador"},
	"GUARDIA": {"nombre": "Guardia", "vida": 60, "dano": 0.5, "modo": "guardia"},
	"SOLDADO": {"nombre": "Soldado", "vida": 70, "dano": 0.5, "modo": "tirador"},
	"ROBOT": {"nombre": "Robot", "vida": 80, "vel": 0.85, "dano": 0.38, "modo": "tirador", "ignifugo": true, "metal": true},
	"GENERAL": {"nombre": "General Hierro", "vida": 1000, "escala": 1.1, "modo": "tirador"},
	"COLOSO": {"nombre": "Coloso", "vida": 2300, "escala": 2.6, "vel": 0.5, "dano": 0.85, "peso": true, "jefe": true, "ignifugo": true, "coraza": true, "metal": true, "ataques": [
		{"tipo": "laser", "aviso": 1.2, "dano": 7, "dura": 2.6, "min": 6.0},
		{"tipo": "golpe", "aviso": 1.05, "dano": 34, "radio": 5.6, "max": 8.0},
		{"tipo": "granadas", "aviso": 0.9, "cuantos": 4, "min": 7.0},
		{"tipo": "invocar", "aviso": 0.9, "quien": "ROBOT", "cuantos": 2, "fase": 1},
		{"tipo": "embestida", "aviso": 1.2, "dano": 45, "min": 8.0, "vel": 12.0, "fase": 1},
		{"tipo": "lluvia", "aviso": 1.4, "cuantos": 7, "radio": 2.8, "dano": 30, "fase": 2}]},
	"MAGO": {"nombre": "El Gran Bufón", "vida": 1900, "escala": 1.25, "dano": 1.0, "peso": true, "jefe": true, "ataques": [
		{"tipo": "arma", "arma": Armas.SUBFUSIL, "aviso": 0.5, "dura": 1.8, "min": 5.0},
		{"tipo": "tele", "aviso": 0.45},
		{"tipo": "lluvia", "aviso": 1.3, "cuantos": 6, "radio": 2.4, "dano": 30},
		{"tipo": "invocar", "aviso": 0.8, "quien": "MIMO", "cuantos": 2, "fase": 1},
		{"tipo": "granadas", "aviso": 0.7, "cuantos": 4, "fase": 2, "min": 6.0}]},
	"CARNICERO": {"nombre": "El Carnicero", "vida": 1700, "escala": 1.75, "vel": 0.62, "dano": 1.0, "peso": true, "jefe": true, "arma": Armas.MOTOSIERRA, "ataques": [
		{"tipo": "embestida", "aviso": 1.0, "dano": 42, "min": 6.0, "vel": 15.0},
		{"tipo": "golpe", "aviso": 0.75, "dano": 38, "radio": 4.2, "max": 5.5},
		{"tipo": "barrido", "aviso": 0.4, "dano": 14, "radio": 3.6, "dura": 1.6, "max": 7.0},
		{"tipo": "invocar", "aviso": 0.8, "quien": "MATARIFE", "cuantos": 2, "fase": 1},
		{"tipo": "salto", "aviso": 0.9, "dano": 40, "radio": 4.6, "min": 7.0, "fase": 2}]},
	"FOSFORO": {"nombre": "Fósforo", "vida": 850, "escala": 1.2, "dano": 0.7, "peso": true, "jefe": true, "ignifugo": true, "ataques": [
		{"tipo": "arma", "arma": Armas.LANZALLAMAS, "aviso": 0.6, "dura": 2.4, "max": 11.0, "persigue": true},
		{"tipo": "granadas", "aviso": 0.7, "cuantos": 3, "min": 7.0},
		{"tipo": "anillo", "aviso": 1.1, "radio": 5.0, "dano": 12},
		{"tipo": "salto", "aviso": 0.8, "dano": 26, "radio": 3.6, "min": 6.0, "fase": 1}]},
	"FOSFORA": {"nombre": "Chispita", "vida": 750, "escala": 1.12, "vel": 1.1, "dano": 0.7, "peso": true, "jefe": true, "ignifugo": true, "ataques": [
		{"tipo": "lluvia", "aviso": 1.2, "cuantos": 5, "radio": 2.6, "dano": 24, "fuego": true},
		{"tipo": "embestida", "aviso": 0.7, "dano": 24, "min": 5.0, "vel": 17.0, "fuego": true},
		{"tipo": "arma", "arma": Armas.LANZAGRANADAS, "aviso": 0.6, "dura": 1.6, "min": 7.0},
		{"tipo": "anillo", "aviso": 1.0, "radio": 4.0, "dano": 12, "fase": 1}]},
}

static func rol(estilo: String) -> Dictionary:
	return TIPOS.get(estilo, {})

static func nombre(estilo: String) -> String:
	return TIPOS[estilo].nombre if TIPOS.has(estilo) else Partida.PERSONAJES.get(estilo, estilo)
