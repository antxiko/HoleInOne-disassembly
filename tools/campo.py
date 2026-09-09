#!/usr/bin/env python3
"""Escribe un campo de dieciocho hoyos en el formato del cartucho.

Esto es la otra mitad del issue #2 de theNestruo: si el formato esta bien
entendido, se tiene que poder ESCRIBIR uno y que el cartucho lo juegue. El
campo que sale de aqui se mete en RAM -que es lo que haria un BLOAD"CAS:"- y
se arranca con CALL GOLF, que se salta las dos instrucciones de `init` que
harian que (0xE000) apuntase al campo de la ROM.

EL FORMATO, tal como lo lee el interprete de 0x9894:

    tabla        dieciocho punteros de dos bytes, en el orden de juego
    cada hoyo    tres bytes de cabecera, el guion, un 0x21 y tres digitos
                 ASCII con la longitud en metros

    La cabecera son los TRES MATERIALES del hoyo. No hay tabla de paleta: el
    interprete indexa desde 0xE44E, que son tres bytes ANTES de donde copia la
    cabecera, asi que los indices 3, 4 y 5 caen justo encima de ella.

    En el guion, un byte 0x3n, 0x4n o 0x5n repite n+1 veces el primero, el
    segundo o el tercer material. Cualquier otro byte es una celda literal, y
    por eso una celda literal NO puede valer entre 0x30 y 0x5F.

    Tres literales marcan sitio: 0xE9 es la bandera, y 0xD9, 0xDD y 0xE3 son
    el tee, que ademas dicen el par (3, 4 y 5).

    Son 480 celdas, veinte por fila y veinticuatro filas.

Uso:
    campo.py <rom> <org> <salida.bin> [base] [salida.png]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import graficos as G                                            # noqa: E402

ANCHO, ALTO = 20, 24
BANDERA = 0xE9
TEE_POR_PAR = {3: 0xD9, 4: 0xDD, 5: 0xE3}


def comprime(celdas, paleta):
    """Las 480 celdas al guion del cartucho.

    Una racha de un material de la paleta sale como 0x3n/0x4n/0x5n; lo demas
    va literal. Se comprueba que ningun literal caiga en 0x30..0x5F, que es
    justo lo que el interprete leeria como opcode.
    """
    fuera = {c for c in celdas if 0x30 <= c < 0x60 and c not in paleta}
    if fuera:
        raise ValueError("celdas que el interprete leeria como opcode: %s"
                         % " ".join("0x%02X" % c for c in sorted(fuera)))
    salida = bytearray()
    i = 0
    while i < len(celdas):
        c = celdas[i]
        n = 1
        while i + n < len(celdas) and celdas[i + n] == c and n < 16:
            n += 1
        if c in paleta and n > 1:
            salida.append(0x30 + 0x10 * paleta.index(c) + (n - 1))
            i += n
        elif c in paleta:
            salida.append(0x30 + 0x10 * paleta.index(c))
            i += 1
        else:
            salida.append(c)
            i += 1
    return bytes(salida)


def hoyo_de_prueba(n, paleta):
    """El hoyo n (1..18) de un campo que no se puede confundir con el de la ROM.

    Cesped de fondo, una calle de arena recta por el medio, un lago de agua a
    un lado, el tee arriba y la bandera abajo. Y -para que se lea de un vistazo
    QUE hoyo es- una barra de agua en la fila 1 de exactamente n casillas.
    """
    cesped, arena, agua = paleta
    g = [cesped] * (ANCHO * ALTO)

    # la calle, recta por el centro
    for f in range(4, 21):
        for c in range(8, 12):
            g[f * ANCHO + c] = arena

    # un lago, que cambia de sitio segun el hoyo sea par o impar
    c0 = 2 if n % 2 else 15
    for f in range(9, 14):
        for c in range(c0, c0 + 3):
            g[f * ANCHO + c] = agua

    # la barra que dice el numero de hoyo: n casillas de agua sobre cesped
    for c in range(n):
        g[1 * ANCHO + c] = agua

    # el tee arriba y la bandera abajo, y el par ciclado 3/4/5
    par = (3, 4, 5)[(n - 1) % 3]
    g[5 * ANCHO + ANCHO // 2] = TEE_POR_PAR[par]
    g[20 * ANCHO + ANCHO // 2] = BANDERA
    metros = {3: 150, 4: 300, 5: 500}[par] + n
    return g, metros


def escribe(paleta, hoyos, base):
    """Monta la tabla de punteros y los dieciocho guiones detras."""
    cuerpo = bytearray()
    punteros = []
    for celdas, metros in hoyos:
        punteros.append(base + 2 * len(hoyos) + len(cuerpo))
        cuerpo += bytes(paleta)
        cuerpo += comprime(celdas, list(paleta))
        cuerpo.append(0x21)
        cuerpo += ("%03d" % metros).encode("ascii")
    tabla = bytearray()
    for p in punteros:
        tabla += bytes((p & 0xFF, (p >> 8) & 0xFF))
    return bytes(tabla + cuerpo)


def main(argv):
    if len(argv) < 4:
        print(__doc__)
        return 2
    with open(argv[1], "rb") as f:
        rom = G.Rom(f.read(), int(argv[2], 0))
    salida = argv[3]
    base = int(argv[4], 0) if len(argv) > 4 else 0xC000

    # Los tres materiales salen de las cabeceras de la propia ROM, para que
    # sean tiles que el cartucho tiene cargados de verdad: el cesped que usan
    # los dieciocho hoyos, la arena de los del desierto y el agua del mar.
    cabeceras = [G.hoyo(rom, i)["cabecera"] for i in range(18)]
    paleta = (0x79, 0xB5, 0x94)
    for m in paleta:
        assert any(m in c for c in cabeceras), "0x%02X no lo usa ningun hoyo" % m
    hoyos = [hoyo_de_prueba(n, paleta) for n in range(1, 19)]
    datos = escribe(paleta, hoyos, base)
    with open(salida, "wb") as f:
        f.write(datos)
    print("  %s: %d bytes, base 0x%04X" % (salida, len(datos), base))
    print("  materiales 0x%02X 0x%02X 0x%02X (cesped, arena y agua, los tres "
          "usados por hoyos de la ROM)" % paleta)

    # La ida y vuelta: se relee con el MISMO interprete que lee la ROM y se
    # exige que salgan las 480 celdas que se pidieron. Si el formato estuviera
    # mal entendido, esto no cuadraria.
    lector = G.Rom(datos, base)
    malos = 0
    for i in range(18):
        h = G.hoyo(lector, i, tabla=base)
        pedido = hoyos[i][0]
        if list(h["rejilla"]) != pedido or h["metros"] != hoyos[i][1]:
            malos += 1
            print("    hoyo %d NO cuadra" % (i + 1))
    if malos:
        print("  ---- %d hoyos no se releen bien" % malos)
        return 1
    print("  ---- los 18 se releen con el interprete del cartucho, "
          "480 celdas clavadas")
    if base + len(datos) > 0xE000:
        print("  ---- OJO: se pasa de 0xE000, que es donde empiezan las "
              "variables del juego")
        return 1
    print("  ---- cabe de 0x%04X a 0x%04X, por debajo de las variables "
          "de 0xE000" % (base, base + len(datos) - 1))

    if len(argv) > 5:
        dibuja(rom, lector, base, argv[5])
    return 0


def dibuja(rom, campo, base, fn, esc=1, cols=6, margen=6):
    """Los dieciocho hoyos del campo generado, con el MISMO dibujante que se
    usa para los de la ROM: si el formato estuviera mal, saldria ruido."""
    v = G.vram_base(rom)
    ah, al = ANCHO * 8 * esc, ALTO * 8 * esc
    W = cols * (ah + margen) + margen
    H = ((18 + cols - 1) // cols) * (al + margen) + margen
    px = G.lienzo(W, H, G.SEPARA)
    for i in range(18):
        G.pon_rejilla(v, G.hoyo(campo, i, tabla=base)["rejilla"])
        cx = (i % cols) * (ah + margen) + margen
        cy = (i // cols) * (al + margen) + margen
        for f in range(ALTO):
            for c in range(ANCHO):
                G.celda(v, px, W, cx + c * 8 * esc, cy + f * 8 * esc, f // 8,
                        v[G.NOMBRES + f * 32 + 11 + c], esc)
    G.png(W, H, px, fn)
    print("  %s: %d x %d" % (fn, W, H))


if __name__ == "__main__":
    sys.exit(main(sys.argv))
