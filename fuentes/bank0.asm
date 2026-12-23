RP      SET 0
; ------------------------------------------------------------
; BANCO 0: pantallas de texto y sonido
; ------------------------------------------------------------
        include "dibujos.asm"
        SUBROUTINE
Boot    ldx #0
        txa
.clr    sta 0,x
        inx
        bne .clr
        lda #$A7
        sta rnd
        jmp ScreenLoop
; ============ pantallas de texto ============
        SUBROUTINE
ScreenLoop
        lda #2
        sta WSYNC
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        lda #43
        sta WSYNC
        ldx #0
        stx VSYNC
        sta TIM64T
        inc frame
        lda rnd
        lsr
        bcc .nx
        eor #$B4
.nx     sta rnd
        lda #59
        ldx #0
        jsr Pos0
        lda #67
        inx
        jsr Pos0
        sta WSYNC
        sta HMOVE
        lda #3
        sta NUSIZ0
        sta NUSIZ1
        sta VDELP0
        sta VDELP1
        jsr Sound
        jsr CallScr
        sta HMCLR
        ldy #$FF                ; interruptor COLOR / BN
        lda SWCHB
        and #8
        bne .col
        ldy #$0F
.col    sty bwm
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
        lda #230
        sta TIM64T
; lista: lineas de espera, texto, color, fondo
        ldx state
        lda ScrTab,x
        sta zn
.item   ldx zn
        ldy List,x
        bne .it2
        jmp .done
.it2
        lda List+3,x
        cmp #1                  ; 1 = color de la fase
        bne .nb
        ldx phase
        lda IntB,x
.nb     and bwm
        sta WSYNC
        sta COLUBK
.wait   sta WSYNC
        dey
        bne .wait
        ldx zn
        lda List+1,x
        cmp #$FE
        beq .nextj              ; solo una franja
        cmp #$F8
        bcc .nmap
        jmp .map
.nmap
        cmp #$F4
        bcs .tit
        cmp #$F0
        bcc .str
        asl                     ; $F0-$F2: textos de la fase
        asl
        and #$0F
        adc phase               ; C=1: suma 1
        tax
        lda IntT-1,x
        bcc .str                ; siempre
.nextj  jmp .next
.tit    cmp #$F5                ; $F5: lo que ya hay en la RAM (marcador)
        beq .prs
        lda frame               ; $F4: PULSA FUEGO alterna con la dificultad
        and #$40
        beq .pul
        lda swsel
        lsr
        lda #TXNOR
        bcc .str
        lda #TXAPO
        .byte $2C
.pul    lda #TXPUL
.str    tay                     ; ---- monta el texto en RAM: 6 columnas de 5 filas
        ldx #29
        lda #0
.c      sta buf,x
        dex
        bpl .c
        lda #$F0
        sta t2
        inx
.ch     lda STR,y
        sty t1
        pha
        and #$7F
        tay
        REPEAT 5
        lda FONT+RP,y
        and t2
        ora buf+RP,x
        sta buf+RP,x
RP      SET RP+1
        REPEND
        lda t2                  ; segundo caracter de la misma columna
        eor #$FF
        sta t2
        bpl .nxc
        txa
        clc
        adc #5
        tax
.nxc    ldy t1
        iny
        pla
        bpl .ch
.prs    ldx #10                 ; punteros a la RAM
        lda #buf+25
        ldy #0
.pr     sty sp+1,x
        sta sp,x
        sec
        sbc #5
        dex
        dex
        bpl .pr
        ldy #9
        bne .draw
.map    cmp #$FC                ; ---- dibujo de la ROM; $FC: la montana, o Michi desde la fase 3
        bne .m
        lda phase
        lsr
.m      and #3
        asl
        asl
        asl
        tay
        ldx #10
.pt     lda BMT,y
        sta sp+1,x
        dex
        dex
        bpl .pt
        ldx #0
.pl     lda BMT+1,y
        sta sp,x
        iny
        inx
        inx
        cpx #12
        bne .pl
        lda BMT+1,y
        tay
.draw   sta WSYNC
        ldx zn
        lda List+2,x
        and bwm
        sta COLUP0
        sta COLUP1
        tya
        tax
        jsr Text48
.next   lda zn
        clc
        adc #4
        sta zn
        jmp .item
.done   sta WSYNC
        lda List+1,x            ; ultima franja
        and bwm
        sta COLUBK
.vw     lda INTIM
        bne .vw
        ldx #2
        sta WSYNC
        stx VBLANK
        lda #32                 ; vence a mitad de linea: siempre 262
        sta WSYNC
        sta WSYNC
        sta TIM64T
        lda state
        cmp #ST_PLAY
        bne .osw
        jmp GoGame
.osw    lda INTIM
        bne .osw
        jmp ScreenLoop

        SUBROUTINE
Pos0    sec
        sta WSYNC
.l      sbc #15
        bcs .l
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0,x
        sta RESP0,x
        rts

; ============ sonido ============
; marcador a la RAM de textos, para GAME OVER
        SUBROUTINE
Digits  ldx #29
        ldy #2
.b      lda score,y
        pha
        jsr .dg
        pla
        lsr
        lsr
        lsr
        lsr
        jsr .dg
        dey
        bpl .b
        rts
.dg     sty t1
        and #15
        tay
        lda Mul5b,y
        clc
        adc #4
        tay
        lda #5
        sta t2
.r      lda DIGB,y
        sta buf,x
        dey
        dex
        dec t2
        bne .r
        ldy t1
        rts
        SUBROUTINE
Sound   lda state
        cmp #ST_OVER
        bne .go
        jsr Digits
.go     ldx #1
.ch     ldy sfx,x
        beq .nx
        lda FxC,y
        sta AUDC0,x
        lda sfxt,x
        bne .ya
        lda FxL,y
        sta sfxt,x
.ya
        and FxM,y               ; vibracion
        clc
        adc FxF,y
        sta t1
        lda FxL,y               ; barrido: base + tiempo/4 * delta
        sec
        sbc sfxt,x
        lsr
        lsr
        sta t2
        lda FxD,y
        beq .nd
        bmi .dn
        lda t1
        clc
        adc t2
        jmp .sf
.dn     lda t1
        sec
        sbc t2
        jmp .sf
.nd     lda t1
.sf     cpy #FX_GOOD            ; fanfarria: 4 notas que suben
        bne .f1
        lda sfxt,x
        lsr
        lsr
        lsr
        tay
        lda Fanf,y
.f1     sta AUDF0,x
        lda sfxt,x
        lsr
        cmp #14
        bcc .v
        lda #14
.v      sta AUDV0,x
        dec sfxt,x
        bne .nx
        lda #0
        sta sfx,x
        sta AUDV0,x
.nx     dex
        bpl .ch
; musica en el canal 1
        dec mtm
        bpl .env
        ldx phase
        lda Tempo,x
        sta mtm
        inc mstep
.env    lda sfx+1
        bne .r
        ldx state
        lda SngS,x
        cpx #ST_PLAY
        bne .sg
        ldx phase
        lda SngP,x
.sg     sta t1
        lda mstep
        and #15
        ora t1
        tay
        lda Songs,y
        beq .q0
        ldx #6                  ; bajo
        asl
        bpl .bs
        ldx #12                 ; melodia
.bs     lsr
        and #31
        sta AUDF1
        stx AUDC1
        lda mtm
        clc
        adc #2
        cmp #8
        bcc .q
        lda #7
.q      sta AUDV1
.r      rts
.q0     ldx state               ; en los silencios, el rugido grave de la lava y de la montana
        cpx #ST_PLAY
        bne .q
        ldx phase
        cpx #2
        bcc .q
        lda #$1D
        sta AUDF1
        lda #3
        sta AUDC1
        bne .q

;       fase   -    paso gun  hit  zap  jump clnk lanz boom good dead rumb rayo roar meow
FxC     .byte 0,     8,   8,   4,   8,   4,   12,  8,   8,   4,   7,   3,   15,  3,   4
FxF     .byte 0,     28,  4,   10,  2,   24,  6,   2,   12,  16,  12,  28,  6,   20,  13
FxM     .byte 0,     0,   0,   3,   1,   0,   1,   0,   7,   4,   3,   3,   3,   7,   0
FxD     .byte 0,     0,   1,   1,   0,   $FF, 1,   1,   1,   $FF, 1,   0,   1,   1,   1
Fanf    .byte 11,11,14,18,23
FxL     .byte 0,     4,   26,  12,  24,  24,  12,  18,  26,  39,  50,  60,  40,  90,  34
Tempo   .byte 7,6,5,6
SngS    .byte 0,0,0,0,80
SngP    .byte 16,32,48,64
; 0 silencio; bajo = F; melodia = 64+F
Songs   .byte 31,0,0,31,0,26,0,0, 29,0,0,29,0,23,0,0
        .byte 19,0,0,0,23,0,0,0, 20,0,0,0,26,0,0,0
        .byte 31,0,31,31,0,31,0,0, 31,0,31,31,0,27,0,29
        .byte 29,0,23,29,0,23,26,0, 31,0,24,31,0,24,27,0
        .byte 31,31,0,30,30,0,29,0, 31,31,0,27,27,0,26,0
        .byte 64+15,0,64+17,0,64+19,0,64+23,0, 64+29,0,0,0,0,0,0,0
Mul5b   .byte 0,5,10,15,20,25,30,35,40,45
DIGB    .byte $70,$50,$50,$50,$70, $70,$20,$20,$60,$20, $70,$40,$70,$10,$70, $70,$10,$30,$10,$70, $10,$10,$70,$50,$50
        .byte $70,$10,$70,$40,$70, $70,$50,$70,$40,$70, $20,$20,$10,$10,$70, $70,$50,$70,$50,$70, $70,$10,$70,$50,$70
; ============ datos ============
ScrTab  .byte LTit-List,LInt-List,0,LOve-List,LDaw-List
IntT    .byte TXF1,TXF2,TXF3,TXF4, TXN1,TXN2,TXN3,TXN4, TXT1,TXT2,TXT3,TXT4
IntB    .byte $20,$F0,$42,$50
; lineas, texto, color, fondo ... 0, fondo final
List
LTit    .byte 1,$FE,0,$60
        .byte 1,$FE,0,$52
        .byte 1,$F8,$00,$42
        .byte 2,$FA,$1E,$34
        .byte 2,TXELA,$0E,$26
        .byte 2,$FB,$1E,$26
        .byte 1,$FE,0,$1C
        .byte 2,$F4,$0E,$00
        .byte 0,$00
LInt    .byte 4,$F0,$1E,$00
        .byte 2,$F1,$0E,$00
        .byte 1,$FE,0,1
        .byte 2,$FC,$0C,1
        .byte 2,$F2,$1C,1
        .byte 0,$00
LOve    .byte 20,$F5,$1C,$00
        .byte 8,TXGO,$46,$00
        .byte 4,$F8,$06,$00
        .byte 2,TXSIN,$1C,$00
        .byte 0,$00
LDaw    .byte 10,$FE,0,$60
        .byte 4,TXAMA,$1E,$52
        .byte 7,$FE,0,$44
        .byte 7,$FE,0,$36
        .byte 5,$FE,0,$28
        .byte 2,$F9,$20,$1A
        .byte 2,TXTU,$0E,$22
        .byte 0,$00
        include "text.asm"
