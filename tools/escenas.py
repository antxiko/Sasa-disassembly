#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Los dibujos salen de la ROM; lo demas, del cartucho en marcha y jugado solo con el
teclado; los ruidos sueltos, llamando a su rutina, y las vueltas segunda y tercera, saltando de escena.
Deja en work/medidas.json lo que cuenta la web.   Uso: escenas.py <carpeta de imagenes> <carpeta de sonidos>"""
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
    def __init__(self, m=None):
        self.m, self.t = m, []

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= 2):
            self.t.append((self.m.cuadro, self.m.indices()))


class Z(ct.Structure):
    _fields_ = [(k, ct.c_uint16) for k in ("pc", "sp", "ix", "iy")] + [(k, ct.c_uint8) for k in "afbcdehl"]


def sprites():
    """Los setenta y cinco que hay en la ROM."""
    w = Image.new("RGB", (15 * 36 + 4, 5 * 36 + 4), (0, 0, 0))
    for k in range(75):
        a = 0x360C + 32 * k
        for y in range(16):
            for x in range(16):
                if ROM[a + y + 16 * (x // 8)] >> (7 - x % 8) & 1:
                    x0, y0 = 4 + k % 15 * 36 + 2 * x, 4 + k // 15 * 36 + 2 * y
                    w.paste((230, 230, 230), (x0, y0, x0 + 2, y0 + 2))
    w.save(os.path.join(CAR, "sprites.png"))


def portada():
    m = Maquina()
    while m.mem[0xE1B1] != 0xAA:
        m.cuadros(1)
    c = Cinta(m)
    for _ in range(420):
        m.cuadros(1)
        c()
    gif(c.t, "portada")
    m.pulsa("espacio")
    m.hasta(0x82A2, tope=3000)
    m.pulsa()
    m.cuadros(5)
    png(m, "menu")


def siguiente(p):
    for _ in range(3000):
        if p.b(0xE1B1) == 0xAA:
            return False
        if p.b(0xE1B1) == 0 and p.m.hasta(*J.ESCENAS, tope=2):
            return True
        p.m.cuadros(1)
    return False


def partida():
    """La practica: las cuatro escenas seguidas, y las que aguante."""
    p = J.Partida()
    m, hechas = p.m, set()
    while True:
        e = p.b(0xE001)
        c = Cinta(m)
        p.mira = lambda: c() if len(c.t) < 900 else None
        r = p.escena()
        if r == "pasa" and e < 4 and e not in hechas:
            hechas.add(e)
            for _ in range(45):
                m.cuadros(1)
                c()
            gif(c.t if len(c.t) < 700 else c.t[:700], "escena_%d" % (e + 1))
        if r == "muere" and "muere" not in hechas:
            hechas.add("muere")
            c = Cinta(m)
            for _ in range(110):
                m.cuadros(1)
                c()
            gif(c.t, "muere")
        print(p.historia[-1], p.b(0xE005), flush=True)
        if len(p.historia) > 11 or not siguiente(p):
            break
    MED["partida"] = p.historia


def vueltas():
    """La segunda y la tercera vuelta, pasando de escena a mano."""
    for modo, n in (("2", 2), ("3", 3)):
        p = J.Partida(modo=modo)
        for e in range(4):
            for _ in range(330 if e != 3 else 420):
                if p.b(0xE1B1) == 2:
                    p.m.mem[0xE1B1] = 0
                p.m.cuadros(1)
            png(p.m, "vuelta_%d_%d" % (n, e + 1), escala=1)
            p.m.mem[0xE1B1] = 3
            p.m.cuadros(5)
            assert siguiente(p)
    w = Image.new("RGB", (4 * 260 - 4, 2 * 196 - 4), (60, 60, 60))
    for n in (2, 3):
        for e in range(4):
            f = os.path.join(CAR, "vuelta_%d_%d.png" % (n, e + 1))
            w.paste(Image.open(f), (260 * e, 196 * (n - 2)))
            os.remove(f)
    w.save(os.path.join(CAR, "vueltas.png"))


RUIDOS = {"letrero": (0xA9B9, 300), "muerte": (0xA986, 260), "disparo": (0xA90A, 40), "disparo_agua": (0xAA52, 40), "bote": (0xA8B3, 60), "sin_balas": (0xA60C, 80), "sin_saltos": (0xA62D, 80), "explosion": (0xA64E, 60),
          "tesoro": (0xA895, 60), "pulpo": (0xA867, 90), "misil": (0xA7DA, 90), "robot": (0xA680, 90), "oleada": (0xA74D, 200), "vasija": (0xA775, 260), "rombo": (0xA7A1, 260)}


def sonidos():
    """Cada ruido, llamando a su rutina con la escena parada."""
    p = J.Partida()
    m = p.m
    e = m.guarda()
    for n, (a, t) in RUIDOS.items():
        m.recupera(e)
        m.pw(0xE096, {"disparo": 0xA935, "misil": 0xA7FF}.get(n, 0x9563))  # 9563 es un RET: la escena se queda quieta
        for q in (0xE17D, 0xE183, 0xE189):
            m.mem[q] = 0xFE
        for q in (0xE198, 0xE199, 0xE19A):
            m.mem[q] = 0
        for r in (8, 9, 10):
            m.psg[r] = 0
        z = Z.in_dll(m.d, "z")                                           # esta en la escena: se llama antes al ruido
        z.sp -= 2
        m.pw(z.sp, 0x9563)
        z.pc = a
        graba(m, n, lambda: m.cuadros(t))
    p = J.Partida()
    m = p.m
    for _ in range(3):
        m.mem[0xE1B1] = 3
        m.cuadros(5)
        siguiente(p)
    graba(m, "sala", lambda: m.cuadros(420))


if __name__ == "__main__":
    for d in (CAR, SON):
        os.makedirs(d, exist_ok=True)
    que = sys.argv[3:] or ["sprites", "portada", "partida", "vueltas", "sonidos"]
    if os.path.exists("work/medidas.json"):
        MED.update(json.load(open("work/medidas.json", encoding="utf-8")))
    for q in que:
        globals()[q]()
    json.dump(MED, open("work/medidas.json", "w", encoding="utf-8"), indent=1)
