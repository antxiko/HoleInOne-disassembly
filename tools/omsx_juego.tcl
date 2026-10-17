# omsx_juego.tcl - Vuelca la VRAM DENTRO de una partida, no en el titulo.
# El cartucho ensena los creditos 480 fotogramas (8 s) y luego juega solo el
# hoyo 1; cada hoyo se queda 240 fotogramas mas. Los volcados van por reloj
# emulado, sin puntos de ruptura.
proc opcion {nombre porDefecto} {
    global env
    if {[info exists env($nombre)]} { return $env($nombre) }
    return $porDefecto
}
set ::SALIDA [opcion HIO_SALIDA {C:/Users/Antxiko/Documents/DES_ASM/desensamblados/HOLEINONE_DISAM/work/omsx_juego}]
file mkdir $::SALIDA
set ::n 0
proc vuelca {etiqueta} {
    set i [format %02d $::n]
    incr ::n
    set f [open $::SALIDA/vram_$i.bin w]
    fconfigure $f -translation binary
    puts -nonewline $f [debug read_block VRAM 0 16384]
    close $f
    set r {}
    for {set k 0} {$k < 8} {incr k} { lappend r [format %02X [debug read {VDP regs} $k]] }
    set f [open $::SALIDA/info_$i.txt w]
    puts $f [format {etiqueta %s} $etiqueta]
    puts $f [format {tiempo %s} [machine_info time]]
    puts $f [format {regs %s} [join $r { }]]
    close $f
    catch { screenshot -raw $::SALIDA/pant_$i.png }
}
foreach t {14 17 20 24 28 33 38 45} { after time $t [list vuelca juego] }
after time 46 { exit }
after realtime 120 { puts {PERRO GUARDIAN} ; exit }
