; ==========================================================================
; HOLE IN ONE - HAL Laboratory - MSX1 - cartucho de 16 KB en la pagina 2
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; Etiquetas que no caen en ninguna posicion emitida del listado
; (destinos fuera del binario o dentro de una instruccion).
; ----------------------------------------------------------------------
suma_b_a_a:	equ 0x0933b
carga_las_tablas_del_rotulo:	equ 0x09506

; ----------------------------------------------------------------------
; DATOS cabecera_ab: Cabecera AB: firma, INIT=0x8028, STATEMENT=0x8010,
;   DEVICE=0, TEXT=0, seis bytes de relleno
;   0x8000..0x8010  (16 bytes)
DATA_cabecera_ab:
	defb 041h,042h,028h,080h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB(.............

; ======================================================================
; CODIGO 0x8010..0x8024  (20 bytes)
; ======================================================================


statement:		; Gancho de sentencia BASIC no reconocida; compara contra "GOLF"
	ld hl,0fd89h		;8010   ; compara los 4 bytes de (0xFD89) contra "GOLF" (0x8024)
	ld de,08024h		;8013
	ld b,004h		;8016
statement_compara_golf:		; El bucle de cuatro bytes que compara la sentencia entrante contra el texto "GOLF" de 0x8024
	ld a,(de)			;8018
	cp (hl)			;8019
	jr nz,statement_no_es_golf		;801a   ; si no coincide, corta con acarreo puesto (no reconocido)
	inc de			;801c
	inc hl			;801d
	djnz statement_compara_golf		;801e
	jr $+33		;8020   ; si coincide, salta a mitad de init sin repetir el chequeo de tecla
statement_no_es_golf:		; Sale con acarreo puesto: la BIOS entiende que el cartucho no reconoce la sentencia
	scf			;8022
	ret			;8023

; ----------------------------------------------------------------------
; DATOS texto_golf: Texto "GOLF" que compara STATEMENT contra la sentencia
;   BASIC entrante
;   0x8024..0x8028  (4 bytes)
DATA_texto_golf:
	defb 047h,04fh,04ch,046h	; 8024

; ======================================================================
; CODIGO 0x8028..0x84ee  (1222 bytes)
; ======================================================================


init:		; Punto de entrada que llama la BIOS tras la cabecera AB
	ld a,007h		;8028   ; fila 7 de la matriz del teclado, por BIOS SNSMAT
	call 00141h		;802a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 004h		;802d   ; el bit 2 de esa fila es la tecla ESC
	ret z			;802f   ; con ESC pulsada devuelve el control sin montar nada, y la maquina arranca en BASIC con el cartucho puesto: asi es como se carga la cara B de la cinta Extension Course
	ld hl,09c33h		;8030   ; dos punteros a datos por hoyo: 0x9C33 (18 hoyos) y 0x99DD
	ld (0e000h),hl		;8033
	ld hl,099ddh		;8036
	ld (0e002h),hl		;8039
	ld a,001h		;803c
	ld (0e004h),a		;803e   ; bandera de arranque en curso
init_monta_la_maquina:		; Coloca la pila bajo 0xF300, pone a cero 0xE005-0xE01E, monta SCREEN 2 y engancha la interrupcion
	ld sp,0f300h		;8041   ; pila justo debajo de la RAM que se va a limpiar
	ld hl,0e005h		;8044   ; borra de una tirada las variables de partida, de 0xE005 a 0xE01E
	ld de,0e006h		;8047
	ld bc,00019h		;804a   ; veinticinco repeticiones: 0xE005 se pone a mano y el ldir arrastra las otras veinticinco
	ld (hl),000h		;804d
	ldir		;804f
	ld a,012h		;8051   ; el TOP de fabrica: 0x12 es +18, un golpe por encima del par en cada uno de los dieciocho
	ld (0e018h),a		;8053
	call arranca_el_psg		;8056   ; deja el reproductor de PSG en reposo, sin ninguna pista sonando
	call monta_la_pantalla		;8059   ; monta SCREEN 2, engancha la interrupcion y decomprime la pantalla
	call monta_las_tablas_de_trigonometria		;805c   ; expande a RAM la curva de 0x9435, que la fisica del golpe lee por indice
	ld hl,0e006h		;805f
	inc (hl)			;8062   ; sube (0xE006) a uno un momento, para que pinta_el_top dibuje tambien el marcador del jugador 2
	push hl			;8063
	call pinta_el_top		;8064
	pop hl			;8067
	dec (hl)			;8068   ; y lo vuelve a bajar: en el menu no hay partida de dos en curso
arranca_la_exhibicion:		; Rellena 0xE021-0xE02B con 0xD1, deja correr la exhibicion de los dieciocho hoyos y luego pinta el menu
	ld hl,0e021h		;8069   ; rellena 0xE021-0xE02B con 0xD1 y arranca el primer hoyo
	ld de,0e022h		;806c
	ld bc,0000bh		;806f
	ld (hl),0d1h		;8072   ; 0xD1 en la fila de un sprite lo deja fuera de pantalla: las once variables de 0xE021 son la copia en RAM de los atributos de sprite
	ldir		;8074
	call exhibicion_arranca		;8076   ; la exhibicion: los dieciocho hoyos se dibujan solos, sin jugador
	ld hl,08975h		;8079
	call monta_la_rejilla		;807c   ; 0x8975 es el trozo del guion de arranque que escribe los rotulos del menu
	call vuelca_el_campo		;807f   ; sigue el arranque: dibuja el marcador y monta el buffer del campo
	call pinta_el_modo_elegido		;8082   ; escribe el rotulo del nivel y pone la flecha en 1 o 2 jugadores
	ld hl,0e900h		;8085   ; 0xE900 es el buffer del campo en RAM
	call restaura_el_campo		;8088   ; y de ahi se vuelca a la VRAM sin volver a interpretar el guion
espera_a_que_suelten:		; No sigue hasta que el mando deja de estar pulsado
	call espera_un_cuadro		;808b   ; un cuadro de espera: el mando se lee una vez por fotograma
	call lee_el_disparo		;808e   ; no entra al menu hasta que sueltan, o el mismo disparo que corta la exhibicion empezaria partida
	jr nz,espera_a_que_suelten		;8091
menu_espera:		; El bucle del menu: el disparo empieza la partida; la cruceta mueve el nivel (0xE005) y el numero de jugadores (0xE006)
	call tira_del_azar		;8093   ; bucle del menu: el disparo empieza la partida y la cruceta mueve las dos opciones
	call lee_el_disparo		;8096   ; el disparo empieza la partida
	jr nz,empieza_partida_nueva		;8099
	call lee_la_direccion		;809b   ; lee la cruceta ya filtrada contra la repeticion
	srl a		;809e   ; el bit 0 dice si hay direccion; lo que queda arriba dice cual
	jr nc,menu_espera		;80a0   ; sin bit 0 no hay nada que hacer: otra vuelta al bucle
	ld hl,0e005h		;80a2   ; tres casos segun el resultado: incrementar, decrementar o resetear
	jr z,menu_marca_un_jugador		;80a5   ; codigo 1: un solo jugador
	dec a			;80a7
	jr z,menu_sube_la_opcion		;80a8   ; codigo 3: sube el nivel, de AVERAGE a EXPERT y de EXPERT a PRO
	dec a			;80aa
	jr z,menu_marca_dos_jugadores		;80ab   ; codigo 5: dos jugadores
	ld a,(hl)			;80ad   ; cualquier otra direccion baja el nivel
	and a			;80ae
	jr z,menu_repinta		;80af   ; y en AVERAGE ya no baja mas
	dec (hl)			;80b1
	jr menu_repinta		;80b2
menu_marca_dos_jugadores:		; Deja (0xE006) a uno, que es la bandera de "hay segundo jugador"
	ld a,001h		;80b4   ; (0xE006) a uno: hay segundo jugador
	jr menu_guarda_los_jugadores		;80b6
menu_marca_un_jugador:		; Deja (0xE006) a cero
	xor a			;80b8   ; (0xE006) a cero: partida de uno
menu_guarda_los_jugadores:		; Escribe en (0xE006) lo que traiga A y repinta
	ld (0e006h),a		;80b9   ; solo queda escribirlo y repintar el menu
	jr menu_repinta		;80bc
menu_sube_la_opcion:		; Sube el nivel de dificultad (0xE005) sin pasar de dos: AVERAGE, EXPERT, PRO
	ld a,(hl)			;80be
	cp 002h		;80bf   ; tres niveles: 0 AVERAGE, 1 EXPERT, 2 PRO
	jr z,menu_repinta		;80c1   ; y en PRO ya no sube mas
	inc (hl)			;80c3
menu_repinta:		; Vuelve a dibujar el menu con la opcion elegida
	call pinta_el_modo_elegido		;80c4   ; vuelve a escribir el rotulo del nivel y la flecha de jugadores
menu_espera_a_soltar:		; Espera a que suelten antes de volver al bucle del menu
	call espera_un_cuadro		;80c7
	call lee_la_direccion		;80ca   ; no admite otra direccion hasta que sueltan la cruceta
	jr nz,menu_espera_a_soltar		;80cd
	jr menu_espera		;80cf
empieza_partida_nueva:		; Suena la pista 2, pone a cero los contadores de golpes y marcas, y arranca por el hoyo cero
	ld a,002h		;80d1   ; arranca una partida nueva: pista de PSG 2, contadores y hoyo a cero
	call suena_la_pista		;80d3   ; la pista 2 es la mas larga de las ocho: la musica de arranque de partida
	xor a			;80d6
	ld l,a			;80d7
	ld h,a			;80d8
	ld (0e014h),hl		;80d9   ; los dos acumulados de golpes de la partida, (0xE014) y (0xE016), a cero
	ld (0e016h),hl		;80dc
	ld (0e007h),a		;80df   ; turno del jugador 1
	ld (0e008h),a		;80e2   ; todavia no hay clasificacion entre los dos
	ld (0e454h),a		;80e5   ; (0xE454) es el numero de hoyo: la partida empieza por el 0
	call pinta_el_panel		;80e8   ; dibuja el marco del marcador con sus rotulos
	ld a,(0e006h)		;80eb   ; con dos jugadores no hay nada que borrar
	and a			;80ee
	jr nz,arranca_el_hoyo		;80ef
	ld hl,01862h		;80f1   ; con un solo jugador, BORRA las dos filas del marcador del segundo (0x1862 y 0x18E2)
	call borra_siete_celdas		;80f4
	ld hl,018e2h		;80f7   ; y la segunda fila de ese marcador, en VRAM 0x18E2
	call borra_siete_celdas		;80fa
arranca_el_hoyo:		; Limpia las variables del hoyo, escribe los textos, el marcador y dibuja el campo
	xor a			;80fd   ; arranca la partida: limpia variables, dibuja el texto, el marcador y el hoyo 0
	ld l,a			;80fe
	ld h,a			;80ff
	ld (0e012h),hl		;8100   ; los dos contadores de 0xE012 a cero
	ld (0e01ah),hl		;8103   ; los golpes de este hoyo, uno por jugador, en (0xE01A) y (0xE01B)
	ld (0e00fh),a		;8106   ; apaga el modo alternativo: se empieza con la vista completa del hoyo
	ld (0e009h),hl		;8109   ; el estado de turno de los dos jugadores, (0xE009) y (0xE00A), a cero
	call esconde_los_sprites_de_la_bandera		;810c   ; quita del minimapa la marca del hoyo anterior
	call pinta_el_top		;810f   ; repinta el TOP y las dos puntuaciones
	call elige_el_hoyo		;8112   ; interpreta el guion del hoyo: rejilla, bandera, tee, par y metros
	call guarda_el_campo		;8115   ; guarda el campo recien dibujado en el buffer de 0xE900
	ld a,(0e454h)		;8118   ; en el primer hoyo, monta tambien las tablas de patrones y color
	and a			;811b
	call z,carga_las_tablas		;811c
	ld hl,0e00bh		;811f   ; copia las coordenadas de bandera calculadas a la posicion inicial de la bola
	ld a,(0e455h)		;8122
	ld (hl),a			;8125   ; el mismo tee para los dos jugadores: (0xE00B) y (0xE00C)
	inc hl			;8126
	ld (hl),a			;8127
	inc hl			;8128
	ld a,(0e456h)		;8129   ; y la fila del tee en (0xE00D) y (0xE00E)
	ld (hl),a			;812c
	inc hl			;812d
	ld (hl),a			;812e
prepara_el_turno:		; Deja IY en las variables del jugador que toca: 0xE009, o una mas en el modo alternativo
	call elige_quien_juega		;812f   ; IY=0xE009 en modo normal, +1 en el alternativo (variables del jugador 2)
	call marca_de_quien_es_el_turno		;8132   ; pone la flecha en la casilla del jugador al que le toca
	ld a,(0e007h)		;8135   ; 0 es el jugador 1 y 1 el jugador 2
	ld iy,0e009h		;8138   ; IY apunta al estado de turno del jugador: 0xE009 o 0xE00A
	and a			;813c
	jr z,mira_si_toca_el_alternativo		;813d
	inc iy		;813f
mira_si_toca_el_alternativo:		; Pone A a uno si el jugador va por el tercer golpe, que es lo que enciende el modo alternativo
	ld a,(iy+000h)		;8141
	cp 002h		;8144   ; estado 2: ese jugador ya tiene la bola en el green
	ld a,000h		;8146   ; y entonces el golpe se juega en la vista alternativa, la del green
	jr nz,arranca_el_golpe		;8148
	inc a			;814a
arranca_el_golpe:		; Cuenta el tiro, guarda la posicion previa como tee y entra en la secuencia de golpe
	ld (0e00fh),a		;814b   ; arranca la secuencia de golpe: cuenta el tiro y guarda la posicion previa como tee
	inc (iy+011h)		;814e   ; (iy+0x11) es el contador de golpes del jugador en este hoyo
	call pinta_el_top		;8151   ; el golpe nuevo ya cuenta en el marcador
	call repinta_el_campo		;8154   ; redibuja el campo, o el green si toca la vista alternativa
	call pinta_hoyo_y_par		;8157   ; escribe el numero de hoyo y su par
	call lee_el_jugador		;815a   ; deja HL en la posicion guardada del jugador que juega
	ld a,(0e007h)		;815d   ; y con A=(0xE007) la copia a las variables de trabajo 0xE02F/0xE032
	call pon_al_segundo_en_su_tee		;8160
	ld a,(0e02fh)		;8163   ; guarda esa posicion como el tee de este golpe, por si hay que volver a ella
	ld (0e010h),a		;8166
	ld a,(0e032h)		;8169
	ld (0e011h),a		;816c
	call lee_la_posicion_del_hoyo		;816f   ; coloca al segundo jugador si toca y guarda el palo elegido en (iy+9)
	ld a,(iy+009h)		;8172   ; (iy+9) es el palo con el que se quedo ese jugador
	ld (0e042h),a		;8175
	call golpe_arranca		;8178   ; aqui va el golpe entero: medidor, vuelo, botes y rodado
	ld a,(0e042h)		;817b   ; y al volver se guarda el palo que quedo elegido
	ld (iy+009h),a		;817e
	ld a,(0e00fh)		;8181   ; si durante el golpe se encendio el modo alternativo, el turno se cierra por otro lado
	and a			;8184
	jp nz,prepara_la_pantalla_de_turno		;8185
	ld hl,(0e060h)		;8188   ; compara la posicion final con la del hoyo: si coincide, es HOLE IN ONE
	ld a,(0e02fh)		;818b
	cp l			;818e   ; compara la columna final de la bola con la del hoyo
	jr nz,mira_como_ha_quedado		;818f
	ld a,(0e032h)		;8191   ; y la fila; si las dos coinciden, es un HOLE IN ONE
	cp h			;8194
	jp z,pasa_a_la_fanfarria		;8195
mira_como_ha_quedado:		; Espera, recarga los patrones y clasifica el angulo para decidir que ha pasado con el golpe
	xor a			;8198   ; espera, decomprime patrones y clasifica el angulo antes de mirar el resultado
	ld (0e034h),a		;8199   ; (0xE034) a cero: la bola deja de estar animada
	call pinta_la_bola		;819c   ; la dibuja parada donde haya caido
	ld b,03ch		;819f   ; 0x3C son sesenta cuadros, un segundo de MSX
	call espera_b_cuadros		;81a1
	call recarga_el_tercer_tercio		;81a4   ; vuelve a decomprimir el tercer tercio de patrones, que el golpe pisa
	call clasifica_la_caida		;81a7   ; lee lo que hay bajo la bola y levanta una de las cinco banderas de terreno
	ld a,(0e054h)		;81aa   ; si el golpe sigue ocupado, retrasa el mensaje de resultado
	ld b,a			;81ad
	ld a,(0e056h)		;81ae
	or b			;81b1
	jr nz,vuelve_al_tee_por_ob		;81b2
	ld a,(0e059h)		;81b4   ; comprueba (0xE059) antes de mirar los otros dos flags de estado
	and a			;81b7
	jr nz,muestra_el_mensaje_de_bunker		;81b8   ; (0xE059) es el bunker
	ld a,(0e058h)		;81ba
	and a			;81bd   ; (0xE058) es el green: la bola ya esta en el, y el turno cambia de vista
	jr nz,la_bola_llega_al_green		;81be
	ld a,(0e057h)		;81c0
	and a			;81c3   ; (0xE057) es el agua
	jr nz,cae_en_el_agua		;81c4
	ld de,087b5h		;81c6   ; elige uno de dos textos de resultado segun (0xE05A)
	ld a,(0e05ah)		;81c9
	and a			;81cc   ; sin (0xE05A) el mensaje es FAIRWAY; con el, ROUGH
	jr z,muestra_el_mensaje		;81cd
	ld de,087bdh		;81cf   ; ROUGH, el mensaje de 0x87BD
muestra_el_mensaje:		; Escribe el mensaje elegido y vuelve al bucle del turno
	call muestra_texto_y_espera		;81d2   ; muestra el mensaje elegido y vuelve al bucle principal
	jp avanza_el_estado_del_turno		;81d5
muestra_el_mensaje_de_bunker:		; Escribe BUNKER y vuelve al bucle del turno
	ld de,087c5h		;81d8   ; sigue mirando (0xE059) y (0xE05A) para decidir el mensaje si no era ese caso
	call muestra_texto_y_espera		;81db   ; BUNKER, el mensaje de 0x87C5
	jr avanza_el_estado_del_turno		;81de
cae_en_el_agua:		; La bola ha caido al agua: la deja en el punto en el que entro y suma un golpe de penalizacion
	ld a,(0e04dh)		;81e0   ; copia golpes/par a 0xE02F/0xE032 e incrementa el par del hoyo (iy+0x11)
	ld (0e02fh),a		;81e3   ; la bola se queda donde entro en el agua, no donde acabo
	ld a,(0e04eh)		;81e6
	ld (0e032h),a		;81e9
	inc (iy+011h)		;81ec   ; y el agua cuesta un golpe de penalizacion
	ld de,087cdh		;81ef   ; WATER HAZARD, el mensaje de 0x87CD
	call muestra_texto_y_espera		;81f2
	call pinta_la_bola		;81f5   ; la dibuja ya en el punto de entrada
	jr avanza_el_estado_del_turno		;81f8
vuelve_al_tee_por_ob:		; Fuera de limites: escribe OB, devuelve la bola al sitio desde el que se tiro y suma un golpe
	call 00090h		;81fa   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | arranca el hoyo: inicializa el PSG, muestra un texto y copia golpes/par
	call reposo_del_jugador		;81fd   ; deja al golfista en su postura de reposo
	ld de,087dbh		;8200
	call muestra_texto_y_espera		;8203   ; muestra el mensaje asociado a este arranque de hoyo
	ld a,(0e010h)		;8206   ; vuelve al tee de este golpe: fuera de limites se repite el tiro
	ld (0e02fh),a		;8209
	ld a,(0e011h)		;820c
	ld (0e032h),a		;820f
	inc (iy+011h)		;8212   ; y tambien cuesta un golpe de penalizacion
	xor a			;8215
	ld (0e034h),a		;8216   ; la bola vuelve a estar quieta
	ld a,(iy+000h)		;8219
	and a			;821c
	call nz,pinta_la_bola		;821d   ; si el jugador ya estaba jugando, la redibuja
	jr avanza_el_estado_del_turno		;8220
la_bola_llega_al_green:		; La bola esta en el green: estado 2, escribe los golpes que ha costado con su ON, y el turno siguiente se juega en la vista del green
	ld (iy+000h),002h		;8222   ; secuencia de fin de hoyo: decomprime patrones, muestra el texto y el par
	call proyecta_a_pantalla		;8226   ; recalcula la posicion en pantalla para la vista del green
	call recarga_el_tercer_tercio		;8229
	ld de,087e0h		;822c
	call escribe_dos_lineas		;822f   ; escribe ON, el mensaje de 0x87E0
	ld a,(iy+011h)		;8232   ; y encima le mete los golpes que ha costado llegar: sale "N ON"
	ld hl,01a63h		;8235
	call pinta_dos_cifras		;8238
	ld b,078h		;823b   ; 0x78 son ciento veinte cuadros, dos segundos leyendo el aviso
	call espera_b_cuadros		;823d
avanza_el_estado_del_turno:		; Sube el estado del jugador (iy+0) si estaba a cero
	ld a,(iy+000h)		;8240
	and a			;8243   ; el estado solo sube desde cero: los estados 2 y 3 ya los pone quien toca
	jr nz,guarda_golpes_y_par		;8244
	inc (iy+000h)		;8246
guarda_golpes_y_par:		; Deja la posicion en el registro del jugador, en los campos +0 y +2
	call lee_el_jugador		;8249   ; guarda golpes y par en el registro (offsets 0 y +2)
	ld a,(0e02fh)		;824c
	ld (hl),a			;824f   ; la columna en el campo +0 del registro del jugador
	inc hl			;8250
	inc hl			;8251
	ld a,(0e032h)		;8252
	ld (hl),a			;8255   ; y la fila en el campo +2
	jp prepara_el_turno		;8256   ; y vuelta al turno siguiente
pasa_a_la_fanfarria:		; Corta por lo sano hacia la musica de fin de hoyo
	call reposo_del_jugador		;8259   ; el hoyo en uno se salta el mensaje de terreno y va derecho a la fanfarria
	jr fanfarria_de_fin_de_hoyo		;825c
prepara_la_pantalla_de_turno:		; Con la bola lejos del hoyo, espera y recarga patrones antes de seguir
	ld a,(0e055h)		;825e   ; si la bola no esta muy cerca del hoyo, espera y decomprime antes de continuar
	and a			;8261   ; con (0xE055) puesto, la bola quedo cerca y no hace falta la espera
	jr nz,elige_el_sprite_del_jugador		;8262
	ld b,03ch		;8264
	call espera_b_cuadros		;8266   ; espera 60 fotogramas antes de decomprimir los patrones de la pantalla de turno
	call recarga_el_tercer_tercio		;8269   ; decomprime el tercer tercio para la pantalla de turno
	ld a,(0e054h)		;826c
	and a			;826f   ; sin (0xE054) no hubo salida de campo: el turno sigue normal
	jr z,avanza_el_estado_del_turno		;8270
	call pon_la_bola_en_el_tee		;8272   ; coloca la bola en el tee y cambia el turno al otro jugador
	xor a			;8275
	ld (0e00fh),a		;8276
	ld (iy+000h),001h		;8279   ; el otro jugador arranca en el estado 1
	ld hl,0e007h		;827d
	push hl			;8280
	ld a,(hl)			;8281
	push af			;8282
	xor 001h		;8283   ; le da la vuelta al turno un momento para dejar al otro en reposo
	ld (hl),a			;8285
	call reposo_del_jugador		;8286
	pop af			;8289
	pop hl			;828a
	ld (hl),a			;828b   ; y devuelve el turno a quien estaba
	jr avanza_el_estado_del_turno		;828c
elige_el_sprite_del_jugador:		; Atributos en 0x1B00 en modo normal, cuatro mas alla en el alternativo
	ld a,(0e007h)		;828e   ; VRAM 0x1B00 en modo normal, +4 en el alternativo (jugador 2)
	and a			;8291
	ld hl,01b00h		;8292   ; 0x1B00 es la tabla de atributos de sprite
	jr z,coloca_el_sprite_del_hoyo		;8295
	inc hl			;8297   ; cuatro bytes mas: el segundo sprite
	inc hl			;8298
	inc hl			;8299
	inc hl			;829a
coloca_el_sprite_del_hoyo:		; Escribe las coordenadas del sprite de la bandera
	ld a,(0e05fh)		;829b
	sub 002h		;829e   ; el sprite se dibuja dos filas por encima de la casilla
	call escribe_en_vram		;82a0
	ld a,(0e05eh)		;82a3
	dec a			;82a6   ; y una columna a la izquierda
	call escribe_en_vram		;82a7
	inc hl			;82aa
	ld a,004h		;82ab   ; el patron 4 es la banderita del hoyo
	call 0004dh		;82ad   ; BIOS WRTVRM - Writes data in VRAM
fanfarria_de_fin_de_hoyo:		; Pista de PSG 4, sesenta fotogramas de espera y estado 3
	ld a,004h		;82b0   ; fanfarria de fin de hoyo: pista de PSG 4, espera 60 fotogramas
	call suena_la_pista		;82b2   ; la pista 4 es la fanfarria: la bola ha entrado
	ld b,03ch		;82b5
	call espera_b_cuadros		;82b7
	ld (iy+000h),003h		;82ba   ; estado 3: el hoyo esta cerrado para ese jugador
	call reposo_del_jugador		;82be
	call recarga_el_tercer_tercio		;82c1   ; decomprime dos tercios mas de patrones para la pantalla de resultado
	ld a,(iy+011h)		;82c4   ; golpes del jugador menos el par del hoyo, con signo en BC
	ld hl,0e01ch		;82c7
	sub (hl)			;82ca
	ld c,a			;82cb
	ld b,000h		;82cc
	jr nc,elige_el_contador_del_jugador		;82ce   ; con menos golpes que el par, BC queda negativo
	dec b			;82d0
elige_el_contador_del_jugador:		; Puntero a 0xE014, o dos mas alla si toca el segundo
	ld hl,0e014h		;82d1   ; elige puntero de 0xE014 o +2 segun el modo (0xE007)
	ld a,(0e007h)		;82d4
	and a			;82d7
	jr z,recorre_la_tabla_de_mensajes		;82d8
	inc hl			;82da
	inc hl			;82db
recorre_la_tabla_de_mensajes:		; Lee un puntero de la tabla y lo desplaza BC posiciones para sacar el texto
	ld e,(hl)			;82dc   ; lee un puntero de una tabla y lo desplaza BC posiciones (candidato a lista de sonido/mensaje)
	inc hl			;82dd
	ld d,(hl)			;82de
	ex de,hl			;82df
	add hl,bc			;82e0
	ex de,hl			;82e1
	ld (hl),d			;82e2
	dec hl			;82e3
	ld (hl),e			;82e4
	call pinta_el_top		;82e5   ; y el marcador ya lleva el nuevo acumulado
	ld de,0875dh		;82e8   ; dibuja el marcador y prepara el mensaje de resultado del hoyo
	ld a,(iy+011h)		;82eb   ; con un solo golpe no hay cuenta que hacer: es HOLE IN ONE
	cp 001h		;82ee
	jr z,resultado_del_hoyo		;82f0
	ld a,(0e01ch)		;82f2   ; golpes menos par, invertido y con margen de 3: indice de mensaje 0-6
	sub (iy+011h)		;82f5
	neg		;82f8   ; se le da la vuelta para que el mejor resultado sea el indice 0
	add a,003h		;82fa   ; mas tres: albatros queda en 0 y el par en 3
	cp 007h		;82fc   ; por encima de triple bogey no hay mensaje
	jr nc,cierra_el_hoyo		;82fe
	add a,a			;8300   ; indice doblado: la tabla es de punteros de 16 bits
	ld e,a			;8301
	ld d,000h		;8302
	ld hl,087f0h		;8304
	add hl,de			;8307
	ld e,(hl)			;8308
	inc hl			;8309
	ld d,(hl)			;830a
resultado_del_hoyo:		; Golpes menos par: elige el mensaje y la pista de sonido que le toca al resultado
	call escribe_dos_lineas		;830b   ; sigue el flujo de resultado: golpes menos par, mensaje y sonido
	ld a,(0e01ch)		;830e
	dec a			;8311   ; el par menos uno
	sub (iy+011h)		;8312   ; menos los golpes: solo por debajo del par hay premio
	jr c,cierra_el_hoyo		;8315
	ld a,003h		;8317
	call suena_la_pista		;8319   ; la pista 3 es el aplauso
	ld b,064h		;831c   ; cien cuadros con el mensaje en pantalla
	call espera_b_cuadros		;831e
	call fundido_de_borde		;8321   ; dos pasadas de parpadeo del borde
	call fundido_de_borde		;8324
	ld a,007h		;8327   ; y ademas suena la pista de PSG 7
	call suena_la_pista		;8329
cierra_el_hoyo:		; Espera, reinicia el PSG y prepara el marcador del segundo jugador si lo hay
	ld b,078h		;832c
	call espera_b_cuadros		;832e   ; otros ciento veinte cuadros antes de pasar de hoyo
	call 00090h		;8331   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | reinicia el PSG y prepara el marcador de resultado del segundo jugador si toca
	ld a,(0e006h)		;8334   ; con un jugador, dibuja directamente el marcador simple
	and a			;8337   ; con un solo jugador no hay segundo turno que comprobar
	jr z,clasifica_las_puntuaciones		;8338
	ld a,(0e007h)		;833a
	ld hl,0e009h		;833d
	and a			;8340
	jr nz,mira_si_quedan_turnos		;8341
	inc hl			;8343   ; y apunta al estado del jugador 2 si el turno es del 1
mira_si_quedan_turnos:		; Con el jugador en su tercer golpe vuelve al bucle de juego en vez de cerrar
	ld a,(hl)			;8344
	cp 003h		;8345   ; estado 3 es hoyo cerrado
	jr z,clasifica_las_puntuaciones		;8347   ; con los dos cerrados, se clasifica y se pasa de hoyo
	jp avanza_el_estado_del_turno		;8349   ; si al otro le queda, vuelve al bucle del turno
clasifica_las_puntuaciones:		; Compara los dos bytes de 0xE01A y deja -1, 0 o 1 en (0xE008)
	ld hl,0e01ah		;834c   ; compara (0xE01A) y clasifica en -1/0/1 para (0xE008)
	ld a,(hl)			;834f   ; los golpes del jugador 1 contra los del 2
	inc hl			;8350
	cp (hl)			;8351
	ld a,000h		;8352   ; empate: 0
	jr z,pasa_al_hoyo_siguiente		;8354
	jr c,guarda_la_clasificacion		;8356
	inc a			;8358   ; el jugador 2 ha hecho mas golpes: 1
guarda_la_clasificacion:		; Escribe en (0xE008) el resultado de la comparacion
	ld (0e008h),a		;8359
pasa_al_hoyo_siguiente:		; Sube (0xE454); con los dieciocho completos, cierra la ronda
	ld hl,0e454h		;835c   ; avanza al siguiente hoyo; con los 18 completos, cierra la ronda y vuelve al menu
	inc (hl)			;835f   ; uno mas
	ld a,(hl)			;8360
	cp 012h		;8361   ; 0x12 son los dieciocho hoyos
	jr nc,cierra_la_ronda		;8363
	xor a			;8365
	ld (0e00fh),a		;8366   ; el hoyo nuevo empieza con la vista completa
	call vuelca_el_campo		;8369   ; tras cerrar la ronda, redibuja el campo y espera un momento antes del menu
	ld b,03ch		;836c
	call espera_b_cuadros		;836e   ; un segundo de campo antes del hoyo siguiente
	jp arranca_el_hoyo		;8371
cierra_la_ronda:		; Escribe el texto de cierre y se queda con la mejor de las dos marcas
	call esconde_los_sprites_de_la_bandera		;8374   ; muestra un texto de resultado y compara dos posiciones (min/max)
	ld de,087e5h		;8377   ; HOLE OUT, el mensaje de 0x87E5: la vuelta esta terminada
	call muestra_texto_y_espera		;837a
	ld hl,(0e018h)		;837d   ; el record contra el total del jugador 1
	ld de,(0e014h)		;8380
	rst 20h			;8384   ; BIOS DCOMPR: compara HL con DE y deja el signo en el acarreo
	jp m,guarda_la_mejor_marca		;8385   ; si el record ya era menor, se queda como esta
	ex de,hl			;8388
guarda_la_mejor_marca:		; Con dos jugadores compara tambien (0xE016) y guarda la menor
	ld a,(0e006h)		;8389   ; compara con (0xE016) y guarda el menor de los dos en (0xE018)
	and a			;838c
	jr z,vuelve_al_menu		;838d   ; con un solo jugador ya esta decidido
	ld de,(0e016h)		;838f   ; y si hay dos, tambien contra el total del jugador 2
	rst 20h			;8393
	jp m,vuelve_al_menu		;8394
	ex de,hl			;8397
vuelve_al_menu:		; Deja la mejor marca en (0xE018) y salta al menu
	ld (0e018h),hl		;8398
	call pinta_el_top		;839b   ; lo ensena antes de volver al menu
	jp arranca_la_exhibicion		;839e   ; y el menu vuelve a arrancar por la exhibicion
repinta_el_campo:		; Redibuja: el guion de hoyo si el modo alternativo esta puesto, y si no la rejilla ya montada
	call pon_los_sprites_de_la_bandera		;83a1   ; la marca del hoyo en el minimapa
	ld a,(0e00fh)		;83a4
	and a			;83a7   ; en la vista del green el campo se vuelve a interpretar del guion
	jp nz,elige_el_hoyo		;83a8
	jp vuelca_el_campo		;83ab   ; y en la normal basta con volcar el buffer de 0xE900
elige_quien_juega:		; Deja el turno en el jugador 1 y, si hay dos, decide de quien es segun las puntuaciones
	xor a			;83ae   ; deja el turno en el jugador 1 y, si hay dos, decide quien sigue segun las puntuaciones
	ld (0e007h),a		;83af
	ld a,(0e006h)		;83b2
	and a			;83b5
	ret z			;83b6   ; con un solo jugador siempre juega el 1
	ld a,(0e008h)		;83b7   ; con el segundo jugador tambien a cero, no hay mas turnos que jugar
	and a			;83ba
	jr nz,mira_el_marcador_del_otro		;83bb   ; con el hoyo anterior desempatado, manda quien lo gano
	ld a,(0e009h)		;83bd
	and a			;83c0   ; y si el jugador 1 no ha empezado, le toca a el
	ret z			;83c1
mira_el_marcador_del_otro:		; Si el segundo jugador tiene marca, sigue comparando
	ld a,(0e00ah)		;83c2
	and a			;83c5   ; si el 2 tampoco ha empezado, pasa el turno
	jr nz,compara_las_puntuaciones		;83c6
pasa_el_turno:		; Deja (0xE007) a uno: le toca al otro
	ld a,001h		;83c8
	ld (0e007h),a		;83ca
	ret			;83cd
compara_las_puntuaciones:		; Con las dos puntuaciones de 0xE009 decide el turno y si se enciende el modo alternativo (0xE00F)
	ld hl,(0e009h)		;83ce   ; compara las puntuaciones de (0xE009) para decidir el modo alternativo (0xE00F)
	ld a,h			;83d1
	cp l			;83d2   ; compara el estado del jugador 2 con el del 1
	jr c,pasa_el_turno		;83d3   ; el que va mas atrasado juega antes
	ret nz			;83d5   ; con estados distintos ya esta decidido
	cp 002h		;83d6
	jr c,decide_por_distancia		;83d8   ; con los dos por debajo del estado 2 decide la distancia
	ld a,001h		;83da
	ld (0e00fh),a		;83dc   ; los dos en el green: se enciende la vista alternativa
	ld hl,0e00ch		;83df
	ld a,001h		;83e2
	call pon_al_segundo_en_su_tee		;83e4   ; reparte el resultado en 0xE00B/0xE00C segun quien va primero
	ld hl,0e00bh		;83e7
	xor a			;83ea
	call pon_al_segundo_en_su_tee		;83eb
decide_por_distancia:		; Mide la distancia de los dos jugadores a la bandera y deja jugar al que este mas lejos
	ld a,001h		;83ee   ; compara los resultados de 0x8413 con A=1 y A=0 para decidir el turno
	call distancia_a_la_bandera		;83f0   ; distancia del jugador 2 a la bandera
	ld b,a			;83f3
	push bc			;83f4
	ld a,000h		;83f5
	call distancia_a_la_bandera		;83f7   ; y la del jugador 1
	pop bc			;83fa
	cp b			;83fb   ; en golf tira antes el que esta mas lejos
	ret nc			;83fc
	jr pasa_el_turno		;83fd
pon_al_segundo_en_su_tee:		; Copia las dos coordenadas de (hl) a las variables de posicion del segundo jugador
	ld (0e007h),a		;83ff   ; coloca al segundo jugador en su propio tee, leido de (hl)/(hl+2)
	ld a,(hl)			;8402   ; la columna guardada del jugador
	ld (0e02fh),a		;8403
	inc hl			;8406
	inc hl			;8407
	ld a,(hl)			;8408   ; y su fila, dos bytes mas alla
	ld (0e032h),a		;8409
	xor a			;840c
	ld (0e034h),a		;840d   ; la bola arranca quieta
	jp pinta_la_bola		;8410   ; y se dibuja ya en su sitio
distancia_a_la_bandera:		; Distancia entre la posicion del jugador A y la de la bandera, por los dos ejes
	call elige_la_tabla_del_jugador		;8413
	ld a,(bc)			;8416
	sub (hl)			;8417   ; diferencia de columna contra la bandera
	jr nc,distancia_eje_y		;8418
	neg		;841a   ; en valor absoluto
distancia_eje_y:		; La diferencia absoluta del segundo eje, que es el otro sumando
	ld e,a			;841c   ; diferencia absoluta entre dos bytes de dos tablas paralelas
	inc bc			;841d
	inc hl			;841e
	inc hl			;841f
	ld a,(bc)			;8420
	sub (hl)			;8421   ; y lo mismo con la fila
	jr nc,distancia_junta_los_ejes		;8422
	neg		;8424
distancia_junta_los_ejes:		; Deja los dos catetos en L y E y pasa por 0x93A6 para juntarlos
	ld l,a			;8426
	jp junta_los_dos_catetos		;8427   ; con los dos catetos en L y E, 0x93A6 saca la hipotenusa aproximada
lee_el_jugador:		; Trae en A la bandera de turno (0xE007)
	ld a,(0e007h)		;842a
elige_la_tabla_del_jugador:		; HL a 0xE00B, o una mas si toca el segundo jugador
	ld hl,0e00bh		;842d
	and a			;8430   ; con el turno a cero, el jugador 1
	jr z,elige_la_posicion_del_hoyo		;8431
	inc hl			;8433   ; y con el turno a uno, la tabla del 2
elige_la_posicion_del_hoyo:		; BC a 0xE060 en modo normal y a 0xE05E en el alternativo
	ld bc,0e060h		;8434   ; BC=0xE060 en modo normal, 0xE05E en el alternativo (0xE00F)
	ld a,(0e00fh)		;8437
	and a			;843a
	ret z			;843b   ; en la vista normal, la bandera esta en (0xE060)
	ld bc,0e05eh		;843c
	ret			;843f
lee_la_posicion_del_hoyo:		; HL con la posicion del hoyo del modo que toque
	ld hl,(0e060h)		;8440
	ld a,(0e00fh)		;8443   ; y en la del green, en (0xE05E)
	and a			;8446
	jr z,apunta_a_la_bandera		;8447
	ld hl,(0e05eh)		;8449
apunta_a_la_bandera:		; Deja en (0xE040) el rumbo que va de la bola a la bandera
	call rumbo_hacia_el_punto		;844c
	ld (0e040h),a		;844f   ; el terreno bajo la bola queda en (0xE040)
	ret			;8452
rumbo_hacia_el_punto:		; Rumbo de 0 a 255 desde la posicion de partida del golpe hasta el punto que entra en HL
	push hl			;8453   ; calcula la diferencia de columna entre la posicion y (0xE011)
	ld l,h			;8454   ; se queda con el byte alto, que es la columna
	ld h,000h		;8455
	ld a,(0e011h)		;8457
	ld e,a			;845a
	ld d,000h		;845b
	and a			;845d
	sbc hl,de		;845e   ; menos la columna del tee
	ex (sp),hl			;8460   ; guarda esa diferencia y saca la otra de la pila
	ld h,000h		;8461   ; y la diferencia de fila contra (0xE010)
	ld a,(0e010h)		;8463
	ld e,a			;8466
	ld d,000h		;8467
	and a			;8469
	sbc hl,de		;846a
	pop de			;846c
	ld a,e			;846d   ; compara los signos de las dos diferencias para orientar el resultado
	xor d			;846e   ; signos distintos: el punto cae en diagonal
	jp m,rumbo_parte_por_dos		;846f
	ld a,l			;8472
	xor h			;8473   ; y aqui, signos iguales en el otro par
	jp p,rumbo_termina		;8474
rumbo_parte_por_dos:		; Baja un bit las dos diferencias a la vez, con su signo, hasta que quepan en ocho bits
	sra d		;8477   ; divide las dos diferencias por dos a la vez, arrastrando el signo
	rr e		;8479
	sra h		;847b
	rr l		;847d
rumbo_termina:		; Con las dos componentes ya recortadas, el arcotangente de 0x9358 cierra la cuenta
	jp rumbo_desde_las_componentes		;847f
proyecta_a_pantalla:		; Lleva la posicion de juego a coordenadas de pantalla indexando tabla_3x8 por el tipo de hoyo
	ld a,(0e01ch)		;8482   ; proyecta la posicion del juego a pantalla: indexa tabla_3x8 por tipo de hoyo
	sub 003h		;8485   ; el par del hoyo, tres, cuatro o cinco, menos tres
	add a,a			;8487
	add a,a			;8488
	add a,a			;8489   ; por ocho: cada par tiene su registro de ocho bytes
	ld hl,0e45bh		;848a
	add a,(hl)			;848d   ; mas (0xE45B), que dice cual de los cuatro zooms
	ld e,a			;848e
	ld d,000h		;848f
	ld hl,084eeh		;8491
	add hl,de			;8494
	ld a,(hl)			;8495   ; el factor de columna sale del campo +0
	ld (0e01dh),a		;8496   ; saca el factor de escala de columna (offset +0) y el de fila (offset +4)
	inc hl			;8499   ; y el de fila, cuatro bytes mas alla
	inc hl			;849a
	inc hl			;849b
	inc hl			;849c
	ld a,(hl)			;849d
	ld (0e01eh),a		;849e
	ld hl,0e060h		;84a1   ; distancia en columnas desde el hoyo, escalada por 0x93B7 con ese factor
	ld a,(0e02fh)		;84a4
	sub (hl)			;84a7   ; columnas de distancia entre la bola y la bandera
	ld e,a			;84a8
	ld a,(0e01dh)		;84a9
	call multiplica_con_signo		;84ac   ; escaladas por el factor del hoyo
	ld a,(0e05eh)		;84af   ; suma el offset de pantalla del hoyo (0xE05E) y guarda la columna final
	add a,l			;84b2   ; y sumadas al sitio de pantalla donde va la bandera
	ld (0e02fh),a		;84b3
	ld hl,0e061h		;84b6   ; repite el calculo para la fila con (0xE061) y (0xE05F)
	ld a,(0e032h)		;84b9
	sub (hl)			;84bc   ; lo mismo con las filas
	ld e,a			;84bd
	ld a,(0e01eh)		;84be
	call multiplica_con_signo		;84c1
	ld a,(0e05fh)		;84c4
	add a,l			;84c7
	ld (0e032h),a		;84c8
	ld a,(0e006h)		;84cb   ; con dos jugadores, elige la variable segun a quien le toca (0xE007)
	and a			;84ce
	ret z			;84cf   ; con un solo jugador no hay nada mas que hacer
	ld hl,0e009h		;84d0
	ld a,(0e007h)		;84d3
	and a			;84d6
	jr nz,sortea_el_signo		;84d7
	inc hl			;84d9
sortea_el_signo:		; Con el campo a 2, saca el signo del registro R de refresco de la memoria: el azar del cartucho
	ld a,(hl)			;84da   ; con (hl)==2, usa el registro R (refresco) como azar para elegir signo
	cp 002h		;84db   ; solo el estado 2, la bola en el green, sortea el desvio
	ret nz			;84dd
	ld a,r		;84de   ; el registro R de refresco de la memoria: el azar mas barato del Z80
	and 001h		;84e0
	ld a,002h		;84e2   ; dos columnas a la derecha
	jr nz,desplaza_la_columna		;84e4
	ld a,0feh		;84e6   ; o dos a la izquierda: 0xFE es el -2
desplaza_la_columna:		; Suma lo sorteado a (0xE02F)
	ld hl,0e02fh		;84e8
	add a,(hl)			;84eb   ; sumadas a la columna que se acaba de calcular
	ld (hl),a			;84ec
	ret			;84ed

; ----------------------------------------------------------------------
; DATOS tabla_3x8: Tres registros de ocho bytes, uno por par: los cuatro
;   primeros son escalas de columna y los cuatro siguientes de fila, elegidos
;   por (0xE45B); indexado desde 0x8491 con ((0xE01C)-3)*8
;   0x84ee..0x8506  (24 bytes)
DATA_tabla_3x8:
	defb 005h,005h,004h,004h,007h,009h,008h,007h	; 84ee  ........
	defb 006h,006h,005h,005h,008h,00bh,00ah,008h	; 84f6  ........
	defb 006h,007h,006h,006h,00ah,00dh,00ch,00ah	; 84fe  ........

; ======================================================================
; CODIGO 0x8506..0x8668  (354 bytes)
; ======================================================================


pon_la_bola_en_el_tee:		; Copia las coordenadas del hoyo a la posicion actual y calcula su columna de pantalla
	ld a,(0e02fh)		;8506   ; coloca la bola en el tee: copia las coordenadas del hoyo a la posicion actual
	ld (0e010h),a		;8509   ; guarda la posicion de partida de este golpe en (0xE010)
	ld a,(0e032h)		;850c
	ld (0e011h),a		;850f   ; y su fila en (0xE011)
	ld hl,(0e05eh)		;8512   ; calcula la columna de pantalla del hoyo con 0x8453
	call rumbo_hacia_el_punto		;8515
	add a,080h		;8518   ; mas 0x80: la brujula tiene el cero en el centro del byte
	ld (0e040h),a		;851a   ; y ese es el rumbo con el que se apunta al empezar: derecho a la bandera
	ld a,(0e060h)		;851d
	ld (0e02fh),a		;8520   ; la bola se coloca en la casilla del hoyo
	ld a,(0e061h)		;8523
	ld (0e032h),a		;8526   ; y en su fila
espera_a_que_pare:		; Da vueltas actualizando la posicion hasta que (0xE058) llega a cero
	call aplica_los_incrementos		;8529   ; espera a que (0xE058) llegue a cero, actualizando posicion cada vuelta
	call clasifica_la_caida		;852c   ; mira que hay bajo ella
	ld a,(0e058h)		;852f   ; (0xE058) es el green: hasta que sale de el, no para
	and a			;8532
	jr nz,espera_a_que_pare		;8533
	ret			;8535
pinta_el_top:		; Escribe las cuatro cifras del marcador: SHOTS de cada jugador y los acumulados TOP, 1UP y 2UP
	ld a,(0e01ah)		;8536   ; escribe SHOTS, los golpes que lleva el jugador 1 en este hoyo
	ld hl,018c7h		;8539   ; los golpes del jugador 1 van a VRAM 0x18C7
	call pinta_dos_cifras		;853c
	ld a,(0e006h)		;853f   ; con un solo jugador, la segunda casilla ni se toca
	and a			;8542
	ld a,(0e01bh)		;8543   ; y los del jugador 2 a 0x18E7
	ld hl,018e7h		;8546
	call nz,pinta_dos_cifras		;8549
	ld hl,(0e018h)		;854c   ; y las tres cifras con signo del marcador: TOP (el record), 1UP y 2UP
	ld de,01826h		;854f   ; el record va en VRAM 0x1826
	call pinta_numero_con_signo		;8552
	ld hl,(0e014h)		;8555   ; el acumulado del jugador 1 en 0x1846
	ld de,01846h		;8558
	call pinta_numero_con_signo		;855b
	ld a,(0e006h)		;855e
	and a			;8561
	ret z			;8562   ; con un jugador ya esta
	ld hl,(0e016h)		;8563
	ld de,01866h		;8566   ; y el del jugador 2 en 0x1866
pinta_numero_con_signo:		; Escribe un mas o un menos y detras el valor absoluto
	ld a,020h		;8569   ; dibuja un numero con signo: + o - segun sea positivo o negativo
	ex de,hl			;856b
	call escribe_en_vram		;856c   ; escribe primero un espacio donde ira el signo
	ex de,hl			;856f
	ld a,l			;8570   ; valor absoluto de HL para imprimir solo los digitos
	or h			;8571
	ld c,03ch		;8572   ; el cero lleva el tile 0x3C, que es un mas-menos: la vuelta va al par
	jr z,pinta_el_valor		;8574
	dec c			;8576   ; y si no es cero, 0x3B, el mas
	ld a,h			;8577
	and a			;8578
	jp p,recorta_a_dos_cifras		;8579   ; si HL es positivo no hay que negarlo
	xor a			;857c   ; niega HL de 16 bits: 0-L y luego 0-H con el acarreo
	sub l			;857d
	ld l,a			;857e
	sbc a,a			;857f
	sub h			;8580
	ld h,a			;8581
	ld c,03dh		;8582   ; 0x3D, el menos: la vuelta va por debajo del par
recorta_a_dos_cifras:		; Por encima de 99 escribe 99, que es lo que cabe
	ld a,h			;8584
	and a			;8585   ; con el byte alto a cero cabe en dos cifras
	jr z,pinta_el_valor		;8586
	ld l,063h		;8588   ; y si no, se escribe 99 y a otra cosa
pinta_el_valor:		; Manda el valor absoluto ya recortado al escritor de cifras
	ld a,l			;858a
	ex de,hl			;858b   ; DE trae la casilla de VRAM
	call pinta_dos_cifras		;858c
busca_hueco_a_la_izquierda:		; Retrocede por la VRAM hasta salir de los digitos, para colocar el signo pegado
	dec hl			;858f
	call 0004ah		;8590   ; BIOS RDVRM - Reads the content of VRAM | retrocede leyendo la VRAM hasta salir de los digitos
	cp 020h		;8593   ; un espacio: aqui cabe el signo
	jr z,escribe_el_signo		;8595
	cp 03ah		;8597   ; y todo lo que sea menor que '0' tambien vale
	jr c,busca_hueco_a_la_izquierda		;8599
escribe_el_signo:		; Deja el caracter en el hueco encontrado
	ld a,c			;859b   ; el signo que quedo guardado en C
	jp 0004dh		;859c   ; BIOS WRTVRM - Writes data in VRAM
pinta_dos_cifras:		; Escribe un numero de 0 a 99, recortando lo que se pase
	cp 064h		;859f   ; nada por encima de 99
	jr c,pinta_decenas_y_unidades		;85a1
	ld a,063h		;85a3   ; que se recorta a 99
pinta_decenas_y_unidades:		; Dos pasadas: primero de diez en diez y luego de uno en uno
	ld d,000h		;85a5   ; primera pasada, las decenas
	ld e,00ah		;85a7   ; restando de diez en diez
	call pinta_una_cifra		;85a9
	inc d			;85ac
	ld e,001h		;85ad   ; y la segunda, las unidades, de una en una
pinta_una_cifra:		; Entra con el codigo del caracter '0' menos uno ya en B
	ld b,02fh		;85af   ; 0x2F es el codigo del cero menos uno: cada resta sube un digito
divide_restando:		; Resta E de A contando en B: la division del cartucho, por restas
	inc b			;85b1   ; resta E de A repetidamente contando en B: division por resta
	sub e			;85b2   ; resta hasta que el acarreo dice que se ha pasado
	jr nc,divide_restando		;85b3
	add a,e			;85b5   ; y devuelve lo que se paso de mas: el resto
	push af			;85b6
	ld a,b			;85b7   ; compara el cociente contra 0x30 para decidir si ajustar D
	cp 030h		;85b8   ; 0x30 es el cero
	jr nz,escribe_la_cifra		;85ba
	inc d			;85bc   ; un cero a la izquierda en la primera pasada se escribe como espacio
	dec d			;85bd
	jr nz,escribe_la_cifra		;85be
	ld a,020h		;85c0   ; 0x20, el espacio
escribe_la_cifra:		; Manda el digito a la VRAM y recupera el resto
	call escribe_en_vram		;85c2
	pop af			;85c5   ; y recupera el resto para la pasada siguiente
	ret			;85c6
marca_de_quien_es_el_turno:		; Elige entre las dos casillas 0x18C2 y 0x18E2 segun (0xE007)
	ld hl,018c2h		;85c7   ; la casilla del jugador 1
	ld de,018e2h		;85ca   ; y la del jugador 2
	ld a,(0e007h)		;85cd
marca_elige_la_casilla:		; Intercambia las dos si toca el segundo jugador
	and a			;85d0
	jr z,marca_pinta_la_flecha		;85d1
	ex de,hl			;85d3   ; juega el 2: se cambian
marca_pinta_la_flecha:		; Pone la flecha en la casilla del que juega y borra la otra
	ld a,02fh		;85d4   ; 0x2F es la bola rellena que marca de quien es el turno
	call 0004dh		;85d6   ; BIOS WRTVRM - Writes data in VRAM
	ex de,hl			;85d9
	ld a,020h		;85da   ; y la otra casilla queda en blanco
	jp 0004dh		;85dc   ; BIOS WRTVRM - Writes data in VRAM
pinta_hoyo_y_par:		; Escribe el numero de hoyo y su par, y copia la cabecera del hoyo a la RAM
	ld a,(0e454h)		;85df   ; dibuja el numero de hoyo y el par en la VRAM (0x1927/0x1966) y copia su cabecera
	inc a			;85e2   ; el hoyo se ensena empezando por el 1, no por el 0
	ld hl,01927h		;85e3
	call pinta_dos_cifras		;85e6   ; el numero de hoyo va a VRAM 0x1927
	ld a,(0e01ch)		;85e9
	ld hl,01966h		;85ec   ; y su par a 0x1966
	call pinta_dos_cifras		;85ef
	ld hl,0e461h		;85f2   ; los tres digitos de la longitud, copiados del guion del hoyo
	ld de,01943h		;85f5   ; a VRAM 0x1943
	ld bc,00003h		;85f8
	call 0005ch		;85fb   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call pinta_el_desnivel		;85fe   ; el icono del palo
	jp pinta_el_viento		;8601   ; y el indicador de viento
pinta_el_medidor:		; Dibuja el estado del medidor de golpe que dice (0xE042)
	ld a,(0e042h)		;8604
	ld e,a			;8607   ; tres bytes por palo
	add a,a			;8608
	add a,e			;8609
	ld e,a			;860a
	ld d,000h		;860b
	ld hl,08668h		;860d
	add hl,de			;8610   ; la ficha del palo elegido en tabla_iconos_palo
	push hl			;8611   ; guarda el puntero del registro para usarlo despues de las dos copias
	inc hl			;8612
	ld de,01ae7h		;8613   ; las dos letras del palo (1W, 3I, PW...) a VRAM 0x1AE7
	ld bc,00002h		;8616
	call 0005ch		;8619   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,08695h		;861c   ; "CLUB", cuatro letras fijas
	ld de,01ae2h		;861f   ; a VRAM 0x1AE2
	ld bc,00004h		;8622
	call 0005ch		;8625   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;8628
	ld a,(0e005h)		;8629   ; en AVERAGE el icono va tal cual
	and a			;862c
	ld a,(hl)			;862d
	jr z,pinta_la_barra		;862e
	rra			;8630   ; y en EXPERT o PRO, a la mitad
pinta_la_barra:		; Escribe la barra del medidor y su tope
	add a,01ch		;8631   ; 0x1C es el primero de los cuatro dibujos de palo
	ld hl,01b22h		;8633   ; 0x1B22 es el patron del sprite 8, el que ensena el palo
	call escribe_en_vram		;8636
	ld a,00fh		;8639   ; color 15, blanco
	call 0004dh		;863b   ; BIOS WRTVRM - Writes data in VRAM
	dec hl			;863e   ; dos bytes atras, la columna del sprite
	dec hl			;863f
	ld a,028h		;8640
	call 0004dh		;8642   ; BIOS WRTVRM - Writes data in VRAM
	dec hl			;8645   ; y uno mas, su fila
	ld a,(0e042h)		;8646
	cp 00dh		;8649   ; los palos 13 y 14 son el putter
	ld a,0a7h		;864b   ; fila 0xA7: el palo se ve
	jr c,pinta_el_resto_del_medidor		;864d
	ld a,0d1h		;864f   ; fila 0xD1: por debajo de la pantalla, escondido
pinta_el_resto_del_medidor:		; Con el paso por debajo de 13 vuelve por el camino corto
	call 0004dh		;8651   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e042h)		;8654
	cp 00dh		;8657   ; con putter no hay barra de POWER ni de CURVE
	jp c,pinta_seis_filas		;8659
	ld hl,01a82h		;865c   ; asi que se borran sus dos filas, 0x1A82
	call borra_siete_celdas		;865f
	ld hl,01aa2h		;8662   ; y 0x1AA2
	jp borra_siete_celdas		;8665

; ----------------------------------------------------------------------
; DATOS tabla_iconos_palo: Quince fichas de tres bytes, una por palo -1W 2W 3W
;   4W 3I 4I 5I 6I 7I 8I 9I PW SW PT PT-, indexadas por (0xE042)*3: los dos
;   ultimos bytes son las letras que van a VRAM 0x1AE7 y el primero (0x00,
;   0x04, 0x08 o 0x0C) elige el dibujo del sprite 8, que en EXPERT y PRO se
;   parte por dos. Detras, en 0x8695, los cuatro caracteres literales "CLUB"
;   0x8668..0x8699  (49 bytes)
DATA_tabla_iconos_palo:
	defb 000h,031h,057h,000h,032h,057h,000h,033h,057h,000h,034h,057h,004h,033h,049h,004h	; 8668  .1W.2W.3W.4W.3I.
	defb 034h,049h,004h,035h,049h,004h,036h,049h,008h,037h,049h,008h,038h,049h,008h,039h	; 8678  4I.5I.6I.7I.8I.9
	defb 049h,00ch,050h,057h,00ch,053h,057h,00ch,050h,054h,00ch,050h,054h,043h,04ch,055h	; 8688  I.PW.SW.PT.PTCLU
	defb 042h	; 8698

; ======================================================================
; CODIGO 0x8699..0x875d  (196 bytes)
; ======================================================================


pinta_el_desnivel:		; Dibuja la flecha del desnivel del terreno, el sprite 5, con el rumbo de los tres bits bajos de (0xE046)
	ld hl,01b14h		;8699   ; dibuja el icono del palo en VRAM 0x1B14 segun el terreno de (0xE046)
	ld a,(0e046h)		;869c   ; saca el terreno de (0xE046) y lo duplica para indexar la tabla de iconos
	and 007h		;869f   ; los tres bits bajos de (0xE046) son el tipo de terreno
	add a,a			;86a1   ; por cuatro: cada dibujo son cuatro tiles
	add a,a			;86a2
	ld e,a			;86a3
	ld a,(0e046h)		;86a4
	and 078h		;86a7   ; y los bits 3 a 6, la distancia
	ld a,05fh		;86a9   ; 0x5F es el bloque macizo
	jr nz,pinta_los_metros_del_desnivel		;86ab
	ld a,0d1h		;86ad   ; y 0xD1 esconde el sprite
pinta_los_metros_del_desnivel:		; Escribe los metros del desnivel, que son los bits 3 a 6 de (0xE046), con su m al lado
	call pinta_cabecera_de_cifra		;86af   ; dibuja mas cifras del marcador en VRAM (0x1983 y 0x19A3)
	ld hl,01983h		;86b2
	call pinta_separador		;86b5   ; el separador de la primera cifra
	ld hl,019a3h		;86b8
	call pinta_separador		;86bb   ; y el de la segunda
	ld a,(0e046h)		;86be
	rrca			;86c1   ; los bits 3 a 6 de (0xE046), la distancia al hoyo
	rrca			;86c2
	rrca			;86c3
	and 00fh		;86c4
	call pinta_dos_cifras		;86c6   ; escrita en dos cifras
	ld a,03fh		;86c9   ; 0x3F cierra la cifra
	jp 0004dh		;86cb   ; BIOS WRTVRM - Writes data in VRAM
pinta_separador:		; Escribe el guion bajo que separa las dos cifras
	ld a,05fh		;86ce   ; 0x5F es el bloque macizo que hace de separador
	call escribe_en_vram		;86d0
	jp escribe_en_vram		;86d3
pinta_el_viento:		; Escribe la fuerza del viento y su flecha de direccion en 0x1B18
	ld a,(0e035h)		;86d6   ; dibuja la fuerza del viento del hoyo (0xE035) y su flecha de rumbo en el sprite 6
	sub 003h		;86d9   ; el marcador ensena la fuerza menos tres
	ld hl,019e5h		;86db   ; en VRAM 0x19E5
	call pinta_dos_cifras		;86de
	ld hl,01b18h		;86e1   ; y el icono del rumbo en 0x1B18, que es el sprite 6
	ld a,(0e036h)		;86e4   ; saca la direccion del viento de (0xE036) y la rota para el dibujo
	rrca			;86e7   ; los tres bits altos de (0xE036) son el rumbo
	rrca			;86e8
	rrca			;86e9
	ld e,a			;86ea
	ld a,06fh		;86eb   ; 0x6F es la fila del icono
pinta_cabecera_de_cifra:		; Escribe el rotulillo que va delante de cada distancia
	call escribe_en_vram		;86ed
	ld a,018h		;86f0   ; columna 0x18
	call escribe_en_vram		;86f2
	ld a,e			;86f5
	add a,02ch		;86f6   ; patron 0x2C mas el rumbo: ocho flechas seguidas
	call escribe_en_vram		;86f8
	ld a,00fh		;86fb   ; color 15, blanco
	jp 0004dh		;86fd   ; BIOS WRTVRM - Writes data in VRAM
pon_los_sprites_de_la_bandera:		; Coloca los dos sprites del asta de la bandera sobre la casilla del hoyo
	ld hl,01b0ch		;8700   ; 0x1B0C es el sprite 3: el asta de la bandera
	ld a,(0e00fh)		;8703   ; en modo normal, dibuja la marca del hoyo en el minimapa VRAM 0x1B0C
	and a			;8706
	jr nz,esconde_los_sprites_de_la_bandera		;8707   ; en la vista del green la bandera no se dibuja con sprites
	ld a,(0e061h)		;8709   ; cinco filas por encima de la casilla del hoyo
	sub 005h		;870c
	call escribe_en_vram		;870e
	ld a,(0e060h)		;8711   ; en su misma columna
	call escribe_en_vram		;8714
	ld a,014h		;8717   ; patron 0x14
	call escribe_en_vram		;8719
	ld a,00fh		;871c   ; color 15
	call escribe_en_vram		;871e
	ld a,(0e061h)		;8721   ; con las coordenadas desplazadas -8/+16 para el segundo trazo
	sub 008h		;8724   ; el sprite 4 va tres filas mas arriba: el asta es de dos sprites
	call escribe_en_vram		;8726
	ld a,(0e060h)		;8729
	call escribe_en_vram		;872c
	ld a,010h		;872f   ; patron 0x10
	call escribe_en_vram		;8731
	ld a,009h		;8734   ; color 9, rojo
	jp 0004dh		;8736   ; BIOS WRTVRM - Writes data in VRAM
esconde_los_sprites_de_la_bandera:		; Deja los dos sprites del asta fuera de pantalla con un 0xD1 en su fila
	ld hl,01b0ch		;8739
	ld a,0d1h		;873c   ; 0xD1 como fila deja el sprite fuera de pantalla
	call escribe_en_vram		;873e
	inc hl			;8741   ; y lo mismo con el segundo, cuatro bytes mas alla
	inc hl			;8742
	inc hl			;8743
	jp 0004dh		;8744   ; BIOS WRTVRM - Writes data in VRAM
muestra_texto_y_espera:		; Escribe las dos lineas de texto y se para 120 fotogramas
	call escribe_dos_lineas		;8747
	ld b,078h		;874a   ; dos segundos con el mensaje puesto
	jp espera_b_cuadros		;874c
escribe_dos_lineas:		; Manda siete celdas a 0x1A42 y otras siete a 0x1A62
	ld hl,01a42h		;874f   ; la primera fila del cartel, VRAM 0x1A42
	call escribe_una_linea		;8752
	ld hl,01a62h		;8755   ; y la segunda, justo debajo
escribe_una_linea:		; Siete celdas por el guion de texto de 0x9596
	ld b,007h		;8758   ; siete celdas por fila: catorce en total por mensaje
	jp guion_de_texto		;875a

; ----------------------------------------------------------------------
; DATOS texto_resultados: Los carteles de dos renglones de SIETE celdas que
;   escribe 0x874F en VRAM 0x1A42 y 0x1A62, en el guion de 0x9596 (los bytes
;   por debajo de 0x20 son rachas de relleno). Decodificados: "HOLE IN"/"
;   ONE!! ", "ALBA-"/"TROSS!", "EAGLE!!", "BIRDIE!", "PAR", "BOGEY",
;   "DOUBLE"/"BOGEY", "TRIPLE"/"BOGEY", "FAIRWAY", "ROUGH", "BUNKER",
;   "WATER"/"HAZARD", "OB", "ON" y "HOLE"/"OUT". Ojo con la fuente: el tile
;   0x5B es una EXCLAMACION y el 0x3D un GUION, asi que ALBATROSS va partido
;   con guion entre los dos renglones
;   0x875d..0x87f0  (147 bytes)
DATA_texto_resultados:
	defb 048h,04fh,04ch,045h,020h,049h,04eh,020h,04fh,04eh,045h,05bh,05bh,020h,041h,04ch	; 875d  HOLE IN ONE[[ AL
	defb 042h,041h,03dh,020h,020h,020h,054h,052h,04fh,053h,053h,05bh,007h,045h,041h,047h	; 876d  BA=   TROSS[.EAG
	defb 04ch,045h,05bh,05bh,007h,042h,049h,052h,044h,049h,045h,05bh,007h,020h,020h,050h	; 877d  LE[[.BIRDIE[.  P
	defb 041h,052h,020h,020h,007h,020h,042h,04fh,047h,045h,059h,020h,044h,04fh,055h,042h	; 878d  AR  . BOGEY DOUB
	defb 04ch,045h,020h,020h,020h,042h,04fh,047h,045h,059h,054h,052h,049h,050h,04ch,045h	; 879d  LE   BOGEYTRIPLE
	defb 020h,020h,020h,042h,04fh,047h,045h,059h,007h,046h,041h,049h,052h,057h,041h,059h	; 87ad     BOGEY.FAIRWAY
	defb 007h,020h,052h,04fh,055h,047h,048h,020h,007h,020h,042h,055h,04eh,04bh,045h,052h	; 87bd  . ROUGH . BUNKER
	defb 057h,041h,054h,045h,052h,020h,020h,020h,048h,041h,05ah,041h,052h,044h,007h,003h	; 87cd  WATER   HAZARD..
	defb 04fh,042h,002h,007h,004h,04fh,04eh,020h,020h,048h,04fh,04ch,045h,002h,003h,04fh	; 87dd  OB...ON  HOLE..O
	defb 055h,054h,020h	; 87ed

; ----------------------------------------------------------------------
; DATOS tabla_resultados: Siete punteros de 16 bits a los primeros siete
;   textos (HOLE IN ONE a TRIPLE BOGEY), indexados por golpes-menos-par capado
;   a 0-6, usados en 0x8304
;   0x87f0..0x87fe  (14 bytes)
DATA_tabla_resultados:
	defw 0876bh,08779h,08781h,08789h,08791h,08799h,087a7h	; 87f0

; ======================================================================
; CODIGO 0x87fe..0x88b0  (178 bytes)
; ======================================================================


borra_siete_celdas:		; Rellena de espacios los siete huecos que ocupa un rotulo
	ld bc,00007h		;87fe   ; siete celdas
	ld a,020h		;8801   ; de espacios
	jp 00056h		;8803   ; BIOS FILVRM - Fills VRAM with value
tira_del_azar:		; Da una vuelta al generador pseudoaleatorio, once veces, sobre la semilla de 0xE01F
	push bc			;8806
	push hl			;8807
	ld b,00bh		;8808   ; once vueltas por tirada
	ld hl,(0e01fh)		;880a   ; la semilla vive en (0xE01F), dos bytes
revuelve_la_semilla:		; La vuelta del generador: desplaza HL y mezcla los bits con el acarreo
	add hl,hl			;880d   ; mezcla los bits de HL en una vuelta del generador pseudoaleatorio
	rla			;880e
	rla			;880f
	xor l			;8810
	rla			;8811
	xor l			;8812
	srl a		;8813
	srl a		;8815
	cpl			;8817
	and 001h		;8818
	or l			;881a
	ld l,a			;881b
	djnz revuelve_la_semilla		;881c   ; once vueltas para que la salida no se parezca a la entrada
	ld (0e01fh),hl		;881e   ; guarda el resultado en (0xE01F)
	pop hl			;8821
	pop bc			;8822
	ret			;8823
reduce_al_rango:		; Resta B mientras quepa: el modulo del cartucho, tambien por restas
	cp b			;8824   ; mientras quepa otro B, se resta
	ret c			;8825
	sub b			;8826
	jr reduce_al_rango		;8827
exhibicion_arranca:		; Carga las tablas del rotulo, pinta los creditos y espera 480 fotogramas antes del primer hoyo
	call carga_las_tablas_del_rotulo		;8829   ; arranca el campo: rutina de fondo, tabla de patrones y hoyo 0
	xor a			;882c
	ld (0e00fh),a		;882d   ; la exhibicion se ve siempre en la vista completa
	ld hl,08954h		;8830   ; 0x8954 es el bloque de creditos: (C)HAL 1984 / PRODUCED BY / F.NAKAMURA
	call monta_la_rejilla		;8833   ; monta con el el buffer del campo
	call guarda_el_campo		;8836   ; y lo deja guardado
	ld a,002h		;8839
	call suena_la_pista		;883b   ; suena la pista de PSG 2 y espera 480 fotogramas antes del primer hoyo
	ld bc,001e0h		;883e   ; 480 cuadros, ocho segundos de creditos
	call espera_o_pulsacion		;8841   ; o menos, si tocan una tecla
	ret nc			;8844   ; si la han tocado, sale al menu
	xor a			;8845
	ld (0e454h),a		;8846   ; y si no, la exhibicion empieza por el hoyo 0
exhibicion_pasa_los_hoyos:		; El bucle de los dieciocho: interpreta el guion, lo ensena 240 fotogramas y avanza (0xE454)
	call elige_el_hoyo		;8849   ; bucle de 18 hoyos: interpreta el guion y avanza (0xE454)
	call guarda_el_campo		;884c   ; guarda el hoyo dibujado en el buffer
	call pinta_hoyo_y_par		;884f   ; muestra el marcador y comprueba si toca seguir con el siguiente hoyo
	ld bc,000f0h		;8852   ; 240 cuadros por hoyo, cuatro segundos
	call espera_o_pulsacion		;8855
	ret nc			;8858   ; si tocan tecla, se corta la exhibicion
	ld hl,0e454h		;8859
	inc (hl)			;885c
	ld a,(hl)			;885d
	cp 012h		;885e   ; 0x12 son los dieciocho
	jr c,exhibicion_pasa_los_hoyos		;8860
	jr exhibicion_arranca		;8862   ; y con los dieciocho vistos, vuelve a los creditos
monta_la_rejilla:		; Rellena las 24 filas del buffer de campo con un byte cada una
	push hl			;8864
	ld hl,0e900h		;8865   ; 0xE900 es el buffer del campo: 24 filas de 20 celdas
	ld de,088b0h		;8868   ; el relleno base, un byte por fila
	ld c,018h		;886b   ; veinticuatro filas
monta_la_rejilla_fila:		; Veinte celdas iguales por fila
	ld b,014h		;886d   ; veinte celdas por fila
	ld a,(de)			;886f   ; todas del mismo byte
monta_la_rejilla_celda:		; El bucle de relleno, y detras las dos mitades del rotulo y los tres renglones de texto
	ld (hl),a			;8870   ; sigue montando el buffer del campo: copia bloques con nombre a 0xE900 en adelante
	inc hl			;8871
	djnz monta_la_rejilla_celda		;8872
	inc de			;8874
	dec c			;8875
	jr nz,monta_la_rejilla_fila		;8876
	ld hl,0e92bh		;8878   ; encima del relleno, la mitad izquierda del rotulo
	call copia_cinco_filas		;887b
	ld hl,0e9b7h		;887e   ; y la derecha, cinco filas mas abajo
	call copia_cinco_filas		;8881
	pop hl			;8884
	ld de,0ea6dh		;8885   ; nueve bloques de 9 bytes cada uno para los distintos elementos del campo
	ld bc,00009h		;8888
	ldir		;888b
	ld de,0ea94h		;888d   ; el segundo, fila 20
	call copia_un_renglon		;8890
	ld de,0eaa8h		;8893   ; y el tercero, fila 21
copia_un_renglon:		; Copia doce celdas de texto a la rejilla
	ld bc,0000ch		;8896   ; doce celdas por renglon
	ldir		;8899
	ret			;889b
copia_cinco_filas:		; Prepara las cinco filas de media mitad del rotulo
	ld c,005h		;889c   ; cinco filas por mitad
copia_catorce_celdas:		; Cada fila del rotulo son catorce celdas
	ld b,00eh		;889e   ; catorce celdas por fila
copia_la_fila_del_rotulo:		; Copia la fila y salta seis celdas para caer en la siguiente
	ld a,(de)			;88a0
	ld (hl),a			;88a1
	inc de			;88a2
	inc hl			;88a3
	djnz copia_la_fila_del_rotulo		;88a4
	push de			;88a6   ; copia bloques de texto con salto de 6 bytes entre cada uno
	ld de,00006h		;88a7   ; salta seis bytes tras cada bloque de texto copiado
	add hl,de			;88aa
	pop de			;88ab
	dec c			;88ac
	jr nz,copia_catorce_celdas		;88ad
	ret			;88af

; ----------------------------------------------------------------------
; DATOS datos_arranque_campo: Datos de arranque del buffer de campo en RAM
;   0xE900: los primeros 24 bytes son el relleno base (0x8864 los repite 20
;   veces cada uno = 480 bytes); el resto son los bloques que consume la
;   segunda mitad de 0x8864 (parametro HL=0x8954 desde el inicio de hoyo,
;   HL=0x8975 desde INIT), Y ADEMAS lleva texto legible al final: "HAL 1984
;   PRODUCED BY F.NAKAMURA", "AVERAGE"/"EXPERT"/"PRO" y "1 PLAYER"/"2 PLAYERS"
;   -las opciones del menu de inicio-, visto en el volcado crudo del bloque
;   0x88b0..0x89a8  (248 bytes)
DATA_datos_arranque_campo:
	defb 020h,020h,020h,020h,014h,019h,019h,01bh,01ch,020h,020h,014h,019h,019h,01bh,01ch	; 88b0      .....  .....
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,016h,020h,016h,013h,011h,015h,016h	; 88c0           . .....
	defb 020h,020h,013h,011h,016h,020h,020h,016h,020h,016h,016h,094h,016h,016h,020h,020h	; 88d0    ...  . .....  
	defb 016h,020h,020h,020h,014h,011h,011h,016h,016h,094h,016h,016h,014h,014h,011h,016h	; 88e0  .   ............
	defb 014h,014h,019h,016h,019h,016h,016h,094h,016h,016h,019h,019h,016h,019h,019h,019h	; 88f0  ................
	defb 019h,016h,019h,016h,012h,011h,017h,012h,011h,016h,012h,011h,016h,019h,016h,010h	; 8900  ................
	defb 018h,016h,020h,013h,011h,015h,010h,018h,016h,013h,011h,016h,016h,016h,01ah,016h	; 8910  .. .............
	defb 020h,016h,094h,016h,016h,01ah,016h,016h,020h,020h,016h,016h,014h,016h,014h,016h	; 8920   .......  ......
	defb 094h,016h,016h,014h,016h,011h,016h,014h,016h,016h,019h,016h,019h,016h,094h,016h	; 8930  ................
	defb 016h,019h,016h,016h,019h,019h,016h,016h,019h,016h,019h,012h,011h,017h,016h,019h	; 8940  ................
	defb 016h,012h,011h,016h,040h,048h,041h,04ch,020h,031h,039h,038h,034h,050h,052h,04fh	; 8950  ....@HAL 1984PRO
	defb 044h,055h,043h,045h,044h,020h,042h,059h,020h,020h,046h,03eh,04eh,041h,04bh,041h	; 8960  DUCED BY  F>NAKA
	defb 04dh,055h,052h,041h,020h,03dh,041h,056h,045h,052h,041h,047h,045h,03dh,020h,020h	; 8970  MURA =AVERAGE=  
	defb 031h,020h,050h,04ch,041h,059h,045h,052h,020h,020h,020h,020h,032h,020h,050h,04ch	; 8980  1 PLAYER    2 PL
	defb 041h,059h,045h,052h,053h,020h,020h,03dh,045h,058h,050h,045h,052h,054h,03dh,020h	; 8990  AYERS  =EXPERT= 
	defb 020h,03dh,050h,052h,04fh,03dh,020h,020h	; 89a0   =PRO=  

; ======================================================================
; CODIGO 0x89a8..0x89d4  (44 bytes)
; ======================================================================


pinta_el_modo_elegido:		; Escribe el rotulo del nivel elegido (0xE005) y mueve la flecha de 1/2 jugadores segun (0xE006)
	ld a,(0e005h)		;89a8   ; elige uno de tres punteros por (0xE005) -el nivel: AVERAGE, EXPERT o PRO- en tabla_modos_89d4
	ld e,a			;89ab   ; indice sin doblar todavia
	ld d,000h		;89ac
	ld hl,089d4h		;89ae
	add hl,de			;89b1   ; doblado aqui, sumandolo dos veces: la tabla es de punteros
	add hl,de			;89b2
	ld e,(hl)			;89b3
	inc hl			;89b4
	ld d,(hl)			;89b5
	push de			;89b6
	ld hl,01a50h		;89b7   ; dibuja el bloque de 9 bytes correspondiente en VRAM 0x1A50
	ld b,009h		;89ba
	call guion_de_texto		;89bc
	pop hl			;89bf   ; recupera el puntero al rotulo
	ld de,0e3b6h		;89c0   ; copia otros 9 bytes a RAM (0xE3B6) para usarlos despues
	ld bc,00009h		;89c3
	ldir		;89c6
	ld hl,01a90h		;89c8
	ld de,01ab0h		;89cb
	ld a,(0e006h)		;89ce   ; la flecha de 1 o 2 jugadores, segun (0xE006)
	jp marca_elige_la_casilla		;89d1

; ----------------------------------------------------------------------
; DATOS tabla_modos_89d4: Tres punteros de 16 bits a los rotulos del nivel:
;   0x8975 "=AVERAGE=", 0x8996 "=EXPERT= " y 0x899F "  =PRO=  ", nueve celdas
;   cada uno, indexados por (0xE005) doblado desde 0x89A8
;   0x89d4..0x89da  (6 bytes)
DATA_tabla_modos_89d4:
	defw 08975h,08996h,0899fh	; 89d4

; ======================================================================
; CODIGO 0x89da..0x8a11  (55 bytes)
; ======================================================================


fundido_de_borde:		; Veinte pasos de parpadeo del borde de la pantalla
	ld b,014h		;89da   ; veinte pasos de subida
	ld e,014h		;89dc   ; y el contador de color arranca en 20
fundido_sube:		; Los veinte pasos hacia arriba, callando el PSG en cada uno
	xor a			;89de   ; registro 0 del PSG a cero en cada paso: el borde parpadea en silencio
	call 00093h		;89df   ; BIOS WRTPSG - Writes data to PSG-register
	inc e			;89e2   ; sube el contador de color
	call borde_del_paso		;89e3
	djnz fundido_sube		;89e6
	ld b,014h		;89e8   ; y otros veinte de bajada
fundido_baja:		; Los mismos veinte hacia abajo
	xor a			;89ea
	call 00093h		;89eb   ; BIOS WRTPSG - Writes data to PSG-register
	dec e			;89ee   ; que ahora lo baja
	call borde_del_paso		;89ef
	djnz fundido_baja		;89f2
	ld bc,00107h		;89f4   ; al acabar, borde negro otra vez
	jp 00047h		;89f7   ; BIOS WRTVDP - Writes data in the VDP-register
borde_del_paso:		; Saca el color de la tabla de cuatro de 0x8A11 y lo escribe en el registro 7 del VDP
	push bc			;89fa   ; toma el color de la tabla de 4 de 0x8A11 y lo escribe en el registro de borde
	ld a,e			;89fb
	rrca			;89fc   ; el contador entre cuatro
	rrca			;89fd
	and 003h		;89fe
	ld c,a			;8a00
	ld b,000h		;8a01
	ld hl,08a11h		;8a03   ; indexa los cuatro colores de 0x8A11
	add hl,bc			;8a06
	ld c,007h		;8a07   ; registro 7 del VDP: el color del borde
	ld b,(hl)			;8a09
	call 00047h		;8a0a   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;8a0d
	jp espera_un_cuadro		;8a0e   ; y un cuadro entre paso y paso

; ----------------------------------------------------------------------
; DATOS tabla_color_borde: Cuatro valores para el registro 7 del VDP (color de
;   borde), indexados por (contador>>2)&3: ciclo de color de fondo
;   0x8a11..0x8a15  (4 bytes)
DATA_tabla_color_borde:
	defb 009h,00dh,00ah,005h	; 8a11

; ======================================================================
; CODIGO 0x8a15..0x8a9a  (133 bytes)
; ======================================================================


golpe_arranca:		; Dibuja el palo, limpia los indicadores de estado y guarda la posicion de partida
	call pinta_siete_filas		;8a15   ; arranca un golpe: dibuja el palo, limpia flags de estado y guarda la posicion base
	call pinta_el_medidor		;8a18   ; y el medidor con el palo elegido
	xor a			;8a1b
	ld (0e054h),a		;8a1c   ; sin bola perdida
	ld (0e055h),a		;8a1f   ; ni bola pegada al hoyo
	ld (0e044h),a		;8a22   ; ni efecto a un lado
	ld (0e043h),a		;8a25   ; ni al otro
	ld hl,(0e010h)		;8a28   ; la posicion de partida se guarda tambien en (0xE065), que es la mira
	ld (0e065h),hl		;8a2b
	call elige_el_palo		;8a2e   ; el selector de palo: no vuelve hasta que se confirma uno
	ld a,(0e007h)		;8a31
	call pinta_la_bola		;8a34
	ld b,003h		;8a37   ; tres cuadros de respiro
	call espera_b_cuadros		;8a39
	call arranca_la_barra_de_potencia		;8a3c   ; la barra de POWER: sube y baja sola hasta que sueltan el disparo
	jr c,golpe_arranca		;8a3f   ; si sale con acarreo, el golpe se ha cancelado: vuelta a empezar
	ld a,(0e062h)		;8a41   ; la lectura de la barra de POWER es lo que fija la potencia del golpe
	add a,a			;8a44   ; la lectura de la barra de POWER, por ocho
	add a,a			;8a45
	add a,a			;8a46
	add a,01fh		;8a47   ; mas 0x1F: ese es el factor con el que se escalan los datos del palo
	ld (0e03eh),a		;8a49
	ld b,003h		;8a4c   ; otros tres cuadros
	call espera_b_cuadros		;8a4e
	ld a,(0e042h)		;8a51   ; con un palo que no sea el putter, arranca ademas el medidor de CURVE
	cp 00dh		;8a54   ; los palos 13 y 14 son el putter: el putt no lleva medidor de CURVE
	call c,arranca_el_medidor_de_curva		;8a56
	ld a,(0e005h)		;8a59
	and a			;8a5c   ; en AVERAGE la ventana se busca con el palo entero
	ld a,(0e042h)		;8a5d
	jr z,mide_el_error_de_la_curva		;8a60
	rra			;8a62   ; y en EXPERT o PRO con la mitad, que empareja los palos de dos en dos
mide_el_error_de_la_curva:		; Mide si el medidor de CURVE se ha parado dentro de la ventana de su palo, y convierte el error en efecto
	add a,a			;8a63   ; dobla el indice de palo y compara el medidor de CURVE contra su pareja de umbrales
	ld e,a			;8a64   ; doblado: la tabla son parejas
	ld d,000h		;8a65
	ld hl,08a9ah		;8a67
	add hl,de			;8a6a   ; la pareja de umbrales de ese palo: la ventana buena del medidor
	ld a,(0e062h)		;8a6b
	cp (hl)			;8a6e   ; parado antes de la ventana: el golpe sale con efecto a un lado
	jr nc,mide_el_error_por_arriba		;8a6f
	sub (hl)			;8a71   ; lo que le falta
	neg		;8a72
	call recorta_el_error		;8a74   ; termina la clasificacion y guarda el resultado en (0xE044)
	ld (0e044h),a		;8a77   ; va a (0xE044), que curva la bola hacia un lado
	jr cierra_la_medicion		;8a7a
mide_el_error_por_arriba:		; Prueba el umbral alto de la ventana y guarda lo que se paso en (0xE043)
	inc hl			;8a7c   ; compara contra el umbral siguiente y guarda la diferencia en (0xE043)
	cp (hl)			;8a7d   ; parado despues: efecto al otro lado
	jr c,cierra_la_medicion		;8a7e   ; y dentro de la ventana el golpe sale recto, sin efecto ninguno
	jr z,cierra_la_medicion		;8a80
	sub (hl)			;8a82   ; lo que se paso
	call recorta_el_error		;8a83
	ld (0e043h),a		;8a86   ; va a (0xE043), que la curva hacia el otro
cierra_la_medicion:		; Con el error ya guardado, monta la pantalla del putt y arranca el golpe
	call prepara_el_putt		;8a89   ; en el green, el putt tiene su propio guion
	jp prepara_el_golpe		;8a8c
recorta_el_error:		; El error se recorta a nueve
	cp 009h		;8a8f   ; nada mas alla de nueve
	jr c,periodo_del_desvio		;8a91
	ld a,009h		;8a93
periodo_del_desvio:		; Once menos el error: sale el PERIODO con el que se curva la bola, asi que a mas error, mas curva
	neg		;8a95   ; once menos el error: el numero es el periodo del desvio, asi que a mas error, mas curva
	add a,00bh		;8a97
	ret			;8a99

; ----------------------------------------------------------------------
; DATOS tabla_umbral_8a9a: Trece parejas de umbrales, la ventana buena del
;   medidor de CURVE, una por palo e indexada por el palo doblado: se abre
;   desde el centro segun el palo -1B/1C en las cuatro maderas, 1A/1D, 19/1E y
;   18/1F en los hierros cortos-, de modo que con las maderas hay que afinar
;   el doble. Con el putter (palos 13 y 14) la lectura se sale de la tabla y
;   cae sobre el codigo de 0x8AB4, pero el resultado no se usa en el putt
;   0x8a9a..0x8ab4  (26 bytes)
DATA_tabla_umbral_8a9a:
	defb 01bh,01ch	; 8a9a
	defb 01bh,01ch	; 8a9c
	defb 01bh,01ch	; 8a9e
	defb 01bh,01ch	; 8aa0
	defb 01ah,01dh	; 8aa2
	defb 01ah,01dh	; 8aa4
	defb 01ah,01dh	; 8aa6
	defb 01ah,01dh	; 8aa8
	defb 019h,01eh	; 8aaa
	defb 019h,01eh	; 8aac
	defb 019h,01eh	; 8aae
	defb 018h,01fh	; 8ab0
	defb 018h,01fh	; 8ab2

; ======================================================================
; CODIGO 0x8ab4..0x92ab  (2039 bytes)
; ======================================================================


elige_el_palo:		; El bucle del selector de palo, dos fotogramas por paso
	ld a,(0e42ah)		;8ab4   ; espera dos fotogramas antes de mostrar el selector de palo
	cp 002h		;8ab7
	jr z,palo_confirma		;8ab9
	ld b,002h		;8abb   ; dos cuadros de espera
	call espera_b_cuadros		;8abd
	call parpadea_el_color_de_la_bola		;8ac0   ; dibuja el selector y calcula su posicion con las dos deltas con signo
	ld a,010h		;8ac3   ; radio 0x10: la mira se dibuja a dieciseis pasos de la bola
	ld (0e041h),a		;8ac5
	ld a,(0e040h)		;8ac8   ; y en el rumbo al que se apunta
	push af			;8acb
	call componente_de_columna		;8acc   ; componente de columna de ese vector
	ld a,(0e02fh)		;8acf
	add a,l			;8ad2   ; sumada a la columna de la bola
	ld c,a			;8ad3
	pop af			;8ad4
	call componente_de_fila		;8ad5   ; y la componente de fila
	ld a,(0e032h)		;8ad8
	add a,l			;8adb   ; sumada a la suya
	call pon_el_sprite_de_la_mira		;8adc   ; ahi va el sprite de la mira
	call lee_el_disparo		;8adf   ; con el disparo se confirma el palo
	ret nz			;8ae2
	call lee_la_direccion		;8ae3   ; lee la entrada estable: 3 avanza el indice de palo (0xE040)
	ld b,a			;8ae6
	ld hl,0e040h		;8ae7   ; el rumbo se retoca con la cruceta
	cp 003h		;8aea   ; codigo 3: un paso a un lado
	jr nz,palo_corrige_el_siete		;8aec
	inc (hl)			;8aee
palo_corrige_el_siete:		; Con el palo siete, retrocede uno
	cp 007h		;8aef
	jr nz,palo_lee_el_mando		;8af1   ; codigo 7: un paso al otro
	dec (hl)			;8af3
palo_lee_el_mando:		; Sube o baja el indice de palo segun lo que llegue del mando
	call fuerza_el_putter		;8af4   ; lleva la cuenta de golpes/eventos, decrementando cuando toca
	jr nc,elige_el_palo		;8af7   ; si no lo estaba, sigue el selector
	ld a,b			;8af9
	cp 001h		;8afa   ; codigo 1: baja un palo
	jr nz,palo_sube		;8afc
	dec (hl)			;8afe
	call palo_da_la_vuelta		;8aff
	jr palo_espera_a_soltar		;8b02
palo_sube:		; Con el codigo 5 incrementa el indice y repinta
	cp 005h		;8b04   ; codigo 5: sube un palo
	jp nz,elige_el_palo		;8b06
	inc (hl)			;8b09
	call palo_da_la_vuelta		;8b0a
palo_espera_a_soltar:		; No avanza hasta que sueltan
	call lee_la_direccion		;8b0d   ; no admite otro paso hasta soltar
	jr nz,palo_espera_a_soltar		;8b10
	jr elige_el_palo		;8b12
palo_confirma:		; Deja el palo elegido y sale del selector
	call fuerza_el_putter		;8b14   ; con el putter forzado, nada que elegir
apunta_la_direccion:		; Recorta la posicion contra los limites 0xF7 y 0xF8 y lee el mando
	call parpadea_el_color_de_la_bola		;8b17   ; recorta la posicion contra los limites 0xF7/0xF8
	call lee_los_botones_del_puerto		;8b1a   ; devuelve en C y en E los dos pasos de la cruceta
	ld hl,(0e065h)		;8b1d   ; (0xE065) es el punto al que apunta la mira
	ld a,l			;8b20
	add a,c			;8b21   ; sumandole el paso de columna
	cp 0f8h		;8b22   ; sin pasar de 0xF7
	jr c,direccion_tope_bajo		;8b24
	ld a,0f7h		;8b26
direccion_tope_bajo:		; Nada por debajo de 0x58
	cp 058h		;8b28   ; ni bajar de 0x58
	jr nc,direccion_suma_el_paso		;8b2a
	ld a,058h		;8b2c
direccion_suma_el_paso:		; Junta H y E y recorta a cero si se sale por arriba
	ld l,a			;8b2e   ; combina H+E y recorta a 0 si cae fuera de 0xF7
	ld a,h			;8b2f
	add a,e			;8b30   ; y lo mismo con la fila
	cp 0f7h		;8b31
	jr c,direccion_tope_alto		;8b33
	xor a			;8b35
direccion_tope_alto:		; Nada por encima de 0xBF
	cp 0c0h		;8b36
	jr c,direccion_guarda		;8b38
	ld a,0bfh		;8b3a
direccion_guarda:		; Guarda el rumbo, calcula su columna de pantalla y espera lectura estable
	ld h,a			;8b3c   ; calcula la columna de pantalla de la posicion y espera la lectura estable
	ld (0e065h),hl		;8b3d
	call rumbo_hacia_el_punto		;8b40   ; el rumbo que va de la bola a ese punto
	ld (0e040h),a		;8b43   ; y ese es el rumbo del golpe
	ld hl,(0e065h)		;8b46
	ld a,h			;8b49
	ld c,l			;8b4a
	call pon_el_sprite_de_la_mira		;8b4b   ; redibuja la mira en su sitio nuevo
	call lee_el_disparo		;8b4e   ; con el disparo empieza a cargarse la potencia
	jr z,apunta_la_direccion		;8b51
acumula_la_potencia:		; Mide la diferencia y la va sumando mientras se mantenga pulsado
	call pinta_la_bola		;8b53   ; calcula la diferencia de golpes/distancia y la deja lista para el acumulador
	call fuerza_el_putter		;8b56   ; el putter no pasa por aqui
	ret nc			;8b59
	call lee_los_botones_del_puerto		;8b5a   ; compara la posicion contra el campo con 0x97C6
	ld a,e			;8b5d   ; el paso de fila del mando
	and a			;8b5e
	jr z,potencia_sigue_pulsado		;8b5f
	add a,a			;8b61   ; por dieciseis
	add a,a			;8b62
	add a,a			;8b63
	add a,a			;8b64
	ld b,000h		;8b65   ; con el signo extendido a B
	jr nc,suma_al_acumulador		;8b67
	dec b			;8b69
suma_al_acumulador:		; Suma A al acumulador de 16 bits de 0xE068
	ld de,0e068h		;8b6a   ; suma A a un acumulador de 16 bits en 0xE068/0xE069
	ex de,hl			;8b6d
	add a,(hl)			;8b6e   ; suma el byte bajo
	ld (hl),a			;8b6f
	ex de,hl			;8b70
	ld a,b			;8b71
	adc a,(hl)			;8b72   ; y el alto con el acarreo
	ld (hl),a			;8b73
	call palo_da_la_vuelta		;8b74
potencia_sigue_pulsado:		; Repite mientras el disparo siga abajo
	call lee_el_disparo		;8b77   ; mientras el disparo siga abajo, se sigue acumulando
	ret nz			;8b7a
	jr acumula_la_potencia		;8b7b
palo_da_la_vuelta:		; El indice de palo es circular: por debajo de cero pasa a 13
	ld a,(hl)			;8b7d
	and a			;8b7e   ; por debajo de cero
	jp p,palo_da_la_vuelta_arriba		;8b7f
	ld a,00dh		;8b82   ; da la vuelta al 13
palo_da_la_vuelta_arriba:		; Y por encima de 13 vuelve a cero
	cp 00eh		;8b84   ; y por encima del 13
	jr c,palo_repinta		;8b86
	xor a			;8b88   ; vuelve al 0
palo_repinta:		; Guarda el indice y redibuja el medidor
	ld (hl),a			;8b89
	jp pinta_el_medidor		;8b8a   ; y repinta el medidor con el palo nuevo
fuerza_el_putter:		; En el modo alternativo el palo es siempre el 14, el putter, y se dibuja su icono
	ld a,(0e00fh)		;8b8d   ; en el modo alternativo, fuerza el palo 14 (putter) y dibuja su icono
	and a			;8b90
	ld hl,0e042h		;8b91
	jr z,palo_recorta_el_indice		;8b94
	ld (hl),00eh		;8b96   ; el palo 14 es el putter
	call pinta_el_medidor		;8b98
	and a			;8b9b   ; sale sin acarreo: el selector no tiene nada que hacer
	ret			;8b9c
palo_recorta_el_indice:		; Por encima de 14 baja uno y sale con acarreo
	ld a,(hl)			;8b9d   ; comprueba que el indice de palo es menor que 14; si no, lo recorta con acarreo
	cp 00eh		;8b9e   ; catorce palos, del 0 al 13
	ret c			;8ba0
	dec (hl)			;8ba1   ; si se ha pasado, uno atras y avisa con acarreo
	scf			;8ba2
	ret			;8ba3
pon_el_sprite_de_la_mira:		; Coloca el sprite 2, la mira, en el punto al que se esta apuntando
	ld hl,01b08h		;8ba4   ; 0x1B08 es el sprite 2: la mira
	sub 003h		;8ba7   ; tres filas mas arriba que el punto
	call escribe_en_vram		;8ba9
	ld a,c			;8bac
	sub 002h		;8bad   ; y dos columnas a la izquierda
	call escribe_en_vram		;8baf
	ld a,00ch		;8bb2   ; patron 0x0C
	call escribe_en_vram		;8bb4
	ld a,00fh		;8bb7   ; color 15, blanco
	jp 0004dh		;8bb9   ; BIOS WRTVRM - Writes data in VRAM
parpadea_el_color_de_la_bola:		; Cambia el color del sprite de la bola entre el 2 y el del jugador: asi parpadea
	ld hl,01b03h		;8bbc   ; VRAM 0x1B03 en modo normal, +4 en el alternativo; ajusta cuantos digitos
	ld a,(0e007h)		;8bbf
	and a			;8bc2
	ld e,00fh		;8bc3   ; 15, blanco
	jr z,parpadea_lee_el_color		;8bc5
	ld e,009h		;8bc7   ; 9, rojo, para el jugador 2
	inc hl			;8bc9   ; cuyo color esta cuatro bytes mas alla
	inc hl			;8bca
	inc hl			;8bcb
	inc hl			;8bcc
parpadea_lee_el_color:		; Lee el color que hay puesto y elige el otro
	call 0004ah		;8bcd   ; BIOS RDVRM - Reads the content of VRAM
	cp 002h		;8bd0   ; si estaba en 2, se pone el color
	ld a,e			;8bd2
	jr z,parpadea_escribe_el_color		;8bd3
	ld a,002h		;8bd5   ; y si estaba en el color, se pone 2: asi parpadea
parpadea_escribe_el_color:		; Y lo deja en la VRAM
	jp 0004dh		;8bd7   ; BIOS WRTVRM - Writes data in VRAM
arranca_la_barra_de_potencia:		; Pone la barra de POWER a cero y la deja subiendo
	xor a			;8bda
	ld (0e062h),a		;8bdb   ; el medidor a cero
	ld a,0ffh		;8bde   ; y 0xFF en (0xE064): arranca bajando
	ld (0e064h),a		;8be0
barra_sube:		; Sin sentido de bajada marcado, la barra sube de dos en dos
	ld hl,0e062h		;8be3   ; si no hay racha de viento activa, la arranca sumando dos al valor base
	ld a,(0e064h)		;8be6   ; sin racha en curso
	and a			;8be9
	jr nz,barra_baja		;8bea
	inc (hl)			;8bec   ; sube dos: el medidor va de dos en dos hacia arriba
	inc (hl)			;8bed
barra_baja:		; Y si lo esta, baja de uno en uno; al pasar de cero da la vuelta
	dec (hl)			;8bee   ; cuenta atras; si se pasa de cero, para la racha de viento (0xE064)
	ld a,(hl)			;8bef
	and a			;8bf0   ; al pasar de cero
	jp p,barra_tope		;8bf1
	ld (hl),000h		;8bf4   ; se queda en cero
	xor a			;8bf6
	ld (0e064h),a		;8bf7   ; y da la vuelta hacia arriba
barra_tope:		; Por encima de 0x1C, que es el maximo, tambien da la vuelta
	cp 01dh		;8bfa   ; 0x1C son las veintiocho cuartas partes de las siete celdas de la barra
	jr c,espera_para_golpear		;8bfc
	ld (hl),01ch		;8bfe   ; arriba se queda en el tope
	ld a,0ffh		;8c00   ; y da la vuelta hacia abajo
	ld (0e064h),a		;8c02
espera_para_golpear:		; Lectura estable del mando para lanzar o soltar el golpe
	call pinta_la_barra_de_potencia		;8c05   ; espera la entrada estable para lanzar o soltar el golpe
	call espera_un_cuadro		;8c08
	ld a,(0e005h)		;8c0b
	and a			;8c0e   ; en AVERAGE espera dos cuadros por paso: la barra sube mas despacio
	call z,espera_un_cuadro		;8c0f
	call lee_el_disparo		;8c12   ; con el disparo se suelta el golpe
	ret nz			;8c15
	ld a,(0e005h)		;8c16   ; en PRO no hay forma de cancelar el golpe: la barra sigue subiendo y hay que soltar
	cp 002h		;8c19   ; en PRO no hay forma de cancelar: la barra sigue subiendo y hay que soltar
	jr z,barra_sube		;8c1b
	ld a,007h		;8c1d   ; fila 7 del teclado, bit 4: la tecla STOP, que cancela el golpe
	call 00141h		;8c1f   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 010h		;8c22   ; bit 4 de la fila 7: la tecla STOP, que cancela el golpe
	scf			;8c24   ; con acarreo: golpe cancelado
	ret z			;8c25
	ld a,004h		;8c26   ; y el segundo boton del joystick lo cancela igual
	call 000d8h		;8c28   ; BIOS GTTRIG - Returns current trigger status
	and a			;8c2b   ; y el segundo boton del joystick lo cancela igual
	scf			;8c2c
	ret nz			;8c2d
	jr barra_sube		;8c2e
pinta_la_barra_de_potencia:		; Dibuja la barra de POWER: siete celdas desde 0x1A68 hacia la izquierda, con resolucion de cuarto de celda
	ld a,(0e062h)		;8c30   ; la barra de POWER: (0xE062)>>2 son las celdas enteras, dibujadas desde VRAM 0x1A68 hacia la izquierda
	rrca			;8c33
	rrca			;8c34
	and 007h		;8c35
	ld b,a			;8c37
	ld hl,01a68h		;8c38
	jr z,barra_celda_partida		;8c3b
barra_celdas_enteras:		; Rellena de bloque macizo las celdas enteras de la barra
	ld a,05fh		;8c3d
	call 0004dh		;8c3f   ; BIOS WRTVRM - Writes data in VRAM
	dec hl			;8c42
	djnz barra_celdas_enteras		;8c43
barra_celda_partida:		; Los dos bits bajos eligen uno de los tres trozos de celda, 0x5C a 0x5E
	ld a,(0e062h)		;8c45
	and 003h		;8c48
	jr z,barra_borra_el_resto		;8c4a
	add a,05bh		;8c4c
	call 0004dh		;8c4e   ; BIOS WRTVRM - Writes data in VRAM
	dec hl			;8c51
barra_borra_el_resto:		; Borra lo que quede de barra, hasta la celda 0x1A62
	ld a,l			;8c52
	cp 062h		;8c53
	ret c			;8c55
	xor a			;8c56
	call 0004dh		;8c57   ; BIOS WRTVRM - Writes data in VRAM
	dec hl			;8c5a
	jr barra_borra_el_resto		;8c5b
arranca_el_medidor_de_curva:		; Arranca el medidor de CURVE: valor a cero, paso segun el nivel y sentido hacia arriba
	xor a			;8c5d   ; arranca el medidor de CURVE: valor a cero, paso segun el nivel y sentido hacia arriba
	ld (0e062h),a		;8c5e
	ld a,(0e005h)		;8c61
	srl a		;8c64
	inc a			;8c66
	ld (0e063h),a		;8c67
	ld a,0ffh		;8c6a
	ld (0e064h),a		;8c6c
mueve_el_medidor_de_curva:		; Lo mueve arriba y abajo hasta que se pulsa el disparo
	ld a,(0e064h)		;8c6f   ; mueve el medidor de CURVE: suma o resta el paso de (0xE063) segun el sentido de (0xE064)
	and a			;8c72
	ld a,(0e062h)		;8c73
	ld hl,0e063h		;8c76
	jr nz,curva_resta_el_paso		;8c79
	add a,(hl)			;8c7b
	add a,(hl)			;8c7c
curva_resta_el_paso:		; Le quita el paso, y lo deja en cero si se pasa por abajo
	sub (hl)			;8c7d
	and a			;8c7e
	jp p,curva_tope		;8c7f
	xor a			;8c82
	ld (0e064h),a		;8c83
curva_tope:		; Por encima de 0x38 da la vuelta
	cp 038h		;8c86
	jr c,curva_guarda_y_pinta		;8c88
	ld a,0ffh		;8c8a
	ld (0e064h),a		;8c8c
	ld a,037h		;8c8f
curva_guarda_y_pinta:		; Guarda el valor y redibuja su cursor
	ld (0e062h),a		;8c91   ; guarda el valor del medidor y redibuja su cursor, el sprite 7 de VRAM 0x1B1C
	call pinta_el_cursor_de_curva		;8c94
	call espera_un_cuadro		;8c97
	call lee_el_disparo		;8c9a
	ret nz			;8c9d
	jr mueve_el_medidor_de_curva		;8c9e
pinta_el_cursor_de_curva:		; Coloca el cursor del medidor, el sprite 7, en 0x44 menos el valor
	ld hl,01b1ch		;8ca0
	ld a,0afh		;8ca3
	call escribe_en_vram		;8ca5
	ld a,(0e062h)		;8ca8
	neg		;8cab   ; 0x44 menos el valor: el cursor del medidor se corre a la izquierda segun sube
	add a,044h		;8cad
	call escribe_en_vram		;8caf
	ld a,018h		;8cb2
	call escribe_en_vram		;8cb4
	ld a,00bh		;8cb7
	jp 0004dh		;8cb9   ; BIOS WRTVRM - Writes data in VRAM
centra_las_deltas:		; Deja las dos deltas de posicion en su punto medio, 0x80
	call descompone_la_velocidad		;8cbc
	ld a,080h		;8cbf   ; 0x80 es el punto medio: los dos acumuladores de sub-pixel arrancan centrados
	ld (0e037h),a		;8cc1
	ld (0e039h),a		;8cc4
rueda_la_bola:		; Con la bola lejos del hoyo, sigue el recorrido rodando paso a paso
	call dos_pasos_por_fotograma		;8cc7   ; si la bola no quedo muy cerca del hoyo (0xE055), sigue con el flujo normal
	call pinta_la_bola		;8cca   ; y la dibuja
	ld de,0e055h		;8ccd
	ld a,(de)			;8cd0   ; (0xE055) se levanta cuando la bola pasa a menos de dos pixeles del hoyo
	and a			;8cd1
	jr z,mira_si_sigue_rodando		;8cd2
	ld a,(0e005h)		;8cd4   ; calcula el limite de pasos segun el nivel de dificultad (0xE005) y el palo
	add a,a			;8cd7   ; el nivel por ocho
	add a,a			;8cd8
	add a,a			;8cd9
	ld hl,0e03fh		;8cda
	add a,(hl)			;8cdd   ; mas la velocidad que lleva
	cp 03ch		;8cde   ; por debajo de 0x3C la bola entra; por encima, se sale por el borde del hoyo
	ret c			;8ce0
	xor a			;8ce1
	ld (de),a			;8ce2   ; baja la bandera de "pegada al hoyo"
	ld a,(0e051h)		;8ce3   ; y solo se desvia una vez por golpe
	and a			;8ce6
	jr nz,mira_si_sigue_rodando		;8ce7
	call tira_del_azar		;8ce9   ; si toca, tira un valor aleatorio para el ultimo empujon hacia el hoyo
	ld b,a			;8cec
	and 01fh		;8ced   ; sus cinco bits bajos
	add a,007h		;8cef   ; mas siete: entre 7 y 38 pasos de brujula
	bit 7,b		;8cf1   ; y el bit 7 decide a que lado
	jr z,desvia_el_rumbo_al_azar		;8cf3
	neg		;8cf5
desvia_el_rumbo_al_azar:		; Suma el desvio al rumbo y marca que la bola ya ha rebotado en el borde del hoyo
	ld hl,0e040h		;8cf7   ; acumula en la posicion (0xE040) y marca el movimiento en curso (0xE051)
	add a,(hl)			;8cfa   ; sumados al rumbo: la bola se va rebotada por el borde del hoyo
	ld (hl),a			;8cfb
	call descompone_la_velocidad		;8cfc   ; con el rumbo nuevo, recalcula las dos componentes
	ld a,001h		;8cff
	ld (0e051h),a		;8d01   ; marca que ya se ha desviado
mira_si_sigue_rodando:		; Sale si (0xE054) esta ocupado; si no, espera un fotograma y sigue
	ld a,(0e054h)		;8d04   ; si (0xE054) esta ocupado, sale; si no, espera un fotograma y sigue con (0xE03F)>=5
	and a			;8d07
	ret nz			;8d08
	call espera_un_cuadro		;8d09   ; un cuadro por paso
	ld a,(0e03fh)		;8d0c
	cp 005h		;8d0f   ; por debajo de cinco de velocidad, la bola se para
	jr nc,rueda_la_bola		;8d11
	ret			;8d13
descompone_la_velocidad:		; Convierte velocidad y rumbo en sus dos componentes, (0xE038) y (0xE03A)
	ld a,(0e03fh)		;8d14   ; extiende el signo de las dos deltas de posicion a (0xE038) y (0xE03A)
	ld (0e041h),a		;8d17   ; el modulo es la velocidad que queda
	ld a,(0e040h)		;8d1a
	push af			;8d1d   ; guarda el rumbo, que las dos lecturas lo gastan
	call componente_de_columna		;8d1e
	ld (0e038h),a		;8d21   ; componente de columna en (0xE038)
	pop af			;8d24
	call componente_de_fila		;8d25
	ld (0e03ah),a		;8d28   ; y componente de fila en (0xE03A)
	ret			;8d2b
dos_pasos_por_fotograma:		; La bola avanza dos veces por cuadro
	ld b,002h		;8d2c
bucle_de_vuelo:		; El paso de la bola en el aire: extiende y acumula las dos deltas
	ld a,(0e038h)		;8d2e   ; bucle de vuelo de la bola: extiende y acumula las dos deltas cada paso
	call extiende_a_de		;8d31   ; el signo de la componente extendido a DE
	ld hl,(0e02eh)		;8d34   ; la columna con dieciseis bits de precision
	add hl,de			;8d37
	ld (0e02eh),hl		;8d38
	ld a,(0e03ah)		;8d3b   ; y lo mismo con la fila
	call extiende_a_de		;8d3e
	ld hl,(0e031h)		;8d41
	add hl,de			;8d44
	ld (0e031h),hl		;8d45
	djnz bucle_de_vuelo		;8d48   ; los dos pasos del fotograma
	ld hl,0e052h		;8d4a   ; cada dos pasos (0xE052 bit 0), aplica el efecto del viento sobre la trayectoria
	inc (hl)			;8d4d   ; un contador de pasos
	ld a,(hl)			;8d4e
	rrca			;8d4f   ; cuyo bit 0 hace que el aire solo actue una vez de cada dos
	ret nc			;8d50
	ld a,010h		;8d51
	ld (0e041h),a		;8d53   ; un modulo fijo de 0x10
	ld a,(0e040h)		;8d56
	add a,080h		;8d59
	call acumula_con_dieciseisavos		;8d5b   ; un empujon fijo de 0x10 en el rumbo CONTRARIO al de la bola: el rozamiento
	ld a,(0e035h)		;8d5e
	ld (0e041h),a		;8d61   ; el modulo del viento del hoyo
	ld a,(0e036h)		;8d64   ; y en su rumbo (0xE036): el viento del hoyo empuja la bola en cada paso
	call acumula_con_dieciseisavos		;8d67
	ld hl,(0e038h)		;8d6a   ; las dos componentes que quedan tras el empujon
	ld de,(0e03ah)		;8d6d
	push hl			;8d71
	push de			;8d72
	call prepara_los_catetos		;8d73   ; recalcula la distancia total y el nuevo angulo de la bola tras el paso
	ld (0e03fh),a		;8d76
	pop de			;8d79
	pop hl			;8d7a
	call rumbo_desde_las_componentes		;8d7b   ; y su angulo: el rumbo nuevo
	ld (0e040h),a		;8d7e
	ret			;8d81
acumula_con_dieciseisavos:		; Suma las deltas con precision de un dieciseisavo en 0xE037 y 0xE039
	push af			;8d82   ; acumula las dos deltas de posicion con precision de 1/16 en (0xE037)/(0xE039)
	call componente_de_columna		;8d83   ; componente de columna
	add hl,hl			;8d86   ; por dieciseis
	add hl,hl			;8d87
	add hl,hl			;8d88
	add hl,hl			;8d89
	ex de,hl			;8d8a
	ld hl,(0e037h)		;8d8b   ; acumulada en (0xE037), que lleva la parte fraccionaria
	add hl,de			;8d8e
	ld (0e037h),hl		;8d8f
	pop af			;8d92   ; tras acumular la primera delta, sigue con la segunda del mismo golpe
	call componente_de_fila		;8d93   ; la segunda delta (fila) se acumula igual, x16
	add hl,hl			;8d96
	add hl,hl			;8d97
	add hl,hl			;8d98
	add hl,hl			;8d99
	ex de,hl			;8d9a
	ld hl,(0e039h)		;8d9b   ; acumulada en (0xE039)
	add hl,de			;8d9e
	ld (0e039h),hl		;8d9f
	ret			;8da2
componente_de_fila:		; La componente de fila: el seno girado noventa grados, o sea el coseno, por el modulo
	call gira_noventa_grados		;8da3
	jr escala_por_el_modulo		;8da6
componente_de_columna:		; La componente de columna: el seno del rumbo por el modulo de (0xE041)
	call lee_el_seno		;8da8
escala_por_el_modulo:		; Multiplica el seno leido por (0xE041) y extiende el signo a HL
	ld a,(0e041h)		;8dab   ; extiende el signo de (0xE041) a 16 bits en HL
	call prepara_la_multiplicacion		;8dae   ; el modulo por el seno: la componente
	ld l,a			;8db1
	ld h,000h		;8db2   ; y el signo del angulo extendido a H
	and a			;8db4
	ret p			;8db5
	dec h			;8db6
	ret			;8db7
extiende_a_de:		; El mismo truco sobre DE
	and a			;8db8   ; extiende el signo de A a DE
	ld e,a			;8db9
	ld d,000h		;8dba
	ret p			;8dbc
	dec d			;8dbd
	ret			;8dbe
prepara_el_golpe:		; Velocidad a cero, posicion base centrada y estado listo para lanzar
	ld hl,00000h		;8dbf   ; reinicia el estado del golpe: velocidad a cero, posicion base centrada
	ld (0e033h),hl		;8dc2
	ld a,080h		;8dc5   ; 0x80 en las dos partes fraccionarias: la bola arranca en el centro de su casilla
	ld (0e02dh),a		;8dc7
	ld (0e030h),a		;8dca
	ld (0e02eh),a		;8dcd
	ld (0e031h),a		;8dd0
	ld a,001h		;8dd3   ; el primer bote todavia no ha ocurrido
	ld (0e045h),a		;8dd5
	call clasifica_la_caida		;8dd8   ; clasifica el angulo inicial y copia flags de estado a las variables de golpe
	ld a,(0e059h)		;8ddb   ; la bandera de bunker
	ld (0e049h),a		;8dde   ; deja el golpe marcado como repetible
	ld (0e048h),a		;8de1   ; y hace que la bola avance a media velocidad: la arena frena
	xor a			;8de4
	ld (0e04ch),a		;8de5   ; sin temporizador
	ld (0e04fh),a		;8de8   ; ni cuenta de hundimiento
	ld (0e051h),a		;8deb   ; ni desvio gastado
	ld a,(0e05ah)		;8dee   ; segun el modo (dos jugadores o alternativo), fija la duracion de la animacion
	and a			;8df1   ; fuera del rough, la potencia se respeta
	jr z,carga_los_datos_del_palo		;8df2
	ld a,(0e00fh)		;8df4
	and a			;8df7   ; y en la vista del green tampoco se toca
	jr nz,carga_los_datos_del_palo		;8df8
	ld b,026h		;8dfa   ; el rough quita hasta 0x26 al azar
	ld a,(0e005h)		;8dfc
	cp 002h		;8dff   ; y en PRO, hasta 0x40
	jr nz,varia_el_efecto		;8e01
	ld b,040h		;8e03
varia_el_efecto:		; Mezcla un byte del azar con (0xE03E) para que dos golpes iguales no salgan iguales
	push bc			;8e05   ; combina un byte aleatorio con (0xE03E) para variar el efecto del golpe
	call tira_del_azar		;8e06   ; un byte del azar
	pop bc			;8e09
	call reduce_al_rango		;8e0a   ; reducido al margen que toca
	add a,00ch		;8e0d   ; mas doce, y complementado
	cpl			;8e0f
	ld e,a			;8e10
	ld a,(0e03eh)		;8e11
	call multiplica_arranca		;8e14   ; multiplicado por la potencia: en el rough el golpe sale mas corto y nunca igual
	ld (0e03eh),a		;8e17
carga_los_datos_del_palo:		; Trae de tabla_palos, con IX, los parametros del palo elegido
	ld a,(0e042h)		;8e1a   ; carga los parametros del palo actual (0xE042) desde tabla_palos
	ld c,a			;8e1d   ; el palo indexa la tabla byte a byte
	ld b,000h		;8e1e
	ld ix,092e2h		;8e20   ; IX en tabla_palos
	add ix,bc		;8e24
	ld a,(ix+000h)		;8e26   ; primer campo: cuanto pierde la velocidad vertical en cada paso, o sea la gravedad del palo
	ld (0e03dh),a		;8e29   ; campo +0x00: distancia base del palo, a (0xE03D)
	ld a,(ix+01ah)		;8e2c   ; campo +0x1A: convertido por 0x90A1, a (0xE03B); limpia (0xE03C)
	call aplica_el_efecto		;8e2f
	ld (0e03bh),a		;8e32
	xor a			;8e35   ; la parte alta de esa velocidad, a cero
	ld (0e03ch),a		;8e36
	ld a,(ix+027h)		;8e39   ; campo +0x27: convertido por 0x90A1, a (0xE047) y (0xE03F)
	call aplica_el_efecto		;8e3c
	ld (0e047h),a		;8e3f   ; el mismo valor va a (0xE047), los pasos del rodado
	ld (0e03fh),a		;8e42   ; y a (0xE03F), la velocidad de salida
	ld a,078h		;8e45
	ld (0e041h),a		;8e47   ; potencia inicial fija en 0x78 (0xE041)
	ld a,(0e042h)		;8e4a   ; los palos 13 y 14 (putter y variante) tienen su propio camino
	cp 00eh		;8e4d
	jp z,centra_las_deltas		;8e4f   ; el palo 14, el putter, se va derecho a rodar
	cp 00dh		;8e52
	jp z,arranca_el_rodado		;8e54   ; y el 13 tambien, pero por el otro camino
	ld a,(ix+00dh)		;8e57   ; campo +0x0D: convertido por 0x90A1, cuenta de pasos en B
	call aplica_el_efecto		;8e5a
	ld b,a			;8e5d   ; cuantos pasos dura la animacion de salida
anima_el_golpe:		; Un paso de la bola por fotograma, B veces
	push bc			;8e5e   ; bucle de animacion del golpe: avanza la posicion B veces, un paso por fotograma
	call aplica_los_incrementos		;8e5f   ; un paso de posicion
	call acumula_la_altura		;8e62   ; sigue avanzando la segunda coordenada de posicion cada paso
	call pinta_la_bola		;8e65
	pop bc			;8e68
	ld a,(0e054h)		;8e69
	and a			;8e6c   ; si la bola se ha salido de la pantalla, se corta
	ret nz			;8e6d
	call mira_si_repite		;8e6e   ; y si ha caido en el agua o toca el suelo, tambien
	ret c			;8e71
	call espera_un_cuadro		;8e72   ; un cuadro por paso
	djnz anima_el_golpe		;8e75
mira_si_ha_caido:		; Avanza y comprueba si la altura se hizo negativa: la bola toca el suelo
	call aplica_los_incrementos		;8e77   ; avanza la posicion y comprueba si la altura se hizo negativa (la bola toca el suelo)
	call acumula_la_altura		;8e7a
	ld a,h			;8e7d   ; la altura ya es negativa: la bola toca el suelo
	and a			;8e7e
	jp m,arranca_el_rodado		;8e7f
	ld a,(0e03dh)		;8e82   ; resta la distancia recorrida a la velocidad vertical restante (0xE03B)
	ld e,a			;8e85
	ld d,000h		;8e86
	ld hl,(0e03bh)		;8e88   ; la velocidad vertical
	and a			;8e8b
	sbc hl,de		;8e8c   ; menos la gravedad del palo
	ld (0e03bh),hl		;8e8e
	ld hl,0e045h		;8e91   ; lleva la cuenta de botes en (0xE045) y para cuando se agota
	ld de,0e040h		;8e94   ; y (0xE040) es el rumbo, que es lo que se desvia
	ld a,(0e043h)		;8e97   ; con efecto a un lado
	and a			;8e9a
	jr z,cuenta_los_botes		;8e9b
	dec (hl)			;8e9d   ; se descuenta un paso
	jr nz,empuja_por_el_desnivel		;8e9e
	ld (hl),a			;8ea0
	ex de,hl			;8ea1
	dec (hl)			;8ea2   ; y al llegar a cero, un paso de brujula hacia ese lado
	jr empuja_por_el_desnivel		;8ea3
cuenta_los_botes:		; Cuenta atras de rebotes; al llegar a cero pasa al siguiente tramo
	ld a,(0e044h)		;8ea5   ; cuenta atras en (hl); al llegar a cero, marca el siguiente puntero
	and a			;8ea8
	jr z,empuja_por_el_desnivel		;8ea9
	dec (hl)			;8eab
	jr nz,empuja_por_el_desnivel		;8eac
	ld (hl),a			;8eae
	ex de,hl			;8eaf
	inc (hl)			;8eb0   ; el desvio va al reves
empuja_por_el_desnivel:		; Al caer, el desnivel del hoyo (0xE046) empuja la bola tantos metros como diga, en su rumbo
	ld a,(0e046h)		;8eb1   ; saca el tipo de terreno de (0xE046) y lo escala x3 y x32 para dos tablas
	and 078h		;8eb4   ; sin desnivel, no hay empujon
	jr z,puerta_de_la_fisica		;8eb6
	rrca			;8eb8   ; los bits 3 a 6 son los metros
	rrca			;8eb9
	rrca			;8eba
	ld b,a			;8ebb
	add a,a			;8ebc   ; por tres
	add a,b			;8ebd
	ld b,a			;8ebe
	ld a,(0e046h)		;8ebf   ; y con el mismo valor sin rotar, calcula el segundo desplazamiento (x32)
	add a,a			;8ec2   ; y los bits 0 a 2 subidos a lo alto del byte: el rumbo del desnivel
	add a,a			;8ec3
	add a,a			;8ec4
	add a,a			;8ec5
	add a,a			;8ec6
acumula_el_subpixel:		; Suma el sub-pixel de la coordenada con signo, B veces
	push bc			;8ec7   ; acumula el sub-pixel de la coordenada X con signo, B veces
	push af			;8ec8
	call lee_el_seno		;8ec9   ; componente de columna de ese rumbo
	call corrige_por_el_signo		;8ecc   ; con el signo puesto
	ld hl,(0e02dh)		;8ecf
	add hl,de			;8ed2   ; sumada a la columna
	ld (0e02dh),hl		;8ed3
	ld a,(0e02fh)		;8ed6
	adc a,d			;8ed9   ; con el acarreo a la parte entera
	ld (0e02fh),a		;8eda
	pop af			;8edd
	push af			;8ede
	call gira_noventa_grados		;8edf   ; y la componente de fila
	call corrige_por_el_signo		;8ee2   ; y hace lo mismo con la coordenada Y en la misma vuelta
	ld hl,(0e030h)		;8ee5
	add hl,de			;8ee8   ; sumada a la fila
	ld (0e030h),hl		;8ee9
	ld a,(0e032h)		;8eec
	adc a,d			;8eef
	ld (0e032h),a		;8ef0
	pop af			;8ef3   ; sigue acumulando mientras B no llegue a cero
	pop bc			;8ef4
	djnz acumula_el_subpixel		;8ef5   ; tantas veces como metros diga el desnivel
puerta_de_la_fisica:		; Si (0xE054) esta ocupado no sigue; si no, otro paso de fisica
	call pinta_la_bola		;8ef7   ; puerta de estado: si (0xE054) esta ocupado sale, si no sigue la fisica
	ld a,(0e054h)		;8efa
	and a			;8efd   ; la bola se ha ido: no hay mas fisica
	ret nz			;8efe
	call mira_si_repite		;8eff   ; ni si el golpe se repite
	ret c			;8f02
	call espera_un_cuadro		;8f03   ; un cuadro por paso
	jp mira_si_ha_caido		;8f06
arranca_el_rodado:		; Velocidad a cero y tantos pasos como diga (0xE047)
	ld hl,00000h		;8f09
	ld (0e033h),hl		;8f0c   ; la altura a cero: la bola ya rueda
	ld a,(0e047h)		;8f0f   ; tantos pasos de rodado como diga el palo
	ld b,a			;8f12
avanza_y_mira_banderas:		; Un paso mas, y sale en cuanto se levanta alguna bandera de estado
	push bc			;8f13   ; avanza la posicion y el estado de la bola; sale si hay una bandera activa
	call aplica_los_incrementos		;8f14
	call pinta_la_bola		;8f17
	pop bc			;8f1a
	ld a,(0e054h)		;8f1b
	ld hl,0e056h		;8f1e
	or (hl)			;8f21   ; bola perdida o fuera de limites: se acabo
	ret nz			;8f22
	call mira_si_repite		;8f23   ; si no hay bandera de estado, comprueba el resultado con 0x90B2
	ret c			;8f26
	ld a,(0e05bh)		;8f27
	and a			;8f2a   ; con la bola dentro del hoyo, se estira un paso mas
	jr z,alterna_el_sonido		;8f2b
	dec b			;8f2d
	jr nz,un_paso_mas		;8f2e
	inc b			;8f30
un_paso_mas:		; Rehace el contador para dar otra vuelta
	inc b			;8f31
alterna_el_sonido:		; Espera fotogramas y va cambiando la pista segun (0xE059)
	call espera_un_cuadro		;8f32   ; espera fotogramas y alterna la pista de PSG segun (0xE059)
	djnz avanza_y_mira_banderas		;8f35
	ld a,(0e059h)		;8f37
	xor 001h		;8f3a   ; alterna la pista 0 y la 1 segun este en el agua
	call z,suena_la_pista		;8f3c
	ret			;8f3f
pinta_la_bola:		; Variables en 0xE021 en modo normal y en 0xE025 en el alternativo
	ld de,0e021h		;8f40   ; 0xE021 en modo normal, 0xE025 en el alternativo (jugador 2)
	ld bc,0e029h		;8f43   ; 0xE029 es la fila del sprite del golfista
	ld a,(0e007h)		;8f46
	and a			;8f49
	push af			;8f4a
	jr z,mueve_la_bola		;8f4b
	ld de,0e025h		;8f4d   ; y el jugador 2 usa las variables de 0xE025
mueve_la_bola:		; Actualiza la posicion y le resta el estado de animacion (0xE034)
	ld a,(0e032h)		;8f50   ; actualiza la posicion y marca el estado con 0xD1 si toca
	sub 002h		;8f53   ; el sprite va dos filas por encima de la casilla
	ld (bc),a			;8f55
	ld hl,0e034h		;8f56   ; resta el estado de animacion (0xE034) a la posicion para el siguiente marco
	sub (hl)			;8f59   ; menos la altura de la bola: asi sube por la pantalla
	ld (de),a			;8f5a
	ld a,(hl)			;8f5b
	and a			;8f5c   ; con la bola en el suelo
	jr nz,bola_fuera_de_campo		;8f5d
	ld a,0d1h		;8f5f   ; el sprite del golfista se esconde
	ld (bc),a			;8f61
bola_fuera_de_campo:		; Con la fila por encima de 0xC0 llama al manejador de fuera de campo
	ld a,(0e032h)		;8f62   ; si la fila se pasa de 0xC0, llama al manejador de fuera de campo 0x902F
	cp 0c0h		;8f65   ; por debajo de la fila 0xC0 la bola se ha salido por abajo
	call nc,fuera_de_campo		;8f67
	ld a,(0e02fh)		;8f6a   ; construye las coordenadas X/Y de la sprite de la bola para el atributo
	dec a			;8f6d   ; la columna, una a la izquierda
	inc de			;8f6e
	ld (de),a			;8f6f
	inc bc			;8f70
	ld (bc),a			;8f71
	cp 058h		;8f72   ; y por la izquierda de la 0x58 tambien se sale
	call c,fuera_de_campo		;8f74
	ld a,(0e034h)		;8f77   ; y el patron/color segun si el golpe lleva mas de 8 pasos
	cp 008h		;8f7a   ; por encima de ocho pasos de altura
	ld a,001h		;8f7c
	sbc a,000h		;8f7e   ; el patron de la bola cambia: la bola en el aire se ve mas gorda
	rlca			;8f80
	rlca			;8f81
	add a,000h		;8f82
	inc de			;8f84
	ld (de),a			;8f85
	ld a,008h		;8f86
	inc bc			;8f88
	ld (bc),a			;8f89
	pop af			;8f8a
	ld a,00fh		;8f8b   ; color 15 para el jugador 1
	jr z,marca_el_segundo_golpe		;8f8d
	ld a,009h		;8f8f   ; y 9 para el jugador 2
marca_el_segundo_golpe:		; Enciende el seguimiento del segundo golpe en curso
	inc de			;8f91   ; marca el segundo golpe en curso y arranca su seguimiento
	ld (de),a			;8f92
	ld a,001h		;8f93
	inc bc			;8f95
	ld (bc),a			;8f96
	ld a,(0e00fh)		;8f97   ; en la vista normal, mira que hay bajo la bola y ajusta la fila del golfista segun el terreno
	and a			;8f9a
	jr nz,limpia_los_sprites		;8f9b   ; en la vista del green no hace falta
	call clasifica_la_caida		;8f9d   ; mira el tile bajo la bola
	ld a,(0e05bh)		;8fa0
	and a			;8fa3   ; (0xE05B) a 1 es la bola dentro del hoyo
	jr z,clasifica_el_angulo		;8fa4
	dec a			;8fa6
	jr z,marca_reposo		;8fa7   ; y ahi el golfista desaparece
	ld hl,0e029h		;8fa9
	ld a,(hl)			;8fac
	sub 005h		;8fad   ; y a 2, sube cinco filas: la bola asomando por el borde
	ld (hl),a			;8faf
	jr clasifica_el_angulo		;8fb0
marca_reposo:		; Esconde el sprite del golfista dejando 0xD1 en su fila (0xE029)
	ld a,0d1h		;8fb2
	ld (0e029h),a		;8fb4
clasifica_el_angulo:		; Con menos de doce pasos, clasifica el angulo por la fila desplazada
	ld a,(0e034h)		;8fb7   ; con menos de 12 pasos, clasifica el angulo con la fila desplazada
	cp 00ch		;8fba   ; a partir de doce pasos de altura no se mira nada
	jr nc,limpia_los_sprites		;8fbc
	ld a,(0e032h)		;8fbe
	push af			;8fc1
	ld hl,0e034h		;8fc2
	sub (hl)			;8fc5   ; mira el tile un paso mas arriba, donde estara la sombra
	ld (0e032h),a		;8fc6
	call clasifica_la_caida		;8fc9
	pop af			;8fcc
	ld (0e032h),a		;8fcd
	ld a,(0e05bh)		;8fd0   ; y otra vez para distinguir agua (0xE05B==1) de otro terreno especial (==2)
	dec a			;8fd3   ; (0xE05B) a 1
	push af			;8fd4
	call clasifica_la_caida		;8fd5   ; se vuelve a clasificar con la fila original
	pop af			;8fd8
	jr nz,limpia_los_sprites		;8fd9
	ld a,(0e05bh)		;8fdb   ; con terreno especial 2 (no agua), prepara la posicion para redibujar la bola
	and a			;8fde
	jr z,limpia_los_sprites		;8fdf
	ld hl,0e021h		;8fe1
	ld a,(0e007h)		;8fe4
	and a			;8fe7   ; las variables del jugador 1
	jr z,marca_reposo_aqui		;8fe8
	ld hl,0e025h		;8fea   ; o las del 2
marca_reposo_aqui:		; El mismo 0xD1, sobre la fila de sprite que traiga HL
	ld a,0d1h		;8fed
	ld (hl),a			;8fef
	ld (0e029h),a		;8ff0
limpia_los_sprites:		; Borra los doce bytes de atributos antes de repintar el marcador
	ld hl,0e021h		;8ff3   ; limpia 12 bytes de VRAM 0x1B00 antes del marcador
	ld de,01b00h		;8ff6   ; los doce bytes de atributos van a VRAM 0x1B00
	ld bc,0000ch		;8ff9
	call 0005ch		;8ffc   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0e00fh)		;8fff
	and a			;9002   ; solo la vista del green sigue
	ret z			;9003
	call casilla_bajo_la_bola		;9004   ; en modo alternativo, mira el color de la casilla +0x1E0 (candidato a fuera de limites)
	ld de,001e0h		;9007   ; 0x1E0 mas alla: el mismo indice, pero en el buffer del green, que vive en 0xEAE0
	add hl,de			;900a
	ld a,(hl)			;900b
	cp 079h		;900c   ; si ahi hay un 0x79, la bola se ha salido del green
	call z,fuera_de_campo		;900e   ; si es el color 0x79, llama al manejador de fuera de campo 0x902F
	ld hl,(0e05eh)		;9011   ; calcula la distancia en pantalla hasta la bandera
	ld a,(0e02fh)		;9014
	sub l			;9017   ; columnas de diferencia hasta la bandera
	ld l,a			;9018
	ld a,(0e032h)		;9019
	sub h			;901c   ; y filas
	ld e,a			;901d
	call valor_absoluto_de_l		;901e   ; las dos en positivo
	ld a,l			;9021   ; si las dos coordenadas quedan a menos de 2 pixeles, marca la bola muy cerca (0xE055)
	cp 002h		;9022
	ret nc			;9024   ; a mas de dos pixeles no esta pegada
	ld a,e			;9025
	cp 002h		;9026
	ret nc			;9028   ; ni en el otro eje
	ld a,001h		;9029   ; y si esta, se levanta (0xE055)
	ld (0e055h),a		;902b
	ret			;902e
fuera_de_campo:		; Levanta (0xE054) y calla el PSG: la bola se ha ido
	ld a,001h		;902f
	ld (0e054h),a		;9031
	jp 00090h		;9034   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
reposo_del_jugador:		; Deja el dibujo de reposo en las variables del que juega
	ld hl,0e021h		;9037
	ld a,(0e007h)		;903a
	and a			;903d   ; el jugador 1
	jr z,pon_el_reposo		;903e
	ld hl,0e025h		;9040   ; o el 2
pon_el_reposo:		; Esconde el sprite del jugador y vuelca los atributos a la VRAM
	ld (hl),0d1h		;9043
	jr limpia_los_sprites		;9045
aplica_los_incrementos:		; Suma los dos incrementos con signo a (0xE02E) y (0xE031)
	ld a,(0e040h)		;9047   ; aplica los dos incrementos de posicion (con signo) a (0xE02E) y (0xE031)
	push af			;904a
	call componente_de_columna		;904b   ; extiende el signo del primer incremento antes de sumarlo
	call media_velocidad		;904e
	ld hl,(0e02eh)		;9051
	add hl,de			;9054   ; sumada a la columna con dieciseis bits
	ld (0e02eh),hl		;9055
	pop af			;9058
	call componente_de_fila		;9059   ; y la de fila
	call media_velocidad		;905c
	ld hl,(0e031h)		;905f
	add hl,de			;9062   ; sumada a la fila
	ld (0e031h),hl		;9063
	ret			;9066
media_velocidad:		; Con (0xE048) puesto, parte DE por dos conservando el signo
	ex de,hl			;9067   ; si (0xE048) esta puesto, divide DE entre 2 con signo
	ld a,(0e048h)		;9068
	and a			;906b   ; sin arena, la velocidad va entera
	ret z			;906c
	sra d		;906d   ; y con arena, a la mitad
	rr e		;906f
	ret			;9071
acumula_la_altura:		; Suma el desplazamiento a (0xE033) y lo recorta si se pasa
	ld hl,(0e033h)		;9072   ; acumula el desplazamiento en (0xE033) y lo recorta si se pasa de positivo
	ld de,(0e03bh)		;9075   ; la velocidad vertical
	add hl,de			;9079   ; sumada a la altura
	ld (0e033h),hl		;907a
	push hl			;907d
	ld a,h			;907e
	and a			;907f   ; con la altura negativa
	jp p,escala_la_altura		;9080
	ld hl,00000h		;9083   ; se queda en cero
	jr altura_al_psg		;9086
escala_la_altura:		; Por cuatro y menos 0x200: la escala con la que se dibuja
	add hl,hl			;9088   ; escala la posicion: x4 menos 0x200, para el calculo de coordenadas
	ld l,h			;9089
	ld h,000h		;908a
	add hl,hl			;908c
	add hl,hl			;908d
	ld de,00200h		;908e   ; menos 0x200
	ex de,hl			;9091
	and a			;9092
	sbc hl,de		;9093
altura_al_psg:		; Manda la altura al registro de tono, que es como suena el vuelo
	ld e,l			;9095   ; y eso va al periodo de tono del PSG: la bola silba mas agudo cuanto mas alto va
	xor a			;9096
	call 00093h		;9097   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,h			;909a
	ld a,001h		;909b   ; el segundo registro del PSG, la parte gorda del periodo
	pop hl			;909d
	jp 00093h		;909e   ; BIOS WRTPSG - Writes data to PSG-register
aplica_el_efecto:		; Con (0xE03E) puesto, corrige el valor por la curva del golpe
	ld e,a			;90a1   ; si (0xE03E) esta puesto, compara con 0x93B2; si no, sigue en 0x90B0
	ld a,(0e03eh)		;90a2
	and a			;90a5   ; sin potencia guardada, el valor sale tal cual
	jr z,sin_efecto		;90a6
	call multiplica_arranca		;90a8   ; y con ella, escalado
	and a			;90ab   ; nunca menos de uno
	ret nz			;90ac
	ld a,001h		;90ad
	ret			;90af
sin_efecto:		; Devuelve el valor tal cual
	ld a,e			;90b0
	ret			;90b1
mira_si_repite:		; Con la bandera de (0xE059) puesta guarda el estado y sigue
	push bc			;90b2   ; mira (0xE059): con el flag puesto guarda en (0xE049) y sigue en 0x90E8
	call clasifica_la_caida		;90b3   ; mira que hay bajo la bola
	ld a,(0e059h)		;90b6
	and a			;90b9   ; con la bola en el agua
	jr z,repite_el_golpe		;90ba
	ld (0e049h),a		;90bc   ; se marca para repetir el golpe
	jr guarda_la_posicion		;90bf
repite_el_golpe:		; Restaura la posicion guardada y calla el sonido
	ld a,(0e049h)		;90c1   ; si toca repetir el golpe, restaura la posicion guardada y silencia el sonido
	and a			;90c4   ; sin marca, no hay nada que repetir
	jr z,limpia_la_repeticion		;90c5
	ld a,(0e034h)		;90c7
	cp 002h		;90ca   ; a partir de dos pasos de altura, tampoco
	jr nc,limpia_la_repeticion		;90cc
	ld a,(0e04ah)		;90ce   ; la posicion guardada del ultimo paso bueno
	ld (0e02fh),a		;90d1
	ld a,(0e04bh)		;90d4
	ld (0e032h),a		;90d7
	call pinta_la_bola		;90da   ; con la posicion restaurada, arranca en modo alternativo segun el palo
	pop bc			;90dd
	xor a			;90de
	call suena_la_pista		;90df   ; calla el PSG con la pista 0
	scf			;90e2   ; y avisa con acarreo: el golpe se corta
	ret			;90e3
limpia_la_repeticion:		; Baja la bandera de repetir
	xor a			;90e4
	ld (0e049h),a		;90e5
guarda_la_posicion:		; Deja la posicion actual en 0xE04A y 0xE04B para el paso siguiente
	ld a,(0e02fh)		;90e8   ; guarda la posicion actual en (0xE04A)/(0xE04B) para el siguiente paso
	ld (0e04ah),a		;90eb   ; la columna del paso bueno
	ld a,(0e032h)		;90ee
	ld (0e04bh),a		;90f1   ; y su fila
	pop bc			;90f4
	ld a,(0e057h)		;90f5
	and a			;90f8   ; sin agua no hay nada que apuntar
	jr z,descuenta_el_temporizador		;90f9
	ld a,(0e04ch)		;90fb   ; si el estado cambia, desplaza la posicion guardada a (0xE04D)/(0xE04E)
	and a			;90fe
	ld a,(0e057h)		;90ff
	ld (0e04ch),a		;9102
	jr nz,suena_el_bote		;9105
	ld a,(0e04ah)		;9107
	ld (0e04dh),a		;910a   ; la posicion en la que la bola entro en el agua, para dejarla ahi
	ld a,(0e04bh)		;910d
	ld (0e04eh),a		;9110
suena_el_bote:		; Con la altura a cero, pista de PSG 6 y aviso por acarreo
	ld hl,(0e033h)		;9113   ; si (0xE033) es cero, suena la pista de PSG 6 y avisa con acarreo
	ld a,l			;9116   ; con la altura a cero, la bola acaba de tocar el suelo
	or h			;9117
	ret nz			;9118
	ld a,006h		;9119
	call suena_la_pista		;911b   ; la pista 6 es el bote
	scf			;911e   ; y avisa con acarreo
	ret			;911f
descuenta_el_temporizador:		; Guarda A en (0xE04C) y baja el contador de (0xE04F)
	ld (0e04ch),a		;9120   ; guarda A en (0xE04C) y descuenta el temporizador de (0xE04F)
	ld hl,0e04fh		;9123
	ld a,(hl)			;9126   ; el temporizador del hundimiento
	and a			;9127
	jr z,hunde_la_bola		;9128
	dec (hl)			;912a   ; que va bajando un paso por vuelta
	ret			;912b
hunde_la_bola:		; Con el contador por debajo de doce y el estado en agua, la bola se hunde
	ld a,(0e034h)		;912c   ; si el contador (0xE034) llega a 12 o el estado no es exactamente 2 (agua), no hace nada
	cp 00ch		;912f   ; a partir de doce pasos de altura no se hunde
	ret nc			;9131
	ld a,(0e05bh)		;9132
	and a			;9135   ; sin bandera, tampoco
	ret z			;9136
	dec a			;9137   ; ni con la bola dentro del hoyo
	ret z			;9138
	ld a,(0e032h)		;9139   ; clasifica el angulo con la fila desplazada un paso hacia atras
	push af			;913c
	ld hl,0e034h		;913d
	sub (hl)			;9140   ; la fila un paso mas arriba
	sub 001h		;9141
	ld (0e032h),a		;9143
	push bc			;9146
	call clasifica_la_caida		;9147   ; y se vuelve a mirar ahi
	pop bc			;914a
	pop af			;914b
	ld (0e032h),a		;914c
	ld a,(0e05bh)		;914f   ; si el estado sigue siendo 2 tras clasificar, seguro que es un chapuzon
	dec a			;9152   ; si sigue saliendo 2, la bola se hunde de verdad
	ret nz			;9153
	ld b,001h		;9154
	ld a,(0e040h)		;9156
	add a,080h		;9159   ; rumbo mas 0x80: media vuelta, la bola sale rebotada
	ld (0e040h),a		;915b
	ld hl,0fe00h		;915e   ; marca una velocidad negativa (rebote) y reinicia la posicion guardada
	ld (0e03bh),hl		;9161
	ld a,(0e04ah)		;9164
	ld (0e02fh),a		;9167   ; y vuelve a la posicion del ultimo paso bueno
	ld a,(0e04bh)		;916a
	ld (0e032h),a		;916d
	ld a,005h		;9170   ; arma un temporizador corto y suena la pista de PSG 1 (chapuzon)
	ld (0e04fh),a		;9172
	push bc			;9175
	ld a,001h		;9176   ; la pista 1 es el chapuzon
	call suena_la_pista		;9178
	pop bc			;917b
	and a			;917c
	ret			;917d
corrige_por_el_signo:		; Con D distinto de cero, complementa E
	ld a,d			;917e   ; si D no es cero, complementa E (transforma segun el signo alto)
	and a			;917f   ; con D distinto de cero el valor iba negativo
	ret z			;9180
	ld a,e			;9181   ; y se complementa
	cpl			;9182
	ld e,a			;9183
	ret			;9184
clasifica_la_caida:		; Limpia las seis banderas de 0xE056-0xE05B y decide donde ha caido la bola
	xor a			;9185   ; limpia seis banderas de estado (0xE056-0xE05B) antes de clasificar
	ld (0e056h),a		;9186
	ld (0e057h),a		;9189
	ld (0e058h),a		;918c
	ld (0e059h),a		;918f
	ld (0e05ah),a		;9192
	ld (0e05bh),a		;9195
	call casilla_bajo_la_bola		;9198   ; lee el angulo/direccion con 0x92B3
	ld a,(hl)			;919b   ; el tile del buffer que hay bajo la bola
	cp 00dh		;919c   ; por debajo de 0x0D
	jr c,reparte_los_tiles_bajos		;919e
	jr z,reparte_el_tile_0d		;91a0   ; justo 0x0D
	cp 010h		;91a2   ; cascada de once umbrales que reparte el byte 0-255 en sectores de direccion
	jr c,marca_agua		;91a4   ; hasta 0x0F, agua
	cp 060h		;91a6
	ret c			;91a8   ; de 0x10 a 0x5F no marca nada: es calle
	cp 078h		;91a9
	jr c,clasifica_por_color		;91ab   ; de 0x60 a 0x77 decide el color
	cp 094h		;91ad
	jr c,reparte_la_hierba		;91af   ; de 0x78 a 0x93, la hierba
	cp 0b4h		;91b1
	jr c,reparte_el_agua		;91b3   ; de 0x94 a 0xB3, el agua
	cp 0d2h		;91b5
	jr c,reparte_la_arena		;91b7   ; de 0xB4 a 0xD1, la arena
	cp 0e9h		;91b9
	jr c,reparte_el_green		;91bb   ; de 0xD2 a 0xE8, el green
	cp 0f8h		;91bd
	ret c			;91bf   ; de 0xE9 a 0xF7 tampoco marca nada
	cp 0fah		;91c0
	ret nc			;91c2   ; y de 0xFA para arriba, igual
marca_fuera_de_limites:		; Levanta (0xE056): fuera de limites, que cuesta un golpe y vuelta al sitio del tiro
	ld a,001h		;91c3
	ld (0e056h),a		;91c5
	ret			;91c8
reparte_los_tiles_bajos:		; Los tiles por debajo de 0x0D: con el pixel puesto es rough y sin el, fuera de limites
	call lee_el_bit_del_patron		;91c9
	jr nz,marca_rough		;91cc   ; con el pixel puesto es rough
	jr marca_fuera_de_limites		;91ce   ; y sin el, fuera de limites
reparte_el_tile_0d:		; El tile 0x0D, con la condicion al reves
	call lee_el_bit_del_patron		;91d0
	jr nz,marca_fuera_de_limites		;91d3   ; aqui al reves
	jr marca_rough		;91d5
reparte_la_hierba:		; Los tiles de 0x78 a 0x93: con el pixel puesto es rough y sin el, calle
	call lee_el_bit_del_patron		;91d7
	ret z			;91da   ; sin el pixel puesto, es calle: no marca nada
marca_rough:		; Levanta (0xE05A): la bola esta en el rough
	ld a,001h		;91db
	ld (0e05ah),a		;91dd
	ret			;91e0
reparte_el_agua:		; Los tiles de 0x94 a 0xB3: segun el color, rough o agua
	call lee_el_bit_del_patron		;91e1
	call mira_los_dos_colores		;91e4   ; el color 2 o el 3 dicen que es hierba
	jr z,marca_rough		;91e7
marca_agua:		; Levanta (0xE057): la bola esta en el agua
	ld a,001h		;91e9
	ld (0e057h),a		;91eb
	ret			;91ee
reparte_la_arena:		; Los tiles de 0xB4 a 0xD1: segun el color, rough o bunker
	call lee_el_bit_del_patron		;91ef
	call mira_los_dos_colores		;91f2   ; y aqui, que no es arena
	jr z,marca_rough		;91f5
marca_bunker:		; Levanta (0xE059): la bola esta en el bunker
	ld a,001h		;91f7
	ld (0e059h),a		;91f9
	ret			;91fc
reparte_el_green:		; Los tiles de 0xD2 a 0xE8: con el pixel puesto es rough y sin el, green
	call lee_el_bit_del_patron		;91fd
	jr nz,marca_rough		;9200   ; con el pixel puesto es rough
	ld a,001h		;9202
	ld (0e058h),a		;9204
	ret			;9207
clasifica_por_color:		; Guarda el estado y reparte segun lo que devuelva la lectura de color
	ld (0e050h),a		;9208   ; guarda el estado y clasifica el resultado de 0x9273 (bits/viento)
	call lee_el_bit_del_patron		;920b   ; sin pixel, sigue afinando
	jr z,afina_el_terreno		;920e
	call lee_el_color_de_la_casilla		;9210
	cp 001h		;9213   ; el color 1
	jr nz,afina_el_terreno		;9215
	ld a,002h		;9217   ; marca 2: la bola asoma por el borde del hoyo
	ld (0e05bh),a		;9219
	ret			;921c
afina_el_terreno:		; Cruza el bit del patron con el nibble de color para cerrar el tipo de terreno
	call casilla_bajo_la_bola		;921d   ; clasifica el terreno bajo la bola con 0x92B3+0x9273+0x9295
	push hl			;9220
	call lee_el_bit_del_patron		;9221
	call lee_el_color_de_la_casilla		;9224
	cp 00ch		;9227   ; los colores 0x0C, 0x01 y 0x06 son casos especiales que cortan la busqueda
	jr z,marca_fuera		;9229
	cp 001h		;922b
	jr z,marca_fuera		;922d
	cp 006h		;922f
	jr z,marca_fuera		;9231
	pop hl			;9233   ; recupera el puntero a la casilla
	ld a,(0e05ch)		;9234   ; si no es un caso especial, rastrea columnas vecinas para afinar el borde del terreno
	and a			;9237   ; en la primera columna de la casilla no hay vecina a la izquierda
	jr z,clasifica_el_umbral		;9238
	cp 007h		;923a   ; ni en la octava a la derecha
	jr z,clasifica_el_umbral		;923c
	push hl			;923e
	dec a			;923f   ; una columna a la izquierda
	ld (0e05ch),a		;9240
	call lee_el_bit_del_patron		;9243
	jr z,recupera_la_casilla		;9246   ; sin pixel ahi, se deja como estaba
	pop hl			;9248
	push hl			;9249
	ld a,(0e05ch)		;924a
	add a,002h		;924d   ; y dos columnas a la derecha
	ld (0e05ch),a		;924f
	call lee_el_bit_del_patron		;9252
	jr nz,marca_fuera		;9255   ; con pixel a los dos lados, la bola esta encerrada: fuera
recupera_la_casilla:		; Devuelve el puntero guardado
	pop hl			;9257
clasifica_el_umbral:		; Reparte la casilla contra los umbrales 0x66 y 0x70
	ld a,(hl)			;9258   ; clasifica (hl) contra los umbrales 0x66 y 0x70
	cp 066h		;9259   ; los tiles por debajo de 0x66 no marcan nada
	ret c			;925b
	cp 070h		;925c   ; de 0x66 a 0x6F, rough
	jp c,marca_rough		;925e
	jr marca_bunker		;9261   ; y de 0x70 en adelante, arena
marca_fuera:		; Levanta (0xE05B)
	pop hl			;9263
	ld a,001h		;9264
	ld (0e05bh),a		;9266
	ret			;9269
mira_los_dos_colores:		; Da igual si el color es 2 o 3: los dos valen
	call lee_el_color_de_la_casilla		;926a
	cp 002h		;926d   ; el color 2
	ret z			;926f
	cp 003h		;9270   ; o el 3
	ret			;9272
lee_el_bit_del_patron:		; Saca el bit del dibujo que hay justo bajo la bola: mascara de 0x92AB sobre la tabla de patrones que dice (0xF3CB)
	push hl			;9273   ; lee el bit de color de la casilla bajo la bola: mascara de tabla_bits y color table via (0xF3CB)
	ld hl,092abh		;9274
	ld a,(0e05ch)		;9277   ; la columna dentro de la casilla
	ld c,a			;927a
	ld b,000h		;927b
	add hl,bc			;927d   ; elige su mascara de un bit
	ld b,(hl)			;927e
	pop hl			;927f
	ld l,(hl)			;9280   ; el codigo de tile que hay en el buffer
	ld h,000h		;9281
	add hl,hl			;9283   ; por ocho: cada tile son ocho bytes
	add hl,hl			;9284
	add hl,hl			;9285
	ld a,(0e05dh)		;9286   ; mas la fila dentro del tile
	add a,l			;9289
	ld l,a			;928a
	ex de,hl			;928b
	ld hl,(0f3cbh)		;928c   ; BIOS: (0xF3CB) es la base de la tabla de color activa
	add hl,de			;928f   ; sumado a la base de la tabla de patrones
	call 0004ah		;9290   ; BIOS RDVRM - Reads the content of VRAM
	and b			;9293   ; y se queda con el bit exacto que hay bajo la bola
	ret			;9294
lee_el_color_de_la_casilla:		; Lee de la VRAM el color de la casilla bajo la bola. El terreno no sale de ningun mapa: sale de lo que hay pintado en la pantalla
	push af			;9295   ; lee el nibble de color de la casilla de VRAM bajo la bola (terreno real)
	ld hl,(0f3c9h)		;9296
	add hl,de			;9299   ; la misma casilla, pero en la tabla de color
	call 0004ah		;929a   ; BIOS RDVRM - Reads the content of VRAM
	ld c,a			;929d
	pop af			;929e
	jr z,nibble_de_color		;929f   ; con el bit del patron a cero, manda el nibble bajo, el color de fondo
	ld a,c			;92a1
	rrca			;92a2   ; y con el bit puesto, el nibble alto, el color de la tinta
	rrca			;92a3
	rrca			;92a4
	rrca			;92a5
	ld c,a			;92a6
nibble_de_color:		; Se queda con los cuatro bits bajos, que son el color de fondo
	ld a,c			;92a7
	and 00fh		;92a8   ; los cuatro bits del color
	ret			;92aa

; ----------------------------------------------------------------------
; DATOS tabla_bits: Los ocho bits sueltos (80 40 20 10 08 04 02 01), tabla de
;   mascara para poner/mirar un bit por indice
;   0x92ab..0x92b3  (8 bytes)
DATA_tabla_bits:
	defb 080h,040h,020h,010h,008h,004h,002h,001h	; 92ab  .@ .....

; ======================================================================
; CODIGO 0x92b3..0x92e2  (47 bytes)
; ======================================================================


casilla_bajo_la_bola:		; Fila y columna dentro de la casilla (el resto de dividir por ocho) para indexar tabla_bits
	ld a,(0e02fh)		;92b3   ; calcula fila y columna dentro de la casilla (mod 8) para tabla_bits
	sub 058h		;92b6   ; 0x58 es la columna en la que empieza el campo
	push af			;92b8
	and 007h		;92b9   ; los tres bits bajos: el pixel de columna dentro de la casilla
	ld (0e05ch),a		;92bb
	ld a,(0e032h)		;92be
	push af			;92c1
	and 007h		;92c2   ; y los tres de la fila: el pixel de fila dentro de la casilla
	ld (0e05dh),a		;92c4
	pop af			;92c7
	and 0f8h		;92c8   ; y construye la direccion de VRAM de esa casilla en la tabla de color (base 0xE9xx)
	ld h,a			;92ca
	srl h		;92cb   ; por veinte, que es lo que mide una fila del buffer, con un desplazamiento y dos sumas
	srl h		;92cd
	add a,h			;92cf
	add a,a			;92d0
	ld l,a			;92d1
	ld a,000h		;92d2   ; sobre 0xE900, el buffer del campo
	adc a,0e9h		;92d4
	ld h,a			;92d6
	pop af			;92d7
	and 0f8h		;92d8   ; y la columna entre ocho, que es lo que se suma dentro de la fila
	rrca			;92da
	rrca			;92db
	rrca			;92dc
	ld e,a			;92dd   ; toma el resto de la fila (mod 8) y calcula el byte final combinando los dos
	ld d,000h		;92de
	add hl,de			;92e0
	ret			;92e1

; ----------------------------------------------------------------------
; DATOS tabla_palos: Tabla de parametros por palo (indexada byte a byte por
;   0xE042, sin multiplicar): al menos tres campos de unos 13 valores cada uno
;   en los offsets +0x00, +0x1A y +0x27 (leidos por 0x8E1A/0x90A1); trece
;   entradas encaja con un set tipico de palos de golf. Campos sin identificar
;   uno a uno
;   0x92e2..0x9318  (54 bytes)
DATA_tabla_palos:
	defb 002h,002h,002h,003h,003h,004h,006h,008h,00ah,00ch,00eh,013h,01eh	; 92e2  .............
	defb 068h,060h,058h,05ch,04ch,04ch,04ch,048h,03ch,032h,02dh,023h,01ch	; 92ef  h`X\LLLH<2-#.
	defb 031h,032h,033h,042h,044h,04bh,05ah,06ch,090h,0b4h,0c8h,0e2h,0ffh	; 92fc  123BDKZl.....
	defb 014h,00fh,00ah,005h,005h,005h,004h,004h,004h,003h,003h,002h,002h	; 9309  .............
	defb 01eh,07fh	; 9316

; ======================================================================
; CODIGO 0x9318..0x9435  (285 bytes)
; ======================================================================


valor_absoluto_de_l:		; Deja L en positivo y sigue con E
	ld a,l			;9318   ; con L negativo
	and a			;9319
	jp p,valor_absoluto_de_e		;931a
	neg		;931d   ; se le da la vuelta
	ld l,a			;931f
valor_absoluto_de_e:		; Y deja E en positivo
	ld a,e			;9320   ; valor absoluto de E
	and a			;9321
	ret p			;9322
	neg		;9323   ; y lo mismo con E
	ld e,a			;9325
	ret			;9326
lee_los_dos_cuadrados:		; Lee en la tabla de 0xE500/0xE600 los cuadrados de L y de E
	ld h,0e5h		;9327   ; intercambia HL y DE usando la RAM 0xE5xx como paso intermedio
	ld d,h			;9329
	ld a,(hl)			;932a   ; el cuadrado de L, de 16 bits, a HL
	inc h			;932b
	ld h,(hl)			;932c
	ld l,a			;932d
	ld a,(de)			;932e   ; resta las dos mitades para completar el intercambio
	ld c,a			;932f
	inc d			;9330
	ld a,(de)			;9331
	ld d,a			;9332
	ld e,c			;9333
	ret			;9334
arranca_la_raiz:		; Prepara el primer paso de la busqueda binaria de la raiz: la mitad de 256
	xor a			;9335
	ld b,080h		;9336   ; el primer paso de la busqueda binaria: la mitad de 256
	ex de,hl			;9338
busca_la_raiz:		; Prueba un candidato, compara su cuadrado y baja el paso a la mitad: la raiz cuadrada del cartucho
	sub b			;9339   ; division por resta repetida: cuenta cuantas veces cabe DE en HL
	cp 080h		;933a   ; el 0x80 de este cp NO es una constante: es la instruccion add a,b, y 0x9355 salta a ella para SUBIR la raiz
	ld l,a			;933c
	ld h,0e5h		;933d   ; el cuadrado de ese candidato
	ld a,e			;933f
	sub (hl)			;9340   ; restado del valor que se busca
	ld c,a			;9341
	inc h			;9342
	ld a,d			;9343
	sbc a,(hl)			;9344
	jr nc,afina_la_raiz		;9345   ; con el resto de la resta, decide si el cociente es exacto
	or c			;9347
	ld a,l			;9348   ; y si da exacto, ya esta la raiz
	ret z			;9349
	srl b		;934a   ; el paso se parte por dos en cada vuelta
	jr nz,busca_la_raiz		;934c
	dec a			;934e   ; con el paso agotado, uno menos
	ret			;934f
afina_la_raiz:		; El mismo paso cuando el candidato se ha quedado corto
	or c			;9350   ; desplaza B a la derecha hasta que se vacia
	ld a,l			;9351   ; aqui tambien puede salir exacto
	ret z			;9352
	srl b		;9353   ; medio paso
	jr nz,$-26		;9355   ; y vuelve a 0x933B, o sea al operando del cp de arriba, que como instruccion es add a,b
	ret			;9357
rumbo_desde_las_componentes:		; Arcotangente de dos argumentos: con las componentes en L y E, saca el rumbo de 0 a 255
	ld a,e			;9358   ; gira la posicion y se queda con el cuadrante (2 bits) para clasificarla
	rla			;9359
	ld a,l			;935a
	rla			;935b
	rla			;935c
	and 003h		;935d   ; dan el cuadrante, dos bits
	ex af,af'			;935f   ; guardado en el AF sombra mientras se calcula
	call valor_absoluto_de_l		;9360   ; y el angulo se busca con las dos en positivo
	ld a,e			;9363   ; compara el resultado contra el limite y decide si invertir HL/DE
	cp l			;9364   ; compara las dos componentes
	jr z,angulo_medio		;9365
	jr c,prepara_la_division		;9367   ; la mayor tiene que quedar de divisor
	ex de,hl			;9369   ; y si no, se cambian
prepara_la_division:		; Ocho vueltas con el divisor ya colocado
	push af			;936a
	ld bc,00800h		;936b   ; ocho vueltas, y el cociente se va montando en C
	ld a,e			;936e
divide_por_bits:		; La division bit a bit que da la tangente del angulo
	sla c		;936f   ; desplaza el cociente
	add a,a			;9371   ; y el resto
	jr c,division_resta		;9372
	cp l			;9374
	jr c,lee_el_arcotangente		;9375
division_resta:		; El paso en el que el divisor cabe
	sub l			;9377
	inc c			;9378
lee_el_arcotangente:		; Con esa tangente, entra en la tabla de 0xE800 y corrige 0x40 si se cambiaron las componentes
	djnz divide_por_bits		;9379   ; tras el bucle, lee la tabla de 0xE800 y ajusta el valor -0x40 si hace falta
	pop af			;937b
	ld b,0e8h		;937c   ; 0xE800 es la tabla de arcotangente, montada en RAM al arrancar
	ld a,(bc)			;937e
	jr nc,coloca_en_su_cuadrante		;937f   ; con las componentes cambiadas, el angulo es el complementario
	sub 040h		;9381
	neg		;9383
coloca_en_su_cuadrante:		; Tres salidas segun el cuadrante que quedo guardado en el AF sombra
	ld c,a			;9385   ; despacho de tres vias segun el valor guardado en AF sombra
	ex af,af'			;9386
	jr z,angulo_restando		;9387   ; y el cuadrante decide como se coloca en la vuelta entera
	dec a			;9389
	jr z,angulo_sumando		;938a
	dec a			;938c
	ld a,080h		;938d
	jr z,angulo_sumando		;938f
angulo_restando:		; El cuadrante en el que el angulo va restado
	sub c			;9391   ; 0x80 menos el angulo
	add a,080h		;9392
	ret			;9394
angulo_sumando:		; Y el que va sumado
	add a,c			;9395   ; y aqui 0x80 mas
	add a,080h		;9396
	ret			;9398
angulo_medio:		; El caso de en medio, con desplazamiento de 0x20
	and a			;9399
	jr z,angulo_recto		;939a   ; las dos componentes iguales y a cero: el punto es el mismo
	ld a,020h		;939c   ; iguales pero no cero: 45 grados justos
	jr coloca_en_su_cuadrante		;939e
angulo_recto:		; El cuadrante que sale directo, 0x40
	ld a,040h		;93a0   ; y una sola componente: 90 grados
	ret			;93a2
prepara_los_catetos:		; Deja los dos valores en positivo antes de juntarlos
	call valor_absoluto_de_l		;93a3   ; los dos catetos en positivo
junta_los_dos_catetos:		; Suma los dos valores leidos de las tablas y busca el resultado de vuelta, recortando a 0x7F
	call lee_los_dos_cuadrados		;93a6   ; suma y recorta el resultado a 0x7F si se paso de positivo
	add hl,de			;93a9   ; la suma de los dos cuadrados
	call arranca_la_raiz		;93aa   ; cuya raiz es la hipotenusa
	and a			;93ad
	ret p			;93ae   ; nada por encima de 0x7F
	ld a,07fh		;93af
	ret			;93b1
multiplica_arranca:		; Entra en la multiplicacion con el signo ya apartado en el AF sombra
	ld l,a			;93b2
	xor a			;93b3   ; sin signo que apartar
	ex af,af'			;93b4
	jr multiplica_ordena		;93b5
multiplica_con_signo:		; La misma entrada, calculando antes el signo del resultado
	ld l,a			;93b7
	xor e			;93b8   ; el signo del resultado es el XOR de los dos
	ex af,af'			;93b9
	call valor_absoluto_de_l		;93ba   ; y se multiplica con los dos en positivo
multiplica_ordena:		; Pone el factor pequeno abajo, que son menos vueltas
	ld a,e			;93bd
	cp l			;93be   ; pone el factor pequeno abajo: son menos vueltas
	jr c,multiplica_prepara		;93bf
	ex de,hl			;93c1
	ld a,e			;93c2
multiplica_prepara:		; Ocho vueltas y el acumulador a cero
	ld e,l			;93c3
	ld h,000h		;93c4
	ld d,h			;93c6
	ld b,008h		;93c7   ; ocho bits
multiplica_salta_ceros:		; Se salta los bits altos que no valen nada
	add a,a			;93c9   ; los ceros de arriba no aportan nada
	jr c,multiplica_sigue		;93ca
	djnz multiplica_salta_ceros		;93cc
	ld l,h			;93ce   ; con el factor entero a cero, el resultado tambien
	jr multiplica_pone_el_signo		;93cf
multiplica_suma:		; El paso clasico: desplaza y suma si el bit esta puesto
	add hl,hl			;93d1   ; el paso clasico: desplazar
	rla			;93d2
	jr nc,multiplica_sigue		;93d3
	add hl,de			;93d5   ; y sumar si el bit esta puesto
multiplica_sigue:		; La vuelta del bucle
	djnz multiplica_suma		;93d6
multiplica_pone_el_signo:		; Devuelve el resultado con el signo que se aparto al empezar
	ex af,af'			;93d8   ; valor absoluto de HL
	jp p,multiplica_devuelve		;93d9
	xor a			;93dc   ; y niega HL si tocaba
	sub l			;93dd
	ld l,a			;93de
	sbc a,a			;93df
	sub h			;93e0
	ld h,a			;93e1
	ret			;93e2
multiplica_devuelve:		; Sale con la parte alta en A
	ld a,h			;93e3   ; el byte alto es el resultado escalado
	ret			;93e4
prepara_la_multiplicacion:		; Coloca los dos factores y su signo
	ld l,a			;93e5
	ld a,d			;93e6
	and a			;93e7   ; el signo llega en D
	ex af,af'			;93e8
	jr multiplica_ordena		;93e9
gira_noventa_grados:		; Resta 0x40, que son noventa grados: con eso el mismo seno hace de coseno
	sub 040h		;93eb   ; menos 0x40, o sea noventa grados: asi el mismo seno hace de coseno
lee_el_seno:		; Toma el seno de A en la tabla de 0xE700; el bit alto del angulo es el signo
	ld l,a			;93ed   ; lee (0xE700+A) y extiende el signo a D
	ld h,0e7h		;93ee
	ld e,(hl)			;93f0
	ld d,000h		;93f1
	and a			;93f3
	ret p			;93f4   ; el bit alto del angulo es el signo de la componente
	dec d			;93f5
	ret			;93f6
monta_las_tablas_de_trigonometria:		; Monta en RAM las tres tablas de la aritmetica del juego: los cuadrados, el arcotangente y el seno
	ld hl,0e500h		;93f7   ; primera tabla: los cuadrados, en 0xE500 y 0xE600
tabla_de_cuadrados:		; Calcula el cuadrado de cada indice de 0 a 255 llamando a la multiplicacion, y lo parte en 0xE5xx y 0xE6xx
	push hl			;93fa   ; bucle que copia y refleja los pares de la curva a la vez
	ld a,l			;93fb   ; el indice es a la vez los dos factores
	ld e,a			;93fc
	call multiplica_arranca		;93fd   ; o sea que se calcula su cuadrado, llamando a la multiplicacion
	ex de,hl			;9400
	pop hl			;9401
	ld (hl),e			;9402   ; escribe la pareja reflejada en las dos mitades de la tabla
	inc h			;9403
	ld (hl),d			;9404   ; y byte alto en 0xE6xx
	dec h			;9405
	inc l			;9406   ; las 256 entradas, de 0 a 255
	jr nz,tabla_de_cuadrados		;9407
	xor a			;9409
	ld de,0e800h		;940a   ; segunda tabla: el arcotangente, en 0xE800
	ld hl,09435h		;940d   ; comprimido en 33 cuentas de racha desde 0x9435
arcotangente_toma_la_cuenta:		; Cuantas entradas seguidas valen este angulo
	ld b,(hl)			;9410   ; cuantas veces se repite este angulo
arcotangente_repite:		; Y las escribe
	ld (de),a			;9411   ; escribe A repetidas veces (cuenta en B) al expandir cada nivel de la curva
	inc e			;9412
	djnz arcotangente_repite		;9413
	inc hl			;9415
	inc a			;9416   ; el angulo siguiente
	cp 021h		;9417   ; hasta el 0x20, que son 45 grados
	jr nz,arcotangente_toma_la_cuenta		;9419
	and a			;941b
	ld bc,09495h		;941c   ; prepara los punteros de destino para reflejar la curva en 0xE73F/0xE740
	ld de,0e740h		;941f
	ld hl,0e73fh		;9422
tabla_de_senos:		; Refleja el cuarto de onda de 0x9456 a los dos lados de 0xE73F
	ld a,(bc)			;9425   ; copia y refleja la curva hacia 0xE73F/0xE740 a la vez
	ld (de),a			;9426
	ld (hl),a			;9427   ; y a su reflejo, al otro lado de 0xE73F
	dec bc			;9428
	inc de			;9429
	jr z,seno_repite_la_media_tabla		;942a
	dec l			;942c   ; hasta llenar los 128 primeros
	jr tabla_de_senos		;942d
seno_repite_la_media_tabla:		; Y copia esa media tabla en la otra mitad
	ld bc,00080h		;942f   ; y los otros 128 son una copia de esos
	ldir		;9432
	ret			;9434

; ----------------------------------------------------------------------
; DATOS tabla_curva: Las dos tablas de trigonometria, comprimidas: los 33
;   primeros bytes son cuentas de racha del ARCOTANGENTE que 0x9409 expande a
;   0xE800 (256 entradas de 0 a 0x20, o sea de 0 a 45 grados), y los 64
;   siguientes, desde 0x9456, un CUARTO DE SENO que 0x9425 refleja y repite
;   hasta llenar 0xE700-0xE7FF con una onda de 256 pasos y amplitud 255. La
;   tercera tabla, la de los cuadrados de 0xE500/0xE600, no esta en la ROM:
;   0x93FA la calcula llamando 256 veces a la multiplicacion
;   0x9435..0x9496  (97 bytes)
DATA_tabla_curva:
	defb 004h,006h,006h,007h,006h,006h,007h,006h,007h,006h,007h,007h,007h,007h,007h,007h	; 9435  ................
	defb 007h,008h,007h,008h,008h,009h,008h,009h,009h,00ah,009h,00ah,00bh,00bh,00bh,00ch	; 9445  ................
	defb 006h,000h,006h,00dh,013h,019h,01fh,026h,02ch,032h,038h,03eh,044h,04ah,050h,056h	; 9455  .......&,28>DJPV
	defb 05ch,062h,068h,06dh,073h,079h,07eh,084h,089h,08eh,093h,098h,09dh,0a2h,0a7h,0ach	; 9465  \bhmsy~.........
	defb 0b1h,0b5h,0b9h,0beh,0c2h,0c6h,0cah,0ceh,0d1h,0d5h,0d8h,0dch,0dfh,0e2h,0e5h,0e7h	; 9475  ................
	defb 0eah,0edh,0efh,0f1h,0f3h,0f5h,0f7h,0f8h,0fah,0fbh,0fch,0fdh,0feh,0ffh,0ffh,0ffh	; 9485  ................
	defb 0ffh	; 9495

; ======================================================================
; CODIGO 0x9496..0x960c  (374 bytes)
; ======================================================================


monta_la_pantalla:		; SCREEN 2, apaga el video, limpia la tabla de nombres, descomprime los sprites y engancha H.TIMI
	ld a,001h		;9496
	ld (0f3ebh),a		;9498   ; apunta la pagina de la VRAM antes de cambiar de modo
	ld hl,0f3e0h		;949b
	set 1,(hl)		;949e
	call 00072h		;94a0   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | SCREEN 2 por la BIOS
	call 00041h		;94a3   ; BIOS DISSCR - Inhibits the screen display
	call limpia_la_pantalla		;94a6   ; limpia la tabla de nombres 0x1800 y las variables 0xE249-0xE427
	ld de,0960ch		;94a9   ; decomprime el marcador (HUD) por rachas a VRAM 0x3800-0x3A60
	ld hl,03800h		;94ac
	ld bc,03a60h		;94af
	call rachas		;94b2   ; los diecinueve sprites, comprimidos por rachas, a VRAM 0x3800
	di			;94b5
	ld a,0c3h		;94b6   ; engancha H.TIMI (0xFD9F) al manejador de interrupcion propio
	ld (0fd9fh),a		;94b8
	ld hl,interrupcion		;94bb
	ld (0fda0h),hl		;94be
	ei			;94c1
	call carga_las_tablas		;94c2   ; monta las seis tablas de patrones y colores (tres tercios cada una)
	call pinta_el_panel		;94c5   ; escribe los rotulos del marcador sobre la tabla de nombres
	jp 00044h		;94c8   ; BIOS ENASCR - Displays the screen
interrupcion:		; Un cuadro: marca (0xE429) y deja que el reproductor de PSG avance un paso
	ld hl,0e429h		;94cb   ; la interrupcion (H.TIMI): marca el fotograma nuevo en (0xE429)
	ld (hl),001h		;94ce   ; marca que ha pasado un cuadro
	push af			;94d0
	call avanza_el_sonido		;94d1   ; y deja que el reproductor de PSG avance un paso
	pop af			;94d4
	ret			;94d5
espera_un_cuadro:		; Baja el marcador de cuadro y espera a que la interrupcion lo levante
	ld hl,0e429h		;94d6
	ld (hl),000h		;94d9   ; baja el marcador
espera_el_marcador:		; El bucle de espera propiamente dicho
	ld a,(hl)			;94db   ; y espera a que la interrupcion lo levante
	and a			;94dc
	jr z,espera_el_marcador		;94dd
	ret			;94df
espera_b_cuadros:		; Tantos cuadros como diga B
	push hl			;94e0
espera_cuadros_bucle:		; La vuelta que gasta un cuadro por paso
	call espera_un_cuadro		;94e1   ; un cuadro por vuelta
	djnz espera_cuadros_bucle		;94e4
	pop hl			;94e6
	ret			;94e7
espera_o_pulsacion:		; Deja pasar BC cuadros, pero sale antes si el mando se pulsa tres lecturas seguidas
	call espera_un_cuadro		;94e8   ; espera hasta que tres condiciones seguidas de 0x9791 se cumplan
	ld hl,0e42ah		;94eb   ; usa (0xE42A) para contar cuantas veces se cumplio la condicion
	ld (hl),000h		;94ee   ; (0xE42A) cuenta cuantas lecturas seguidas van pulsadas
	call lee_el_disparo		;94f0   ; primera lectura
	ret nz			;94f3
	inc (hl)			;94f4
	call lee_el_disparo		;94f5   ; segunda
	ret nz			;94f8
	inc (hl)			;94f9
	call lee_el_disparo		;94fa   ; y tercera: con las tres, sale sin acarreo
	ret nz			;94fd
	dec bc			;94fe   ; cada vuelta consume un fotograma de BC, o sale con acarreo si se agoto
	ld a,c			;94ff
	or b			;9500
	jr nz,espera_o_pulsacion		;9501
	scf			;9503   ; agotados los cuadros, sale con acarreo
	ret			;9504
carga_las_tablas:		; Las seis llamadas: tres tercios de patrones y tres de color
	or 0afh		;9505   ; seis llamadas: tres tercios de patrones y tres de color
	ld hl,00000h		;9507
	call carga_un_tercio_de_patron		;950a   ; primer tercio de patrones
	ld hl,00800h		;950d
	call carga_un_tercio_de_patron		;9510   ; segundo
	ld hl,01000h		;9513
	call carga_un_tercio_de_patron		;9516   ; y tercero
	ld hl,02000h		;9519
	call carga_un_tercio_de_color		;951c   ; los tres de color usan el formato de parejas
	ld hl,02800h		;951f
	call carga_un_tercio_de_color		;9522
	ld hl,03000h		;9525
	jp carga_un_tercio_de_color		;9528   ; los tres primeros tercios usan el formato de rachas
carga_un_tercio_de_patron:		; Con Z levantado carga la tabla corta del rotulo, y si no la larga del campo
	push af			;952b
	jr z,carga_el_rotulo_patron		;952c   ; con Z levantado toca la tabla corta, la del rotulo
	call descomprime_patrones		;952e
	pop af			;9531
	ret			;9532
carga_el_rotulo_patron:		; Los catorce tiles del rotulo, 112 bytes desde 0xBDAB
	ld de,0bdabh		;9533   ; variante corta (112 bytes) del formato de rachas, sin llamador activo
	set 7,l		;9536   ; bit 7 de L: el rotulo empieza en el tile 0x10 del tercio
	ld b,h			;9538
	ld a,l			;9539
	add a,070h		;953a   ; 0x70 mas: son catorce tiles, 112 bytes
	ld c,a			;953c
	call rachas		;953d
	pop af			;9540
	ret			;9541
carga_un_tercio_de_color:		; Lo mismo para el color
	push af			;9542
	jr z,carga_el_rotulo_color		;9543
	call descomprime_color		;9545
	pop af			;9548
	ret			;9549
carga_el_rotulo_color:		; El color de esos catorce tiles, desde 0xBDDB
	ld de,0bddbh		;954a   ; variante corta (112 bytes) del formato de parejas, sin llamador activo
	set 7,l		;954d
	ld b,h			;954f
	ld a,l			;9550
	add a,070h		;9551
	ld c,a			;9553
	call parejas		;9554
	pop af			;9557
	ret			;9558
limpia_la_pantalla:		; Pone a cero la tabla de nombres y las variables de 0xE249
	xor a			;9559   ; la tabla de nombres entera, 768 celdas
	ld bc,00300h		;955a
	ld hl,01800h		;955d
	call 00056h		;9560   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e249h		;9563   ; y las variables de 0xE249 a 0xE427
	ld de,0e24ah		;9566
	ld bc,001dfh		;9569
	ld (hl),000h		;956c
	ldir		;956e
	ret			;9570
pinta_el_panel:		; Escribe el panel del marcador entero, veinticuatro filas
	ld hl,01801h		;9571   ; el panel arranca en la columna 1 de la fila 0
	ld de,096f5h		;9574   ; con el guion de 0x96F5
	ld c,018h		;9577   ; veinticuatro filas
	jr panel_fila		;9579
pinta_seis_filas:		; La variante corta del panel, seis filas desde 0x1A21
	ld c,006h		;957b   ; la variante corta: seis filas
	jr panel_desde_1a21		;957d
pinta_siete_filas:		; Y la de siete
	ld c,007h		;957f
panel_desde_1a21:		; Coloca origen y guion para las variantes cortas
	ld hl,01a21h		;9581   ; desde la fila 13, columna 1
	ld de,0976ah		;9584
panel_fila:		; Diez celdas y un salto de veintidos para caer en la siguiente
	ld b,00ah		;9587   ; diez celdas por fila y un salto de 22 para caer en la siguiente: el panel del marcador ocupa las columnas 1 a 10 de las 24 filas, y el campo entra por la 11
	call guion_de_texto		;9589
	push de			;958c
	ld de,00016h		;958d
	add hl,de			;9590   ; y veintidos de salto: el campo entra por la columna 11
	pop de			;9591
	dec c			;9592
	jr nz,panel_fila		;9593
	ret			;9595
guion_de_texto:		; Interpreta el guion: rachas por debajo de 0x20, ASCII literal por encima
	push bc			;9596   ; guarda B, que el interprete lo gasta
guion_lee_un_codigo:		; Decide si el byte es orden de control o caracter
	ld a,(de)			;9597   ; en el guion de texto, los codigos menores que 0x20 son ordenes de control
	cp 020h		;9598   ; por debajo de 0x20 es una orden
	jr nc,guion_escribe_el_caracter		;959a
	ld c,a			;959c
	res 4,c		;959d   ; el bit 4 fuera: quedan las celdas que hay que rellenar
	cp 010h		;959f   ; por debajo de 0x10 el relleno es el espacio
	ld a,020h		;95a1
	jr c,guion_prepara_la_racha		;95a3
	inc de			;95a5   ; y a partir de 0x10 lo dice el byte siguiente
	ld a,(de)			;95a6
guion_prepara_la_racha:		; Descuenta uno antes de entrar en el bucle de relleno
	dec c			;95a7   ; una celda la escribe el camino comun
guion_rellena:		; Escribe el relleno tantas celdas como diga la orden
	call escribe_en_vram		;95a8   ; y las demas, aqui
	dec b			;95ab
	dec c			;95ac
	jr nz,guion_rellena		;95ad
guion_escribe_el_caracter:		; Manda el caracter y pasa al siguiente
	call escribe_en_vram		;95af   ; la celda, sea relleno o caracter
	inc de			;95b2
	djnz guion_lee_un_codigo		;95b3   ; hasta gastar las que pedia B
	pop bc			;95b5
	ret			;95b6
guarda_el_campo:		; Copia las 480 celdas ya dibujadas de 0xE900 al buffer de 0xE069
	ld a,(0e004h)		;95b7   ; copia el campo ya dibujado (0xE900, 480 bytes) al buffer 0xE069
	and a			;95ba   ; sin (0xE004) puesto no hay transicion: se vuelca y ya
	jp z,vuelca_el_campo		;95bb
	ld hl,0e900h		;95be
	ld de,0e069h		;95c1
	ld bc,001e0h		;95c4
	ldir		;95c7   ; el campo dibujado se guarda aparte, en 0xE069
	ld b,019h		;95c9   ; veinticinco pasadas
	ld de,0e249h		;95cb
vuelca_por_puerto:		; Prepara el volcado directo al puerto del VDP
	push bc			;95ce
	push de			;95cf
	ld b,018h		;95d0   ; veinticuatro filas por pasada
	ld hl,0180bh		;95d2   ; desde la columna 11 de la fila 0
vuelca_una_fila:		; Veinte bytes por fila
	push bc			;95d5
	ld bc,(00007h)		;95d6   ; lee el puerto de datos del VDP de la BIOS
	ld b,014h		;95da   ; veinte celdas
	call 00053h		;95dc   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;95df
vuelca_con_outi:		; El volcado byte a byte con OUTI, sin pasar por la BIOS
	outi		;95e0   ; vuelca un bloque a puerto de E/S con OUTI, byte a byte
	jr nz,vuelca_con_outi		;95e2
	ex de,hl			;95e4
	ld bc,00020h		;95e5   ; y 32 de salto: la fila siguiente
	add hl,bc			;95e8
	pop bc			;95e9
	djnz vuelca_una_fila		;95ea
	pop de			;95ec   ; y sigue con el siguiente bloque de 32 bytes hasta acabar
	ld hl,0ffech		;95ed   ; 0xFFEC es -20: cada pasada empieza veinte celdas antes
	add hl,de			;95f0
	ex de,hl			;95f1
	call espera_un_cuadro		;95f2   ; dos cuadros entre pasada y pasada: asi el campo aparece por barrido
	call espera_un_cuadro		;95f5
	pop bc			;95f8
	djnz vuelca_por_puerto		;95f9
	ld hl,0e069h		;95fb
restaura_el_campo:		; Devuelve las 480 celdas guardadas a su sitio
	ld de,0e249h		;95fe
	ld bc,001e0h		;9601   ; las 480 celdas guardadas vuelven a 0xE249
	ldir		;9604
	ret			;9606
escribe_en_vram:		; Escribe A donde apunte HL y avanza: el escritor que usan todos los guiones
	call 0004dh		;9607   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;960a
	ret			;960b

; ----------------------------------------------------------------------
; DATOS sprites_rle: Los diecinueve sprites de 16x16 del juego, comprimidos
;   por rachas; decomprime a 608 bytes en VRAM 0x3800, que es la tabla de
;   PATRONES DE SPRITE -el registro 6 del VDP vale 0x07, o sea 7*0x800-.
;   Identico byte a byte a la VRAM de openMSX
;   0x960c..0x96f5  (233 bytes)
DATA_sprites_rle:
	defb 000h,060h,060h,0afh,000h,0aah,000h,060h,0f0h,0f0h,060h,0afh,000h,0a9h,000h,000h	; 960c  .``....`..`.....
	defb 060h,0f0h,060h,0afh,000h,0a9h,000h,020h,020h,0d8h,020h,020h,0afh,000h,0a8h,000h	; 961c  `.`....  .  ....
	defb 0c0h,0e0h,0c0h,0afh,000h,0aah,000h,0a3h,080h,0afh,000h,0a8h,000h,010h,010h,038h	; 962c  ...............8
	defb 038h,07ch,07ch,0feh,0feh,0afh,000h,0a5h,000h,0a6h,018h,0afh,000h,0a5h,000h,0a6h	; 963c  8||.............
	defb 03ch,0afh,000h,0a5h,000h,0a6h,07eh,0afh,000h,0a5h,000h,0a6h,0ffh,0afh,000h,0a5h	; 964c  <.....~.........
	defb 000h,000h,000h,001h,003h,007h,00fh,0a6h,001h,0a2h,000h,080h,0c0h,0e0h,0f0h,0a6h	; 965c  ................
	defb 080h,000h,000h,0a1h,000h,001h,0a1h,000h,001h,003h,007h,00eh,01ch,008h,0a4h,000h	; 966c  ................
	defb 0f8h,0f8h,078h,0f8h,0d8h,088h,0a5h,000h,0a5h,000h,03fh,03fh,0a9h,000h,020h,030h	; 967c  ..x.......??.. 0
	defb 038h,0fch,0fch,038h,030h,020h,0a2h,000h,0a1h,000h,008h,01ch,00eh,007h,003h,001h	; 968c  8..80 ..........
	defb 0a1h,000h,001h,0a8h,000h,088h,0d8h,0f8h,078h,0f8h,0f8h,0a1h,000h,000h,000h,0a6h	; 969c  ........x.......
	defb 001h,00fh,007h,003h,001h,0a2h,000h,0a6h,080h,0f0h,0e0h,0c0h,080h,000h,000h,0a5h	; 96ac  ................
	defb 000h,011h,01bh,01fh,01eh,01fh,01fh,0a4h,000h,010h,038h,070h,0e0h,0c0h,080h,0a1h	; 96bc  ..........8p....
	defb 000h,080h,0a1h,000h,0a2h,000h,004h,00ch,01ch,03fh,03fh,01ch,00ch,004h,0a9h,000h	; 96cc  .........??.....
	defb 0fch,0fch,0a5h,000h,0a1h,000h,01fh,01fh,01eh,01fh,01bh,011h,0a8h,000h,080h,0a1h	; 96dc  ................
	defb 000h,080h,0c0h,0e0h,070h,038h,010h,0a1h,000h	; 96ec  ....p8...

; ----------------------------------------------------------------------
; DATOS guion_hud: Guion que escribe los rotulos del marcador (TOP, 1UP, 2UP,
;   SHOTS, HOLE, PAR, POWER, CURVE, CLUB) en la tabla de nombres VRAM 0x1800,
;   llamado desde 0x9571 con codigos de control mezclados con texto ASCII
;   literal
;   0x96f5..0x9791  (156 bytes)
DATA_guion_hud:
	defb 027h,017h,028h,029h,021h,02ah,054h,04fh,050h,004h,02bh,021h,02ah,031h,055h,050h	; 96f5  '.()!*TOP.+!*1UP
	defb 004h,02bh,021h,02ah,032h,055h,050h,004h,02bh,021h,02ch,017h,02dh,02eh,022h,02ah	; 9705  .+!*2UP.+!,.-."*
	defb 020h,053h,048h,04fh,054h,053h,020h,02bh,021h,02ah,020h,031h,055h,050h,003h,02bh	; 9715   SHOTS +!* 1UP.+
	defb 021h,02ah,020h,032h,055h,050h,003h,02bh,021h,02ch,017h,02dh,02eh,021h,02ah,048h	; 9725  !* 2UP.+!,.-.!*H
	defb 04fh,04ch,045h,003h,02bh,021h,02ah,005h,03fh,020h,02bh,021h,02ah,020h,050h,041h	; 9735  OLE.+!*.? +!* PA
	defb 052h,003h,02bh,023h,02ah,020h,05fh,05fh,004h,02bh,021h,02ah,020h,05fh,05fh,004h	; 9745  R.+#* __.+!* __.
	defb 02bh,021h,02ah,020h,0d8h,0d8h,004h,02bh,021h,02ah,020h,0d8h,0d8h,004h,02bh,021h	; 9755  +!* ...+!* ...+!
	defb 024h,017h,025h,026h,021h,009h,022h,002h,050h,04fh,057h,045h,052h,002h,021h,020h	; 9765  $.%&!.".POWER.! 
	defb 017h,000h,020h,021h,002h,043h,055h,052h,056h,045h,002h,021h,020h,0d2h,015h,094h	; 9775  .. !.CURVE.! ...
	defb 0d3h,020h,021h,009h,021h,020h,043h,04ch,055h,042h,004h,021h	; 9785  . !.! CLUB.!

; ======================================================================
; CODIGO 0x9791..0x99dd  (588 bytes)
; ======================================================================


lee_el_disparo:		; Lectura estable del boton, con la variable (0xE42A) diciendo teclado o joystick
	push bc			;9791
disparo_dos_lecturas:		; Lee dos veces y no se fia hasta que las dos coinciden
	ld a,(0e42ah)		;9792
	call 000d8h		;9795   ; BIOS GTTRIG - Returns current trigger status | (0xE42A) dice si se lee el teclado o el joystick
	push af			;9798
	ld a,(0e42ah)		;9799
	call 000d8h		;979c   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;979f
	cp b			;97a0   ; dos lecturas seguidas tienen que dar lo mismo
	jr nz,disparo_dos_lecturas		;97a1
	and a			;97a3
	jr z,disparo_guarda		;97a4
	ld a,(0e42bh)		;97a6   ; y ademas se compara con la lectura anterior: asi no se repite el pulsado
	cpl			;97a9
	and a			;97aa
	ld a,b			;97ab
disparo_guarda:		; Deja el resultado en (0xE42B)
	ld (0e42bh),a		;97ac   ; el estado del boton se guarda en (0xE42B)
	pop bc			;97af
	ret			;97b0
lee_la_direccion:		; Lectura estable de la direccion, con el mismo truco de las dos lecturas
	call lee_el_mando		;97b1   ; espera a que dos lecturas seguidas de 0x97BE coincidan (lectura estable)
	push af			;97b4
	call lee_el_mando		;97b5
	pop bc			;97b8
	cp b			;97b9   ; igual con la direccion: no vale hasta que dos lecturas coincidan
	jr nz,lee_la_direccion		;97ba
	and a			;97bc
	ret			;97bd
lee_el_mando:		; La llamada de la BIOS, con el dispositivo que diga (0xE42A)
	ld a,(0e42ah)		;97be
	and 001h		;97c1   ; bit 0: joystick 1 o teclado
	jp 000d5h		;97c3   ; BIOS GTSTCK - Returns the joystick status
lee_los_botones_del_puerto:		; Enciende el registro 15 del PSG y lee el 14: los botones a pelo
	push af			;97c6
	ld a,00fh		;97c7
	ld e,0cfh		;97c9   ; registro 15 del PSG con el bit 4 a cero: se lee el puerto A
	call 00093h		;97cb   ; BIOS WRTPSG - Writes data to PSG-register
	call botones_devuelve		;97ce
	ld c,a			;97d1
	ld a,00fh		;97d2
	ld e,0efh		;97d4   ; y con el bit 5 a cero, el B
	call 00093h		;97d6   ; BIOS WRTPSG - Writes data to PSG-register
	call botones_devuelve		;97d9
	ld e,a			;97dc
	push de			;97dd
	ld a,00fh		;97de
	ld e,0cfh		;97e0   ; lo deja como estaba al salir
	call 00093h		;97e2   ; BIOS WRTPSG - Writes data to PSG-register
	pop de			;97e5
	pop af			;97e6
	ret			;97e7
botones_devuelve:		; Se queda con los cuatro bits bajos, complementados
	ld a,00eh		;97e8   ; registro 14: los bits del mando
	call 00096h		;97ea   ; BIOS RDPSG - Reads value from PSG-register
	and 00fh		;97ed
	xor 008h		;97ef   ; el bit 3 se invierte
	bit 3,a		;97f1   ; y si estaba puesto, el valor sale negativo
	ret z			;97f3
	or 0f0h		;97f4
	ret			;97f6
descomprime_color:		; Descomprime 2048 bytes de color desde 0xB971 al tercio que traiga HL
	ld de,0b971h		;97f7
	ld a,h			;97fa   ; la tabla de color acaba 0x800 mas alla
	add a,008h		;97fb
	ld b,a			;97fd
	ld c,l			;97fe
parejas:		; El descompresor de parejas: para cuando el puntero de VRAM llega a BC
	ld a,h			;97ff   ; mismo final por HL==BC, pero el formato de racha es distinto
	cp b			;9800   ; compara el byte alto del puntero de VRAM
	jr nz,parejas_lee_un_byte		;9801
	ld a,l			;9803   ; y el bajo: el descompresor para por el DESTINO, no por la fuente
	cp c			;9804
	ret z			;9805
parejas_lee_un_byte:		; Nibble alto a cero abre bloque; cualquier otro se escribe literal
	ld a,(de)			;9806   ; nibble alto CERO marca racha; los demas nibbles son literales
	and 0f0h		;9807   ; el nibble alto
	cp 000h		;9809
	jr z,parejas_abre_bloque		;980b   ; a cero abre un bloque
	ld a,(de)			;980d
	call escribe_en_vram		;980e   ; y si no, el byte va tal cual
	inc de			;9811
	jr parejas		;9812
parejas_abre_bloque:		; Nibble bajo para el contador exterior, byte siguiente para el interior, y detras la pareja
	push bc			;9814   ; nibble bajo=repeticiones externas, byte siguiente=repeticiones internas
	ld a,(de)			;9815
	and 00fh		;9816   ; el nibble bajo, repeticiones del bloque entero
	ld c,a			;9818
	inc de			;9819
	ld a,(de)			;981a
	ld b,a			;981b   ; el byte siguiente, repeticiones de la pareja
	inc de			;981c
	ld a,(de)			;981d   ; los dos bytes que siguen son el par que se alterna
	ex af,af'			;981e
	inc de			;981f
	ld a,(de)			;9820
	inc de			;9821
	ex af,af'			;9822
parejas_escribe:		; Alterna los dos bytes de la pareja las veces que diga el contador
	call escribe_en_vram		;9823   ; escribe el par B veces, y repite el bloque entero C+1 veces
	ex af,af'			;9826
	call escribe_en_vram		;9827   ; y luego el otro
	ex af,af'			;982a
	djnz parejas_escribe		;982b   ; B veces
	dec c			;982d
	jp p,parejas_escribe		;982e   ; y el bloque entero C+1 veces
	pop bc			;9831
	jr parejas		;9832
descomprime_patrones:		; Descomprime 2048 bytes de patrones desde 0xB324 al tercio que traiga HL
	ld de,0b324h		;9834
	ld a,h			;9837   ; la tabla de patrones acaba 0x800 mas alla
	add a,008h		;9838
	ld b,a			;983a
	ld c,l			;983b
rachas:		; El descompresor de rachas: para cuando el puntero de VRAM llega a BC, no cuando se acaba la fuente
	ld a,h			;983c   ; compara HL contra BC: para cuando la VRAM escrita llega al final
	cp b			;983d
	jr nz,rachas_lee_un_byte		;983e
	ld a,l			;9840
	cp c			;9841
	ret z			;9842
rachas_lee_un_byte:		; Nibble alto 0xA para racha, cualquier otro se escribe literal
	ld a,(de)			;9843   ; nibble alto 0xA-0xF: es una racha; si no, byte literal
	and 0f0h		;9844
	cp 0a0h		;9846   ; el nibble alto 0xA marca racha
	jr z,rachas_abre_racha		;9848
	ld a,(de)			;984a
	call escribe_en_vram		;984b   ; y cualquier otro byte se escribe tal cual
	inc de			;984e
	jr rachas		;984f
rachas_abre_racha:		; Nibble bajo mas dos es la cuenta, y el byte siguiente el valor
	push bc			;9851   ; nibble bajo+2 es la cuenta, el byte siguiente el valor repetido
	ld a,(de)			;9852
	and 00fh		;9853   ; el nibble bajo
	ld b,a			;9855
	inc b			;9856   ; mas dos: la racha mas corta son dos bytes
	inc b			;9857
	inc de			;9858
	ld a,(de)			;9859   ; y el byte siguiente es el valor
	inc de			;985a
rachas_repite:		; Escribe el valor esas veces seguidas
	call escribe_en_vram		;985b   ; escrito esas veces seguidas
	djnz rachas_repite		;985e
	pop bc			;9860
	jr rachas		;9861
elige_el_hoyo:		; Tabla normal de 0x9C33 o alternativa de 0xB1CB segun (0xE00F)
	ld a,(0e00fh)		;9863   ; elige la tabla de punteros de hoyo segun (0xE00F): normal o alternativa
	and a			;9866   ; en la vista normal manda (0xE454)
	jr z,hoyo_normal		;9867
	ld a,(0e45bh)		;9869
	ld hl,0b1cbh		;986c   ; dobla el indice de hoyo, lee el puntero y copia su cabecera a RAM
	jr lee_el_puntero_del_hoyo		;986f
hoyo_normal:		; Indice de (0xE454) sobre la tabla que guarda (0xE000)
	ld a,(0e454h)		;9871
	ld hl,(0e000h)		;9874
lee_el_puntero_del_hoyo:		; Dobla el indice, lee el puntero y copia la cabecera de tres bytes a 0xE451
	add a,a			;9877   ; dobla el indice de hoyo, suma a la tabla y lee el puntero final
	ld e,a			;9878
	ld d,000h		;9879
	add hl,de			;987b
	ld e,(hl)			;987c
	inc hl			;987d
	ld d,(hl)			;987e
	ex de,hl			;987f
	ld de,0e451h		;9880   ; copia la cabecera de 3 bytes del hoyo a RAM (0xE451)
	ld bc,00003h		;9883
	ldir		;9886
	ld de,0e900h		;9888   ; destino 0xE900 en modo normal, 0xEAE0 en el alternativo
	ld a,(0e00fh)		;988b
	and a			;988e
	jr z,guion_de_hoyo		;988f
	ld de,0eae0h		;9891   ; y el del green en 0xEAE0
guion_de_hoyo:		; El interprete del mapa: 0x21 cierra, 0x30-0x5F es racha de material, lo demas es celda literal
	ld a,(hl)			;9894   ; opcode 0x21: hoyo/bandera; menor que 0x30 o mayor que 0x5F: literal
	cp 021h		;9895   ; el 0x21 cierra el guion
	jr z,cierra_el_guion		;9897
	cp 030h		;9899
	jr c,guion_celda_literal		;989b   ; por debajo de 0x30, celda literal
	cp 060h		;989d
	jr nc,guion_celda_literal		;989f   ; y a partir de 0x60, tambien
	and 00fh		;98a1   ; 0x30-0x5F: racha con el color sacado de una paleta en 0xE44E
	ld b,a			;98a3
	inc b			;98a4
	ld a,(hl)			;98a5
	push hl			;98a6
	push de			;98a7
	and 0f0h		;98a8   ; y el nibble alto elige el material
	rrca			;98aa
	rrca			;98ab
	rrca			;98ac
	rrca			;98ad
	ld hl,0e44eh		;98ae   ; saca el color de la paleta usando el nibble alto como indice
	ld e,a			;98b1
	ld d,000h		;98b2
	add hl,de			;98b4
	pop de			;98b5
	ld a,(hl)			;98b6
guion_pinta_la_racha:		; Repite el material elegido las veces que diga el nibble bajo
	ld (de),a			;98b7   ; escribe el color de la paleta B veces seguidas
	inc de			;98b8   ; una celda por vuelta
	djnz guion_pinta_la_racha		;98b9
	pop hl			;98bb
	inc hl			;98bc   ; y a por el byte siguiente del guion
	jr guion_de_hoyo		;98bd
guion_celda_literal:		; Escribe la celda y mira si es la bandera (0xE9)
	ld (de),a			;98bf
	cp 0e9h		;98c0   ; el tile 0xE9 es el tee
	jr nz,guion_mira_el_tee_3		;98c2   ; y si no lo es, se mira si es un green
	ld (0e457h),de		;98c4   ; el byte 0xE9 escrito marca la posicion de la bandera en (0xE457)
guion_mira_el_tee_3:		; El tile 0xD9 marca el tee de un par 3
	cp 0d9h		;98c8
	jr nz,guion_mira_el_tee_4		;98ca   ; el 0xD9 es el green de un par 3
	ld a,003h		;98cc
	jr guion_apunta_el_tee		;98ce
guion_mira_el_tee_4:		; El 0xDD, el de un par 4
	cp 0ddh		;98d0
	jr nz,guion_mira_el_tee_5		;98d2   ; el 0xDD el de un par 4
	ld a,004h		;98d4
	jr guion_apunta_el_tee		;98d6
guion_mira_el_tee_5:		; Y el 0xE3, el de un par 5
	cp 0e3h		;98d8
	jr nz,guion_siguiente		;98da   ; y el 0xE3 el de un par 5
	ld a,005h		;98dc
guion_apunta_el_tee:		; Guarda el par en (0xE01C) y donde cae el tee en (0xE459)
	ld (0e01ch),a		;98de   ; los bytes 0xD9/0xDD/0xE3 marcan otra posicion y el tipo de hoyo
	ld (0e459h),de		;98e1   ; y donde cae ese green queda en (0xE459)
guion_siguiente:		; Avanza fuente y destino y vuelve al bucle
	inc hl			;98e5   ; una celda mas
	inc de			;98e6
	jr guion_de_hoyo		;98e7
cierra_el_guion:		; Con el 0x21, lee los tres digitos de la longitud y calcula las coordenadas de bandera y salida
	ld a,(0e00fh)		;98e9   ; con el opcode 0x21, calcula las coordenadas de bandera y salida
	and a			;98ec
	jp nz,vuelca_el_alternativo		;98ed   ; en la vista del green no hay nada que calcular: se vuelca y ya
	inc hl			;98f0
	ld bc,00003h		;98f1   ; los tres bytes que van detras del 0x21
	ld de,0e461h		;98f4   ; son la longitud del hoyo en metros, en ASCII
	ldir		;98f7
	ld hl,(0e457h)		;98f9   ; columna de la bandera, mas 7
	call posicion_dentro_del_campo		;98fc   ; fila y columna del tee dentro del campo
	add a,007h		;98ff   ; siete columnas a la derecha
	ld (0e455h),a		;9901
	ld a,c			;9904
	add a,002h		;9905   ; y dos filas mas abajo: ahi arranca la bola
	ld (0e456h),a		;9907
	ld hl,(0e459h)		;990a   ; fila de la bandera, guardada como columna+fila empaquetados
	call posicion_dentro_del_campo		;990d   ; fila y columna del green
	ld l,a			;9910
	ld h,c			;9911
	ld (0e45ch),hl		;9912   ; empaquetadas en (0xE45C) y (0xE45D)
	ld a,(0e454h)		;9915
	ld e,a			;9918
	ld d,000h		;9919
	ld hl,(0e002h)		;991b   ; indice de (0xE002) menos uno: el tipo de hoyo (par 3/4/5)
	add hl,de			;991e
	ld a,(hl)			;991f
	dec a			;9920   ; el tipo va de 1 a 3 y el indice de 0 a 2
	ld (0e45bh),a		;9921
	call tira_del_azar		;9924   ; arranca el dibujado del campo con esos datos ya preparados
	ld b,009h		;9927
	call reduce_al_rango		;9929   ; reducido a 0-8
	ld (0e45eh),a		;992c   ; ese es cual de las NUEVE posiciones de bandera del green toca hoy
	ld e,a			;992f   ; indice del tipo de hoyo (par) escalado para entrar en tabla_por_hoyo_99dd
	ld d,000h		;9930
	ld a,(0e01ch)		;9932
	sub 003h		;9935   ; el par menos tres
	ld c,a			;9937
	add a,a			;9938
	add a,a			;9939
	add a,a			;993a
	add a,c			;993b
	add a,a			;993c   ; por dieciocho: nueve columnas y nueve filas por par
	add a,e			;993d
	ld e,a			;993e
	ld hl,099efh		;993f   ; suma el offset de columna guardado a la fila base del hoyo, en (0xE060)
	add hl,de			;9942
	ld a,(0e45ch)		;9943
	add a,(hl)			;9946
	ld (0e060h),a		;9947
	ld a,(0e45dh)		;994a   ; y el de fila, en (0xE061)
	ld e,009h		;994d
	add hl,de			;994f
	add a,(hl)			;9950
	ld (0e061h),a		;9951
	ld a,(0e45bh)		;9954   ; dobla el indice de hoyo y lee un puntero en 0x9A5B (tabla sin clasificar)
	add a,a			;9957
	ld e,a			;9958   ; doblado: la tabla de 0x9A5B es de punteros
	ld d,000h		;9959
	ld hl,09a5bh		;995b
	add hl,de			;995e
	ld e,(hl)			;995f
	inc hl			;9960
	ld d,(hl)			;9961
	ld a,(0e45eh)		;9962   ; indexa dentro de ese bloque con el offset de salida guardado
	ld l,a			;9965
	ld h,000h		;9966
	add hl,de			;9968
	ld e,(hl)			;9969
	push hl			;996a
	pop ix		;996b
	ld a,(ix+009h)		;996d   ; noveno campo del registro: base para las coordenadas de dibujo
	ld b,a			;9970
	add a,a			;9971
	add a,a			;9972
	add a,a			;9973
	ld l,a			;9974
	ld h,000h		;9975
	add hl,hl			;9977
	add hl,hl			;9978
	ld d,000h		;9979
	add hl,de			;997b
	ld (0e45fh),hl		;997c   ; guarda la posicion base de dibujo en (0xE45F)
	ld a,e			;997f
	add a,a			;9980
	add a,a			;9981
	add a,a			;9982
	add a,003h		;9983   ; por ocho mas tres: la bandera se centra en su celda
	ld (0e05eh),a		;9985   ; columna de pantalla del hoyo, en (0xE05E)
	ld a,b			;9988
	add a,a			;9989
	add a,a			;998a
	add a,a			;998b
	add a,003h		;998c
	ld (0e05fh),a		;998e   ; fila de pantalla del hoyo, en (0xE05F)
	call tira_del_azar		;9991   ; primer byte aleatorio de 0x8806 para variar el terreno
	ld hl,0e046h		;9994
	ld (hl),a			;9997   ; un byte del azar entero: rumbo y metros del desnivel del hoyo
	ld a,(0e005h)		;9998
	and a			;999b
	jr nz,sortea_el_viento_del_hoyo		;999c   ; en EXPERT y PRO se queda tal cual
	res 6,(hl)		;999e   ; y en AVERAGE se le quita el bit 6: hasta 7 metros en vez de 15
sortea_el_viento_del_hoyo:		; Un segundo byte del azar, con los cinco bits altos, para el rumbo de (0xE036)
	call tira_del_azar		;99a0   ; segundo byte aleatorio, con los 5 bits altos, para (0xE036)
	and 0e0h		;99a3   ; los tres bits altos: el rumbo del viento
	ld (0e036h),a		;99a5
	ld a,(0e005h)		;99a8
	inc a			;99ab   ; el nivel mas uno
	ld b,a			;99ac
	add a,a			;99ad
	add a,b			;99ae   ; por tres: 3 en AVERAGE, 6 en EXPERT y 9 en PRO
	ld b,a			;99af
	push bc			;99b0
	call tira_del_azar		;99b1   ; tercer byte aleatorio para la duracion de la racha de viento (0xE035)
	pop bc			;99b4
	call reduce_al_rango		;99b5   ; el azar reducido a ese margen
	add a,004h		;99b8   ; mas cuatro, que es el minimo
	ld (0e035h),a		;99ba   ; y esa es la fuerza del viento, que el marcador ensena menos tres
	ret			;99bd
posicion_dentro_del_campo:		; Resta el origen de la rejilla para quedarse con el desplazamiento
	ld de,0e900h		;99be
	and a			;99c1
	sbc hl,de		;99c2   ; el desplazamiento dentro del buffer
	ld de,00014h		;99c4   ; veinte celdas por fila
	ld c,0ffh		;99c7
fila_y_columna:		; Cuenta cuantas franjas de veinte caben: la fila, y lo que sobra, la columna
	and a			;99c9   ; cuenta cuantas franjas de DE caben en HL: indice dentro de la fila del hoyo
	sbc hl,de		;99ca
	inc c			;99cc   ; cuantas filas caben: esa es la fila
	jr nc,fila_y_columna		;99cd
	ld a,c			;99cf
	add a,a			;99d0   ; por ocho: la fila en pixeles
	add a,a			;99d1
	add a,a			;99d2
	ld c,a			;99d3
	ld a,l			;99d4
	add a,014h		;99d5   ; con el indice, calcula la columna de pantalla (x8 mas 0x58)
	add a,a			;99d7
	add a,a			;99d8
	add a,a			;99d9
	add a,058h		;99da   ; por ocho y mas 0x58, la columna en pixeles
	ret			;99dc

; ----------------------------------------------------------------------
; DATOS tabla_por_hoyo_99dd: Los primeros 18 bytes son el tipo de escala de
;   cada hoyo, 1 a 3, que 0x991B lee via (0xE002) y deja en (0xE45B) menos
;   uno. Detras, desde 0x99EF, LAS NUEVE POSICIONES DE BANDERA: tres bloques
;   de 18 bytes, uno por par, con nueve offsets de columna y nueve de fila que
;   forman una rejilla de 3x3 dentro del green (par 3: columnas 5/11/17 y
;   filas 3/7/11). Y en 0x9A25, 0x9A37 y 0x9A49, los mismos nueve sitios para
;   la vista del green, apuntados por los tres punteros de 0x9A5B
;   0x99dd..0x9a61  (132 bytes)
DATA_tabla_por_hoyo_99dd:
	defb 001h,003h,002h,003h,001h,002h,003h,002h,001h,003h,001h,002h,001h,003h,002h,001h,003h,001h	; 99dd  ..................
	defb 005h,00bh,011h,005h,00bh,011h,005h,00bh,011h,003h,003h,003h,007h,007h,007h,00bh,00bh,00bh	; 99ef  ..................
	defb 006h,00bh,010h,006h,00bh,010h,006h,00bh,010h,004h,004h,004h,007h,007h,007h,00ah,00ah,00ah	; 9a01  ..................
	defb 006h,00bh,010h,006h,00bh,010h,006h,00bh,010h,004h,004h,004h,007h,007h,007h,00ah,00ah,00ah	; 9a13  ..................
	defb 010h,014h,018h,010h,014h,018h,010h,014h,018h,008h,008h,008h,00bh,00bh,00bh,00eh,00eh,00eh	; 9a25  ..................
	defb 010h,014h,018h,010h,014h,018h,010h,014h,018h,007h,007h,007h,00bh,00bh,00bh,00fh,00fh,00fh	; 9a37  ..................
	defb 011h,014h,017h,011h,014h,017h,011h,014h,017h,007h,007h,007h,00bh,00bh,00bh,00fh,00fh,00fh	; 9a49  ..................
	defb 025h,09ah,037h,09ah,049h,09ah	; 9a5b

; ======================================================================
; CODIGO 0x9a61..0x9b6e  (269 bytes)
; ======================================================================


vuelca_el_alternativo:		; El buffer del modo alternativo esta en 0xEAE0
	ld de,0eae0h		;9a61
	jr vuelca_desde_180b		;9a64
vuelca_el_campo:		; Manda las 480 celdas a la tabla de nombres
	ld de,0e900h		;9a66
vuelca_desde_180b:		; Veinticuatro filas empezando en la columna once
	ld hl,0180bh		;9a69
	ld c,018h		;9a6c   ; veinticuatro filas
vuelca_una_fila_del_campo:		; Veinte celdas por fila
	ld b,014h		;9a6e
vuelca_celda:		; Escribe la celda y salta doce al acabar la fila
	ld a,(de)			;9a70
	call 0004dh		;9a71   ; BIOS WRTVRM - Writes data in VRAM | celda a celda por la BIOS
	inc de			;9a74
	inc hl			;9a75
	djnz vuelca_celda		;9a76
	push de			;9a78
	ld de,0000ch		;9a79   ; doce de salto: el panel ocupa las diez primeras columnas
	add hl,de			;9a7c
	pop de			;9a7d
	dec c			;9a7e
	jr nz,vuelca_una_fila_del_campo		;9a7f
	ld a,(0e00fh)		;9a81
	and a			;9a84
	ret z			;9a85   ; en la vista normal ya esta
	ld hl,(0e45fh)		;9a86   ; y en la del green se marca ademas la posicion de la bandera
	ld de,01800h		;9a89
	add hl,de			;9a8c
	ld a,0d6h		;9a8d   ; con el tile 0xD6
	jp 0004dh		;9a8f   ; BIOS WRTVRM - Writes data in VRAM
pinta_el_icono_del_hoyo:		; Dibuja el marcador de hoyo y par, y descompone su patron y su color
	ld hl,01b1ch		;9a92   ; dibuja el marcador de hoyo/par en VRAM 0x1B1C y decomprime patron+color del icono
	ld a,0d1h		;9a95   ; esconde el sprite del cursor de CURVE
	call escribe_en_vram		;9a97
	inc hl			;9a9a
	inc hl			;9a9b
	inc hl			;9a9c
	call 0004dh		;9a9d   ; BIOS WRTVRM - Writes data in VRAM
	ld a,094h		;9aa0   ; el color 0x94 para las siete filas del medidor
	call pinta_la_columna_de_color		;9aa2
	ld de,0bb6fh		;9aa5   ; los patrones del icono del hoyo, a VRAM 0x1168
	ld hl,01168h		;9aa8
	ld bc,01300h		;9aab
	call rachas		;9aae
	ld de,0bca9h		;9ab1   ; y su color, a 0x3168
	ld hl,03168h		;9ab4
	ld bc,03300h		;9ab7
	jp parejas		;9aba
recarga_el_tercer_tercio:		; Devuelve el tercer tercio a las tablas largas y cambia el color del borde
	ld a,020h		;9abd   ; variante alternativa de 0x9505: registro de borde y dos tercios mas
	call pinta_la_columna_de_color		;9abf
	ld hl,01000h		;9ac2   ; tercer tercio de patrones
	call descomprime_patrones		;9ac5
	ld hl,03000h		;9ac8   ; y su color
	jp descomprime_color		;9acb
pinta_la_columna_de_color:		; Siete filas separadas 32 celdas, con el color que traiga A
	ld c,a			;9ace
	ld hl,01a21h		;9acf   ; desde la fila 13, columna 1
	ld de,00020h		;9ad2   ; 32 de salto: una fila entera
	ld b,007h		;9ad5   ; siete filas
columna_de_color_paso:		; Cada una de esas siete escrituras
	push bc			;9ad7
	push hl			;9ad8
	ld a,c			;9ad9
	ld bc,00009h		;9ada   ; nueve celdas de ancho
	call 00056h		;9add   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;9ae0
	add hl,de			;9ae1
	pop bc			;9ae2
	djnz columna_de_color_paso		;9ae3
	ret			;9ae5
prepara_el_putt:		; Monta la pantalla del green y clasifica donde esta la bola
	call pinta_el_icono_del_hoyo		;9ae6   ; monta la pantalla del green
	call clasifica_la_caida		;9ae9   ; y mira donde ha quedado la bola
	ld a,(0e00fh)		;9aec
	and a			;9aef
	jr nz,elige_el_sonido_del_lie		;9af0   ; en la vista del green no se dibuja el aviso
	ld a,(0e059h)		;9af2   ; ni con la bola en el bunker
	and a			;9af5
	jr nz,elige_el_sonido_del_lie		;9af6
	ld hl,01a83h		;9af8   ; tres celdas en columna, desde 0x1A83
	ld de,00020h		;9afb
	ld a,05dh		;9afe   ; con los tiles 0x5D, 0x5E y 0x5F
	call 0004dh		;9b00   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;9b03
	inc a			;9b04
	call 0004dh		;9b05   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;9b08
	inc a			;9b09
	call 0004dh		;9b0a   ; BIOS WRTVRM - Writes data in VRAM
elige_el_sonido_del_lie:		; La pista depende de si la bola cayo en arena
	ld c,078h		;9b0d
	ld a,(0e05ah)		;9b0f   ; con la bola en el rough
	and a			;9b12
	jr z,elige_el_sonido_del_agua		;9b13
	ld c,079h		;9b15   ; el fondo del medidor cambia de color
elige_el_sonido_del_agua:		; Y de si cayo en agua
	ld a,(0e059h)		;9b17
	and a			;9b1a   ; y con la bola en el agua
	jr z,elige_el_guion_del_medidor		;9b1b
	ld c,0b5h		;9b1d
elige_el_guion_del_medidor:		; Cuatro puntos de entrada al guion segun el palo y el modo
	ld a,(0e00fh)		;9b1f   ; elige el guion del medidor de golpe segun palo y potencia
	and a			;9b22
	jr z,pinta_el_fondo_del_medidor		;9b23
	ld c,0d8h		;9b25   ; en la vista del green, otro color mas
pinta_el_fondo_del_medidor:		; Rellena de color las nueve celdas del medidor y entra por donde toque
	ld a,c			;9b27   ; rellena de color el fondo del medidor y elige el punto de entrada del guion
	ld hl,01ae1h		;9b28   ; el fondo del medidor, nueve celdas desde 0x1AE1
	ld bc,00009h		;9b2b
	call 00056h		;9b2e   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09b9dh		;9b31   ; palo 13+, 11-12 o segun la potencia (0xE03E): cuatro arranques posibles
	ld a,(0e042h)		;9b34
	cp 00dh		;9b37   ; con el putter, el guion mas corto
	jr nc,guion_del_medidor		;9b39
	ld hl,09b92h		;9b3b
	cp 00bh		;9b3e   ; con PW o SW, el siguiente
	jr nc,guion_del_medidor		;9b40
	ld a,(0e03eh)		;9b42
	cp 088h		;9b45   ; y con los demas, segun la potencia acumulada
	jr c,guion_del_medidor		;9b47
	ld hl,09b81h		;9b49
	cp 0e8h		;9b4c   ; por encima de 0xE8, el guion mas largo: el swing completo
	jr c,guion_del_medidor		;9b4e
	ld hl,09b6eh		;9b50
guion_del_medidor:		; Interprete de registros de dos bytes, orden y parametro, hasta el 0xFF; la orden 3 es el clic del golpe
	push hl			;9b53   ; interprete de 2 bytes (opcode,parametro): opcode 3 = clic del golpe
	ld a,(hl)			;9b54   ; el opcode dibuja el fotograma del golfista
	call busca_el_icono		;9b55
	pop hl			;9b58
	push hl			;9b59
	ld a,(hl)			;9b5a
	cp 003h		;9b5b   ; el opcode 3 es el momento del impacto
	ld a,005h		;9b5d
	call z,suena_la_pista		;9b5f   ; si el opcode es 3, suena el clic de la pista de PSG 5
	pop hl			;9b62
	inc hl			;9b63
	ld b,(hl)			;9b64   ; el parametro son los cuadros que dura ese fotograma
	inc hl			;9b65
	call espera_b_cuadros		;9b66
	ld a,(hl)			;9b69
	inc a			;9b6a   ; el 0xFF cierra el guion
	jr nz,guion_del_medidor		;9b6b
	ret			;9b6d

; ----------------------------------------------------------------------
; DATOS guion_medidor: Guion de animacion del medidor POWER/CURVE/CLUB:
;   registros de 2 bytes (opcode,parametro) hasta 0xFF; el opcode indexa
;   tabla_iconos_golpe y si vale 3 suena la pista de PSG 5. Cuatro puntos de
;   entrada segun (0xE042) y (0xE03E), elegidos en 0x9B1F
;   0x9b6e..0x9ba2  (52 bytes)
DATA_guion_medidor:
	defb 002h,008h,001h,00ch,000h,011h,001h,005h,002h,002h,003h,002h,004h,003h,005h,005h	; 9b6e  ................
	defb 006h,001h,0ffh,002h,008h,001h,00ch,000h,011h,001h,006h,002h,003h,003h,003h,004h	; 9b7e  ................
	defb 005h,005h,001h,0ffh,002h,008h,001h,00fh,002h,004h,003h,005h,004h,001h,0ffh,002h	; 9b8e  ................
	defb 018h,003h,001h,0ffh	; 9b9e

; ======================================================================
; CODIGO 0x9ba2..0x9bcf  (45 bytes)
; ======================================================================


busca_el_icono:		; Doble indirecto: el offset del indice mas el propio indice dan el puntero final
	ld hl,09bcfh		;9ba2   ; doble indirecto: offset por indice + el propio indice = puntero final
	ld e,a			;9ba5
	ld d,000h		;9ba6
	add hl,de			;9ba8   ; el offset del indice
	ld e,(hl)			;9ba9
	add hl,de			;9baa   ; sumado a su propia direccion: el doble indirecto
	ex de,hl			;9bab
	ld hl,01a45h		;9bac   ; el icono se dibuja desde VRAM 0x1A45
	ld b,005h		;9baf   ; cinco filas
icono_cuatro_filas:		; Cada fragmento del medidor son cuatro filas
	ld c,004h		;9bb1   ; de cuatro celdas
	ld a,(de)			;9bb3   ; y un byte de mapa por fila
	inc de			;9bb4
icono_lee_un_bit:		; Un bit del mapa dice si la celda lleva dibujo o el relleno 0x94
	rra			;9bb5   ; cada bit dice si la celda lleva dibujo
	push af			;9bb6
	jr nc,icono_lee_la_celda		;9bb7
	ld a,094h		;9bb9   ; y si no, el relleno 0x94
	jr icono_siguiente_fila		;9bbb
icono_lee_la_celda:		; Y si lo lleva, de donde sale
	ld a,(de)			;9bbd
	inc de			;9bbe
icono_siguiente_fila:		; Escribe la celda y baja 0x1C para caer en la fila de abajo
	call escribe_en_vram		;9bbf   ; tras dibujar el fragmento, avanza a la siguiente fila del icono (+0x1C)
	pop af			;9bc2
	dec c			;9bc3
	jr nz,icono_lee_un_bit		;9bc4
	push de			;9bc6
	ld de,0001ch		;9bc7   ; 0x1C de salto: la fila siguiente del icono
	add hl,de			;9bca
	pop de			;9bcb
	djnz icono_cuatro_filas		;9bcc
	ret			;9bce

; ----------------------------------------------------------------------
; DATOS tabla_iconos_golpe: Tabla de offsets (doble indirecto) mas los
;   fragmentos graficos pequenos del medidor POWER/CURVE/CLUB; usada por
;   0x9BA2 desde el guion de DATA_9B6E. Los primeros 7 bytes (07 13 1F 28 32
;   40 4E) son los offsets de los indices 0-6 que usa ese guion; el resto son
;   mas offsets/fragmentos sin desglosar bloque a bloque
;   0x9bcf..0x9c33  (100 bytes)
DATA_tabla_iconos_golpe:
	defb 007h,013h,01fh,028h,032h,040h,04eh,009h,02dh,02eh,00ch,02fh,030h,00ch,031h,032h	; 9bcf  ...(2@N.-../0.12
	defb 00dh,033h,00dh,034h,00eh,035h,00ch,036h,030h,00ch,037h,038h,00dh,039h,009h,03ah	; 9bdf  .3.4.5.60.78.9.:
	defb 049h,00fh,00dh,03bh,00dh,05ah,00dh,05bh,00ch,05ch,03ah,00fh,00dh,03bh,00dh,03ch	; 9bef  I..;.Z.[.\:..;.<
	defb 009h,03dh,03eh,009h,03ah,03fh,007h,040h,001h,03bh,042h,043h,009h,044h,045h,009h	; 9bff  .=>.:?.@.;BC.DE.
	defb 046h,047h,009h,048h,049h,008h,04ah,04bh,04ch,009h,04dh,04eh,00dh,04fh,009h,057h	; 9c0f  FG.HI.JKL.MN.O.W
	defb 058h,009h,059h,049h,00fh,008h,050h,051h,052h,008h,053h,054h,055h,008h,056h,057h	; 9c1f  X.YI..PQR.STU.VW
	defb 058h,009h,059h,049h	; 9c2f

; ----------------------------------------------------------------------
; DATOS tabla_hoyos: 18 punteros de 16 bits, uno por hoyo, indexados por
;   (0xE454) via (0xE000)
;   0x9c33..0x9c57  (36 bytes)
DATA_tabla_hoyos:
	defw 0ab84h,09c57h,09ed7h,0a988h,0a74ch,0a616h	; 9c33
	defw 0af2fh,0a013h,0b077h,0a3c0h,0a86fh,0a4c4h	; 9c3f
	defw 0a288h,0a165h,0adech,0aaa5h,09d6eh,0ac8fh	; 9c4b

; ----------------------------------------------------------------------
; DATOS hoyo_01: Guion del hoyo 2 del campo (par 3, 168 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0x9c57..0x9d6e  (279 bytes)
DATA_hoyo_01:
	defb 094h,079h,095h,03fh,033h,035h,051h,032h,0b1h,0b1h,0b1h,033h,050h,030h,030h,050h	; 9c57  .y.?35Q2...3P00P
	defb 030h,00eh,035h,09bh,040h,06ch,06eh,0a6h,0aah,033h,032h,00fh,034h,09bh,040h,068h	; 9c67  0.5.@ln..32.4.@h
	defb 06dh,06fh,041h,0a6h,0aah,031h,030h,00eh,031h,051h,096h,030h,09bh,06ch,040h,069h	; 9c77  moA..10.1Q.0.l@i
	defb 066h,068h,040h,06ch,06eh,040h,09ah,030h,030h,00fh,034h,0a3h,06ch,06dh,06eh,040h	; 9c87  fh@ln@.00.4.lmn@
	defb 067h,069h,040h,06dh,06fh,041h,09ah,036h,09fh,06fh,040h,06fh,040h,0c2h,0c3h,040h	; 9c97  gi@moA.6.o@o@..@
	defb 098h,0b0h,099h,041h,032h,00eh,031h,0a3h,068h,042h,0d9h,0d8h,0dah,09ch,032h,09dh	; 9ca7  ...A2.1.hB....2.
	defb 040h,031h,050h,00fh,031h,09fh,069h,098h,0b0h,099h,0dbh,0d8h,0dch,0a0h,031h,050h	; 9cb7  @1P.1.i.......1P
	defb 0afh,040h,034h,09bh,040h,098h,032h,0a9h,0ach,0a8h,033h,0afh,040h,033h,09bh,040h	; 9cc7  .@4.@.2...3.@3.@
	defb 098h,030h,050h,038h,09fh,040h,031h,0abh,0a7h,040h,09ch,03ah,0b3h,06ah,040h,030h	; 9cd7  .0P8.@1..@.:.j@0
	defb 09bh,06ch,06eh,040h,0a0h,038h,050h,030h,0a3h,06bh,040h,09bh,040h,06dh,06fh,098h	; 9ce7  .ln@.8P0.k@.@mo.
	defb 035h,051h,033h,09fh,066h,040h,040h,06ch,040h,09ch,031h,050h,038h,09bh,068h,067h	; 9cf7  5Q3.f@@l@.1P8.hg
	defb 040h,040h,06dh,040h,0a0h,034h,0b1h,0b1h,033h,09bh,040h,069h,068h,040h,040h,066h	; 9d07  @@m@.4..3.@ih@@f
	defb 09ch,033h,0abh,0a7h,041h,0a6h,0aah,0b1h,09bh,068h,040h,066h,06bh,040h,040h,067h	; 9d17  .3..A....h@fk@@g
	defb 0a0h,050h,031h,09bh,040h,0eeh,0e9h,0eah,0f2h,042h,069h,066h,069h,041h,041h,0b2h	; 9d27  .P1.@....BifiAA.
	defb 031h,0b3h,041h,0efh,0ebh,0ebh,0f3h,042h,066h,067h,042h,041h,0b2h,032h,0a9h,0a5h	; 9d37  1.A....BfgBA.2..
	defb 046h,069h,043h,041h,0a2h,034h,0b0h,0b0h,0a9h,0ach,0a5h,043h,066h,041h,041h,09eh	; 9d47  FiCA.4.....CfAA.
	defb 039h,099h,042h,067h,041h,042h,0a2h,035h,050h,032h,099h,044h,042h,0aeh,031h,051h	; 9d57  9.BgAB.5P2.DB.1Q
	defb 035h,0b3h,044h,021h,031h,036h,038h	; 9d67

; ----------------------------------------------------------------------
; DATOS hoyo_16: Guion del hoyo 17 del campo (par 5, 503 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0x9d6e..0x9ed7  (361 bytes)
DATA_hoyo_16:
	defb 079h,0b5h,078h,034h,066h,06ah,068h,030h,06ah,033h,066h,068h,030h,06ah,031h,033h	; 9d6e  y.x4fjh0j3fh0j13
	defb 068h,067h,069h,067h,030h,06bh,030h,0c2h,0c3h,068h,067h,06bh,030h,06bh,031h,032h	; 9d7e  hgig0k0..hgk0k12
	defb 066h,06bh,086h,08ah,050h,062h,052h,08bh,06bh,030h,0e3h,0e4h,0e5h,068h,030h,031h	; 9d8e  fk..PbR.k0...h01
	defb 068h,067h,07ah,052h,063h,052h,08dh,0b7h,0b8h,0e6h,0e7h,0e8h,067h,030h,031h,067h	; 9d9e  hgzRcR......g01g
	defb 07ah,054h,08dh,08fh,089h,0b7h,041h,0b8h,033h,031h,068h,090h,053h,07dh,0b7h,0bdh	; 9dae  zT....A.31h.S}..
	defb 0bdh,040h,074h,041h,0bdh,0bdh,0b8h,030h,0b8h,030h,069h,07ch,052h,07dh,0b7h,043h	; 9dbe  .@tA...0.0i|R}.C
	defb 075h,041h,0b4h,072h,040h,0bdh,040h,0bdh,0b8h,030h,088h,08fh,089h,0b7h,076h,044h	; 9dce  uA.r@.@..0....vD
	defb 0beh,0beh,043h,042h,0bdh,0bdh,0bdh,0bfh,040h,077h,040h,070h,041h,0bah,030h,068h	; 9dde  ..CB....@w@pA.0h
	defb 0b9h,0b4h,041h,042h,072h,042h,0beh,0beh,040h,071h,040h,0bah,08ah,050h,063h,07bh	; 9dee  ..ABrB..@q@..Pc{
	defb 0b9h,041h,042h,0beh,0beh,0beh,0bah,031h,0b9h,040h,0bch,030h,092h,052h,030h,0bbh	; 9dfe  .AB....1.@.0.R0.
	defb 040h,041h,0bah,086h,08eh,08eh,08ah,050h,060h,07bh,0bbh,040h,0b8h,088h,08fh,08fh	; 9e0e  @A.....P`{.@....
	defb 089h,0b7h,041h,040h,0bah,07ah,051h,062h,051h,061h,093h,0bbh,041h,0bdh,0bfh,0bdh	; 9e1e  ..A@.zQbQa..A...
	defb 0bdh,040h,076h,040h,0bch,030h,08ch,051h,063h,052h,085h,0bbh,042h,070h,042h,077h	; 9e2e  .@v@.0.QcR..BpBw
	defb 040h,040h,0b8h,030h,08ch,053h,07dh,0b7h,040h,072h,041h,071h,042h,0beh,0bah,041h	; 9e3e  @@.0.S}.@rAqB..A
	defb 0b8h,030h,088h,08fh,08fh,089h,0b7h,044h,0beh,0beh,0beh,0bah,031h,041h,0b4h,0bdh	; 9e4e  .0.....D....1A..
	defb 0bfh,0bdh,0bdh,0bfh,042h,0beh,0beh,0bah,035h,0b9h,046h,0beh,0beh,0bah,032h,06ch	; 9e5e  ....B...5.F...2l
	defb 030h,06eh,032h,030h,0b9h,0beh,0beh,0beh,0beh,0beh,0bah,032h,06ch,06eh,030h,06dh	; 9e6e  0n20.......2ln0m
	defb 030h,06fh,032h,037h,06ch,06eh,030h,06dh,06fh,033h,0a4h,0a8h,0b0h,031h,0ech,0e9h	; 9e7e  0o27ln0mo3...1..
	defb 0eah,0f2h,031h,06dh,06fh,033h,0a4h,0a8h,0b0h,094h,094h,094h,0a5h,030h,0edh,0ebh	; 9e8e  ..1mo3.......0..
	defb 0ebh,0f3h,033h,0a4h,0a8h,0b0h,0b0h,094h,094h,094h,095h,095h,094h,094h,0a9h,0ach	; 9e9e  ..3.............
	defb 0ach,0ach,0ach,0ach,0ach,0a8h,0b0h,094h,094h,095h,094h,096h,094h,095h,094h,094h	; 9eae  ................
	defb 094h,094h,094h,094h,094h,094h,094h,094h,094h,094h,094h,095h,094h,094h,094h,094h	; 9ebe  ................
	defb 094h,094h,094h,094h,095h,021h,035h,030h,033h	; 9ece  .....!503

; ----------------------------------------------------------------------
; DATOS hoyo_02: Guion del hoyo 3 del campo (par 4, 403 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0x9ed7..0xa013  (316 bytes)
DATA_hoyo_02:
	defb 079h,094h,078h,034h,0b2h,095h,09fh,031h,068h,031h,068h,035h,032h,0a4h,0a8h,040h	; 9ed7  y.x4...1h1h52..@
	defb 09bh,030h,066h,06ah,069h,066h,068h,069h,031h,0c0h,0d1h,031h,030h,0a4h,0a8h,041h	; 9ee7  .0fjifhi1..10..A
	defb 09bh,030h,068h,06bh,067h,030h,067h,06bh,030h,0ddh,0deh,0dfh,0b6h,066h,030h,098h	; 9ef7  .0hkg0gk0....f0.
	defb 041h,0abh,0a7h,068h,066h,069h,086h,08eh,08eh,08eh,087h,0c8h,0e0h,0e1h,0e2h,068h	; 9f07  A..hfi.........h
	defb 067h,030h,040h,0abh,0a7h,030h,06ah,069h,067h,07ah,053h,093h,0ceh,0cfh,030h,068h	; 9f17  g0@..0jigzS...0h
	defb 069h,06ah,030h,09bh,031h,066h,06bh,030h,07ah,051h,062h,051h,07dh,068h,06ah,030h	; 9f27  ij0.1fk0zQbQ}hj0
	defb 069h,030h,06bh,030h,031h,068h,069h,030h,07eh,052h,063h,08dh,089h,066h,069h,06bh	; 9f37  i0k01hi0~Rc..fik
	defb 066h,030h,0a4h,0a8h,0b0h,031h,069h,068h,030h,082h,052h,07dh,066h,068h,067h,068h	; 9f47  f0...1ih0.R}fhgh
	defb 030h,069h,098h,042h,031h,068h,06bh,07eh,052h,07dh,030h,067h,069h,030h,06bh,098h	; 9f57  0i.B1hk~R}0gi0k.
	defb 0b0h,040h,095h,041h,030h,06ah,06bh,030h,082h,060h,050h,093h,0c7h,066h,030h,06ah	; 9f67  .@.A0jk0.`P..f0j
	defb 098h,0b0h,045h,030h,06bh,066h,030h,092h,061h,050h,093h,0cbh,067h,068h,06bh,0b2h	; 9f77  ..E0kf0.aP..ghk.
	defb 041h,095h,041h,095h,040h,030h,068h,067h,030h,092h,051h,093h,068h,030h,067h,030h	; 9f87  A.A.@0hg0.Q.h0g0
	defb 09ah,046h,030h,069h,066h,030h,092h,051h,093h,067h,068h,030h,068h,066h,09ah,045h	; 9f97  .F0if0.Q.gh0hf.E
	defb 031h,069h,030h,092h,051h,093h,030h,069h,030h,06bh,067h,068h,0a6h,0aah,0b1h,0b1h	; 9fa7  1i0.Q.0i0kgh....
	defb 041h,032h,066h,07ch,051h,07dh,031h,068h,030h,066h,069h,033h,09ah,040h,032h,067h	; 9fb7  A2f|Q}1h0fi3.@2g
	defb 035h,067h,030h,067h,035h,0b2h,03eh,066h,031h,09ch,040h,03dh,068h,067h,031h,0a0h	; 9fc7  5g0g5.>f1.@=hg1.
	defb 040h,033h,0ech,0e9h,0eah,0f2h,035h,069h,031h,098h,041h,033h,0edh,0ebh,0ebh,0f3h	; 9fd7  @3....5i1.A3....
	defb 036h,0a4h,0a8h,040h,095h,040h,099h,038h,098h,0b0h,0b0h,0b0h,0b0h,044h,040h,099h	; 9fe7  6..@.@.8.....D@.
	defb 035h,0a4h,0a8h,045h,00eh,042h,095h,040h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,045h,095h	; 9ff7  5..E.B.@......E.
	defb 040h,00fh,095h,041h,04ah,095h,095h,046h,021h,034h,030h,033h	; a007  @..AJ..F!403

; ----------------------------------------------------------------------
; DATOS hoyo_07: Guion del hoyo 8 del campo (par 5, 515 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa013..0xa165  (338 bytes)
DATA_hoyo_07:
	defb 079h,094h,078h,030h,06ah,034h,066h,030h,06ah,030h,068h,030h,068h,030h,068h,033h	; a013  y.x0j4f0j0h0h0h3
	defb 030h,06bh,068h,030h,0c2h,0c3h,030h,069h,068h,06bh,030h,069h,068h,069h,066h,067h	; a023  0kh0..0ihk0ihifg
	defb 068h,032h,030h,066h,069h,0e3h,0e4h,0e5h,031h,069h,0d0h,0c3h,030h,06bh,030h,067h	; a033  h20fi...1i..0k0g
	defb 030h,067h,066h,031h,030h,067h,068h,0e6h,0e7h,0e8h,098h,0b0h,09dh,0b6h,08ah,052h	; a043  0gf10gh........R
	defb 08bh,087h,030h,069h,031h,0a9h,0a5h,069h,0c0h,0c1h,09ch,040h,095h,0a1h,030h,08ch	; a053  ..0i1..i...@..0.
	defb 050h,064h,052h,07bh,030h,068h,030h,095h,040h,0a9h,0ach,0a5h,09eh,042h,0a9h,0a5h	; a063  PdR{0h0.@....B..
	defb 07ch,065h,053h,07fh,069h,06ah,040h,00eh,041h,0b3h,030h,0b2h,043h,099h,07ch,053h	; a073  |eS.ij@.A.0.C.|S
	defb 083h,06ah,06bh,040h,00fh,041h,09bh,098h,040h,095h,095h,040h,095h,040h,09dh,07ch	; a083  .jk@.A..@..@.@.|
	defb 051h,062h,093h,06bh,068h,041h,095h,040h,099h,09ah,045h,0a1h,030h,092h,050h,063h	; a093  Qb.khA.@..E.0.Pc
	defb 093h,066h,069h,042h,0abh,0a7h,066h,09ah,041h,095h,040h,095h,0a3h,066h,092h,051h	; a0a3  .fiB..f.A.@..f.Q
	defb 093h,067h,030h,095h,040h,0b3h,030h,068h,067h,030h,0b2h,043h,0a1h,067h,092h,051h	; a0b3  .g0.@.0hg0.C.g.Q
	defb 093h,031h,041h,0b3h,030h,069h,030h,098h,095h,095h,042h,0b3h,030h,092h,051h,085h	; a0c3  .1A.0i0...B.0.Q.
	defb 0c7h,030h,042h,099h,030h,098h,095h,042h,095h,040h,0a3h,07eh,052h,091h,0cbh,030h	; a0d3  .0B.0..B.@.~R..0
	defb 043h,099h,09ah,045h,09fh,082h,052h,081h,066h,030h,040h,095h,095h,040h,09bh,098h	; a0e3  C..E..R.f0@..@..
	defb 095h,043h,09bh,07ah,060h,051h,085h,068h,067h,030h,043h,099h,0a2h,042h,0abh,0a7h	; a0f3  .C.z`Q.hg0C..B..
	defb 07eh,050h,061h,051h,081h,069h,068h,030h,095h,042h,09bh,09eh,0b1h,0b1h,09bh,030h	; a103  ~PaQ.ih0.B.....0
	defb 066h,090h,052h,07dh,066h,066h,069h,030h,042h,09bh,06ah,033h,068h,067h,07ch,051h	; a113  f.R}ffi0B.j3hg|Q
	defb 07dh,066h,069h,067h,031h,040h,0b1h,09bh,030h,067h,031h,06ah,030h,069h,032h,066h	; a123  }fig1@..0g1j0i2f
	defb 068h,067h,06ah,032h,09bh,030h,066h,033h,06bh,034h,067h,069h,066h,06bh,032h,031h	; a133  hgj2.0f3k4gifk21
	defb 067h,03ah,066h,069h,033h,035h,00dh,030h,0eeh,0e9h,0eah,0f6h,031h,067h,032h,068h	; a143  g:fi35.0....1g2h
	defb 030h,037h,0efh,0ebh,0ebh,0f7h,035h,069h,030h,03fh,0a4h,0a8h,0b0h,0a9h,021h,035h	; a153  07....5i0?....!5
	defb 031h,035h	; a163

; ----------------------------------------------------------------------
; DATOS hoyo_13: Guion del hoyo 14 del campo (par 4, 361 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa165..0xa288  (291 bytes)
DATA_hoyo_13:
	defb 079h,000h,078h,033h,068h,031h,0a4h,0a8h,094h,0abh,0a7h,032h,068h,033h,030h,06ah	; a165  y.x3h1.....2h30j
	defb 031h,069h,0a4h,0a8h,094h,0abh,0a7h,066h,031h,0c2h,0d1h,069h,033h,030h,06bh,030h	; a175  1i.....f1..i30k0
	defb 0a4h,0a8h,094h,0abh,0a7h,066h,068h,067h,0ddh,0deh,0dfh,0cbh,066h,033h,031h,098h	; a185  .....fhg....f31.
	defb 094h,0abh,0a7h,030h,068h,067h,069h,030h,0e0h,0e1h,0e2h,066h,067h,033h,030h,098h	; a195  ...0hgi0...fg30.
	defb 095h,09bh,031h,066h,06bh,07ah,050h,07fh,068h,0c0h,0c1h,067h,034h,098h,095h,09bh	; a1a5  ..1fkzP.h..g4...
	defb 032h,067h,07ah,051h,081h,06bh,031h,004h,007h,007h,007h,003h,030h,094h,09bh,032h	; a1b5  2gzQ.k1.....0..2
	defb 066h,030h,092h,050h,07dh,004h,007h,007h,007h,044h,007h,0a3h,033h,067h,068h,092h	; a1c5  f0.P}....D..3gh.
	defb 093h,004h,049h,09fh,032h,066h,030h,069h,092h,093h,006h,049h,033h,067h,066h,030h	; a1d5  ..I.2f0i...I3gf0
	defb 092h,050h,002h,044h,008h,008h,042h,034h,067h,0c6h,092h,050h,07bh,00ch,00ah,008h	; a1e5  .P.D..B4g..P{...
	defb 008h,001h,066h,030h,002h,041h,032h,06ah,030h,068h,0cah,092h,051h,08bh,08eh,08eh	; a1f5  ..f0.A2j0h..Q...
	defb 08eh,087h,067h,068h,030h,006h,040h,032h,06bh,066h,069h,030h,092h,052h,060h,052h	; a205  ..gh0.@2kfi0.R`R
	defb 068h,069h,030h,006h,040h,033h,067h,030h,066h,07ch,052h,061h,051h,08dh,067h,030h	; a215  hi0.@3g0f|RaQ.g0
	defb 004h,041h,034h,068h,067h,068h,088h,08fh,08fh,089h,032h,004h,007h,042h,034h,069h	; a225  .A4hgh....2..B4i
	defb 030h,067h,030h,004h,007h,007h,007h,007h,007h,044h,032h,066h,032h,004h,007h,04ah	; a235  0g0......D2f2..J
	defb 032h,067h,031h,066h,006h,04bh,035h,067h,002h,008h,008h,049h,039h,002h,008h,008h	; a245  2g1f.K5g...I9...
	defb 008h,008h,008h,043h,037h,068h,036h,002h,008h,008h,040h,037h,069h,031h,0f0h,0e9h	; a255  ...C7h6...@7i1..
	defb 0eah,0f4h,033h,002h,031h,0a4h,0a8h,0b0h,0b0h,0b0h,0b0h,0a9h,0a5h,030h,0f1h,0ebh	; a265  ..3.1........0..
	defb 0ebh,0f5h,034h,030h,098h,094h,094h,094h,094h,094h,094h,094h,094h,099h,038h,021h	; a275  ..40..........8!
	defb 033h,036h,031h	; a285

; ----------------------------------------------------------------------
; DATOS hoyo_12: Guion del hoyo 13 del campo (par 5, 539 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa288..0xa3c0  (312 bytes)
DATA_hoyo_12:
	defb 094h,079h,078h,040h,0b2h,038h,09dh,041h,068h,044h,040h,09ah,095h,034h,095h,095h	; a288  .yx@.8.AhD@..4..
	defb 031h,09dh,040h,069h,041h,0c2h,0d1h,040h,041h,0a6h,0aah,0b1h,0b1h,036h,09dh,040h	; a298  1.@iA..@A....6.@
	defb 0e3h,0e4h,0e5h,0b6h,040h,041h,066h,040h,066h,068h,0a6h,0adh,0adh,0adh,0adh,0aah	; a2a8  ....@Af@fh......
	defb 031h,099h,0e6h,0e7h,0e8h,041h,041h,067h,066h,067h,069h,086h,08ah,052h,07bh,09ah	; a2b8  1....AAgfgi..R{.
	defb 030h,095h,09dh,0c0h,0c1h,06ah,040h,041h,068h,069h,086h,08ah,062h,054h,040h,0b2h	; a2c8  0....j@Ahi..bT@.
	defb 030h,0a1h,040h,066h,06bh,040h,040h,066h,069h,07ah,051h,063h,050h,08dh,08fh,08fh	; a2d8  0.@fk@@fizQcP...
	defb 089h,098h,096h,095h,0b3h,066h,067h,068h,040h,040h,067h,07eh,052h,08dh,068h,040h	; a2e8  .....fgh@@g~R.h@
	defb 0a4h,0a8h,0b0h,032h,0a3h,069h,06ah,069h,040h,040h,068h,090h,051h,093h,0c7h,069h	; a2f8  ...2.iji@@h.Q..i
	defb 098h,032h,095h,031h,09fh,068h,06bh,066h,040h,040h,069h,090h,060h,050h,093h,0cah	; a308  .2.1.hkf@@i.`P..
	defb 040h,0b2h,034h,09bh,066h,069h,066h,067h,040h,041h,090h,061h,051h,07bh,06ch,09ah	; a318  @.4.fifg@A.aQ{l.
	defb 0b1h,0b1h,0b1h,0abh,0a7h,040h,067h,06ah,067h,041h,040h,066h,07ch,052h,093h,06dh	; a328  .....@gjgA@f|R.m
	defb 040h,06ch,06eh,040h,08ah,050h,08bh,040h,06bh,042h,040h,067h,040h,07ch,051h,07dh	; a338  @ln@.P.@kB@g@|Q}
	defb 041h,06dh,06fh,040h,08ch,050h,08dh,044h,041h,06eh,042h,0a4h,0a8h,0b0h,0b0h,0b0h	; a348  Amo@.P.DAnB.....
	defb 0a9h,0a5h,040h,06ch,044h,041h,06fh,0a4h,0a8h,0b0h,036h,099h,06dh,041h,06ch,06eh	; a358  ..@lDAo...6.mAln
	defb 040h,041h,09ch,035h,095h,095h,031h,095h,099h,041h,06dh,06fh,040h,041h,0a0h,03bh	; a368  @A.5..1..Amo@A.;
	defb 0a9h,0a5h,042h,041h,0a2h,033h,095h,032h,00eh,034h,0b0h,0b0h,0b0h,040h,068h,09eh	; a378  ..BA.3.2.4...@h.
	defb 037h,00fh,095h,032h,095h,032h,040h,069h,040h,09ah,0b1h,0b1h,0b1h,036h,00eh,032h	; a388  7..2.2@i@....6.2
	defb 095h,095h,046h,0a6h,0aah,034h,00fh,034h,041h,0ech,0e9h,0eah,0f2h,040h,066h,040h	; a398  ..F..4.4A....@f@
	defb 09ah,030h,095h,032h,095h,095h,032h,041h,0edh,0ebh,0ebh,0f3h,040h,067h,041h,09ah	; a3a8  .0.2..2A....@gA.
	defb 038h,04ah,09ah,037h,021h,035h,033h,039h	; a3b8  8J.7!539

; ----------------------------------------------------------------------
; DATOS hoyo_09: Guion del hoyo 10 del campo (par 4, 340 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa3c0..0xa4c4  (260 bytes)
DATA_hoyo_09:
	defb 079h,000h,078h,037h,068h,06ah,032h,068h,030h,066h,033h,036h,066h,069h,06bh,030h	; a3c0  y.x7hj2h0f36fik0
	defb 0c2h,0c3h,069h,066h,069h,033h,003h,033h,068h,030h,067h,066h,030h,0ddh,0deh,0dfh	; a3d0  ..ifi3.3h0gf0...
	defb 030h,067h,033h,004h,040h,007h,003h,031h,069h,030h,068h,067h,030h,0e0h,0e1h,0e2h	; a3e0  0g3.@..1i0hg0...
	defb 068h,033h,004h,040h,042h,007h,003h,031h,069h,068h,066h,068h,0c0h,0c1h,069h,004h	; a3f0  h3.@B..1ihfh..i.
	defb 007h,007h,007h,041h,043h,005h,031h,066h,067h,067h,069h,031h,066h,006h,044h,043h	; a400  ...AC.1fggi1f.DC
	defb 005h,030h,066h,067h,030h,086h,08ah,050h,07bh,069h,006h,044h,043h,001h,06ah,069h	; a410  .0fg0..P{i.DC.ji
	defb 030h,07ah,052h,07dh,004h,045h,042h,005h,030h,06bh,030h,07eh,051h,08dh,089h,004h	; a420  0zR}.EB.0k0~Q...
	defb 046h,042h,005h,030h,068h,0c6h,082h,050h,093h,004h,007h,047h,042h,001h,066h,067h	; a430  FB.0h..P...GB.fg
	defb 0cah,092h,050h,060h,006h,048h,041h,005h,030h,067h,066h,030h,092h,050h,061h,006h	; a440  ..P`.HA.0gf0.Pa.
	defb 048h,041h,005h,030h,068h,067h,066h,092h,051h,002h,008h,008h,008h,045h,041h,001h	; a450  HA.0hgf.Q....EA.
	defb 030h,06bh,030h,067h,092h,051h,083h,066h,030h,068h,002h,008h,043h,040h,005h,032h	; a460  0k0g.Q.f0h..C@.2
	defb 066h,030h,092h,051h,093h,067h,068h,069h,031h,002h,042h,040h,001h,032h,067h,068h	; a470  f0.Q.ghi1.B@.2gh
	defb 084h,051h,093h,030h,069h,068h,030h,066h,030h,002h,008h,040h,005h,033h,068h,069h	; a480  .Q.0ih0f0..@.3hi
	defb 080h,051h,093h,068h,066h,069h,030h,069h,032h,002h,001h,033h,069h,068h,066h,07ch	; a490  .Q.hfi0i2..3ihf|
	defb 050h,07dh,069h,067h,030h,068h,034h,035h,069h,067h,035h,069h,034h,03fh,033h,03dh	; a4a0  P}ig0h45ig5i4?3=
	defb 00dh,034h,037h,0ech,0e9h,0eah,0f4h,037h,037h,0edh,0ebh,0ebh,0f5h,037h,03fh,033h	; a4b0  .47....77....7?3
	defb 021h,033h,034h,030h	; a4c0

; ----------------------------------------------------------------------
; DATOS hoyo_11: Guion del hoyo 12 del campo (par 4, 344 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa4c4..0xa616  (338 bytes)
DATA_hoyo_11:
	defb 079h,094h,078h,034h,068h,035h,0a6h,0aah,045h,033h,066h,069h,0d0h,0c3h,030h,0c2h	; a4c4  y.x4h5..E3fi..0.
	defb 0d1h,066h,030h,068h,09ah,040h,097h,040h,095h,040h,033h,067h,066h,0b6h,0ddh,0deh	; a4d4  .f0h.@.@.@3gf...
	defb 0dfh,0b6h,067h,066h,067h,066h,09ah,040h,095h,041h,0a9h,0a5h,031h,068h,067h,068h	; a4e4  ..gfgf.@.A..1hgh
	defb 0e0h,0e1h,0e2h,030h,068h,067h,068h,06bh,030h,09ah,042h,041h,0a9h,0a5h,06bh,030h	; a4f4  ...0hghk0.BA..k0
	defb 069h,030h,0c0h,0c1h,030h,06bh,030h,069h,030h,068h,030h,0a2h,095h,095h,043h,0b0h	; a504  i0..0k0i0h0...C.
	defb 0b0h,0a9h,0a5h,030h,068h,07ah,050h,08bh,087h,030h,069h,06eh,09eh,041h,040h,095h	; a514  ...0hzP..0in.A@.
	defb 045h,099h,069h,053h,07fh,030h,06fh,06eh,0a2h,040h,041h,095h,095h,040h,00eh,042h	; a524  E.iS.0on.@A..@.B
	defb 09dh,084h,051h,064h,091h,030h,06ch,06fh,0aeh,095h,044h,00fh,040h,095h,040h,0afh	; a534  ..Qd.0lo..D.@.@.
	defb 080h,051h,063h,083h,030h,06dh,030h,09eh,040h,040h,0b1h,0b1h,0b1h,040h,095h,095h	; a544  .Qc.0m0.@@...@..
	defb 041h,0a1h,066h,092h,051h,093h,032h,06eh,0b2h,09bh,066h,030h,06ch,09ah,042h,095h	; a554  A.f.Q.2n..f0l.B.
	defb 0b3h,067h,092h,051h,093h,0c7h,030h,068h,06fh,0b2h,030h,067h,068h,06dh,06eh,0a2h	; a564  .g.Q..0ho.0ghmn.
	defb 097h,041h,0a3h,030h,060h,051h,093h,0cah,030h,069h,030h,0b2h,0a9h,0a5h,069h,030h	; a574  .A.0`Q..0i0...i0
	defb 06fh,0a0h,042h,09fh,030h,061h,051h,093h,031h,06ah,09ch,040h,041h,0a9h,0ach,0a8h	; a584  o.B.0aQ.1j.@A...
	defb 040h,095h,040h,09bh,068h,07ah,052h,093h,030h,066h,06bh,0aeh,040h,046h,09bh,066h	; a594  @.@.hzR.0fk.@F.f
	defb 067h,092h,052h,085h,068h,067h,030h,0a0h,095h,040h,095h,095h,042h,09bh,030h,067h	; a5a4  g.R.hg0..@..B.0g
	defb 068h,092h,052h,081h,069h,066h,09ch,041h,042h,0b1h,0b1h,09bh,030h,066h,030h,069h	; a5b4  h.R.if.AB...0f0i
	defb 07ch,051h,07dh,030h,066h,069h,0a0h,095h,095h,0b1h,0abh,0a7h,030h,06ch,030h,066h	; a5c4  |Q}0fi......0l0f
	defb 069h,034h,068h,030h,067h,09ch,042h,032h,06eh,06dh,030h,067h,035h,06bh,06eh,030h	; a5d4  i4h0g.B2nm0g5kn0
	defb 0a0h,040h,095h,040h,032h,06fh,039h,06fh,09ch,041h,00eh,040h,036h,0eeh,0e9h,0eah	; a5e4  .@.@2o9o.A.@6...
	defb 0f6h,030h,00dh,031h,0a0h,040h,095h,00fh,040h,036h,0efh,0ebh,0ebh,0f7h,031h,06eh	; a5f4  .0.1.@..@6....1n
	defb 09ch,044h,03ch,06fh,0aeh,095h,095h,042h,03dh,0aeh,041h,095h,095h,040h,021h,033h	; a604  .D<o...B=.A..@!3
	defb 034h,034h	; a614

; ----------------------------------------------------------------------
; DATOS hoyo_05: Guion del hoyo 6 del campo (par 4, 387 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa616..0xa74c  (310 bytes)
DATA_hoyo_05:
	defb 0b5h,079h,0beh,034h,056h,032h,0b8h,043h,033h,0bah,040h,066h,06ah,042h,068h,0b9h	; a616  .y.4V2.C3.@fjBh.
	defb 0b4h,031h,0b8h,042h,032h,0bah,041h,067h,06bh,0ddh,0deh,0dfh,069h,040h,0bbh,032h	; a626  .1.B2.Agk...i@.2
	defb 0bdh,0b8h,040h,051h,0bah,041h,066h,06ah,040h,0e0h,0e1h,0e2h,040h,0b7h,0b4h,0b4h	; a636  ..@Q.Afj@...@...
	defb 073h,032h,0bdh,041h,06ah,040h,068h,067h,06bh,043h,0b7h,0b4h,036h,041h,06bh,068h	; a646  s2.Aj@hgkC..6Akh
	defb 069h,040h,0b7h,0bdh,0bfh,0bdh,0bdh,0b4h,074h,031h,0b4h,0b4h,076h,031h,042h,067h	; a656  i@......t1..v1Bg
	defb 0b7h,0bdh,0b4h,070h,032h,0b4h,075h,0b4h,032h,077h,030h,0b4h,041h,066h,0b7h,0b4h	; a666  ...p2.u.2w0.Af..
	defb 074h,030h,071h,031h,072h,033h,0b4h,033h,041h,067h,0bbh,030h,075h,033h,053h,034h	; a676  t0q1r3.3Ag.0u3S4
	defb 0b4h,041h,068h,0b9h,032h,050h,0bah,086h,08eh,08eh,08eh,068h,0b9h,031h,0b4h,030h	; a686  .Ah.2P.....h.1.0
	defb 0b4h,040h,066h,06bh,066h,0b9h,050h,0bah,086h,066h,08dh,08fh,08fh,08fh,069h,0b7h	; a696  .@fkf.P..f....i.
	defb 031h,072h,0b4h,030h,040h,067h,066h,067h,086h,08eh,08ah,078h,069h,0b7h,0bdh,0bdh	; a6a6  1r.0@gfg...xi...
	defb 0bfh,0bdh,035h,040h,068h,067h,07ah,078h,078h,078h,07dh,0b7h,031h,074h,033h,0b4h	; a6b6  ..5@hgzxxx}.1t3.
	defb 032h,040h,067h,068h,092h,078h,078h,085h,0b7h,032h,075h,031h,0b4h,033h,0b4h,040h	; a6c6  2@gh.xx..2u1.3.@
	defb 06ah,069h,092h,062h,078h,091h,0bbh,0b4h,070h,035h,070h,031h,0b4h,040h,06bh,040h	; a6d6  ji.bx...p5p1.@k@
	defb 092h,063h,078h,091h,0bbh,030h,071h,032h,076h,030h,0b4h,071h,0b4h,030h,0b4h,041h	; a6e6  .cx..0q2v0.q.0.A
	defb 066h,084h,078h,078h,083h,0b9h,0b4h,031h,0b4h,030h,077h,034h,050h,041h,067h,080h	; a6f6  f.xx...1.0w4PAg.
	defb 078h,078h,093h,068h,0b9h,0b4h,036h,050h,0bah,040h,042h,068h,07ch,078h,07dh,069h	; a706  xx.h..6P.@Bh|x}i
	defb 040h,0b9h,055h,0bah,042h,042h,069h,066h,048h,068h,040h,068h,042h,043h,067h,068h	; a716  @.U.BBifHh@hBCgh
	defb 047h,069h,066h,069h,042h,0ach,0ach,0a5h,041h,069h,043h,0f0h,0e9h,0eah,0f4h,040h	; a726  GifiB...AiC....@
	defb 067h,043h,0b1h,0b1h,094h,099h,045h,0f1h,0ebh,0ebh,0f5h,045h,041h,0aah,094h,0a9h	; a736  gC....E....EA...
	defb 0a5h,04dh,021h,033h,038h,037h	; a746

; ----------------------------------------------------------------------
; DATOS hoyo_04: Guion del hoyo 5 del campo (par 3, 179 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa74c..0xa86f  (291 bytes)
DATA_hoyo_04:
	defb 079h,000h,008h,032h,0a6h,0aah,094h,0a9h,0a5h,034h,06ah,035h,032h,068h,030h,0a6h	; a74c  y..2.....4j52h0.
	defb 0aah,094h,0a9h,0ach,0ach,0a5h,030h,06bh,030h,066h,031h,068h,030h,032h,069h,030h	; a75c  ......0k0f1h02i0
	defb 068h,030h,0a6h,0aah,0b1h,0b1h,094h,0a9h,0a5h,030h,067h,030h,068h,069h,030h,031h	; a76c  h0.......0g0hi01
	defb 066h,030h,066h,069h,068h,030h,066h,068h,030h,0a6h,0aah,094h,0a9h,0a5h,030h,06bh	; a77c  f0fih0fh0.....0k
	defb 0a4h,0a8h,030h,068h,067h,066h,067h,06ah,069h,068h,067h,06bh,06ah,068h,030h,0a6h	; a78c  ..0hgfgjihgkjh0.
	defb 0aah,094h,0b0h,0b0h,094h,094h,030h,069h,030h,067h,068h,06bh,066h,069h,031h,06bh	; a79c  ......0i0ghkfi1k
	defb 069h,066h,031h,0a6h,0aah,0b1h,0b1h,0abh,031h,066h,068h,069h,066h,067h,0d0h,0c1h	; a7ac  if1.....1fhifg..
	defb 030h,0c0h,0d1h,067h,068h,030h,068h,033h,031h,067h,069h,030h,067h,066h,0b6h,0d9h	; a7bc  0..gh0h31gi0gf..
	defb 0d8h,0dah,0b6h,030h,069h,030h,069h,030h,066h,031h,031h,004h,007h,007h,003h,069h	; a7cc  ...0i0i0f11....i
	defb 030h,0dbh,0d7h,0dch,030h,066h,032h,068h,067h,031h,007h,007h,043h,007h,003h,030h	; a7dc  0...0f2hg1..C..0
	defb 0c0h,0c1h,030h,067h,032h,069h,030h,004h,007h,047h,007h,007h,007h,007h,007h,007h	; a7ec  ..0g2i0..G......
	defb 003h,030h,004h,007h,041h,04eh,003h,002h,042h,04eh,001h,004h,042h,053h,04ah,003h	; a7fc  .0..AN..BN..BSJ.
	defb 002h,042h,032h,066h,002h,051h,047h,001h,004h,042h,031h,068h,067h,06ah,066h,068h	; a80c  .B2f.QG..B1hgjfh
	defb 002h,050h,044h,005h,030h,006h,042h,031h,069h,068h,06bh,067h,069h,066h,030h,002h	; a81c  .PD.0.B1ihkgif0.
	defb 053h,001h,030h,002h,051h,040h,030h,068h,066h,069h,068h,066h,030h,067h,034h,068h	; a82c  S.0.Q@0hfihf0g4h
	defb 032h,066h,030h,002h,030h,069h,067h,030h,069h,06bh,066h,031h,0ech,0e9h,0eah,0f4h	; a83c  2f0.0ig0ikf1....
	defb 069h,032h,067h,068h,030h,032h,06ah,031h,069h,031h,0edh,0ebh,0ebh,0f5h,031h,00dh	; a84c  i2gh02j1i1....1.
	defb 030h,066h,069h,030h,032h,067h,03ch,067h,031h,03fh,033h,03fh,033h,03fh,033h,021h	; a85c  0fi02g<g1?3?3?3!
	defb 031h,037h,039h	; a86c

; ----------------------------------------------------------------------
; DATOS hoyo_10: Guion del hoyo 11 del campo (par 3, 181 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa86f..0xa988  (281 bytes)
DATA_hoyo_10:
	defb 079h,0b5h,0beh,037h,066h,034h,09eh,094h,094h,094h,094h,094h,033h,066h,031h,068h	; a86f  y..7f4......3f1h
	defb 067h,068h,06ah,030h,066h,030h,06ch,0a6h,0aah,094h,095h,094h,031h,06ah,030h,067h	; a87f  ghj0f0l.....1j0g
	defb 068h,030h,06bh,030h,069h,06bh,030h,067h,030h,06dh,06ch,06eh,09ah,094h,095h,031h	; a88f  h0k0ik0g0mln...1
	defb 06bh,068h,030h,069h,0b7h,0bfh,0bdh,0bdh,0bfh,0bdh,0b8h,031h,06dh,06fh,030h,09ah	; a89f  kh0i.......1mo0.
	defb 094h,031h,066h,069h,0b7h,0bdh,041h,072h,043h,0bdh,0b8h,032h,06eh,09ah,030h,068h	; a8af  .1fi..ArC..2n.0h
	defb 069h,0b7h,047h,073h,041h,0b8h,031h,06fh,030h,030h,069h,0b7h,044h,052h,044h,0b8h	; a8bf  i.GsA.1o00i.DRD.
	defb 032h,0bdh,0bdh,041h,076h,040h,050h,0bah,0d9h,0d8h,0dah,030h,0b9h,043h,0b8h,031h	; a8cf  2..Av@P....0.C.1
	defb 042h,0b4h,077h,0bch,030h,068h,0dbh,0d7h,0dch,066h,030h,0bbh,040h,076h,040h,0bch	; a8df  B.w.0h...f0.@v@.
	defb 031h,040h,073h,043h,0b8h,069h,0b7h,0bdh,0b8h,069h,0b7h,041h,077h,040h,0bch,031h	; a8ef  1@sC.i...i.Aw@.1
	defb 046h,0bdh,040h,074h,040h,0bdh,044h,0bch,031h,045h,074h,041h,075h,042h,072h,042h	; a8ff  F.@t@.D.1EtAuBrB
	defb 0bah,031h,041h,070h,042h,075h,043h,076h,043h,0bah,030h,068h,030h,041h,071h,044h	; a90f  .1ApBuCvC.0h0AqD
	defb 070h,041h,077h,041h,050h,0bah,030h,066h,069h,030h,043h,072h,042h,071h,043h,0bah	; a91f  pAwAP.0fi0CrBqC.
	defb 032h,067h,031h,046h,054h,0bah,030h,068h,034h,040h,074h,042h,050h,0bah,066h,034h	; a92f  2g1FT.0h4@tBP.f4
	defb 066h,069h,06ah,033h,040h,075h,041h,0bah,068h,068h,067h,034h,069h,066h,06bh,068h	; a93f  fij3@uA.hhg4ifkh
	defb 032h,041h,050h,0bah,066h,067h,06bh,068h,030h,0ech,0e9h,0eah,0f4h,030h,067h,068h	; a94f  2AP.fgkh0....0gh
	defb 069h,032h,050h,0bah,031h,067h,068h,030h,069h,030h,0edh,0ebh,0ebh,0f5h,031h,069h	; a95f  i2P.1gh0i0....1i
	defb 030h,068h,031h,034h,069h,066h,038h,068h,067h,031h,035h,067h,036h,00dh,030h,06bh	; a96f  0h14if8hg15g6.0k
	defb 032h,03fh,033h,03fh,033h,021h,031h,038h,031h	; a97f  2?3?3!181

; ----------------------------------------------------------------------
; DATOS hoyo_03: Guion del hoyo 4 del campo (par 5, 556 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xa988..0xaaa5  (285 bytes)
DATA_hoyo_03:
	defb 079h,000h,078h,035h,066h,030h,068h,033h,068h,0d0h,0c3h,033h,033h,068h,030h,067h	; a988  y.x5f0h3h..33h0g
	defb 030h,069h,030h,0c2h,0c3h,030h,069h,0b6h,0e3h,0e4h,0e5h,0c7h,030h,032h,066h,069h	; a998  0i0..0i.....02fi
	defb 086h,08ah,054h,08bh,030h,0c9h,0e6h,0e7h,0e8h,0cbh,030h,030h,068h,030h,067h,07ah	; a9a8  ..T.0.....00h0gz
	defb 050h,062h,053h,062h,07dh,068h,0ceh,0cfh,068h,031h,004h,030h,067h,068h,07eh,051h	; a9b8  PbSb}h..h1.0gh~Q
	defb 063h,051h,07dh,066h,069h,066h,069h,066h,030h,069h,004h,007h,040h,031h,069h,082h	; a9c8  cQ}fifif0i..@1i.
	defb 053h,07dh,030h,067h,030h,067h,030h,067h,004h,007h,042h,030h,06ah,030h,092h,052h	; a9d8  S}0g0g0g..B0j0.R
	defb 07dh,030h,004h,007h,007h,007h,007h,007h,044h,030h,06bh,066h,092h,051h,093h,030h	; a9e8  }0......D0kf.Q.0
	defb 004h,04ah,030h,066h,067h,092h,051h,093h,030h,006h,04ah,030h,067h,030h,092h,051h	; a9f8  .J0fg.Q.0.J0g0.Q
	defb 093h,066h,006h,04ah,030h,068h,030h,092h,052h,061h,002h,04ah,030h,069h,068h,092h	; aa08  .f.J0h0.Ra.J0ih.
	defb 052h,093h,030h,002h,008h,008h,008h,046h,099h,030h,069h,07ch,052h,07dh,031h,066h	; aa18  R.0....F.0i|R}1f
	defb 030h,066h,002h,008h,008h,043h,0aah,0a9h,0a5h,030h,088h,08fh,089h,0d0h,0c1h,066h	; aa28  0f...C...0.....f
	defb 067h,066h,067h,032h,002h,008h,008h,040h,030h,0a6h,0aah,0a9h,0a5h,030h,068h,0b6h	; aa38  gfg2...@0....0h.
	defb 068h,067h,06ah,067h,06ah,035h,002h,032h,09ah,094h,099h,069h,066h,069h,066h,06bh	; aa48  hgjgj5.2...ififk
	defb 068h,06bh,032h,066h,032h,033h,0b2h,0b3h,030h,067h,066h,067h,030h,069h,032h,068h	; aa58  hk2f23..0gfg0i2h
	defb 067h,032h,032h,098h,094h,09bh,031h,067h,035h,069h,033h,0a4h,0a8h,0b0h,094h,09bh	; aa68  g22...1g5i3.....
	defb 03eh,094h,094h,0abh,0a7h,03fh,095h,0b3h,038h,0f0h,0e9h,0eah,0f4h,034h,094h,094h	; aa78  >....?..8....4..
	defb 099h,037h,0f1h,0ebh,0ebh,0f5h,034h,0a6h,0aah,094h,0b0h,0b0h,0b0h,0a5h,032h,00dh	; aa88  .7....4.......2.
	defb 038h,031h,0a6h,0adh,0aah,094h,0b3h,09dh,03bh,021h,035h,035h,036h	; aa98  81......;!556

; ----------------------------------------------------------------------
; DATOS hoyo_15: Guion del hoyo 16 del campo (par 3, 187 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xaaa5..0xab84  (223 bytes)
DATA_hoyo_15:
	defb 094h,079h,0b1h,03fh,033h,031h,00eh,036h,00eh,038h,031h,00fh,031h,00eh,033h,00fh	; aaa5  .y.?31.6.81.1.3.
	defb 095h,034h,00eh,031h,034h,00fh,095h,036h,095h,031h,00fh,095h,030h,03ah,052h,035h	; aab5  .4.14..6.1..0:R5
	defb 038h,0abh,0a7h,041h,0a6h,0aah,034h,032h,00eh,033h,09bh,068h,040h,0c2h,0c3h,06ch	; aac5  8..A..42.3.h@..l
	defb 06eh,0a2h,033h,032h,00fh,031h,096h,0b3h,040h,067h,0d9h,0d8h,0dah,06dh,06fh,0aeh	; aad5  n.32.1..@g...mo.
	defb 033h,030h,095h,035h,09dh,06ch,0dbh,0d8h,0dch,068h,040h,0a0h,031h,095h,030h,032h	; aae5  30.5.l...h@.1.02
	defb 095h,033h,0a1h,06dh,040h,0c0h,0c1h,069h,098h,034h,037h,09bh,0a4h,0ach,0ach,0ach	; aaf5  .3.m@..i.47.....
	defb 0a8h,031h,095h,032h,035h,095h,030h,099h,09ah,097h,036h,095h,030h,037h,09bh,098h	; ab05  .1.25.0...6.07..
	defb 039h,031h,095h,033h,09bh,098h,036h,095h,032h,033h,095h,095h,030h,099h,09ah,031h	; ab15  91.3..6.23..0..1
	defb 095h,095h,036h,036h,09bh,098h,035h,095h,033h,055h,09bh,040h,09ah,053h,033h,095h	; ab25  ..66..5.3U.@.S3.
	defb 030h,050h,042h,06ch,06eh,045h,06eh,040h,0a6h,0aah,032h,09bh,040h,042h,06dh,06fh	; ab35  0PBlnEn@..2.@Bmo
	defb 040h,0eeh,0e9h,0eah,0f2h,040h,06fh,06eh,041h,09ah,095h,030h,09dh,040h,040h,06ch	; ab45  @....@onA..0.@@l
	defb 06eh,042h,0efh,0ebh,0ebh,0f3h,040h,06ch,06fh,040h,06eh,040h,0a2h,030h,0afh,040h	; ab55  nB....@lo@n@.0.@
	defb 040h,06dh,06fh,047h,06dh,041h,06fh,040h,0aeh,095h,09fh,040h,045h,00dh,048h,0a0h	; ab65  @moGmAo@...@E.H.
	defb 09bh,041h,04eh,098h,09bh,042h,04ch,0a4h,0a8h,09bh,043h,021h,031h,038h,037h	; ab75  .AN..BL...C!187

; ----------------------------------------------------------------------
; DATOS hoyo_00: Guion del hoyo 1 del campo (par 4, 331 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xab84..0xac8f  (267 bytes)
DATA_hoyo_00:
	defb 079h,094h,078h,032h,0aeh,041h,095h,095h,042h,0abh,0adh,0adh,0a7h,034h,032h,0a2h	; ab84  y.x2.A..B....42.
	defb 095h,043h,0abh,0a7h,031h,0c0h,0d1h,068h,033h,032h,09eh,043h,09bh,068h,030h,0ddh	; ab94  .C..1..h32.C.h0.
	defb 0deh,0dfh,0b6h,06bh,033h,033h,09ah,0b1h,0b1h,09bh,030h,069h,068h,0e0h,0e1h,0e2h	; aba4  ...k33....0ih...
	defb 068h,030h,066h,032h,038h,066h,06bh,0c0h,0c3h,030h,069h,068h,067h,032h,036h,066h	; abb4  h0f28fk..0ihg26f
	defb 068h,067h,032h,066h,030h,069h,033h,035h,066h,067h,069h,07ah,050h,083h,030h,069h	; abc4  hg2f0i35fgizP.0i
	defb 068h,066h,033h,035h,069h,068h,07eh,051h,093h,030h,066h,06bh,067h,033h,033h,066h	; abd4  hf35ih~Q.0fkg33f
	defb 031h,069h,082h,051h,093h,0c7h,067h,030h,06ah,033h,033h,067h,030h,066h,030h,092h	; abe4  1i.Q..g0j33g0f0.
	defb 051h,093h,0cbh,030h,066h,06bh,033h,034h,06ah,067h,030h,060h,051h,093h,031h,067h	; abf4  Q..0fk34jg0`Q.1g
	defb 034h,032h,068h,030h,06bh,068h,030h,061h,051h,093h,030h,068h,030h,066h,033h,032h	; ac04  42h0kh0aQ.0h0f32
	defb 069h,06ah,066h,069h,030h,092h,051h,093h,06ah,069h,030h,067h,033h,033h,069h,067h	; ac14  ijfi0.Q.ji0g33ig
	defb 031h,092h,051h,085h,06bh,068h,066h,034h,034h,06ah,068h,030h,084h,051h,081h,066h	; ac24  1.Q.khf44jh0.Q.f
	defb 069h,067h,066h,033h,033h,068h,067h,069h,066h,07ch,050h,07dh,06ah,067h,030h,068h	; ac34  igf33hgif|P}jg0h
	defb 069h,066h,032h,033h,069h,030h,066h,067h,032h,069h,031h,069h,066h,069h,030h,066h	; ac44  if23i0fg2i1ifi0f
	defb 030h,035h,069h,037h,067h,06ah,068h,067h,030h,031h,066h,031h,06ah,039h,06bh,069h	; ac54  05i7gjhg01f1j9ki
	defb 031h,031h,067h,031h,06bh,038h,0f8h,0f9h,030h,066h,030h,032h,068h,032h,0ech,0e9h	; ac64  11g1k8..0f02h2..
	defb 0eah,0f2h,035h,068h,067h,030h,032h,067h,032h,0edh,0ebh,0ebh,0f3h,031h,00dh,032h	; ac74  ..5hg02g2....1.2
	defb 069h,031h,03dh,00dh,034h,03fh,033h,021h,033h,033h,031h	; ac84  i1=.4?3!331

; ----------------------------------------------------------------------
; DATOS hoyo_17: Guion del hoyo 18 del campo (par 4, 378 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xac8f..0xadec  (349 bytes)
DATA_hoyo_17:
	defb 079h,094h,0b1h,032h,066h,030h,068h,035h,068h,036h,031h,068h,069h,030h,069h,066h	; ac8f  y..2f0h5h61hi0if
	defb 0d0h,0c1h,030h,0c0h,0d1h,069h,0a4h,0a8h,0b0h,099h,030h,06eh,030h,031h,069h,0f8h	; ac9f  ..0..i....0n01i.
	defb 0f9h,030h,069h,0b6h,0ddh,0deh,0dfh,0b6h,098h,095h,041h,0b3h,06eh,06fh,098h,031h	; acaf  .0i.......A.no.1
	defb 068h,030h,00dh,032h,0e0h,0e1h,0e2h,06ah,0b2h,042h,09bh,06fh,098h,095h,0a5h,030h	; acbf  h0.2...j.B.o...0
	defb 069h,031h,00dh,030h,098h,0b0h,0a9h,0a5h,06bh,0a6h,0aah,050h,09bh,030h,098h,041h	; accf  i1.0....k..P.0.A
	defb 040h,0a9h,0a5h,032h,098h,095h,042h,0b0h,099h,031h,0a4h,0a8h,042h,042h,099h,031h	; acdf  @..2..B..1..BB.1
	defb 0b2h,044h,0b3h,06eh,098h,042h,00eh,040h,095h,041h,0b3h,06ch,06eh,09ah,050h,0abh	; acef  .D.n.B.@.A.ln.P.
	defb 0adh,0aah,050h,09bh,06fh,0b2h,040h,095h,040h,00fh,095h,040h,095h,040h,09bh,06dh	; acff  ..P.o.@.@..@.@.m
	defb 06fh,086h,08eh,08ah,078h,08bh,08eh,08eh,087h,0a6h,0aah,043h,041h,09bh,0a4h,0ach	; ad0f  o...x......CA...
	defb 0a5h,07ch,078h,078h,07dh,0a4h,0ach,0a5h,07ch,078h,07bh,09ah,040h,095h,040h,0abh	; ad1f  .|xx}...|x{.@.@.
	defb 0a7h,09ch,042h,099h,07ch,078h,09ch,095h,041h,09dh,092h,062h,07bh,09ah,041h,030h	; ad2f  ..B.|x..A..b{.A0
	defb 06eh,0a0h,095h,095h,041h,09dh,078h,0aeh,042h,09fh,092h,063h,091h,06ch,0a2h,040h	; ad3f  n...A.x.B..c.l.@
	defb 030h,06fh,0b2h,042h,095h,0a1h,07ch,09eh,051h,09bh,07ah,078h,078h,081h,06dh,0a0h	; ad4f  0o.B..|.Q.zxx.m.
	defb 096h,031h,0b2h,095h,043h,09dh,08bh,08eh,08eh,08ah,078h,078h,07dh,0a4h,0a8h,041h	; ad5f  .1..C.....xx}..A
	defb 030h,068h,0a2h,044h,0a1h,090h,078h,078h,060h,078h,07dh,098h,043h,030h,069h,09eh	; ad6f  0h.D..xx`x}.C0i.
	defb 041h,095h,041h,0b3h,088h,08ch,078h,061h,07dh,098h,095h,041h,00eh,040h,030h,06ch	; ad7f  A.A...xa}..A.@0l
	defb 06eh,09ah,043h,0b3h,030h,06eh,030h,0a4h,0a8h,041h,00eh,040h,00fh,095h,099h,06dh	; ad8f  n.C.0n0..A.@...m
	defb 06fh,030h,09ah,042h,09bh,06ch,06fh,098h,043h,00fh,042h,040h,099h,031h,06eh,09ah	; ad9f  o0.B.lo.C.B@.1n.
	defb 050h,09bh,030h,06dh,030h,0b2h,044h,095h,095h,040h,095h,040h,0a9h,0a5h,06fh,030h	; adaf  P.0m0.D..@.@..o0
	defb 06ch,06eh,032h,0a6h,0aah,054h,041h,043h,099h,030h,06dh,06fh,039h,0a6h,0aah,040h	; adbf  ln2..TAC.0mo9..@
	defb 095h,095h,040h,0b3h,034h,00dh,030h,0ech,0e9h,0eah,0f4h,033h,043h,09bh,036h,0edh	; adcf  ..@.4.0....3C.6.
	defb 0ebh,0ebh,0f5h,033h,0adh,0adh,0adh,0a7h,03fh,021h,033h,037h,038h	; addf  ...3....?!378

; ----------------------------------------------------------------------
; DATOS hoyo_14: Guion del hoyo 15 del campo (par 4, 382 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xadec..0xaf2f  (323 bytes)
DATA_hoyo_14:
	defb 079h,078h,094h,038h,06ah,030h,0a4h,0a8h,0adh,0a7h,034h,036h,068h,030h,06bh,098h	; adec  yx.8j0....46h0k.
	defb 050h,09bh,068h,031h,0c2h,0d1h,068h,030h,034h,066h,030h,069h,068h,030h,0b2h,09bh	; adfc  P.h1..h04f0ih0..
	defb 06ah,069h,0ddh,0deh,0dfh,0b6h,069h,030h,033h,068h,067h,066h,068h,069h,066h,09ah	; ae0c  ji....i03hgfhif.
	defb 099h,06bh,030h,0e0h,0e1h,0e2h,030h,066h,030h,033h,067h,068h,067h,069h,030h,067h	; ae1c  .k0...0f03ghgi0g
	defb 030h,09ah,0a9h,0a5h,030h,0c0h,0c1h,068h,069h,030h,032h,068h,06ah,069h,086h,08ah	; ae2c  0...0..hi02hji..
	defb 041h,08bh,087h,0a6h,0aah,0a9h,0a5h,030h,069h,031h,032h,069h,06bh,07ah,042h,060h	; ae3c  A......0i12ikzB`
	defb 041h,07bh,068h,09ah,050h,099h,032h,030h,066h,030h,066h,030h,07ch,042h,061h,041h	; ae4c  A{h.P.20f0f0|BaA
	defb 07dh,069h,030h,0b2h,0b3h,030h,06ah,030h,030h,067h,030h,067h,031h,0c8h,088h,08fh	; ae5c  }i0..0j00g0g1...
	defb 08fh,08fh,089h,030h,0a4h,0a8h,050h,09bh,066h,06bh,068h,031h,066h,032h,0ceh,0cfh	; ae6c  ...0..P.fkh1f2..
	defb 0a4h,0ach,0a8h,0b0h,0b0h,051h,09bh,068h,067h,030h,069h,031h,069h,068h,030h,0a4h	; ae7c  .....Q.hg0i1ih0.
	defb 0ach,0a8h,051h,0b1h,0b1h,0b1h,0abh,0a7h,030h,069h,06ah,066h,030h,031h,066h,069h	; ae8c  ..Q.....0ijf01fi
	defb 098h,052h,0abh,0a7h,032h,086h,08ah,040h,07bh,06bh,067h,030h,031h,067h,098h,051h	; ae9c  .R..2..@{kg01g.Q
	defb 0abh,0a7h,086h,08ah,041h,060h,042h,093h,066h,031h,032h,0b2h,095h,0b3h,030h,068h	; aeac  ....A`B.f12...0h
	defb 092h,042h,061h,042h,07dh,067h,068h,030h,030h,066h,030h,09ah,051h,099h,069h,07ch	; aebc  .BaB}gh00f0.Q.i|
	defb 042h,08dh,089h,0c0h,0c1h,066h,030h,06bh,030h,030h,067h,031h,09ah,095h,050h,0a9h	; aecc  B....f0k00g1..P.
	defb 0a5h,034h,068h,06ah,067h,032h,031h,066h,031h,0a6h,0aah,051h,0a9h,0a5h,032h,067h	; aedc  .4hjg21f1..Q..2g
	defb 06bh,033h,031h,069h,033h,0a6h,0aah,095h,050h,099h,037h,038h,09ah,095h,050h,099h	; aeec  k31i3...P.78..P.
	defb 031h,066h,033h,032h,0eeh,0e9h,0eah,0f6h,00dh,031h,09ah,050h,095h,09dh,030h,067h	; aefc  1f32.....1.P..0g
	defb 033h,032h,0efh,0ebh,0ebh,0f7h,031h,066h,030h,0a2h,050h,0a1h,035h,038h,067h,030h	; af0c  32....1f0.P.58g0
	defb 0a0h,095h,0a3h,035h,039h,098h,095h,050h,09fh,035h,038h,098h,051h,09bh,036h,021h	; af1c  ...59..P.58.Q.6!
	defb 033h,038h,032h	; af2c

; ----------------------------------------------------------------------
; DATOS hoyo_06: Guion del hoyo 7 del campo (par 4, 312 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xaf2f..0xb077  (328 bytes)
DATA_hoyo_06:
	defb 079h,0b5h,078h,033h,068h,030h,068h,034h,06ah,031h,09ch,094h,094h,094h,094h,0a9h	; af2f  y.x3h0h4j1......
	defb 0a5h,031h,069h,068h,069h,0d0h,0c1h,030h,0c2h,0d1h,06bh,06ah,030h,0a0h,094h,095h	; af3f  .1ihi..0..kj0...
	defb 094h,094h,094h,095h,099h,031h,06bh,066h,0b6h,0ddh,0deh,0dfh,0b6h,066h,069h,098h	; af4f  .....1kf.....fi.
	defb 094h,095h,094h,094h,094h,09ah,094h,095h,0a9h,0a5h,030h,067h,066h,0e0h,0e1h,0e2h	; af5f  ..........0gf...
	defb 030h,069h,098h,094h,094h,094h,094h,094h,094h,030h,0a6h,09ah,0b1h,094h,0a9h,0a5h	; af6f  0i.......0......
	defb 069h,031h,0a4h,0a8h,0b0h,094h,0b1h,094h,094h,095h,094h,094h,033h,0a6h,0aah,0b1h	; af7f  i1..........3...
	defb 0b0h,0b0h,0b0h,094h,094h,0abh,0a7h,030h,0a2h,094h,094h,095h,094h,0bdh,0b8h,032h	; af8f  .......0.......2
	defb 068h,030h,0a6h,0adh,0adh,0adh,0a7h,032h,09eh,094h,094h,094h,094h,040h,0b4h,0bdh	; af9f  h0.....2.....@..
	defb 0b8h,030h,069h,07ah,050h,062h,07bh,068h,030h,0b7h,0bdh,0b8h,030h,09ah,094h,094h	; afaf  .0izPb{h0...0...
	defb 094h,042h,0b4h,0b8h,07eh,051h,063h,060h,069h,0b7h,042h,0b8h,030h,09ah,094h,094h	; afbf  .B..~Qc`i.B.0...
	defb 041h,074h,040h,0bch,090h,051h,060h,061h,030h,0bbh,043h,0b8h,030h,09ah,094h,041h	; afcf  At@..Q`a0.C.0..A
	defb 075h,040h,0bch,090h,050h,060h,061h,062h,07bh,0b9h,043h,0bch,031h,09ah,042h,072h	; afdf  u@..P`ab{.C.1.Br
	defb 0bch,090h,050h,061h,062h,063h,060h,08bh,087h,0b9h,041h,0bch,032h,043h,0bah,090h	; afef  ..Pabc`...A.2C..
	defb 050h,060h,065h,050h,061h,051h,07bh,0b9h,0beh,0bah,030h,068h,030h,042h,0bch,066h	; afff  P`ePaQ{...0h0B.f
	defb 084h,050h,061h,060h,054h,06ah,032h,069h,030h,040h,073h,040h,0bch,067h,080h,051h	; b00f  .Pa`Tj2i0@s@.g.Q
	defb 061h,054h,06bh,068h,033h,042h,0bah,030h,068h,084h,055h,07dh,066h,069h,066h,032h	; b01f  aTkh3B.0h.U}fif2
	defb 041h,0bch,031h,069h,07ch,054h,07dh,066h,069h,030h,067h,032h,041h,0bah,033h,07ch	; b02f  A.1i|T}fi0g2A.3|
	defb 052h,07dh,068h,067h,068h,034h,040h,0bch,039h,06bh,030h,069h,034h,041h,0b8h,03fh	; b03f  R}hgh4@.9k0i4A.?
	defb 030h,041h,0bch,032h,0ech,0e9h,0eah,0f2h,039h,040h,074h,040h,0b8h,031h,0edh,0ebh	; b04f  0A.2....9@t@.1..
	defb 0ebh,0f3h,039h,040h,075h,041h,0b8h,03eh,044h,0bfh,0bdh,0bdh,0bfh,0bfh,0bdh,0bdh	; b05f  ..9@uA.>D.......
	defb 0bfh,0bdh,0b8h,034h,021h,033h,031h,032h	; b06f  ...4!312

; ----------------------------------------------------------------------
; DATOS hoyo_08: Guion del hoyo 9 del campo (par 4, 364 metros). Cabecera de
;   tres bytes con los tres tiles de material, rejilla de 20x24 celdas, cierre
;   0x21 y tres digitos ASCII con la longitud. Decodificado y comprobado celda
;   a celda contra la VRAM de openMSX
;   0xb077..0xb1cb  (340 bytes)
DATA_hoyo_08:
	defb 079h,000h,094h,034h,068h,06ah,032h,068h,030h,066h,032h,068h,032h,033h,066h,069h	; b077  y..4hj2h0f2h23fi
	defb 06bh,030h,068h,066h,069h,068h,067h,031h,068h,069h,066h,031h,032h,066h,067h,0f8h	; b087  k0hfihg1hif12fg.
	defb 0f9h,030h,069h,067h,066h,069h,030h,0c4h,0c3h,069h,066h,067h,031h,032h,067h,032h	; b097  .0igfi0..ifg12g2
	defb 00dh,031h,067h,0c6h,0ddh,0deh,0dfh,030h,067h,068h,031h,0b0h,0a9h,0a5h,033h,066h	; b0a7  .1g....0gh1...3f
	defb 068h,031h,0cah,0e0h,0e1h,0e2h,0c8h,068h,069h,030h,004h,052h,0b0h,0b0h,0b0h,099h	; b0b7  h1.....hi0.R....
	defb 067h,069h,086h,08eh,087h,031h,0cch,0cdh,069h,030h,004h,040h,055h,09bh,086h,08ah	; b0c7  gi...1..i0.@U...
	defb 078h,078h,093h,066h,033h,004h,041h,052h,095h,0b3h,09bh,07ah,078h,078h,062h,078h	; b0d7  xx.f3.AR...zxxbx
	defb 07dh,067h,031h,004h,007h,042h,050h,095h,051h,09bh,07ah,078h,078h,078h,063h,07dh	; b0e7  }g1..BP.Q.zxxxc}
	defb 066h,030h,004h,007h,044h,052h,09bh,07eh,078h,078h,078h,08dh,089h,066h,069h,066h	; b0f7  f0..DR.~xxx..fif
	defb 006h,045h,095h,095h,0a3h,068h,090h,078h,078h,07dh,066h,066h,067h,068h,067h,006h	; b107  .E...h.xx}ffghg.
	defb 045h,051h,09fh,069h,090h,078h,07dh,068h,067h,067h,068h,06bh,030h,002h,045h,050h	; b117  EQ.i.x}hgghk0.EP
	defb 0b3h,030h,066h,030h,068h,066h,069h,068h,068h,067h,07ah,078h,08bh,002h,044h,095h	; b127  .0f0hfihhgzx..D.
	defb 0b3h,030h,067h,066h,069h,067h,068h,069h,069h,068h,092h,078h,078h,07bh,00ch,00ah	; b137  .0gfighiih.xx{..
	defb 008h,009h,00bh,051h,099h,030h,067h,068h,068h,069h,069h,030h,069h,092h,078h,078h	; b147  ...Q.0ghhii0i.xx
	defb 062h,07bh,030h,066h,031h,050h,095h,050h,0a9h,0a5h,06bh,069h,0a4h,0a8h,0b0h,099h	; b157  b{0f1P.P..ki....
	defb 07ch,078h,078h,063h,093h,068h,069h,030h,098h,054h,0b0h,0b0h,053h,099h,07ch,078h	; b167  |xxc.hi0.T..S.|x
	defb 078h,07dh,069h,030h,098h,09bh,095h,051h,095h,095h,052h,0abh,0adh,0aah,050h,0a9h	; b177  x}i0...Q..R...P.
	defb 0a5h,031h,0a4h,0a8h,09bh,030h,050h,0abh,0adh,0aah,0b1h,0b1h,0abh,0a7h,030h,066h	; b187  .1...0P.......0f
	defb 030h,09ah,0b1h,050h,0b0h,0b0h,050h,09bh,031h,0a7h,037h,067h,031h,0a6h,0aah,0b1h	; b197  0..P..P.1.7g1...
	defb 0abh,0a7h,068h,031h,032h,0ech,0e9h,0eah,0f2h,034h,06ah,033h,069h,031h,032h,0edh	; b1a7  ..h12....4j3i12.
	defb 0ebh,0ebh,0f3h,033h,066h,06bh,031h,066h,033h,03ah,067h,032h,067h,033h,03fh,033h	; b1b7  ...3fk1f3:g2g3?3
	defb 021h,033h,036h,034h	; b1c7

; ----------------------------------------------------------------------
; DATOS tabla_hoyos_alt: Tres punteros de 16 bits alternativos, indexados por
;   (0xE45B) cuando (0xE00F) esta puesto
;   0xb1cb..0xb1d1  (6 bytes)
DATA_tabla_hoyos_alt:
	defw 0b1d1h,0b23fh,0b2b0h	; b1cb  -> DATA_hoyoalt_00 DATA_hoyoalt_01 DATA_hoyoalt_02

; ----------------------------------------------------------------------
; DATOS hoyoalt_00: Guion de campo alternativo con puntero en indice 0 de la
;   tabla 0xB1CB; sin leer el contenido todavia (110 bytes)
;   0xb1d1..0xb23f  (110 bytes)
DATA_hoyoalt_00:
	defb 0d8h,079h,0ffh,04fh,043h,04fh,043h,04fh,043h,042h,010h,011h,038h,012h,013h,043h	; b1d1  .y.OCOCOCB..8..C
	defb 041h,0fah,03ch,0fbh,042h,040h,018h,03eh,019h,041h,040h,01ch,03eh,01dh,041h,0feh	; b1e1  A.<.B@.>.A@.>.A.
	defb 03fh,030h,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh	; b1f1  ?0P@.?0P@.?0P@.?
	defb 030h,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h	; b201  0P@.?0P@.?0P@.?0
	defb 050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,01fh,041h,0feh,03fh,01bh,041h,040h	; b211  P@.?0P@.?.A.?.A@
	defb 01eh,03dh,0fdh,042h,040h,01ah,03bh,016h,017h,043h,041h,0fch,035h,016h,017h,048h	; b221  .=.B@.;..CA.5..H
	defb 042h,014h,015h,031h,016h,017h,04ah,04fh,043h,04fh,043h,04fh,043h,021h	; b231  B..1..JOCOCOC!

; ----------------------------------------------------------------------
; DATOS hoyoalt_01: Guion de campo alternativo con puntero en indice 1 de la
;   tabla 0xB1CB; sin leer el contenido todavia (113 bytes)
;   0xb23f..0xb2b0  (113 bytes)
DATA_hoyoalt_01:
	defb 0d8h,079h,0ffh,04fh,043h,04fh,043h,043h,010h,011h,036h,012h,013h,044h,042h,0fah	; b23f  .y.OCOCC..6..DB.
	defb 03ah,0fbh,043h,041h,0fah,03ch,0fbh,042h,040h,018h,03eh,019h,041h,040h,01ch,03eh	; b24f  :.CA.<.B@.>.A@.>
	defb 01dh,041h,0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h	; b25f  .A.?0P@.?0P@.?0P
	defb 040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h,040h	; b26f  @.?0P@.?0P@.?0P@
	defb 0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h,040h,040h	; b27f  .?0P@.?0P@.?0P@@
	defb 01eh,03eh,01fh,041h,040h,01ah,03eh,01bh,041h,041h,0fch,03ch,0fdh,042h,042h,0fch	; b28f  .>.A@.>.AA.<.BB.
	defb 03ah,0fdh,043h,043h,014h,015h,036h,016h,017h,044h,04fh,043h,04fh,043h,04fh,043h	; b29f  :.CC..6..DOCOCOC
	defb 021h	; b2af

; ----------------------------------------------------------------------
; DATOS hoyoalt_02: Guion de campo alternativo con puntero en indice 2 de la
;   tabla 0xB1CB; sin leer el contenido todavia (116 bytes)
;   0xb2b0..0xb324  (116 bytes)
DATA_hoyoalt_02:
	defb 0d8h,079h,0ffh,04fh,043h,04fh,043h,048h,010h,011h,032h,012h,013h,043h,042h,010h	; b2b0  .y.OCOCH..2..CB.
	defb 011h,03ah,0fbh,042h,041h,0fah,03dh,019h,041h,040h,018h,03eh,01dh,041h,040h,01ch	; b2c0  .:.BA.=.A@.>.A@.
	defb 03fh,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h,050h,040h,0feh,03fh,030h	; b2d0  ?P@.?0P@.?0P@.?0
	defb 050h,040h,0feh,03fh,01fh,041h,0feh,03fh,01bh,041h,040h,01eh,03eh,050h,041h,040h	; b2e0  P@.?.A.?.A@.>PA@
	defb 01ah,03eh,050h,041h,040h,0feh,03eh,050h,041h,040h,0feh,03eh,050h,041h,040h,0feh	; b2f0  .>PA@.>PA@.>PA@.
	defb 03eh,050h,041h,040h,0feh,03dh,01fh,042h,041h,01eh,03ch,01bh,042h,041h,01ah,03bh	; b300  >PA@.=.BA.<.BA.;
	defb 0fdh,043h,042h,0fch,038h,016h,017h,044h,043h,014h,015h,032h,016h,017h,048h,04fh	; b310  .CB.8..DC..2..HO
	defb 043h,04fh,043h,021h	; b320

; ----------------------------------------------------------------------
; DATOS patrones_rle_0: La tabla de patrones (2048 bytes) comprimida por
;   rachas, que 0x9505 decomprime en los tres tercios de la pantalla; identica
;   byte a byte a la VRAM de openMSX
;   0xb324..0xb971  (1613 bytes)
DATA_patrones_rle_0:
	defb 0a6h,000h,001h,003h,00fh,0a1h,01fh,03fh,0ffh,080h,0c0h,0f0h,0a1h,0f8h,0fch,0ffh	; b324  .......?........
	defb 07fh,0a0h,03fh,01fh,007h,003h,001h,000h,0feh,0a0h,0fch,0f8h,0f0h,0c0h,080h,0a0h	; b334  ..?.............
	defb 000h,0a0h,001h,0a1h,003h,0a0h,001h,0a0h,000h,080h,0a2h,0c0h,080h,07eh,030h,0abh	; b344  .............~0.
	defb 000h,03ch,0a2h,000h,007h,01fh,03fh,07fh,0a2h,000h,0e0h,0f8h,0fch,0feh,003h,01fh	; b354  .<....?.........
	defb 03fh,0a3h,0ffh,0c0h,0f8h,0fch,0a3h,0ffh,000h,01eh,012h,032h,07eh,0ffh,099h,066h	; b364  ?..........2~..f
	defb 0a0h,004h,0a0h,00ch,0a0h,01ch,03ch,03eh,004h,0ffh,07fh,080h,008h,022h,0a4h,000h	; b374  ......<>....."..
	defb 007h,01fh,03fh,0ffh,003h,01fh,07fh,0a3h,0ffh,080h,0f8h,0fch,0a3h,0ffh,0a2h,000h	; b384  ..?.............
	defb 0e0h,0f8h,0fch,0a0h,0ffh,07fh,01fh,003h,0a2h,000h,0a3h,0ffh,07fh,00fh,003h,0a3h	; b394  ................
	defb 0ffh,0feh,0f0h,080h,0ffh,0fch,0f8h,0c0h,0a2h,000h,0a0h,001h,0a0h,003h,007h,0a1h	; b3a4  ................
	defb 00fh,0a0h,080h,0c0h,0a1h,0e0h,0a0h,0f0h,0a1h,00fh,007h,0a0h,003h,0a0h,001h,0a1h	; b3b4  ................
	defb 0f0h,0a0h,0e0h,0c0h,0a0h,080h,00fh,0a0h,01fh,03fh,0a1h,07fh,0ffh,0a1h,0f8h,0a0h	; b3c4  .........?......
	defb 0fch,0a0h,0feh,0a0h,0ffh,0a2h,07fh,03fh,0a0h,01fh,0ffh,0a1h,0feh,0a1h,0fch,0f8h	; b3d4  .......?........
	defb 0a6h,000h,0afh,07eh,0a5h,07eh,0a0h,0f4h,0f7h,0f0h,0a2h,0ffh,0a0h,000h,0ffh,000h	; b3e4  ...~.~..........
	defb 0a2h,0ffh,0a0h,02fh,0efh,00fh,0a6h,0ffh,0f0h,0f7h,0a0h,0f4h,0a2h,0ffh,000h,0ffh	; b3f4  .../............
	defb 0a0h,000h,0a2h,0ffh,00fh,0efh,0a0h,02fh,0a6h,0f4h,0a6h,02fh,0f7h,0f0h,0a1h,0ffh	; b404  ......./.../....
	defb 0f0h,0f7h,0f4h,0ffh,000h,0a1h,0ffh,000h,0ffh,000h,0efh,00fh,0a1h,0ffh,00fh,0efh	; b414  ................
	defb 02fh,03ch,07eh,0e7h,0a0h,0c3h,0e7h,07eh,03ch,03eh,0a0h,061h,0a1h,071h,03eh,000h	; b424  /<~....~<>.a.q>.
	defb 01ch,03ch,0a2h,01ch,03eh,000h,03eh,047h,007h,01eh,020h,060h,07fh,000h,03eh,047h	; b434  .<..>.>G.. `..>G
	defb 007h,01eh,007h,047h,03eh,000h,00eh,01eh,02eh,0a0h,04eh,07fh,00eh,000h,07fh,0a0h	; b444  ...G>.....N.....
	defb 070h,07eh,0a0h,003h,07eh,000h,01eh,030h,070h,07eh,0a0h,071h,03eh,000h,07fh,041h	; b454  p~..~..0p~.q>..A
	defb 002h,00ch,0a1h,01ch,000h,03eh,0a0h,071h,03eh,0a0h,071h,03eh,000h,03eh,0a0h,071h	; b464  .....>.q>.q>.>.q
	defb 03fh,001h,002h,03ch,0a0h,000h,0a0h,018h,0a0h,000h,0a0h,018h,0a0h,000h,0a0h,008h	; b474  ?..<............
	defb 03eh,0a0h,008h,0a0h,000h,0a0h,008h,03eh,0a0h,008h,000h,03eh,0a2h,000h,03eh,0a7h	; b484  >......>...>..>.
	defb 000h,0a0h,018h,0a1h,000h,07eh,0a2h,06bh,000h,03ch,042h,09dh,0a0h,0b1h,09dh,042h	; b494  .....~.k.<B....B
	defb 03ch,03eh,0a1h,071h,07fh,0a0h,071h,000h,07eh,0a0h,071h,07eh,0a0h,071h,07eh,000h	; b4a4  <>.q..q.~.q~.q~.
	defb 03eh,071h,0a0h,070h,0a0h,071h,03eh,000h,07ch,072h,0a1h,071h,072h,07ch,000h,07fh	; b4b4  >q.p.q>.|r.qr|..
	defb 0a0h,070h,07eh,0a0h,070h,07fh,000h,07fh,0a0h,070h,07eh,0a1h,070h,000h,03eh,071h	; b4c4  .p~.p....p~.p.>q
	defb 070h,077h,0a0h,071h,03eh,000h,0a1h,071h,07fh,0a1h,071h,000h,03eh,0a3h,01ch,03eh	; b4d4  pw.q>..q..q.>..>
	defb 000h,01fh,0a1h,00eh,0a0h,04eh,03ch,000h,073h,076h,07ch,078h,07ch,076h,073h,000h	; b4e4  .....N<.sv|x|vs.
	defb 0a3h,070h,071h,07fh,000h,071h,07bh,07fh,075h,0a1h,071h,000h,071h,079h,07dh,077h	; b4f4  .pq..q{.u.q.qy}w
	defb 073h,0a0h,071h,000h,03eh,0a3h,071h,03eh,000h,07eh,0a1h,071h,07eh,0a0h,070h,000h	; b504  s.q.>.q>.~.q~.p.
	defb 03eh,0a1h,071h,07dh,072h,03dh,000h,07eh,0a1h,071h,07eh,074h,073h,000h,03eh,071h	; b514  >.q}r=.~.q~ts.>q
	defb 070h,03eh,007h,047h,03eh,000h,07fh,0a4h,01ch,000h,0a4h,071h,03eh,000h,0a1h,071h	; b524  p>.G>......q>..q
	defb 0a0h,03ah,0a0h,01ch,000h,0a0h,071h,0a0h,075h,07fh,0a0h,03ah,000h,0a0h,071h,03ah	; b534  .:....q.u..:..q:
	defb 01ch,03ah,0a0h,071h,000h,0a0h,071h,03ah,0a2h,01ch,000h,07fh,047h,00eh,01ch,038h	; b544  .:.q..q:....G..8
	defb 071h,07fh,000h,018h,0a0h,03ch,018h,000h,0a0h,018h,000h,0a6h,003h,0a6h,00fh,0a6h	; b554  q....<..........
	defb 03fh,0a6h,0ffh,000h,0a0h,018h,034h,07eh,05ah,0efh,0f7h,0bdh,0cfh,07eh,0a0h,018h	; b564  ?.....4~Z....~..
	defb 0e7h,07eh,0a2h,000h,018h,03ch,06ah,0dfh,0f7h,0efh,0bbh,07eh,018h,0e7h,07eh,0a5h	; b574  .~...<j....~..~.
	defb 000h,03ch,06ah,0fbh,0efh,0b3h,07eh,0e7h,07eh,0a2h,000h,0a0h,018h,034h,076h,05ah	; b584  .<j...~.~....4vZ
	defb 0efh,0b7h,0bdh,0d7h,07eh,0a0h,018h,0e7h,07eh,0a2h,000h,018h,03ch,06ah,0dfh,0f7h	; b594  ....~...~...<j..
	defb 0efh,0bbh,07eh,018h,0e7h,07eh,0a5h,000h,03ch,06ah,0fbh,0efh,0b3h,07eh,0e7h,07eh	; b5a4  ..~..~..<j...~.~
	defb 0a2h,000h,024h,05eh,0fbh,0ddh,0c9h,090h,0a1h,018h,0a1h,00ch,006h,0f8h,01fh,0a0h	; b5b4  ..$^............
	defb 000h,024h,07ah,0dfh,0dbh,093h,009h,018h,0a1h,030h,060h,01fh,0f8h,0a1h,000h,008h	; b5c4  .$z......0`.....
	defb 03ch,076h,07ah,0dfh,0edh,0b7h,0ddh,072h,0ffh,07eh,0a1h,000h,03ch,056h,0fah,0f5h	; b5d4  <vz....r.~..<V..
	defb 0b5h,0bbh,04eh,07eh,034h,07eh,0bdh,0d6h,051h,038h,0c7h,07ch,0a0h,000h,060h,0f0h	; b5e4  ..N~4~..Q8.|..`.
	defb 0a0h,0b0h,0f2h,0b7h,0bdh,0bbh,0feh,0a0h,0f0h,09fh,0f0h,0a1h,000h,00ch,01eh,0a0h	; b5f4  ................
	defb 016h,05eh,0a0h,0f6h,07eh,0a0h,01eh,0f3h,01eh,0a8h,000h,0a7h,0ffh,0a0h,0fch,0a1h	; b604  .^..~...........
	defb 0f0h,0c0h,080h,0ffh,07fh,0a0h,03fh,00fh,0a1h,007h,0c0h,0a1h,0f0h,0f8h,0a0h,0feh	; b614  ......?.........
	defb 0ffh,0a0h,001h,007h,0a0h,00fh,01fh,07fh,0a1h,0ffh,0a0h,0feh,0a0h,0fch,0a0h,0f8h	; b624  ................
	defb 0a0h,0ffh,07fh,0a0h,03fh,07fh,03fh,01fh,0f8h,0a0h,0fch,0a0h,0feh,0fch,0a0h,0ffh	; b634  ....?.?.........
	defb 01fh,0a1h,03fh,07fh,0a1h,0ffh,0a0h,0f8h,0e0h,0f0h,0e0h,0a0h,0c0h,080h,00fh,01fh	; b644  ..?.............
	defb 0a1h,007h,0a1h,001h,080h,0a0h,0c0h,0a2h,0f0h,0f8h,0a0h,001h,003h,0a1h,007h,00fh	; b654  ................
	defb 01fh,0a3h,0ffh,0feh,0f0h,0c0h,0a3h,0ffh,03fh,00fh,007h,0c0h,0f0h,0fch,0a3h,0ffh	; b664  ........?.......
	defb 003h,00fh,03fh,0a4h,0ffh,0fch,0f0h,0c0h,0a2h,000h,0ffh,03fh,00fh,003h,0a6h,000h	; b674  ..?........?....
	defb 0c0h,0f0h,0fch,0ffh,0a2h,000h,003h,00fh,03fh,0a3h,0ffh,0a6h,000h,0a2h,0ffh,0f0h	; b684  ........?.......
	defb 0e0h,0a1h,0f0h,0e0h,0a0h,0f0h,00fh,007h,0a1h,00fh,007h,0a0h,00fh,000h,080h,000h	; b694  ................
	defb 0a0h,0c0h,080h,0a1h,000h,001h,0a0h,003h,000h,001h,0aah,000h,010h,048h,001h,020h	; b6a4  .............H. 
	defb 0a0h,000h,01ch,03eh,07fh,0ffh,0feh,0ffh,07ch,02ah,000h,01ch,03ch,0a0h,07eh,06eh	; b6b4  ...>....|*..<.~n
	defb 008h,022h,0feh,0fch,0f8h,0a0h,0f0h,0e0h,080h,000h,03fh,01fh,0a0h,00fh,0a0h,007h	; b6c4  ."........?.....
	defb 003h,0a0h,000h,080h,09ch,0d8h,0c0h,0fch,0feh,0ffh,001h,037h,027h,0a0h,003h,0a0h	; b6d4  ...........7'...
	defb 01fh,0a1h,0ffh,0f8h,0feh,0fch,0f4h,0e0h,0f8h,0a0h,0ffh,07fh,01fh,00fh,01fh,0a0h	; b6e4  ................
	defb 00fh,0f0h,0a0h,0f8h,0f0h,0fch,0feh,0a0h,0ffh,01fh,00fh,01fh,0a0h,03fh,01fh,07fh	; b6f4  .............?..
	defb 0ffh,0f0h,0a0h,0c0h,0e0h,0a0h,0c0h,0a0h,080h,0a0h,00fh,003h,007h,0a1h,003h,001h	; b704  ................
	defb 080h,0a0h,0c0h,080h,0e0h,0a0h,0f0h,0e0h,001h,0a0h,003h,001h,007h,00fh,007h,00fh	; b714  ................
	defb 0a2h,0ffh,0f8h,0fch,0f8h,0c0h,0a1h,0ffh,0cfh,00fh,01fh,001h,003h,080h,0f4h,0e0h	; b724  ................
	defb 0fch,0a2h,0ffh,003h,01fh,00fh,09fh,0a2h,0ffh,0feh,0f0h,0f8h,080h,010h,002h,040h	; b734  ...............@
	defb 000h,0ffh,00fh,03fh,033h,080h,008h,021h,0a0h,000h,008h,040h,002h,0e0h,0ech,0fch	; b744  ...?3..!...@....
	defb 0ffh,010h,000h,084h,030h,063h,00fh,03fh,0a2h,0ffh,073h,000h,040h,002h,0a0h,010h	; b754  ....0c.?..s.@...
	defb 000h,042h,000h,073h,0a1h,0ffh,0f0h,0a0h,0e0h,0f0h,0f8h,0f0h,0e0h,0f0h,0a0h,007h	; b764  .B.s............
	defb 00fh,0a0h,01fh,007h,0a0h,00fh,07eh,00ch,041h,008h,020h,0a4h,000h,010h,000h,084h	; b774  ......~.A. .....
	defb 000h,076h,000h,0a0h,080h,000h,080h,0c0h,080h,0a0h,000h,0a0h,001h,000h,001h,003h	; b784  .v..............
	defb 001h,0a8h,000h,020h,002h,008h,000h,040h,002h,010h,0a0h,081h,0c3h,0a3h,0ffh,0a1h	; b794  ... ...@........
	defb 0f8h,0fch,0f8h,0e0h,0a0h,080h,0a0h,007h,003h,0a0h,01fh,00fh,0a0h,001h,080h,0c0h	; b7a4  ................
	defb 0e0h,0a1h,0f0h,0fch,0ffh,0a0h,001h,007h,003h,00fh,03fh,07fh,0ffh,080h,0a0h,0c0h	; b7b4  ..........?.....
	defb 080h,0a0h,000h,0a0h,080h,001h,0a0h,003h,001h,0a0h,000h,0a0h,001h,0ffh,0a0h,03ch	; b7c4  ...............<
	defb 0a9h,000h,020h,076h,0a6h,000h,0ffh,0a0h,087h,0a0h,000h,080h,0f0h,0feh,0a0h,0e1h	; b7d4  .. v............
	defb 0a1h,000h,001h,003h,00fh,0ffh,0a0h,0e0h,000h,080h,0c0h,0a1h,0ffh,0a0h,01fh,000h	; b7e4  ................
	defb 001h,003h,007h,0a0h,0ffh,0f8h,0f0h,0a0h,0e0h,0f0h,0a1h,0ffh,00fh,0a1h,007h,00fh	; b7f4  ................
	defb 01fh,0ffh,0e1h,0c1h,080h,081h,0a1h,003h,000h,0c7h,087h,003h,0c1h,0c0h,0a0h,000h	; b804  ................
	defb 080h,0a1h,0ffh,0c3h,081h,000h,0a0h,001h,0a2h,0ffh,0a0h,0e1h,0c0h,080h,0a2h,001h	; b814  ................
	defb 0a0h,000h,081h,0c3h,0a1h,080h,0a0h,000h,081h,0c3h,0a0h,0ffh,0a0h,0f0h,0a1h,000h	; b824  ................
	defb 080h,0e0h,080h,000h,0a0h,001h,003h,007h,00fh,03fh,0a0h,080h,0a0h,0c0h,0e0h,0f8h	; b834  .........?......
	defb 0a0h,0ffh,087h,007h,0a0h,000h,001h,003h,00fh,0a0h,0ffh,0a0h,0fch,0f0h,0e0h,0c0h	; b844  ................
	defb 0a0h,080h,0ffh,0a0h,03fh,007h,0a0h,003h,0a0h,001h,000h,006h,01eh,0a0h,07eh,01eh	; b854  ....?.........~.
	defb 006h,0a0h,000h,060h,078h,0a0h,07eh,078h,060h,0afh,000h,0a0h,000h,018h,0a0h,03ch	; b864  ...`x.~x`......<
	defb 018h,0a7h,000h,0ffh,0a6h,000h,0fch,0f0h,0c0h,0a0h,080h,0a1h,000h,07fh,01fh,007h	; b874  ................
	defb 0a0h,003h,0a1h,001h,0a0h,000h,0a0h,080h,0c0h,0f0h,0fch,0ffh,0a0h,001h,0a0h,003h	; b884  ................
	defb 007h,01fh,07fh,0a0h,0ffh,0feh,0f8h,0e0h,0c0h,0a1h,080h,0ffh,001h,0a4h,000h,0a0h	; b894  ................
	defb 0ffh,03fh,00fh,007h,0a1h,003h,0a0h,080h,0c0h,0e0h,0f8h,0feh,0a0h,0ffh,0a3h,000h	; b8a4  .?..............
	defb 001h,0a0h,0ffh,0a0h,003h,007h,00fh,03fh,0a3h,0ffh,0fch,0f0h,0a0h,0e0h,0a0h,0c0h	; b8b4  .......?........
	defb 0a0h,0ffh,0a4h,000h,0a0h,0ffh,07fh,01fh,0a0h,00fh,0a0h,007h,0c0h,0a0h,0e0h,0f0h	; b8c4  ................
	defb 0fch,0a1h,0ffh,0a3h,000h,0a1h,0ffh,007h,0a0h,00fh,01fh,07fh,0a1h,0ffh,000h,040h	; b8d4  ...............@
	defb 0e0h,040h,0e0h,0a2h,000h,002h,007h,002h,007h,0a9h,000h,0fch,0a3h,0f8h,0a3h,0f0h	; b8e4  .@..............
	defb 0a3h,0e0h,0ffh,0feh,0a0h,0fch,0a0h,0f8h,0a0h,0f0h,0a0h,0e0h,0a0h,0c0h,0a0h,080h	; b8f4  ................
	defb 0a0h,000h,0a1h,0e0h,0a1h,0f0h,0a1h,0f8h,0a1h,0fch,0a1h,0feh,0ffh,03fh,0a3h,01fh	; b904  .............?..
	defb 0a3h,00fh,0a3h,007h,0ffh,07fh,0a0h,03fh,0a0h,01fh,0a0h,00fh,0a0h,007h,0a0h,003h	; b914  .......?........
	defb 0a0h,001h,0a0h,000h,0a1h,007h,0a1h,00fh,0a1h,01fh,0a1h,03fh,0a1h,07fh,0ffh,003h	; b924  ...........?....
	defb 00fh,03fh,0a0h,0ffh,049h,0a0h,07fh,0c0h,0f0h,0fch,0a0h,0ffh,092h,0a0h,0feh,0a0h	; b934  .?..I...........
	defb 001h,007h,0a0h,00fh,03fh,0a0h,07fh,080h,0a0h,0c0h,0f0h,0f8h,0a0h,0fch,0feh,0a0h	; b944  ....?...........
	defb 07fh,0a0h,03fh,00fh,0a0h,007h,001h,0feh,0a0h,0fch,0a0h,0f0h,0c0h,080h,0a1h,000h	; b954  ..?.............
	defb 001h,000h,001h,003h,001h,0a1h,000h,080h,000h,080h,0c0h,080h,000h	; b964  .............

; ----------------------------------------------------------------------
; DATOS patrones_rle_1: Un tercio de tabla de patrones (2048 bytes) comprimido
;   en parejas; encaja sin hueco con las tablas vecinas
;   0xb971..0xbb6f  (510 bytes)
DATA_patrones_rle_1:
	defb 000h,004h,0f1h,0f1h,000h,030h,031h,021h,0b3h,0f2h,0f3h,0f2h,0e3h,092h,051h,012h	; b971  .....01!......Q.
	defb 000h,004h,084h,084h,0f4h,0f4h,0b4h,000h,002h,0f4h,0f4h,0f4h,000h,040h,0c3h,0c2h	; b981  .............@..
	defb 000h,004h,0fch,0f1h,000h,006h,0d1h,0d1h,0b1h,091h,091h,0b1h,0b1h,091h,091h,0b1h	; b991  ................
	defb 000h,002h,0d1h,0d1h,000h,00eh,0ach,0a1h,0a1h,000h,003h,0a1h,0ach,0a1h,0a1h,000h	; b9a1  ................
	defb 003h,0a1h,0ach,0a1h,0a1h,000h,015h,0a1h,0ach,0a1h,08ch,081h,000h,002h,089h,089h	; b9b1  ................
	defb 08ch,081h,000h,0b0h,0fch,0f1h,000h,010h,081h,081h,000h,003h,0c3h,0c3h,000h,002h	; b9c1  ................
	defb 0c1h,0c1h,0c3h,063h,063h,016h,013h,000h,003h,0c3h,0c3h,0c3h,000h,002h,0c1h,0c1h	; b9d1  ...cc...........
	defb 0c3h,063h,016h,013h,000h,004h,0c3h,0c3h,0c3h,0c1h,0c1h,0c1h,0c3h,016h,013h,000h	; b9e1  .c..............
	defb 002h,0c3h,0c3h,000h,002h,0c2h,0c3h,0c2h,000h,002h,0c1h,0c1h,0c3h,062h,063h,016h	; b9f1  .............bc.
	defb 013h,000h,003h,0c2h,0c3h,0c2h,000h,002h,0c1h,0c1h,0c3h,062h,016h,012h,000h,004h	; ba01  ...........b....
	defb 0c3h,0c2h,0c3h,0c1h,0c1h,0c1h,0c3h,016h,013h,000h,003h,0c2h,0c3h,0c1h,0c1h,0c2h	; ba11  ................
	defb 000h,004h,063h,062h,016h,012h,000h,002h,0c3h,0c2h,0c1h,0c1h,0c3h,000h,003h,062h	; ba21  ..cb...........b
	defb 063h,016h,013h,0c2h,000h,004h,0cbh,0cbh,0c1h,0c1h,0c1h,01bh,01bh,000h,003h,0cbh	; ba31  c...............
	defb 0cbh,0cbh,0c1h,0c1h,0c1h,01bh,0cbh,0cbh,0c1h,0c1h,0c1h,0cbh,016h,01bh,000h,004h	; ba41  ................
	defb 0cbh,0cbh,0c3h,0c3h,0cbh,0cbh,0cbh,01ch,01bh,000h,006h,0cbh,0cbh,0cbh,01ch,01bh	; ba51  ................
	defb 0cbh,0cbh,000h,004h,033h,033h,000h,06ch,033h,023h,000h,004h,074h,074h,000h,004h	; ba61  ....33.l3#..tt..
	defb 0f4h,0f4h,000h,003h,034h,024h,03fh,0f4h,000h,002h,034h,024h,034h,02fh,0f4h,0f4h	; ba71  ....4$?...4$4/..
	defb 000h,042h,034h,024h,000h,002h,0f4h,0f4h,000h,002h,034h,024h,000h,004h,0f4h,0f4h	; ba81  .B4$......4$....
	defb 000h,002h,034h,024h,0f4h,0f4h,0f4h,000h,004h,024h,034h,024h,000h,004h,0f4h,0f4h	; ba91  ..4$.....$4$....
	defb 000h,00bh,034h,024h,000h,006h,0f4h,0f4h,0f4h,000h,008h,024h,034h,024h,000h,004h	; baa1  ..4$.......$4$..
	defb 03bh,03bh,000h,004h,0abh,0abh,000h,004h,03bh,02bh,031h,000h,003h,02bh,03bh,02bh	; bab1  ;;......;+1..+;+
	defb 031h,000h,014h,02bh,03bh,021h,01bh,000h,006h,02bh,03bh,02bh,031h,000h,004h,02bh	; bac1  1..+;!...+;+1..+
	defb 03bh,021h,01bh,000h,002h,02bh,03bh,02bh,031h,01bh,000h,003h,03bh,02bh,03bh,021h	; bad1  ;!...+;+1...;+;!
	defb 01bh,000h,003h,02bh,03bh,021h,01bh,000h,003h,02bh,03bh,021h,000h,003h,03bh,02bh	; bae1  ...+;!...+;!..;+
	defb 03bh,021h,000h,003h,03bh,02bh,031h,000h,002h,02bh,03bh,02bh,01bh,02bh,031h,02bh	; baf1  ;!..;+1..+;+.+1+
	defb 03bh,02bh,01bh,000h,003h,02bh,03bh,021h,01bh,000h,003h,02bh,03bh,02bh,031h,000h	; bb01  ;+...+;!...+;+1.
	defb 003h,02bh,03bh,01bh,000h,003h,03bh,02bh,01bh,000h,003h,02bh,03bh,021h,01bh,000h	; bb11  .+;...;+...+;!..
	defb 002h,02bh,03bh,02bh,01bh,000h,007h,02bh,03bh,02bh,031h,01bh,000h,003h,03bh,02bh	; bb21  .+;+...+;+1...;+
	defb 03bh,021h,000h,003h,03bh,02bh,03bh,021h,000h,003h,03bh,02bh,000h,010h,094h,094h	; bb31  ;!..;+;!..;+....
	defb 000h,004h,01ch,01ch,000h,048h,03ch,02ch,03ch,0ach,0ach,0ach,01ch,000h,002h,02ch	; bb41  .....H<,<......,
	defb 03ch,0ach,0ach,0ach,01ch,000h,035h,02ch,03ch,02ch,000h,002h,083h,082h,071h,0b1h	; bb51  <.....5,<,....q.
	defb 0b1h,0b1h,000h,002h,083h,082h,071h,0b1h,0b1h,0b1h,000h,018h,0c3h,0c2h	; bb61  ......q.......

; ----------------------------------------------------------------------
; DATOS patrones_rle_2: 408 bytes de patrones (VRAM 0x1168-0x1300) comprimidos
;   por rachas; encaja sin hueco con las tablas vecinas
;   0xbb6f..0xbca9  (314 bytes)
DATA_patrones_rle_2:
	defb 0a0h,000h,001h,002h,00ch,010h,060h,080h,000h,0c0h,0e0h,060h,0a2h,000h,003h,01ch	; bb6f  ......`....`....
	defb 018h,01ch,00ch,0a0h,006h,003h,03ch,07eh,0feh,0ffh,0c7h,0c3h,0e7h,018h,003h,001h	; bb7f  ......<~........
	defb 0a4h,000h,0a0h,0fch,01ch,06ch,0a2h,03ch,03eh,0a0h,07fh,0a0h,02ch,0a2h,06ch,0cch	; bb8f  .....l.<>...,.l.
	defb 0a0h,0c6h,0a0h,0c3h,0a0h,0c7h,0a3h,000h,060h,0e0h,0c0h,0a0h,080h,0a2h,040h,0a2h	; bb9f  ........`.....@.
	defb 020h,0a0h,010h,019h,0a0h,01fh,000h,03ch,07eh,0feh,0bah,0f6h,0eeh,0deh,0a0h,03eh	; bbaf   ......<~......>
	defb 0a0h,07fh,0a1h,036h,0a0h,066h,0a0h,063h,0a4h,0c3h,03ch,0a0h,07eh,0a0h,0ffh,0c3h	; bbbf  ...6.f.c..<.~...
	defb 0e7h,018h,03eh,07dh,07fh,05eh,03dh,02dh,01fh,017h,03fh,07bh,07fh,0a2h,01bh,033h	; bbcf  ..>}.^=-..?{...3
	defb 000h,0a3h,080h,0a2h,040h,0a1h,020h,038h,098h,080h,0a0h,000h,0a0h,006h,002h,004h	; bbdf  ....@. 8........
	defb 0a0h,008h,03ch,07eh,07fh,0ffh,0fbh,0e3h,0e7h,018h,0a4h,000h,001h,003h,010h,0a0h	; bbef  ..<~............
	defb 020h,040h,0a0h,080h,0a0h,000h,03eh,03fh,027h,038h,0a2h,01fh,0f7h,09fh,0f8h,0e0h	; bbff   @....>?'8......
	defb 0a1h,000h,080h,03fh,0a0h,07fh,0a3h,00dh,0a0h,0c0h,0a4h,080h,00dh,0a0h,01bh,033h	; bc0f  ...?...........3
	defb 073h,0e3h,0a0h,0c3h,0a4h,000h,0a0h,080h,000h,01ch,01bh,0a5h,000h,080h,070h,00eh	; bc1f  s.............p.
	defb 001h,0a5h,000h,0f0h,0a0h,078h,03ch,07eh,07fh,0ffh,0fdh,0f1h,0f3h,00dh,078h,0a1h	; bc2f  .....x<~......x.
	defb 068h,0e8h,0d0h,0e0h,080h,0a0h,01fh,01eh,0a0h,01fh,0a0h,00fh,01fh,003h,0a1h,007h	; bc3f  h...............
	defb 002h,0a0h,005h,008h,01eh,03fh,07fh,0ffh,0f9h,0e1h,0f3h,0edh,0a3h,000h,0a1h,080h	; bc4f  .....?..........
	defb 0a0h,008h,0a2h,010h,0a0h,020h,07fh,03fh,01fh,00fh,0a0h,007h,00fh,01fh,080h,0a4h	; bc5f  ..... .?........
	defb 000h,0e0h,020h,030h,038h,018h,0a2h,000h,03fh,0fch,0f8h,0a2h,00dh,01bh,0c0h,080h	; bc6f  .. 08...?.......
	defb 0a4h,000h,01bh,033h,0a0h,063h,0a2h,0c3h,07eh,0a1h,0ffh,0dfh,0dbh,06ah,036h,03ah	; bc7f  ...3.c..~....j6:
	defb 077h,07fh,0a0h,076h,0a1h,0b6h,0a1h,001h,0a0h,002h,0a0h,006h,000h,060h,0ech,08eh	; bc8f  w..v.........`..
	defb 0a0h,0b2h,0a1h,054h,0a0h,0feh,0a9h,0beh,0a1h,0feh	; bc9f  ...T......

; ----------------------------------------------------------------------
; DATOS colores_rle: 408 bytes comprimidos en parejas hacia VRAM 0x3168-0x3300
;   (+0x2000 sobre el anterior): la tabla de color que le toca a
;   patrones_rle_2, cargada tambien desde 0x9A92
;   0xbca9..0xbdab  (258 bytes)
DATA_colores_rle:
	defb 000h,008h,0f4h,0f4h,0f4h,000h,003h,0b4h,0b4h,0b4h,000h,002h,0d4h,0d4h,0dbh,0dbh	; bca9  ................
	defb 0dbh,000h,004h,0b4h,0b4h,0b4h,000h,003h,084h,084h,084h,000h,002h,074h,074h,000h	; bcb9  .............tt.
	defb 002h,0a4h,0a4h,0a4h,000h,003h,0b4h,0b4h,064h,064h,000h,00ah,0f4h,0f4h,000h,002h	; bcc9  ........dd......
	defb 0b4h,0b4h,000h,003h,084h,084h,084h,000h,002h,074h,074h,000h,005h,0b4h,0b4h,0b4h	; bcd9  .........tt.....
	defb 064h,064h,000h,002h,0d4h,0d4h,0d4h,0dbh,0dbh,0b4h,000h,003h,084h,084h,084h,000h	; bce9  dd..............
	defb 002h,074h,074h,000h,004h,0b4h,0b4h,000h,005h,0f4h,0f4h,0f4h,064h,064h,000h,004h	; bcf9  .tt.........dd..
	defb 0f4h,0f4h,000h,002h,0d4h,0d4h,0dbh,0dbh,0dbh,000h,004h,0b4h,0b4h,0b4h,000h,004h	; bd09  ................
	defb 0f4h,0f4h,000h,003h,084h,084h,084h,074h,000h,003h,0b4h,0b4h,0b4h,000h,002h,074h	; bd19  .......t.......t
	defb 074h,000h,002h,0b4h,0b4h,0b4h,074h,074h,074h,000h,005h,0b4h,0b4h,0b4h,064h,064h	; bd29  t.....ttt.....dd
	defb 000h,003h,0b4h,0b4h,084h,084h,000h,008h,0f4h,0f4h,000h,004h,0b4h,0b4h,000h,002h	; bd39  ................
	defb 0d4h,0d4h,0dbh,0dbh,0dbh,000h,004h,0b4h,0b4h,0b4h,000h,003h,084h,084h,084h,074h	; bd49  ...............t
	defb 000h,003h,0b4h,0b4h,0b4h,0f4h,0d4h,0d4h,0d4h,000h,002h,0dbh,0dbh,0b4h,000h,004h	; bd59  ................
	defb 084h,084h,000h,004h,0f4h,0f4h,000h,003h,084h,084h,084h,074h,000h,003h,084h,084h	; bd69  ...........t....
	defb 084h,074h,000h,004h,0f4h,0f4h,074h,07fh,07fh,000h,002h,0b4h,0b4h,0b4h,074h,054h	; bd79  .t....t.......tT
	defb 0a4h,000h,005h,0b4h,0b4h,0b4h,064h,064h,000h,004h,084h,084h,074h,074h,074h,000h	; bd89  ......dd....ttt.
	defb 002h,0b4h,0b4h,0b4h,000h,008h,0f4h,0f4h,094h,094h,000h,005h,0b4h,0b4h,0b4h,064h	; bd99  ...............d
	defb 064h,064h	; bda9

; ----------------------------------------------------------------------
; DATOS rotulo_patron: Los catorce tiles del rotulo HOLE IN ONE (112 bytes a
;   VRAM 0x0080 de cada tercio) comprimidos por rachas; cargada por 0x9533. Se
;   queda ocho bytes corta y el descompresor los completa leyendo la tabla
;   siguiente
;   0xbdab..0xbddb  (48 bytes)
DATA_rotulo_patron:
	defb 03fh,07fh,0afh,0ffh,0a0h,07fh,03fh,01fh,0a0h,007h,01fh,03fh,0a0h,07fh,0a1h,0ffh	; bdab  ?.....?....?....
	defb 0a6h,000h,0c0h,0f0h,0f8h,0a0h,0fch,0ach,0feh,0a0h,0fch,0f8h,0f0h,0c0h,000h,0c0h	; bdbb  ................
	defb 0e0h,0f0h,0f8h,0fch,0feh,0a8h,0ffh,07fh,03fh,01fh,00fh,007h,003h,001h,0aeh,000h	; bdcb  ........?.......

; ----------------------------------------------------------------------
; DATOS rotulo_color: El color de esos catorce tiles (112 bytes a VRAM 0x2080
;   de cada tercio) comprimido en parejas; cargada por 0x954A. Tambien se
;   queda ocho bytes corta, y los completa con el principio del codigo de
;   0xBE0D
;   0xbddb..0xbe0d  (50 bytes)
DATA_rotulo_color:
	defb 000h,004h,0f2h,0e2h,000h,004h,0f1h,0e1h,000h,004h,0f8h,0e8h,000h,004h,0fch,0e1h	; bddb  ................
	defb 000h,004h,0f6h,0f6h,000h,003h,0fch,0e1h,000h,007h,0f1h,0e1h,000h,002h,0f8h,0e8h	; bdeb  ................
	defb 000h,004h,0fch,0e1h,000h,004h,081h,081h,000h,004h,0fch,0e1h,000h,007h,0f9h,0f9h	; bdfb  ................
	defb 0f9h,0f1h	; be0b

; ======================================================================
; CODIGO 0xbe0d..0xbe3b  (46 bytes)
; ======================================================================


arranca_el_psg:		; Deja el reproductor en reposo: ninguna pista sonando
	xor a			;be0d   ; inicializa el reproductor de PSG: ninguna pista sonando
	ld (0e431h),a		;be0e   ; la cuenta atras de nota, a cero
	dec a			;be11
	ld (0e42ch),a		;be12   ; sin pista sonando
	ld (0e432h),a		;be15   ; ni envolvente pendiente
	ret			;be18
suena_la_pista:		; Elige pista por indice, la dobla y lee su puntero en la tabla de 0xBE3B
	ld e,a			;be19   ; elige pista de PSG por indice, dobla y lee su puntero en 0xBE3B
	ld a,e			;be1a
	ld (0e42ch),a		;be1b   ; marca que hay pista
	add a,a			;be1e   ; indice doblado: la tabla de 0xBE3B es de punteros
	ld b,000h		;be1f
	ld c,a			;be21
	ld hl,0be3bh		;be22
	add hl,bc			;be25
	ld e,(hl)			;be26
	inc hl			;be27
	ld d,(hl)			;be28
	di			;be29
	ld (0e42dh),de		;be2a   ; guarda el puntero de la pista y el inicio de pila de retorno
	ld hl,0e451h		;be2e
	ld (0e42fh),hl		;be31
	ld a,001h		;be34
	ld (0e431h),a		;be36   ; marca la pista como sonando
	ei			;be39
	ret			;be3a

; ----------------------------------------------------------------------
; DATOS tabla_pistas: Ocho punteros de 16 bits a las pistas de PSG, indexados
;   por 0xBE19
;   0xbe3b..0xbe4b  (16 bytes)
DATA_tabla_pistas:
	defw 0bfeeh,0bff6h,0bf40h,0bfceh	; be3b  -> DATA_pista_0 DATA_pista_1 DATA_pista_2 DATA_pista_3
	defw 0bfb2h,0bfc0h,0bfe2h,0bfdch	; be43  -> DATA_pista_4 DATA_pista_5 DATA_pista_6 DATA_pista_7

; ======================================================================
; CODIGO 0xbe4b..0xbef5  (170 bytes)
; ======================================================================


avanza_el_sonido:		; El paso de cada cuadro; si no hay pista sonando, no hace nada
	ld hl,0e431h		;be4b
	ld a,(hl)			;be4e   ; si la pista no esta sonando, no hace nada este fotograma
	and a			;be4f
	jr nz,cuenta_atras_de_la_nota		;be50
	ld a,0ffh		;be52
	ld (0e42ch),a		;be54
	ret			;be57
cuenta_atras_de_la_nota:		; Solo lee el byte siguiente cuando la cuenta llega a cero
	dec (hl)			;be58   ; cuenta atras de fotogramas; solo sigue cuando llega a cero
	ret nz			;be59
	ld hl,(0e42dh)		;be5a   ; por donde iba la pista
	ld ix,(0e42fh)		;be5d   ; y la pila propia de la pista, para las llamadas del 0x34
lee_un_byte_de_pista:		; Los dos bits altos dicen si el byte es nota o evento de control
	ld a,(hl)			;be61
	and 0c0h		;be62   ; los dos bits altos dicen si el byte es nota o evento de control
	jr z,evento_o_registro		;be64   ; a cero es un evento de control; si no, es una nota
	rlca			;be66   ; saca el numero de registro PSG de los dos bits altos
	rlca			;be67
	dec a			;be68   ; menos uno: quedan los canales 0, 1 y 2 del PSG
	add a,a			;be69
	push af			;be6a
	ld a,(hl)			;be6b
	and 03fh		;be6c   ; los seis bits bajos son el indice de nota (x2, tabla en 0xBEF5)
	add a,a			;be6e
	exx			;be6f
	ld b,000h		;be70
	ld c,a			;be72
	ld hl,0bef5h		;be73
	add hl,bc			;be76
	ld e,(hl)			;be77
	pop af			;be78
	call 00093h		;be79   ; BIOS WRTPSG - Writes data to PSG-register | escribe el byte bajo del periodo de tono
	inc a			;be7c   ; y el gordo al siguiente
	inc hl			;be7d
	ld e,(hl)			;be7e
	call 00093h		;be7f   ; BIOS WRTPSG - Writes data to PSG-register | y el byte alto, en el registro siguiente
	exx			;be82
	inc hl			;be83
	jr lee_un_byte_de_pista		;be84
evento_o_registro:		; El bit 5 separa la escritura suelta de los comandos especiales
	ld a,(hl)			;be86   ; bit 5 distingue escritura suelta de comandos especiales
	and 020h		;be87
	jr nz,reparte_el_evento		;be89   ; el bit 5 separa la escritura suelta de los comandos
	ld a,(hl)			;be8b
guarda_el_estado_de_la_pista:		; Deja la nueva cuenta atras y por donde iba la pista
	ld (0e431h),a		;be8c   ; guarda la nueva cuenta atras y la posicion en la pista
	inc hl			;be8f
	ld (0e42dh),hl		;be90   ; por donde se queda la pista
	ld (0e42fh),ix		;be93
	ld a,(0e432h)		;be97   ; y la envolvente pendiente, si la hay
	and a			;be9a
	ld e,a			;be9b
	ld a,00dh		;be9c   ; registro 13 (envolvente) solo si el signo de (0xE432) lo permite
	call p,00093h		;be9e   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;bea1
reparte_el_evento:		; El bit 4 separa escribir un registro de los comandos 0x2D, 0x34, 0x35 y 0x3D
	ld a,(hl)			;bea2
	bit 4,a		;bea3   ; bit 4 distingue escritura de registro de los comandos 0x2D/0x34/0x35/0x3D
	jr nz,comando_parada		;bea5   ; el bit 4 separa escribir un registro de los comandos
	inc hl			;bea7
	cp 02dh		;bea8
	jr z,guarda_la_envolvente		;beaa
	and 00fh		;beac   ; escritura suelta: registro = nibble bajo, dato el byte siguiente
	ld e,(hl)			;beae
	call 00093h		;beaf   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;beb2
	jr lee_un_byte_de_pista		;beb3
guarda_la_envolvente:		; Apunta la forma de envolvente para la proxima nota que la pida
	ld a,(hl)			;beb5
	ld (0e432h),a		;beb6   ; guarda la forma de envolvente para la proxima nota que la use
	inc hl			;beb9
	jr lee_un_byte_de_pista		;beba
comando_parada:		; El 0x3D silencia el mezclador y para la pista
	cp 03dh		;bebc   ; 0x3D: silencia el mezclador (registro 7) y para la pista
	jr nz,comando_llamada		;bebe
	ld e,0bfh		;bec0   ; 0x3D calla el mezclador
	ld a,007h		;bec2
	call 00093h		;bec4   ; BIOS WRTPSG - Writes data to PSG-register
	xor a			;bec7
	jr guarda_el_estado_de_la_pista		;bec8
comando_llamada:		; El 0x34 salta a otro trozo guardando el retorno en su propia pila, con IX
	cp 034h		;beca   ; 0x34: "llamada" dentro de la pista, guarda el retorno en la pila de IX
	jr nz,comando_retorno		;becc
	inc hl			;bece
	ld e,(hl)			;becf
	inc hl			;bed0   ; 0x34 es una llamada: IX es la pila de la pista
	ld d,(hl)			;bed1
	inc hl			;bed2
	ld (ix-001h),h		;bed3   ; guarda el retorno en la pila propia de IX antes de saltar
	ld (ix-002h),l		;bed6
	dec ix		;bed9
	dec ix		;bedb
	ex de,hl			;bedd
	jp lee_un_byte_de_pista		;bede
comando_retorno:		; El 0x35 vuelve de esa llamada
	cp 035h		;bee1   ; 0x35: "retorno" de esa llamada
	jr nz,sigue_la_pista		;bee3
	inc ix		;bee5   ; y 0x35 la vuelta
	inc ix		;bee7
	ld h,(ix-001h)		;bee9
	ld l,(ix-002h)		;beec
	jp lee_un_byte_de_pista		;beef
sigue_la_pista:		; Y se vuelve al bucle de la pista
	jp lee_un_byte_de_pista		;bef2

; ----------------------------------------------------------------------
; DATOS tabla_tonos: Periodos de tono del PSG para 37 notas (indice 0-36),
;   pareja fina+gorda por nota
;   0xbef5..0xbf40  (75 bytes)
DATA_tabla_tonos:
	defw 0007eh,0008eh,000a0h,000a9h	; bef5
	defw 000beh,00501h,000c9h,00475h	; befd
	defw 000d5h,003f1h,003c0h,0038ah	; bf05
	defw 00357h,00327h,002f9h,002cfh	; bf0d
	defw 002a6h,00280h,0025ch,0023ah	; bf15
	defw 0021ah,001f8h,001e0h,001c5h	; bf1d
	defw 001abh,00193h,0017ch,00167h	; bf25
	defw 00153h,00140h,0012eh,0011dh	; bf2d
	defw 0010dh,000fch,000f0h,000e2h	; bf35
	defw 00000h	; bf3d
	defb 03dh	; bf3f

; ----------------------------------------------------------------------
; DATOS pista_2: Pista de PSG numero 2 de 8 (la mas larga, 114 bytes); termina
;   con un 0x3Dh de PARADA en 0xBFB0 y un byte de relleno
;   0xbf40..0xbfb2  (114 bytes)
DATA_pista_2:
	defb 027h,0b8h,028h,010h,029h,010h,02ah,010h,02ch,010h,02dh,000h,061h,09dh,0c5h,00ah	; bf40  '.(.).*.,.-.a...
	defb 062h,09fh,0d1h,00ah,048h,0a1h,0c5h,00ah,042h,088h,0d1h,014h,048h,0a1h,0d1h,00ah	; bf50  b...H...B...H...
	defb 044h,0a2h,0c9h,00ah,043h,088h,0d5h,00ah,042h,084h,0cah,00ah,041h,083h,0d6h,00ah	; bf60  D...C...B...A...
	defb 040h,084h,0cah,00ah,041h,086h,0d5h,014h,043h,086h,0d5h,00ah,046h,09fh,0d0h,00ah	; bf70  @...A...C...F...
	defb 05fh,099h,0d5h,00ah,061h,09dh,0ceh,00ah,062h,0dah,00ah,048h,0cdh,00ah,044h,0d9h	; bf80  _...a...b..H..D.
	defb 00ah,048h,0a1h,0cch,00ah,044h,09dh,0d5h,00ah,043h,0a1h,0d8h,00ah,042h,0ddh,00ah	; bf90  .H...D...C...B..
	defb 041h,0a2h,0d3h,00ah,044h,09dh,0c7h,00ah,043h,0a2h,0cch,00ah,042h,0a1h,0d1h,014h	; bfa0  A...D...C...B...
	defb 03dh,03dh	; bfb0

; ----------------------------------------------------------------------
; DATOS pista_4: Pista de PSG numero 4 de 8; termina con un 0x3Dh de PARADA en
;   0xBFBF
;   0xbfb2..0xbfc0  (14 bytes)
DATA_pista_4:
	defb 027h,0beh,028h,010h,02ch,00ah,02dh,000h,048h,00ah,005h,005h,010h,03dh	; bfb2  '.(.,.-.H....=

; ----------------------------------------------------------------------
; DATOS pista_5: Pista de PSG numero 5 de 8; sin PARADA propia, pegada a la
;   pista 3
;   0xbfc0..0xbfce  (14 bytes)
DATA_pista_5:
	defb 027h,0aeh,028h,00fh,029h,010h,02ch,012h,02dh,000h,064h,026h,007h,000h	; bfc0  '.(.).,.-.d&..

; ----------------------------------------------------------------------
; DATOS pista_3: Pista de PSG numero 3 de 8; sin PARADA propia, pegada a la
;   pista 7
;   0xbfce..0xbfdc  (14 bytes)
DATA_pista_3:
	defb 027h,0aeh,029h,010h,028h,00dh,064h,026h,010h,02ch,00ah,02dh,00dh,000h	; bfce  '.).(.d&.,.-..

; ----------------------------------------------------------------------
; DATOS pista_7: Pista de PSG numero 7 de 8, la mas corta (6 bytes); sin
;   PARADA propia, pegada a la pista 6
;   0xbfdc..0xbfe2  (6 bytes)
DATA_pista_7:
	defb 02ch,032h,064h,02dh,000h,000h	; bfdc

; ----------------------------------------------------------------------
; DATOS pista_6: Pista de PSG numero 6 de 8; sin PARADA propia, pegada a la
;   pista 0
;   0xbfe2..0xbfee  (12 bytes)
DATA_pista_6:
	defb 027h,0b7h,028h,010h,026h,002h,02ch,019h,064h,02dh,000h,000h	; bfe2  '.(.&.,.d-..

; ----------------------------------------------------------------------
; DATOS pista_0: Pista de PSG numero 0 de 8; sin PARADA propia, pegada a la
;   pista 1
;   0xbfee..0xbff6  (8 bytes)
DATA_pista_0:
	defb 064h,02ch,004h,026h,01bh,02dh,000h,000h	; bfee  d,.&.-..

; ----------------------------------------------------------------------
; DATOS pista_1: Pista de PSG numero 1 de 8, la ultima; sin PARADA propia,
;   llega hasta el final del cartucho
;   0xbff6..0xc000  (10 bytes)
DATA_pista_1:
	defb 027h,0bdh,02ch,00ah,029h,010h,02dh,000h,089h,000h	; bff6  '.,.).-...
