# Lo que el cartucho dibuja

Debajo de cada imagen está de dónde sale y qué se está viendo.

![El campo entero: los dieciocho hoyos apilados en la tira de 20 × 415 casillas que forman de verdad, con el 1 abajo del todo y el 18 arriba. Está cortado en seis columnas de tres hoyos porque entero mide una casilla de ancho por veinte de alto; cada columna sigue por arriba de la de su derecha, y la fila con la que empieza cada una es la misma con la que acaba la anterior. Los números son los del hoyo, escritos con la fuente del propio cartucho. El río, el mar y el desierto cruzan las junturas sin cortarse: el campo es una isla](../imagenes/campo.png)

*<b>El campo entero</b>: los dieciocho hoyos apilados en la tira de 20 × 415 casillas que forman de verdad, con el 1 abajo del todo y el 18 arriba. Está cortado en seis columnas de tres hoyos porque entero mide una casilla de ancho por veinte de alto; cada columna sigue por arriba de la de su derecha, y la fila con la que empieza cada una es la misma con la que acaba la anterior. Los números son los del hoyo, escritos con la fuente del propio cartucho. El río, el mar y el desierto cruzan las junturas sin cortarse: el campo es <b>una isla</b>*

![Cuatro junturas de cerca —hoyos 1/2, 6/7, 11/12 y 17/18—, cinco filas a cada lado de la que comparten. El lago, la arena y la orilla siguen de un hoyo al otro sin un salto. La juntura de los hoyos 6 y 7 es la más floja de las diecisiete y aun así el desierto cruza entero](../imagenes/junturas.png)

*Cuatro junturas de cerca —hoyos 1/2, 6/7, 11/12 y 17/18—, cinco filas a cada lado de la que comparten. El lago, la arena y la orilla siguen de un hoyo al otro sin un salto. La juntura de los hoyos 6 y 7 es la más floja de las diecisiete y aun así el desierto cruza entero*

![SOUTH, el primero de los tres campos de la cinta Hole In One Extension Course (HAL, 1985). Par 72 y 6.147 metros, dieciocho hoyos que no están en el cartucho: se cargan en RAM desde la cinta y se juegan con CALL GOLF. Dibujados con el mismo intérprete y los mismos tiles que los del cartucho, porque es el mismo formato](../imagenes/cinta_south.png)

*<b>SOUTH</b>, el primero de los tres campos de la cinta <i>Hole In One Extension Course</i> (HAL, 1985). Par 72 y 6.147 metros, dieciocho hoyos que <b>no están en el cartucho</b>: se cargan en RAM desde la cinta y se juegan con <code>CALL GOLF</code>. Dibujados con el mismo intérprete y los mismos tiles que los del cartucho, porque es el mismo formato*

![Y SOUTH también es una sola tira, apilado de sur a norte igual que el del cartucho: la costa y el desierto cruzan las junturas sin cortarse. Su fila compartida coincide en el 72,6 % frente al 38,9 % de dos filas pegadas dentro de un mismo hoyo, y las diecisiete junturas superan esa base. Es un archipiélago](../imagenes/cinta_south_tira.png)

*Y SOUTH también es <b>una sola tira</b>, apilado de sur a norte igual que el del cartucho: la costa y el desierto cruzan las junturas sin cortarse. Su fila compartida coincide en el <b>72,6 %</b> frente al 38,9 % de dos filas pegadas dentro de un mismo hoyo, y las diecisiete junturas superan esa base. Es un archipiélago*

![WEST, el segundo de la cinta y el único par 73 de los cuatro campos: 6.540 metros, el más largo. Trae desiertos con cactus, acantilados negros y un hoyo final con gradas](../imagenes/cinta_west.png)

*<b>WEST</b>, el segundo de la cinta y el único <b>par 73</b> de los cuatro campos: 6.540 metros, el más largo. Trae desiertos con cactus, acantilados negros y un hoyo final con gradas*

![NORTH, el tercero: par 72 y 6.428 metros, casi los mismos que el campo del cartucho (6.430) y sin embargo dieciocho hoyos distintos. Su juntura es la que mejor encaja de los cuatro, un 73,5 %](../imagenes/cinta_north.png)

*<b>NORTH</b>, el tercero: par 72 y 6.428 metros, casi los mismos que el campo del cartucho (6.430) y sin embargo dieciocho hoyos distintos. Su juntura es la que mejor encaja de los cuatro, un <b>73,5 %</b>*

![Un campo que no está en la ROM. Dieciocho hoyos escritos con tools/campo.py en el formato del propio cartucho: calle de arena, un lago que cambia de lado, y una barra de agua arriba de tantas casillas como el número de hoyo. Están dibujados con el mismo intérprete que dibuja los de la ROM —si el formato estuviera mal entendido, aquí saldría ruido—](../imagenes/campo_propio.png)

*<b>Un campo que no está en la ROM.</b> Dieciocho hoyos escritos con <code>tools/campo.py</code> en el formato del propio cartucho: calle de arena, un lago que cambia de lado, y una barra de agua arriba de tantas casillas como el número de hoyo. Están dibujados con el <b>mismo</b> intérprete que dibuja los de la ROM —si el formato estuviera mal entendido, aquí saldría ruido—*

![Y el cartucho lo juega. Arrancado con la tecla pulsada, el campo puesto en 0xC000 y CALL GOLF tecleado en el BASIC: la exhibición dibuja el hoyo 2 generado —480 de 480 celdas— y el marcador lee su PAR 4 y sus 302 m, que no son los 168 m par 3 de la ROM. Capturado de openMSX por tools/omsx_call_golf.tcl](../imagenes/call_golf.png)

*Y el cartucho lo juega. Arrancado con la tecla pulsada, el campo puesto en 0xC000 y <code>CALL GOLF</code> tecleado en el BASIC: la exhibición dibuja el hoyo 2 <b>generado</b> —480 de 480 celdas— y el marcador lee su <b>PAR 4</b> y sus <b>302 m</b>, que no son los 168 m par 3 de la ROM. Capturado de openMSX por <code>tools/omsx_call_golf.tcl</code>*

![Los dieciocho hoyos del campo, dibujados uno a uno con el mismo intérprete de guiones que corre el Z80, siguiendo los punteros de 0x9C33. Que están bien no es una impresión: las 480 celdas de cada uno se compararon contra volcados de openMSX tomados con el juego en marcha, con cero diferencias](../imagenes/hoyos.png)

*<b>Los dieciocho hoyos del campo</b>, dibujados uno a uno con el mismo intérprete de guiones que corre el Z80, siguiendo los punteros de 0x9C33. Que están bien no es una impresión: las 480 celdas de cada uno se compararon contra volcados de openMSX tomados con el juego en marcha, con <b>cero diferencias</b>*

![La pantalla del título, montada con los pasos del propio cartucho: la rejilla de 0x8864 con el fondo a rayas, las dos mitades del rótulo y los créditos que le pasa 0x8954](../imagenes/titulo.png)

*La pantalla del título, montada con los pasos del propio cartucho: la rejilla de 0x8864 con el fondo a rayas, las dos mitades del rótulo y los créditos que le pasa 0x8954*

![El hoyo 1 entero, con el panel del marcador a la izquierda tal como lo escribe 0x9571. Par 4 y 331 metros: la calle sube entre árboles hasta un green con el lago detrás](../imagenes/hoyo_1.png)

*El hoyo 1 entero, con el panel del marcador a la izquierda tal como lo escribe 0x9571. Par 4 y 331 metros: la calle sube entre árboles hasta un green con el lago detrás*

![El hoyo 4, el par 5 más largo del campo con sus 556 metros. La mancha negra no es un fallo del dibujo: es el tile 0x00, que este hoyo declara como uno de sus tres materiales, y el juego lo pinta igual](../imagenes/hoyo_4.png)

*El hoyo 4, el par 5 más largo del campo con sus 556 metros. La mancha negra no es un fallo del dibujo: es el tile 0x00, que este hoyo declara como uno de sus tres materiales, y el juego lo pinta igual*

![El hoyo 2, el par 3 más corto: 168 metros de tee a green, casi todo agua por medio](../imagenes/hoyo_2.png)

*El hoyo 2, el par 3 más corto: 168 metros de tee a green, casi todo agua por medio*

![La misma pantalla con el otro texto. El montador de 0x8864 recibe una dirección y de ahí saca los tres renglones de abajo: con 0x8954 salen los créditos, y con 0x8975 el número de jugadores](../imagenes/menu.png)

*La misma pantalla con el otro texto. El montador de 0x8864 recibe una dirección y de ahí saca los tres renglones de abajo: con 0x8954 salen los créditos, y con 0x8975 el número de jugadores*

![El rótulo de cerca. Son los catorce tiles que cargan las dos tablas cortas de 0xBDAB y 0xBDDB, colocados en dos bloques de cinco filas por catorce columnas](../imagenes/rotulo.png)

*El rótulo de cerca. Son los catorce tiles que cargan las dos tablas cortas de 0xBDAB y 0xBDDB, colocados en dos bloques de cinco filas por catorce columnas*

![Los tres greens. Son el modo alternativo de 0xB1CB, y llevan el mismo formato de guión que los hoyos —480 celdas y un 0x21 al final— pero sin los tres dígitos de longitud detrás, porque en ese modo el intérprete no llega a leerlos. Con 109, 112 y 115 bytes cada uno son lo más apretado del cartucho](../imagenes/greens.png)

*Los tres greens. Son el modo alternativo de 0xB1CB, y llevan el mismo formato de guión que los hoyos —480 celdas y un 0x21 al final— pero sin los tres dígitos de longitud detrás, porque en ese modo el intérprete no llega a leerlos. Con 109, 112 y 115 bytes cada uno son lo más apretado del cartucho*

![Los 256 tiles con su color, tal como quedan en la VRAM después de descomprimir 0xB324 y 0xB971. Ahí está todo el campo: hierba, agua, arena, árboles, el tee, la bandera y la casa del club](../imagenes/tiles.png)

*Los 256 tiles con su color, tal como quedan en la VRAM después de descomprimir 0xB324 y 0xB971. Ahí está todo el campo: hierba, agua, arena, árboles, el tee, la bandera y la casa del club*

![Los diecinueve sprites de 16×16 que descomprime 0xBE0D en la tabla de patrones de sprite: el golfista, la bola y las flechas del medidor](../imagenes/sprites.png)

*Los diecinueve sprites de 16×16 que descomprime 0xBE0D en la tabla de patrones de sprite: el golfista, la bola y las flechas del medidor*

![La fuente con la que se escribe todo, del 0x20 al 0x5F. Es ASCII corriente, con la «m» de los metros y el © metidos donde caben](../imagenes/fuente.png)

*La fuente con la que se escribe todo, del 0x20 al 0x5F. Es ASCII corriente, con la «m» de los metros y el © metidos donde caben*
