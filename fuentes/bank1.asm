; ------------------------------------------------------------
; BANCO 1: cuadro de juego
;   Kernel de zonas: cada zona recoloca P1 y dibuja su suelo.
;   Fila = 2 lineas: P0 y P1 con color por fila, M0/M1/BL de altura
;   variable (mascara), PF1 y PF2 propios de cada fila (reflejados) y
;   color de playfield por fila. El fondo es la roca, un color por zona.
; ------------------------------------------------------------
        MAC LINE1               ; 75 ciclos con WSYNC. A=GRP1, X=color de P0, C=1
        sta GRP1
        lda bwm
        sax COLUP0
        and t1
        sta COLUP1
        lda (pfl),y
        sta PF1
        lda (pfr),y
        sta PF2
        ldx #ENABL
        txs
        tya
        sbc bly
        and #$FE
        php
        sec
        tya
        sbc m1y
        and m1m
        php
        sec
        tya
        sbc m0y
        and m0m
        php
        ENDM
        MAC HERO                ; SkipDraw de P0: A=grafico, X=color
        lda #HH-1
        dcp p0d
        bcs .dr
        lda #0
        ldx lascol
        jmp .w
.dr     lda (p0c),y
        tax
        lda (p0g),y
.w      sta GRP0
        ENDM
        ALIGN 256
; ============ fase 3: tablones, hueco (P1) y lava ============
        SUBROUTINE
BRow    sta WSYNC
        sta GRP1
        lda bwm
        sax COLUP0
        lda bcol
        sta COLUPF
        lda bp0
        sta PF0
        lda bp1
        sta PF1
        ldx btyp
        lda LP2,x
        sta PF2
        lda BRW,y
        cmp #4
        bcs .s
        adc bph
        and #3
.s      sta btyp
        tax
        lda LP0,x
        sta bp0
        lda BCO,x
        and bwm
        sta bcol
        sta WSYNC
        lda LP1,x
        sta bp1
        HERO
        lda #$40                ; el hueco es P1 del color de la cueva
        and bwm
        sta COLUP1
        lda #0
        sta ENAM1
        sta ENAM0
        sta ENABL
        lda GAPM,y
        and gapg
        dey
        cpy #8
        bcs BRow
        jmp Lava
; ============ kernel de 2 lineas ============
        SUBROUTINE
KRow    sta WSYNC
        LINE1
        sta WSYNC
        lda (pcl),y
        and pfm
        sta COLUPF
        HERO
        lda #HH-1
        dcp p1d
        bcs .dr1
        lda m1col
        sta t1
        lda #0
        beq .w1
.dr1    lda (p1c),y
        sta t1
        lda (p1g),y
.w1     dey
        cpy zend
        bne KRow
; ---- cambio de zona: filas A, B, C. Suelo, color de fondo y P1 nuevo
        SUBROUTINE
KGap    sta WSYNC               ; A, linea 1
        LINE1
        sta WSYNC               ; A, linea 2: empieza el suelo (76)
        ldx zn
        lda pfcF
        sta COLUPF
        lda FP0,x
        sta PF0
        lda FP1,x
        sta PF1
        lda FP2,x
        sta PF2
        HERO
        stx t3
        ldx zn
        lda ZBK,x
        and bwm
        sta t4
        dey
        sta WSYNC               ; B, linea 1 (76)
        tya
        bmi .end
        lda #0
        sta GRP1
        lda bwm
        and t3
        sta COLUP0
        lda #HH-1               ; HERO, con el salto de salida en medio
        dcp p0d
        bcs .dr
        lda #0
        ldx lascol
        jmp .w
.end    jmp KEnd
.dr     lda (p0c),y
        tax
        lda (p0g),y
.w      sta GRP0
        stx t3
        dey
        ldx zi
        inc zi
        lda z_lo,x
        sta p1g
        sta p1c
        lda z_d,x
        sta p1d
        sta WSYNC               ; B, linea 2: coloca P1
        ldx zi
        lda z_pos-1,x
        sta HMP1
        and #15
        tax
.pz     dex
        bne .pz
        sta RESP1
        sta WSYNC               ; C, linea 1: fin del suelo
        sta HMOVE
        lda #0
        sta GRP1
        lda pf0z
        sta PF0
        lda t4
        sta COLUBK
        lda (pfl),y
        sta PF1
        lda (pfr),y
        sta PF2
        lda bwm
        and t3
        sta COLUP0
        sec
        tya
        sbc m0y
        and m0m
        ldx #ENAM0
        txs
        php
        ldx zi
        lda z_nu-1,x
        sta NUSIZ1
        sta WSYNC               ; C, linea 2
        lda pfcZ
        sta COLUPF
        ldx zn
        lda ZEND+1,x
        sta zend
        lda ZPR,x
        sta pfr
        lda ZKV,x
        sta kvec
        inc zn
        HERO
        dey
        lda #0
        jmp (kvec)
; ---- lava: 16 lineas de color que corre
        SUBROUTINE
Lava    lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        lda frame
        lsr
        lsr
        sta t1
        ldy #15
.l      tya
        clc
        adc t1
        and #15
        tax
        lda LavC,x
        and bwm
        sta WSYNC
        sta COLUBK
        dey
        bpl .l
        jmp KEnd
        include "texto1.asm"
; ============ el cuadro ============
        SUBROUTINE
GameLoop
        lda #2
        sta WSYNC
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        lda #46                 ; 38 lineas de calculo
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
        jsr AddPts
; --- marcador (P0,P1) y M0, M1, BL
        lda #59
        ldx #0
        jsr PosX
        lda #67
        inx
        jsr PosX
        lda m0x
        inx
        jsr PosX
        lda m1x
        inx
        jsr PosX
        lda blx
        inx
        jsr PosX
        sta WSYNC
        sta HMOVE
        lda #>DIGITS
        ldx #11
.hi     sta sp,x
        dex
        dex
        bpl .hi
        ldx #0
        stx t1
        ldy #0
.dg     ldx t1
        lda score,x
        pha
        lsr
        lsr
        lsr
        lsr
        tax
        lda Mul5,x
        sta sp,y
        pla
        and #15
        tax
        lda Mul5,x
        sta sp+2,y
        iny
        iny
        iny
        iny
        inc t1
        cpy #12
        bne .dg
        sta HMCLR
; --- interruptor COLOR / BN
        ldx #$FF
        lda SWCHB
        and #8
        bne .col
        ldx #$0F
.col    stx bwm
        stx pfm
; --- escenario
        ldx phase
        lda LayI,x
        clc
        adc sub
        tay                     ; numero de escenario
        sty t4
        lda LCF,y
        and bwm
        sta pfcF
        lda LCZ,y
        and bwm
        sta pfcZ
        lda LAYO,y
        sta zn
        lda LNZ,y
        sta t3                  ; zonas
        lda PM0M,x
        sta m0m
        lda PM1M,x
        sta m1m
        lda PM1C,x
        sta m1col
        lda PLAS,x
        sta lascol
        lda PPF0,x
        sta pf0z
        lda PNU1,x
        sta t2                  ; tamano de M1
        dex
        bne .p4
        lda hst                 ; fase 2: la cueva se abre
        cmp #3
        bne .nop
        lda tm3
        cmp #48
        bcs .ne
        and #4
        beq .nop
.ne     stx pfm                 ; X = 0
.p4     cpx #2
        bne .nop
        lda las                 ; fase 4: M1 es Michi, o el rayo
        beq .nop
        lda #$C0
        sta m1m
        lda #$BC                ; verde azulado, como en la caratula
        sta m1col
        lda #$30
        sta t2
.nop    lda #<KRow
        sta kvec
        lda #>KRow
        sta kvec+1
; --- heroe
        ldx hg
        lda P0GT,x
        sec
        sbc hy
        sta p0lo
        lda #PR
        sec
        sbc hy
        ldy inv
        beq .vis
        ldy dying
        bne .vis
        tay
        lda frame
        and #4
        beq .v2
        ldy #200
.v2     tya
.vis    sta p0d
        lda hx
        jsr Calc
        sta p0pos
; --- objeto de P1 que se ve en cada zona
        ldx t3
        dex
.zl     txa
        clc
        adc zn
        tay                     ; Y = entrada de la zona X
        lda ZEND-1,y            ; alto de la zona + 7
        sec
        sbc ZEND,y
        clc
        adc #7
        sta t1
        stx t3                  ; se guarda la zona
        ldx #0                  ; manda el primero que la toque
.ob     lda ot,x
        beq .no
        lda oy,x
        clc
        adc #9
        sec
        sbc ZEND,y
        cmp t1
        bcc .found
.no     inx
        cpx #3
        bne .ob
        ldx t3
        lda #200                ; nada: invisible
        sta z_d,x
        lda #$13
        sta z_pos,x
        lda #0
        beq .nu
.found  lda ZEND-1,y
        sec
        sbc #2
        sec
        sbc oy,x
        pha
        lda ox,x
        jsr Calc
        pha
        ldy ot,x
        lda oy,x
        sta t1
        ldx t3
        pla
        sta z_pos,x
        pla
        sta z_d,x
        lda frame
        and #8
        beq .fa
        lda TYA,y
.fa     clc
        adc TYG,y
        sec
        sbc t1
        sta z_lo,x
        lda TYN,y
.nu     ora t2
        sta z_nu,x
        dex
        bpl .zl
; --- fase 3: tablones
        lda phase
        cmp #2
        bne .nobeam
        lda #5
        sta btyp
        lda #0
        sta bp0
        sta bp1
        sta bcol
        lda m1v
        sta bph
        lda #$27
        sta z_nu+2
        jsr Gap
.nobeam
        lda #0
        sta CTRLPF
        sta REFP0
        sta REFP1
        sta GRP0
        sta GRP1
        sta PF0
        sta PF1
        sta PF2
        sta COLUBK
        lda #1
        sta VDELP0
        sta VDELP1
        lda #$33
        sta NUSIZ0
        sta NUSIZ1
        lda #$1C
        and bwm
        sta COLUP0
        sta COLUP1
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
; ======== 192 lineas visibles ========
        sta WSYNC
        ldx #9
        jsr Text48b1
; ---- entre marcador y juego: coloca P0 y P1 y prepara punteros
        lda #0
        sta VDELP1
        lda p0pos
        sta HMP0
        and #15
        tax
        sta WSYNC
        nop
        nop
        nop
        nop
        nop
        nop
        nop
.p0     dex
        bne .p0
        sta RESP0
        sta WSYNC
        lda z_pos
        sta HMP1
        and #15
        tax
        nop
        nop
.p1     dex
        bne .p1
        sta RESP1
        sta WSYNC
        sta HMOVE
        lda #>P0S_G
        sta p0g+1
        sta p0c+1
        lda #>P1S_G
        sta p1g+1
        lda #>P1S_C
        sta p1c+1
        lda #>PF1P
        sta pfl+1
        lda #>PF2P
        sta pfr+1
        lda #>PFC
        sta pcl+1
        sta HMCLR
        lda p0lo
        sta p0g
        ldx hg
        lda P0CT,x
        sec
        sbc hy
        sta p0c
        lda z_lo
        sta WSYNC
        sta p1g
        sta p1c
        ldy t4
        lda LPF,y
        sta pfl
        lda LPC,y
        sta pcl
        ldx zn
        lda ZPR-1,x
        sta pfr
        lda z_d
        sta p1d
        lda ZEND,x
        sta zend
        lda #1
        sta zi
        ldy phase
        lda PNU0,y
        sta NUSIZ0
        lda PCTR,y
        sta WSYNC
        sta CTRLPF
        lda z_nu
        sta NUSIZ1
        lda hface
        sta REFP0
        lda ZBK-1,x
        ldx flash               ; destello
        beq .nf
        dec flash
        cpx #37
        bcc .nf
        lda #$44
.nf     and bwm
        tax
        sta CXCLR
        lda #0                  ; la linea previa ya lleva el dibujo de la fila de arriba
        sta COLUPF
        ldy #PR-1
        lda (pfl),y
        sta PF1
        sta WSYNC
        lda (pfr),y
        sta PF2
        lda pf0z
        sta PF0
        lda m1col
        sta t1
        lda (pcl),y
        and pfm
        sta WSYNC
        stx COLUBK
        sta COLUPF
        ldx lascol
        lda #0
        sec
        jmp KRow

        SUBROUTINE
KEnd    ldx #$FF                ; ---- fin de la zona de juego
        txs
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        sta ENAM0
        sta ENAM1
        sta ENABL
        sta WSYNC
        sta PF0
        sta PF1
        sta PF2
        sta COLUBK
        ldx phase
        lda PanC,x
        and bwm
        sta COLUPF
        lda #0
        sta VDELP0
        sta REFP0
        sta NUSIZ1
        lda #1
        sta CTRLPF
        lda #10
        ldx #0
        jsr PosX
        lda #140
        inx
        jsr PosX
        sta WSYNC
        sta HMOVE
        ldx lives
        lda LifeN,x
        sta NUSIZ0
        lda #$3E
        and bwm
        sta COLUP0
        ldy #$0C                ; Michi: solo se enciende si se le ve
        lda phase
        cmp #2
        bcs .mg
        lda hst
        cmp #3
        beq .mg
        lda still
        cmp #90
        bcs .mg
        ldy #0
.mg     tya
        and bwm
        sta COLUP1
        ldx bar
        lda BARM,x
        sta t1
        ldx #7
.pl     sta WSYNC
        lda ICOH,x
        ldy lives
        cpy #2
        bcs .li
        lda #0
.li     sta GRP0
        lda ICOM,x
        sta GRP1
        lda t1
        cpx #1
        bcc .ba
        cpx #7
        bne .bb
.ba     lda #0
.bb     sta PF2
        dex
        bpl .pl
        sta WSYNC
        lda #0
        sta GRP0
        sta GRP1
        sta PF2
; ---- overscan
        lda #2
        sta WSYNC
        sta VBLANK
        lda #29                 ; vence a mitad de linea: siempre 262
        sta WSYNC
        sta TIM64T
        jsr CallSound
        jsr CallLogic
EnGame  lda req                 ; empezar fase (1) o reaparecer (2)
        beq .osw
        jsr DoReq
        lda #0
        sta req
.osw    lda state
        cmp #ST_PLAY
        beq .os2
.os1    lda INTIM
        bne .os1
        jmp GoScreen
.os2    lda INTIM
        bne .os2
        jmp GameLoop

        SUBROUTINE
PosX    sec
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
; ============ inicio de fase, pantalla o vida ============
        SUBROUTINE
DoReq   lsr
        ldx phase
        lda #OFF
        sta m0y
        sta m1y
        sta bly
        lda #0
        ldy #14                 ; objetos y relojes a cero
        php
.z      cpx #3
        bne .z1
        cpy #13                 ; menos los impactos de los ojos
        bcs .z1
        cpy #10
        bcs .z2
.z1     sta ox-1,y
.z2     dey
        bne .z
        plp
        sty flash
        sty still
        sty las
        sty hf
        sty hst
        sty hface
        sty spr
        sty tm3
        sty dying
        lda #1
        sta hold
        lda #70
        sta inv
        sta tm1
        sta tm2
        lda RsG,x
        sta hg
        bcs .new
; reaparece
        dex
        bpl .p2
        lda gx                  ; escalada: en el saliente donde estaba, con aire de sobra
        sta hy
        lda #8
        sta bar
        rts
.p2     bne .p3
        lda quo
        sta hp
        rts
.p3     cpx #1
        bne .r
        lda RsX+2
        sta hx
        sty gx
        lda #21
        sta hy
.r      rts
.new    lda RsX,x
        sta hx
        lda RsY,x
        sta hy
        lda sub
        beq .s0
        lda bar                 ; escalada: cada pantalla devuelve algo de resistencia
        adc #1
        cmp #9
        bcc .b
        lda #8
.b      sta bar
        rts
.s0     lda RsB,x
        sta bar
        sty gx
        dex
        bne .n2
        ldx loopn
        lda WavT,x
        sta quo
        sta hp
        rts
.n2     cpx #2
        bne .r
        lda #8
        sta hp
        lda #4
        sta oa
        sta oa+1
        sty oa+2
        lda #FX_ROAR
        sta sfx+1
        sty sfxt+1
        rts
RsX     .byte 76,76,36,76
RsY     .byte 1,1,21,1
RsB     .byte 8,8,0,8
RsG     .byte H_CL,H_A,H_RA,H_UA
WavT    .byte 4,5,6,7
; Y = suceso; puntos segun el bucle (respeta X)
        SUBROUTINE
AddPts  ldy pts
        beq .z
        dey
        tya
        clc
        adc loopn
        tay
        sed
        clc
        lda score+2
        adc PtLo,y
        sta score+2
        lda score+1
        adc PtHi,y
        sta score+1
        bcc .nc
        lda score
        adc #0
        sta score
        lda lives               ; vida extra cada 10.000
        cmp #5
        bcs .nc
        inc lives
.nc     cld
        lda #0
        sta pts
.z      rts
; 1 pantalla 250   5 sin dano 500   9 canibal 100   13 a quemarropa 200   17 hueco 150   21 puente 300   25 ojo 1.000   29 boca 2.500   33 ultima pantalla sin dano 750
PtHi    .byte $02,$03,$05,$08, $05,$07,$11,$16, $01,$01,$02,$03, $02,$03,$04,$06, $01,$02,$03,$05, $03,$04,$06,$10, $10,$20,$40,$80, $25,$25,$25,$25, $07,$11,$16,$25
PtLo    .byte $50,$75,$60,$45, $00,$50,$25,$90, $00,$50,$25,$40, $00,$00,$50,$75, $50,$25,$40,$05, $00,$50,$75,$10, $00,$00,$00,$00, $00,$00,$00,$00, $50,$25,$85,$35
; x (0-159) -> HM en el nibble alto y vueltas en el bajo. Respeta X
CALK    = 6
        SUBROUTINE
Calc    clc
        adc #CALK
        cmp #CALK+159
        bcc .k
        sbc #160
.k      cmp #15                 ; RESP1 en el borrado sale 3 pixeles a la derecha
        bcs .k2
        sbc #2
.k2     ldy #0
        sec
.l      iny
        sbc #15
        bcs .l
        eor #7
        asl
        asl
        asl
        asl
        sty t1
        ora t1
        rts
; hueco de la viga: gx = posicion + 32 (0 = no hay)
        SUBROUTINE
Gap     lda #0
        sta gapg
        lda gx
        beq .p                  ; sin hueco: posicion valida igualmente
        cmp #32
        bcs .in
        ; sale por la izquierda: n = pixeles/4 que quedan, pegados al borde
        clc
        adc #3
        lsr
        lsr
        tax
        lda #0
.gl     dex
        bmi .gs
        sec
        ror
        bne .gl
.gs     sta gapg
        lda #0
        beq .p
.in     sbc #32
        cmp #128
        bcc .full
        pha
        sec                     ; entra por la derecha
        sbc #124
        lsr
        lsr
        tax
        lda #$FF
.gr     dex
        bmi .gt
        asl
        bne .gr
.gt     sta gapg
        pla
        jmp .p
.full   ldx #$FF
        stx gapg
.p      jsr Calc
        sta z_pos+2
.r      rts
Mul5    .byte 0,5,10,15,20,25,30,35,40,45
LayI    .byte 0,3,4,5
PM0M    .byte $FF,$FF,$FF,$FC   ; altura de M0: piedrecita, cartucho, -, cartucho vertical
PM1M    .byte $FE,$FF,$FC,$FC   ; altura de M1: orejas de Michi, lanza, Michi, Michi
PM1C    .byte $0C,$1E,$0C,$0C
PLAS    .byte $0E,$1E,$0E,$1E   ; color de M0
PNU0    .byte $20,$20,$10,$10   ; tamano de M0
PNU1    .byte $20,$30,$20,$20   ; tamano de M1
PPF0    .byte $F0,0,0,$F0       ; lados
PCTR    .byte $21,$21,$20,$21   ; reflejado (menos en el puente) y tamano de la bola
PanC    .byte $9A,$42,$28,$44
LifeN   .byte 0,0,0,1,3,3
        include "tablas.asm"
        include "gfx.asm"
