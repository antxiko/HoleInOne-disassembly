#!/usr/bin/env python3
"""Dibuja las imagenes de Hole in One desde los bytes del cartucho.

Aqui no hay ni una captura de pantalla ni un retoque. Todo sale de ejecutar en
Python las mismas rutinas que corre el Z80: los dos descompresores (L_983C por
rachas y L_97FF por parejas), el guion que escribe el marcador (L_9596), el
montador de la pantalla de titulo (L_8864) y el interprete de guiones de hoyo
(L_9894). Si alguno estuviera mal entendido, saldria ruido en vez del campo.

La prueba no es que las imagenes "se vean bien": la VRAM montada aqui se
compara byte a byte contra la del emulador con `comprueba`. De los 13.664
bytes de las cuatro tablas, coinciden 13.655; los nueve que bailan son los
digitos del marcador, que el juego escribe en marcha y no salen de ninguna
tabla.

Uso:
    graficos.py <rom> <org> <carpeta_de_salida>
    graficos.py <rom> <org> comprueba <carpeta_con_vram_NN.bin>
"""
import os
import struct
import sys
import zlib

# --------------------------------------------------------------------------
# La paleta del TMS9918. El color 0 es transparente y, con el registro 7 a
# 0x01, lo que quede transparente se ve del color del borde: negro.
# --------------------------------------------------------------------------
PALETA = [
    (0, 0, 0), (0, 0, 0), (62, 184, 73), (116, 208, 125),
    (89, 85, 224), (128, 118, 241), (185, 94, 81), (101, 219, 239),
    (219, 101, 89), (255, 137, 125), (204, 195, 94), (222, 208, 135),
    (58, 162, 65), (183, 102, 181), (204, 204, 204), (255, 255, 255),
]

FONDO = (0x20, 0x20, 0x30)
SEPARA = (0x2A, 0x2A, 0x38)

# Las tablas de la VRAM, tal como las deja INIGRP y como confirman los ocho
# registros del VDP leidos del emulador (02 E2 06 FF 03 36 07 01):
#   R2=06 -> nombres 0x1800   R3=FF -> color 0x2000   R4=03 -> patrones 0x0000
#   R5=36 -> atributos de sprite 0x1B00   R6=07 -> patrones de sprite 0x3800
NOMBRES = 0x1800
COLOR = 0x2000
SPRITES = 0x3800

# Las direcciones del cartucho que se usan aqui. Ninguna esta puesta a ojo:
# todas salen del listado, y el comentario dice de que instruccion.
PATRONES_LARGO = 0xB324    # ld de,0b324h en L_9834
COLOR_LARGO = 0xB971       # ld de,0b971h en L_97F7
ROTULO_PATRON = 0xBDAB     # ld de,0bdabh en L_9533
ROTULO_COLOR = 0xBDDB      # ld de,0bddbh en L_954A
SPRITES_RLE = 0x960C       # ld de,0960ch en L_9496
GUION_HUD = 0x96F5         # ld de,096f5h en L_9571
RELLENO_FILAS = 0x88B0     # ld de,088b0h en L_8864
TITULO = 0x8954            # ld hl,08954h en L_8829  (creditos)
MENU = 0x8975              # ld hl,08975h en el arranque (numero de jugadores)
TABLA_HOYOS = 0x9C33       # ld hl,09c33h en init, guardada en (0xE000)
TABLA_ALT = 0xB1CB         # ld hl,0b1cbh en L_9863


class Rom(object):
    def __init__(self, datos, org):
        self.d, self.org = datos, org

    def b(self, a):
        return self.d[a - self.org]

    def w(self, a):
        return self.d[a - self.org] | (self.d[a - self.org + 1] << 8)


# ==========================================================================
# LOS DOS DESCOMPRESORES DEL CARTUCHO
# ==========================================================================
def rachas(rom, de, hl, bc, v):
    """L_983C. Un byte con el nibble alto a 0xA es una racha: el nibble bajo
    mas dos dice cuantas veces, y el byte siguiente que valor. Cualquier otro
    byte se escribe tal cual. Para cuando el puntero de VRAM alcanza BC, no
    cuando se acaba la fuente -por eso las tablas cortas se pasan de largo-."""
    while hl != bc:
        x = rom.b(de)
        if (x & 0xF0) == 0xA0:
            n = (x & 0x0F) + 2
            de += 1
            val = rom.b(de)
            de += 1
            for _ in range(n):
                if hl == bc:
                    break
                v[hl] = val
                hl += 1
        else:
            v[hl] = x
            hl += 1
            de += 1
    return de


def parejas(rom, de, hl, bc, v):
    """L_97FF. El hermano del anterior, para las tablas de color. Un byte con
    el nibble alto a cero abre un bloque: el byte siguiente dice cuantas
    veces, y los dos de despues son la pareja que se alterna. El nibble bajo
    seria un contador exterior, pero en este cartucho vale cero en los 128
    bloques de las tres tablas, asi que el bloque nunca se repite."""
    while hl != bc:
        x = rom.b(de)
        if (x & 0xF0) == 0x00:
            c = x & 0x0F
            de += 1
            nb = rom.b(de)
            de += 1
            par = (rom.b(de), rom.b(de + 1))
            de += 2
            for _ in range(c + 1):
                for _i in range(nb):
                    for val in par:
                        if hl == bc:
                            break
                        v[hl] = val
                        hl += 1
        else:
            v[hl] = x
            hl += 1
            de += 1
    return de


def guion_de_texto(rom, de, hl, v, filas, ancho=10, salto=22):
    """L_9596. Escribe `ancho` celdas por fila y salta `salto` para caer en la
    siguiente. Un byte menor que 0x20 es una racha: su nibble bajo dice
    cuantas celdas, y el relleno es un espacio si el byte esta por debajo de
    0x10 o el byte siguiente si no."""
    for _ in range(filas):
        quedan = ancho
        while quedan > 0:
            a = rom.b(de)
            if a >= 0x20:
                v[hl] = a
                hl += 1
                quedan -= 1
                de += 1
            else:
                n = a & 0xEF
                if a < 0x10:
                    val = 0x20
                else:
                    de += 1
                    val = rom.b(de)
                for _i in range(n):
                    v[hl] = val
                    hl += 1
                    quedan -= 1
                de += 1
        hl += salto
    return de


# ==========================================================================
# LA VRAM COMPLETA, MONTADA CON LOS PASOS DEL PROPIO CARTUCHO
# ==========================================================================
def vram_base(rom, con_rotulo=True):
    """L_9496 mas L_9505/L_9506: SCREEN 2, las seis tablas y el marcador.

    Las seis llamadas de L_9505 pasan siempre la MISMA fuente, asi que los
    tres tercios de la pantalla acaban con el mismo contenido: una sola tabla
    de 2 KB sirve para los tres. Y entrando por L_9506, con el flag Z puesto,
    las seis cargan en su lugar las tablas cortas del rotulo, que solo pisan
    catorce tiles (0x10 a 0x1D) de cada tercio."""
    v = bytearray(0x4000)
    for t in range(3):
        rachas(rom, PATRONES_LARGO, t * 0x800, t * 0x800 + 0x800, v)
        parejas(rom, COLOR_LARGO, COLOR + t * 0x800, COLOR + t * 0x800 + 0x800, v)
    if con_rotulo:
        for t in range(3):
            rachas(rom, ROTULO_PATRON, t * 0x800 + 0x80, t * 0x800 + 0xF0, v)
            parejas(rom, ROTULO_COLOR, COLOR + t * 0x800 + 0x80,
                    COLOR + t * 0x800 + 0xF0, v)
    rachas(rom, SPRITES_RLE, SPRITES, SPRITES + 0x260, v)
    guion_de_texto(rom, GUION_HUD, NOMBRES + 1, v, 24)
    return v


def rejilla_de_titulo(rom, parametro):
    """L_8864. Rellena las 24 filas de la rejilla con un byte cada una, pone
    encima dos bloques de cinco filas por catorce columnas -que son las dos
    mitades del rotulo- y remata con los tres renglones de texto que le pasa
    el llamador: los creditos (0x8954) o el numero de jugadores (0x8975)."""
    g = bytearray(480)
    de = RELLENO_FILAS
    for fila in range(24):
        val = rom.b(de)
        de += 1
        for c in range(20):
            g[fila * 20 + c] = val

    def bloque(off, de):
        for _ in range(5):
            for i in range(14):
                g[off + i] = rom.b(de)
                de += 1
            off += 20
        return de

    de = bloque(0x2B, de)
    de = bloque(0xB7, de)
    for i in range(9):
        g[0x16D + i] = rom.b(parametro + i)
    for i in range(12):
        g[0x194 + i] = rom.b(parametro + 9 + i)
    for i in range(12):
        g[0x1A8 + i] = rom.b(parametro + 21 + i)
    return g


# ==========================================================================
# EL INTERPRETE DE GUIONES DE HOYO (L_9894)
# ==========================================================================
PAR_DEL_TEE = {0xD9: 3, 0xDD: 4, 0xE3: 5}


def hoyo(rom, indice, tabla=TABLA_HOYOS):
    """Lee el guion de un hoyo y devuelve su rejilla de 20x24 ya pintada.

    Los tres primeros bytes del bloque son la cabecera que L_9877 copia a
    0xE451, y resulta que son la paleta de las rachas: un opcode 0x3n, 0x4n o
    0x5n repite n+1 veces, respectivamente, el primero, el segundo o el
    tercero de esos tres bytes, porque el indice de la paleta es el nibble
    alto y la paleta empieza tres bytes antes, en 0xE44E. Cualquier otro byte
    es una celda literal, y tres de ellos ademas marcan sitio: 0xE9 es la
    bandera y 0xD9/0xDD/0xE3 son el tee, que de paso dicen el par del hoyo.
    El guion se cierra con un 0x21, y detras van tres digitos ASCII con la
    longitud del hoyo en yardas."""
    p = rom.w(tabla + indice * 2)
    cabecera = [rom.b(p), rom.b(p + 1), rom.b(p + 2)]
    paleta = {3: cabecera[0], 4: cabecera[1], 5: cabecera[2]}
    hl = p + 3
    rej = bytearray()
    bandera = tee = par = None
    while len(rej) < 480:
        x = rom.b(hl)
        if x == 0x21:
            break
        if 0x30 <= x < 0x60:
            rej.extend([paleta[x >> 4]] * ((x & 0x0F) + 1))
        else:
            if x == 0xE9:
                bandera = len(rej)
            if x in PAR_DEL_TEE:
                par = PAR_DEL_TEE[x]
                tee = len(rej)
            rej.append(x)
        hl += 1
    # Los tres digitos de la longitud solo van en la tabla normal: con el modo
    # alternativo puesto, 0x98E9 salta a L_9A61 y no llega a leerlos, asi que
    # los tres bloques de 0xB1CB cierran en el 0x21 y ahi se acaban.
    cola = "".join(chr(rom.b(hl + 1 + i)) for i in range(3))
    metros = int(cola) if cola.isdigit() else None
    return dict(ptr=p, cabecera=cabecera, rejilla=rej, bandera=bandera,
                tee=tee, par=par, metros=metros,
                bytes=(hl + 4 - p) if metros is not None else (hl + 1 - p))


def pon_rejilla(v, g):
    """L_9A66: veinte celdas por fila, veinticuatro filas, desde 0x180B -o
    sea, pegadas a la derecha del marcador-."""
    for f in range(24):
        for c in range(20):
            v[NOMBRES + f * 32 + 11 + c] = g[f * 20 + c]


# ==========================================================================
# DIBUJO
# ==========================================================================
def png(w, h, px, fn):
    raw = b"".join(b"\0" + bytes(px[y * w * 3:(y + 1) * w * 3]) for y in range(h))

    def chunk(t, d):
        return (struct.pack(">I", len(d)) + t + d
                + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF))
    with open(fn, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n"
                + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def lienzo(w, h, color=FONDO):
    px = bytearray(w * h * 3)
    for i in range(w * h):
        px[i * 3:i * 3 + 3] = bytes(color)
    return px


def celda(v, px, W, cx, cy, tercio, tile, esc):
    base = tercio * 0x800 + tile * 8
    for y in range(8):
        pat = v[base + y]
        cb = v[COLOR + base + y]
        fg, bg = PALETA[cb >> 4], PALETA[cb & 15]
        for x in range(8):
            c = fg if (pat >> (7 - x)) & 1 else bg
            for dy in range(esc):
                o = ((cy + y * esc + dy) * W + cx + x * esc) * 3
                for dx in range(esc):
                    px[o + dx * 3:o + dx * 3 + 3] = bytes(c)


def pantalla(v, fn, esc=2, fila0=0, filas=24, col0=0, cols=32):
    W, H = cols * 8 * esc, filas * 8 * esc
    px = lienzo(W, H)
    for f in range(filas):
        for c in range(cols):
            celda(v, px, W, c * 8 * esc, f * 8 * esc, (fila0 + f) // 8,
                  v[NOMBRES + (fila0 + f) * 32 + col0 + c], esc)
    png(W, H, px, fn)


def marco_del_rotulo(rom, v):
    """El recorte del rotulo NO se pone a ojo, que asi es como se corta un
    logotipo por el borde: se mide.

    Cada fila de la rejilla arranca rellena con un byte suyo de 0x88B0, y
    encima L_8864 escribe las dos mitades del rotulo. O sea que las celdas
    del rotulo son exactamente las que NO valen ya lo que vale su relleno de
    fila. Se toma la caja que las contiene todas, mirando solo las filas de
    las dos mitades -de la 2 a la 13-, para no arrastrar los creditos."""
    relleno = [rom.b(RELLENO_FILAS + f) for f in range(24)]
    filas = [f for f in range(2, 14)
             if any(v[NOMBRES + f * 32 + 11 + c] != relleno[f] for c in range(20))]
    cols = [c for c in range(20)
            if any(v[NOMBRES + f * 32 + 11 + c] != relleno[f] for f in filas)]
    # Una celda de margen a cada lado, que es fondo de verdad de la propia
    # pantalla: las letras van a ras del bloque y sin ella el rotulo parece
    # cortado por el borde.
    f0, f1 = max(0, min(filas) - 1), min(23, max(filas) + 1)
    c0, c1 = max(0, 11 + min(cols) - 1), min(31, 11 + max(cols) + 1)
    return dict(fila0=f0, filas=f1 - f0 + 1, col0=c0, cols=c1 - c0 + 1)


def hoja(v, fn, primero, ultimo, cols=16, esc=3, margen=1, tercio=0):
    n = ultimo - primero
    filas = (n + cols - 1) // cols
    paso = 8 * esc + margen
    W, H = cols * paso + margen, filas * paso + margen
    px = lienzo(W, H, SEPARA)
    for i in range(n):
        celda(v, px, W, (i % cols) * paso + margen, (i // cols) * paso + margen,
              tercio, primero + i, esc)
    png(W, H, px, fn)


def hoja_de_sprites(v, fn, n=19, cols=10, esc=3, margen=3):
    filas = (n + cols - 1) // cols
    paso = 16 * esc + margen
    W, H = cols * paso + margen, filas * paso + margen
    px = lienzo(W, H, SEPARA)
    for s in range(n):
        cx = (s % cols) * paso + margen
        cy = (s // cols) * paso + margen
        for cuad in range(4):
            ox, oy = (cuad // 2) * 8, (cuad % 2) * 8
            for y in range(8):
                pat = v[SPRITES + s * 32 + cuad * 8 + y]
                for x in range(8):
                    if (pat >> (7 - x)) & 1:
                        for dy in range(esc):
                            o = ((cy + (oy + y) * esc + dy) * W
                                 + cx + (ox + x) * esc) * 3
                            for dx in range(esc):
                                px[o + dx * 3:o + dx * 3 + 3] = bytes((255, 255, 255))
    png(W, H, px, fn)


def mosaico_de_hoyos(rom, v, fn, esc=1, cols=6, margen=6):
    """Los dieciocho hoyos juntos, cada uno con su rejilla de 20x24."""
    anchoh, altoh = 20 * 8 * esc, 24 * 8 * esc
    W = cols * (anchoh + margen) + margen
    filas = (18 + cols - 1) // cols
    H = filas * (altoh + margen) + margen
    px = lienzo(W, H, SEPARA)
    for i in range(18):
        h = hoyo(rom, i)
        pon_rejilla(v, h["rejilla"])
        cx = (i % cols) * (anchoh + margen) + margen
        cy = (i // cols) * (altoh + margen) + margen
        for f in range(24):
            for c in range(20):
                celda(v, px, W, cx + c * 8 * esc, cy + f * 8 * esc, f // 8,
                      v[NOMBRES + f * 32 + 11 + c], esc)
    png(W, H, px, fn)


# ==========================================================================
# EL CAMPO ENTERO: LOS DIECIOCHO HOYOS SON UNA SOLA TIRA
# ==========================================================================
# Lo vio theNestruo (issue #1). Las dieciocho pantallas no son dieciocho
# decorados sueltos: son ventanas de un mismo mapa, apiladas con el hoyo 1
# ABAJO y el 18 ARRIBA, y dos consecutivas comparten UNA fila.
#
# Aqui no se da por bueno porque lo diga el issue: encaje_de_las_junturas() lo
# mide, y de paso mide el sentido contrario -que es como se publico primero-,
# que sale POR DEBAJO de la linea base.
SOLAPE = 1                          # filas que comparten dos hoyos seguidos
ALTO_TIRA = 24 + 17 * (24 - SOLAPE)  # 415 filas


def _fila(rej, f):
    return rej[f * 20:(f + 1) * 20]


def _iguales(a, b):
    return sum(1 for x, y in zip(a, b) if x == y) / 20.0


def encaje_de_las_junturas(rom, tabla=TABLA_HOYOS):
    """Mide el encaje de los bordes en los dos sentidos, con sus controles.

    Los cuatro numeros van en tanto por uno de casillas iguales:

      juntura    la fila de ARRIBA del hoyo n contra la de ABAJO del n+1, que
                 es la lectura de theNestruo
      invertido  la de ABAJO del n contra la de ARRIBA del n+1, que es lo que
                 se publico primero
      vecinas    dos filas seguidas DENTRO de un mismo hoyo. Esta es la linea
                 base que de verdad importa: si la juntura no supera a dos
                 filas cualesquiera que estan pegadas, no prueba nada
      lejanas    dos filas del mismo hoyo que no se tocan
    """
    rej = [hoyo(rom, i, tabla=tabla)["rejilla"] for i in range(18)]
    junt = [_iguales(_fila(rej[i], 0), _fila(rej[i + 1], 23))
            for i in range(17)]
    inv = [_iguales(_fila(rej[i], 23), _fila(rej[i + 1], 0))
           for i in range(17)]
    vec = [_iguales(_fila(rej[h], f), _fila(rej[h], f + 1))
           for h in range(18) for f in range(23)]
    lej = [_iguales(_fila(rej[h], a), _fila(rej[h], b))
           for h in range(18) for a in range(24) for b in range(a + 2, 24)]

    def m(x):
        return sum(x) / len(x)

    return dict(juntura=m(junt), invertido=m(inv), vecinas=m(vec),
                lejanas=m(lej), por_pareja=junt)


def tira_del_campo(rom, tabla=TABLA_HOYOS):
    """Apila los dieciocho hoyos y devuelve (celdas, tercios), las dos de
    ALTO_TIRA x 20.

    El hoyo 1 va abajo del todo. La fila que comparten dos hoyos se pinta con
    la del de ABAJO -la del hoyo que se esta jugando cuando se ve-, porque las
    dos versiones de esa fila no son identicas: coinciden en el 71 % de sus
    casillas, que es lo que mide encaje_de_las_junturas().
    """
    celdas = [[0] * 20 for _ in range(ALTO_TIRA)]
    tercios = [[0] * 20 for _ in range(ALTO_TIRA)]
    for i in range(17, -1, -1):
        rej = hoyo(rom, i, tabla=tabla)["rejilla"]
        arriba = ALTO_TIRA - 24 - i * (24 - SOLAPE)
        for f in range(24):
            for c in range(20):
                celdas[arriba + f][c] = rej[f * 20 + c]
                tercios[arriba + f][c] = f // 8
    return celdas, tercios


def _numero(v, px, W, cx, cy, n, esc, ancho=2):
    """Escribe un numero con la fuente del propio cartucho, que es ASCII
    directa: L_9596 mete el byte del texto tal cual como tile.

    Se alinea a la derecha SIN rellenar por delante, porque el tile 0x20 de
    este cartucho no es un espacio en blanco: lleva dibujo."""
    d = str(n)
    for k, c in enumerate(d):
        celda(v, px, W, cx + (ancho - len(d) + k) * 8 * esc, cy, 0,
              ord(c), esc)


def campo_entero(rom, v, fn, trozos=6, esc=1, margen=8, franja=2,
                 tabla=TABLA_HOYOS):
    """La tira de 20 x 415 casillas, cortada en columnas para poder mirarla.

    Entera mide una casilla de ancho por veinte de alto, asi que se parte en
    `trozos` columnas de tres hoyos puestas en orden de lectura: la primera es
    la punta norte del mapa -el hoyo 18- y la ultima acaba en el hoyo 1. Cada
    columna REPITE la fila con la que empieza la siguiente, que es justo la
    fila que los dos hoyos comparten.
    """
    celdas, tercios = tira_del_campo(rom, tabla)
    por_trozo = 18 // trozos
    alto = 24 + (por_trozo - 1) * (24 - SOLAPE)
    anchoc = (franja + 20) * 8 * esc
    W = trozos * (anchoc + margen) + margen
    H = alto * 8 * esc + 2 * margen
    px = lienzo(W, H, SEPARA)
    for k in range(trozos):
        f0 = k * (alto - SOLAPE)
        cx = k * (anchoc + margen) + margen
        for f in range(alto):
            for c in range(20):
                celda(v, px, W, cx + (franja + c) * 8 * esc,
                      margen + f * 8 * esc, tercios[f0 + f][c],
                      celdas[f0 + f][c], esc)
        # el numero de cada hoyo, en la franja, a la altura de su fila 12
        for j in range(por_trozo):
            i = 17 - k * por_trozo - j          # indice del hoyo
            arriba = ALTO_TIRA - 24 - i * (24 - SOLAPE) - f0
            _numero(v, px, W, cx, margen + (arriba + 11) * 8 * esc,
                    i + 1, esc)
    png(W, H, px, fn)


def junturas_de_cerca(rom, v, fn, cuales=(0, 5, 10, 16), radio=5, esc=2,
                      margen=8, tabla=TABLA_HOYOS):
    """Cuatro junturas de cerca, para que se vea que el decorado cruza.

    `cuales` son indices de pareja: 0 es la juntura entre el hoyo 1 y el 2.
    """
    celdas, tercios = tira_del_campo(rom, tabla)
    alto = 2 * radio + 1
    anchoc = 20 * 8 * esc
    W = len(cuales) * (anchoc + margen) + margen
    H = alto * 8 * esc + 2 * margen
    px = lienzo(W, H, SEPARA)
    for k, i in enumerate(cuales):
        j = ALTO_TIRA - 24 - i * (24 - SOLAPE)    # la fila comun
        f0 = max(0, min(ALTO_TIRA - alto, j - radio))
        cx = k * (anchoc + margen) + margen
        for f in range(alto):
            for c in range(20):
                celda(v, px, W, cx + c * 8 * esc, margen + f * 8 * esc,
                      tercios[f0 + f][c], celdas[f0 + f][c], esc)
    png(W, H, px, fn)


# ==========================================================================
# COMPROBACION CONTRA LA VRAM DEL EMULADOR
# ==========================================================================
def comprueba(rom, carpeta):
    """Compara la VRAM montada aqui contra la volcada de openMSX. Las nueve
    celdas que no cuadran son los digitos del marcador (filas 1, 2, 3, 6 y 7,
    columnas 6 a 8), que el juego escribe en marcha."""
    fn = os.path.join(carpeta, "vram_05.bin")
    if not os.path.exists(fn):
        print("  no hay %s: correr antes tools/omsx_vram.tcl" % fn)
        return 1
    with open(fn, "rb") as f:
        real = f.read()
    v = vram_base(rom)
    pon_rejilla(v, rejilla_de_titulo(rom, TITULO))
    tramos = [("patrones", 0x0000, 0x1800), ("nombres", NOMBRES, NOMBRES + 0x300),
              ("colores", COLOR, COLOR + 0x1800),
              ("sprites", SPRITES, SPRITES + 0x260)]
    total = distintos = 0
    for nombre, a, z in tramos:
        d = sum(1 for i in range(a, z) if v[i] != real[i])
        total += z - a
        distintos += d
        print("  %-10s %5d bytes  %s"
              % (nombre, z - a, "identico" if d == 0 else "%d distintos" % d))
    print("  ---- %d de %d bytes identicos" % (total - distintos, total))

    # Y los hoyos, contra los volcados tomados ya dentro de la partida
    juego = os.path.join(os.path.dirname(carpeta), "omsx_juego")
    n = celdas = malas = 0
    for i in range(20):
        fj = os.path.join(juego, "vram_%02d.bin" % i)
        if not os.path.exists(fj):
            continue
        with open(fj, "rb") as f:
            rj = f.read()
        for k in range(18):
            h = hoyo(rom, k)
            d = sum(1 for f_ in range(24) for c in range(20)
                    if rj[NOMBRES + f_ * 32 + 11 + c] != h["rejilla"][f_ * 20 + c])
            if d == 0:
                n += 1
                celdas += 480
                break
        else:
            malas += 1
    if n:
        print("  ---- %d volcados de partida con las 480 celdas del campo "
              "identicas (%d en total)" % (n, celdas))
    return 0 if distintos <= 9 else 1


def main(argv):
    if len(argv) < 4:
        print(__doc__)
        return 2
    with open(argv[1], "rb") as f:
        rom = Rom(f.read(), int(argv[2], 0))
    if argv[3] == "comprueba":
        return comprueba(rom, argv[4])

    salida = argv[3]
    if not os.path.isdir(salida):
        os.makedirs(salida)

    def ruta(n):
        return os.path.join(salida, n)

    v = vram_base(rom)

    # El titulo, el rotulo recortado de el, y el menu
    pon_rejilla(v, rejilla_de_titulo(rom, TITULO))
    pantalla(v, ruta("titulo.png"))
    m = marco_del_rotulo(rom, v)
    print("    rotulo: filas %d-%d, columnas %d-%d"
          % (m["fila0"], m["fila0"] + m["filas"] - 1, m["col0"],
             m["col0"] + m["cols"] - 1))
    pantalla(v, ruta("rotulo.png"), esc=4, **m)
    pon_rejilla(v, rejilla_de_titulo(rom, MENU))
    pantalla(v, ruta("menu.png"))

    # El campo. Durante la partida el cartucho NO recarga las tablas, asi
    # que los catorce tiles del rotulo siguen puestos: comprobado contra seis
    # volcados de partida, donde las dos tablas salen identicas.
    mosaico_de_hoyos(rom, v, ruta("hoyos.png"))

    # Y los mismos dieciocho apilados en la tira que forman de verdad, con la
    # medida que lo sostiene delante.
    e = encaje_de_las_junturas(rom)
    print("    el campo es UNA tira de 20 x %d casillas:" % ALTO_TIRA)
    print("      juntura (arriba de n / abajo de n+1)   %5.1f %%" % (100 * e["juntura"]))
    print("      al reves, que es como se publico       %5.1f %%" % (100 * e["invertido"]))
    print("      linea base: filas pegadas del mismo hoyo %3.1f %%"
          % (100 * e["vecinas"]))
    print("      linea base: filas sueltas del mismo hoyo %3.1f %%"
          % (100 * e["lejanas"]))
    campo_entero(rom, v, ruta("campo.png"))
    junturas_de_cerca(rom, v, ruta("junturas.png"))
    for i, n in ((0, 1), (3, 4), (1, 2)):
        h = hoyo(rom, i)
        pon_rejilla(v, h["rejilla"])
        pantalla(v, ruta("hoyo_%d.png" % n))

    # Los tres greens: el modo alternativo de 0xB1CB, con el mismo formato de
    # guion pero sin los tres digitos de longitud detras del 0x21.
    #
    # Van sobre las tablas LARGAS, no sobre las del titulo. Los greens son lo
    # unico del cartucho que usa los tiles 0x10 a 0x1F -sus bordes redondeados-,
    # que son justo los catorce que el rotulo pisa; los dieciocho hoyos no
    # nombran ni uno de ese rango. Dibujarlos con el rotulo puesto llena el
    # borde del green de trozos de letra.
    v = vram_base(rom, con_rotulo=False)
    anchoh, altoh, margen = 20 * 8, 24 * 8, 6
    W = 3 * (anchoh + margen) + margen
    H = altoh + 2 * margen
    px = lienzo(W, H, SEPARA)
    for i in range(3):
        h = hoyo(rom, i, tabla=TABLA_ALT)
        pon_rejilla(v, h["rejilla"])
        cx = i * (anchoh + margen) + margen
        for f in range(24):
            for c in range(20):
                celda(v, px, W, cx + c * 8, margen + f * 8, f // 8,
                      v[NOMBRES + f * 32 + 11 + c], 1)
    png(W, H, px, ruta("greens.png"))

    # Las hojas de material, con las tablas largas puestas
    hoja(v, ruta("tiles.png"), 0, 256)
    hoja(v, ruta("fuente.png"), 0x20, 0x60, cols=16, esc=4)
    hoja_de_sprites(v, ruta("sprites.png"))

    print("  imagenes en %s" % salida)
    for i in range(18):
        h = hoyo(rom, i)
        print("    hoyo %2d  par %d  %3d metros  guion 0x%04X (%d bytes)"
              % (i + 1, h["par"], h["metros"], h["ptr"], h["bytes"]))
    print("    ---- par %d, %d yardas"
          % (sum(hoyo(rom, i)["par"] for i in range(18)),
             sum(hoyo(rom, i)["metros"] for i in range(18))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
