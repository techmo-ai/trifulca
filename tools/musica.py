"""Música y sonidos originales de la campaña de Trifulca, hechos por síntesis.
Uso: python3 tools/musica.py  (necesita numpy)  ->  escribe sonidos/*.wav
     python3 tools/musica.py musica_menu musica_patio  ->  solo esos"""
import os, sys, wave
import numpy as np
R = 22050
AQUI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sonidos")
azar = np.random.default_rng(11)

def hz(nota):  # nota MIDI
    return 440.0 * 2 ** ((nota - 69) / 12)

def onda(tipo, f, seg, vib=0.0):
    t = np.arange(int(seg * R)) / R
    fase = f * t + vib * np.sin(2 * np.pi * 5.5 * t) * f / 200
    x = fase % 1.0
    return {"seno": np.sin(2 * np.pi * fase), "cuad": np.tanh(6 * np.sin(2 * np.pi * fase)), "tri": 4 * np.abs(x - 0.5) - 1, "sierra": 2 * x - 1}[tipo]

def env(n, ataque, caida, sost=0.0):
    t = np.arange(n) / R
    e = np.minimum(1, t / max(ataque, 1e-4)) * (sost + (1 - sost) * np.exp(-t / caida))
    fin = min(n, int(0.015 * R))
    e[-fin:] *= np.linspace(1, 0, fin)
    return e

def grave(x, corte):  # filtro que saca los agudos
    F = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / R)
    return np.fft.irfft(F / (1 + (f / corte) ** 4), len(x))

class Tema:
    def __init__(self, pulso, pulsos):
        self.p = pulso
        self.x = np.zeros(int(pulso * pulsos * R))
    def pon(self, cuando, s, vol):  # lo que pasa del final vuelve al principio: así el tema se repite sin corte
        i = (int(cuando * self.p * R) + np.arange(len(s))) % len(self.x)
        np.add.at(self.x, i, s * vol)
    def nota(self, cuando, n, dura, tipo, vol, ataque=0.005, caida=0.25, sost=0.3, corte=3000, vib=0.0):
        s = onda(tipo, hz(n), dura * self.p, vib)
        self.pon(cuando, grave(s, corte) * env(len(s), ataque, caida, sost), vol)
    def bombo(self, c, vol=0.9):
        t = np.arange(int(0.22 * R)) / R
        self.pon(c, np.sin(2 * np.pi * (45 * t + 9 * (1 - np.exp(-t * 28)))) * np.exp(-t / 0.07), vol)
    def caja(self, c, vol=0.5):
        t = np.arange(int(0.18 * R)) / R
        self.pon(c, (azar.uniform(-1, 1, len(t)) * 0.8 + np.sin(2 * np.pi * 190 * t) * 0.5) * np.exp(-t / 0.05), vol)
    def plato(self, c, vol=0.14, dura=0.03):
        r = azar.uniform(-1, 1, int(dura * 5 * R))
        self.pon(c, np.diff(r, prepend=0) * np.exp(-np.arange(len(r)) / R / dura), vol)

def guardar(nombre, x, pico):
    if sys.argv[1:] and nombre not in sys.argv[1:]:
        return
    x = np.tanh(x * 1.1)
    x = x / np.abs(x).max() * pico
    with wave.open(os.path.join(AQUI, nombre + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes((x * 32767).astype("<i2").tobytes())

def feria():  # vals de calesita, un poco torcido
    t = Tema(60 / 156, 48)
    acordes = [(45, [57, 60, 64]), (45, [57, 60, 64]), (40, [56, 59, 64]), (40, [56, 59, 62]), (45, [57, 60, 64]), (41, [57, 60, 65]), (40, [56, 59, 64]), (45, [57, 60, 64])] * 2
    voz = [76, 75, 76, 81, 80, 76, 74, 71, 74, 72, 71, 68, 69, 72, 76, 77, 74, 77, 76, 75, 76, 69, None, None,
           81, 80, 81, 84, 81, 76, 80, 79, 80, 83, 80, 76, 81, 84, 88, 86, 84, 81, 80, 76, 80, 81, None, None]
    for c, (b, a) in enumerate(acordes):
        t.nota(c * 3, b, 0.9, "tri", 0.5, caida=0.3)
        for k in (1, 2):
            for n in a:
                t.nota(c * 3 + k, n, 0.4, "cuad", 0.07, caida=0.1, corte=1800)
        t.plato(c * 3 + 1, 0.06); t.plato(c * 3 + 2, 0.06)
        if c % 2 == 0: t.bombo(c * 3, 0.45)
    for k, n in enumerate(voz):
        if n:
            t.nota(k, n, 0.95, "tri", 0.26, caida=0.4, vib=1.6, corte=5000)
            t.nota(k, n + 12, 0.5, "seno", 0.07, caida=0.15, vib=2.0)
    return t.x

def calle():  # suspenso, para cuando se avanza
    t = Tema(60 / 104, 32)
    for c, b in enumerate([33, 33, 36, 31, 33, 33, 29, 28]):
        for k, d in enumerate([0, 0, 12, 0, 0, 10, 0, 7]):
            t.nota(c * 4 + k / 2, b + d, 0.42, "sierra", 0.34, caida=0.16, corte=420)
        for n in (b + 24, b + 27, b + 31):
            t.nota(c * 4, n, 4.0, "sierra", 0.045, ataque=0.5, caida=3.0, sost=0.6, corte=900)
        t.bombo(c * 4, 0.6); t.bombo(c * 4 + 2.5, 0.45); t.caja(c * 4 + 2, 0.2)
        for k in range(8): t.plato(c * 4 + k / 2, 0.05 if k % 2 else 0.09)
    for c, n in [(6, 69), (7, 68), (14, 72), (15, 71), (22, 69), (23, 64), (30, 65), (31, 64)]:
        t.nota(c, n, 0.9, "tri", 0.14, caida=0.5, vib=1.0)
    return t.x

def pelea():  # rápida, para las oleadas
    t = Tema(60 / 156, 64)
    bajos = [40, 40, 43, 45, 40, 40, 47, 46, 40, 40, 43, 45, 36, 38, 40, 40]
    riff = [(0, 64), (0.75, 67), (1.5, 69), (2, 70), (2.5, 69), (3, 67), (3.5, 64)]
    for c, b in enumerate(bajos):
        for k in range(8):
            t.nota(c * 4 + k / 2, b + (12 if k in (3, 6) else 0), 0.45, "sierra", 0.36, caida=0.14, corte=900)
        for d in (0, 7):
            t.nota(c * 4, b + 12 + d, 0.8, "sierra", 0.14, caida=0.3, corte=2200)
            t.nota(c * 4 + 2.5, b + 12 + d, 0.6, "sierra", 0.12, caida=0.2, corte=2200)
        for k in (0, 1.5, 2, 3.5): t.bombo(c * 4 + k, 0.75)
        for k in (1, 3): t.caja(c * 4 + k, 0.5)
        if c % 4 == 3:
            for k in range(4): t.caja(c * 4 + 3 + k / 4, 0.25 + 0.08 * k)
        for k in range(8): t.plato(c * 4 + k / 2, 0.12 if k % 2 == 0 else 0.07)
        if c % 4 < 2 or c >= 8:
            for q, n in riff: t.nota(c * 4 + q, n + (b - 40), 0.42, "cuad", 0.13, caida=0.16, corte=3500, vib=0.8)
    return t.x

def jefe():  # pesada
    t = Tema(60 / 138, 64)
    for c, b in enumerate([33, 33, 34, 33, 33, 33, 39, 38, 33, 33, 34, 33, 41, 40, 39, 38]):
        for k, d in [(0, 0), (0.5, 0), (0.75, 0), (1.5, 1), (2, 0), (2.5, 0), (2.75, 0), (3.5, 3)]:
            s = np.tanh(3 * onda("sierra", hz(b + d), 0.4 * t.p)) + 0.6 * np.tanh(3 * onda("sierra", hz(b + d + 7), 0.4 * t.p))
            t.pon(c * 4 + k, grave(s, 1300) * env(len(s), 0.004, 0.12, 0.25), 0.34)
        for k in (0, 0.75, 2, 2.75): t.bombo(c * 4 + k, 0.95)
        for k in (1, 3): t.caja(c * 4 + k, 0.6)
        for k in range(16): t.plato(c * 4 + k / 4, 0.1 if k % 4 == 0 else 0.045)
        for n in (b + 24, b + 25 if c % 4 == 2 else b + 27, b + 31):
            t.nota(c * 4, n, 1.6, "sierra", 0.09, ataque=0.03, caida=0.7, corte=1700)
    linea = [69, 70, 69, 65, 64, 65, 69, 76, 75, 74, 69, 70, 72, 70, 69, 68]
    for k, n in enumerate(linea):
        t.nota(32 + k * 2, n, 1.7, "cuad", 0.12, caida=0.6, corte=2600, vib=1.6)
    return t.x

def ruta():  # rock de carretera
    t = Tema(60 / 168, 64)
    for c, b in enumerate([40, 40, 43, 43, 45, 45, 40, 40, 36, 36, 38, 38, 40, 40, 47, 47]):
        for k in range(8):
            for d, v in ((0, 0.24), (7, 0.17), (12, 0.1)):
                s = np.tanh(2.5 * onda("sierra", hz(b + d), 0.46 * t.p))
                t.pon(c * 4 + k / 2, grave(s, 1900) * env(len(s), 0.003, 0.11 if k % 4 else 0.3, 0.2), v)
            t.plato(c * 4 + k / 2, 0.12)
        for k in (0, 1, 2, 2.5): t.bombo(c * 4 + k, 0.8)
        for k in (1, 3): t.caja(c * 4 + k, 0.55)
    for k, n in enumerate([76, 79, 81, 79, 76, 74, 71, 74, 76, 79, 83, 81, 79, 76, 78, 76]):
        t.nota(k * 4 + (0.5 if k % 2 else 0), n, 2.6, "sierra", 0.13, ataque=0.02, caida=1.0, sost=0.5, corte=3000, vib=2.2)
    return t.x

def sigilo():  # casi nada: latidos, bajo y gotas
    t = Tema(60 / 84, 32)
    for c, b in enumerate([33, 33, 32, 33, 33, 36, 32, 32]):
        t.bombo(c * 4, 0.5); t.bombo(c * 4 + 0.4, 0.35)
        for k, d in [(0, 0), (1.5, 0), (2, 3), (3, 2)]:
            t.nota(c * 4 + k, b + d, 0.5, "tri", 0.4, caida=0.2, corte=500)
        for n in (b + 24, b + 30):
            t.nota(c * 4, n, 4.0, "sierra", 0.03, ataque=1.2, caida=4.0, sost=0.8, corte=700, vib=1.0)
        for k in range(4): t.plato(c * 4 + k + 0.5, 0.035, 0.015)
    for q, n in [(2.5, 81), (6.75, 80), (10.5, 84), (15, 78), (18.5, 81), (22.75, 87), (26.5, 80), (30, 75)]:
        t.nota(q, n, 0.8, "seno", 0.12, caida=0.35)
    return t.x

def fabrica():  # martillos
    t = Tema(60 / 126, 64)
    for c, b in enumerate([31, 31, 34, 33] * 4):
        for k in range(16):
            if k % 3 != 2: t.nota(c * 4 + k / 4, b + (12 if k % 6 == 3 else 0), 0.22, "cuad", 0.28, caida=0.07, corte=800)
        for k in range(4): t.bombo(c * 4 + k, 0.8)
        for k in (1, 3): t.caja(c * 4 + k, 0.4)
        for k in (0.75, 1.5, 2.75, 3.5): # chapas
            s = sum(onda("seno", f, 0.3) for f in (523, 811, 1307)) / 3
            t.pon(c * 4 + k, s * env(len(s), 0.001, 0.05), 0.2)
        if c >= 8:
            for q, d in [(0, 24), (1, 27), (2, 25), (3, 22)]: t.nota(c * 4 + q, b + d + 12, 0.9, "sierra", 0.12, caida=0.4, corte=2400, vib=1.0)
    return t.x

def pueblo():  # caja de música desafinada, viento y latidos
    t = Tema(60 / 96, 64)
    for c, b in enumerate([38, 38, 34, 33] * 4):
        t.bombo(c * 4, 0.7); t.bombo(c * 4 + 0.5, 0.45)
        for k in range(8):
            if k != 3: t.nota(c * 4 + k / 2, b + (0 if k % 4 else 12), 0.45, "tri", 0.34, caida=0.16, corte=600)
        t.nota(c * 4, b + 24, 4.0, "sierra", 0.05, ataque=0.8, caida=3.0, sost=0.7, corte=900, vib=1.5)
        t.nota(c * 4, b + 30, 4.0, "sierra", 0.035, ataque=1.0, caida=3.0, sost=0.7, corte=900, vib=2.0)
        if c >= 4:
            for k in (1, 3): t.caja(c * 4 + k, 0.3)
            for k in range(8): t.plato(c * 4 + k / 2, 0.06)
    for k, n in enumerate([86, 84, 81, 77, 80, 81, 74, 0, 86, 89, 84, 80, 81, 77, 73, 74] * 2):
        if n: t.nota(k * 2, n + (0.18 if k % 3 == 1 else 0), 1.6, "seno", 0.13, ataque=0.002, caida=0.4, vib=0.6)
    return t.x

def mar():  # marcha marinera
    t = Tema(60 / 152, 48)
    for c, b in enumerate([38, 38, 41, 36, 38, 38, 45, 45, 43, 41, 36, 38, 34, 36, 38, 38]):
        t.bombo(c * 3, 0.9); t.bombo(c * 3 + 1.5, 0.4)
        for k in (1, 2): t.caja(c * 3 + k, 0.32)
        for k in range(6): t.plato(c * 3 + k / 2, 0.08 if k % 2 else 0.12)
        t.nota(c * 3, b, 1.3, "sierra", 0.4, caida=0.5, corte=700)
        t.nota(c * 3 + 2, b + 7, 0.8, "sierra", 0.28, caida=0.3, corte=700)
        for k in (1, 2):
            for a in (24, 31): t.nota(c * 3 + k, b + a, 0.5, "cuad", 0.07, caida=0.12, corte=2200)
    linea = [(0, 62), (1, 65), (2, 69), (3, 74), (5, 72), (6, 69), (8, 65), (9, 64), (10, 67), (11, 72), (12, 74), (14, 72), (15, 69), (18, 76), (20, 73), (21, 69), (24, 70), (26, 74), (27, 72), (29, 69), (30, 67), (32, 64), (33, 65), (36, 62), (37, 65), (38, 70), (39, 72), (41, 67), (42, 74), (44, 69), (45, 62)]
    for q, n in linea:
        t.nota(q, n, 1.5, "sierra", 0.15, ataque=0.02, caida=0.6, sost=0.5, corte=2600, vib=1.4)
        t.nota(q, n + 12, 1.2, "cuad", 0.05, caida=0.4, corte=3000)
    return t.x

def selva():  # tambores
    t = Tema(60 / 132, 64)
    for c, b in enumerate([40, 40, 43, 41] * 4):
        for k, v in [(0, 1.0), (0.75, 0.6), (1.5, 0.8), (2.5, 0.9), (3.25, 0.6)]: t.bombo(c * 4 + k, v)
        for k, f in [(0.5, 170), (1.0, 220), (1.25, 220), (2.0, 170), (2.75, 260), (3.0, 220), (3.5, 170), (3.75, 200)]: # tambores altos
            s = desliza(0.16, f * 1.25, f)
            t.pon(c * 4 + k, s * env(len(s), 0.001, 0.06), 0.4)
        for k in range(8): t.plato(c * 4 + k / 2 + 0.25, 0.05, 0.02)
        t.nota(c * 4, b, 2.0, "sierra", 0.3, caida=0.8, corte=500)
        t.nota(c * 4 + 2.5, b + 3, 1.2, "sierra", 0.26, caida=0.5, corte=500)
        if c % 4 >= 2:
            for q, d in [(0, 36), (0.5, 39), (1, 43), (2, 41), (3, 38)]: t.nota(c * 4 + q, b + d, 0.7, "tri", 0.14, ataque=0.03, caida=0.35, vib=1.8)
    return t.x

def espacio():  # sintetizador que sube y baja, con un silbido de otro mundo
    t = Tema(60 / 112, 64)
    for c, b in enumerate([36, 36, 32, 34] * 4):
        for k in (0, 2): t.bombo(c * 4 + k, 0.8)
        for k in (1, 3): t.caja(c * 4 + k, 0.28)
        for k in range(16):
            t.nota(c * 4 + k / 4, b + 24 + [0, 3, 7, 10, 12, 10, 7, 3][k % 8], 0.24, "cuad", 0.09, caida=0.1, corte=900 + 90 * (k + 4 * (c % 4)))
        t.nota(c * 4, b, 4, "sierra", 0.26, ataque=0.05, caida=2.0, sost=0.6, corte=420)
        t.nota(c * 4, b + 31, 4, "sierra", 0.04, ataque=0.9, caida=3, sost=0.7, corte=1200, vib=1.0)
    for q, n, d in [(8, 79, 3), (11, 75, 1), (12, 74, 4), (24, 80, 3), (27, 79, 1), (28, 72, 4), (40, 84, 3), (43, 82, 1), (44, 79, 4), (56, 75, 2), (58, 74, 2), (60, 72, 4)]:
        t.nota(q, n, d, "seno", 0.2, ataque=0.12, caida=1.8, sost=0.7, vib=5.0)
    return t.x

def palacio():  # marcha del régimen
    t = Tema(60 / 126, 64)
    for c, b in enumerate([36, 36, 41, 43, 36, 36, 44, 43] * 2):
        for k in range(4): t.bombo(c * 4 + k, 1.0 if k % 2 == 0 else 0.6)
        for k in (0.5, 0.75, 1, 1.5, 2.5, 2.75, 3, 3.25, 3.5, 3.75): t.caja(c * 4 + k, 0.4 if k in (1, 3) else 0.17)
        for k in range(4): t.nota(c * 4 + k, b + (0 if k % 2 == 0 else 7), 0.8, "sierra", 0.36, caida=0.3, corte=700)
        for a in (24, 27, 31): t.nota(c * 4, b + a, 3.6, "sierra", 0.05, ataque=0.1, caida=2, sost=0.6, corte=1500)
    for q, n in [(0, 60), (1.5, 60), (2, 67), (4, 65), (5, 63), (6, 62), (8, 65), (9.5, 65), (10, 72), (12, 71), (14, 67), (16, 72), (17.5, 72), (18, 75), (20, 74), (21, 72), (22, 70), (24, 68), (26, 72), (28, 71), (30, 67)]:
        for v in (0, 32):
            t.nota(q + v, n, 1.4, "sierra", 0.17, ataque=0.03, caida=0.6, sost=0.5, corte=2200)
            t.nota(q + v, n - 12, 1.4, "cuad", 0.06, ataque=0.03, caida=0.6, corte=1500)
    return t.x

def final():  # el organito de la feria, pero furioso
    t = Tema(60 / 172, 72)
    for c, b in enumerate([38, 45, 38, 45, 43, 38, 45, 38] * 3):
        t.bombo(c * 3, 1.0); t.bombo(c * 3 + 1.5, 0.6)
        for k in (1, 2): t.caja(c * 3 + k, 0.4)
        for k in range(6): t.plato(c * 3 + k / 2, 0.13)
        t.nota(c * 3, b, 1.0, "sierra", 0.42, caida=0.35, corte=1000)
        t.nota(c * 3 + 1.5, b, 0.6, "sierra", 0.3, caida=0.25, corte=1000)
        for k in (1, 2):
            for a in (24, 27, 31): t.nota(c * 3 + k, b + a, 0.4, "cuad", 0.07, caida=0.1, corte=2600)
    frase = [74, 73, 74, 77, 76, 74, 73, 69, 73, 76, 74, 69, 74, 73, 74, 77, 81, 82, 81, 79, 77, 76, 74, 73]
    for k in range(72):
        n = frase[k % 24] + (12 if k >= 48 else 0)
        t.nota(k, n, 0.9, "cuad", 0.13, caida=0.25, corte=3800)
        if k % 2 == 0: t.nota(k + 0.5, n - 5, 0.4, "tri", 0.12, caida=0.12)
    return t.x

# --- Menú y mapas de la partida común: más livianas, para que se oigan los pasos y los tiros ---

def menu():  # presentación canchera
    t = Tema(60 / 108, 64)
    for c, b in enumerate([38, 38, 41, 36, 38, 38, 43, 45] * 2):
        for q, d in [(0, 0), (0.75, 0), (1.5, 12), (2.25, 10), (3, 7), (3.5, 5)]:
            t.nota(c * 4 + q, b + d, 0.45, "sierra", 0.32, caida=0.15, corte=700)
        for k in (0, 1.75, 2.5): t.bombo(c * 4 + k, 0.7)
        for k in (1, 3): t.caja(c * 4 + k, 0.32)
        for k in range(8): t.plato(c * 4 + k / 2, 0.09 if k % 2 else 0.05)
        for q in (0.5, 1.5, 3.25):
            for a in (24, 27, 31): t.nota(c * 4 + q, b + a, 0.25, "cuad", 0.045, caida=0.08, corte=2200)
    for v in (0, 32):
        for q, n in [(0, 74), (0.75, 77), (1.5, 74), (2.5, 72), (3, 69), (8, 72), (8.75, 74), (9.5, 77), (10.5, 79), (11, 77), (12, 76), (14, 72), (16, 74), (16.75, 77), (17.5, 81), (18.5, 79), (19, 77), (24, 79), (25, 77), (26, 74), (27, 72), (28, 73), (30, 69)]:
            t.nota(v + q, n + (12 if v and q >= 16 else 0), 0.9, "tri" if v else "cuad", 0.24 if v else 0.1, caida=0.35, corte=3000, vib=1.0)
    return t.x

def patio():  # cumbia de barrio
    t = Tema(60 / 96, 64)
    for c, b in enumerate([45, 45, 38, 40, 45, 41, 43, 40] * 2):
        for q, d in [(0, 0), (1.5, 7), (2, 12), (3, 7), (3.5, 4 if b in (40, 41, 43) else 3)]:
            t.nota(c * 4 + q, b + d - 12, 0.6, "tri", 0.3, caida=0.25)
        for k in (0, 2): t.bombo(c * 4 + k, 0.5)
        for k in range(4):
            t.plato(c * 4 + k, 0.1, 0.05); t.plato(c * 4 + k + 0.5, 0.05); t.plato(c * 4 + k + 0.75, 0.06)
            for a in (12, 16 if b in (40, 41, 43) else 15, 19): t.nota(c * 4 + k + 0.5, b + a, 0.3, "cuad", 0.045, caida=0.09, corte=2000)
    for v, o in ((0, 0), (32, 12)):
        for q, n in [(0, 69), (0.5, 72), (1, 76), (2, 74), (2.5, 72), (3, 74), (8, 74), (8.5, 77), (9, 74), (10, 72), (12, 71), (13, 68), (14, 71), (16, 72), (17, 76), (18, 81), (20, 77), (21, 76), (22, 72), (24, 74), (25, 71), (26, 67), (28, 68), (29, 71), (30, 76)]:
            t.nota(v + q, n + (o if q < 16 else 0), 0.8, "tri", 0.2, ataque=0.02, caida=0.35, vib=1.2)
    return t.x

def azoteas():  # sintetizadores de noche
    t = Tema(60 / 114, 64)
    for c, b in enumerate([33, 33, 29, 29, 36, 36, 31, 31] * 2):
        menor = b == 33
        for k in range(8): t.nota(c * 4 + k / 2, b + (12 if k % 2 else 0), 0.4, "sierra", 0.24, caida=0.13, corte=520)
        for k in range(16): t.nota(c * 4 + k / 4, b + 36 + [0, 7, 12, 15 if menor else 16][(k * 3 + c) % 4], 0.3, "cuad", 0.05, caida=0.12, corte=2200)
        for a in (24, 27 if menor else 28, 31): t.nota(c * 4, b + a, 4, "sierra", 0.05, ataque=0.4, caida=3, sost=0.7, corte=1100, vib=0.5)
        for k in (0, 2): t.bombo(c * 4 + k, 0.6)
        for k in (1, 3): t.caja(c * 4 + k, 0.24)
    for q, n, d in [(32, 76, 3), (35, 72, 1), (36, 74, 4), (40, 72, 3), (43, 69, 1), (44, 72, 4), (48, 79, 3), (51, 76, 1), (52, 72, 4), (56, 74, 2), (58, 71, 2), (60, 67, 4)]:
        t.nota(q, n, d, "tri", 0.2, ataque=0.05, caida=1.5, sost=0.5, vib=1.2)
    return t.x

def planta():  # burbujas y bajo ácido
    t = Tema(60 / 122, 64)
    bajo = [0, 0, 12, 0, 3, 0, 10, 0, 0, 7, 0, 12, 0, 6, 5, 3]
    for c in range(16):
        b = 34 + (3 if c % 8 in (4, 5) else 0)
        for k, d in enumerate(bajo): t.nota(c * 4 + k / 4, b + d, 0.22, "sierra", 0.28, caida=0.09, corte=350 + 170 * abs((c * 2 + k // 8) % 16 - 8))
        for k in range(4): t.bombo(c * 4 + k, 0.55)
        for k in range(4): t.plato(c * 4 + k + 0.5, 0.09)
        if c % 2:
            for q, n in [(0.5, 82), (1.25, 89), (2.75, 85), (3.5, 94)]: t.nota(c * 4 + q, n + (c % 3), 0.2, "seno", 0.1, caida=0.06)
        if c >= 8: t.nota(c * 4, b + 24, 4, "tri", 0.12, ataque=0.8, caida=3, sost=0.7, corte=1200, vib=2.0)
        if c % 4 == 3: t.nota(c * 4 + 2, b + 30, 2, "cuad", 0.05, ataque=0.2, caida=1, corte=1000)
    return t.x

def puerto():  # reggae pesado, entre contenedores
    t = Tema(60 / 78, 48)
    for c, b in enumerate([36, 36, 32, 34, 36, 36, 41, 31, 36, 36, 32, 34]):
        for q, d in [(0, 0), (0.75, 0), (1.5, 7), (2.5, 12), (3, 7), (3.5, 3 if b in (36, 41) else 4)]:
            t.nota(c * 4 + q, b + d, 0.6, "tri", 0.27, caida=0.35, corte=700)
        for k in range(4):
            for a in (24, 27 if b in (36, 41) else 28, 31):
                t.nota(c * 4 + k + 0.5, b + a, 0.22, "sierra", 0.06, caida=0.07, corte=2000)
                t.nota(c * 4 + k + 1.25, b + a, 0.2, "sierra", 0.02, caida=0.06, corte=1300) # eco
            t.plato(c * 4 + k, 0.06); t.plato(c * 4 + k + 0.66, 0.04)
        t.bombo(c * 4 + 2, 0.45); t.caja(c * 4 + 2, 0.3)
    for q, n, d in [(8, 72, 1), (9, 75, 1), (10, 72, 1.5), (14, 70, 1), (15, 67, 2), (24, 77, 1), (25, 75, 1), (26, 72, 2), (28, 71, 1), (29, 74, 2), (40, 79, 1), (41, 75, 1), (42, 72, 1.5), (45, 70, 1), (46, 67, 2)]:
        for e, v in ((0, 0.17), (0.75, 0.06), (1.5, 0.03)): t.nota(q + e, n, d, "cuad", v * 0.8, ataque=0.03, caida=0.5, corte=1700, vib=1.5)
    return t.x

def deposito():  # golpe seco y pocas notas
    t = Tema(60 / 88, 48)
    for c, b in enumerate([38, 38, 34, 36] * 3):
        for q, d in [(0, 0), (0.5, 0), (1.75, 3), (2.5, 0), (3.25, -2)]: t.nota(c * 4 + q, b + d - 12 + 12, 0.7, "tri", 0.28, caida=0.35)
        for k in (0, 0.5, 2.5): t.bombo(c * 4 + k, 0.42)
        for k in (1, 3): t.caja(c * 4 + k, 0.45)
        for k in range(8): t.plato(c * 4 + k / 2 + (0.08 if k % 2 else 0), 0.08)
        for q, n in [(0, 62), (1.5, 65), (2, 69), (3.5, 67)] if c % 2 == 0 else [(0.5, 65), (1.5, 62), (2.5, 60)]:
            t.nota(c * 4 + q, n, 0.9, "tri", 0.17, caida=0.4); t.nota(c * 4 + q, n + 12, 0.5, "seno", 0.06, caida=0.2)
        if c >= 4 and c % 4 == 3: t.nota(c * 4, 81, 3, "seno", 0.09, ataque=0.3, caida=2, sost=0.5, vib=3)
    return t.x

def cuartel_abierto():  # tambores de desfile
    t = Tema(60 / 112, 64)
    for c, b in enumerate([40, 40, 36, 38, 40, 40, 43, 35] * 2):
        for k in (0, 0.5, 0.75, 1, 2, 2.25, 2.5, 2.75, 3, 3.5): t.caja(c * 4 + k, 0.3 if k in (1, 3) else 0.13)
        for k in (0, 2): t.bombo(c * 4 + k, 0.75)
        for k in (0, 1.5, 2, 3): t.nota(c * 4 + k, b, 0.6, "sierra", 0.28, caida=0.22, corte=600)
        for a in (12, 19): t.nota(c * 4, b + a, 3.5, "sierra", 0.07, ataque=0.1, caida=1.5, sost=0.5, corte=900)
    for v in (16, 48):
        for q, n, d in [(0, 64, 1.5), (1.5, 64, 0.5), (2, 71, 2), (4, 69, 1), (5, 67, 1), (6, 66, 2), (8, 67, 1.5), (9.5, 69, 0.5), (10, 71, 2), (12, 66, 1), (13, 63, 1), (14, 64, 2)]:
            t.nota(v + q, n, d, "sierra", 0.16, ataque=0.04, caida=0.8, sost=0.5, corte=1700)
    return t.x

def salar():  # guitarra de desierto, para andar en auto
    t = Tema(60 / 138, 96)
    for c, b in enumerate([40, 40, 41, 40, 45, 45, 43, 41] * 3):
        for q, d in [(0, 0), (1, 7), (2, 0), (2.5, 7), (3, 12)]: t.nota(c * 4 + q, b + d - 0, 0.5, "tri", 0.4, caida=0.2, corte=900)
        for k in (0, 2, 2.5): t.bombo(c * 4 + k, 0.5)
        for k in (1, 3): t.caja(c * 4 + k, 0.22)
        for k in range(8): t.plato(c * 4 + k / 2, 0.07 if k % 2 == 0 else 0.04)
    fr = [(0, 64), (0.5, 65), (1, 68), (2, 69), (3, 68), (4, 65), (5, 64), (8, 65), (8.5, 68), (9, 69), (10, 72), (11, 71), (12, 68), (14, 64), (16, 69), (16.5, 71), (17, 72), (18, 76), (20, 74), (21, 72), (22, 69), (24, 71), (25, 67), (26, 71), (28, 69), (29, 65), (30, 68)]
    for v in (0, 64):
        for q, n in fr:
            for k in range(3): t.nota(v + q + k * 0.16, n - (12 if v == 0 else 0), 0.45, "sierra", 0.15 - 0.04 * k, caida=0.16, corte=2300, vib=0.8) # trémolo
    return t.x

def islas():  # tambores de metal
    t = Tema(60 / 104, 64)
    for c, b in enumerate([36, 41, 43, 36, 45, 41, 43, 43] * 2):
        menor = b == 45
        for q, d in [(0, 0), (1.5, 7), (2.5, 12), (3, 7)]: t.nota(c * 4 + q, b + d, 0.6, "tri", 0.42, caida=0.3)
        for k in (0, 1.5, 3): t.bombo(c * 4 + k, 0.35)
        for k in range(8): t.plato(c * 4 + k / 2, 0.08 if k in (1, 4, 7) else 0.04, 0.04)
        for q in (0.5, 1.5, 2.5, 3.5):
            for a in (24, 27 if menor else 28, 31): t.nota(c * 4 + q, b + a, 0.3, "tri", 0.07, caida=0.1)
    def metal(q, n, v):
        t.nota(q, n, 1.0, "seno", v, caida=0.25); t.nota(q, n + 12, 0.7, "seno", v * 0.5, caida=0.12); t.nota(q, n + 19, 0.4, "seno", v * 0.2, caida=0.06)
    for v in (0, 32):
        for q, n in [(0, 79), (0.5, 76), (1.5, 79), (2.5, 84), (4, 81), (5.5, 77), (6.5, 81), (8, 79), (8.5, 83), (9.5, 86), (11, 83), (12, 84), (14, 79), (16, 81), (16.5, 84), (17.5, 88), (18.5, 84), (20, 81), (21, 77), (22.5, 81), (24, 79), (25, 83), (26.5, 81), (28, 79), (29, 77), (30, 74)]:
            metal(v + q, n - (12 if v else 0), 0.2)
            if v: metal(v + q, n - 8, 0.08)
    return t.x

def obra():  # martillos y un riff de barrio, mientras se levanta el edificio
    t = Tema(60 / 126, 64)
    for c, b in enumerate([33, 33, 36, 36, 38, 38, 31, 31, 33, 33, 36, 36, 41, 40, 38, 36]):
        for k, d in [(0, 0), (0.75, 0), (1.5, 12), (2, 0), (2.5, 7), (3, 10), (3.5, 12)]:
            s = np.tanh(2.2 * onda("sierra", hz(b + d), 0.4 * t.p))
            t.pon(c * 4 + k, grave(s, 900) * env(len(s), 0.003, 0.13, 0.2), 0.34)
        for k in (0, 1.75, 2): t.bombo(c * 4 + k, 0.85)
        for k in (1, 3):
            t.caja(c * 4 + k, 0.4)
            t.nota(c * 4 + k, 93, 0.25, "cuad", 0.05, caida=0.05, corte=7000)  # fierro contra fierro
        for k in range(8): t.plato(c * 4 + k / 2, 0.05 if k % 2 else 0.09)
        if c % 4 == 3:
            for k in range(6): t.nota(c * 4 + 3 + k / 6, 88 + k, 0.12, "cuad", 0.05, caida=0.04, corte=6000)
        if c >= 4:
            for q, n in [(0, 12), (0.75, 15), (1.5, 17), (2.5, 15), (3, 12)] if c % 2 == 0 else [(0.5, 19), (1.5, 17), (2, 15), (3, 10)]:
                t.nota(c * 4 + q, b + 24 + n - 12, 0.6, "cuad", 0.1, caida=0.2, corte=2600, vib=0.8)
    return t.x

def circuito():  # sintetizadores a fondo, para ir a doscientos
    t = Tema(60 / 172, 96)
    for c, b in enumerate([33, 33, 41, 41, 36, 36, 43, 43, 33, 33, 41, 41, 38, 38, 40, 40, 41, 41, 43, 43, 45, 45, 40, 40]):
        for k in range(8):
            t.nota(c * 4 + k / 2, b + (12 if k % 2 else 0), 0.4, "sierra", 0.32, caida=0.12, corte=800)
        for k in range(4): t.bombo(c * 4 + k, 0.8)
        for k in (1, 3): t.caja(c * 4 + k, 0.36)
        for k in range(8): t.plato(c * 4 + k / 2, 0.12 if k % 2 else 0.05)
        for n in (b + 24, b + 28 if b in (41, 36, 43) else b + 27, b + 31):
            t.nota(c * 4, n, 3.8, "sierra", 0.05, ataque=0.06, caida=2.0, sost=0.5, corte=2200)
        for k in range(16):
            n = b + 36 + [0, 7, 12, 7, 3 if b in (33, 38, 40, 45) else 4, 7, 12, 15][k % 8]
            t.nota(c * 4 + k / 4, n, 0.22, "cuad", 0.045, caida=0.07, corte=4200)
    for k, n in enumerate([69, 72, 76, 74, 72, 77, 76, 72, 67, 71, 74, 76, 69, 72, 81, 79, 77, 76, 79, 83, 84, 83, 80, 76]):
        t.nota(k * 4 + (0 if k % 3 else 0.5), n, 3.2, "sierra", 0.12, ataque=0.02, caida=1.2, sost=0.5, corte=3600, vib=1.8)
    return t.x

def ciudad():  # funk de avenida: bajo que salta, guitarrita cortada y bronces
    t = Tema(60 / 112, 80)
    for c, b in enumerate([28, 28, 33, 33, 28, 28, 31, 33, 36, 38, 28, 28, 33, 35, 28, 28, 36, 36, 38, 38]):
        for q, n, d in [(0, 0, 0.5), (0.75, 12, 0.2), (1.5, 10, 0.3), (2, 0, 0.3), (2.75, 7, 0.2), (3.25, 10, 0.2), (3.5, 12, 0.3)]:
            t.nota(c * 4 + q, b + n, d, "sierra", 0.34, caida=0.16, corte=700)
        for q in (0, 1.75, 2.5): t.bombo(c * 4 + q, 0.8)
        for q in (1, 3): t.caja(c * 4 + q, 0.4)
        for k in range(16): t.plato(c * 4 + k / 4, 0.1 if k % 4 == 2 else 0.04)
        for q in (0.5, 1.25, 2.25, 3.0, 3.75):
            for n in (b + 24, b + 28 if b in (33, 31, 36, 38) else b + 27, b + 34):
                t.nota(c * 4 + q, n, 0.12, "cuad", 0.06, caida=0.05, corte=3000)
    for c, frase in enumerate([[(0, 64), (0.5, 67), (1.5, 71), (2.5, 69)], [(0, 69), (1, 72), (1.5, 71), (2.5, 67)], [(0.5, 64), (1, 67), (2, 74), (3, 71)], [(0, 71), (0.75, 69), (1.5, 67), (2.5, 64)], [(0, 72), (1, 76), (2, 74), (3, 78)]] * 2):
        for q, n in frase:
            for a, v in ((0, 0.11), (-5, 0.05)):
                t.nota(c * 8 + 4 + q, n + a, 0.45, "sierra", v, ataque=0.02, caida=0.35, corte=2800, vib=1.0)
    return t.x

def granja():  # polquita de campo: bajo saltarín, banjo y silbido
    t = Tema(60 / 126, 64)
    for c, b in enumerate([43, 43, 48, 43, 43, 45, 50, 50, 43, 43, 48, 48, 43, 50, 43, 43]):
        for q, n in [(0, 0), (1, 7), (2, 0), (3, 7)]:
            t.nota(c * 4 + q, b - 12 + n, 0.5, "tri", 0.5, caida=0.18, corte=900)
        for q in (1, 3): t.caja(c * 4 + q, 0.2)
        for q in (0, 2): t.bombo(c * 4 + q, 0.5)
        tercera = 3 if b == 45 else 4
        for k in range(16):
            t.nota(c * 4 + k / 4, b + 12 + [0, 7, 12, tercera, 7, 12, 12 + tercera, 7][k % 8], 0.2, "cuad", 0.075, caida=0.06, corte=3800)
    for c, frase in enumerate([[(0, 74), (0.5, 76), (1, 79), (2, 76), (3, 74)], [(0, 72), (1, 76), (2, 79), (3, 71)], [(0, 74), (1, 79), (1.5, 81), (2, 83), (3, 79)], [(0, 78), (1, 81), (2, 79)]] * 2):
        for q, n in frase:
            t.nota(c * 8 + q, n, 0.8, "seno", 0.2, ataque=0.03, caida=0.5, corte=5000, vib=1.5)
    return t.x

def puente():  # goteo, alarma lejana y bajo pesado
    t = Tema(60 / 132, 64)
    for c, b in enumerate([29, 29, 30, 29, 29, 29, 32, 30, 29, 29, 30, 29, 34, 32, 30, 28]):
        for k in range(8):
            if k not in (3, 6):
                t.nota(c * 4 + k / 2, b + (12 if k in (2, 7) else 0), 0.4, "sierra", 0.34, caida=0.14, corte=620)
        for q in (0, 1.5, 2.5): t.bombo(c * 4 + q, 0.85)
        for q in (1, 3): t.caja(c * 4 + q, 0.36)
        for k in range(8): t.plato(c * 4 + k / 2, 0.07 if k % 2 else 0.03)
        for q, n in [(0.75, 24), (1.75, 31), (3.25, 30)]:
            t.nota(c * 4 + q, b + 24 + n, 0.3, "seno", 0.09, caida=0.09, corte=6000)
        if c % 4 >= 2:
            for q, n in [(0, 31), (1, 30), (2, 27), (3, 24)]:
                t.nota(c * 4 + q, b + n, 0.9, "cuad", 0.08, ataque=0.02, caida=0.5, corte=1900, vib=1.2)
    return t.x

def _tema(bpm, bajos, patron, frases, voz, arpegio, bombos, cajas_):  # base común de los mapas chicos
    t = Tema(60 / bpm, len(bajos) * 4)
    for c, b in enumerate(bajos):
        for q, n in patron: t.nota(c * 4 + q, b + n, 0.4, "tri", 0.45, caida=0.18, corte=800)
        for q in bombos: t.bombo(c * 4 + q, 0.6)
        for q in cajas_: t.caja(c * 4 + q, 0.26)
        for k in range(8):
            t.plato(c * 4 + k / 2, 0.05 if k % 2 else 0.025)
            t.nota(c * 4 + k / 2, b + 24 + arpegio[k], 0.3, "cuad", 0.06, caida=0.09, corte=2800)
        for q, n in frases[c % len(frases)] if c >= 4 else []:
            t.nota(c * 4 + q, b + 24 + n, 0.7, voz, 0.13, ataque=0.02, caida=0.4, corte=3600, vib=1.0)
    return t.x

def oficinas(): return _tema(118, [36, 41, 34, 39] * 4, [(0, 0), (1.5, 12), (2.5, 7), (3.5, 10)], [[(0, 15), (1.5, 14), (2.5, 10)], [(0.5, 12), (2, 7)], [(0, 14), (1, 17), (3, 15)], []], "seno", [0, 7, 10, 14, 10, 7, 14, 10], (0, 2.5), (1, 3))
def refineria(): return _tema(140, [31, 31, 34, 30] * 4, [(k / 2, 0 if k % 3 else 12) for k in range(8)], [[(0, 12), (0.75, 15), (1.5, 18)], [], [(0, 17), (2, 13)], [(1, 12), (3, 6)]], "sierra", [0, 12, 3, 12, 6, 12, 3, 12], (0, 0.75, 2, 2.75), (1, 3))
def andamios(): return _tema(108, [38, 38, 43, 45] * 4, [(0, 0), (0.75, 0), (2, 7), (3, 12)], [[(0, 12), (1, 16), (2, 19)], [(0, 21), (1.5, 19)], [(0, 16), (2, 12)], [(0.5, 14), (1.5, 11), (3, 7)]], "tri", [0, 4, 7, 12, 7, 4, 16, 12], (0, 0.75, 2), (1, 1.75, 3))
def molino(): return _tema(96, [40, 45, 47, 40] * 4, [(0, 0), (1, 7), (2, 12)], [[(0, 19), (1, 15), (2, 12)], [(0, 15), (2, 19)], [(0, 16), (1.5, 14), (3, 11)], [(0, 12)]], "seno", [0, 7, 12, 7, 15, 12, 7, 12], (0, 2), (3,))

def ruido(seg, caida, corte, ataque=0.002):
    return grave(azar.uniform(-1, 1, int(seg * R)), corte) * env(int(seg * R), ataque, caida)

def desliza(seg, f0, f1, tipo="seno"):
    f = np.linspace(f0, f1, int(seg * R))
    fase = np.cumsum(f) / R
    return np.sin(2 * np.pi * fase) if tipo == "seno" else 2 * (fase % 1) - 1

def main():
    guardar("musica_feria", feria(), 0.8)
    guardar("musica_calle", calle(), 0.75)
    guardar("musica_pelea", pelea(), 0.85)
    guardar("musica_jefe", jefe(), 0.88)
    guardar("musica_ruta", ruta(), 0.85)
    guardar("musica_sigilo", sigilo(), 0.7)
    guardar("musica_fabrica", fabrica(), 0.82)
    guardar("musica_pueblo", pueblo(), 0.78)
    guardar("musica_mar", mar(), 0.8)
    guardar("musica_selva", selva(), 0.85)
    guardar("musica_espacio", espacio(), 0.8)
    guardar("musica_palacio", palacio(), 0.82)
    guardar("musica_final", final(), 0.85)
    guardar("musica_menu", menu(), 0.8)
    guardar("musica_patio", patio(), 0.8)
    guardar("musica_azoteas", azoteas(), 0.8)
    guardar("musica_planta", planta(), 0.75)
    guardar("musica_puerto", puerto(), 0.8)
    guardar("musica_deposito", deposito(), 0.8)
    guardar("musica_base", cuartel_abierto(), 0.8)
    guardar("musica_salar", salar(), 0.8)
    guardar("musica_obra", obra(), 0.8)
    guardar("musica_circuito", circuito(), 0.8)
    guardar("musica_islas", islas(), 0.8)
    guardar("musica_ciudad", ciudad(), 0.8)
    guardar("musica_granja", granja(), 0.8)
    guardar("musica_puente", puente(), 0.8)
    guardar("musica_oficinas", oficinas(), 0.78)
    guardar("musica_refineria", refineria(), 0.78)
    guardar("musica_andamios", andamios(), 0.78)
    guardar("musica_molino", molino(), 0.78)
    n = int(1.2 * R); t = np.arange(n) / R
    guardar("muu", grave(np.tanh(2 * desliza(1.2, 150, 118, "sierra") * (1 + 0.15 * np.sin(2 * np.pi * 6 * t))), 620) * env(n, 0.12, 0.9, 0.35), 0.7)
    n = int(0.42 * R); t = np.arange(n) / R
    guardar("oinc", grave((ruido(0.42, 0.4, 1800, 0.02) * 1.5 + desliza(0.42, 190, 330, "sierra") * 0.7) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 34 * t))), 2200) * env(n, 0.02, 0.2, 0.3) * np.where((t > 0.17) & (t < 0.22), 0.1, 1.0), 0.6)
    n = int(0.6 * R); t = np.arange(n) / R
    guardar("gravedad", (np.sin(2 * np.pi * (60 * t + 260 * t * np.exp(-5 * t))) + desliza(0.6, 900, 70) * 0.5 * env(n, 0.002, 0.12)) * env(n, 0.004, 0.22), 0.8)
    n = int(0.55 * R)
    guardar("confeti", ruido(0.55, 0.05, 1800) * 1.4 + desliza(0.55, 240, 60) * env(n, 0.001, 0.09) + desliza(0.55, 500, 1500, "cuad") * env(n, 0.05, 0.12) * 0.22, 0.8)
    n = int(0.7 * R); t = np.arange(n) / R
    guardar("chillido", (np.tanh(3 * desliza(0.7, 620, 1150, "sierra") * (1 + 0.8 * np.sin(2 * np.pi * 44 * t))) * 0.6 + ruido(0.7, 0.25, 5000) * 0.6) * env(n, 0.03, 0.25, 0.1), 0.6)
    n = int(0.9 * R); t = np.arange(n) / R
    guardar("quejido", grave(np.tanh(2.5 * desliza(0.9, 128, 84, "sierra") * (1 + 0.35 * np.sin(2 * np.pi * 13 * t))), 750) * env(n, 0.18, 0.5, 0.2), 0.6)
    guardar("propulsor", ruido(0.24, 0.12, 2200, 0.02) + desliza(0.24, 150, 90, "sierra") * env(int(0.24 * R), 0.02, 0.12) * 0.3, 0.45)
    guardar("laser", (desliza(0.16, 1900, 700, "sierra") * 0.5 + desliza(0.16, 950, 500) * 0.6) * env(int(0.16 * R), 0.002, 0.06), 0.42)
    guardar("ballesta", ruido(0.2, 0.02, 3500) + desliza(0.2, 260, 90) * env(int(0.2 * R), 0.001, 0.05), 0.5)
    guardar("alarma", desliza(0.55, 520, 880, "sierra") * env(int(0.55 * R), 0.02, 0.6, 0.6), 0.4)
    n = int(1.1 * R); t = np.arange(n) / R
    guardar("rugido", grave(np.tanh(4 * desliza(1.1, 105, 58, "sierra") * (1 + 0.6 * np.sin(2 * np.pi * 27 * t))), 1100) * env(n, 0.08, 0.6, 0.2) + ruido(1.1, 0.4, 900, 0.05) * 1.4, 0.95)
    n = int(0.34 * R)
    guardar("aviso", (onda("cuad", 740, 0.34) * 0.5 + onda("cuad", 988, 0.34) * 0.4) * env(n, 0.004, 0.09), 0.5)
    guardar("gancho", desliza(0.32, 300, 1500) * env(int(0.32 * R), 0.004, 0.12) * 0.6 + ruido(0.32, 0.03, 6000), 0.6)
    n = int(0.17 * R); t = np.arange(n) / R
    guardar("motosierra", grave(np.tanh(3 * (2 * ((95 * t) % 1) - 1)) + 0.6 * (2 * ((191 * t) % 1) - 1) + azar.uniform(-0.5, 0.5, n), 3800) * env(n, 0.012, 0.3, 0.7), 0.55)
    x = np.zeros(int(2.4 * R))
    for k, (c, m, d) in enumerate([(0, 67, 0.16), (0.16, 67, 0.16), (0.32, 67, 0.16), (0.48, 72, 0.5), (0.98, 70, 0.3), (1.28, 72, 1.1)]):
        for a, v in ((0, 0.5), (4, 0.3), (7, 0.3), (-12, 0.4)):
            s = grave(onda("sierra", hz(m + a), d, 0.4), 2600) * env(int(d * R), 0.01, 0.5, 0.4)
            i = int(c * R); x[i:i + len(s)] += s[:len(x) - i] * v
    guardar("triunfo", x, 0.8)

main()
