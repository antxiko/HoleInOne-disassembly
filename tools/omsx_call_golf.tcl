# omsx_call_golf.tcl - Demuestra CALL GOLF con un campo que NO esta en la ROM.
#
# El issue #2 de theNestruo dice para que sirve la cabecera AB con STATEMENT:
# arrancar con una tecla pulsada para que el juego no empiece, cargar un campo
# en RAM con BLOAD"CAS:", y llamar a CALL GOLF, que se salta el codigo que hace
# que una direccion de RAM apunte al campo de la ROM.
#
# El listado le da la razon: `init` (0x8028) mira la fila 7 del teclado y sale
# si esta pulsada la tecla del bit 2; luego escribe 0x9C33 en (0xE000) y 0x99DD
# en (0xE002). STATEMENT (0x8010) compara la sentencia contra "GOLF" y, si
# coincide, hace `jr $+33` a 0x8041, o sea DETRAS de esas dos escrituras. Y
# `hoyo_normal` (0x9871) lee la tabla de hoyos de (0xE000), no de 0x9C33.
#
# Aqui se prueba de verdad, sin deducir: se arranca con la tecla pulsada, se
# deja un campo propio en RAM -lo que haria el BLOAD-, se apunta (0xE000) ahi y
# se teclea CALL GOLF en el BASIC. Si sale el campo nuevo, la cadena entera
# funciona.
#
#   HG_CAMPO=<fichero.bin> openmsx -machine Philips_NMS_8250 \
#       -cart holeinone.rom -script tools/omsx_call_golf.tcl
proc opcion {n d} { global env ; if {[info exists env($n)]} { return $env($n) } ; return $d }
set ::SALIDA [opcion HG_SALIDA "C:/Users/Antxiko/Documents/DES_ASM/desensamblados/HOLEINONE_DISAM/work/omsx/callgolf"]
set ::CAMPO  [opcion HG_CAMPO ""]
set ::BASE   [expr {[opcion HG_BASE 0xC000]}]
set ::PASO   [opcion HG_PASO "todo"]
file mkdir $::SALIDA
set ::apuntes {}
proc apunta {t} { lappend ::apuntes $t ; puts $t }

# La tecla: fila 7 bit 2. Se mantiene pulsada durante todo el arranque, que es
# cuando la BIOS llama al INIT del cartucho.
keymatrixdown 7 0x04

proc suelta_tecla {} {
    keymatrixup 7 0x04
    apunta "tecla de la fila 7 bit 2 soltada"
    after time 1.0 mira_si_arranco
}

proc mira_si_arranco {} {
    # Si el juego hubiera arrancado, (0xE000) valdria 0x9C33 y (0xE004) 1.
    set p [expr {[debug read memory 0xE000] | ([debug read memory 0xE001] << 8)}]
    apunta [format "tras el arranque con la tecla pulsada: (0xE000) = 0x%04X" $p]
    if {$p == 0x9C33} {
        apunta "  -> el cartucho SI arranco: la tecla no lo evito"
    } else {
        apunta "  -> el cartucho NO arranco (no ha escrito el puntero)"
    }
    screenshot -raw "$::SALIDA/1-arranque-con-tecla.png"
    after time 1.0 mete_el_campo
}

proc mete_el_campo {} {
    if {$::CAMPO eq ""} { apunta "sin campo que cargar" ; after time 1.0 llama ; return }
    set f [open $::CAMPO rb]
    set d [read $f]
    close $f
    set n [string length $d]
    for {set i 0} {$i < $n} {incr i} {
        debug write memory [expr {$::BASE + $i}] \
            [scan [string index $d $i] %c]
    }
    apunta [format "campo de %d bytes puesto en 0x%04X (esto es lo que haria el BLOAD)" $n $::BASE]
    # y el puntero, que es justo lo que CALL GOLF NO va a pisar
    debug write memory 0xE000 [expr {$::BASE & 0xFF}]
    debug write memory 0xE001 [expr {($::BASE >> 8) & 0xFF}]
    apunta [format "(0xE000) apuntado a 0x%04X" $::BASE]
    after time 0.5 llama
}

proc llama {} {
    apunta "tecleando CALL GOLF"
    type "CALL GOLF\r"
    after time 6.0 muestrea
}

# Tras CALL GOLF viene el titulo y luego la exhibicion, que dibuja los
# dieciocho hoyos ella sola. Se muestrean las 480 celdas del campo cada dos
# segundos: si el cartucho esta leyendo el campo de RAM, alguna muestra tiene
# que salir clavada a uno de los dieciocho hoyos generados.
set ::muestra 0
proc muestrea {} {
    incr ::muestra
    set f [open [format "%s/rejilla-%02d.txt" $::SALIDA $::muestra] w]
    for {set fila 0} {$fila < 24} {incr fila} {
        set l {}
        for {set col 0} {$col < 20} {incr col} {
            lappend l [format %02X [debug read "VRAM" \
                [expr {0x1800 + $fila * 32 + 11 + $col}]]]
        }
        puts $f [join $l " "]
    }
    close $f
    # Las muestras pares de la exhibicion caen con el hoyo ya dibujado entero
    if {$::muestra == 6 || $::muestra == 9 || $::muestra == 12} {
        screenshot -raw [format "%s/3-exhibicion-%02d.png" $::SALIDA $::muestra]
    }
    if {$::muestra >= 14} { remata } else { after time 2.0 muestrea }
}

proc remata {} {
    set p [expr {[debug read memory 0xE000] | ([debug read memory 0xE001] << 8)}]
    apunta [format "tras CALL GOLF: (0xE000) = 0x%04X" $p]
    if {$p == 0x9C33} {
        apunta "  -> CALL GOLF PISO el puntero: el truco no funcionaria"
    } else {
        apunta "  -> el puntero SIGUE en RAM: CALL GOLF se salto esas dos escrituras"
    }
    screenshot -raw "$::SALIDA/2-tras-call-golf.png"
    # y la VRAM, para poder comparar el campo dibujado contra el que se cargo
    set f [open "$::SALIDA/vram.bin" wb]
    set v ""
    for {set i 0} {$i < 0x4000} {incr i} { append v [binary format c [debug read "VRAM" $i]] }
    puts -nonewline $f $v
    close $f
    set f [open "$::SALIDA/informe.txt" w]
    foreach a $::apuntes { puts $f $a }
    close $f
    exit
}

after time 3.0 suelta_tecla
after realtime 180 { catch {remata} ; exit }
