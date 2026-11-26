#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de
ningun juego: lo leen de aqui.
"""

NOMBRE = 'Hole in One'
EDITOR = 'HAL Laboratory'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/HoleInOne-disassembly'

ALTO_TIRA = 415
BASE_PEGADAS = 41.6
BASE_SUELTAS = 21.0
CODIGO = 6065
DATOS = 10319
ESTILO = '\n:root{--tinta:#cfd0d4;--suave:#83868f;--fondo:#000;--panel:#0c0e13;--linea:#23262e;\n  --rojo:#ff897d;--cyan:#65dbef;--verde:#3eb849;--oro:#ded087}\n@media (prefers-color-scheme:light){:root{--tinta:#191a1e;--suave:#5a5d66;--fondo:#e9e7e1;\n  --panel:#f7f6f2;--linea:#d0cdc5;--rojo:#b23f34;--cyan:#1c6b7c;--verde:#2b7734;--oro:#8a7420}}\n:root[data-theme="dark"]{--tinta:#cfd0d4;--suave:#83868f;--fondo:#000;--panel:#0c0e13;\n  --linea:#23262e;--rojo:#ff897d;--cyan:#65dbef;--verde:#3eb849;--oro:#ded087}\n:root[data-theme="light"]{--tinta:#191a1e;--suave:#5a5d66;--fondo:#e9e7e1;--panel:#f7f6f2;\n  --linea:#d0cdc5;--rojo:#b23f34;--cyan:#1c6b7c;--verde:#2b7734;--oro:#8a7420}\n*{box-sizing:border-box}\nbody{margin:0;background:var(--fondo);color:var(--tinta);padding:0 1.25rem 6rem;\n  font:15px/1.7 ui-monospace,"SF Mono",Menlo,Consolas,monospace}\n.w{max-width:1120px;margin:0 auto}\n.n{max-width:68ch}\nh1,h2,h3,h4{font-weight:400;text-wrap:balance}\na{color:var(--cyan)}\nimg{image-rendering:pixelated;max-width:100%;height:auto;display:block}\nheader.top{display:flex;flex-direction:column;align-items:center;gap:1.5rem;\n  padding:4rem 0 2rem;text-align:center}\nheader.top img{width:min(100%,642px)}\n.claim{max-width:60ch;color:var(--suave);font-size:1.05rem}\n.claim b{color:var(--tinta);font-weight:400}\n.ficha{display:flex;flex-wrap:wrap;justify-content:center;gap:0 1.5rem;width:100%;\n  font-size:12px;letter-spacing:.08em;text-transform:uppercase;color:var(--suave);\n  border-top:1px solid var(--linea);border-bottom:1px solid var(--linea);padding:.85rem 0}\n.ficha b{color:var(--rojo);font-weight:400}\nnav{display:flex;flex-wrap:wrap;gap:1.25rem;justify-content:center;padding:1.25rem 0;\n  font-size:12px;letter-spacing:.08em;text-transform:uppercase}\nnav a{color:var(--suave);text-decoration:none;border-bottom:1px solid transparent}\nnav a:hover,nav a:focus{color:var(--tinta);border-bottom-color:var(--rojo)}\nnav.docs{border-top:1px solid var(--linea);border-bottom:1px solid var(--linea);\n  margin-bottom:1rem}\nsection{margin-top:4.5rem;scroll-margin-top:1rem}\nsection>h2{font-size:1rem;letter-spacing:.1em;text-transform:uppercase;\n  border-left:3px solid var(--rojo);padding-left:.9rem;margin:0 0 1.5rem}\n.cifras{display:grid;gap:1px;background:var(--linea);border:1px solid var(--linea);\n  grid-template-columns:repeat(auto-fit,minmax(160px,1fr))}\n.cifra{background:var(--panel);padding:1.1rem}\n.cifra b{display:block;font-size:1.7rem;color:var(--oro);font-weight:400;\n  font-variant-numeric:tabular-nums;line-height:1.2}\n.cifra span{font-size:11px;letter-spacing:.07em;text-transform:uppercase;color:var(--suave)}\n.hall{border-top:1px solid var(--linea);padding-top:1.75rem;margin-top:2.5rem}\n.hall:first-of-type{border-top:0;padding-top:0;margin-top:0}\n.hall h3{margin:0 0 .75rem;font-size:1.15rem;color:var(--rojo)}\n.hall h4{color:var(--oro);margin:1.5rem 0 .5rem;font-size:.95rem}\n.hall p{margin:0 0 1rem}\npre.asm{background:var(--panel);border-left:2px solid var(--verde);margin:1.25rem 0;\n  padding:1rem 1.1rem;overflow-x:auto;font-size:13px;line-height:1.6;color:var(--tinta)}\n.par{display:grid;gap:1.25rem;grid-template-columns:1fr}\n@media(min-width:820px){.par{grid-template-columns:1fr 1fr}}\n.par figure{margin:0}\ntable{border-collapse:collapse;width:100%;margin:1.25rem 0;font-size:13px;display:block;\n  overflow-x:auto}\nth,td{text-align:left;padding:.5rem .75rem;border-bottom:1px solid var(--linea)}\nth{color:var(--suave);font-weight:400;font-size:11px;letter-spacing:.07em;text-transform:uppercase}\ntd.num{font-variant-numeric:tabular-nums;color:var(--oro)}\n.nivel{margin-top:2rem}\n.nivel h3{margin:0 0 .9rem;font-size:.95rem;letter-spacing:.06em;text-transform:uppercase}\n.nivel em{color:var(--cyan);font-style:normal}\n.sep{color:var(--suave);margin:0 .6rem}\n.rejilla{display:grid;gap:.9rem;grid-template-columns:repeat(auto-fill,minmax(250px,1fr))}\n.rejilla figure{margin:0;background:var(--panel);box-shadow:0 0 0 1px var(--linea)}\n.rejilla figcaption{display:flex;justify-content:space-between;padding:.45rem .65rem;\n  font-size:11px;color:var(--suave);border-top:1px solid var(--linea)}\n.dir{font-variant-numeric:tabular-nums;color:var(--verde)}\nfooter{margin-top:5rem;padding-top:1.5rem;border-top:1px solid var(--linea);\n  color:var(--suave);font-size:12px}\n\n/* Aviso de trabajo en curso: tiene que verse antes que las cifras, porque un\n   100% mal leido hace mas dano que no ponerlo. */\n.aviso{background:#3a2a10;border-left:3px solid var(--oro);margin:1.5rem auto;\n  padding:1rem 1.2rem;max-width:900px;border-radius:4px}\n.aviso p{margin:0;color:var(--tinta);font-size:15px;line-height:1.65}\n.galeria{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));\n  gap:1.5rem;margin:1.5rem 0}\n.galeria figure{margin:0}\n.galeria img{width:100%;height:auto;image-rendering:pixelated;\n  border:1px solid var(--linea);border-radius:3px}\n.galeria figcaption{color:var(--suave);font-size:13px;margin-top:.5rem}\naudio{display:block;width:100%;max-width:640px;margin:.75rem 0 1.5rem}\n'
HOYOS = 18
JUNTURA = 70.9
JUNTURA_INV = 35.9
METROS = 6430
PAR = 72
RUTINAS = 358

PIE_LEGAL = {'es': '<em>Hole in One</em> lo publico HAL Laboratory para MSX en 1984, en un cartucho de 16 KB. Todos los derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservacion, estudio y documentacion, y la imagen del cartucho no se distribuye.', 'en': '<em>Hole in One</em> was published by HAL Laboratory for the MSX in 1984, in a 16 KB cartridge. All rights in the game remain with their holders. This is preservation, study and documentation work, and the cartridge image is not distributed.'}

PORTADA = {
    'es': dict(
        titulo='Hole in One — desensamblado comentado',
        claim='Un campo de dieciocho hoyos, par 72 y 6.430 metros, metido en 16 KB: cada hoyo cabe en unos trescientos bytes porque declara tres materiales en su cabecera y luego pinta con ellos, la tabla de patrones se guarda una vez y sirve para los tres tercios de la pantalla, y el rótulo del título se cuela en catorce tiles que se cargan encima.',
        ficha=['HAL Laboratory · <b>© HAL 1984</b>', 'Cartucho de <b>16 KB</b>', 'MSX1 · <b>página 2</b>', 'Volcado <b>14311cc2…</b>'],
        h_num='El cartucho en cifras',
        cifras=[('100 %', 'del binario explicado'), ('358', 'rutinas identificadas'), ('18', 'hoyos, par 72, 6.430 m'), ('6.065', 'bytes de código'), ('10.319', 'bytes de datos'), ('0', 'bytes sin identificar')],
        pie_leg='Esto es trabajo de documentación y preservación: el código y los gráficos siguen siendo de sus autores y de HAL Laboratory, y la imagen del cartucho no se distribuye.',
        aviso='<b>Aquí no hay ninguna ilustración.</b> El rótulo, el marcador y <b>los dieciocho hoyos</b> están <b>dibujados desde los bytes de la ROM</b>, ejecutando en Python los mismos descompresores y el mismo intérprete de guiones que corre el Z80, y comprobados contra la VRAM del emulador: <b>13.655 de 13.664 bytes idénticos</b> —los nueve que bailan son los dígitos del marcador, que el juego escribe en marcha— y <b>las 480 celdas de cada hoyo clavadas</b> en seis volcados de partida. La única captura de pantalla de esta página es la de <code>CALL GOLF</code>, porque ahí lo que se enseña es justamente <b>el cartucho corriendo</b>. El listado y las cifras salen del binario y se reproducen con <code>make</code>.',
    ),
    'en': dict(
        titulo='Hole in One — a commented disassembly',
        claim="An eighteen-hole course, par 72 and 6,430 metres, inside 16 KB: each hole fits in some three hundred bytes because it declares three materials in its header and then paints with them, the pattern table is stored once and serves all three thirds of the screen, and the title's wordmark sneaks in as fourteen tiles loaded on top.",
        ficha=['HAL Laboratory · <b>© HAL 1984</b>', 'A <b>16 KB</b> cartridge', 'MSX1 · <b>page 2</b>', 'Dump <b>14311cc2…</b>'],
        h_num='The cartridge in numbers',
        cifras=[('100%', 'of the binary explained'), ('358', 'routines identified'), ('18', 'holes, par 72, 6,430 m'), ('6,065', 'bytes of code'), ('10,319', 'bytes of data'), ('0', 'bytes unidentified')],
        pie_leg='This is documentation and preservation work: the code and artwork still belong to their authors and to HAL Laboratory, and the cartridge image is not distributed.',
        aviso="<b>There is not one illustration here.</b> The wordmark, the scoreboard and <b>all eighteen holes</b> are <b>drawn from the bytes of the ROM</b>, by running in Python the same decompressors and the same script interpreter the Z80 runs, and checked against the emulator's VRAM: <b>13,655 of 13,664 bytes identical</b> — the nine that differ are the scoreboard digits, which the game writes as it plays — and <b>all 480 cells of every hole exact</b> across six in-game dumps. The one screen capture on this page is the <code>CALL GOLF</code> one, because what it shows is precisely <b>the cartridge running</b>. The listing and the numbers come from the binary and are reproducible with <code>make</code>.",
    ),
}

PAGINAS = [
    [('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego',
      'what the game is and how it plays',
      'qu&eacute; es el juego y c&oacute;mo se juega'),
     ('THE-PICTURES.html', 'LAS-IMAGENES.html', 'What the cartridge draws', 'Lo que el cartucho dibuja',
      'every picture drawn from the ROM, with its caption',
      'todas las im&aacute;genes dibujadas desde la ROM, con su pie')],
    [('CURIOSITIES.html', 'CURIOSIDADES.html', 'Curiosities', 'Curiosidades',
      'what turned up when taking it apart, and what is still open',
      'lo que apareci&oacute; al desmontarlo y lo que queda abierto')],
    [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro',
      'getting started, the cartridge, the code and the emulator',
      'empezar, el cartucho, el c&oacute;digo y el emulador')],
]

VIEJAS = {
    'FINDINGS.html': 'CURIOSITIES.html',
    'HALLAZGOS.html': 'CURIOSIDADES.html',
    'GETTING-STARTED.html': 'UNDER-THE-HOOD.html',
    'EMPEZAR.html': 'POR-DENTRO.html',
    'IN-THE-EMULATOR.html': 'UNDER-THE-HOOD.html',
    'EN-EL-EMULADOR.html': 'POR-DENTRO.html',
    'OPEN-QUESTIONS.html': 'CURIOSITIES.html',
    'PREGUNTAS-ABIERTAS.html': 'CURIOSIDADES.html',
    'THE-CARTRIDGE.html': 'UNDER-THE-HOOD.html',
    'EL-CARTUCHO.html': 'POR-DENTRO.html',
    'THE-CODE.html': 'UNDER-THE-HOOD.html',
    'EL-CODIGO.html': 'POR-DENTRO.html',
}

LOGOTIPO = 'rotulo.png'

# Los pies de las imagenes de la galeria: (imagen, pie en castellano, pie en ingles)
GALERIA = [('campo.png',
  '<b>El campo entero</b>: los dieciocho hoyos apilados en la tira de 20 × 415 casillas que forman '
  'de verdad, con el 1 abajo del todo y el 18 arriba. Está cortado en seis columnas de tres hoyos '
  'porque entero mide una casilla de ancho por veinte de alto; cada columna sigue por arriba de la '
  'de su derecha, y la fila con la que empieza cada una es la misma con la que acaba la anterior. '
  'Los números son los del hoyo, escritos con la fuente del propio cartucho. El río, el mar y el '
  'desierto cruzan las junturas sin cortarse: el campo es <b>una isla</b>',
  '<b>The whole course</b>: the eighteen holes stacked into the 20 × 415 cell strip they really '
  'form, hole 1 at the very bottom and hole 18 at the top. It is cut into six columns of three '
  'holes because in one piece it is one cell wide for every twenty tall; each column continues '
  'above the one to its right, and the row each starts on is the row the previous one ended on. '
  "The numbers are the hole numbers, written in the cartridge's own font. River, sea and desert "
  'cross the joins uncut: the course is <b>an island</b>'),
 ('junturas.png',
  'Cuatro junturas de cerca —hoyos 1/2, 6/7, 11/12 y 17/18—, cinco filas a cada lado de la que '
  'comparten. El lago, la arena y la orilla siguen de un hoyo al otro sin un salto. La juntura de '
  'los hoyos 6 y 7 es la más floja de las diecisiete y aun así el desierto cruza entero',
  'Four joins up close — holes 1/2, 6/7, 11/12 and 17/18 — five rows either side of the row they '
  'share. Lake, sand and shoreline carry from one hole to the next without a jump. The join '
  'between holes 6 and 7 is the weakest of the seventeen and the desert still crosses it whole'),
 ('cinta_south.png',
  '<b>SOUTH</b>, el primero de los tres campos de la cinta <i>Hole In One Extension Course</i> '
  '(HAL, 1985). Par 72 y 6.147 metros, dieciocho hoyos que <b>no están en el cartucho</b>: se '
  'cargan en RAM desde la cinta y se juegan con <code>CALL GOLF</code>. Dibujados con el mismo '
  'intérprete y los mismos tiles que los del cartucho, porque es el mismo formato',
  '<b>SOUTH</b>, the first of the three courses on the <i>Hole In One Extension Course</i> tape '
  '(HAL, 1985). Par 72 and 6,147 metres, eighteen holes that are <b>not in the cartridge</b>: they '
  'load into RAM from tape and are played with <code>CALL GOLF</code>. Drawn with the same '
  "interpreter and the same tiles as the cartridge's, because it is the same format"),
 ('cinta_south_tira.png',
  'Y SOUTH también es <b>una sola tira</b>, apilado de sur a norte igual que el del cartucho: la '
  'costa y el desierto cruzan las junturas sin cortarse. Su fila compartida coincide en el <b>72,6 '
  '%</b> frente al 38,9 % de dos filas pegadas dentro de un mismo hoyo, y las diecisiete junturas '
  'superan esa base. Es un archipiélago',
  "And SOUTH is <b>one single strip</b> too, stacked south to north just like the cartridge's: the "
  'coastline and the desert cross the joins uncut. Its shared row matches on <b>72.6 %</b> against '
  '38.9 % for two adjacent rows within one hole, and all seventeen joins beat that baseline. It is '
  'an archipelago'),
 ('cinta_west.png',
  '<b>WEST</b>, el segundo de la cinta y el único <b>par 73</b> de los cuatro campos: 6.540 '
  'metros, el más largo. Trae desiertos con cactus, acantilados negros y un hoyo final con gradas',
  '<b>WEST</b>, the second on the tape and the only <b>par 73</b> of the four courses: 6,540 '
  'metres, the longest. Cactus deserts, black cliffs and a closing hole with a grandstand'),
 ('cinta_north.png',
  '<b>NORTH</b>, el tercero: par 72 y 6.428 metros, casi los mismos que el campo del cartucho '
  '(6.430) y sin embargo dieciocho hoyos distintos. Su juntura es la que mejor encaja de los '
  'cuatro, un <b>73,5 %</b>',
  "<b>NORTH</b>, the third: par 72 and 6,428 metres, almost exactly the cartridge course's 6,430 "
  'and yet eighteen different holes. Its joins fit the best of the four, at <b>73.5 %</b>'),
 ('campo_propio.png',
  '<b>Un campo que no está en la ROM.</b> Dieciocho hoyos escritos con <code>tools/campo.py</code> '
  'en el formato del propio cartucho: calle de arena, un lago que cambia de lado, y una barra de '
  'agua arriba de tantas casillas como el número de hoyo. Están dibujados con el <b>mismo</b> '
  'intérprete que dibuja los de la ROM —si el formato estuviera mal entendido, aquí saldría ruido—',
  '<b>A course that is not in the ROM.</b> Eighteen holes written by <code>tools/campo.py</code> '
  "in the cartridge's own format: a sand fairway, a lake that swaps sides, and a bar of water at "
  'the top as many cells long as the hole number. They are drawn with the <b>same</b> interpreter '
  "that draws the ROM's — if the format were misunderstood, this would come out as noise"),
 ('call_golf.png',
  'Y el cartucho lo juega. Arrancado con la tecla pulsada, el campo puesto en 0xC000 y <code>CALL '
  'GOLF</code> tecleado en el BASIC: la exhibición dibuja el hoyo 2 <b>generado</b> —480 de 480 '
  'celdas— y el marcador lee su <b>PAR 4</b> y sus <b>302 m</b>, que no son los 168 m par 3 de la '
  'ROM. Capturado de openMSX por <code>tools/omsx_call_golf.tcl</code>',
  'And the cartridge plays it. Booted with the key held, the course dropped at 0xC000 and '
  '<code>CALL GOLF</code> typed at the BASIC prompt: the attract mode draws the <b>generated</b> '
  'hole 2 — 480 of 480 cells — and the scoreboard reads its <b>PAR 4</b> and <b>302 m</b>, which '
  "are not the ROM's 168 m par 3. Captured from openMSX by <code>tools/omsx_call_golf.tcl</code>"),
 ('hoyos.png',
  '<b>Los dieciocho hoyos del campo</b>, dibujados uno a uno con el mismo intérprete de guiones '
  'que corre el Z80, siguiendo los punteros de 0x9C33. Que están bien no es una impresión: las 480 '
  'celdas de cada uno se compararon contra volcados de openMSX tomados con el juego en marcha, con '
  '<b>cero diferencias</b>',
  "<b>The course's eighteen holes</b>, drawn one by one with the same script interpreter the Z80 "
  'runs, following the pointers at 0x9C33. That they are right is not an impression: all 480 cells '
  'of each were compared against openMSX dumps taken with the game running, with <b>zero '
  'differences</b>'),
 ('titulo.png',
  'La pantalla del título, montada con los pasos del propio cartucho: la rejilla de 0x8864 con el '
  'fondo a rayas, las dos mitades del rótulo y los créditos que le pasa 0x8954',
  "The title screen, built with the cartridge's own steps: the grid from 0x8864 with its striped "
  "background, the wordmark's two halves and the credits handed to it by 0x8954"),
 ('hoyo_1.png',
  'El hoyo 1 entero, con el panel del marcador a la izquierda tal como lo escribe 0x9571. Par 4 y '
  '331 metros: la calle sube entre árboles hasta un green con el lago detrás',
  'Hole 1 in full, with the scoreboard panel on the left exactly as 0x9571 writes it. Par 4 and '
  '331 metres: the fairway climbs between trees to a green with the lake behind it'),
 ('hoyo_4.png',
  'El hoyo 4, el par 5 más largo del campo con sus 556 metros. La mancha negra no es un fallo del '
  'dibujo: es el tile 0x00, que este hoyo declara como uno de sus tres materiales, y el juego lo '
  'pinta igual',
  "Hole 4, the course's longest par 5 at 556 metres. The black patch is not a drawing error: it is "
  'tile 0x00, which this hole declares as one of its three materials, and the game paints it just '
  'the same'),
 ('hoyo_2.png',
  'El hoyo 2, el par 3 más corto: 168 metros de tee a green, casi todo agua por medio',
  'Hole 2, the shortest par 3: 168 metres from tee to green, with water across nearly all of it'),
 ('menu.png',
  'La misma pantalla con el otro texto. El montador de 0x8864 recibe una dirección y de ahí saca '
  'los tres renglones de abajo: con 0x8954 salen los créditos, y con 0x8975 el número de jugadores',
  'The same screen with the other text. The builder at 0x8864 takes an address and pulls the three '
  'bottom lines from it: 0x8954 gives the credits, 0x8975 the number of players'),
 ('rotulo.png',
  'El rótulo de cerca. Son los catorce tiles que cargan las dos tablas cortas de 0xBDAB y 0xBDDB, '
  'colocados en dos bloques de cinco filas por catorce columnas',
  'The wordmark up close. These are the fourteen tiles loaded by the two short tables at 0xBDAB '
  'and 0xBDDB, laid out in two blocks of five rows by fourteen columns'),
 ('greens.png',
  'Los tres greens. Son el modo alternativo de 0xB1CB, y llevan el mismo formato de guión que los '
  'hoyos —480 celdas y un 0x21 al final— pero sin los tres dígitos de longitud detrás, porque en '
  'ese modo el intérprete no llega a leerlos. Con 109, 112 y 115 bytes cada uno son lo más '
  'apretado del cartucho',
  'The three greens. They are the alternative mode at 0xB1CB, and carry the same script format as '
  'the holes — 480 cells and a 0x21 at the end — but without the three length digits behind, '
  'because in that mode the interpreter never reads them. At 109, 112 and 115 bytes each they are '
  'the tightest thing in the cartridge'),
 ('tiles.png',
  'Los 256 tiles con su color, tal como quedan en la VRAM después de descomprimir 0xB324 y 0xB971. '
  'Ahí está todo el campo: hierba, agua, arena, árboles, el tee, la bandera y la casa del club',
  'The 256 tiles with their colour, as they sit in VRAM once 0xB324 and 0xB971 have been '
  'decompressed. The whole course is in there: grass, water, sand, trees, the tee, the flag and '
  'the clubhouse'),
 ('sprites.png',
  'Los diecinueve sprites de 16×16 que descomprime 0xBE0D en la tabla de patrones de sprite: el '
  'golfista, la bola y las flechas del medidor',
  'The nineteen 16×16 sprites that 0xBE0D decompresses into the sprite pattern table: the golfer, '
  "the ball and the meter's arrows"),
 ('fuente.png',
  'La fuente con la que se escribe todo, del 0x20 al 0x5F. Es ASCII corriente, con la «m» de los '
  'metros y el © metidos donde caben',
  "The font everything is written with, from 0x20 to 0x5F. Plain ASCII, with the 'm' for metres "
  'and the © slotted in where they fit')]
