class_name Armas
# Datos de todas las armas. Para balancear el juego se toca solo este archivo.
# cadencia = segundos entre golpes o disparos; dispersion en radianes.
const LISTA: Array[Dictionary] = [
	{"nombre": "Puños", "sonido": "aire", "melee": true, "dano": 16, "cadencia": 0.28, "alcance": 1.9, "empuje": 5.0},
	{"nombre": "Bate", "sonido": "aire", "melee": true, "dano": 34, "cadencia": 0.55, "alcance": 2.5, "empuje": 10.0},
	{"nombre": "Pistola", "sonido": "pistola", "melee": false, "dano": 24, "cadencia": 0.22, "alcance": 80.0, "empuje": 1.5, "cargador": 12, "recarga": 0.9, "dispersion": 0.012},
	{"nombre": "Subfusil", "sonido": "subfusil", "melee": false, "dano": 12, "cadencia": 0.075, "alcance": 50.0, "empuje": 0.8, "cargador": 30, "recarga": 1.2, "dispersion": 0.035},
	{"nombre": "Rifle", "sonido": "rifle", "melee": false, "dano": 30, "cadencia": 0.16, "alcance": 120.0, "empuje": 2.0, "cargador": 20, "recarga": 1.6, "dispersion": 0.008},
]
