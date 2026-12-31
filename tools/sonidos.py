"""Genera los sonidos originales de Trifulca (síntesis pura, sin grabaciones).
Uso: python3 tools/sonidos.py   ->  escribe sonidos/*.wav"""
import math, os, random, struct, wave
R = 22050
AQUI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sonidos")

def capa(seg, f):
    return [f(i / R) for i in range(int(seg * R))]

def mezclar(*capas):
    return [sum(c[i] for c in capas if i < len(c)) for i in range(max(map(len, capas)))]

def ruido(seg, caida, corte, nivel=1.0, ataque=0.0):
    """Ruido con filtro grave (corte en Hz) y caída exponencial."""
    k, y, salida = 1 - math.exp(-2 * math.pi * corte / R), 0.0, []
    for i in range(int(seg * R)):
        t = i / R
        y += k * (random.uniform(-1, 1) - y)
        salida.append(y * nivel * math.exp(-t / caida) * (min(1, t / ataque) if ataque else 1))
    return salida

def tono(seg, f0, f1, caida, nivel=1.0, desde=0.0):
    """Tono que se desliza de f0 a f1 y puede empezar más tarde."""
    fase, salida = 0.0, [0.0] * int(desde * R)
    for i in range(int(seg * R)):
        t = i / R
        fase += 2 * math.pi * (f1 + (f0 - f1) * math.exp(-t / (seg * 0.25))) / R
        salida.append(math.sin(fase) * nivel * math.exp(-t / caida) * min(1, t / 0.002))
    return salida

def clic(desde, tono_hz):
    return [0.0] * int(desde * R) + mezclar(ruido(0.05, 0.008, 6000, 0.8), tono(0.05, tono_hz, tono_hz * 0.7, 0.012, 0.5))

def guardar(nombre, datos, pico, fuerza=1.0, suave=True):
    datos = [math.tanh(d * fuerza) for d in datos]
    if suave:
        n = min(200, len(datos))
        for i in range(n):
            datos[-1 - i] *= i / n
    m = max(abs(d) for d in datos)
    with wave.open(os.path.join(AQUI, nombre + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes(b"".join(struct.pack("<h", int(d / m * pico * 32767)) for d in datos))

def main():
    os.makedirs(AQUI, exist_ok=True)
    random.seed(7)
    guardar("pistola", mezclar(ruido(0.28, 0.035, 7000, 1.6), ruido(0.28, 0.09, 900, 1.6), tono(0.18, 320, 70, 0.05, 0.9)), 0.85, 2.0)
    guardar("subfusil", mezclar(ruido(0.14, 0.02, 8000, 1.5), ruido(0.14, 0.04, 1300, 1.3), tono(0.09, 380, 110, 0.03, 0.7)), 0.7, 1.8)
    guardar("rifle", mezclar(ruido(0.5, 0.03, 9000, 1.8), ruido(0.5, 0.15, 700, 2.4), tono(0.3, 240, 45, 0.09, 1.2)), 0.95, 2.4)
    guardar("explosion", mezclar(ruido(1.1, 0.05, 6000, 1.6), ruido(1.1, 0.35, 420, 3.2), tono(0.8, 120, 28, 0.25, 1.6)), 0.98, 2.2)
    guardar("escopeta", mezclar(ruido(0.6, 0.05, 5000, 2.0), ruido(0.6, 0.18, 600, 2.8), tono(0.3, 200, 40, 0.1, 1.4)), 0.95, 2.6)
    guardar("bazooca", mezclar(ruido(0.7, 0.3, 2600, 1.6, 0.02), ruido(0.7, 0.12, 500, 2.4), tono(0.35, 170, 45, 0.12, 1.2)), 0.9, 1.8)
    guardar("cabeza", mezclar(ruido(0.05, 0.02, 4500, 1.4), tono(0.45, 2350, 2300, 0.14, 1.0), tono(0.45, 3530, 3500, 0.09, 0.5), tono(0.12, 240, 90, 0.05, 1.2)), 0.9, 1.5)
    guardar("pocas", clic(0.0, 2100), 0.35)
    guardar("vacia", mezclar(clic(0.0, 700), clic(0.05, 500)), 0.6)
    guardar("acierto", mezclar(tono(0.06, 1900, 1500, 0.5, 30), ruido(0.02, 0.6, 7000, 60)), 0.6)
    guardar("vidrio", mezclar(ruido(0.5, 0.03, 9000, 1.6), *[tono(0.4, f, f * 0.98, 0.07, 0.35, d) for f, d in [(2900, 0), (4100, 0.03), (3500, 0.07), (5200, 0.11), (4600, 0.16), (3900, 0.22)]]), 0.75, 1.3)
    guardar("madera", mezclar(ruido(0.3, 0.02, 3200, 1.8), ruido(0.3, 0.07, 800, 1.6), tono(0.2, 260, 120, 0.05, 0.9), [0.0] * int(0.06 * R) + ruido(0.2, 0.03, 2400, 1.0)), 0.8, 1.7)
    guardar("metal", mezclar(ruido(0.08, 0.02, 5000, 1.2), tono(0.6, 410, 400, 0.16, 0.8), tono(0.6, 1130, 1110, 0.1, 0.5), tono(0.5, 1870, 1850, 0.06, 0.3)), 0.7, 1.4)
    guardar("derrumbe", mezclar(ruido(0.9, 0.06, 2600, 1.6), ruido(0.9, 0.28, 480, 2.6), tono(0.5, 110, 35, 0.16, 1.3), [0.0] * int(0.15 * R) + ruido(0.5, 0.1, 1500, 1.0)), 0.95, 2.0)
    guardar("minigun", mezclar(ruido(0.1, 0.014, 9000, 1.6), ruido(0.1, 0.03, 1100, 1.5), tono(0.07, 300, 90, 0.022, 0.9)), 0.7, 2.0)
    guardar("lanzagranadas", mezclar(ruido(0.25, 0.05, 1500, 1.4), tono(0.22, 260, 80, 0.06, 1.5)), 0.85, 1.7)
    guardar("pinchazo", mezclar(ruido(0.06, 0.012, 5000, 1.8), ruido(0.6, 0.22, 7000, 0.8, 0.02)), 0.75, 1.3)
    guardar("helice", capa(0.5, lambda t: (math.sin(2 * math.pi * 60 * t) + 0.7 * math.sin(2 * math.pi * 120 * t + 1) + 0.5 * math.sin(2 * math.pi * 34 * t) + 0.35 * math.sin(2 * math.pi * 410 * t)) * (0.12 + max(0, math.sin(2 * math.pi * 12 * t)) ** 3)), 0.75, 0.9, False)
    guardar("aire", ruido(0.2, 0.07, 1800, 1.0, 0.05), 0.4)
    guardar("golpe", mezclar(ruido(0.16, 0.015, 3500, 1.2), ruido(0.16, 0.05, 500, 1.6), tono(0.16, 190, 55, 0.05, 1.3)), 0.9, 1.8)
    guardar("dano", mezclar(ruido(0.18, 0.04, 700, 1.4), tono(0.18, 150, 80, 0.06, 1.0)), 0.7, 1.4)
    guardar("kill", mezclar(tono(0.12, 620, 620, 0.06, 0.8), tono(0.3, 930, 930, 0.1, 0.9, 0.08), tono(0.3, 1860, 1860, 0.05, 0.25, 0.08)), 0.6)
    guardar("muerte", mezclar(ruido(0.4, 0.08, 600, 1.5), tono(0.4, 260, 50, 0.14, 1.0)), 0.8, 1.5)
    guardar("recarga", mezclar(clic(0.0, 900), clic(0.16, 650), clic(0.3, 1200)), 0.5)
    # Motor: armónicos de 40 Hz en un tramo de ciclos enteros, para repetirlo sin cortes.
    guardar("motor", capa(0.5, lambda t: sum(math.sin(2 * math.pi * 40 * n * t + n * n) * a for n, a in
            [(1, 0.6), (2, 1.0), (3, 0.5), (4, 0.6), (6, 0.3), (8, 0.18)]) * (1 + 0.25 * math.sin(2 * math.pi * 20 * t))), 0.6, 0.7, False)
    guardar("lanzallamas", mezclar(ruido(0.34, 0.2, 1300, 1.6, 0.04), ruido(0.34, 0.16, 300, 2.2, 0.03)), 0.6, 1.5)
    guardar("chapuzon", mezclar(ruido(0.55, 0.16, 1500, 1.8, 0.03), ruido(0.55, 0.06, 5000, 0.8, 0.01)), 0.6, 1.3)
    guardar("apagar", ruido(0.5, 0.16, 5200, 1.0, 0.03), 0.55)
    guardar("desinfle", capa(1.7, lambda t: (0.6 if math.sin(2 * math.pi * (95 + 60 * math.sin(t * 9) + 90 * t) * t) > 0.3 else -0.5) * (0.6 + 0.4 * math.sin(2 * math.pi * 23 * t)) * min(1, t / 0.02) * (1 - t / 1.7)), 0.5, 1.0)
    guardar("silbido", capa(1.15, lambda t: math.sin(2 * math.pi * (1500 * t - 480 * t * t)) * min(1, t / 0.04) * (1 - t / 1.2)), 0.4)
    guardar("campanita", mezclar(tono(0.9, 2090, 2090, 0.22, 0.9), tono(0.9, 3140, 3140, 0.16, 0.5), tono(0.7, 4180, 4180, 0.1, 0.3, 0.05)), 0.5)
    cloc = lambda d, f, l: [0.0] * int(d * R) + capa(l, lambda t: (math.sin(2 * math.pi * (f + 260 * math.sin(math.pi * t / l)) * t) + 0.5 * math.sin(4 * math.pi * f * t)) * math.sin(math.pi * t / l) * (0.7 + 0.3 * math.sin(2 * math.pi * 55 * t)))
    guardar("gallina", mezclar(cloc(0.0, 620, 0.09), cloc(0.14, 600, 0.09), cloc(0.27, 640, 0.09), cloc(0.41, 760, 0.42)), 0.5, 1.4)
    guardar("resorte", capa(0.7, lambda t: math.sin(2 * math.pi * 150 * t + 5 * math.sin(2 * math.pi * 11 * t)) * math.exp(-t / 0.2)), 0.7, 1.4)
    guardar("trompo", capa(1.8, lambda t: math.sin(2 * math.pi * (180 * t + 210 * t * t)) * (0.55 + 0.45 * math.sin(2 * math.pi * (4 * t + 6 * t * t))) * min(1, t / 0.05) * (1 - t / 1.8)), 0.45, 1.2)
    bombo = lambda d: [0.0] * int(d * R) + tono(0.16, 130, 45, 0.07, 1.3)
    palma = lambda d: [0.0] * int(d * R) + ruido(0.09, 0.025, 3800, 0.9)
    P = math.pi / 9.0 # un paso del baile: ver risas.gd
    guardar("ritmo", mezclar([0.0] * int(3.2 * R), *[bombo(P * k) for k in range(9)], *[palma(P * (k + 0.5)) for k in range(8)],
        *[tono(0.15, f, f, 0.06, 0.45, P * k * 0.5) for k, f in enumerate([330, 392, 440, 392, 523, 440, 392, 330, 294, 330, 392, 440, 392, 330, 294, 330])]), 0.55, 1.2)

main()
