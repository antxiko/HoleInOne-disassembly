# Hallazgos

## Los dieciocho hoyos son un solo mapa

Las dieciocho pantallas no son dieciocho decorados sueltos. Son ventanas de un
mismo campo de **20 × 415 casillas**, apilado con el hoyo 1 en el extremo sur y
el 18 en el norte, y dos hoyos seguidos **comparten una fila**: la de arriba del
hoyo *n* es la de abajo del *n*+1.

Lo vio [theNestruo](https://github.com/theNestruo), en el issue #1. Aquí está
medido, y la medida es lo que vigila `tests/test_campo_continuo.py`:

| filas comparadas | casillas iguales, de 20 |
|---|---|
| la fila compartida (arriba de *n* / abajo de *n*+1) | **70,9 %** |
| dos filas pegadas *dentro* de un mismo hoyo — la línea base | 41,6 % |
| dos filas del mismo hoyo que no se tocan | 21,0 % |
| apilado al revés — lo que se publicó aquí primero | **35,9 %** |

La línea base que importa es la del medio. Una fila compartida tiene que
parecerse más que dos filas que simplemente están una al lado de la otra, y así
es en las diecisiete junturas tomadas una a una. Apilarlo al revés no es que dé
menos: da *por debajo* de dos filas cualesquiera del mismo hoyo.

El solape es de una fila exacta. Probando solapes de una a seis filas, la de una
gana en las diecisiete parejas.

En el guión de un hoyo no hay ni una coordenada: la continuidad está dibujada,
no calculada. El sentido lo da el propio juego, porque los dieciocho tees caen
en las filas de arriba y las dieciocho banderas en las de abajo, así que cada
hoyo se juega de norte a sur y el campo se recorre de sur a norte.

**Cómo se falló esto la primera vez.** La primera respuesta a ese issue daba 7,2
casillas iguales de 20 y decía que la premisa no se sostenía. El número era
correcto y la lectura estaba del revés: comparaba la fila de *abajo* del hoyo
*n* contra la de *arriba* del *n*+1, que es la pila boca abajo. El issue decía
"de abajo arriba" con todas las letras.

## CALL GOLF carga un campo que no está en la ROM

La cabecera AB de 0x8000 declara INIT en 0x8028 *y* STATEMENT en 0x8010, y
[theNestruo](https://github.com/theNestruo) explicó en el issue #2 para qué
sirve el segundo: arrancar con una tecla pulsada para que el juego no empiece,
`BLOAD"CAS:"` un campo distinto en RAM, y `CALL GOLF` para jugar ése en vez del
del cartucho. Tiene razón, y el listado dice exactamente por qué.

`init` (0x8028) hace tres cosas en este orden: lee la fila 7 del teclado por
SNSMAT y hace `ret z` si el bit 2 está pulsado; escribe 0x9C33 en **(0xE000)**
—la tabla de punteros de los dieciocho hoyos de la ROM— y 0x99DD en (0xE002); y
sólo entonces monta la máquina, desde 0x8041.

`statement` (0x8010) compara la sentencia BASIC no reconocida contra los cuatro
bytes "GOLF" de 0x8024. Si coinciden hace `jr $+33`, que cae en **0x8041**:
detrás del chequeo de tecla *y* detrás de las dos escrituras de punteros. Y
`hoyo_normal` (0x9871) lee la tabla de hoyos de **(0xE000)**, nunca de 0x9C33
directamente. Así que el campo que se juega es el que esté apuntado en (0xE000)
cuando corre CALL GOLF.

Y el montaje de `init` no lo toca: borra de 0xE005 a 0xE01E y pone la pila en
0xF300, así que 0xE000–0xE004 sobreviven.

### Probado escribiendo un campo y jugándolo

`tools/campo.py` escribe dieciocho hoyos en el formato del propio cartucho: una
calle de arena recta, un lago que cambia de lado y una barra de agua en la fila
1 de exactamente tantas casillas como el número de hoyo, para que no se pueda
confundir con el campo de la ROM. `tools/omsx_call_golf.tcl` hace luego la
secuencia entera en openMSX: arrancar con la fila 7 bit 2 pulsada, dejar los
1.229 bytes en 0xC000 —que es lo que haría el BLOAD—, apuntar ahí (0xE000) y
teclear CALL GOLF.

| | |
|---|---|
| (0xE000) tras arrancar con la tecla pulsada | 0xFFFF — el cartucho no llegó a correr |
| (0xE000) tras CALL GOLF | **0xC000** — el puntero sobrevive |
| la pantalla contra los hoyos generados | **480 / 480 celdas**, hoyos 1, 2, 3 y 4 |
| esa misma pantalla contra el campo de la ROM | 261 / 480 como mucho (eso es el césped) |

Y el marcador también los lee: la exhibición enseña HOLE 2, PAR 4, 302 m, que
son el par y la longitud escritos en el hoyo 2 generado, y no los 168 m par 3
de la ROM.

### El formato

    tabla       dieciocho punteros de dos bytes, en orden de juego
    cada hoyo   tres bytes de cabecera, el guión, un 0x21 y tres dígitos ASCII

Los tres bytes de cabecera son los **materiales** del hoyo. En el guión, un byte
`0x3n`, `0x4n` o `0x5n` repite *n*+1 veces el primero, el segundo o el tercero;
cualquier otro byte es una celda literal —y por eso una celda literal no puede
valer entre 0x30 y 0x5F—. Tres literales marcan sitio: 0xE9 es la bandera, y
0xD9, 0xDD y 0xE3 son el tee, que además dicen el par. Son 480 celdas, veinte
por fila.

El campo generado se relee con el mismo intérprete que lee el de la ROM, y los
dieciocho vuelven con sus 480 celdas intactas: ésa es la comprobación de que el
formato está entendido y no sólo descrito.

## La cabecera del hoyo es su paleta

Cada mapa empieza con tres bytes que el cartucho copia a 0xE451. En el guión,
un byte `0x3n`, `0x4n` o `0x5n` repite *n*+1 veces uno de esos tres.

Lo que engancha las dos cosas es una cuenta de tres: el índice sale del nibble
alto del opcode, y la tabla de la que se lee empieza en **0xE44E**, tres bytes
antes de la cabecera. Así que el 3, el 4 y el 5 caen justo encima de ella. No
hay tabla de paleta por ningún lado; hay un desplazamiento que hace que la
cabecera del hoyo *sea* la paleta.

## El par y la longitud viven dentro del mapa

Tampoco hay una ficha de hoyos. El **par** lo dice el tile que dibuja el tee:
0xD9 es un par 3, 0xDD un par 4 y 0xE3 un par 5, y el intérprete aprovecha para
apuntar dónde cae y colocar ahí la bola. La **longitud** son tres dígitos ASCII
pegados detrás del 0x21 que cierra el mapa, y el marcador los escribe tal cual
con su «m» al lado.

Sumando los dieciocho sale par 72 y 6.430 metros.

## Una tabla de patrones para los tres tercios

El SCREEN 2 del MSX son tres tercios independientes: para que los tres tengan lo
mismo hay que escribirlo tres veces. 0x9505 hace las seis llamadas -tres de
patrones y tres de color-, pero **0x9834 vuelve a poner `DE=0xB324` en cada
una**, así que las tres descomprimen la misma fuente. La tabla de patrones
entera del juego son 1.613 bytes comprimidos.

## El rótulo se carga entrando a mitad de una instrucción

0x9505 es un `or 0AFh`, o sea los dos bytes `F6 AF`. Llamando ahí, A queda
distinto de cero, el flag Z se va a cero y las seis llamadas que vienen detrás
cargan las tablas largas: el campo.

Pero 0x8829 no llama a 0x9505, llama a **0x9506**, que es el segundo byte de esa
misma instrucción. Y `0xAF`, por su cuenta, es `xor a`. Así que entrar por ahí
ejecuta el operando como instrucción, pone A a cero y **levanta el flag Z**, y
entonces las seis llamadas cargan en su lugar dos tablas cortas.

Una instrucción de dos bytes que son dos instrucciones distintas según por dónde
entres, y cada entrada elige un juego de tablas. Las cortas escriben 112 bytes
-catorce tiles, del 0x10 al 0x1D- encima de lo que ya había: son las letras de
HOLE IN ONE.

## Las dos tablas del rótulo se pasan ocho bytes

Se quedan cortas: dan 104 de los 112 bytes que hay que escribir. Como el
descompresor para por el puntero de VRAM y no por la fuente, sigue leyendo lo
que venga detrás. Los ocho últimos bytes del tile 0x1D salen de la cabecera de
la tabla de color, y los de la tabla de color, del principio del código de
0xBE0D.

Los dieciséis bytes están así en la VRAM del emulador. Y no se nota nunca,
porque el tile 0x1D no lo nombra nadie: las dos mitades del rótulo llegan al
0x1C.

## Los greens usan justo los tiles que el rótulo pisa

Los tres greens del modo de putt están dibujados con los tiles 0x10 a 0x1F, que
son los catorce que el rótulo sobrescribe más dos. Los dieciocho hoyos, en
cambio, no nombran ni uno de ese rango.

Por eso el cartucho puede dejar el rótulo puesto toda la partida sin recargar
nada -comprobado: las tablas de patrones y color salen idénticas a las del
título en seis volcados con el juego en marcha- y sólo tiene que recuperar las
tablas largas cuando toca patear.

## Diez columnas para el marcador, veinte para el campo

0x9571 escribe diez celdas por fila y salta veintidós, veinticuatro veces: el
panel ocupa las columnas 1 a 10. 0x9A66 vuelca las 480 celdas del hoyo en veinte
columnas por veinticuatro filas desde 0x180B, que es la columna 11. Ninguna de
las dos mitades se dibuja centrada, así que nunca se pisan.
