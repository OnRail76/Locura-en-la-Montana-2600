; Generado por tools/gen_text.py: ninguna columna puede cruzar pagina
BMMIC
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $1E,$0E,$0F,$0F,$0F,$0F,$07,$07,$03,$01,$07,$1F,$0F,$1F,$1C,$1C,$1F,$1F,$0F,$0F,$0E,$0C
        .byte $F7,$F7,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$E7,$DB,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FE,$F8,$E0,$80,$E0,$F8,$F0,$F8,$38,$38,$F8,$F8,$F0,$F0,$70,$30
        .byte $FF,$FF,$FF,$FF,$E0,$80,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $80,$E0,$F0,$F8,$F0,$78,$38,$38,$78,$70,$E0,$E0,$EC,$FC,$78,$00,$00,$00,$00,$00,$00,$00
BMLOC
        .byte $FE,$C0,$C0,$C0,$C0,$C0,$C0
        .byte $7C,$C6,$C6,$C6,$C6,$C6,$7C
        .byte $7E,$C0,$C0,$C0,$C0,$C0,$7E
        .byte $7C,$C6,$C6,$C6,$C6,$C6,$C6
        .byte $C6,$CC,$D8,$FC,$C6,$C6,$FC
        .byte $C6,$C6,$C6,$FE,$C6,$C6,$7C
BMNTA
        .byte $11,$11,$11,$11,$15,$1B,$11
        .byte $39,$45,$45,$45,$45,$45,$39
        .byte $11,$11,$11,$31,$51,$91,$17
        .byte $11,$11,$11,$1F,$11,$11,$CE
        .byte $45,$4D,$55,$65,$4D,$01,$38
        .byte $10,$10,$10,$F0,$10,$10,$E0
        ALIGN 256
; texto de 48 px: X = lineas-1, punteros en sp
        SUBROUTINE
Text48  stx t1
        sta WSYNC
        ldx #11
.w      dex
        bne .w
        nop
        nop
        nop
.tl     lda t1                  ; 76 ciclos exactos por linea
        lsr
        tay
        lda (sp),y
        sta GRP0
        lda (sp+2),y
        sta GRP1
        lda (sp+4),y
        sta GRP0
        lda (sp+6),y
        sta t2
        lda (sp+8),y
        tax
        lda (sp+10),y
        tay
        lda t2
        sta GRP1
        stx GRP0
        sty GRP1
        sta GRP0
        dec t1
        bpl .tl
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        rts
        ALIGN 256
BMDRA
        .byte $FF,$7F,$3F,$1F,$0F,$0F,$07,$07,$03,$03,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $FF,$FF,$FF,$C0,$B7,$A2,$80,$CE,$E4,$F0,$FF,$FF,$FF,$7E,$7C,$38,$19,$0F,$0F,$07,$01,$00,$00,$00,$00
        .byte $FF,$FF,$FF,$00,$77,$22,$00,$EE,$44,$00,$FF,$FF,$DF,$07,$1F,$7F,$FF,$FF,$FF,$FF,$FF,$7F,$3F,$0F,$03
        .byte $FF,$FF,$FF,$00,$EE,$44,$00,$77,$22,$00,$FF,$FF,$FB,$E0,$F8,$FE,$FF,$FF,$FF,$FF,$FF,$FE,$FC,$F0,$C0
        .byte $FF,$FF,$FF,$03,$ED,$45,$01,$73,$27,$0F,$FF,$FF,$FF,$7E,$3E,$1C,$98,$F0,$F0,$E0,$80,$00,$00,$00,$00
        .byte $FF,$FE,$FC,$F8,$F0,$F0,$E0,$E0,$C0,$C0,$80,$80,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
