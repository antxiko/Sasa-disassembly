"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "sasa.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "sasa.asm"), lee("src", "sasa.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "e767c0239b79821463fa42f2c1989d3fd1b4b868")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x4000)
        for k, a, b in json.loads(lee("work", "sasa.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x8000:b - 0x8000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x8000:b - 0x8000]), hex(a))
            dueno[a - 0x8000:b - 0x8000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_once_saltos_por_escena(self):
        for b in (0x0B5D, 0x0C25, 0x0CED, 0x0DB5):
            self.assertEqual([ROM[b + 8 + 3 * k] for k in range(11)], [0xC3] * 11)

    def test_el_retroceso(self):
        t = ROM[0x0F0B:0x0F23]
        self.assertEqual((sum(t[::2]), sum(t[1::2])), (19, 31))

    def test_la_lista_del_azar(self):
        self.assertEqual(len(ROM[0x0ECA:0x0F0B]), 65)
        self.assertLessEqual(max(ROM[0x0ECB:0x0F0B]), 9)

    def test_el_texto_del_final(self):
        self.assertTrue(ROM[0x3FEE:].startswith(b"08080808001C22221C"))


if __name__ == "__main__":
    unittest.main()
