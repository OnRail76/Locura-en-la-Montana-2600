; Generado por tools/gen_text.py: no editar a mano
FONT                            ; 5 filas por letra, de abajo arriba, repetida en los dos nibbles
        .byte $00,$00,$00,$00,$00  ;  
        .byte $AA,$AA,$EE,$AA,$EE  ; A
        .byte $CC,$AA,$CC,$AA,$CC  ; B
        .byte $EE,$88,$88,$88,$EE  ; C
        .byte $CC,$AA,$AA,$AA,$CC  ; D
        .byte $EE,$88,$CC,$88,$EE  ; E
        .byte $88,$88,$CC,$88,$EE  ; F
        .byte $EE,$AA,$AA,$88,$EE  ; G
        .byte $AA,$AA,$EE,$AA,$AA  ; H
        .byte $EE,$44,$44,$44,$EE  ; I
        .byte $EE,$88,$88,$88,$88  ; L
        .byte $AA,$AA,$EE,$EE,$AA  ; M
        .byte $AA,$AA,$AA,$AA,$CC  ; N
        .byte $EE,$AA,$AA,$AA,$EE  ; O
        .byte $88,$88,$EE,$AA,$EE  ; P
        .byte $AA,$AA,$CC,$AA,$CC  ; R
        .byte $EE,$22,$EE,$88,$EE  ; S
        .byte $44,$44,$44,$44,$EE  ; T
        .byte $EE,$AA,$AA,$AA,$AA  ; U
        .byte $44,$AA,$AA,$AA,$AA  ; V
        .byte $AA,$AA,$44,$AA,$AA  ; X
        .byte $44,$44,$44,$AA,$AA  ; Y
        .byte $AA,$AA,$CC,$00,$EE  ; ~
STR                             ; letra*5; bit 7 = ultima
TXELA = 0
        .byte 0,0,0,25,60,0,50,133  ;    EN LA
TXPUL = 8
        .byte 70,90,50,80,5,0,30,90,25,35,193  ; PULSA FUEGO
TXNOR = 19
        .byte 0,0,0,60,65,75,55,5,178  ;    NORMAL
TXAPO = 28
        .byte 0,0,25,100,70,25,75,85,193  ;   EXPERTO
TXF1 = 37
        .byte 0,0,0,30,5,80,25,0,173  ;    FASE I
TXF2 = 46
        .byte 0,0,30,5,80,25,0,45,173  ;   FASE II
TXF3 = 55
        .byte 0,0,30,5,80,25,0,45,45,173  ;   FASE III
TXF4 = 65
        .byte 0,0,30,5,80,25,0,45,223  ;   FASE IV
TXN1 = 74
        .byte 0,25,50,0,5,80,15,25,60,80,193  ;  EL ASCENSO
TXN2 = 85
        .byte 50,5,0,25,55,10,65,80,15,5,20,133  ; LA EMBOSCADA
TXN3 = 97
        .byte 70,90,25,60,85,25,0,50,5,95,133  ; PUENTE LAVA
TXN4 = 108
        .byte 55,65,60,85,5,110,5,0,50,65,15,133  ; MONTA~A LOCA
TXGO = 120
        .byte 0,35,5,55,25,0,0,65,95,25,203  ;  GAME  OVER
TXSIN = 131
        .byte 0,80,45,60,0,75,5,80,85,75,193  ;  SIN RASTRO
TXT1 = 142
        .byte 0,0,95,5,80,0,80,65,50,193  ;   VAS SOLO
TXT2 = 152
        .byte 65,0,25,80,65,0,15,75,25,25,208  ; O ESO CREES
TXT3 = 163
        .byte 80,25,0,40,5,0,15,65,50,5,20,193  ; SE HA COLADO
TXT4 = 175
        .byte 0,55,45,5,90,0,55,45,5,218  ;  MIAU MIAU
TXAMA = 185
        .byte 0,0,5,55,5,60,25,15,153  ;   AMANECE
TXTU = 194
        .byte 0,55,45,15,40,45,0,105,0,85,218  ;  MICHI Y TU
BMT                             ; pagina, 6 columnas, lineas-1
        .byte >BMDRA,<(BMDRA+0),<(BMDRA+25),<(BMDRA+50),<(BMDRA+75),<(BMDRA+100),<(BMDRA+125),49
        .byte >BMMIC,<(BMMIC+0),<(BMMIC+22),<(BMMIC+44),<(BMMIC+66),<(BMMIC+88),<(BMMIC+110),43
        .byte >BMLOC,<(BMLOC+0),<(BMLOC+7),<(BMLOC+14),<(BMLOC+21),<(BMLOC+28),<(BMLOC+35),13
        .byte >BMNTA,<(BMNTA+0),<(BMNTA+7),<(BMNTA+14),<(BMNTA+21),<(BMNTA+28),<(BMNTA+35),13
