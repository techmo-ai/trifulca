class_name Armas
# Datos de todas las armas. Para balancear el juego se toca solo este archivo.
# slot: 1 melee (piñas o un arma), 2 pistolas, 3 armas grandes. Se lleva una sola por slot.
# mira: altura de la mira sobre la empuñadura, distancia al ojo y zoom (fov) al apuntar en primera persona.
# prioridad: si dos se cruzan pegando, gana la más alta y el golpe del otro no entra (ver Peleador._le_gana).
# sierra: pega todo el tiempo mientras se aprieta. premio: hay que ganarla en la campaña.
# cadencia = segundos entre disparos; dispersion en radianes.
enum { PUNOS, BATE, PISTOLA, SUBFUSIL, RIFLE, ESPADA, ESCOPETA, BAZOOCA, MINIGUN, LANZAGRANADAS, HACHA, LANZALLAMAS, MOTOSIERRA, MOLOTOV, BALLESTA, LASER }
# La del helicóptero: balas infinitas.
const TORRETA := {"nombre": "Minigun", "sonido": "minigun", "dano": 9, "cadencia": 0.075, "alcance": 140.0, "empuje": 0.6, "dispersion": 0.013}
const CABEZA := 2.0 # cuánto se multiplica el daño de una bala en la cabeza
const LISTA: Array[Dictionary] = [
	{"nombre": "Piñas", "slot": 1, "sonido": "aire", "melee": true, "dano": 8, "prioridad": 0, "alcance": 2.1},
	{"nombre": "Bate", "slot": 1, "modelo": "bate", "sonido": "aire", "melee": true, "dano": 26, "prioridad": 1, "alcance": 2.6},
	{"nombre": "Pistola", "slot": 2, "modelo": "pistola", "sonido": "pistola", "melee": false, "dano": 13, "mira": 0.153, "ojo": 0.5, "fov": 55.0, "cadencia": 0.22, "alcance": 80.0, "empuje": 1.0, "cargador": 12, "reserva": 48, "recarga": 0.9, "dispersion": 0.012, "pos": Vector3(0.06, 0.34, -0.45), "apoyo": Vector3(-0.03, -0.05, 0.05)},
	{"nombre": "Subfusil", "slot": 3, "modelo": "subfusil", "sonido": "subfusil", "melee": false, "dano": 7, "mira": 0.173, "ojo": 0.42, "fov": 52.0, "cadencia": 0.08, "alcance": 50.0, "empuje": 0.5, "cargador": 30, "reserva": 120, "recarga": 1.2, "dispersion": 0.035, "pos": Vector3(0.12, 0.3, -0.32), "apoyo": Vector3(0, -0.1, -0.19)},
	{"nombre": "Rifle", "slot": 3, "modelo": "rifle", "sonido": "rifle", "melee": false, "dano": 16, "mira": 0.166, "ojo": 0.42, "fov": 48.0, "cadencia": 0.18, "alcance": 120.0, "empuje": 1.4, "cargador": 20, "reserva": 60, "recarga": 1.6, "dispersion": 0.008, "pos": Vector3(0.12, 0.3, -0.28), "apoyo": Vector3(0, 0.04, -0.36)},
	{"nombre": "Espada", "slot": 1, "modelo": "espada", "sonido": "aire", "melee": true, "dano": 32, "prioridad": 2, "alcance": 2.8},
	{"nombre": "Escopeta", "slot": 3, "modelo": "escopeta", "sonido": "escopeta", "melee": false, "dano": 6, "perdigones": 8, "mira": 0.166, "ojo": 0.42, "fov": 55.0, "cadencia": 0.8, "alcance": 35.0, "empuje": 1.0, "cargador": 5, "reserva": 20, "recarga": 1.5, "dispersion": 0.065, "dispersion_mira": 0.048, "pos": Vector3(0.12, 0.27, -0.3), "apoyo": Vector3(0, 0.03, -0.42)},
	{"nombre": "Bazooca", "slot": 3, "modelo": "bazooca", "sonido": "bazooca", "melee": false, "dano": 0, "misil": true, "mira": 0.29, "mira_x": -0.09, "ojo": 0.35, "fov": 58.0, "cadencia": 0.5, "alcance": 120.0, "empuje": 0.0, "cargador": 1, "reserva": 3, "recarga": 1.1, "dispersion": 0.045, "dispersion_mira": 0.02, "pos": Vector3(0.27, 0.42, -0.22), "apoyo": Vector3(0, -0.02, -0.3)},
	# arranque: segundos que tarda en empezar a tirar. pesada: se camina más lento.
	{"nombre": "Minigun", "slot": 3, "modelo": "minigun", "sonido": "minigun", "melee": false, "dano": 8, "mira": 0.24, "ojo": 0.45, "fov": 60.0, "cadencia": 0.06, "arranque": 0.35, "pesada": true, "alcance": 70.0, "empuje": 0.5, "cargador": 200, "reserva": 200, "recarga": 3.0, "dispersion": 0.032, "dispersion_mira": 0.02, "pos": Vector3(0.2, 0.12, -0.3), "apoyo": Vector3(0, 0.2, -0.2)},
	{"nombre": "Lanzagranadas", "slot": 3, "modelo": "lanzagranadas", "sonido": "lanzagranadas", "melee": false, "dano": 0, "misil": true, "granada": true, "mira": 0.19, "ojo": 0.4, "fov": 58.0, "cadencia": 0.55, "alcance": 60.0, "empuje": 0.0, "cargador": 10, "reserva": 20, "recarga": 2.2, "dispersion": 0.02, "dispersion_mira": 0.008, "pos": Vector3(0.12, 0.28, -0.3), "apoyo": Vector3(0, -0.02, -0.34)},
	{"nombre": "Hacha", "slot": 1, "modelo": "hacha", "sonido": "aire", "melee": true, "dano": 46, "prioridad": 3, "alcance": 2.7},
	{"nombre": "Lanzallamas", "slot": 3, "modelo": "lanzallamas", "sonido": "lanzallamas", "melee": false, "dano": 2, "fuego": true, "mira": 0.2, "ojo": 0.45, "fov": 62.0, "cadencia": 0.07, "alcance": 9.5, "empuje": 0.0, "cargador": 90, "reserva": 90, "recarga": 2.0, "dispersion": 0.0, "pos": Vector3(0.14, 0.24, -0.3), "apoyo": Vector3(0, 0.0, -0.32)},
	{"nombre": "Motosierra", "slot": 1, "modelo": "motosierra", "sonido": "motosierra", "melee": true, "sierra": true, "premio": "motosierra", "dano": 9, "prioridad": 4, "cadencia": 0.13, "alcance": 2.5, "pos": Vector3(0.14, 0.12, -0.42), "apoyo": Vector3(0.0, 0.12, -0.16)},
	{"nombre": "Molotov", "slot": 3, "modelo": "molotov", "sonido": "aire", "melee": false, "dano": 0, "misil": true, "granada": true, "molotov": true, "premio": "molotov", "mira": 0.3, "ojo": 0.5, "fov": 66.0, "cadencia": 0.7, "alcance": 40.0, "empuje": 0.0, "cargador": 1, "reserva": 5, "recarga": 0.6, "dispersion": 0.01, "dispersion_mira": 0.005, "pos": Vector3(0.24, 0.3, -0.4), "apoyo": Vector3(-0.18, -0.1, 0.05)},
	{"nombre": "Ballesta", "slot": 2, "modelo": "ballesta", "sonido": "ballesta", "melee": false, "silenciosa": true, "premio": "ballesta", "dano": 62, "mira": 0.13, "ojo": 0.45, "fov": 46.0, "cadencia": 0.3, "alcance": 90.0, "empuje": 3.0, "cargador": 1, "reserva": 14, "recarga": 0.85, "dispersion": 0.004, "pos": Vector3(0.12, 0.3, -0.3), "apoyo": Vector3(0, 0.02, -0.3)},
	{"nombre": "Rifle láser", "slot": 3, "modelo": "laser", "sonido": "laser", "melee": false, "premio": "laser", "dano": 7, "mira": 0.15, "ojo": 0.42, "fov": 50.0, "cadencia": 0.06, "alcance": 110.0, "empuje": 0.2, "cargador": 100, "reserva": 200, "recarga": 2.0, "dispersion": 0.0, "pos": Vector3(0.12, 0.3, -0.28), "apoyo": Vector3(0, 0.04, -0.34)},
]
