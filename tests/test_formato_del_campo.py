#!/usr/bin/env python3
"""El formato del campo, comprobado ESCRIBIENDO uno.

Describir un formato es barato: se describe mal y nadie se entera. Aqui se
escribe un campo entero con tools/campo.py y se relee con el interprete que lee
el de la ROM. Si el formato estuviera mal entendido, la ida y vuelta no
cuadraria.

Y la ida y vuelta sola tampoco basta -si el escritor y el lector comparten el
mismo malentendido, cuadra igual-, asi que se comprueba ademas contra la ROM:
el mismo lector saca del cartucho sus dieciocho hoyos con sus pares y sus
metros, que son datos que nadie ha escrito aqui.

Lo del emulador -que el cartucho JUEGA de verdad el campo generado- esta en
tools/omsx_call_golf.tcl, que no se puede correr desde un test.
"""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import graficos as G                                            # noqa: E402
import campo as C                                               # noqa: E402

ROM = os.path.join(RAIZ, "holeinone.rom")
BASE = 0xC000


def rom():
    with open(ROM, "rb") as f:
        return G.Rom(f.read(), 0x8000)


class TestFormatoDelCampo(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.r = rom()
        cls.paleta = (0x79, 0xB5, 0x94)
        cls.hoyos = [C.hoyo_de_prueba(n, cls.paleta) for n in range(1, 19)]
        cls.datos = C.escribe(cls.paleta, cls.hoyos, BASE)
        cls.lector = G.Rom(cls.datos, BASE)

    def test_los_dieciocho_se_releen_celda_a_celda(self):
        for i in range(18):
            h = G.hoyo(self.lector, i, tabla=BASE)
            self.assertEqual(list(h["rejilla"]), self.hoyos[i][0],
                             "el hoyo %d no vuelve igual" % (i + 1))
            self.assertEqual(len(h["rejilla"]), 480)

    def test_el_par_y_los_metros_vuelven(self):
        for i in range(18):
            h = G.hoyo(self.lector, i, tabla=BASE)
            self.assertEqual(h["metros"], self.hoyos[i][1],
                             "hoyo %d: los metros no vuelven" % (i + 1))
            self.assertEqual(h["par"], (3, 4, 5)[i % 3],
                             "hoyo %d: el par no vuelve" % (i + 1))
            self.assertIsNotNone(h["bandera"])
            self.assertIsNotNone(h["tee"])

    def test_el_mismo_lector_saca_el_campo_de_la_ROM(self):
        """El control que impide que escritor y lector se equivoquen a la vez:
        el lector tiene que seguir sacando del cartucho su par 72 y sus 6.430
        metros, que aqui no los ha escrito nadie."""
        par = sum(G.hoyo(self.r, i)["par"] for i in range(18))
        metros = sum(G.hoyo(self.r, i)["metros"] for i in range(18))
        self.assertEqual(par, 72)
        self.assertEqual(metros, 6430)

    def test_una_celda_literal_no_puede_ser_un_opcode(self):
        """0x30..0x5F es el rango de los opcodes de racha. Si un campo pide una
        celda literal ahi, campo.py tiene que negarse en vez de escribir algo
        que el cartucho leeria como otra cosa."""
        malas = [0x79] * 480
        malas[0] = 0x45
        with self.assertRaises(ValueError):
            C.comprime(malas, list(self.paleta))
        # y con el mismo valor DENTRO de la paleta si vale
        C.comprime([0x45] * 480, [0x45, 0xB5, 0x94])

    def test_el_campo_generado_cabe_por_debajo_de_las_variables(self):
        """El juego usa 0xE000 en adelante, asi que un campo cargado en RAM
        tiene que acabar antes."""
        self.assertLess(BASE + len(self.datos), 0xE000)

    def test_call_golf_cae_detras_de_las_escrituras_de_punteros(self):
        """Lo que hace posible todo esto: el `jr $+33` de 0x8020 salta a 0x8041,
        que esta DESPUES de que init escriba (0xE000) y (0xE002). Se lee del
        binario, no del listado."""
        d = self.r
        # 0x8020: jr $+33  ->  opcode 0x18, desplazamiento 0x1F
        self.assertEqual(d.b(0x8020), 0x18, "0x8020 deberia ser un jr")
        destino = 0x8022 + d.b(0x8021)
        self.assertEqual(destino, 0x8041)
        # y las dos escrituras que se salta
        self.assertEqual(d.b(0x8030), 0x21)          # ld hl,nn
        self.assertEqual(d.w(0x8031), 0x9C33)        # la tabla de la ROM
        self.assertEqual(d.b(0x8033), 0x22)          # ld (nn),hl
        self.assertEqual(d.w(0x8034), 0xE000)
        self.assertLess(0x8034, destino,
                        "el salto tiene que caer DESPUES de esa escritura")

    def test_el_interprete_lee_la_tabla_de_0xE000(self):
        """Y lo otro que hace falta: que el cartucho no use 0x9C33 a pelo.
        0x9874 es `ld hl,(0e000h)`."""
        d = self.r
        self.assertEqual(d.b(0x9874), 0x2A)          # ld hl,(nn)
        self.assertEqual(d.w(0x9875), 0xE000)


if __name__ == "__main__":
    unittest.main()
