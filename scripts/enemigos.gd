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
	"ENFERMO": {"nombre": "Vecino intoxicado", "vida": 45, "vel": 0.62, "dano": 0.9, "modo": "zombi", "zombi": true},
	"CORREDOR": {"nombre": "Vecino desatado", "vida": 34, "vel": 0.98, "dano": 0.65, "modo": "zombi", "zombi": true},
	"INFLADO": {"nombre": "Inflado", "vida": 130, "escala": 1.2, "vel": 0.52, "dano": 1.4, "peso": true, "modo": "zombi", "zombi": true, "revienta": true},
	"DOCTORA": {"nombre": "Doctora Vidal", "vida": 100, "modo": "vecino"},
	"PACIENTE": {"nombre": "Paciente Cero", "vida": 1900, "escala": 1.9, "vel": 0.6, "dano": 1.0, "peso": true, "jefe": true, "ataques": [
		{"tipo": "golpe", "aviso": 0.85, "dano": 36, "radio": 4.6, "max": 6.0},
		{"tipo": "lluvia", "aviso": 1.3, "cuantos": 5, "radio": 2.8, "dano": 24, "acido": true, "min": 4.0},
		{"tipo": "salto", "aviso": 0.9, "dano": 36, "radio": 4.6, "min": 7.0},
		{"tipo": "invocar", "aviso": 0.9, "quien": "CORREDOR", "cuantos": 3, "fase": 1},
		{"tipo": "embestida", "aviso": 1.0, "dano": 40, "min": 7.0, "vel": 15.0, "fase": 2}]},
	"MARINERO": {"nombre": "Marinero", "vida": 62, "dano": 0.48, "modo": "tirador"},
	"ALMIRANTE": {"nombre": "La Almirante", "vida": 1350, "escala": 1.2, "vel": 1.0, "dano": 0.8, "peso": true, "jefe": true, "arma": Armas.ESPADA, "ataques": [
		{"tipo": "arma", "arma": Armas.RIFLE, "aviso": 0.6, "dura": 1.7, "min": 6.0},
		{"tipo": "barrido", "aviso": 0.45, "dano": 15, "radio": 3.0, "dura": 1.3, "max": 7.0},
		{"tipo": "embestida", "aviso": 0.7, "dano": 28, "min": 5.0, "vel": 18.0},
		{"tipo": "lluvia", "aviso": 1.3, "cuantos": 7, "radio": 2.6, "dano": 28, "fase": 1},
		{"tipo": "invocar", "aviso": 0.8, "quien": "MARINERO", "cuantos": 2, "fase": 1},
		{"tipo": "salto", "aviso": 0.7, "dano": 30, "radio": 3.8, "min": 6.0, "fase": 2}]},
	"RAPTOR": {"nombre": "Raptor", "vida": 48, "vel": 1.12, "dano": 0.85, "modo": "zombi", "bestia": true},
	"REX": {"nombre": "Tiranosaurio", "vida": 4300, "escala": 3.3, "vel": 0.72, "dano": 1.0, "peso": true, "jefe": true, "bestia": true, "ataques": [
		{"tipo": "embestida", "aviso": 1.1, "dano": 46, "min": 7.0, "vel": 16.0},
		{"tipo": "golpe", "aviso": 0.9, "dano": 40, "radio": 6.0, "max": 8.5},
		{"tipo": "salto", "aviso": 1.0, "dano": 36, "radio": 6.0, "min": 9.0, "fase": 1},
		{"tipo": "invocar", "aviso": 0.9, "quien": "RAPTOR", "cuantos": 2, "fase": 1}]},
	"VISITANTE": {"nombre": "Visitante", "vida": 55, "dano": 0.3, "modo": "tirador"},
	"ZIRA": {"nombre": "Embajadora Zira", "vida": 100, "modo": "vecino"},
	"SALTON": {"nombre": "Saltón", "vida": 36, "escala": 0.8, "vel": 1.1, "dano": 0.6, "modo": "zombi"},
	"CUSTODIO": {"nombre": "Custodio", "vida": 210, "escala": 1.45, "vel": 0.62, "dano": 1.2, "peso": true, "coraza": true, "modo": "zombi"},
	"COPIA": {"nombre": "Carcajada", "vida": 26, "escala": 1.2, "dano": 0.4, "modo": "tirador", "papelitos": true},
	"TITAN": {"nombre": "Titán del General", "vida": 2300, "escala": 2.9, "vel": 0.5, "dano": 0.85, "peso": true, "jefe": true, "ignifugo": true, "coraza": true, "metal": true, "ataques": [
		{"tipo": "lluvia", "aviso": 1.4, "cuantos": 6, "radio": 2.8, "dano": 28, "min": 5.0},
		{"tipo": "golpe", "aviso": 1.0, "dano": 36, "radio": 6.0, "max": 8.5},
		{"tipo": "arma", "arma": Armas.MINIGUN, "aviso": 0.9, "dura": 2.2, "min": 7.0},
		{"tipo": "embestida", "aviso": 1.2, "dano": 45, "min": 8.0, "vel": 14.0},
		{"tipo": "laser", "aviso": 1.2, "dano": 7, "dura": 2.6, "min": 6.0, "fase": 1},
		{"tipo": "invocar", "aviso": 0.9, "quien": "SOLDADO", "cuantos": 2, "fase": 1},
		{"tipo": "salto", "aviso": 1.1, "dano": 40, "radio": 6.0, "min": 9.0, "fase": 2}]},
	"CARCAJADA": {"nombre": "Carcajada", "vida": 1500, "escala": 1.2, "vel": 1.05, "dano": 0.8, "peso": true, "jefe": true, "ataques": [
		{"tipo": "arma", "arma": Armas.CONFETI, "aviso": 0.6, "dura": 1.6, "min": 3.0, "max": 16.0},
		{"tipo": "tele", "aviso": 0.4},
		{"tipo": "invocar", "aviso": 0.6, "quien": "COPIA", "cuantos": 3},
		{"tipo": "granadas", "aviso": 0.7, "cuantos": 4, "min": 6.0},
		{"tipo": "barrido", "aviso": 0.45, "dano": 14, "radio": 3.0, "dura": 1.4, "max": 7.0, "fase": 1},
		{"tipo": "lluvia", "aviso": 1.2, "cuantos": 7, "radio": 2.5, "dano": 28, "fase": 2}]},
	"RISOTADA": {"nombre": "Carcajada gigante", "vida": 3300, "escala": 2.8, "vel": 0.62, "dano": 0.9, "peso": true, "jefe": true, "ataques": [
		{"tipo": "golpe", "aviso": 0.9, "dano": 38, "radio": 6.0, "max": 8.0},
		{"tipo": "salto", "aviso": 0.9, "dano": 38, "radio": 6.0, "min": 8.0},
		{"tipo": "lluvia", "aviso": 1.3, "cuantos": 6, "radio": 2.9, "dano": 26, "acido": true},
		{"tipo": "embestida", "aviso": 1.0, "dano": 44, "min": 7.0, "vel": 16.0},
		{"tipo": "invocar", "aviso": 0.7, "quien": "COPIA", "cuantos": 3, "fase": 1},
		{"tipo": "barrido", "aviso": 0.7, "dano": 18, "radio": 5.0, "dura": 1.8, "fase": 2}]},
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
