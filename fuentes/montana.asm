; ============================================================
; LOCURA EN LA MONTANA  -  Atari 2600, 16 KB F6, NTSC
;   banco 0: pantallas de texto y sonido
;   banco 1: cuadro de juego (kernel de zonas), graficos y escenarios
;   banco 2: logica de las 4 fases
;   banco 3: libre
; ============================================================
        processor 6502
        include "vcs.h"
        include "tipos.asm"

PR      = 80            ; filas de la zona de juego (2 lineas cada una)
HH      = 10            ; filas del heroe y de los objetos
OFF     = 150           ; fila de los objetos escondidos
; estados
ST_TITLE = 0
ST_INTRO = 1
ST_PLAY  = 2
ST_OVER  = 3
ST_DAWN  = 4
; efectos canal 0
FX_STEP  = 1
FX_GUN   = 2
FX_HIT   = 3
FX_ZAP   = 4
FX_JUMP  = 5
FX_CLANK = 6
FX_SPEAR = 7
FX_BOOM  = 8
FX_GOOD  = 9
FX_DEAD  = 10
; efectos canal 1
FX_RUMB  = 11
FX_LASER = 12
FX_ROAR  = 13
FX_MEOW  = 14

        SEG.U vars
        ORG $80
frame   ds 1
rnd     ds 1
state   ds 1
stmr    ds 1
phase   ds 1            ; 0-3
sub     ds 1            ; pantalla de la escalada / ojos, boca cerrada, boca abierta
loopn   ds 1            ; bucle, 0-3 (3 = Locura)
lives   ds 1
score   ds 3            ; BCD, byte alto primero
bar     ds 1            ; barra central del panel, 0-8
hold    ds 1            ; boton pulsado
dying   ds 1
inv     ds 1
hx      ds 1
hy      ds 1            ; fila del dato de abajo
hvy     ds 1            ; velocidad vertical en 1/16 de fila
hf      ds 1            ; fraccion
hst     ds 1            ; 0 firme, 1 saltando, 3 escena de Michi
hg      ds 1            ; sprite
hface   ds 1            ; REFP0
spr     ds 1            ; descanso tras el salto o el disparo
m0x     ds 1
m0y     ds 1
m1x     ds 1
m1y     ds 1
m1v     ds 1
blx     ds 1
bly     ds 1
ox      ds 3            ; objetos de P1: posicion, fila (con signo), tipo y auxiliar
oy      ds 3
ot      ds 3
oa      ds 3
tm1     ds 1
tm2     ds 1
tm3     ds 1
hp      ds 1
flash   ds 1
quo     ds 1            ; fase 2: canibales que faltan en la oleada
gx      ds 1            ; fase 1: fila de reaparicion; fase 2: oleada; fase 3: hueco (+32)
still   ds 1            ; cuadros quieto: Michi asoma
las     ds 1            ; fase 4: 1 = M1 es el rayo
sfx     ds 2
sfxt    ds 2
mstep   ds 1
mtm     ds 1
swsel   ds 1
; --- kernel / punteros de texto (compartidos)
sp      ds 12
p0g     = sp
p0c     = sp+2
p1g     = sp+4
p1c     = sp+6
pfl     = sp+8
pfr     = sp+10
pcl     ds 2
p0d     ds 1
p1d     ds 1
t1      ds 1
t2      ds 1
t3      ds 1
t4      ds 1
req     ds 1
pts     ds 1
zend    ds 1
zn      ds 1
bwm     ds 1
buf                             ; 30 bytes para montar textos
zi      ds 1
m1col   ds 1
lascol  ds 1
kvec    ds 2
pfcF    ds 1
pfcZ    ds 1
pfm     ds 1                    ; mascara del color del playfield: 0 = todo negro
pf0z    ds 1
m0m     ds 1
m1m     ds 1
p0lo    ds 1
p0pos   ds 1
z_lo    ds 5
z_d     ds 5
z_pos   ds 5
z_nu    ds 5
gapg    = z_d+3                 ; la fase 3 solo usa 3 zonas
bph     = z_d+4
btyp    = z_lo+3
bp0     = z_lo+4
bp1     = z_nu+3
bcol    = z_nu+4
FINRAM
        ECHO "RAM usada:",(FINRAM-$80)d," libres para pila:",($100-FINRAM)d

; bancos F6: 0 = $FFF6, 1 = $FFF7, 2 = $FFF8, 3 = $FFF9
        MAC COMMON              ; identico en los cuatro bancos, siempre en $FFB8
Reset{1} sei
        cld
        ldx #$FF
        txs
        sta $FFF6
        jmp Boot
CallLogic{1}
        sta $FFF8
        jsr Logic
        sta $FFF7
        rts
CallSound{1}
        sta $FFF6
        jsr Sound
        sta $FFF7
        rts
CallScr{1}
        sta $FFF8
        jsr ScrLogic
        sta $FFF6
        rts
GoGame{1} sta $FFF7
        jmp EnGame
GoScreen{1}
        sta $FFF6
        jmp ScreenLoop
        ENDM
        MAC BANCO               ; numero, principio en la ROM
        ORG {2}+$FB8
        RORG $FFB8
        COMMON {1}
        ORG {2}+$FFC
        RORG $FFFC
        .word Reset{1},Reset{1}
        ENDM

        SEG code
        ORG $1000
        RORG $F000
        include "bank0.asm"
        ECHO "Banco 0 (pantallas y sonido) libre:",($FFB8-*)d
        BANCO 0,$1000

        ORG $2000
        RORG $F000
        include "bank1.asm"
        ECHO "Banco 1 (cuadro de juego) libre:",($FFB8-*)d
        BANCO 1,$2000

        ORG $3000
        RORG $F000
        include "bank2.asm"
        ECHO "Banco 2 (logica) libre:",($FFB8-*)d
        BANCO 2,$3000

        ORG $4000               ; banco 3: vacio, de reserva
        RORG $F000
        ds $FB8
        BANCO 3,$4000
CallLogic = CallLogic0
CallSound = CallSound0
CallScr   = CallScr0
GoGame    = GoGame0
GoScreen  = GoScreen0
