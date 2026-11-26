# Hole in One (HAL Laboratory, 1984) — a commented disassembly

A commented disassembly of the 16 KB MSX cartridge, reproducible byte for byte.

**[Read the work →](https://antxiko.github.io/HoleInOne-disassembly/)**
· [En castellano](README.es.md)

    make            # traces, builds the listing, reassembles it and runs the tests
    make verify     # the test that decides: reassembling must give back the ROM
    make sanity     # that not one byte is left unexplained
    make densidad   # how much is commented, routine by routine
    make web        # rebuilds the site

The ROM is **not distributed here**. Put your own dump in the root as
`holeinone.rom`, 16384 bytes, sha256

    14311cc241c53b6ebbf3b0d18101405a5584a259ab0fa265391abe2b791b9eab

`make comprueba` checks it.

## Where it stands

| | |
|---|---|
| reassembles byte for byte | yes |
| bytes explained | 16,384 of 16,384 (100%) |
| traced code | 6,065 bytes |
| identified data | 10,319 bytes across 57 named ranges |
| commented | 1,291 line comments, 42.0% |
| routines below 10% | 0 of 358 |

The annotations live apart from the listing, anchored to the address they
describe, so they survive a re-trace. What the `.notes` holds:

| | |
|---|---|
| named labels | 360 |
| anchored comments | 1235 |
| explained data ranges | 57 |

And the site's pictures are not captures: Python paints them by running the same
decompressors and the same script interpreter the Z80 runs, and they are checked
against openMSX's VRAM — **13,655 of 13,664 bytes identical** on the title
screen, and the **480 cells of every hole exact** across six in-game dumps.

## The course, read out of the maps

Eighteen holes, **par 72 and 6,430 metres**. Neither figure is stored anywhere:
the par is the tile that draws the tee, and the length is three ASCII digits
stuck behind the byte that closes each map.

## What is here

- `src/holeinone.asm` — the listing; generated, not hand-written
- `src/holeinone.notes` — the annotations, anchored to addresses
- `src/holeinone.entries` — the entry points, each one justified
- `docs/` — the site, in English and Spanish
- `tools/` — the tracer, the listing builder, and the decompressors and script
  interpreters that draw the site's images from the ROM

## The work

| | |
|---|---|
| [Getting started](docs/UNDER-THE-HOOD.md) | what you need and what each command does |
| [The game](docs/THE-GAME.md) | eighteen holes, par 72, and a shot decided on three swinging meters |
| [The cartridge](docs/UNDER-THE-HOOD.md) | two header hooks, and the `GOLF` command it registers in BASIC |
| [The code](docs/UNDER-THE-HOOD.md) | two sibling decompressors and three script interpreters |
| [Findings](docs/CURIOSITIES.md) | the hole header that is its own palette, and a wordmark that overruns |
| [In the emulator](docs/UNDER-THE-HOOD.md) | what can be measured, and how |
| [Open questions](docs/CURIOSITIES.md) | what is not settled yet |

See `LEGAL-NOTICE.md`.
