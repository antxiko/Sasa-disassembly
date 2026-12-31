#!/usr/bin/env python3
"""Jugar, solo con las teclas.

    p = Partida(modo="1")   elige en el menu y se queda en la primera vuelta de la escena
    p.escena()              juega la escena; devuelve "pasa" o "muere"

No hay mas motor que la escopeta: cada disparo empuja hacia el otro lado 19 puntos en 31 interrupciones, y mientras no se dispare hacia abajo
se cae un punto en cada una. El piloto elige cada disparo por donde esta, por donde le hace falta estar y por quien tiene cerca.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import Maquina  # noqa: E402

ESCENAS = (0x8F47, 0x8F9C, 0x8FE8, 0x903D)
MIRA = {0: "derecha", 0x20: "izquierda", 0x40: "abajo", 0x60: "arriba"}
DER, IZQ, ABA, ARR = 0, 0x20, 0x40, 0x60


class Partida:
    def __init__(self, modo="1", m=None, antes=0):
        m = self.m = m or Maquina()
        self.mira = lambda: None
        self.historia = []
        m.cuadros(200 + antes)
        m.pulsa("espacio")
        m.hasta(0x82A2, tope=3000)
        m.pulsa()
        m.cuadros(10)
        m.pulsa(modo)
        m.hasta(0x82B5, tope=600)
        m.cuadros(4)
        m.pulsa()
        self.vuelta()

    def b(self, a, n=1):
        return self.m.mem[a] if n == 1 else [self.m.mem[a + i] for i in range(n)]

    def vuelta(self):
        """Hasta la proxima interrupcion en que se juega. Devuelve cual de las cuatro escenas."""
        for _ in range(4000):
            q = self.m.hasta(*ESCENAS, tope=1)
            self.mira()
            if q:
                return ESCENAS.index(q)
            if self.b(0xE1B1) in (2, 3):                              # ha muerto o ha pasado
                return None
        raise AssertionError("no se juega: %02X" % self.b(0xE1B1))

    def enemigos(self):
        r = []
        for a, n in ((0xE115, self.b(0xE15A)), (0xE10D, 2), (0xE125, 4)):
            if a == 0xE125 and self.b(0xE001) & 3 != 3:
                continue
            for k in range(n):
                y, x, _, c = self.b(a + 4 * k, 4)
                if y != 0xCF and not c & 0x80:
                    r.append((x, y))
        return r

    def balas(self):
        """Los caracteres de la barra que aun son balas."""
        return self.b(0xE07F) - 1 if self.b(0xE081) == 0xA0 else 0 if self.b(0xE081) == 0x9E else 10

    def quiere(self, e):
        return (self.aire, self.fabrica, self.mar, self.sala)[e]()

    def apunta(self, quien, ancho=100):
        """Hacia donde disparar para dar a uno, o None."""
        x, y = self.b(0xE0E2), self.b(0xE0E1)
        a, b = quien
        if abs(b - y) < 6 and abs(a - x) < ancho:
            return DER if a > x else IZQ
        if abs(a - x) < 6 and abs(b - y) < ancho:
            return ABA if b > y else ARR
        return None

    def aire(self):
        x, y, t = self.b(0xE0E2), self.b(0xE0E1), 0x30
        for a, b in self.enemigos():
            if abs(a - x) < 44 and abs(b - y) < 30:
                d = self.apunta((a, b), 60)
                if d is not None and d != ARR:
                    return d
                if b > y - 4 and b - y < 30 and abs(a - x) < 26 and y > 0x20:
                    return ABA
        if y in (t, t + 1) and x >= 0x78:
            return DER
        if x < 0xA0 and y <= t - 12:
            return IZQ
        if y > t + 1 and y < 0x74:
            return ABA
        if y >= 0x74 and self.b(0xE084) == 0x18:
            return ABA
        return None

    def anda_a(self, x, a, margen=2):
        """Andar, en el suelo."""
        if abs(x - a) <= margen:
            return None
        return ("derecha",) if x < a else ("izquierda",)

    def fabrica(self):
        """Las cuatro piezas estan arriba, en las esquinas. Se sube por los huecos entre las plataformas."""
        x, y, suelo = self.b(0xE0E2), self.b(0xE0E1), self.b(0xE06E)
        for a, b in self.enemigos():
            if abs(a - x) < 70 and abs(b - y) < 9:
                return DER if a > x else IZQ
            if abs(a - x) < 12 and 0 < y - b < 50:
                return ARR
            if abs(a - x) < 12 and 0 < b - y < 40:
                return ABA
        izquierda = any(self.b(0xE053 + 4 * k) != 0xCF for k in (0, 1))
        hueco = 74 if izquierda else 172
        if y < 20:                                                      # arriba: a por las piezas
            return IZQ if izquierda else DER
        if y > 52:                                                      # abajo: por el hueco del centro
            if suelo and abs(x - 126) > 3 and y > 80:
                return self.anda_a(x, 126)
            if 112 < x < 142:
                return ABA
            return (DER if x > 126 else IZQ) if not suelo else self.anda_a(x, 126)
        if 112 < x < 142 and not suelo:                                 # entre las dos: hacia el lado que toque
            return DER if izquierda else IZQ
        if suelo and abs(x - hueco) > 3:
            return self.anda_a(x, hueco)
        if abs(x - hueco) < 12:
            return ABA
        return DER if x > hueco else IZQ

    def mar(self):
        """Dar a los pulpos y coger el tesoro que sueltan. Aqui se sube solo: se baja disparando hacia arriba."""
        x, y = self.b(0xE0E2), self.b(0xE0E1)
        tesoros = [(self.b(0xE125 + 4 * k + 1), self.b(0xE125 + 4 * k)) for k in range(4) if self.b(0xE125 + 4 * k) != 0xCF]
        for a, b in self.enemigos():
            d = self.apunta((a, b), 80)
            if d is not None and (d != ARR or y > 0x30):
                return d
        meta = min(tesoros, key=lambda q: abs(q[0] - x) + abs(q[1] - y)) if tesoros else (min(self.enemigos(), key=lambda q: abs(q[1] - y)) if self.enemigos() else None)
        if not meta:
            return None
        a, b = meta
        if b > y + 3 and self.b(0xE084) >= 14:
            return ARR
        if tesoros and abs(a - x) > 5 and abs(b - y) < 40:
            return IZQ if a > x else DER
        return None

    def sala(self):
        """Sin peso y sin quedarse sin balas: disparar a lo que haya mas cerca."""
        x, y = self.b(0xE0E2), self.b(0xE0E1)
        v = sorted(self.enemigos(), key=lambda q: abs(q[0] - x) + abs(q[1] - y))
        for q in v:
            d = self.apunta(q, 78)
            if d is not None:
                return d
        if v and max(abs(v[0][0] - x), abs(v[0][1] - y)) < 34:          # se acerca: apartarse
            a, b = v[0]
            return (DER if a > x else IZQ) if abs(a - x) > abs(b - y) else (ABA if b > y else ARR)
        return None

    def escena(self, tope=12000):
        m, b = self.m, self.b
        e = b(0xE001)
        for t in range(tope):
            if b(0xE1B1) in (2, 3):
                r = "pasa" if b(0xE1B1) == 3 else "muere"
                m.pulsa()
                self.historia.append((e, r, t, self.puntos()))
                return r
            d = self.quiere(e & 3)
            if d is None:
                m.pulsa()
            elif isinstance(d, tuple):                                  # andar, sin disparar
                m.pulsa(*d)
            elif b(0xE082) != d:
                m.pulsa(MIRA[d])
            else:
                m.pulsa(MIRA[d], "espacio")
            self.vuelta()
        return "nada"

    def puntos(self):
        a = self.m.w(0xE003)
        return sum((self.b(a + i) - 48) * 10 ** i for i in range(8)) * 10
