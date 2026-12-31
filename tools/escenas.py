#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Los dibujos salen de la ROM; lo demas, del cartucho en marcha y jugado con el teclado
por el piloto de partida.py: la primera vuelta entera, hasta ganar, y la segunda hasta una calavera. No se fuerza ninguna escena; solo
los sonidos sueltos, que se tocan llamando a su rutina.   Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import ctypes as ct  # noqa: E402
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
MED = {}
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))




def metas(p):
    """Ogereth, este donde este; y, mientras esta tapiado, la columna que despierta la emboscada."""
    f = p.ficha(229)
    return [(f[0] | f[1] << 8, f[2]), (2, 5)]


def rgb(i):
    return tuple(vdp.PALETA[i])


def casilla(n):
    """Los cuatro caracteres seguidos de una casilla del mapa, 16x16."""
    im = Image.new("RGB", (16, 16))
    for k in range(4):
        for y in range(8):
            p, c = ROM[0x3000 + (n + k) * 8 + y], ROM[0x3800 + (n + k) * 8 + y]
            for x in range(8):
                v = c >> 4 if p >> (7 - x) & 1 else c & 15
                im.putpixel((k % 2 * 8 + x, k // 2 * 8 + y), rgb(v or 1))
    return im


def pinta_sprite(w, n, x0, y0, col, e):
    for y in range(16):
        for x in range(16):
            if ROM[0x2000 + 32 * n + y + 16 * (x // 8)] >> (7 - x % 8) & 1:
                w.paste(rgb(col), (x0 + e * x, y0 + e * y, x0 + e * x + e, y0 + e * y + e))


def dibujos():
    for nombre, filas in (("personajes", [list(range(0x30, 0x40, 4)) + list(range(0x40, 0x60, 4)), list(range(0x60, 0x80, 4)), list(range(0xC0, 0xE0, 4)), list(range(0xE0, 0x100, 4))]),
                          ("terreno", [list(range(0x80, 0x98, 4)) + [0xA4, 0xA8, 0xBC], [0, 4, 8, 0x0C, 0x10, 0x14]])):
        w = Image.new("RGB", (max(map(len, filas)) * 56 + 8, len(filas) * 56 + 8), (0, 0, 0))
        for j, f in enumerate(filas):
            for i, n in enumerate(f):
                w.paste(casilla(n).resize((48, 48), Image.NEAREST), (8 + 56 * i, 8 + 56 * j))
        if nombre == "terreno":            # la loma y el arbol, montados
            for i, n in enumerate((0x9C, 0x98, 0xA0)):
                w.paste(casilla(n).resize((48, 48), Image.NEAREST), (8 + 56 * (6 + i), 64))
        w.save(os.path.join(CAR, nombre + ".png"))
    w = Image.new("RGB", (96, 96))
    for n, x, y in ((0xAC, 0, 0), (0xB0, 1, 0), (0xB4, 0, 1), (0xB8, 1, 1)):
        w.paste(casilla(n).resize((48, 48), Image.NEAREST), (48 * x, 48 * y))
    w.save(os.path.join(CAR, "arbol.png"))
    w = Image.new("RGB", (12 * 40 + 8, 3 * 40 + 72), (0, 0, 0))
    for k in range(24):
        x, y = next((8 + g[1] + 32 * (k - g[0]), 8 + 40 * g[2]) for g in ((22, 368, 0), (19, 256, 0), (15, 328, 1), (11, 184, 1), (7, 328, 2), (4, 216, 2), (2, 80, 0), (0, 0, 0)) if k >= g[0])
        pinta_sprite(w, k, x, y, {1: 15}.get(ROM[0x25D + k], ROM[0x25D + k]), 2)
    for k in range(8):                     # los dos reyes en grande: tres sprites por dibujo, uno de cada color
        for c in range(3):
            pinta_sprite(w, 24 + k + 8 * c, 8 + k * 60, 132, ROM[(0x6CD if k < 4 else 0x7A4) + c], 3)
    w.save(os.path.join(CAR, "sprites.png"))


def mapa(m, nombre="mapa"):
    """Las 600 columnas, en seis tiras de cien, con cada uno donde empieza."""
    w = Image.new("RGB", (1600, 6 * 176 - 16), (90, 90, 90))
    cs = {}

    def pon(x, y, n):
        cs.setdefault(n, casilla(n))
        w.paste(cs[n], (x % 100 * 16, x // 100 * 176 + y * 16))
    for y in range(10):
        for x in range(600):
            pon(x, y, m.mem[J.MAPA + 600 * y + x])
    for n in range(230):
        f = [m.mem[J.FICHAS + 8 * n + k] for k in range(8)]
        if f[5]:
            pon(f[0] | f[1] << 8, f[2], (0x30 + 16 * f[3]) if n < 50 else 0xC0 + 8 * f[3])
    w.save(os.path.join(CAR, nombre + ".png"), optimize=True)
    w.resize((800, w.height // 2), Image.BOX).save(os.path.join(CAR, nombre + "_peq.png"), optimize=True)


def portada():
    m = Maquina()
    m.hasta(0x8058, tope=4000)
    m.cuadros(5)
    png(m, "portada")
    m.hasta(0x80A9, tope=6000)             # nadie pulsa: la demostracion
    m.hasta(0x80A9, tope=6000)
    c = Cinta(m, 4)
    for _ in range(60 * 12):
        m.cuadros(1)
        c()
    gif(c.t, "demostracion", escala=2)


def tropas():
    """Con las cuatro ordenes del boton: todos a la izquierda, y luego los caballeros solos a romper la carcel y los presos fuera."""
    p = J.Partida()
    p.empieza()
    m, c = p.m, Cinta(p.m, 5)
    mapa(m)
    p.turno()
    for k in ["izquierda"] * 5 + ["abajo"] * 3 + ["izquierda"] * 5:
        p.turno(k, ve=c)
    for t in (1, 2, 3):
        p.turno("espacio", ve=c)
        for k in ["izquierda"] * (6 if t == 1 else 4):
            p.turno(k, ve=c)
    gif(c.t, "a_quien_se_manda", escala=2)
    # la carcel: el rey se adelanta para que se vea, y los caballeros van detras por las filas de abajo
    p.manda(1)
    while p.rey()[0] > 508 and p.turnos < 600:
        p.paso([(508, 4), (508, 3), (508, 5)])
    p.manda(3)
    rejas = lambda: sum(m.mem[J.MAPA + 600 * y + x] == 0xA8 for y in range(6, 10) for x in range(500, 510))      # noqa: E731
    cab = lambda: [(p.ficha(n)[0] | p.ficha(n)[1] << 8, p.ficha(n)[2]) for n in range(40, 50) if p.ficha(n)[5]]      # noqa: E731
    antes, fase, desde, c = rejas(), 0, 0, Cinta(m, 5)
    for _ in range(330):
        q = cab()
        if not q or p.ficha(0)[5] == 0:
            break
        if fase == 0 and max(z[0] for z in q) < 522:
            fase, desde = 1, p.turnos
        if fase == 1 and p.turnos > desde + 9:
            fase = 2
        k = "abajo" if fase == 1 else "izquierda"
        if fase != 1 and p.turnos % 7 == 0:
            k = ("arriba", "abajo")[p.turnos // 7 % 2]
        p.turno(k, ve=c)
        c.t = c.t[-260:]
        if rejas() <= antes - 5:
            break
    print("rejas", antes, rejas(), q, p.turnos, p.rey(), m.mem[0xDEA8])
    p.manda(0)
    for k in ["derecha"] * 18:
        p.turno(k, ve=c)
    presos = [(p.ficha(n)[0] | p.ficha(n)[1] << 8, p.ficha(n)[2]) for n in range(15, 20) if p.ficha(n)[5]]
    print("presos", presos)
    gif(c.t, "la_carcel", escala=2)


def juega():
    p = J.Partida()
    p.empieza()
    m, c = p.m, Cinta(p.m, 6)
    p.manda(1)
    hitos, pierde, peleaba = {}, None, False
    while p.turnos < 4000:
        x = p.rey()[0]
        r = p.paso(metas(p), c)
        if r == "gana":
            hitos["gana"] = m.cuadro
            break
        if r == "atras":
            c.t = [q for q in c.t if q[0] < m.cuadro]
            for k in [k for k, v in hitos.items() if v >= m.cuadro]:
                del hitos[k]
        f = p.ficha(0)
        if f[5] == 0 and pierde is None:
            pierde = m.guarda()
        if 2 <= f[5] <= 10 and not peleaba and r != "atras":
            hitos["pelea_%d_%d" % (p.rey()[0], m.cuadro)] = m.cuadro
        peleaba = 2 <= f[5] <= 10
        for q in (499, 399, 299, 199, 99, 70, 2):
            if x > q >= p.rey()[0] and r != "atras":
                hitos["columna_%d" % q] = m.cuadro
    MED["partida"] = {"turnos": p.turnos, "reintentos": p.reintentos, "segundos": round(m.cuadro / 60), "fuerza": p.ficha(0)[4], "victorias": p.ficha(0)[6], "enemigos": m.mem[0xDEA9], "hitos": hitos}
    print(MED["partida"], flush=True)
    corta = lambda a, b: [q for q in c.t if a <= q[0] <= b]                      # noqa: E731
    h = hitos
    pe = sorted(v for k, v in h.items() if k.startswith("pelea"))
    gif(corta(pe[0] - 90, pe[0] + 200), "un_combate", escala=2)
    gif(corta(h["columna_499"] - 240, h["columna_499"] + 180), "la_barrera", escala=2)
    gif(corta(h["columna_70"] - 180, h["columna_70"] + 900), "el_castillo", escala=2)
    gif(corta(h["columna_2"] - 240, h["columna_2"] + 780), "la_emboscada", escala=2)
    d = Cinta(m, 5)
    m.pulsa()
    while m.z.pc != 0x8080 and m.hasta(0x8080, tope=1) is None:
        d()
    gif(d.t, "gana", escala=2, pausa=1500)
    m.hasta(J.TURNO, tope=6000)
    MED["segunda"] = {"vuelta": m.mem[0xDEAB], "calaveras": sum(m.mem[J.MAPA + i] == 0 for i in range(6000)), "enemigo": p.ficha(50)[4]}
    mapa(m, "mapa_2")
    e = m.guarda()
    # el rey, a la calavera mas cercana
    mejor = None
    for i in range(6000):
        if m.mem[J.MAPA + i] == 0:
            a, b = i % 600, i // 600
            k = min(((p.camino((a + u, b + v)) or [0] * 999, (u, v)) for u, v in J.MANDO if 0 <= b + v < 10 and 0 <= a + u < 600), key=lambda z: len(z[0]))
            if mejor is None or len(k[0]) < len(mejor[0]):
                mejor = k[0], (a, b)
    print("calavera", mejor[1], len(mejor[0]))
    p.manda(1)
    d = Cinta(m, 5)
    a, b = mejor[1]
    for _ in range(300):
        x, y = p.rey()
        if abs(x - a) + abs(y - b) == 1:
            p.turno(J.MANDO[a - x, b - y], ve=d)
            m.pulsa()
            break
        ms = sorted(((a - u, b - v) for u, v in J.MANDO), key=lambda z: len(p.camino(z) or [0] * 999) if 0 <= z[1] < 10 and 0 <= z[0] < 600 else 9999)
        p.paso(ms[:1], d)
    while m.hasta(0x874D, tope=1) is None and len(d.t) < 400:
        d()
    ult = d.t[-1][0]
    gif([q for q in d.t if q[0] > ult - 420], "la_calavera", escala=2)
    m.recupera(pierde)
    d = Cinta(m, 5)
    while m.hasta(0x804A, tope=1) is None:
        d()
    gif(d.t, "pierde", escala=2)
    m.recupera(e)


RUIDOS = {"abrir": 0x8FBD, "pelear": 0x8FC8, "caer": 0x8FD3, "sin_uso_1": 0x8FDC, "sin_uso_2": 0x8FEB}
PIEZAS = {"titulo": (0x9230, 13, 2), "salida": (0x87A7, 13, 2), "partida": (0x912E, 13, 1), "ganar": (0x9292, 18, 2), "perder": (0x9334, 18, 2)}


def sonidos():
    """La musica, con la rutina que la pone y la interrupcion que la toca; los ruidos, con la suya, y callados a las 13 interrupciones, que es
    lo que tarda como mucho la nota siguiente de la musica en taparlos."""
    m = Maquina()
    m.hasta(0x8058, tope=4000)
    m.cuadros(5)
    m.mem[0xD775] = 0
    e = m.guarda()

    def pon(b):
        for k, x in enumerate(b):
            m.mem[0xE010 + k] = x
        for r in (8, 9, 10):
            m.psg[r] = 0
        m.z.pc = 0xE010
    for n, (a, t, c) in PIEZAS.items():
        m.recupera(e)
        pon([0x21, a & 255, a >> 8, 6, t, 14, c, 0xCD, 0x9C, 0x90, 0x76, 0x18, 0xFD])
        notas = next(i for i in range(200) if ROM[a - 0x8000 + 4 * i:a - 0x7FFE + 4 * i] == b"\xff\xff")
        graba(m, n, lambda: m.cuadros((notas + 1) * t + 10))
    for n, a in RUIDOS.items():
        m.recupera(e)
        m.mem[0xDEAF] = 0
        pon([0x21, a & 255, a >> 8, 0xCD, 0xA1, 0x8F, 6, 60 if "uso" in n else 13, 0x76, 0x10, 0xFD, 0x3E, 7, 0x1E, 0xBF, 0xCD, 0x93, 0, 0x76, 0x18, 0xFD])
        graba(m, "ruido_" + n, lambda: m.cuadros(75 if "uso" in n else 25))


if __name__ == "__main__":
    for d in (CAR, SON):
        os.makedirs(d, exist_ok=True)
    que = sys.argv[3:] or ["dibujos", "portada", "tropas", "juega", "sonidos"]
    if os.path.exists("work/medidas.json"):
        MED.update(json.load(open("work/medidas.json", encoding="utf-8")))
    for q in que:
        globals()[q]()
    json.dump(MED, open("work/medidas.json", "w", encoding="utf-8"), indent=1)
