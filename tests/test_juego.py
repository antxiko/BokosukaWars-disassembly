"""El cartucho ejecutado. Hace falta la BIOS de un MSX1 japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_ogereth_esta_tapiado_al_empezar(self):
        """No hay camino hasta el, pero si hasta la columna que despierta la emboscada."""
        p = J.Partida()
        p.empieza()
        self.assertEqual((p.rey(), p.camino((1, 8)), len(p.camino((2, 5))) > 590), ((597, 6), None, True))

    def test_el_boton_cambia_de_tropa(self):
        p = J.Partida()
        p.empieza()
        v = []
        for _ in range(4):
            p.turno("espacio")
            v.append(p.m.mem[0xDEAA])
        self.assertEqual(v, [1, 2, 3, 0])


if __name__ == "__main__":
    unittest.main()
