# Hole in One (HAL Laboratory, MSX1) - desensamblado
#
# El orden de las cosas: trazar el flujo -> generar el listado -> comprobar que
# vuelve a dar la ROM byte a byte -> las comprobaciones que el reensamblado NO
# cubre.
#
# La ROM no se distribuye. Hace falta en la raiz como holeinone.rom, y
# `make comprueba` verifica el sha256.

ROM      = holeinone.rom
# La cinta "Hole In One Extension Course" (1985), cara A. No se distribuye, como
# tampoco el cartucho: si no esta, `make web` sigue y solo avisa.
CINTA    = extension-course-a.cas
SHA      = 14311cc241c53b6ebbf3b0d18101405a5584a259ab0fa265391abe2b791b9eab
SRC      = src
WORK     = work
ORG      = 0x8000
TITULO   = HOLE IN ONE - HAL Laboratory - MSX1 - cartucho de 16 KB en la pagina 2

all: listado verify sanity test

$(ROM):
	@echo "=================================================================="
	@echo " Falta $(ROM), y este repositorio NO lo distribuye."
	@echo ""
	@echo " Es Hole in One (HAL Laboratory, 1984) para MSX, 16384 bytes exactos."
	@echo " Ponlo aqui con ese nombre. Para comprobar que es el mismo:"
	@echo "     shasum -a 256 $(ROM)"
	@echo "     $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(ROM)
	@echo "$(SHA)  $(ROM)" | shasum -a 256 -c -

# El trazado sigue el flujo desde los puntos de entrada. Los que no se pueden
# deducir estaticamente -ganchos de interrupcion, destinos de saltos
# indirectos- estan declarados en el .entries, cada uno con su justificacion.
$(WORK)/holeinone.trace.json: $(ROM) $(SRC)/holeinone.entries $(SRC)/holeinone.nocode
	@mkdir -p $(WORK)
	python3 tools/z80trace.py $(ROM) $(ORG) $(SRC)/holeinone.entries \
	        $(WORK)/holeinone $(SRC)/holeinone.nocode

trace: $(WORK)/holeinone.trace.json

listado: $(WORK)/holeinone.trace.json $(SRC)/holeinone.notes
	python3 tools/mkasm.py $(ROM) $(ORG) $(WORK)/holeinone.trace.json \
	        $(SRC)/holeinone.notes work/msx.sym $(SRC)/holeinone.asm "$(TITULO)"

# La prueba que decide si el desensamblado es fiable.
verify: $(SRC)/holeinone.asm $(ROM)
	@sh tools/verify_build.sh $(SRC)/holeinone.asm $(ROM) $(ORG)

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como
# codigo. El binario sale identico igual, porque los bytes no cambian; lo unico
# que cambia es lo que decimos de ellos.
sanity: $(WORK)/holeinone.trace.json
	@echo "=================================================================="
	@echo " ningun byte declarado como datos puede salir como codigo"
	@echo "=================================================================="
	@python3 tools/check_trace.py $(WORK)/holeinone.trace.json $(SRC)/holeinone.nocode
	@python3 tools/check_datos_como_codigo.py $(WORK) $(SRC)
	@echo "=================================================================="
	@echo " ningun punto de entrada puede caer dentro de una zona de datos"
	@echo "=================================================================="
	@python3 tools/check_entradas.py $(SRC)/holeinone.entries $(SRC)/holeinone.notes \
	        $(SRC)/holeinone.nocode
	@echo "=================================================================="
	@echo " ni un byte del cartucho sin asignar"
	@echo "=================================================================="
	@python3 tools/presupuesto.py $(WORK) $(SRC)

densidad:
	@python3 tools/densidad.py $(SRC)/holeinone.asm

test:
	@echo "=================================================================="
	@echo " Tests"
	@echo "=================================================================="
	@python3 -m unittest discover -s tests -v

# Dibuja los bloques de datos graficos declarados en el .notes, para MIRARLOS.
imagenes: $(ROM)
	@mkdir -p work/gfx
	python3 tools/dibuja.py $(ROM) $(ORG) $(SRC)/holeinone.notes work/gfx

# LA WEB
#
# Bilingue: el ingles en docs/ y el castellano en docs/es/. Las paginas se
# make_web.py, que declara las cifras medidas de ESTE cartucho.
# La web: en el repositorio solo van las paginas en markdown; GitHub Pages las
# convierte con Jekyll (tools/jekyll.py escribe su configuracion y plantillas).
# La portada la monta make_web.py con lo de tools/contenido_web.py. Para
# comprobar los enlaces se construye en local con el mismo Jekyll (3.10).
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web: $(ROM)
	@test -f tools/graficos.py && python3 tools/graficos.py $(ROM) $(ORG) docs/imagenes || echo '  (aun no hay graficos.py)'
	@mkdir -p work/campo
	python3 tools/campo.py $(ROM) $(ORG) work/campo/prueba.bin 0xC000 \
	        docs/imagenes/campo_propio.png
	@test -f $(CINTA) \
	  && python3 tools/campos_de_la_cinta.py $(ROM) $(ORG) $(CINTA) docs/imagenes \
	  || echo '  (sin $(CINTA): los tres campos de la cinta no se redibujan)'
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf work/_site
	$(JEKYLL) build -s docs -d work/_site
	python3 tools/check_enlaces.py work/_site

clean:
	rm -rf $(WORK)/holeinone.trace.json $(WORK)/holeinone.blocks

.PHONY: all comprueba trace listado verify sanity test densidad imagenes web clean
