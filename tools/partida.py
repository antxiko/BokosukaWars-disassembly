#!/usr/bin/env python3
"""Un piloto escrito con las reglas leidas en el codigo. Manda solo al rey, busca el camino por el mapa que el juego tiene en la memoria
(BFS: vacio, arboles y barreras se pisan; ladrillo, rejas, plantas, calaveras y los suyos, no; un enemigo cuesta como un rodeo largo) y, si el rey
pierde un combate, vuelve al turno de antes y espera un cuadro mas para que el azar sea otro. No escribe nada en la memoria."""
import heapq
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import Maquina  # noqa: E402

TURNO, MAPA, FICHAS = 0x80A9, 0xC002, 0xD778
MANDO = {(-1, 0): "izquierda", (1, 0): "derecha", (0, -1): "arriba", (0, 1): "abajo"}


class Partida:
    def __init__(self, m=None):
        self.m = m or Maquina()
        self.turnos = self.reintentos = 0
        self.antes = []

    def empieza(self):
        m = self.m
        m.hasta(0x8058, tope=4000)
        m.cuadros(30)
        m.pulsa("espacio")
        m.hasta(0x807A, tope=4000)
        m.pulsa()
        m.hasta(TURNO, tope=4000)

    def ficha(self, n):
        return [self.m.mem[FICHAS + 8 * n + k] for k in range(8)]

    def rey(self):
        f = self.ficha(0)
        return f[0] | f[1] << 8, f[2]

    def turno(self, *teclas, ve=None):
        """Un turno entero con esas teclas."""
        self.m.pulsa(*teclas)
        self.turnos += 1
        self.m.cuadros(1)
        if ve:
            ve()
        for _ in range(3000):
            if self.m.hasta(TURNO, 0x804A, 0x85FB, 0x874D, tope=1) is not None:
                break
            if ve:
                ve()
        return self.m.z.pc

    def manda(self, tropa):
        while self.m.mem[0xDEAA] != tropa:
            self.turno("espacio")
        self.m.pulsa()

    def camino(self, meta):
        mem, x0 = self.m.mem, self.rey()
        d, de, q = {x0: 0}, {}, [(0, x0)]
        while q:
            c, p = heapq.heappop(q)
            if p == meta:
                r = []
                while p != x0:
                    r.append(p)
                    p = de[p]
                return r[::-1]
            if c > d[p]:
                continue
            for dx, dy in MANDO:
                n = p[0] + dx, p[1] + dy
                if not (0 <= n[0] < 600 and 0 <= n[1] < 10):
                    continue
                t = mem[MAPA + n[1] * 600 + n[0]]
                if t in (0x20,) or 0xAC <= t < 0xC0:
                    k = 1
                elif t >= 0xC0:
                    k = 25
                else:
                    continue
                if c + k < d.get(n, 1 << 30):
                    d[n], de[n] = c + k, p
                    heapq.heappush(q, (c + k, n))
        return None

    def paso(self, metas, ve=None):
        """Un turno del rey hacia la primera de las metas a la que haya camino. Devuelve "gana", "atras" (ha perdido y se repite) o None."""
        m, f = self.m, self.ficha(0)
        if f[5] == 0:
            self.reintentos += 1
            m.recupera(self.antes[-1])
            m.pulsa()
            m.cuadros(1 + self.reintentos % 97)
            m.hasta(TURNO, tope=4000)
            return "atras"
        if self.ficha(229)[5] == 0:
            return "gana"
        r = next((c for c in map(self.camino, metas) if c), None) if f[5] == 1 else None
        if not r:
            self.turno(ve=ve)
            return None
        x, y = self.rey()
        self.antes = (self.antes + [m.guarda()])[-3:]
        self.turno(MANDO[r[0][0] - x, r[0][1] - y], ve=ve)
        return None
