#!/usr/bin/env python3
"""Dibuja los tres campos de la cinta *Hole In One Extension Course* (1985).

Es la parte del issue #2 de theNestruo que estuvo bloqueada hasta que aparecio
la cinta. Los campos NO se dibujan de otra manera que los del cartucho: se leen
con el mismo interprete de guiones de 0x9894 y se pintan con los mismos tiles,
porque son exactamente el mismo formato.

LO QUE HAY EN LA CINTA, leido de sus cabeceras con tools/cinta.py:

    CONST             binario, 0x8000-0xAFFF, arranca en 0x8000
    SOUTH/WEST/NORTH  ASCII, tres programas BASIC de tres lineas
    SDATA/WDATA/NDATA binario, 0xC050-0xD6FF, arranca en 0xC050

Y los tres programas BASIC dicen, literalmente:

    10 'SOUTH
    20 BLOAD"CAS:SDATA",R
    30 CALL GOLF

que es, palabra por palabra, la secuencia que describia el issue.

El `,R` ejecuta el codigo que abre cada campo, en 0xC050, y ese codigo hace lo
MISMO que hace `init` en la ROM pero apuntando a RAM:

    ld hl,0c066h / ld (0e000h),hl     la tabla de los dieciocho hoyos
    ld hl,0c08ah / ld (0e002h),hl     la de los greens
    ld a,001h    / ld (0e004h),a
    ret

Uso:
    campos_de_la_cinta.py <rom> <org> <cara_A.cas> <carpeta_de_salida>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cinta                                                    # noqa: E402
import graficos as G                                            # noqa: E402

# El codigo de 0xC050 pone estas dos direcciones; no estan puestas a ojo, se
# comprueban contra los bytes del propio fichero en comprueba_el_arranque().
CARGA = 0xC050
TABLA_HOYOS = 0xC066
TABLA_GREENS = 0xC08A

CAMPOS = (("SDATA", "SOUTH"), ("WDATA", "WEST"), ("NDATA", "NORTH"))


def comprueba_el_arranque(datos):
    """Lee del binario la secuencia de 0xC050 y devuelve las dos tablas.

    Asi las direcciones salen del fichero y no de este comentario: si un dia
    cambian, esto se entera.
    """
    r = G.Rom(datos, CARGA)
    assert r.b(0xC050) == 0xF5, "0xC050 deberia ser push af"
    assert r.b(0xC051) == 0xE5, "0xC051 deberia ser push hl"
    assert r.b(0xC052) == 0x21, "0xC052 deberia ser ld hl,nn"
    hoyos = r.w(0xC053)
    assert r.b(0xC055) == 0x22 and r.w(0xC056) == 0xE000, \
        "0xC055 deberia ser ld (0e000h),hl"
    assert r.b(0xC058) == 0x21, "0xC058 deberia ser ld hl,nn"
    greens = r.w(0xC059)
    assert r.b(0xC05B) == 0x22 and r.w(0xC05C) == 0xE002, \
        "0xC05B deberia ser ld (0e002h),hl"
    return hoyos, greens


def lee(datos):
    """Los dieciocho hoyos de un campo de la cinta."""
    hoyos, _ = comprueba_el_arranque(datos)
    r = G.Rom(datos, CARGA)
    return r, hoyos, [G.hoyo(r, i, tabla=hoyos) for i in range(18)]


def mosaico(v, hs, fn, esc=1, cols=6, margen=6):
    ah, al = 20 * 8 * esc, 24 * 8 * esc
    W = cols * (ah + margen) + margen
    H = ((18 + cols - 1) // cols) * (al + margen) + margen
    px = G.lienzo(W, H, G.SEPARA)
    for i, h in enumerate(hs):
        G.pon_rejilla(v, h["rejilla"])
        cx = (i % cols) * (ah + margen) + margen
        cy = (i // cols) * (al + margen) + margen
        for f in range(24):
            for c in range(20):
                G.celda(v, px, W, cx + c * 8 * esc, cy + f * 8 * esc, f // 8,
                        v[G.NOMBRES + f * 32 + 11 + c], esc)
    G.png(W, H, px, fn)


def main(argv):
    if len(argv) < 5:
        print(__doc__)
        return 2
    with open(argv[1], "rb") as f:
        rom = G.Rom(f.read(), int(argv[2], 0))
    with open(argv[3], "rb") as f:
        fs = {x["nombre"]: x for x in cinta.ficheros(f.read())}
    salida = argv[4]
    if not os.path.isdir(salida):
        os.makedirs(salida)
    v = G.vram_base(rom)

    # Los tres BASIC de la cinta, que son la documentacion de HAL
    for _, nombre in CAMPOS:
        if nombre in fs:
            print("    %s: %s" % (nombre, " / ".join(
                l.strip() for l in fs[nombre]["texto"].splitlines() if l.strip())))
    print()

    for fichero, nombre in CAMPOS:
        if fichero not in fs:
            print("    falta %s en la cinta" % fichero)
            return 1
        datos = fs[fichero]["datos"]
        r, tabla, hs = lee(datos)
        assert tabla == TABLA_HOYOS, "la tabla ya no esta en 0x%04X" % TABLA_HOYOS
        par = sum(h["par"] for h in hs)
        met = sum(h["metros"] for h in hs)
        e = G.encaje_de_las_junturas(r, tabla=tabla)
        sobre = sum(1 for x in e["por_pareja"] if x > e["vecinas"])
        print("    %-6s par %d, %d m   juntura %4.1f %% contra %4.1f %% de base, "
              "%d/17 la superan" % (nombre, par, met, 100 * e["juntura"],
                                    100 * e["vecinas"], sobre))
        mosaico(v, hs, os.path.join(salida, "cinta_%s.png" % nombre.lower()))
        G.campo_entero(r, v, os.path.join(salida, "cinta_%s_tira.png"
                                          % nombre.lower()), tabla=tabla)
    print("  imagenes en %s" % salida)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
