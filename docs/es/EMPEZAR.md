# Empezar

Un desensamblado comentado de **Hole in One**, el juego de golf que HAL
Laboratory sacó para MSX en 1984: un cartucho de 16 KB que se mapea en la
página 2 (0x8000-0xBFFF). Reensambla dando la ROM exacta, byte a byte, y cada
uno de sus 16.384 bytes está explicado.

## El cartucho no está aquí

Ningún repositorio distribuye el juego. Pon tu propio volcado en la raíz como
`holeinone.rom`, 16384 bytes, sha256

    14311cc241c53b6ebbf3b0d18101405a5584a259ab0fa265391abe2b791b9eab

`make comprueba` lo verifica.

## Qué hace cada orden

    make            traza el flujo, arma el listado, lo reensambla y pasa los tests
    make verify     la prueba que decide: reensamblar tiene que devolver la ROM
    make sanity     que ni un byte quede sin explicar, y que ningún dato salga como código
    make densidad   cuánto está comentado, rutina a rutina
    make web        rehace esta web dibujando las imágenes desde la ROM

## Cómo está montado

El listado no se edita a mano: `tools/mkasm.py` lo arma desde un trazado de flujo
y un fichero de notas ancladas a direcciones, así que los comentarios sobreviven
a un retrazado. El trazador sigue el flujo desde los puntos de entrada; los que
no puede deducir solo -el gancho de la interrupción y el del comando de BASIC-
van declarados en `src/holeinone.entries`, cada uno con su motivo.

Las imágenes tampoco son capturas: `tools/graficos.py` las dibuja ejecutando en
Python los mismos descompresores y el mismo intérprete de guiones que corre el
Z80. Si un rango o un formato estuvieran mal, saldría ruido en vez del campo.
