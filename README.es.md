# Hole in One (HAL Laboratory, 1984) — desensamblado comentado

Un desensamblado comentado del cartucho de 16 KB para MSX, reproducible byte a
byte.

**[Leer el trabajo →](https://antxiko.github.io/HoleInOne-disassembly/es/)**
· [In English](README.md)

    make            # traza, arma el listado, lo reensambla y pasa los tests
    make verify     # la prueba que decide: reensamblar tiene que devolver la ROM
    make sanity     # que ni un byte quede sin explicar
    make densidad   # cuanto esta comentado, rutina a rutina
    make web        # rehace la web

La ROM **no se distribuye aqui**. Pon tu propio volcado en la raiz como
`holeinone.rom`, 16384 bytes, sha256

    14311cc241c53b6ebbf3b0d18101405a5584a259ab0fa265391abe2b791b9eab

`make comprueba` lo verifica.

## Como esta

| | |
|---|---|
| reensambla byte a byte | si |
| bytes explicados | 16.384 de 16.384 (100%) |
| codigo trazado | 6.065 bytes |
| datos identificados | 10.319 bytes en 57 rangos con nombre |
| comentado | 1.290 comentarios de linea, 41,9% |
| rutinas por debajo del 10% | 0 de 358 |

Las anotaciones viven aparte del listado, ancladas a la direccion que explican,
asi que sobreviven a un retrazado. Lo que hay en el `.notes`:

| | |
|---|---|
| etiquetas con nombre | 360 |
| comentarios anclados | 1235 |
| rangos de datos con explicación | 57 |

Y las imagenes de la web no son capturas: las pinta Python ejecutando los mismos
descompresores y el mismo interprete de guiones que corre el Z80, y estan
comprobadas contra la VRAM de openMSX — **13.655 de 13.664 bytes identicos** en
la pantalla de titulo, y **las 480 celdas de cada hoyo clavadas** en seis
volcados de partida.

## El campo, leido de los mapas

Dieciocho hoyos, **par 72 y 6.430 metros**. Ninguna de las dos cifras esta
guardada en ningun sitio: el par es el tile que dibuja el tee, y la longitud son
tres digitos ASCII pegados detras del byte que cierra cada mapa.

## Que hay aqui

- `src/holeinone.asm` — el listado; generado, no escrito a mano
- `src/holeinone.notes` — las anotaciones, ancladas a direcciones
- `src/holeinone.entries` — los puntos de entrada, cada uno justificado
- `docs/` — la web, en castellano y en ingles
- `tools/` — el trazador, el montador del listado, y los descompresores e
  interpretes de guion que dibujan las imagenes de la web desde la ROM

## El trabajo

| | |
|---|---|
| [Empezar](docs/es/EMPEZAR.md) | que hace falta y que hace cada orden |
| [El juego](docs/es/EL-JUEGO.md) | dieciocho hoyos, par 72, y un golpe que se decide en tres medidores |
| [El cartucho](docs/es/EL-CARTUCHO.md) | dos ganchos en la cabecera, y el comando `GOLF` que registra en BASIC |
| [El codigo](docs/es/EL-CODIGO.md) | dos descompresores hermanos y tres interpretes de guion |
| [Hallazgos](docs/es/HALLAZGOS.md) | la cabecera del hoyo que es su propia paleta, y un rotulo que se pasa de largo |
| [En el emulador](docs/es/EN-EL-EMULADOR.md) | que se puede medir, y como |
| [Preguntas abiertas](docs/es/PREGUNTAS-ABIERTAS.md) | lo que aun no esta cerrado |

Ver `AVISO-LEGAL.md`.
