"""El cartucho ejecutado. Hace falta la BIOS de un MSX1 japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_la_primera_escena(self):
        p = J.Partida()
        self.assertEqual(p.b(0xE001), 0)
        self.assertEqual(p.escena(), "pasa")
        self.assertEqual(p.puntos() % 50, 0)

    def test_por_donde_empieza_cada_modo(self):
        self.assertEqual([J.Partida(modo=k).b(0xE001) for k in "123"], [0, 4, 8])

    def test_siempre_igual(self):
        """Se empiece cuando se empiece, la escena sale clavada."""
        r = []
        for antes in (0, 23):
            p = J.Partida(antes=antes)
            p.escena()
            r.append(p.historia[-1])
        self.assertEqual(r[0], r[1])


if __name__ == "__main__":
    unittest.main()
