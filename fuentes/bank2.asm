; ------------------------------------------------------------
; BANCO 2: logica de las pantallas y de las 4 fases
; ------------------------------------------------------------
        SUBROUTINE
Rand    lda rnd
        lsr
        bcc .nx
        eor #$B4
.nx     sta rnd
        rts
; ---- logica de las pantallas
        SUBROUTINE
ScrLogic
        lda SWCHB
        lsr
        bcc NewGame             ; RESET
        lsr
        bcs .nosel              ; SELECT: Normal / Experto
        lda swsel
        bmi .sel
        eor #1
        ora #$80
        sta swsel
        lda #ST_TITLE
        sta state
.sel    jmp .cont
.nosel  lda swsel
        and #1
        sta swsel
.cont   lda stmr
        beq .ready
        dec stmr
        rts
.ready  ldx state
        cpx #ST_INTRO
        bne .btn
        lda #ST_PLAY
        sta state
        jmp ReqIni
.btn    cpx #ST_OVER
        bne .b1
        inc m1v                 ; y a los 5 segundos, solo al titulo
        beq .tit
.b1     lda INPT4
        bmi .up
        lda hold                ; hay que soltar antes el boton
        bne .rt
        cpx #ST_TITLE
        beq NewGame
        cpx #ST_DAWN
        beq .loop
.tit    lda #ST_TITLE
        sta state
        sta stmr
        inc hold
        rts
.up     lda #0
        sta hold
.rt     rts
.loop   lda loopn
        cmp #3
        bcs .l3
        inc loopn
.l3     lda #0
        beq ToPhase
NewGame ldx #0
        stx score
        stx score+1
        stx score+2
        stx sfx
        stx sfx+1
        lda swsel
        and #1
        beq .n
        lda #2                  ; Experto: dificultad del bucle 3
.n      sta loopn
        lda #4
        sta lives
        txa
; A = fase nueva
ToPhase sta phase
        lda #0
        sta sub
        sta mstep
        sta hst
        lda #ST_INTRO
        sta state
        lda #170
        sta stmr
        lda #ST_INTRO           ; marca de tramo sin morir
        sta m1v
        ldx phase
        cpx #2
        bne .r
        lda #FX_MEOW
        jmp PlayX
.r      rts

        SUBROUTINE              ; lo hace el banco 1 al empezar el cuadro
ReqIni  lda #1
        sta req
        rts

; ============ logica de un cuadro ============
        SUBROUTINE
Logic
        lda SWCHB
        lsr
        bcs .norst
        jmp NewGame
.norst  lsr
        bcs .nos
        lda #ST_TITLE
        sta state
        lda #20
        sta stmr
        rts
.nos    lda flash
        beq .f0
        dec flash
.f0     lda inv
        beq .f1
        dec inv
.f1     lda dying
        beq .alive
        cmp #1
        bne .dd
        lda lives
        beq .over
        dec lives
        beq .over
        lda #2
        sta req
        lsr
        lsr
        sta dying
        rts
.dd     dec dying
.alive  lda SWCHA
        eor #$FF
        sta t4                  ; mando: 1 = pulsado
        ldx #0
        lda dying
        beq .ctl
        lda #H_X
        sta hg
        stx t4
        inx
.ctl    lda INPT4               ; t3 = 1 si el boton se acaba de pulsar
        asl
        lda #0
        rol
        eor #1
        tay                     ; Y = 1 pulsado
        eor hold
        sty hold
        and hold
        cpx #0
        beq .bk
        lda #0
        sta hold
.bk     sta t3
        ldx phase
        beq .j1
        dex
        beq .j2
        dex
        beq .j3
        jmp Phase4
.j1     jmp Phase1
.j2     jmp Phase2
.j3     jmp Phase3
.over   lda #ST_OVER
        sta state
        lda #0
        sta m1v
        lda #60                 ; un segundo sin hacer caso al boton
        sta stmr
        sta hold
.ov     rts

; ============ FASE 1: el ascenso ============
        SUBROUTINE
Phase1  lda dying
        beq .al
        lda hy                  ; se despena
        cmp #3
        bcc .j
        dec hy
.j      jmp .objs
.al     lda frame               ; resistencia
        lsr
        bcs .nt
        dec tm3
        bne .nt
        ldx loopn
        lda ResT,x
        sta tm3
        dec bar
        bne .nt
        jmp .die
.nt     lda #H_CL
        sta hg
        lda t4
        beq .quiet
        lda #0
        sta still
        beq .mov
.quiet  lda still               ; quieto segundo y medio: alguien asoma por la mochila
        cmp #91
        bcs .peek
        inc still
        cmp #89
        bne .mov
        lda #FX_MEOW
        jsr PlayX
.peek
.mov    lda hst
        beq .grip
        inc hy                  ; salto: una fila por cuadro, por encima del saliente
        lda #H_CJ
        sta hg
        dec spr
        bpl .j2
        jsr Ledge               ; no se queda a medias en un saliente
        bcc .j2
        lda #0
        sta hst
        lda #18                 ; recupera el aliento
        sta spr
.j2     jmp .top
.grip   lda spr
        beq .free
        dec spr
        jmp .top
.free   lda t3
        beq .nj
        lda t4
        and #$10
        beq .nj
        lda #1
        sta hst
        lda #13
        sta spr
        lda tm3                 ; saltar cansa
        sbc #60
        bcs .t
        lda #1
.t      sta tm3
        lda #FX_JUMP
        jsr PlayX
        jmp .top
.nj     lda hold                ; FIRE sin trepar: agarre firme
        beq .walk
        lda #H_CJ
        sta hg
        bne .top
.walk   lda hx
        pha
        lda frame               ; 3 pixeles cada 4 cuadros
        and #3
        beq .nx1
        jsr MoveX1
.nx1    lda #0
        sta hface
        lda hx
        cmp #34
        bcs .x1
        lda #34
.x1     cmp #119
        bcc .x2
        lda #118
.x2     sta hx
        jsr Ledge               ; con la cabeza en el saliente solo cabe por el hueco
        bcs .xok
        jsr InGap
        bcc .xok
        pla
        sta hx
        pha
.xok    pla
        lda frame
        lsr
        bcs .top
        lda t4
        and #$10
        beq .nu
        lda frame               ; subir cuesta el doble que bajar
        and #2
        beq .nu
        inc hy
        jsr Ledge
        bcs .nu
        jsr InGap
        bcc .nu
        dec hy
.nu     lda t4
        and #$20
        beq .top
        lda hy
        cmp #2
        bcc .top
        dec hy
.top    lda t4                  ; balanceo al trepar
        beq .ns
        lda hy
        eor hx
        and #4
        asl
        sta hface
.ns     lda hy
        and #$F0
        ora #1
        sta gx
        lda hy
        cmp #70
        bcc .objs
        lda #1                  ; pantalla superada
        sta pts
        lda #FX_GOOD
        jsr PlayX
        inc sub
        lda sub
        cmp #3
        bcs .end
        jmp ReqIni
.end    lda m1v                 ; sin dano: +500
        beq .nb
        lda #33                 ; las dos cosas juntas
        sta pts
.nb     lda #1
        jmp ToPhase
; ---- calaveras y femures. tm1 = cuenta atras
.objs   ldy #OFF
        ldx tm1
        beq .spawn
        dec tm1
        cpx #36                 ; 0,6 s de aviso
        bcs .sp9
        cpx #35
        bne .bl
        lda rnd                 ; elige sitio: la mitad de las veces, sobre el heroe
        lsr
        lda hx
        bcs .sx
        lda rnd
        and #63
        adc #44
.sx     sta m0x
.bl     txa                     ; piedrecitas que avisan
        and #4
        beq .sp9
        ldy #78
.sp9    sty m0y
        jmp .move
.spawn  sty m0y
        ldy #$FF
        ldx #2                  ; hueco libre, y nadie cerca del borde
.fs     lda ot,x
        bne .busy
        txa
        tay
        bpl .fn
.busy   lda oy,x
        cmp #56
        bcc .fn
        cmp #200
        bcc .move
.fn     dex
        bpl .fs
        tya
        bmi .move
        lda m0x
        cmp #34
        bcs .c1
        lda #34
.c1     cmp #119
        bcc .c2
        lda #118
.c2     sta ox,y
        lda #79
        sta oy,y
        lda rnd
        and #1
        adc #T_CALA-1           ; C=0 o 1: da igual, calavera o femur
        cmp #T_CALA
        bcs .c3
        lda #T_CALA
.c3     sta ot,y
        ldx loopn
        lda SpwT,x
        sta tm1
.move   ldx #2
.o      lda ot,x
        beq .nx
        ldy loopn
        cmp #T_FEM
        beq .slow
        sty t3                  ; la calavera corre, salvo que alcance a otro
        ldy #2
.cl     lda ot,y
        beq .cn
        lda oy,x
        sec
        sbc oy,y
        beq .cn
        cmp #27
        bcc .sl2
.cn     dey
        bpl .cl
        lda t3
        clc
        adc #4
        tay
        bne .slow
.sl2    ldy t3
.slow   lda FallS,y
        jsr Step
        lda oy,x
        sec
        sbc t2
        sta oy,x
        cmp #246
        bne .n1
.kill   lda #0
        sta ot,x
.n1     cmp #200
        bcc .n2
        cmp #247
        bcc .kill
.n2     lda ot,x
        cmp #T_FEM
        bne .nx
        lda oy,x                ; el femur zigzaguea
        and #8
        beq .zl
        inc ox,x
        bne .nx
.zl     dec ox,x
.nx     dex
        bpl .o
; ---- golpes
        lda #OFF
        sta m1y
        lda dying
        ora inv
        bne .r
        lda still
        cmp #90
        bcc .nm
        lda hx
        adc #9
        sta m1x
        lda hy
        adc #7
        sta m1y
.nm     bit CXPPMM
        bpl .r
        ldx #2                  ; quien ha sido
.w      lda ot,x
        cmp #T_FEM
        bne .wn
        lda oy,x
        sec
        sbc hy
        clc
        adc #10
        cmp #21
        bcs .wn
        lda hold                ; con agarre firme, el femur rebota
        beq .die
        lda hst
        bne .die
        sta ot,x
        lda #40
        sta flash
        lda #1                  ; pero cuesta resistencia
        sta tm3
        lda #FX_CLANK
        jmp PlayX
.wn     dex
        bpl .w
.die    lda #0
        sta m1v                 ; adios al bonus sin dano
        jmp Die
.r      rts
; C=0 si la cabeza esta a la altura de un saliente
        SUBROUTINE
Ledge   lda hy
        clc
        adc #11
        cmp #16
        bcc .no
        cmp #77                 ; por encima del ultimo ya no hay nada
        bcs .no2
        and #15
        cmp #3
        rts
.no     sec
.no2    rts
; C=0 si el hueco de ese saliente queda sobre el heroe
        SUBROUTINE
InGap   lda sub
        asl
        asl
        adc sub
        sta t1
        lda hy
        clc
        adc #11
        lsr
        lsr
        lsr
        lsr
        clc
        adc t1
        tax
        lda hx
        clc
        adc #4
        cmp #80
        bcc .a
        eor #$FF
        adc #159
.a      sec
        sbc GapT,x
        sbc #1
        cmp #14
        rts

; ============ FASE 2: la emboscada ============
        SUBROUTINE
Phase2  lda hst
        cmp #3
        bne .nc
        jmp Cut
.nc     lda dying
        bne .shot
        lda t4                  ; apunta
        bpl .nr
        ldx #0
        stx hface
.nr     asl
        bpl .nl
        ldx #8
        stx hface
.nl     ldx #H_A
        and #$40                ; abajo (tras el ASL)
        beq .pose
        ldx #H_D
.pose   stx hg
        lda spr
        beq .rdy
        dec spr
        bpl .shot
.rdy    lda t3
        beq .shot
        cpx #H_A
        bne .shot
        lda #22                 ; recarga
        sta spr
        lda #6
        sta m0y
        lda #88
        ldx hface
        beq .f
        lda #76
.f      sta m0x
        stx las                 ; sentido del disparo (las se usa asi en esta fase)
        lda #FX_GUN
        jsr PlayX
.shot   lda m0y
        cmp #OFF
        beq .spear
        ldx #OFF
        ldy las
        lda m0x
        clc
        adc ShV,y
        sta m0x
        cmp #6
        bcc .so
        cmp #152
        bcc .hit
.so     stx m0y
.hit    bit CXM0P
        bpl .spear
        lda ot
        cmp #T_BOOM
        beq .spear
        stx m0y
        lda #T_BOOM
        sta ot
        lda #14
        sta oa
        dec quo
        ldy #9                  ; a quemarropa, el doble
        lda ox
        sbc #48
        cmp #57
        bcs .far
        ldy #13
.far    sty pts
        lda #FX_BOOM
        jsr PlayX
; ---- lanza
.spear  lda m1y
        cmp #OFF
        beq .grd
        cmp #9
        beq .lv
        dec m1y                 ; baja hasta la altura de la cabeza
.lv     ldx loopn
        lda LanS,x
        jsr Step
        lda m1v
        bmi .iz
        lda m1x
        clc
        adc t2
        bne .ls
.iz     lda m1x
        sec
        sbc t2
.ls     sta m1x
        cmp #6
        bcc .lo
        cmp #152
        bcc .grd
.lo     lda #OFF
        sta m1y
; ---- el del suelo
.grd    lda ot
        beq .ledge
        cmp #T_BOOM
        bne .run
        dec oa
        bne .ledge
        lda #0
        sta ot
        beq .ledge
.run    lda oy
        cmp #2
        bcc .on
        dec oy
.on     lda oa
        beq .go
        bmi .thr
        dec oa                  ; parado: lanza
        cmp #12
        bne .ledge
        ldx #0
        jsr Throw
        jmp .ledge
.thr    lda ox                  ; lanzador: se para a media distancia
        cmp #76
        bcc .t1
        eor #$FF
        adc #152
.t1     cmp #34
        bcc .go
        cmp #38
        bcs .go
        lda #T_CANT
        sta ot
        lda #34
        sta oa
        bne .ledge
.go     lda #T_CAN
        sta ot
        ldx loopn
        lda RunS,x
        jsr Step
        ldx #0
        jsr Toward
; ---- el del saliente
.ledge  lda ot+1
        bne .lact
        lda hp                  ; quedan por salir?
        bne .sale
        jmp .wave
.sale   lda tm1
        beq .new
        dec tm1
        jmp .coll
.new    dec hp
        lda rnd
        and #$80
        sta oa+1
        lda rnd
        lsr
        lda #4
        bcs .sd
        lda #148
.sd     sta ox+1
        lda #24
        sta oy+1
        lda #T_CAN
        sta ot+1
        ldx loopn
        lda EspT,x
        sta tm1
        sta tm2
        bne .coll
.lact   lda ox+1                ; anda hasta el borde
        cmp #76
        bcc .e
        eor #$FF
        adc #152
.e      cmp #18
        bcs .edge
        lda #1
        sta t2
        lda frame
        lsr
        bcs .coll
        ldx #1
        jsr Toward
        jmp .coll
.edge   lda ot
        bne .taunt
        lda ox+1                ; salta al suelo
        sta ox
        lda #18
        sta oy
        lda oa+1
        sta oa
        lda #0
        sta ot+1
        lda #T_CAN
        sta ot
        bne .coll
.taunt  dec tm2                 ; mientras espera, lanza desde arriba
        bne .tp
        ldx #1
        jsr Throw
        lda #150
        sta tm2
.tp     ldy #T_CAN
        lda tm2
        cmp #20
        bcs .tq
        ldy #T_CANT
.tq     sty ot+1
        bne .coll
.wave   lda ot                  ; oleada acabada
        bne .coll
        inc gx
        lda gx
        cmp #3
        beq .cave
        ldx loopn
        lda WavQ,x
        sta quo
        sta hp
        lda #110
        sta tm1
        lda #FX_RUMB
        jsr PlayX
; ---- golpes
.coll   lda quo                 ; barra: los que faltan de esta oleada
        sta bar
        lda dying
        ora inv
        bne .r
        lda ot
        cmp #T_BOOM
        beq .sp
        bit CXPPMM
        bmi .die
.sp     bit CXM1P               ; lanza (M1-P0 es el bit 7)
        bpl .r
.die    jmp Die
.r      rts
.cave   lda #3
        sta hst
        lda #0
        sta tm3
        lda #OFF
        sta m1y
        sta m0y
        lda #H_A
        sta hg
        lda #FX_RUMB
        jmp PlayX
; X = canibal que lanza
        SUBROUTINE
Throw   lda m1y
        cmp #OFF
        bne .r
        lda ox,x
        sta m1x
        ldy #1
        cmp #76
        bcc .d
        ldy #$FF
.d      sty m1v
        lda oy,x
        clc
        adc #8
        sta m1y
        lda #FX_SPEAR
        jmp PlayX
.r      rts
; acerca al centro el objeto X, t2 pixeles
        SUBROUTINE
Toward  lda ox,x
        cmp #76
        bcs .l
        adc t2
        bne .s
.l      sbc t2
.s      sta ox,x
        rts
; ---- la cueva se abre y Michi se cuela
        SUBROUTINE
Cut     lda tm3
        cmp #250
        bcs .end
        inc tm3
        cmp #48
        bne .n1
        lda #T_CAT              ; salta de la mochila
        sta ot
        lda #92
        sta ox
        lda #1
        sta oy
        lda #FX_MEOW
        jmp PlayX
.n1     bcc .r
        cmp #110
        bcc .r
        cmp #126
        bcs .n2
        dec ox                  ; pasa por delante y se mete en lo oscuro
        rts
.n2     cmp #190
        bcs .n3
        lsr
        bcs .r
        lda oy
        cmp #26
        bcs .ey
        inc oy
        rts
.ey     lda #T_OJOS             ; solo se le ven los ojos
        sta ot
        rts
.n3     ldx #H_CL
        stx hg
        lsr
        bcs .r
        lda hy
        cmp #26
        bcs .in
        inc hy
        and #4
        asl
        sta hface
        rts
.in     lda #$90                ; dentro
        sta hy
.r      rts
.end    lda #2
        jmp ToPhase

; ============ FASE 3: el puente ============
        SUBROUTINE
Phase3  ldx loopn
        lda ScrS,x
        jsr Step                ; t2 = avance de este cuadro
        lda t2
        pha
        clc
        adc tm3                 ; fase de los tablones, 4 px por paso
        sta tm3
        lsr
        lsr
        and #3
        sta m1v
        inc hp                  ; distancia: 8 tramos
        lda hp
        cmp #215
        bcc .nd
        lda #0
        sta hp
        lda bar
        cmp #8
        bcs .nd
        inc bar
.nd     lda gx                  ; hueco
        beq .newg
        sec
        sbc t2
        beq .gout
        bcs .gst
.gout   lda dying
        bne .g0
        lda #17                 ; hueco superado
        sta pts
.g0     jsr Rand
        and #31
        adc #8
        sta tm1
        lda #0
.gst    sta gx
        jmp .can
.newg   lda tm1
        beq .gg
        dec tm1
        jmp .can
.gg     lda bar
        cmp #8
        bcs .can
        lda #192
        sta gx
; ---- canibal del puente de arriba
.can    lda bar
        cmp #8
        beq .leave
        lda ot
        bne .cact
        dec tm2
        bne .bone
        lda #T_CAN
        sta ot
        lda #150
        sta ox
        lda #61
        sta oy
        bne .bone
.leave  lda ot
        beq .bone
        inc ox                  ; al final, huye
        lda ox
        cmp #150
        bcc .bone
        lda #0
        sta ot
        beq .bone
.cact   lda oa
        bne .aim
        lda ox                  ; corre hasta ponerse encima
        sec
        sbc hx
        cmp #10
        bcc .stop
        dec ox
        bne .bone
.stop   lda ot+1
        bne .bone
        lda #T_CANT
        sta ot
        ldx loopn
        lda AimT,x
        sta oa
        lda #FX_MEOW            ; Michi avisa
        jsr PlayX
        jmp .bone
.aim    dec oa
        bne .bone
        lda ox                  ; suelta el femur
        sta ox+1
        lda #50
        sta oy+1
        lda #T_FEM
        sta ot+1
        lda #T_CAN
        sta ot
        lda #150                ; y sale corriendo otra vez desde lejos
        sta ox
        lda #FX_SPEAR
        jsr PlayX
.bone   lda ot+1
        beq .hero
        ldx loopn
        lda BonS,x
        jsr Step
        lda oy+1
        sec
        sbc t2
        sta oy+1
        cmp #16
        bcs .hero
        lda #0
        sta ot+1
.hero   pla
        sta t2
        lda #OFF
        sta m1y
        lda dying
        beq .al
        rts
.al     lda inv
        bne .nohit
        bit CXPPMM
        bpl .nohit
        lda ot+1
        beq .nohit
        lda hy                  ; el hueco tambien es P1: solo vale por encima del puente
        cmp #21
        bcc .nohit
        lda oy+1
        cmp #44
        bcs .nohit
        jmp Die
.nohit  lda bar                 ; cruzado: sigue andando hasta salir
        cmp #8
        bne .play
        lda gx
        ora ot+1
        bne .play
        lda hst
        bne .play
        sta t3
        lda #$80
        sta t4
        lda hx
        cmp #146
        bcc .run
        lda #21
        sta pts
        lda #FX_GOOD
        jsr PlayX
        lda #3
        jmp ToPhase
.play   jsr MoveX1
        lda hx
        cmp #100
        bcc .xl
        lda #100
        sta hx
        bne .xl
.run    jsr MoveX1
.xl     lda #0
        sta hface
        lda t3                  ; el boton tiene memoria: 8 cuadros
        beq .mem
        lda #9
        sta spr
.mem    lda spr
        beq .nomem
        dec spr
.nomem
        lda hst
        bne .air
        jsr OverGap
        bcs .solid
        lda #1                  ; se cae
        sta hst
        lda #5                  ; y el borde, 5 cuadros de gracia
        sta las
        lda #-6
        sta hvy
        lda #0
        sta hf
        beq .michi
.solid  ldx #H_RA
        lda frame
        and #7
        bne .ws
        lda #FX_STEP            ; pasos sobre madera
        jsr PlayX
        ldx #H_RA
.ws     lda frame
        and #4
        beq .wa
        ldx #H_RB
.wa     stx hg
        lda spr
        beq .michi
.salta  lda #0
        sta spr
        sta las
        lda #18
        sta hvy
        lda #1
        sta hst
        ldx #0
        stx hf
        lda #FX_JUMP
        jsr PlayX
        jmp .michi
.air    ldx #H_RJ
        stx hg
        lda las
        beq .nogra
        dec las
        lda spr
        bne .salta
.nogra
        jsr Fall
        lda hvy
        bpl .michi
        lda hy
        cmp #22
        bcs .michi
        cmp #17
        bcc .deep
        jsr OverGap
        bcc .michi
        lda #21
        sta hy
        lda #0
        sta hst
        beq .michi
.deep   cmp #7
        bcs .michi
        lda #6
        sta hy
        lda #0                  ; la lava no perdona ni parpadeando
        sta inv
        jmp Die
.michi  lda hx                  ; Michi asoma de la mochila: M1 plateado
        clc
        adc #4                  ; los misiles salen 4 pixeles antes que P0
        sta m1x
        lda hy
        adc #4
        sta m1y
        rts
; C=0 si los pies estan sobre el hueco
OverGap lda hx                  ; centro del heroe + 32
        clc
        adc #34                 ; 3 pixeles de perdon en cada borde
        sec
        sbc gx
        cmp #26
        rts

; ============ FASE 4: la montana loca ============
        SUBROUTINE
Phase4  lda hp
        sta bar
        bne .fight
        jmp .agony
.fight  lda dying
        beq .al
        jmp .world
.al     jsr MoveX1
        lda #0
        sta hface
        lda hx
        cmp #18
        bcs .x1
        lda #18
.x1     cmp #135
        bcc .x2
        lda #134
.x2     sta hx
        ldx #H_UA
        lda t4
        and #$C0
        beq .p
        lda frame
        and #8
        beq .p
        inx
.p      lda t4
        and #$20
        beq .st
        ldx #H_D
.st     stx hg
        lda spr
        beq .rdy
        dec spr
        bpl .world
.rdy    lda hold
        beq .world
        cpx #H_D
        beq .world
        lda #22                 ; recarga
        sta spr
        lda hx
        clc
        adc #11
        sta m0x
        lda #11
        sta m0y
        lda #FX_GUN
        jsr PlayX
.world  lda m0y
        cmp #OFF
        beq .nos
        adc #3
        cmp #72
        bcc .ss
        lda #OFF
.ss     sta m0y
.nos
; ---- piedras: bola
        lda bly
        cmp #OFF
        bne .bf
        lda tm2
        beq .bn
        dec tm2
        jmp .be
.bn     ldx loopn
        lda PieT,x
        sta tm2
        lda rnd
        and #31
        sbc #12
        clc
        adc hx
        sta blx
        lda #78
        bne .bs
.bf     ldx loopn
        lda PieS,x
        jsr Step
        lda bly
        sec
        sbc t2
        bcs .bs
        lda #OFF
.bs     sta bly
.be
; ---- golpes al heroe
        lda dying
        ora inv
        bne .safe
        bit CXPPMM
        bmi .die
        bit CXP0FB
        bvs .die
        lda las
        beq .safe
        bit CXM1P
        bpl .safe
.die    jmp Die
.safe   lda sub
        beq .eyes
        jmp Mouth
; ---- ojos: oa, oa+1 = impactos que quedan; oa+2 = cual toca; tm1 = reloj
.eyes   dec tm1
        ldx oa+2
        lda tm1
        bne .cyc
        sta ot
        sta las
        txa                     ; cambia de ojo, si el otro vive
        eor #1
        tax
        lda oa,x
        bne .ok
        txa
        eor #1
        tax
.ok     stx oa+2
        ldy loopn
        lda OjoT,y
        sta tm1
.cyc    cmp #150
        bcs .shut
        ldy #T_OJO
        cmp #150-10
        bcs .fl
        lda flash
        cmp #28
        bcc .op
.fl     ldy #T_BOOM2
.op     sty ot
        lda #51
        sta oy
        lda EyeX,x
        sta ox
        clc
        adc #8
        sta t1
        lda tm1
        cmp #100                ; 0,8 s desde que se abre
        bcs .nolas
        cmp #62
        bcc .nolas
        cmp #99
        bne .l1
        lda #FX_LASER
        jsr PlayX
.l1     lda t1
        sta m1x
        lda #-12
        sta m1y
        lda #1
        sta las
        bne .aim
.shut   lda #0
        sta ot
.nolas  lda #0
        sta las
        jsr Peek
.aim    bit CXM0P
        bpl .r
        lda ot
        cmp #T_OJO
        bne .r
        lda m0y
        cmp #48
        bcc .r
        cmp #OFF
        bcs .r
        lda #OFF
        sta m0y
        lda flash
        bne .r
        lda #40                 ; aturdida: no nota otro hasta que se le pasa
        sta flash
        lda #FX_HIT
        jsr PlayX
        dec hp
        ldx oa+2
        dec oa,x
        beq .muerto
        lda oa,x                ; cada dos impactos, lo cierra de dolor
        lsr
        bcs .r
        lda #1
        sta tm1
        rts
.muerto
        lda #25                 ; ojo cerrado para siempre
        sta pts
        lda #1
        sta tm1
        lda #FX_BOOM
        jsr PlayX
        lda oa
        ora oa+1
        bne .r
        sta ot
        sta las
        lda #6                  ; ciega: ahora, la boca
        sta hp
        inc sub
        lda #100
        sta tm1
        lda #40
        sta flash
        lda #FX_ROAR
        jmp PlayX
.r      rts
; ---- agonia
.agony  lda #0
        sta ot+1
        lda #OFF
        sta m0y
        sta bly
        lda #60
        sta inv
        ldx loopn               ; 2.500 puntos, 1, 2, 4 u 8 veces
        lda tm1
        cmp BoPt,x
        bcc .np
        lda #29
        sta pts
.np     lda frame
        and #15
        bne .n1
        lda #FX_BOOM
        jsr PlayX
        lda #40
        sta flash
        lda rnd
        and #63
        adc #44
        sta ox
        lda rnd
        and #31
        adc #24
        sta oy
        lda #T_BOOM2
        sta ot
.n1     dec tm1
        bne .r
        lda #ST_DAWN
        sta state
        lda #150
        sta stmr
        sta hold
        lda #FX_MEOW
        jmp PlayX

; ---- boca: sub 1 cerrada, 2 abierta. ot = garganta, ot+1 = roca que rebota
        SUBROUTINE
Mouth   lda #0
        sta las
        jsr Peek
        dec tm1
        bne .st
        lda sub
        eor #3
        sta sub
        tay
        lsr
        lda #0
        bcs .cl
        lda #FX_THUN2
        jsr PlayX
        lda ot+1
        bne .op
        lda #76                 ; escupe una roca hacia el heroe
        sta ox+1
        ldx #1
        cmp hx
        bcc .rd
        ldx #$FF
.rd     stx oa+2
        lda #0
        sta tm3
        lda #T_ROCA
        sta ot+1
.op     lda #27
        sta oy
        lda #72
        sta ox
        lda #T_GARG
.cl     sta ot
        lda loopn
        asl
        adc sub
        tay
        lda BocT-1,y
        sta tm1
.st     lda ot+1                ; la roca
        beq .hit
        inc tm3
        lda tm3
        lsr
        and #31
        tay
        cpy #16
        bcc .b
        tya
        eor #31
        tay
.b      lda Bnc,y
        ldx tm3
        cpx #24
        bcs .b2
        lda #14                 ; sale de la boca
        cpx #12
        bcs .b2
        lda #20
.b2     sta oy+1
        ldx loopn
        lda RocS,x
        jsr Step
        lda ox+1
        ldx oa+2
        bmi .iz
        clc
        adc t2
        bne .s
.iz     sec
        sbc t2
.s      sta ox+1
        cmp #8
        bcc .off
        cmp #148
        bcc .hit
.off    lda #0
        sta ot+1
.hit    lda ot
        beq .r
        ldy #T_GARG
        lda flash
        cmp #28
        bcc .g
        ldy #T_BOOM2
.g      sty ot
        bit CXM0P
        bpl .r
        lda m0y
        cmp #21
        bcc .r
        cmp #OFF
        bcs .r
        lda #OFF
        sta m0y
        lda flash
        bne .r
        lda #40                 ; aturdida: no nota otro hasta que se le pasa
        sta flash
        lda #FX_HIT
        jsr PlayX
        dec hp
        beq .fin
        lda hp                  ; cada dos impactos, cierra la boca
        lsr
        bcs .r
        lda #1
        sta tm1
        rts
.fin    lda #150
        sta tm1
        lda #FX_ROAR
        jmp PlayX
.r      rts
; Michi en la mochila (fase 4)
        SUBROUTINE
Peek    lda hx
        clc
        adc #2
        sta m1x
        lda hy
        adc #5
        ldx hg
        cpx #H_D
        bne .n
        sbc #4
.n      ldx dying
        beq .k
        lda #OFF
.k      sta m1y
        rts

; ============ utilidades ============
        SUBROUTINE
; velocidad en 1/8 de pixel -> t2 = pixeles de este cuadro (respeta X)
        SUBROUTINE
Step    sta t1
        lsr
        lsr
        lsr
        sta t2
        lda t1
        and #7
        sta t1
        lda frame               ; reparto regular
        and #7
        tay
        lda Dith,y
        cmp t1
        bcs .n
        inc t2
.n      rts
; mueve hx t2 pixeles
        SUBROUTINE
MoveX1  lda #1
        sta t2
MoveX   lda t4
        bpl .nr
        lda #0
        sta hface
        lda hx
        clc
        adc t2
        cmp #146
        bcc .s1
        lda #146
.s1     sta hx
.nr     bit t4
        bvc .nl
        lda #8
        sta hface
        lda hx
        sec
        sbc t2
        cmp #8
        bcs .s2
        lda #8
.s2     sta hx
.nl     rts
; gravedad: 1/16 de fila
        SUBROUTINE
Fall    lda hvy
        cmp #-24
        beq .m
        dec hvy
.m      lda hf
        clc
        adc hvy
        pha
        and #15
        sta hf
        pla
        ldx #4
.s      cmp #$80
        ror
        dex
        bne .s
        clc
        adc hy
        sta hy
        rts
        SUBROUTINE
Die     lda inv
        ora dying
        bne .r
        lda #70
        sta dying
        lda #0
        sta hst
        lda #OFF
        sta m1y
        lda #FX_DEAD
        jmp PlayX
.r      rts
; ============ sonido ============
        SUBROUTINE              ; A = efecto (11 o mas: canal 1); manda el numero mayor; respeta X
PlayX   cmp #11
        bcs .c1
        cmp sfx
        bcc .r
        sta sfx
        lda #0
        sta sfxt
.r      rts
.c1     cmp sfx+1
        bcc .r
        sta sfx+1
        lda #0
        sta sfxt+1
        rts

; ============ datos ============
Dith    .byte 0,4,2,6,1,5,3,7
        include "huecos.asm"
ResT    .byte 250,225,200,175
SpwT    .byte 110,90,76,64
FallS   .byte 4,4,5,6, 6,7,9,11        ; femur y calavera, por bucle
ShV     .byte 6,0,0,0,0,0,0,0,-6
LanS    .byte 11,13,15,18
RunS    .byte 6,7,9,10
EspT    .byte 70,60,50,42
WavQ    .byte 4,5,6,7
ScrS    .byte 10,14,18,22
AimT    .byte 44,40,36,32
BonS    .byte 5,6,7,8
PieT    .byte 170,135,105,85
PieS    .byte 6,7,9,10
OjoT    .byte 200,190,182,174
EyeX    .byte 48,96
BocT    .byte 80,130,65,115,50,105,40,95
RocS    .byte 6,7,9,10
Bnc     .byte 1,2,4,5,6,7,8,8,9,9,10,10,10,11,11,11
BoPt    .byte 150,149,147,143
FX_THUN2 = FX_RUMB
