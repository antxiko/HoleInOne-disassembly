#!/usr/bin/env python3
"""Abre un .cas de MSX y saca sus bloques.

Hace falta para la cinta *Hole In One Extension Course* (1985), que es la otra
mitad del issue #2 de theNestruo: los campos que se cargan con BLOAD"CAS:" y se
juegan con CALL GOLF.

EL FORMATO .cas, que no es la cinta sino su transcripcion a fichero:

    Cada bloque va precedido por ocho bytes de sincronismo,
    1F A6 DE BA CC 13 7D 74, alineados a multiplo de 8.

    Un bloque de CABECERA son 16 bytes: diez iguales que dicen el tipo
    -0xD0 binario, 0xD3 BASIC tokenizado, 0xEA ASCII- y seis con el nombre.

    Detras va el bloque de DATOS. Para un binario, sus seis primeros bytes son
    la direccion de carga, la final y la de ejecucion, y lo que sigue es el
    contenido. Un ASCII es texto tal cual, en trozos de 256 bytes rellenados
    con 0x1A al final.

Uso:
    cinta.py <fichero.cas>                    lista lo que hay dentro
    cinta.py <fichero.cas> <carpeta>          y lo escribe
"""
import os
import sys

SINCRO = bytes([0x1F, 0xA6, 0xDE, 0xBA, 0xCC, 0x13, 0x7D, 0x74])
TIPOS = {0xD0: "binario", 0xD3: "basic", 0xEA: "ascii"}


def bloques(datos):
    """Devuelve la lista de (posicion, cuerpo) de cada bloque."""
    pos = []
    i = datos.find(SINCRO)
    while i >= 0:
        pos.append(i)
        i = datos.find(SINCRO, i + 1)
    salida = []
    for k, p in enumerate(pos):
        ini = p + len(SINCRO)
        fin = pos[k + 1] if k + 1 < len(pos) else len(datos)
        salida.append((p, datos[ini:fin]))
    return salida


def ficheros(datos):
    """Empareja cada cabecera con su bloque de datos.

    Devuelve una lista de dict con tipo, nombre y contenido; y para los
    binarios, ademas, carga, fin y ejecucion.
    """
    bs = bloques(datos)
    salida = []
    k = 0
    while k < len(bs):
        _, cuerpo = bs[k]
        cab = cuerpo[:10]
        if len(cab) == 10 and len(set(cab)) == 1 and cab[0] in TIPOS:
            tipo = TIPOS[cab[0]]
            nombre = cuerpo[10:16].decode("ascii", "replace").rstrip()
            cont = bs[k + 1][1] if k + 1 < len(bs) else b""
            f = dict(tipo=tipo, nombre=nombre, crudo=cont)
            if tipo == "binario" and len(cont) >= 6:
                f["carga"] = cont[0] | (cont[1] << 8)
                f["fin"] = cont[2] | (cont[3] << 8)
                f["ejecuta"] = cont[4] | (cont[5] << 8)
                f["datos"] = cont[6:6 + (f["fin"] - f["carga"] + 1)]
            elif tipo == "ascii":
                # texto en trozos de 256, rellenado con 0x1A
                t = cont.split(b"\x1a")[0]
                f["texto"] = t.decode("ascii", "replace")
                f["datos"] = t
            else:
                f["datos"] = cont
            salida.append(f)
            k += 2
        else:
            k += 1
    return salida


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    with open(argv[1], "rb") as f:
        datos = f.read()
    fs = ficheros(datos)
    print("  %s: %d bytes, %d ficheros" % (os.path.basename(argv[1]),
                                           len(datos), len(fs)))
    for f in fs:
        if f["tipo"] == "binario":
            print("    %-8s %-8s 0x%04X-0x%04X, arranca en 0x%04X  "
                  "(%d bytes)" % (f["nombre"], f["tipo"], f["carga"],
                                  f["fin"], f["ejecuta"], len(f["datos"])))
        else:
            print("    %-8s %-8s %d bytes" % (f["nombre"], f["tipo"],
                                              len(f["datos"])))
    if len(argv) > 2:
        carpeta = argv[2]
        if not os.path.isdir(carpeta):
            os.makedirs(carpeta)
        for f in fs:
            ext = ".bin" if f["tipo"] == "binario" else ".txt"
            ruta = os.path.join(carpeta, f["nombre"] + ext)
            with open(ruta, "wb") as g:
                g.write(f["datos"])
            print("    -> %s" % ruta)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
