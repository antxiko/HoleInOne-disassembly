#!/usr/bin/env python3
"""La cinta Extension Course: sus tres campos y lo que dicen sus BASIC.

La cinta no se distribuye con el repo -igual que el cartucho, y por la misma
razon-, pero SI se exige para correr los tests, exactamente como se exige
holeinone.rom: un test que se salta no comprueba nada, y lo que esta pagina
publica de la cinta tiene que salir de sus bytes.

Las dos caras que se documentaron aqui son estas, y el test lo comprueba:

    cara A  14ddc079e3bf4c6acf6fb55d0583ccc271de792fe2cab0ccb88d8bd9fbd0224f
    cara B  1e69119111e290d309f16ab6186c32942ead098f32117b94edc8fccf3a46facf
"""
import hashlib
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import graficos as G                                            # noqa: E402
import cinta as C                                               # noqa: E402
import campos_de_la_cinta as CC                                 # noqa: E402

CARA_A = os.path.join(RAIZ, "extension-course-a.cas")
CARA_B = os.path.join(RAIZ, "extension-course-b.cas")
ROM = os.path.join(RAIZ, "holeinone.rom")

# Lo que la web publica de cada campo. Si un dia no cuadra con la cinta, esto
# lo caza antes de que se publique.
CAMPOS = {"SOUTH": dict(par=72, metros=6147, juntura=72.6, base=38.9),
          "WEST":  dict(par=73, metros=6540, juntura=70.0, base=37.8),
          "NORTH": dict(par=72, metros=6428, juntura=73.5, base=38.6)}


SHA = {"extension-course-a.cas":
       "14ddc079e3bf4c6acf6fb55d0583ccc271de792fe2cab0ccb88d8bd9fbd0224f",
       "extension-course-b.cas":
       "1e69119111e290d309f16ab6186c32942ead098f32117b94edc8fccf3a46facf"}

FALTA = ("falta %s en la raiz del repo. Es la cinta 'Hole In One Extension "
         "Course' (1985), cara %s, y no se distribuye aqui: pon tu copia, "
         "igual que con holeinone.rom.")


class TestCinta(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        if not os.path.exists(CARA_A):
            raise AssertionError(FALTA % (os.path.basename(CARA_A), "A"))
        with open(CARA_A, "rb") as f:
            cls.a = {x["nombre"]: x for x in C.ficheros(f.read())}

    def test_es_la_cinta_que_se_documento(self):
        """Sin esto, todo lo demas comprobaria 'una cinta', no LA cinta."""
        for ruta, lado in ((CARA_A, "A"), (CARA_B, "B")):
            self.assertTrue(os.path.exists(ruta),
                            FALTA % (os.path.basename(ruta), lado))
            with open(ruta, "rb") as f:
                h = hashlib.sha256(f.read()).hexdigest()
            self.assertEqual(h, SHA[os.path.basename(ruta)],
                             "la cara %s no es la que se documento" % lado)

    def test_la_cara_A_trae_los_siete_ficheros(self):
        self.assertEqual(sorted(self.a),
                         ["CONST", "NDATA", "NORTH", "SDATA", "SOUTH",
                          "WDATA", "WEST"])

    def test_los_basic_dicen_bload_y_call_golf(self):
        """Los tres programas de la cinta son la documentacion de HAL para el
        mecanismo del issue #2. Si algun dia no dicen esto, es que la cinta que
        hay delante no es la que se documento."""
        for nombre, datos in (("SOUTH", "SDATA"), ("WEST", "WDATA"),
                              ("NORTH", "NDATA")):
            t = self.a[nombre]["texto"]
            self.assertIn("'%s" % nombre, t)
            self.assertIn('BLOAD"CAS:%s",R' % datos, t)
            self.assertIn("CALL GOLF", t)

    def test_cada_campo_apunta_0xE000_a_su_propia_tabla(self):
        """El codigo de 0xC050 hace lo mismo que init pero contra RAM. Se lee
        del binario: comprueba_el_arranque() falla si no es esa secuencia."""
        for f in ("SDATA", "WDATA", "NDATA"):
            hoyos, greens = CC.comprueba_el_arranque(self.a[f]["datos"])
            self.assertEqual(hoyos, CC.TABLA_HOYOS)
            self.assertEqual(greens, CC.TABLA_GREENS)

    def test_el_par_y_los_metros_son_los_publicados(self):
        for f, nombre in CC.CAMPOS:
            _, _, hs = CC.lee(self.a[f]["datos"])
            self.assertEqual(len(hs), 18)
            self.assertEqual(sum(h["par"] for h in hs),
                             CAMPOS[nombre]["par"], nombre)
            self.assertEqual(sum(h["metros"] for h in hs),
                             CAMPOS[nombre]["metros"], nombre)

    def test_los_tres_campos_son_tiras_continuas(self):
        """Lo mismo que se exige del campo del cartucho, y con el mismo
        control: la juntura tiene que despegarse de dos filas pegadas dentro de
        un mismo hoyo, y las diecisiete tienen que superarla."""
        for f, nombre in CC.CAMPOS:
            r, tabla, _ = CC.lee(self.a[f]["datos"])
            e = G.encaje_de_las_junturas(r, tabla=tabla)
            self.assertAlmostEqual(100 * e["juntura"],
                                   CAMPOS[nombre]["juntura"], places=1,
                                   msg="%s: la juntura publicada no cuadra"
                                       % nombre)
            self.assertAlmostEqual(100 * e["vecinas"], CAMPOS[nombre]["base"],
                                   places=1, msg="%s: la base no cuadra"
                                                 % nombre)
            self.assertGreater(e["juntura"], e["vecinas"] + 0.20, nombre)
            flojas = [i + 1 for i, x in enumerate(e["por_pareja"])
                      if x <= e["vecinas"]]
            self.assertEqual(flojas, [], "%s: junturas bajo la base" % nombre)

    def test_las_dos_caras_llevan_los_mismos_campos(self):
        """Cambia el ORDEN, no el contenido: los seis ficheros de campo son
        identicos y CONST solo se separa en dos bytes de relleno."""
        with open(CARA_B, "rb") as f:
            b = {x["nombre"]: x for x in C.ficheros(f.read())}
        for n in ("SOUTH", "WEST", "NORTH", "SDATA", "WDATA", "NDATA"):
            self.assertEqual(self.a[n]["datos"], b[n]["datos"],
                             "%s no es igual en las dos caras" % n)
        ca, cb = self.a["CONST"]["datos"], b["CONST"]["datos"]
        self.assertEqual(len(ca), len(cb))
        dif = [i for i, (x, y) in enumerate(zip(ca, cb)) if x != y]
        self.assertEqual([0x8000 + i for i in dif], [0xAFD0, 0xAFD1])

    def test_los_campos_de_la_cinta_no_son_el_del_cartucho(self):
        """El control obvio, por si algun dia se leyera el campo equivocado."""
        with open(ROM, "rb") as f:
            rom = G.Rom(f.read(), 0x8000)
        dela_rom = [bytes(G.hoyo(rom, i)["rejilla"]) for i in range(18)]
        for f, nombre in CC.CAMPOS:
            _, _, hs = CC.lee(self.a[f]["datos"])
            for i, h in enumerate(hs):
                self.assertNotIn(bytes(h["rejilla"]), dela_rom,
                                 "%s hoyo %d sale igual que uno del cartucho"
                                 % (nombre, i + 1))


if __name__ == "__main__":
    unittest.main()
