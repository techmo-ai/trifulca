class_name Armas
# Datos de todas las armas. Para balancear el juego se toca solo este archivo.
# slot: 1 piñas, 2 melee, 3 pistolas, 4 armas grandes. Se lleva una sola por slot.
# mira: altura de la mira sobre la empuñadura, distancia al ojo y zoom (fov) al apuntar en primera persona.
# cadencia = segundos entre disparos; dispersion en radianes.
enum { PUNOS, BATE, PISTOLA, SUBFUSIL, RIFLE }
const LISTA: Array[Dictionary] = [
	{"nombre": "Piñas", "slot": 1, "sonido": "aire", "melee": true, "dano": 8, "alcance": 2.1},
	{"nombre": "Bate", "slot": 2, "modelo": "bate", "sonido": "aire", "melee": true, "dano": 26, "alcance": 2.6},
	{"nombre": "Pistola", "slot": 3, "modelo": "pistola", "sonido": "pistola", "melee": false, "dano": 13, "mira": 0.153, "ojo": 0.5, "fov": 55.0, "cadencia": 0.22, "alcance": 80.0, "empuje": 1.0, "cargador": 12, "reserva": 24, "recarga": 0.9, "dispersion": 0.012, "pos": Vector3(0.06, 0.34, -0.45), "apoyo": Vector3(-0.03, -0.05, 0.05)},
	{"nombre": "Subfusil", "slot": 4, "modelo": "subfusil", "sonido": "subfusil", "melee": false, "dano": 7, "mira": 0.173, "ojo": 0.42, "fov": 52.0, "cadencia": 0.08, "alcance": 50.0, "empuje": 0.5, "cargador": 30, "reserva": 60, "recarga": 1.2, "dispersion": 0.035, "pos": Vector3(0.12, 0.3, -0.32), "apoyo": Vector3(0, -0.1, -0.19)},
	{"nombre": "Rifle", "slot": 4, "modelo": "rifle", "sonido": "rifle", "melee": false, "dano": 16, "mira": 0.18, "ojo": 0.4, "fov": 26.0, "telescopica": true, "cadencia": 0.18, "alcance": 120.0, "empuje": 1.4, "cargador": 20, "reserva": 20, "recarga": 1.6, "dispersion": 0.008, "pos": Vector3(0.12, 0.3, -0.28), "apoyo": Vector3(0, 0.04, -0.36)},
]
