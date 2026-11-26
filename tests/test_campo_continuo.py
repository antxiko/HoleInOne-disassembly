#!/usr/bin/env python3
"""Los dieciocho hoyos son UNA tira, y estas comprobaciones lo vigilan.

Lo vio theNestruo en el issue #1 y aqui se mide sobre el binario: el hoyo 1
esta abajo del todo, el 18 arriba, y dos hoyos seguidos comparten UNA fila.

La leccion de un fallo anterior de esta serie -un test que preguntaba
justamente lo que la lectura equivocada hacia cierto, y por eso no cazo nada-
esta metida aqui a proposito: no basta con que la lectura buena de un numero
alto. Se exige ademas que la lectura CONTRARIA, que es la que se publico
primero, SUSPENDA contra la linea base.
"""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import graficos as G                                            # noqa: E402

ROM = os.path.join(RAIZ, "holeinone.rom")


def rom():
    with open(ROM, "rb") as f:
        return G.Rom(f.read(), 0x8000)


class TestCampoContinuo(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.r = rom()
        cls.e = G.encaje_de_las_junturas(cls.r)

    # ------------------------------------------------------------------
    # La lectura buena
    # ------------------------------------------------------------------
    def test_la_juntura_supera_a_dos_filas_pegadas_del_mismo_hoyo(self):
        """La linea base que importa: si la fila de arriba de un hoyo no se
        parece a la de abajo del siguiente MAS de lo que dos filas pegadas
        cualesquiera se parecen entre si, no hay nada que contar."""
        self.assertGreater(self.e["juntura"], self.e["vecinas"] + 0.20,
                           "la juntura tiene que despegarse de la vecindad")

    def test_las_diecisiete_junturas_pasan_la_linea_base(self):
        """No vale que la media salga bien por cuatro parejas buenas: se
        exige que las diecisiete la superen, una a una."""
        flojas = [i + 1 for i, x in enumerate(self.e["por_pareja"])
                  if x <= self.e["vecinas"]]
        self.assertEqual(flojas, [], "junturas por debajo de la linea base")

    # ------------------------------------------------------------------
    # Y la contraria, que TIENE que suspender
    # ------------------------------------------------------------------
    def test_la_lectura_contraria_suspende(self):
        """El hoyo n+1 DEBAJO del n -que es como se publico- no solo da menos:
        da menos que dos filas cualesquiera pegadas. Si algun dia este test se
        pone verde por los dos lados, es que la medida no distingue nada."""
        self.assertLess(self.e["invertido"], self.e["vecinas"],
                        "apilar al reves no puede pasar la linea base")

    def test_la_buena_dobla_a_la_contraria(self):
        self.assertGreater(self.e["juntura"], 1.8 * self.e["invertido"])

    # ------------------------------------------------------------------
    # El solape es de UNA fila, no de dos ni de cero
    # ------------------------------------------------------------------
    def test_el_solape_de_una_fila_es_el_mejor_en_las_diecisiete(self):
        """Si compartieran dos filas, el encaje con dos tendria que ser el
        mejor en unas cuantas parejas. Sale d=1 en las diecisiete."""
        rej = [G.hoyo(self.r, i)["rejilla"] for i in range(18)]

        def encaje(sup, inf, d):
            n = 0
            for k in range(d):
                a = rej[sup][(24 - d + k) * 20:(24 - d + k + 1) * 20]
                b = rej[inf][k * 20:(k + 1) * 20]
                n += sum(1 for x, y in zip(a, b) if x == y)
            return n / (20.0 * d)

        for i in range(17):
            fs = [encaje(i + 1, i, d) for d in range(1, 7)]
            self.assertEqual(fs.index(max(fs)), 0,
                             "hoyos %d/%d: el mejor solape no es de una fila"
                             % (i + 1, i + 2))

    # ------------------------------------------------------------------
    # La tira que se dibuja
    # ------------------------------------------------------------------
    def test_la_tira_mide_415_filas(self):
        self.assertEqual(G.ALTO_TIRA, 415)
        celdas, tercios = G.tira_del_campo(self.r)
        self.assertEqual(len(celdas), 415)
        self.assertTrue(all(len(f) == 20 for f in celdas))
        self.assertEqual(len(tercios), 415)

    def test_el_hoyo_1_esta_abajo_y_el_18_arriba(self):
        """Lo que decide arriba y abajo no es una convencion: cada hoyo se
        juega de norte a sur -los dieciocho tees en las filas de arriba y las
        dieciocho banderas en las de abajo-, asi que el hoyo 1 es el extremo
        sur de la tira.

        La comprobacion NO repite la formula de tira_del_campo -eso seria
        vigilar una cuenta con la misma cuenta-: mira las 24 filas de cada
        punta de la tira y exige que sean, tal cual, el hoyo que toca."""
        celdas, _ = G.tira_del_campo(self.r)
        h18 = list(G.hoyo(self.r, 17)["rejilla"])
        h17 = list(G.hoyo(self.r, 16)["rejilla"])
        h1 = list(G.hoyo(self.r, 0)["rejilla"])

        # Abajo del todo, el hoyo 1 entero: es el ultimo que se pinta, asi que
        # ninguna de sus 24 filas la toca nadie.
        self.assertEqual([c for f in celdas[-24:] for c in f], h1,
                         "abajo del todo tiene que estar el hoyo 1")

        # Arriba del todo, el hoyo 18, pero solo sus 23 primeras filas: la
        # 24a es la que COMPARTE con el 17, y esa se pinta con la del hoyo de
        # abajo, que es el que se esta jugando cuando se ve.
        self.assertEqual([c for f in celdas[:23] for c in f], h18[:23 * 20],
                         "arriba del todo tiene que estar el hoyo 18")
        self.assertEqual(list(celdas[23]), h17[:20],
                         "la fila comun se pinta con la del hoyo de abajo")

        # Y no al reves, que es lo que se publico.
        self.assertNotEqual([c for f in celdas[:23] for c in f], h1[:23 * 20])

    # ------------------------------------------------------------------
    # Lo que dice la web tiene que ser lo que mide el binario
    # ------------------------------------------------------------------
    def test_las_cifras_de_la_web_son_las_medidas(self):
        """make_web.py declara las cuatro cifras como constantes. Si alguien
        cambia el binario, la medida o el texto por su cuenta, esto lo caza."""
        import contenido_web as W
        for nombre, clave in (("JUNTURA", "juntura"),
                              ("JUNTURA_INV", "invertido"),
                              ("BASE_PEGADAS", "vecinas"),
                              ("BASE_SUELTAS", "lejanas")):
            self.assertAlmostEqual(
                getattr(W, nombre), 100 * self.e[clave], places=1,
                msg="la web publica %s = %s y el binario da %.1f"
                    % (nombre, getattr(W, nombre), 100 * self.e[clave]))
        self.assertEqual(W.ALTO_TIRA, G.ALTO_TIRA)

    def test_los_tees_arriba_y_las_banderas_abajo(self):
        """Los dieciocho, sin excepcion. Es lo que hace que la tira tenga un
        sentido y no el contrario."""
        for i in range(18):
            h = G.hoyo(self.r, i)
            self.assertIsNotNone(h["tee"], "hoyo %d sin tee" % (i + 1))
            self.assertIsNotNone(h["bandera"], "hoyo %d sin bandera" % (i + 1))
            ftee = h["tee"] // 20
            fban = h["bandera"] // 20
            self.assertLessEqual(ftee, 7,
                                 "hoyo %d: el tee no esta arriba" % (i + 1))
            self.assertGreaterEqual(fban, 17,
                                    "hoyo %d: la bandera no esta abajo"
                                    % (i + 1))
            self.assertLess(ftee, fban)


if __name__ == "__main__":
    unittest.main()
