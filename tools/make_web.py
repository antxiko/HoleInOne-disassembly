#!/usr/bin/env python3
"""Genera la portada de la web de Hole in One, en los dos idiomas.

El diseno es el compartido por la serie (tools/estilo_web.py) y la pagina sale
autocontenida, con las imagenes embebidas como data URI.

Las imagenes NO son ilustraciones: las dibuja tools/graficos.py a partir de los
propios bytes de la ROM, ejecutando en Python los mismos descompresores y los
mismos interpretes de guion que corre el Z80, y estan comprobadas byte a byte
contra la VRAM de openMSX. Ninguna se ha retocado.

La unica captura de pantalla es call_golf.png, y esta ahi porque lo que ensena
es el cartucho corriendo con un campo que no esta en su ROM: la saca
tools/omsx_call_golf.tcl de openMSX.

Uso: make_web.py <docs/imagenes> <salida.html> <idioma>
"""
import base64
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from estilo_web import ESTILO                                   # noqa: E402

# Las cifras salen de contar sobre el listado generado, no de escribirlas a
# ojo: 16384 = 6065 + 10319, que es lo que imprime tools/presupuesto.py con
# `make sanity`. RUTINAS son los bloques de codigo que cuenta tools/densidad.py.
# HOYOS, PAR y METROS salen de decodificar los dieciocho guiones de campo con
# tools/graficos.py: el par lo dice el tile del tee y los metros los tres
# digitos ASCII que cierran cada guion.
CODIGO = 6065
DATOS = 10319
RUTINAS = 358
HOYOS = 18
PAR = 72
METROS = 6430

# El campo no son dieciocho decorados sueltos sino UNA tira de 20 x 415
# casillas. Lo vio theNestruo (issue #1) y lo mide
# tools/graficos.py:encaje_de_las_junturas(), que imprime estos cuatro numeros
# al correr `make web`. Van en % de casillas iguales de las veinte de una fila,
# y tests/test_campo_continuo.py comprueba que siguen siendo los del binario.
ALTO_TIRA = 415
JUNTURA = 70.9        # arriba del hoyo n contra abajo del n+1: la lectura buena
JUNTURA_INV = 35.9    # al reves, que es como se publico primero
BASE_PEGADAS = 41.6   # dos filas pegadas dentro de un mismo hoyo: la linea base
BASE_SUELTAS = 21.0   # dos filas sueltas del mismo hoyo


def mil(n, idioma):
    return f"{n:,}".replace(",", "." if idioma == "es" else ",")


TXT = {
    "es": dict(
        titulo="Hole in One — desensamblado comentado",
        aviso="<b>Aquí no hay ninguna ilustración.</b> El rótulo, "
              "el marcador y <b>los dieciocho hoyos</b> están <b>dibujados "
              "desde los bytes de la ROM</b>, ejecutando en Python los mismos "
              "descompresores y el mismo intérprete de guiones que corre el "
              "Z80, y comprobados contra la VRAM del emulador: <b>13.655 de "
              "13.664 bytes idénticos</b> —los nueve que bailan son los "
              "dígitos del marcador, que el juego escribe en marcha— y "
              "<b>las 480 celdas de cada hoyo clavadas</b> en seis volcados "
              "de partida. La única captura de pantalla de esta página es la "
              "de <code>CALL GOLF</code>, porque ahí lo que se enseña es "
              "justamente <b>el cartucho corriendo</b>. El listado y las cifras "
              "salen del binario y se reproducen con <code>make</code>.",
        claim="Un campo de dieciocho hoyos, par 72 y 6.430 metros, metido en "
              "16 KB: cada hoyo cabe en unos trescientos bytes porque declara "
              "tres materiales en su cabecera y luego pinta con ellos, la "
              "tabla de patrones se guarda una vez y sirve para los tres "
              "tercios de la pantalla, y el rótulo del título se cuela en "
              "catorce tiles que se cargan encima.",
        ficha=["HAL Laboratory · <b>© HAL 1984</b>",
               "Cartucho de <b>16 KB</b>",
               "MSX1 · <b>página 2</b>", "Volcado <b>14311cc2…</b>"],
        nav=[("#numbers", "Las cifras"), ("#findings", "Hallazgos"),
             ("#screens", "Lo que dibuja")],
        docnav=[("EMPEZAR.html", "Empezar"), ("EL-JUEGO.html", "El juego"),
                ("EL-CARTUCHO.html", "El cartucho"),
                ("EL-CODIGO.html", "El código"),
                ("HALLAZGOS.html", "Hallazgos"),
                ("EN-EL-EMULADOR.html", "En el emulador"),
                ("PREGUNTAS-ABIERTAS.html", "Preguntas abiertas")],
        otro=("../", "In English"),
        h_num="El cartucho en cifras", h_find="Lo que apareció al desmontarlo",
        h_scr="Lo que el cartucho dibuja",
        cifras=[("100 %", "del binario explicado"),
                (str(RUTINAS), "rutinas identificadas"),
                (str(HOYOS), "hoyos, par %d, %s m" % (PAR, mil(METROS, "es"))),
                (mil(CODIGO, "es"), "bytes de código"),
                (mil(DATOS, "es"), "bytes de datos"),
                ("0", "bytes sin identificar")],
        nota_scr="Debajo de cada imagen está de dónde sale y qué se está "
                 "viendo.",
        pie_leg="Esto es trabajo de documentación y preservación: el código y "
                "los gráficos siguen siendo de sus autores y de HAL "
                "Laboratory, y la imagen del cartucho no se distribuye.",
    ),
    "en": dict(
        titulo="Hole in One — a commented disassembly",
        aviso="<b>There is not one illustration here.</b> The "
              "wordmark, the scoreboard and <b>all eighteen holes</b> are "
              "<b>drawn from the bytes of the ROM</b>, by running in Python "
              "the same decompressors and the same script interpreter the Z80 "
              "runs, and checked against the emulator's VRAM: <b>13,655 of "
              "13,664 bytes identical</b> — the nine that differ are the "
              "scoreboard digits, which the game writes as it plays — and "
              "<b>all 480 cells of every hole exact</b> across six in-game "
              "dumps. The one screen capture on this page is the "
              "<code>CALL GOLF</code> one, because what it shows is precisely "
              "<b>the cartridge running</b>. The listing and the numbers come "
              "from the binary and are reproducible with <code>make</code>.",
        claim="An eighteen-hole course, par 72 and 6,430 metres, inside "
              "16 KB: each hole fits in some three hundred bytes because it "
              "declares three materials in its header and then paints with "
              "them, the pattern table is stored once and serves all three "
              "thirds of the screen, and the title's wordmark sneaks in as "
              "fourteen tiles loaded on top.",
        ficha=["HAL Laboratory · <b>© HAL 1984</b>",
               "A <b>16 KB</b> cartridge",
               "MSX1 · <b>page 2</b>", "Dump <b>14311cc2…</b>"],
        nav=[("#numbers", "The numbers"), ("#findings", "What turned up"),
             ("#screens", "What it draws")],
        docnav=[("GETTING-STARTED.html", "Getting started"),
                ("THE-GAME.html", "The game"),
                ("THE-CARTRIDGE.html", "The cartridge"),
                ("THE-CODE.html", "The code"),
                ("FINDINGS.html", "Findings"),
                ("IN-THE-EMULATOR.html", "In the emulator"),
                ("OPEN-QUESTIONS.html", "Open questions")],
        otro=("es/", "En castellano"),
        h_num="The cartridge in numbers",
        h_find="What turned up when we took it apart",
        h_scr="What the cartridge draws",
        cifras=[("100%", "of the binary explained"),
                (str(RUTINAS), "routines identified"),
                (str(HOYOS), "holes, par %d, %s m" % (PAR, mil(METROS, "en"))),
                (mil(CODIGO, "en"), "bytes of code"),
                (mil(DATOS, "en"), "bytes of data"),
                ("0", "bytes unidentified")],
        nota_scr="Under each picture is where it comes from and what is on it.",
        pie_leg="This is documentation and preservation work: the code and "
                "artwork still belong to their authors and to HAL Laboratory, "
                "and the cartridge image is not distributed.",
    ),
}

HALLAZGOS = {
    "es": [
        ("Los dieciocho hoyos son un solo mapa, y se apilan de abajo arriba",
         "<p>Las dieciocho pantallas no son dieciocho decorados sueltos: son "
         "<b>ventanas de un mismo campo</b> de 20 × %d casillas. El hoyo 1 "
         "está en el extremo sur, el 18 en el norte, y dos hoyos seguidos "
         "<b>comparten una fila</b>: la de arriba del hoyo <i>n</i> es la de "
         "abajo del <i>n</i>+1. Por eso el lago con el que acaba el hoyo 1 "
         "está al pie del 2, y el mar que corona el 2 es el que baña el 3.</p>"
         "<p>Lo vio <b>theNestruo</b>. Aquí está medido: la fila que comparten "
         "coincide en el <b>%.1f %%</b> de sus veinte casillas, frente al "
         "<b>%.1f %%</b> de dos filas pegadas cualesquiera dentro de un mismo "
         "hoyo —que es la línea base que hay que superar— y al %.1f %% de dos "
         "filas sueltas. Las diecisiete junturas la superan, una a una. Y el "
         "solape es de <b>una fila exacta</b>: probando de una a seis, la de "
         "una gana en las diecisiete parejas.</p>"
         "<p>Apilado <b>al revés</b> —el hoyo 2 debajo del 1, que es como se "
         "publicó aquí primero— da el <b>%.1f %%</b>: por debajo de la línea "
         "base. Lo que fallaba era la medida, no el mapa.</p>"
         "<p>En el guión de un hoyo no hay ni una coordenada: la continuidad "
         "está <b>dibujada</b>, no calculada. Y el sentido lo dice el propio "
         "juego, porque los dieciocho tees caen en las filas de arriba y las "
         "dieciocho banderas en las de abajo: cada hoyo se juega de norte a "
         "sur, y el campo se recorre de sur a norte.</p>"
         % (ALTO_TIRA, JUNTURA, BASE_PEGADAS, BASE_SUELTAS, JUNTURA_INV)),
        ("Cada hoyo declara sus tres materiales y luego pinta con ellos",
         "<p>Un hoyo entero ocupa unos trescientos bytes, y el truco está en "
         "los <b>tres primeros</b>. El cartucho los copia a 0xE451 y ahí se "
         "quedan: son la paleta del hoyo. Después, en el guión, un byte "
         "<code>0x3n</code>, <code>0x4n</code> o <code>0x5n</code> repite "
         "<i>n</i>+1 veces el primero, el segundo o el tercero de esos "
         "materiales.</p>"
         "<p>Lo que engancha las dos cosas es una cuenta de tres. El índice de "
         "la paleta es el <b>nibble alto</b> del opcode, y la tabla empieza en "
         "0xE44E —tres bytes antes de la cabecera—, justo para que el 3, el 4 "
         "y el 5 caigan encima de ella. Así que <b>no hay tabla de paleta</b>: "
         "hay una resta que hace que la cabecera del hoyo <i>sea</i> la "
         "paleta.</p>"),
        ("Los tres tercios de la pantalla salen de una sola tabla",
         "<p>El SCREEN 2 del MSX son tres tercios independientes, y para que "
         "los tres tengan lo mismo hay que escribirlo tres veces. 0x9505 hace "
         "las seis llamadas —tres de patrones y tres de color— pero "
         "<b>0x9834 vuelve a poner <code>DE=0xB324</code> en cada una</b>, así "
         "que las tres descomprimen la misma fuente.</p>"
         "<p>Salen 2 KB de cartucho por 6 KB de tabla, y lo mismo con el "
         "color. La tabla de patrones entera del juego cabe en <b>1.613 "
         "bytes</b> comprimidos.</p>"),
        ("El rótulo se carga entrando a mitad de una instrucción",
         "<p>0x9505 es un <code>or 0AFh</code>, o sea los dos bytes "
         "<code>F6 AF</code>: llamando ahí, el flag Z se va a cero y las seis "
         "llamadas de detrás cargan las tablas largas. Pero 0x8829 llama a "
         "<b>0x9506</b>, que es el <b>segundo byte de esa misma "
         "instrucción</b>, y <code>0xAF</code> por su cuenta es "
         "<code>xor a</code>: entrar por ahí ejecuta el operando, pone A a "
         "cero y <b>levanta Z</b>, y entonces las seis cargan dos tablas "
         "cortas que sólo pisan <b>los tiles 0x10 a 0x1D</b> de cada "
         "tercio.</p>"
         "<p>Esos catorce tiles son las letras de HOLE IN ONE. El resto de la "
         "pantalla —el fondo a rayas, los créditos— se monta con la misma "
         "rejilla de 20×24 que usa el campo.</p>"),
        ("Las dos tablas del rótulo se pasan ocho bytes, y no pasa nada",
         "<p>Los dos descompresores paran cuando el <b>puntero de VRAM</b> "
         "llega a su tope, no cuando se acaba la fuente. Y las dos tablas del "
         "rótulo se quedan cortas: dan 104 de los 112 bytes que hay que "
         "escribir.</p>"
         "<p>Así que siguen leyendo. Los ocho últimos bytes del tile 0x1D "
         "salen de la <b>cabecera de la tabla de color</b> que viene detrás, y "
         "los de la de color, del <b>principio del código</b> de 0xBE0D. Los "
         "dieciséis bytes están así en la VRAM del emulador. Sale gratis "
         "porque el tile 0x1D no lo nombra nadie: las dos mitades del rótulo "
         "sólo llegan al 0x1C.</p>"),
        ("El par y la longitud van escondidos en el mapa",
         "<p>No hay una tabla con la ficha de los hoyos. El <b>par</b> lo dice "
         "el propio tile que dibuja el tee: 0xD9 es un par 3, 0xDD un par 4 y "
         "0xE3 un par 5, y de paso el intérprete apunta dónde está para "
         "colocar la bola. La <b>longitud</b> son tres dígitos ASCII pegados "
         "detrás del <code>0x21</code> que cierra el mapa, y el marcador los "
         "escribe tal cual con su «m» al lado.</p>"
         "<p>Sumados los dieciocho, el campo da <b>par 72 y 6.430 metros</b>, "
         "con cuatro pares 3, diez pares 4 y cuatro pares 5. Un campo de "
         "campeonato, y ni un byte gastado en decirlo.</p>"),
        ("El marcador cabe en diez columnas, y el campo entra por la once",
         "<p>0x9571 escribe <b>diez celdas por fila</b> y salta veintidós para "
         "caer en la siguiente, veinticuatro veces: eso deja el panel de TOP, "
         "SHOTS, HOLE, PAR, POWER, CURVE y CLUB ocupando las columnas 1 a 10 "
         "de la pantalla.</p>"
         "<p>El campo entra justo detrás. 0x9A66 vuelca las 480 celdas del "
         "hoyo en veinte columnas por veinticuatro filas <b>desde 0x180B</b>, "
         "que es la columna 11. Las dos mitades no se pisan nunca porque "
         "ninguna se dibuja centrada: cada una sabe su ancho.</p>"),
    ],
    "en": [
        ("The eighteen holes are one single map, stacked bottom to top",
         "<p>The eighteen screens are not eighteen separate backdrops: they "
         "are <b>windows onto one course</b> of 20 × %d cells. Hole 1 is the "
         "southern end, hole 18 the northern one, and two consecutive holes "
         "<b>share one row</b>: the top row of hole <i>n</i> is the bottom row "
         "of hole <i>n</i>+1. That is why the lake hole 1 ends in sits at the "
         "foot of hole 2, and the sea crowning hole 2 is the one washing "
         "hole 3.</p>"
         "<p><b>theNestruo</b> spotted this. Here it is measured: the shared "
         "row matches on <b>%.1f %%</b> of its twenty cells, against "
         "<b>%.1f %%</b> for any two adjacent rows <i>within</i> a single hole "
         "— the baseline it has to beat — and %.1f %% for two rows that do not "
         "touch. All seventeen joins beat it, one by one. And the overlap is "
         "<b>exactly one row</b>: trying one through six, one wins in all "
         "seventeen pairs.</p>"
         "<p>Stacked <b>the other way round</b> — hole 2 below hole 1, which "
         "is how this site had it first — gives <b>%.1f %%</b>: below the "
         "baseline. What was wrong was the measurement, not the map.</p>"
         "<p>There is not a single coordinate in a hole's script: the "
         "continuity is <b>drawn</b>, not computed. And the game itself gives "
         "the direction, because all eighteen tees sit in the top rows and all "
         "eighteen flags in the bottom ones: every hole is played north to "
         "south, and the course is walked south to north.</p>"
         % (ALTO_TIRA, JUNTURA, BASE_PEGADAS, BASE_SUELTAS, JUNTURA_INV)),
        ("Every hole declares its three materials and then paints with them",
         "<p>A whole hole takes some three hundred bytes, and the trick is in "
         "the <b>first three</b>. The cartridge copies them to 0xE451 and "
         "there they stay: they are the hole's palette. Then, in the script, a "
         "<code>0x3n</code>, <code>0x4n</code> or <code>0x5n</code> byte "
         "repeats the first, second or third of those materials <i>n</i>+1 "
         "times.</p>"
         "<p>What links the two is a subtraction of three. The palette index "
         "is the opcode's <b>high nibble</b>, and the table starts at 0xE44E "
         "— three bytes before the header — exactly so that 3, 4 and 5 land on "
         "it. So <b>there is no palette table</b>: there is an offset that "
         "makes the hole's header <i>be</i> the palette.</p>"),
        ("The screen's three thirds come from a single table",
         "<p>The MSX's SCREEN 2 is three independent thirds, and for all three "
         "to hold the same thing you have to write it three times. 0x9505 "
         "makes the six calls — three of patterns and three of colour — but "
         "<b>0x9834 sets <code>DE=0xB324</code> again on every one</b>, so all "
         "three decompress the same source.</p>"
         "<p>That is 2 KB of cartridge for 6 KB of table, and the same for the "
         "colour. The game's entire pattern table fits in <b>1,613 "
         "compressed bytes</b>.</p>"),
        ("The wordmark is loaded by entering halfway into an instruction",
         "<p>0x9505 is an <code>or 0AFh</code>, that is, the two bytes "
         "<code>F6 AF</code>: call there and the Z flag goes clear, and the "
         "six calls behind it load the long tables. But 0x8829 calls "
         "<b>0x9506</b>, the <b>second byte of that same instruction</b>, and "
         "<code>0xAF</code> on its own is <code>xor a</code>: entering there "
         "runs the operand, zeroes A and <b>sets Z</b>, and then the six load "
         "two short tables that only touch <b>tiles 0x10 to 0x1D</b> of each "
         "third.</p>"
         "<p>Those fourteen tiles are the letters of HOLE IN ONE. The rest of "
         "the screen — the striped background, the credits — is built with the "
         "same 20×24 grid the course uses.</p>"),
        ("The wordmark's two tables run eight bytes short, and it does not matter",
         "<p>Both decompressors stop when the <b>VRAM pointer</b> reaches its "
         "limit, not when the source runs out. And the wordmark's two tables "
         "fall short: they give 104 of the 112 bytes that have to be "
         "written.</p>"
         "<p>So they keep reading. The last eight bytes of tile 0x1D come from "
         "the <b>header of the colour table</b> that follows, and the colour "
         "table's own come from the <b>start of the code</b> at 0xBE0D. All "
         "sixteen bytes sit like that in the emulator's VRAM. It is free "
         "because nothing names tile 0x1D: the wordmark's two halves only "
         "reach 0x1C.</p>"),
        ("Par and length are hidden inside the map",
         "<p>There is no table with the holes' details. The <b>par</b> is told "
         "by the very tile that draws the tee: 0xD9 is a par 3, 0xDD a par 4 "
         "and 0xE3 a par 5, and on the way past the interpreter notes where it "
         "is so it can place the ball. The <b>length</b> is three ASCII digits "
         "stuck right behind the <code>0x21</code> that closes the map, and "
         "the scoreboard writes them out as they are with an 'm' beside "
         "them.</p>"
         "<p>Added up, the eighteen give a course of <b>par 72 and 6,430 "
         "metres</b>, with four par 3s, ten par 4s and four par 5s. A "
         "championship layout, and not one byte spent saying so.</p>"),
        ("The scoreboard fits in ten columns, and the course starts at the eleventh",
         "<p>0x9571 writes <b>ten cells per row</b> and skips twenty-two to "
         "land on the next, twenty-four times over: that leaves the TOP, "
         "SHOTS, HOLE, PAR, POWER, CURVE and CLUB panel filling columns 1 to "
         "10 of the screen.</p>"
         "<p>The course comes in right behind it. 0x9A66 dumps the hole's 480 "
         "cells as twenty columns by twenty-four rows <b>from 0x180B</b>, "
         "which is column 11. The two halves never collide because neither is "
         "drawn centred: each one knows its own width.</p>"),
    ],
}

GALERIA = [
    ("campo.png",
     "<b>El campo entero</b>: los dieciocho hoyos apilados en la tira de "
     "20 × %d casillas que forman de verdad, con el 1 abajo del todo y el 18 "
     "arriba. Está cortado en seis columnas de tres hoyos porque entero mide "
     "una casilla de ancho por veinte de alto; cada columna sigue por arriba "
     "de la de su derecha, y la fila con la que empieza cada una es la misma "
     "con la que acaba la anterior. Los números son los del hoyo, escritos con "
     "la fuente del propio cartucho. El río, el mar y el desierto cruzan las "
     "junturas sin cortarse: el campo es <b>una isla</b>" % ALTO_TIRA,
     "<b>The whole course</b>: the eighteen holes stacked into the 20 × %d "
     "cell strip they really form, hole 1 at the very bottom and hole 18 at "
     "the top. It is cut into six columns of three holes because in one piece "
     "it is one cell wide for every twenty tall; each column continues above "
     "the one to its right, and the row each starts on is the row the previous "
     "one ended on. The numbers are the hole numbers, written in the "
     "cartridge's own font. River, sea and desert cross the joins uncut: the "
     "course is <b>an island</b>" % ALTO_TIRA),
    ("junturas.png",
     "Cuatro junturas de cerca —hoyos 1/2, 6/7, 11/12 y 17/18—, cinco filas a "
     "cada lado de la que comparten. El lago, la arena y la orilla siguen de "
     "un hoyo al otro sin un salto. La juntura de los hoyos 6 y 7 es la más "
     "floja de las diecisiete y aun así el desierto cruza entero",
     "Four joins up close — holes 1/2, 6/7, 11/12 and 17/18 — five rows either "
     "side of the row they share. Lake, sand and shoreline carry from one hole "
     "to the next without a jump. The join between holes 6 and 7 is the "
     "weakest of the seventeen and the desert still crosses it whole"),
    ("cinta_south.png",
     "<b>SOUTH</b>, el primero de los tres campos de la cinta <i>Hole In One "
     "Extension Course</i> (HAL, 1985). Par 72 y 6.147 metros, dieciocho hoyos "
     "que <b>no están en el cartucho</b>: se cargan en RAM desde la cinta y se "
     "juegan con <code>CALL GOLF</code>. Dibujados con el mismo intérprete y "
     "los mismos tiles que los del cartucho, porque es el mismo formato",
     "<b>SOUTH</b>, the first of the three courses on the <i>Hole In One "
     "Extension Course</i> tape (HAL, 1985). Par 72 and 6,147 metres, eighteen "
     "holes that are <b>not in the cartridge</b>: they load into RAM from tape "
     "and are played with <code>CALL GOLF</code>. Drawn with the same "
     "interpreter and the same tiles as the cartridge's, because it is the "
     "same format"),
    ("cinta_south_tira.png",
     "Y SOUTH también es <b>una sola tira</b>, apilado de sur a norte igual que "
     "el del cartucho: la costa y el desierto cruzan las junturas sin cortarse. "
     "Su fila compartida coincide en el <b>72,6 %</b> frente al 38,9 % de dos "
     "filas pegadas dentro de un mismo hoyo, y las diecisiete junturas superan "
     "esa base. Es un archipiélago",
     "And SOUTH is <b>one single strip</b> too, stacked south to north just "
     "like the cartridge's: the coastline and the desert cross the joins "
     "uncut. Its shared row matches on <b>72.6 %</b> against 38.9 % for two "
     "adjacent rows within one hole, and all seventeen joins beat that "
     "baseline. It is an archipelago"),
    ("cinta_west.png",
     "<b>WEST</b>, el segundo de la cinta y el único <b>par 73</b> de los "
     "cuatro campos: 6.540 metros, el más largo. Trae desiertos con cactus, "
     "acantilados negros y un hoyo final con gradas",
     "<b>WEST</b>, the second on the tape and the only <b>par 73</b> of the "
     "four courses: 6,540 metres, the longest. Cactus deserts, black cliffs "
     "and a closing hole with a grandstand"),
    ("cinta_north.png",
     "<b>NORTH</b>, el tercero: par 72 y 6.428 metros, casi los mismos que el "
     "campo del cartucho (6.430) y sin embargo dieciocho hoyos distintos. Su "
     "juntura es la que mejor encaja de los cuatro, un <b>73,5 %</b>",
     "<b>NORTH</b>, the third: par 72 and 6,428 metres, almost exactly the "
     "cartridge course's 6,430 and yet eighteen different holes. Its joins fit "
     "the best of the four, at <b>73.5 %</b>"),
    ("campo_propio.png",
     "<b>Un campo que no está en la ROM.</b> Dieciocho hoyos escritos con "
     "<code>tools/campo.py</code> en el formato del propio cartucho: calle de "
     "arena, un lago que cambia de lado, y una barra de agua arriba de tantas "
     "casillas como el número de hoyo. Están dibujados con el <b>mismo</b> "
     "intérprete que dibuja los de la ROM —si el formato estuviera mal "
     "entendido, aquí saldría ruido—",
     "<b>A course that is not in the ROM.</b> Eighteen holes written by "
     "<code>tools/campo.py</code> in the cartridge's own format: a sand "
     "fairway, a lake that swaps sides, and a bar of water at the top as many "
     "cells long as the hole number. They are drawn with the <b>same</b> "
     "interpreter that draws the ROM's — if the format were misunderstood, "
     "this would come out as noise"),
    ("call_golf.png",
     "Y el cartucho lo juega. Arrancado con la tecla pulsada, el campo puesto "
     "en 0xC000 y <code>CALL GOLF</code> tecleado en el BASIC: la exhibición "
     "dibuja el hoyo 2 <b>generado</b> —480 de 480 celdas— y el marcador lee "
     "su <b>PAR 4</b> y sus <b>302 m</b>, que no son los 168 m par 3 de la "
     "ROM. Capturado de openMSX por <code>tools/omsx_call_golf.tcl</code>",
     "And the cartridge plays it. Booted with the key held, the course dropped "
     "at 0xC000 and <code>CALL GOLF</code> typed at the BASIC prompt: the "
     "attract mode draws the <b>generated</b> hole 2 — 480 of 480 cells — and "
     "the scoreboard reads its <b>PAR 4</b> and <b>302 m</b>, which are not "
     "the ROM's 168 m par 3. Captured from openMSX by "
     "<code>tools/omsx_call_golf.tcl</code>"),
    ("hoyos.png",
     "<b>Los dieciocho hoyos del campo</b>, dibujados uno a uno con el mismo "
     "intérprete de guiones que corre el Z80, siguiendo los punteros de "
     "0x9C33. Que están bien no es una impresión: las 480 celdas de cada uno "
     "se compararon contra volcados de openMSX tomados con el juego en marcha, "
     "con <b>cero diferencias</b>",
     "<b>The course's eighteen holes</b>, drawn one by one with the same "
     "script interpreter the Z80 runs, following the pointers at 0x9C33. That "
     "they are right is not an impression: all 480 cells of each were compared "
     "against openMSX dumps taken with the game running, with <b>zero "
     "differences</b>"),
    ("titulo.png",
     "La pantalla del título, montada con los pasos del propio cartucho: la "
     "rejilla de 0x8864 con el fondo a rayas, las dos mitades del rótulo y los "
     "créditos que le pasa 0x8954",
     "The title screen, built with the cartridge's own steps: the grid from "
     "0x8864 with its striped background, the wordmark's two halves and the "
     "credits handed to it by 0x8954"),
    ("hoyo_1.png",
     "El hoyo 1 entero, con el panel del marcador a la izquierda tal como lo "
     "escribe 0x9571. Par 4 y 331 metros: la calle sube entre árboles hasta un "
     "green con el lago detrás",
     "Hole 1 in full, with the scoreboard panel on the left exactly as 0x9571 "
     "writes it. Par 4 and 331 metres: the fairway climbs between trees to a "
     "green with the lake behind it"),
    ("hoyo_4.png",
     "El hoyo 4, el par 5 más largo del campo con sus 556 metros. La mancha "
     "negra no es un fallo del dibujo: es el tile 0x00, que este hoyo declara "
     "como uno de sus tres materiales, y el juego lo pinta igual",
     "Hole 4, the course's longest par 5 at 556 metres. The black patch is not "
     "a drawing error: it is tile 0x00, which this hole declares as one of its "
     "three materials, and the game paints it just the same"),
    ("hoyo_2.png",
     "El hoyo 2, el par 3 más corto: 168 metros de tee a green, casi todo "
     "agua por medio",
     "Hole 2, the shortest par 3: 168 metres from tee to green, with water "
     "across nearly all of it"),
    ("menu.png",
     "La misma pantalla con el otro texto. El montador de 0x8864 recibe una "
     "dirección y de ahí saca los tres renglones de abajo: con 0x8954 salen "
     "los créditos, y con 0x8975 el número de jugadores",
     "The same screen with the other text. The builder at 0x8864 takes an "
     "address and pulls the three bottom lines from it: 0x8954 gives the "
     "credits, 0x8975 the number of players"),
    ("rotulo.png",
     "El rótulo de cerca. Son los catorce tiles que cargan las dos tablas "
     "cortas de 0xBDAB y 0xBDDB, colocados en dos bloques de cinco filas por "
     "catorce columnas",
     "The wordmark up close. These are the fourteen tiles loaded by the two "
     "short tables at 0xBDAB and 0xBDDB, laid out in two blocks of five rows "
     "by fourteen columns"),
    ("greens.png",
     "Los tres greens. Son el modo alternativo de 0xB1CB, y llevan el mismo "
     "formato de guión que los hoyos —480 celdas y un 0x21 al final— pero sin "
     "los tres dígitos de longitud detrás, porque en ese modo el intérprete "
     "no llega a leerlos. Con 109, 112 y 115 bytes cada uno son lo más "
     "apretado del cartucho",
     "The three greens. They are the alternative mode at 0xB1CB, and carry the "
     "same script format as the holes — 480 cells and a 0x21 at the end — but "
     "without the three length digits behind, because in that mode the "
     "interpreter never reads them. At 109, 112 and 115 bytes each they are "
     "the tightest thing in the cartridge"),
    ("tiles.png",
     "Los 256 tiles con su color, tal como quedan en la VRAM después de "
     "descomprimir 0xB324 y 0xB971. Ahí está todo el campo: hierba, agua, "
     "arena, árboles, el tee, la bandera y la casa del club",
     "The 256 tiles with their colour, as they sit in VRAM once 0xB324 and "
     "0xB971 have been decompressed. The whole course is in there: grass, "
     "water, sand, trees, the tee, the flag and the clubhouse"),
    ("sprites.png",
     "Los diecinueve sprites de 16×16 que descomprime 0xBE0D en la tabla de "
     "patrones de sprite: el golfista, la bola y las flechas del medidor",
     "The nineteen 16×16 sprites that 0xBE0D decompresses into the sprite "
     "pattern table: the golfer, the ball and the meter's arrows"),
    ("fuente.png",
     "La fuente con la que se escribe todo, del 0x20 al 0x5F. Es ASCII "
     "corriente, con la «m» de los metros y el © metidos donde caben",
     "The font everything is written with, from 0x20 to 0x5F. Plain ASCII, "
     "with the 'm' for metres and the © slotted in where they fit"),
]


def img64(ruta):
    with open(ruta, "rb") as f:
        return "data:image/png;base64," + base64.b64encode(f.read()).decode()


def main(argv):
    if len(argv) < 4:
        print(__doc__)
        return 2
    imgdir, salida, idioma = argv[1:4]
    t = TXT[idioma]

    # El "logotipo" de la cabecera no es un montaje ni una captura: es el rotulo
    # que el propio cartucho pinta en su pantalla de titulo, dibujado desde la
    # ROM por graficos.py. Si el PNG no esta, el trabajo NO esta hecho: se cae
    # al texto, y eso se ve.
    ruta_logo = os.path.join(imgdir, "rotulo.png")
    cabecera = (f'<img src="{img64(ruta_logo)}" alt="Hole in One">'
                if os.path.exists(ruta_logo) else "<h1>Hole in One</h1>")

    nav = "".join(f'<a href="{h}">{x}</a>' for h, x in t["nav"])
    nav += "".join(f'<a href="{h}">{x}</a>' for h, x in t["docnav"])
    nav += (f'<a href="{t["otro"][0]}" style="margin-left:auto;color:var(--oro)">'
            f'{t["otro"][1]}</a>')

    cifras = "".join(f'<div class="cifra"><b>{v}</b><span>{e}</span></div>'
                     for v, e in t["cifras"])
    halls = "".join(f'<div class="hall"><h3>{tit}</h3>{cuerpo}</div>'
                    for tit, cuerpo in HALLAZGOS[idioma])
    imgs = ""
    faltan = []
    for fich, es, en in GALERIA:
        ruta = os.path.join(imgdir, fich)
        if not os.path.exists(ruta):
            faltan.append(fich)
            continue
        pie = es if idioma == "es" else en
        imgs += (f'<figure><img src="{img64(ruta)}" alt="{pie}">'
                 f'<figcaption>{pie}</figcaption></figure>')
    if faltan:
        print("  (faltan %d imagenes: %s)" % (len(faltan), " ".join(faltan)))

    html = f"""<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{t['titulo']}</title>
<style>{ESTILO}</style>
<header class="top">
  {cabecera}
  <p class="claim">{t['claim']}</p>
  <p class="ficha">{' · '.join(t['ficha'])}</p>
</header>
<p class="ficha" style="border:1px solid var(--oro);padding:.8em 1em;margin:1.5em 0">
{t['aviso']}</p>
<nav>{nav}</nav>
<section id="numbers">
  <h2>{t['h_num']}</h2>
  <div class="cifras">{cifras}</div>
</section>
<section id="findings"><h2>{t['h_find']}</h2>{halls}</section>
<section id="screens">
  <h2>{t['h_scr']}</h2>
  <p class="n">{t['nota_scr']}</p>
  <div class="galeria">{imgs}</div>
</section>
<footer><p>{t['pie_leg']}</p></footer>
"""
    with open(salida, "w", encoding="utf-8") as f:
        f.write(html)
    print("  %s: %d KB (%s)" % (salida, len(html) // 1024, idioma))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
