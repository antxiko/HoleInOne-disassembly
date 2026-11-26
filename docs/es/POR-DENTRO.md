# Por dentro

## Empezar

Un desensamblado comentado de **Hole in One**, el juego de golf que HAL
Laboratory sacó para MSX en 1984: un cartucho de 16 KB que se mapea en la
página 2 (0x8000-0xBFFF). Reensambla dando la ROM exacta, byte a byte, y cada
uno de sus 16.384 bytes está explicado.

### El cartucho no está aquí

Ningún repositorio distribuye el juego. Pon tu propio volcado en la raíz como
`holeinone.rom`, 16384 bytes, sha256

    14311cc241c53b6ebbf3b0d18101405a5584a259ab0fa265391abe2b791b9eab

`make comprueba` lo verifica.

### Y la cinta tampoco

Los tres campos extra salen de la cinta *Hole In One Extension Course* (HAL,
1985), que tampoco se distribuye. Pon tus dos caras en la raíz como
`extension-course-a.cas` y `extension-course-b.cas`, sha256

    A  14ddc079e3bf4c6acf6fb55d0583ccc271de792fe2cab0ccb88d8bd9fbd0224f
    B  1e69119111e290d309f16ab6186c32942ead098f32117b94edc8fccf3a46facf

`tests/test_cinta.py` las comprueba, y `make web` redibuja los tres campos con
ellas. Sin la cinta, esos tests fallan a propósito: un test que se salta no
comprueba nada.

### Qué hace cada orden

    make            traza el flujo, arma el listado, lo reensambla y pasa los tests
    make verify     la prueba que decide: reensamblar tiene que devolver la ROM
    make sanity     que ni un byte quede sin explicar, y que ningún dato salga como código
    make densidad   cuánto está comentado, rutina a rutina
    make web        rehace esta web dibujando las imágenes desde la ROM

### Cómo está montado

El listado no se edita a mano: `tools/mkasm.py` lo arma desde un trazado de flujo
y un fichero de notas ancladas a direcciones, así que los comentarios sobreviven
a un retrazado. El trazador sigue el flujo desde los puntos de entrada; los que
no puede deducir solo -el gancho de la interrupción y el del comando de BASIC-
van declarados en `src/holeinone.entries`, cada uno con su motivo.

Las imágenes tampoco son capturas: `tools/graficos.py` las dibuja ejecutando en
Python los mismos descompresores y el mismo intérprete de guiones que corre el
Z80. Si un rango o un formato estuvieran mal, saldría ruido en vez del campo.

## El cartucho

Hole in One es un cartucho de **16 KB** de HAL Laboratory, de 1984, que se mapea
en la **página 2** (0x8000-0xBFFF), sin cambio de banco.

### La cabecera declara dos ganchos, no uno

La cabecera `AB` de 0x8000 pone **INIT en 0x8028** y, además, **STATEMENT en
0x8010**. El segundo es el gancho que la BIOS llama cuando el intérprete de
BASIC se encuentra una sentencia que no reconoce, y aquí compara los cuatro
bytes de la orden entrante contra el texto **`GOLF`**, que está guardado justo
en medio de los dos ganchos, en 0x8024.

O sea que el cartucho registra un comando: desde BASIC se escribe `GOLF` y el
juego arranca sin tener que apagar la máquina.

### Y arranca sólo si no pulsas nada

Lo primero que hace INIT es mirar la fila 7 del teclado con `SNSMAT`. Si esa
tecla está pulsada, **vuelve sin inicializar nada** y la máquina se queda en
BASIC con el comando `GOLF` ya registrado.

### La pantalla

SCREEN 2 montado por la BIOS con `INIGRP`, con las tablas donde suelen ir:
patrones en 0x0000, nombres en 0x1800, atributos de sprite en 0x1B00, color en
0x2000 y patrones de sprite en 0x3800. Los ocho registros del VDP leídos del
emulador lo confirman: `02 E2 06 FF 03 36 07 01`.

El juego engancha su propia rutina en **H.TIMI**, escribiendo a mano un `jp` en
0xFD9F, y desde ahí marca cada cuadro nuevo y hace avanzar el sonido.

### El reparto de los 16 KB

| | bytes | |
|---|---|---|
| código trazado | 6.065 | 37,02 % |
| datos identificados | 10.319 | 62,98 % |
| **sin explicar** | **0** | **0,00 %** |

## El código

### Dos descompresores hermanos

El cartucho guarda todo lo que dibuja comprimido, con dos formatos que se
parecen pero no son el mismo.

El de **rachas** (0x983C) mira el nibble alto de cada byte: si vale 0xA, es una
racha -el nibble bajo más dos dice cuántas veces y el byte siguiente qué valor-;
si no, el byte se escribe tal cual. El de **parejas** (0x97FF) usa el nibble
alto a cero para abrir un bloque, y entonces el byte siguiente dice cuántas
veces se escribe la pareja que viene detrás.

Los dos paran por el **puntero de destino**, no por la fuente: el llamador deja
en BC la dirección de VRAM donde hay que parar. Eso es lo que permite que una
misma tabla sirva para tres destinos distintos, y también lo que hace que las
tablas cortas se pasen de largo.

El nibble bajo del formato de parejas sería un contador exterior, pero en los
128 bloques de las tres tablas del cartucho vale cero, así que el bloque nunca se
repite: no hay ningún dato aquí que distinga entre las dos lecturas posibles de
ese bucle.

### Tres intérpretes de guión

Ni el marcador, ni el título, ni el campo se dibujan con código: los tres se
recorren como pequeños lenguajes.

- **0x9596** escribe el panel del marcador: diez celdas por fila y un salto de
  veintidós para caer en la siguiente. Los bytes por debajo de 0x20 son rachas,
  y los de 0x20 para arriba, texto ASCII literal.
- **0x8864** monta la pantalla de título: rellena las veinticuatro filas de la
  rejilla con un byte cada una, pone encima las dos mitades del rótulo y remata
  con tres renglones de texto que le pasa el llamador.
- **0x9894** interpreta el mapa de cada hoyo. Es el más interesante y está
  contado en [Hallazgos](CURIOSIDADES.html).

### Una instrucción con dos entradas

0x9505 es `or 0AFh` -los bytes `F6 AF`- y hay quien lo llama por su primer byte
y quien lo llama por el segundo. Por el primero se ejecuta el `or` y el flag Z
queda a cero; por el segundo se ejecuta el operando, que suelto es `xor a`, y Z
se levanta. Ese flag es el que deciden las seis llamadas de detrás: tablas
largas o tablas del rótulo.

### Cómo se traza

El trazador sigue el flujo desde INIT, pero hay dos sitios a los que no puede
llegar solo y van declarados a mano en `src/holeinone.entries`: el gancho de
BASIC de 0x8010, al que sólo se entra escribiendo `GOLF`, y el manejador de
interrupción de 0x94CB, que el propio juego instala escribiendo un `jp` en
H.TIMI.

Todo lo demás sale del trazado. De los 16.384 bytes, 6.065 son código alcanzado
de verdad y 10.319 son datos declarados uno a uno, con su formato y su prueba.

## En el emulador

Las imágenes de esta web no son capturas, pero el emulador sí se usa: para
comprobarlas. La diferencia importa. Una captura demuestra que el juego funciona;
volcar la VRAM y compararla contra lo que dibuja `tools/graficos.py` demuestra
que **se ha entendido el formato**.

### Cómo se toman los volcados

Dos guiones de Tcl para openMSX, sin un solo punto de ruptura: los volcados van
por reloj emulado, así que son repetibles.

    tools/omsx_vram.tcl    seis volcados del arranque, hasta los 12 s
    tools/omsx_juego.tcl   ocho volcados ya con el juego en marcha, de 14 a 45 s

Cada uno guarda los 16.384 bytes de la VRAM, los ocho registros del VDP y una
captura de pantalla.

### Lo que sale de comparar

    python3 tools/graficos.py holeinone.rom 0x8000 comprueba work/omsx

En la pantalla de título, de los 13.664 bytes de las cuatro tablas coinciden
**13.655**. Los nueve que bailan son los dígitos del marcador de las filas 1, 2,
3, 6 y 7 -el TOP y los golpes-, que el juego escribe en marcha y no salen de
ninguna tabla del cartucho.

De la partida salen seis volcados en los que las **480 celdas del campo** son
idénticas a las que dibuja el intérprete de guiones, hoyo por hoyo: 2.880 celdas
seguidas sin una diferencia. Y con el juego corriendo, las tablas de patrones y
de color siguen siendo exactamente las del título, los 12.288 bytes.

### Los registros del VDP

    02 E2 06 FF 03 36 07 01

El sexto es el que aclaró una cosa: **R6 = 0x07** pone los patrones de sprite en
0x3800, así que los 608 bytes que 0xBE0D descomprime ahí son los diecinueve
sprites de 16x16 del juego.
