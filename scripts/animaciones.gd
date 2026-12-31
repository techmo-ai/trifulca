class_name Animaciones
# Poses en grados. Pierna o brazo: X positivo va hacia adelante. Rodilla: X negativo dobla.
# Torso y cadera: X negativo inclina hacia adelante.
const GUARDIA := {"alto": 0.93, "torso": Vector3(-10, 14, 0), "cabeza": Vector3(4, -14, 0), "pierna_i": Vector3(28, 0, -4), "rodilla_i": Vector3(-34, 0, 0), "pierna_d": Vector3(-14, 0, 6), "rodilla_d": Vector3(-26, 0, 0), "brazo_i": Vector3(62, 0, -6), "codo_i": Vector3(82, 0, 0), "brazo_d": Vector3(38, 0, 10), "codo_d": Vector3(108, 0, 0)}
const GUARDIA_BATE := {"alto": 0.94, "torso": Vector3(-6, -16, 0), "cabeza": Vector3(2, 16, 0), "pierna_i": Vector3(24, 0, -5), "rodilla_i": Vector3(-28, 0, 0), "pierna_d": Vector3(-14, 0, 6), "rodilla_d": Vector3(-22, 0, 0), "brazo_i": Vector3(40, 0, -14), "codo_i": Vector3(70, 0, 0), "brazo_d": Vector3(28, 0, 24), "codo_d": Vector3(112, 0, 0)}
const SALTO := {"alto": 1.0, "torso": Vector3(-16, 0, 0), "pierna_d": Vector3(80, 0, 0), "rodilla_d": Vector3(-95, 0, 0), "pierna_i": Vector3(-8, 0, 0), "rodilla_i": Vector3(-50, 0, 0), "brazo_i": Vector3(70, 0, -20), "codo_i": Vector3(60, 0, 0), "brazo_d": Vector3(-40, 0, 20), "codo_d": Vector3(60, 0, 0)}
const PATADA := {"alto": 1.0, "pie_plano": 0.0, "cadera": Vector3(28, 0, 0), "torso": Vector3(8, -18, 0), "cabeza": Vector3(-26, 14, 0), "pierna_d": Vector3(66, 0, 0), "rodilla_d": Vector3(-3, 0, 0), "pierna_i": Vector3(46, 0, -8), "rodilla_i": Vector3(-112, 0, 0), "brazo_i": Vector3(38, 0, -58), "codo_i": Vector3(45, 0, 0), "brazo_d": Vector3(-46, 0, 42), "codo_d": Vector3(38, 0, 0)}
const VOLANDO := {"alto": 1.0, "pie_plano": 0.0, "cadera": Vector3(52, 0, 0), "torso": Vector3(-34, 0, 0), "cabeza": Vector3(-26, 0, 0), "pierna_d": Vector3(44, 0, 8), "rodilla_d": Vector3(-24, 0, 0), "pierna_i": Vector3(62, 0, -10), "rodilla_i": Vector3(-44, 0, 0), "brazo_i": Vector3(82, 0, -30), "codo_i": Vector3(22, 0, 0), "brazo_d": Vector3(98, 0, 34), "codo_d": Vector3(16, 0, 0)}
const ABIERTO := {"alto": 0.2, "pie_plano": 0.0, "cadera": Vector3(88, 0, 0), "cabeza": Vector3(0, 0, 0), "pierna_i": Vector3(4, 0, -34), "pierna_d": Vector3(4, 0, 34), "rodilla_i": Vector3(-4, 0, 0), "rodilla_d": Vector3(-4, 0, 0), "brazo_i": Vector3(4, 0, -86), "codo_i": Vector3(6, 0, 0), "brazo_d": Vector3(4, 0, 86), "codo_d": Vector3(6, 0, 0)}
const TROMPO := {"alto": 1.0, "pie_plano": 0.0, "cabeza": Vector3(10, 0, 0), "pierna_i": Vector3(0, 0, 2), "pierna_d": Vector3(0, 0, -2), "brazo_i": Vector3(172, 0, 14), "codo_i": Vector3(14, 0, 0), "brazo_d": Vector3(172, 0, -14), "codo_d": Vector3(14, 0, 0)}
const TIRADO := {"alto": 0.2, "pie_plano": 0.0, "cadera": Vector3(88, 0, 0), "torso": Vector3(0, 0, 0), "cabeza": Vector3(-8, 20, 0), "pierna_d": Vector3(6, 0, 14), "rodilla_d": Vector3(-8, 0, 0), "pierna_i": Vector3(48, 0, -8), "rodilla_i": Vector3(-88, 0, 0), "brazo_i": Vector3(4, 0, -62), "codo_i": Vector3(24, 0, 0), "brazo_d": Vector3(4, 0, 72), "codo_d": Vector3(30, 0, 0)}
const SENTADO := {"alto": 0.35, "cadera": Vector3(18, 0, 0), "torso": Vector3(-46, 0, 0), "cabeza": Vector3(14, 0, 0), "pierna_d": Vector3(82, 0, 10), "rodilla_d": Vector3(-104, 0, 0), "pierna_i": Vector3(62, 0, -10), "rodilla_i": Vector3(-88, 0, 0), "brazo_i": Vector3(-34, 0, -20), "codo_i": Vector3(10, 0, 0), "brazo_d": Vector3(-28, 0, 22), "codo_d": Vector3(14, 0, 0)}
const AGACHADO := {"alto": 0.62, "torso": Vector3(-44, 0, 0), "cabeza": Vector3(30, 0, 0), "pierna_d": Vector3(30, 0, 6), "rodilla_d": Vector3(-112, 0, 0), "pierna_i": Vector3(98, 0, -6), "rodilla_i": Vector3(-104, 0, 0), "brazo_i": Vector3(54, 0, -10), "codo_i": Vector3(26, 0, 0), "brazo_d": Vector3(60, 0, 10), "codo_d": Vector3(30, 0, 0)}
const TACKLE := {"alto": 0.8, "pie_plano": 0.0, "cadera": Vector3(-74, 0, 0), "torso": Vector3(-4, 0, 0), "cabeza": Vector3(44, 0, 0), "pierna_d": Vector3(-14, 0, 5), "rodilla_d": Vector3(-14, 0, 0), "pierna_i": Vector3(10, 0, -5), "rodilla_i": Vector3(-46, 0, 0), "brazo_i": Vector3(142, 0, -14), "codo_i": Vector3(22, 0, 0), "brazo_d": Vector3(142, 0, 14), "codo_d": Vector3(22, 0, 0)}
const ABRAZO := {"alto": 0.7, "pie_plano": 0.0, "cadera": Vector3(-66, 0, 0), "torso": Vector3(-8, 0, 0), "cabeza": Vector3(20, 34, 0), "pierna_d": Vector3(24, 0, 5), "rodilla_d": Vector3(-52, 0, 0), "pierna_i": Vector3(-18, 0, -5), "rodilla_i": Vector3(-20, 0, 0), "brazo_i": Vector3(112, 24, -20), "codo_i": Vector3(72, 0, 0), "brazo_d": Vector3(112, -24, 20), "codo_d": Vector3(72, 0, 0)}
const DOBLADO := {"alto": 0.86, "pie_plano": 0.0, "cadera": Vector3(34, 0, 0), "torso": Vector3(-70, 0, 0), "cabeza": Vector3(-22, 0, 0), "pierna_d": Vector3(48, 0, 8), "rodilla_d": Vector3(-24, 0, 0), "pierna_i": Vector3(64, 0, -8), "rodilla_i": Vector3(-36, 0, 0), "brazo_i": Vector3(118, 0, -26), "codo_i": Vector3(16, 0, 0), "brazo_d": Vector3(124, 0, 26), "codo_d": Vector3(12, 0, 0)}
const BOCA_ABAJO := {"alto": 0.2, "pie_plano": 0.0, "cadera": Vector3(-86, 0, 0), "torso": Vector3(8, 0, 0), "cabeza": Vector3(26, 0, 0), "pierna_d": Vector3(-4, 0, 10), "rodilla_d": Vector3(-6, 0, 0), "pierna_i": Vector3(4, 0, -12), "rodilla_i": Vector3(-40, 0, 0), "brazo_i": Vector3(128, 0, -34), "codo_i": Vector3(50, 0, 0), "brazo_d": Vector3(120, 0, 34), "codo_d": Vector3(60, 0, 0)}
const BOLITA := {"alto": 0.42, "pie_plano": 0.0, "torso": Vector3(-58, 0, 0), "cabeza": Vector3(-44, 0, 0), "pierna_d": Vector3(112, 0, 4), "rodilla_d": Vector3(-128, 0, 0), "pierna_i": Vector3(118, 0, -4), "rodilla_i": Vector3(-132, 0, 0), "brazo_i": Vector3(76, 0, -8), "codo_i": Vector3(88, 0, 0), "brazo_d": Vector3(76, 0, 8), "codo_d": Vector3(88, 0, 0)}

const ARMADO := {"alto": 0.96, "pierna_i": Vector3(20, 0, -4), "rodilla_i": Vector3(-24, 0, 0), "pierna_d": Vector3(-12, 0, 6), "rodilla_d": Vector3(-20, 0, 0)}
const BLOQUEO := {"alto": 0.86, "torso": Vector3(-14, 10, 0), "cabeza": Vector3(-6, -10, 0), "pierna_i": Vector3(38, 0, -6), "rodilla_i": Vector3(-52, 0, 0), "pierna_d": Vector3(-14, 0, 8), "rodilla_d": Vector3(-44, 0, 0), "brazo_i": Vector3(92, 24, -4), "codo_i": Vector3(112, 0, 0), "brazo_d": Vector3(88, -24, 4), "codo_d": Vector3(116, 0, 0)}
const TAMBALEO := {"alto": 0.92, "torso": Vector3(24, -12, 0), "cabeza": Vector3(16, 14, 0), "pierna_i": Vector3(34, 0, -5), "rodilla_i": Vector3(-14, 0, 0), "pierna_d": Vector3(-26, 0, 6), "rodilla_d": Vector3(-20, 0, 0), "brazo_i": Vector3(48, 0, -40), "codo_i": Vector3(40, 0, 0), "brazo_d": Vector3(40, 0, 42), "codo_d": Vector3(36, 0, 0)}
const PINA_D := {"alto": 0.9, "torso": Vector3(-14, 46, 0), "cabeza": Vector3(6, -44, 0), "pierna_i": Vector3(40, 0, -4), "rodilla_i": Vector3(-46, 0, 0), "pierna_d": Vector3(-26, 0, 6), "rodilla_d": Vector3(-12, 0, 0), "brazo_i": Vector3(40, 0, -10), "codo_i": Vector3(112, 0, 0), "brazo_d": Vector3(92, 30, 4), "codo_d": Vector3(4, 0, 0)}
const PINA_I := {"alto": 0.9, "torso": Vector3(-14, -40, 0), "cabeza": Vector3(6, 38, 0), "pierna_i": Vector3(40, 0, -4), "rodilla_i": Vector3(-46, 0, 0), "pierna_d": Vector3(-26, 0, 6), "rodilla_d": Vector3(-12, 0, 0), "brazo_i": Vector3(92, -30, -4), "codo_i": Vector3(4, 0, 0), "brazo_d": Vector3(36, 0, 14), "codo_d": Vector3(118, 0, 0)}
const GANCHO_0 := {"alto": 0.76, "torso": Vector3(-24, -30, 0), "cabeza": Vector3(16, 26, 0), "pierna_i": Vector3(52, 0, -4), "rodilla_i": Vector3(-76, 0, 0), "pierna_d": Vector3(-6, 0, 6), "rodilla_d": Vector3(-66, 0, 0), "brazo_i": Vector3(60, 0, -8), "codo_i": Vector3(96, 0, 0), "brazo_d": Vector3(-30, 0, 14), "codo_d": Vector3(70, 0, 0)}
const GANCHO_1 := {"alto": 1.0, "torso": Vector3(14, 42, 0), "cabeza": Vector3(12, -36, 0), "pierna_i": Vector3(14, 0, -4), "rodilla_i": Vector3(-10, 0, 0), "pierna_d": Vector3(-20, 0, 6), "rodilla_d": Vector3(-8, 0, 0), "brazo_i": Vector3(10, 0, -24), "codo_i": Vector3(60, 0, 0), "brazo_d": Vector3(150, 0, -6), "codo_d": Vector3(44, 0, 0)}
const BATE_0 := {"alto": 0.92, "torso": Vector3(4, -72, 0), "cabeza": Vector3(0, 60, 0), "pierna_i": Vector3(34, 0, -5), "rodilla_i": Vector3(-38, 0, 0), "pierna_d": Vector3(-22, 0, 8), "rodilla_d": Vector3(-30, 0, 0), "brazo_i": Vector3(76, 40, 0), "codo_i": Vector3(40, 0, 0), "brazo_d": Vector3(70, -10, 78), "codo_d": Vector3(46, 0, 0)}
const BATE_1 := {"alto": 0.84, "torso": Vector3(-14, 84, 0), "cabeza": Vector3(6, -70, 0), "pierna_i": Vector3(48, 0, -5), "rodilla_i": Vector3(-54, 0, 0), "pierna_d": Vector3(-34, 0, 8), "rodilla_d": Vector3(-14, 0, 0), "brazo_i": Vector3(10, 0, -40), "codo_i": Vector3(60, 0, 0), "brazo_d": Vector3(84, 34, -6), "codo_d": Vector3(6, 0, 0)}

const TAJO_0 := {"alto": 0.98, "torso": Vector3(14, -26, 0), "cabeza": Vector3(-6, 22, 0), "pierna_i": Vector3(30, 0, -5), "rodilla_i": Vector3(-34, 0, 0), "pierna_d": Vector3(-18, 0, 8), "rodilla_d": Vector3(-24, 0, 0), "brazo_i": Vector3(56, 0, -16), "codo_i": Vector3(60, 0, 0), "brazo_d": Vector3(158, 0, 14), "codo_d": Vector3(52, 0, 0)}
const TAJO_1 := {"alto": 0.8, "torso": Vector3(-30, 34, 0), "cabeza": Vector3(16, -28, 0), "pierna_i": Vector3(54, 0, -5), "rodilla_i": Vector3(-66, 0, 0), "pierna_d": Vector3(-30, 0, 8), "rodilla_d": Vector3(-20, 0, 0), "brazo_i": Vector3(-20, 0, -30), "codo_i": Vector3(40, 0, 0), "brazo_d": Vector3(66, 16, 0), "codo_d": Vector3(10, 0, 0)}

const CABEZAZO := {"alto": 0.97, "pie_plano": 0.0, "cadera": Vector3(10, 0, 0), "torso": Vector3(18, 0, 0), "cabeza": Vector3(56, 12, 0), "pierna_i": Vector3(4, 0, -5), "rodilla_i": Vector3(-6, 0, 0), "pierna_d": Vector3(-6, 0, 6), "rodilla_d": Vector3(-8, 0, 0), "brazo_i": Vector3(-24, 0, -30), "codo_i": Vector3(14, 0, 0), "brazo_d": Vector3(-20, 0, 32), "codo_d": Vector3(14, 0, 0)}
const TIESO := {"alto": 0.2, "pie_plano": 0.0, "cadera": Vector3(89, 0, 0), "torso": Vector3(0, 0, 0), "cabeza": Vector3(10, 34, 0), "pierna_i": Vector3(2, 0, -7), "rodilla_i": Vector3(-4, 0, 0), "pierna_d": Vector3(4, 0, 9), "rodilla_d": Vector3(-4, 0, 0), "brazo_i": Vector3(-4, 0, -48), "codo_i": Vector3(8, 0, 0), "brazo_d": Vector3(-4, 0, 54), "codo_d": Vector3(8, 0, 0)}
const TIESO_CARA := {"alto": 0.8, "pie_plano": 0.0, "cadera": Vector3(-30, 0, 0), "torso": Vector3(-6, 0, 0), "cabeza": Vector3(-44, 0, 0), "pierna_i": Vector3(0, 0, -5), "rodilla_i": Vector3(-6, 0, 0), "pierna_d": Vector3(-4, 0, 6), "rodilla_d": Vector3(-8, 0, 0), "brazo_i": Vector3(-20, 0, -16), "codo_i": Vector3(10, 0, 0), "brazo_d": Vector3(-24, 0, 18), "codo_d": Vector3(10, 0, 0)}
const PECHAZO := {"alto": 0.93, "torso": Vector3(28, 0, 0), "cabeza": Vector3(34, 0, 0), "pierna_i": Vector3(26, 0, -4), "rodilla_i": Vector3(-30, 0, 0), "pierna_d": Vector3(-18, 0, 6), "rodilla_d": Vector3(-26, 0, 0), "brazo_i": Vector3(-46, 0, -44), "codo_i": Vector3(30, 0, 0), "brazo_d": Vector3(-40, 0, 48), "codo_d": Vector3(34, 0, 0)}
const RODILLAS := {"alto": 0.5, "pie_plano": 0.0, "torso": Vector3(-16, 0, 0), "cabeza": Vector3(-34, 8, 0), "pierna_i": Vector3(2, 0, -8), "rodilla_i": Vector3(-96, 0, 0), "pierna_d": Vector3(-4, 0, 9), "rodilla_d": Vector3(-90, 0, 0), "brazo_i": Vector3(6, 0, -12), "codo_i": Vector3(22, 0, 0), "brazo_d": Vector3(2, 0, 14), "codo_d": Vector3(18, 0, 0)}
const HERIDO := {"alto": 0.86, "torso": Vector3(-38, 8, 0), "cabeza": Vector3(-14, 0, 0), "pierna_i": Vector3(40, 0, -6), "rodilla_i": Vector3(-46, 0, 0), "pierna_d": Vector3(-8, 0, 8), "rodilla_d": Vector3(-40, 0, 0), "brazo_i": Vector3(44, 34, 0), "codo_i": Vector3(92, 0, 0), "brazo_d": Vector3(40, -34, 0), "codo_d": Vector3(96, 0, 0)}

const REVES := {"alto": 0.88, "torso": Vector3(-8, -62, 0), "cabeza": Vector3(4, 52, 0), "pierna_i": Vector3(40, 0, -5), "rodilla_i": Vector3(-46, 0, 0), "pierna_d": Vector3(-26, 0, 8), "rodilla_d": Vector3(-20, 0, 0), "brazo_i": Vector3(24, 0, -30), "codo_i": Vector3(64, 0, 0), "brazo_d": Vector3(82, 0, 62), "codo_d": Vector3(8, 0, 0)}
const GARROTE_0 := {"alto": 1.0, "torso": Vector3(18, 0, 0), "cabeza": Vector3(-10, 0, 0), "pierna_i": Vector3(26, 0, -5), "rodilla_i": Vector3(-28, 0, 0), "pierna_d": Vector3(-20, 0, 8), "rodilla_d": Vector3(-20, 0, 0), "brazo_i": Vector3(164, -22, 0), "codo_i": Vector3(54, 0, 0), "brazo_d": Vector3(168, 12, 0), "codo_d": Vector3(60, 0, 0)}
const GARROTE_1 := {"alto": 0.72, "torso": Vector3(-46, 0, 0), "cabeza": Vector3(28, 0, 0), "pierna_i": Vector3(62, 0, -5), "rodilla_i": Vector3(-80, 0, 0), "pierna_d": Vector3(-30, 0, 8), "rodilla_d": Vector3(-36, 0, 0), "brazo_i": Vector3(100, -26, 0), "codo_i": Vector3(14, 0, 0), "brazo_d": Vector3(104, 14, 0), "codo_d": Vector3(8, 0, 0)}
const ESTOCADA_0 := {"alto": 0.86, "torso": Vector3(-4, -44, 0), "cabeza": Vector3(4, 40, 0), "pierna_i": Vector3(40, 0, -5), "rodilla_i": Vector3(-50, 0, 0), "pierna_d": Vector3(-14, 0, 8), "rodilla_d": Vector3(-44, 0, 0), "brazo_i": Vector3(76, 0, -16), "codo_i": Vector3(30, 0, 0), "brazo_d": Vector3(-20, 0, 20), "codo_d": Vector3(110, 0, 0)}
const ESTOCADA_1 := {"alto": 0.74, "torso": Vector3(-26, 40, 0), "cabeza": Vector3(16, -36, 0), "pierna_i": Vector3(76, 0, -4), "rodilla_i": Vector3(-82, 0, 0), "pierna_d": Vector3(-46, 0, 6), "rodilla_d": Vector3(-6, 0, 0), "brazo_i": Vector3(-30, 0, -40), "codo_i": Vector3(16, 0, 0), "brazo_d": Vector3(104, 24, 0), "codo_d": Vector3(2, 0, 0)}
const COLGADO := {"alto": 1.0, "pie_plano": 0.0, "torso": Vector3(-4, 0, 0), "cabeza": Vector3(26, 0, 0), "pierna_i": Vector3(34, 0, -4), "rodilla_i": Vector3(-64, 0, 0), "pierna_d": Vector3(-6, 0, 5), "rodilla_d": Vector3(-24, 0, 0), "brazo_i": Vector3(168, 0, -8), "codo_i": Vector3(12, 0, 0), "brazo_d": Vector3(168, 0, 8), "codo_d": Vector3(12, 0, 0)}
const SUBIENDO := {"alto": 0.9, "pie_plano": 0.0, "torso": Vector3(-52, 0, 0), "cabeza": Vector3(34, 0, 0), "pierna_i": Vector3(104, 0, -8), "rodilla_i": Vector3(-112, 0, 0), "pierna_d": Vector3(-10, 0, 6), "rodilla_d": Vector3(-30, 0, 0), "brazo_i": Vector3(40, 0, -14), "codo_i": Vector3(16, 0, 0), "brazo_d": Vector3(40, 0, 14), "codo_d": Vector3(16, 0, 0)}

const PARACAIDAS := {"alto": 1.0, "pie_plano": 0.0, "torso": Vector3(-4, 0, 0), "cabeza": Vector3(-6, 0, 0), "pierna_i": Vector3(24, 0, -7), "rodilla_i": Vector3(-34, 0, 0), "pierna_d": Vector3(10, 0, 7), "rodilla_d": Vector3(-46, 0, 0), "brazo_i": Vector3(150, 0, -26), "codo_i": Vector3(24, 0, 0), "brazo_d": Vector3(150, 0, 26), "codo_d": Vector3(24, 0, 0)}

# Piernas de los pasajeros, y brazos cuando no llevan arma de fuego.
const ASIENTOS := {
	"manubrio": {"pie_plano": 0.4, "pierna_i": Vector3(64, 0, -7), "rodilla_i": Vector3(-62, 0, 0), "pierna_d": Vector3(64, 0, 7), "rodilla_d": Vector3(-62, 0, 0), "brazo_i": Vector3(30, 0, -14), "codo_i": Vector3(40, 0, 0), "brazo_d": Vector3(30, 0, 14), "codo_d": Vector3(40, 0, 0)},
	"hombros": {"pie_plano": 0.3, "pierna_i": Vector3(82, 0, -9), "rodilla_i": Vector3(-92, 0, 0), "pierna_d": Vector3(82, 0, 9), "rodilla_d": Vector3(-92, 0, 0), "brazo_i": Vector3(36, 0, -12), "codo_i": Vector3(54, 0, 0), "brazo_d": Vector3(36, 0, 12), "codo_d": Vector3(54, 0, 0)},
	"ventana": {"pie_plano": 0.4, "pierna_i": Vector3(76, 0, 0), "rodilla_i": Vector3(-80, 0, 0), "pierna_d": Vector3(76, 0, 0), "rodilla_d": Vector3(-80, 0, 0), "brazo_i": Vector3(30, 0, -14), "codo_i": Vector3(50, 0, 0), "brazo_d": Vector3(30, 0, 14), "codo_d": Vector3(50, 0, 0)},
	"silla": {"pie_plano": 0.8, "pierna_i": Vector3(80, 0, -5), "rodilla_i": Vector3(-72, 0, 0), "pierna_d": Vector3(80, 0, 5), "rodilla_d": Vector3(-72, 0, 0), "brazo_i": Vector3(34, 0, -12), "codo_i": Vector3(54, 0, 0), "brazo_d": Vector3(34, 0, 12), "codo_d": Vector3(54, 0, 0)},
	"techo": {"pierna_i": Vector3(4, 0, -4), "rodilla_i": Vector3(-6, 0, 0), "pierna_d": Vector3(4, 0, 4), "rodilla_d": Vector3(-6, 0, 0), "brazo_i": Vector3(34, 0, -14), "codo_i": Vector3(60, 0, 0), "brazo_d": Vector3(34, 0, 14), "codo_d": Vector3(60, 0, 0)},
	"puerta": {"pie_plano": 0.6, "pierna_i": Vector3(74, 0, -6), "rodilla_i": Vector3(-58, 0, 0), "pierna_d": Vector3(68, 0, 6), "rodilla_d": Vector3(-70, 0, 0), "brazo_i": Vector3(34, 0, -14), "codo_i": Vector3(50, 0, 0), "brazo_d": Vector3(34, 0, 14), "codo_d": Vector3(50, 0, 0)},
}

static func pedalear(f: float) -> Dictionary:
	return {"alto": 1.27, "pie_plano": 0.6, "torso": Vector3(-34, 0, 0), "cabeza": Vector3(24, 0, 0),
		"pierna_i": Vector3(48 + 24 * sin(f), 0, -5), "rodilla_i": Vector3(-62 - 26 * sin(f + 0.9), 0, 0),
		"pierna_d": Vector3(48 - 24 * sin(f), 0, 5), "rodilla_d": Vector3(-62 + 26 * sin(f + 0.9), 0, 0),
		"brazo_i": Vector3(70, 0, -10), "codo_i": Vector3(20, 0, 0), "brazo_d": Vector3(70, 0, 10), "codo_d": Vector3(20, 0, 0)}

# Dinosaurio: patas de correr, brazos quietos. muerde: segundos desde que tiró el mordisco.
static func bestia(f: float, v: float, muerde: float, aire := false) -> Dictionary:
	var k := clampf(v / 9.0, 0.0, 1.0)
	var s := sin(f)
	var m := sin(PI * clampf(muerde / 0.36, 0.0, 1.0))
	var paso := 14.0 * minf(1.0, v) + 32.0 * k
	var p := {"alto": 0.95 - 0.05 * k, "torso": Vector3(-6.0 * k - 30.0 * m, 5.0 * s * k, 0), "cabeza": Vector3(4.0 * k + 34.0 * sin(PI * clampf(muerde / 0.16, 0.0, 1.0)), -4.0 * s * k, 0), "cadera": Vector3(0, 4.0 * s * k, 0),
		"pierna_i": Vector3(22 + paso * s, 0, -4), "rodilla_i": Vector3(-46 - paso * 0.7 * cos(f), 0, 0), "pierna_d": Vector3(22 - paso * s, 0, 4), "rodilla_d": Vector3(-46 + paso * 0.7 * cos(f), 0, 0),
		"brazo_i": Vector3(34, 0, -6), "codo_i": Vector3(70, 0, 0), "brazo_d": Vector3(34, 0, 6), "codo_d": Vector3(70, 0, 0)}
	if aire:
		p.pierna_i = Vector3(60, 0, -6)
		p.pierna_d = Vector3(20, 0, 6)
	return p

# Crol, boca abajo en la superficie. Quieto, se mantiene a flote pataleando.
static func nadar(f: float, k: float) -> Dictionary:
	var s := sin(f)
	return mezclar({"alto": 1.0, "pie_plano": 0.0, "torso": Vector3(-6, 0, 0), "cabeza": Vector3(4, 0, 0), "pierna_i": Vector3(24 + 16 * s, 0, -8), "rodilla_i": Vector3(-44 - 14 * s, 0, 0), "pierna_d": Vector3(24 - 16 * s, 0, 8), "rodilla_d": Vector3(-44 + 14 * s, 0, 0), "brazo_i": Vector3(58, 0, -52 - 14 * s), "codo_i": Vector3(24, 0, 0), "brazo_d": Vector3(58, 0, 52 - 14 * s), "codo_d": Vector3(24, 0, 0)},
		{"alto": 1.0, "pie_plano": 0.0, "cadera": Vector3(-76, s * 14, 0), "torso": Vector3(4, s * 12, 0), "cabeza": Vector3(44, 0, 0), "pierna_i": Vector3(4 + 18 * sin(f * 2.0), 0, -4), "rodilla_i": Vector3(-14, 0, 0), "pierna_d": Vector3(4 - 18 * sin(f * 2.0), 0, 4), "rodilla_d": Vector3(-14, 0, 0), "brazo_i": Vector3(90 + 88 * s, 0, -12), "codo_i": Vector3(24, 0, 0), "brazo_d": Vector3(90 - 88 * s, 0, 12), "codo_d": Vector3(24, 0, 0)}, k)

static func mezclar(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var r := {}
	for n in a:
		r[n] = a[n]
	for n in b:
		if not r.has(n):
			r[n] = 1.0 if n in ["alto", "pie_plano"] else (0.0 if n == "subir" else Vector3.ZERO)
	for n in r:
		var fin = b.get(n, 1.0 if n in ["alto", "pie_plano"] else (0.0 if n == "subir" else Vector3.ZERO))
		r[n] = lerp(r[n], fin, k)
	return r

# lista: [[tiempo, pose], ...]; suaviza entre una y otra.
static func secuencia(lista: Array, t: float) -> Dictionary:
	if t <= lista[0][0]:
		return lista[0][1]
	for i in lista.size() - 1:
		if t < lista[i + 1][0]:
			var k: float = (t - lista[i][0]) / (lista[i + 1][0] - lista[i][0])
			return mezclar(lista[i][1], lista[i + 1][1], k * k * (3.0 - 2.0 * k))
	return lista[-1][1]

static func valor(lista: Array, t: float) -> float:
	if t <= lista[0][0]:
		return lista[0][1]
	for i in lista.size() - 1:
		if t < lista[i + 1][0]:
			return lerpf(lista[i][1], lista[i + 1][1], (t - lista[i][0]) / (lista[i + 1][0] - lista[i][0]))
	return lista[-1][1]

static func caminar(f: float) -> Dictionary:
	var s := sin(f)
	var c := cos(f)
	return {"torso": Vector3(-3, s * 6, 0), "cabeza": Vector3(1, -s * 6, 0),
		"pierna_d": Vector3(4 + 25 * s, 0, 1), "rodilla_d": Vector3(-8 - 38 * maxf(0, c), 0, 0),
		"pierna_i": Vector3(4 - 25 * s, 0, -1), "rodilla_i": Vector3(-8 - 38 * maxf(0, -c), 0, 0),
		"brazo_d": Vector3(4 - 22 * s, 0, 7), "codo_d": Vector3(22 - 8 * s, 0, 0),
		"brazo_i": Vector3(4 + 22 * s, 0, -7), "codo_i": Vector3(22 + 8 * s, 0, 0)}

static func correr(f: float) -> Dictionary:
	var s := sin(f)
	var c := cos(f)
	return {"pie_plano": 0.45, "subir": 0.1 * absf(sin(f + 0.5)), "cadera": Vector3(-9, s * 10, 0), "torso": Vector3(-17, -s * 24, 0), "cabeza": Vector3(17, s * 14, 0),
		"pierna_d": Vector3(24 + 56 * s, 0, 1), "rodilla_d": Vector3(-22 - 92 * maxf(0, cos(f + 0.35)), 0, 0),
		"pierna_i": Vector3(24 - 56 * s, 0, -1), "rodilla_i": Vector3(-22 - 92 * maxf(0, -cos(f + 0.35)), 0, 0),
		"brazo_d": Vector3(4 - 62 * s, 0, 12), "codo_d": Vector3(96 - 14 * s, 0, 0),
		"brazo_i": Vector3(4 + 62 * s, 0, -12), "codo_i": Vector3(96 + 14 * s, 0, 0)}
