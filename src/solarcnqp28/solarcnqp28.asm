;*******************************************************************************
; SOLAR CONQUEROR — BALLY ASTROCADE PROTOTYPE 28 CARTRIDGE
;*******************************************************************************
; Hardware   : Bally Astrocade, Z80, 8 KB cartridge at $2000–$3FFF
; Interpreter: Indexed sound commands; dispatcher $3702
; Original   : solarcnqp28.bin — SHA-1 90900ec2c1fb9d476db22fd479400a6315230f9f
; Build      : zmac v1.3; ./build.sh or build.bat; compare complete 8 KB
; Revision   : v20261204-0015
;
; Native Z80 instructions, named routines, sound command records and ROM data.
; Unclassified byte records retain original addresses for further RE.
;*******************************************************************************
        INCLUDE "HVGLIB.H"

; Original sound RAM addresses; no storage allocated.
RAM_SOUND_EVENTS_HIGH             EQU $4F42
RAM_SOUND_STREAM                  EQU $4F44
RAM_SOUND_SAVED_STREAM            EQU $4F46
RAM_SOUND_PRIORITY                EQU $4F48
RAM_SOUND_AUX_COUNTDOWN           EQU $4F49
RAM_SOUND_COUNTDOWN               EQU $4F4A
RAM_SOUND_MODULATOR_1             EQU $4F4B
RAM_SOUND_MODULATOR_2             EQU $4F53

; Sound command vocabulary for this cartridge revision.
SND_PORT_10                       EQU $00
SND_PORT_11                       EQU $01
SND_PORT_12                       EQU $02
SND_PORT_13                       EQU $03
SND_PORT_14                       EQU $04
SND_PORT_15                       EQU $05
SND_PORT_16                       EQU $06
SND_PORT_17                       EQU $07
SND_WRITE_BLOCK                   EQU $08
SND_MODULATOR_1                   EQU $09
SND_MODULATOR_2                   EQU $0A
SND_AUX_COUNTDOWN                 EQU $0B
SND_YIELD                         EQU $0C
SND_END                           EQU $0D
SND_JUMP                          EQU $0E

        ORG     $2000

;*******************************************************************************
; Cartridge startup metadata and restart vectors
;*******************************************************************************

CART_HEADER:
        DB      $55,$18,$02,$86,$20,$1C,$20

RST08_VECTOR:
        JP      RST08_RANDOM_2BIT
RST10_VECTOR:
        JP      $2E60
RST18_VECTOR:
        JP      $2E60
RST20_VECTOR:
        JP      $2E60
RST28_VECTOR:
        JP      $2E60
RST30_VECTOR:
        JP      $2E60

; Unclassified cartridge regions (incremental RE).
UNCLASSIFIED_2019:
        DB      $00,$90,$20,$FF,$1B,$00,$4F,$B0,$00,$00,$FF,$4B,$86,$20,$74,$20 ; $2019
        DB      $3E,$80,$18,$02,$3E,$40,$32,$36,$4F,$FF,$4D,$67,$20,$01,$F3,$4F ; $2029
        DB      $3A,$F3,$4F,$47,$3D,$FE,$04,$30,$F0,$21,$26,$4F,$36,$07,$23,$10 ; $2039
        DB      $FB ; $2049

;*******************************************************************************
; Interrupt initialization and game entry
;*******************************************************************************

INIT_INTERRUPTS:
        DI
        LD      A,$1A
        OUT     ($0D),A
        LD      A,$20
        LD      I,A
        JP      NATIVE_21DD

TEXT_EASY:
        DB      "EASY",0

TEXT_MEDIUM:
        DB      "MEDIUM",0

TEXT_HARD:
        DB      "HARD",0

TEXT_NUMBER_OF_PLAYERS:
        DB      "# OF PLAYERS",0

;*******************************************************************************
; Original menu pointer words.
;*******************************************************************************

MENU_POINTER_TABLE:
        DW      $207A
        DW      $2056
        DW      $2029
        DW      $2080
        DW      $205B
        DW      $2032
        DW      $0000
        DW      $2062
        DW      $202D

TEXT_GAME_TITLE:
        DB      "CONQUERER",0

;*******************************************************************************
; Interrupt context save and restore
;*******************************************************************************

IRQ_SAVE_CONTEXT:
        PUSH    AF
        PUSH    BC
        PUSH    DE
        PUSH    HL
        PUSH    IX
        PUSH    IY
        EX      AF,AF'
        PUSH    AF
        EXX
        PUSH    BC
        PUSH    DE
        PUSH    HL
        CALL    NATIVE_20B1
        POP     HL
        POP     DE
        POP     BC
        EXX
        POP     AF
        EX      AF,AF'
        POP     IY
        POP     IX
        POP     HL
        POP     DE
        POP     BC
        POP     AF
        EI
        RET

NATIVE_20B1:
        LD      A,($4F1F)
        OR      $00
        OUT     ($09),A
        LD      A,($4F36)
        RRA
        JP      NC,NATIVE_2139
        LD      A,($4FEB)
        AND     $07
        CALL    Z,NATIVE_2185
        CALL    NATIVE_21A0
        CALL    NATIVE_2194
        LD      A,($4FEB)
        RRA
        JR      C,NATIVE_2106
        LD      HL,$4DC9
        CALL    NATIVE_338B
        LD      HL,$4DF3
        CALL    NATIVE_338B
        LD      HL,$4E1D
        CALL    NATIVE_338B
        LD      HL,$4E47
        CALL    NATIVE_338B
        LD      HL,$4E71
        CALL    NATIVE_338B
        LD      HL,$4E9B
        CALL    NATIVE_338B
        LD      HL,$4EC5
        CALL    NATIVE_338B
        LD      HL,$4EEF
        CALL    NATIVE_338B
        JP      NATIVE_2172

NATIVE_2106:
        LD      HL,$4DDE
        CALL    NATIVE_338B
        LD      HL,$4E08
        CALL    NATIVE_338B
        LD      HL,$4E32
        CALL    NATIVE_338B
        LD      HL,$4E5C
        CALL    NATIVE_338B
        LD      HL,$4E86
        CALL    NATIVE_338B
        LD      HL,$4EB0
        CALL    NATIVE_338B
        LD      HL,$4EDA
        CALL    NATIVE_338B
        LD      HL,$4F04
        CALL    NATIVE_338B
        JP      NATIVE_2172

NATIVE_2139:
        LD      HL,$4E67
        CALL    NATIVE_338B
        CALL    NATIVE_3019
        LD      A,($4FEB)
        RRA
        JR      C,NATIVE_215D
        LD      HL,$4EDA
        CALL    NATIVE_338B
        LD      HL,$4EEC
        CALL    NATIVE_338B
        LD      HL,$4F09
        CALL    $3490
        JP      NATIVE_216C

NATIVE_215D:
        CALL    NATIVE_2DE1
        LD      HL,$4EC9
        CALL    NATIVE_338B
        LD      HL,$4EFD
        CALL    NATIVE_338B

NATIVE_216C:
        CALL    NATIVE_300A
        CALL    NATIVE_2B33

NATIVE_2172:
        CALL    $3696
        LD      A,($4F1F)
        OUT     ($09),A
        JP      $0200

;*******************************************************************************
; Two four-byte palette records.
;*******************************************************************************

GAME_PALETTES:
        DB      $63,$7D,$F4,$00,$63,$7D,$F4,$00

NATIVE_2185:
        LD      HL,$4F10
        LD      A,(HL)
        OUT     ($03),A
        INC     HL
        LD      A,(HL)
        OUT     ($01),A
        INC     HL
        LD      A,(HL)
        OUT     ($00),A
        RET

NATIVE_2194:
        LD      A,($4F36)
        BIT     1,A
        RET     Z
        LD      A,($4F10)
        OUT     ($04),A
        RET

NATIVE_21A0:
        LD      A,($4FEB)
        AND     $07
        RET     NZ
        LD      HL,$4F36
        BIT     1,(HL)
        RET     NZ
        LD      DE,$4F13
        LD      A,(DE)
        CP      $50
        JR      C,NATIVE_21BC
        SET     1,(HL)
        LD      A,$02
        LD      ($4FD5),A
        RET

NATIVE_21BC:
        AND     $03
        LD      C,A
        LD      B,$00
        EX      DE,HL
        LD      A,(HL)
        INC     (HL)
        SRL     A
        SRL     A
        ADD     A,$52
        LD      E,A
        LD      D,$4D
        LD      HL,$21D9
        ADD     HL,BC
        LD      A,(HL)
        EX      DE,HL
        LD      (HL),A
        LD      C,$28
        ADD     HL,BC
        LD      (HL),A
        RET
        DB      $40,$50,$54,$55 ; $21D9

NATIVE_21DD:
        LD      A,($4F25)
        RST     $38
        DB      INDEXB+1
        DW      $4F1F
        LD      (HL),$00
        LD      A,($4F25)
        RST     $38
        DB      INDEXB+1
        DW      $4F31
        LD      (HL),$00
        LD      HL,$4F36
        SET     0,(HL)
        DB      $FF,$00,$17,$B0,$A4,$C8,$19,$B8,$22,$05,$E7,$28,$1D,$00,$00,$A0 ; $21F4
        DB      $58,$AA,$1D,$10,$03,$80,$40,$00,$05,$B8,$26,$35,$3C,$46,$2C,$83 ; $2204
        DB      $22,$1D,$28,$54,$50,$04,$00,$1D,$00,$46,$20,$03,$00,$1D,$00,$47 ; $2214
        DB      $14,$01,$AA,$1D,$00,$4C,$20,$03,$00,$1D,$00,$4D,$1E,$01,$55,$1D ; $2224
        DB      $00,$52,$20,$03,$00,$1D,$00,$53,$0F,$01,$FF,$1D,$7F,$48,$04,$02 ; $2234
        DB      $FF,$1D,$80,$4A,$02,$0C,$55,$1D,$85,$4B,$04,$03,$55,$1D,$86,$4D ; $2244
        DB      $02,$09,$FF,$1D,$8B,$4E,$02,$02,$FF,$1D,$8C,$50,$02,$06,$55,$05 ; $2254
        DB      $92,$26,$19,$7D,$21,$02,$3E,$A4,$32,$1F,$4F,$CD,$E7,$26,$FB,$FF ; $2264
        DB      $43,$B8,$22,$FF,$45,$4F,$26,$CD,$93,$36,$CD,$4C,$32,$18,$EC,$53 ; $2274
        DB      $50,$45,$45,$44,$00,$21,$36,$4F,$CB,$86,$CB,$8E,$AF,$32,$1F,$4F ; $2284
        DB      $FF,$07,$95,$28,$FB,$CD,$C0,$30,$FF,$43,$B8,$22,$FF,$45,$EA,$25 ; $2294
        DB      $CD,$ED,$2B,$CD,$93,$36,$CD,$80,$29,$CD,$C0,$22,$CD,$45,$24,$CD ; $22A4
        DB      $32,$27,$18,$E0,$00,$00,$00,$00,$00,$00,$00,$00,$CD,$B1,$23,$47 ; $22B4
        DB      $CB,$78,$C8,$DD,$4E,$07,$CB,$79,$C0,$CB,$70,$C2,$4F,$23,$CB,$68 ; $22C4
        DB      $C2,$69,$23,$CB,$59,$C2,$69,$23,$DD,$36,$06,$03,$0E,$00,$78,$E6 ; $22D4
        DB      $0F,$FF,$5B,$C1,$23,$E6,$03,$FF,$5D,$D9,$23,$2A,$C5,$4E,$19,$BC ; $22E4
        DB      $38,$6A,$7C,$DD,$BE,$03,$28,$01,$0C,$22,$C5,$4E,$78,$E6,$03,$CB ; $22F4
        DB      $60,$28,$02,$F6,$04,$FF,$5B,$C9,$23,$E6,$03,$FF,$5D,$41,$24,$2A ; $2304
        DB      $C7,$4E,$19,$BC,$38,$46,$7C,$FE,$09,$38,$41,$DD,$BE,$05,$28,$01 ; $2314
        DB      $0C,$22,$C7,$4E,$0D,$F8,$DD,$34,$01,$DD,$5E,$03,$DD,$56,$05,$78 ; $2324
        DB      $E6,$03,$DD,$CB,$00,$76,$21,$F0,$38,$20,$0A,$21,$D0,$38,$47,$DD ; $2334
        DB      $7E,$01,$E6,$0C,$B0,$01,$07,$00,$C3,$5A,$26,$DD,$CB,$07,$9E,$DD ; $2344
        DB      $36,$06,$03,$DD,$34,$00,$DD,$CB,$00,$56,$28,$CD,$DD,$36,$00,$00 ; $2354
        DB      $DD,$CB,$07,$FE,$C9,$78,$E6,$03,$47,$C5,$CD,$94,$23,$CD,$54,$31 ; $2364
        DB      $CD,$A6,$23,$CD,$A9,$2D,$C1,$78,$FF,$5D,$E5,$23,$4F,$04,$AF,$37 ; $2374
        DB      $17,$10,$FD,$DD,$B6,$01,$DD,$77,$01,$DD,$36,$00,$C0,$C3,$8A,$2E ; $2384
        DB      $CD,$B1,$23,$E6,$03,$FF,$5B,$DD,$23,$62,$6B,$DD,$4E,$03,$DD,$46 ; $2394
        DB      $05,$C9,$CD,$B1,$23,$E6,$03,$FF,$5B,$B9,$23,$18,$EC,$DD,$21,$C3 ; $23A4
        DB      $4E,$DD,$7E,$00,$C9,$0E,$05,$10,$07,$12,$09,$14,$0B,$00,$00,$00 ; $23B4
        DB      $00,$00,$00,$00,$00,$00,$01,$80,$00,$40,$00,$20,$00,$00,$FF,$80 ; $23C4
        DB      $FF,$C0,$FF,$E0,$FF,$9C,$9A,$98,$96,$08,$05,$0A,$07,$0C,$09,$0E ; $23D4
        DB      $0B,$04,$03,$02,$01 ; $23E4

NATIVE_23E9:
        SET     0,B
        LD      A,($4F0D)
        BIT     6,A
        JP      NZ,NATIVE_255F
        LD      IX,$4EC3
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_255F
        LD      HL,$4F41
        SET     1,(HL)
        RST     $08
        LD      D,A
        LD      A,($4E65)
        CP      $2E
        LD      A,$09
        JR      NC,NATIVE_2415
        LD      A,D
        RST     $38
        DB      INDEXB+1
        DW      $2441
        SET     4,D

NATIVE_2415:
        LD      (IX+$05),A
        RST     $38
        DB      RANGED+1,$8C
        LD      (IX+$03),A
        CALL    $2439
        LD      B,C
        LD      A,($4E63)
        CALL    $2439
        LD      A,C
        CP      B
        LD      A,$80
        JR      Z,NATIVE_2434
        SET     3,A
        JR      C,NATIVE_2434
        XOR     $0C

NATIVE_2434:
        OR      D
        LD      (IX+$00),A
        RET

;*******************************************************************************
; Repeated subtraction by 50.
;*******************************************************************************

DIVIDE_BY_50:
        LD      C,$FF

NATIVE_243B:
        INC     C
        SUB     $32
        JR      NC,NATIVE_243B
        RET
        DB      $58,$54,$50,$4C,$DD,$21,$E6,$4E,$DD,$4E,$07,$CB,$79,$C0,$DD,$46 ; $2441
        DB      $00,$CB,$78,$C8,$CB,$70,$C2,$05,$25,$CB,$68,$C2,$20,$25,$CB,$59 ; $2451
        DB      $C2,$20,$25,$0E,$00,$FD,$21,$60,$4E,$D9,$FD,$7E,$03,$DD,$96,$03 ; $2461
        DB      $30,$02,$ED,$44,$57,$FD,$7E,$05,$DD,$96,$05,$30,$02,$ED,$44,$67 ; $2471
        DB      $2E,$40,$5D,$CB,$3C,$28,$0C,$CB,$3A,$20,$F8,$CB,$3D,$CB,$3C,$20 ; $2481
        DB      $FA,$18,$06,$CB,$3B,$CB,$3A,$20,$FA,$E5,$D9,$D1,$2A,$E8,$4E,$FD ; $2491
        DB      $7E,$03,$94,$DC,$45,$25,$C6,$04,$FE,$08,$38,$0F,$19,$7C,$FE,$A0 ; $24A1
        DB      $30,$64,$DD,$BE,$03,$28,$01,$0C,$22,$E8,$4E,$D9,$D5,$D9,$D1,$2A ; $24B1
        DB      $EA,$4E,$FD,$7E,$05,$94,$DC,$45,$25,$C6,$02,$FE,$04,$38,$13,$19 ; $24C1
        DB      $7C,$FE,$08,$38,$41,$FE,$57,$30,$3D,$DD,$BE,$05,$28,$01,$0C,$22 ; $24D1
        DB      $EA,$4E,$0D,$F8,$CD,$44,$2A,$DD,$7E,$00,$E6,$03,$DD,$5E,$03,$DD ; $24E1
        DB      $56,$05,$01,$07,$00,$DD,$CB,$00,$76,$21,$08,$39,$28,$03,$21,$10 ; $24F1
        DB      $39,$C3,$5A,$26,$DD,$CB,$07,$9E,$DD,$36,$06,$04,$DD,$34,$00,$DD ; $2501
        DB      $7E,$00,$E6,$03,$20,$D1,$DD,$36,$00,$00,$DD,$CB,$07,$FE,$C9,$DD ; $2511
        DB      $35,$01,$CD,$A6,$2B,$21,$40,$4F,$CB,$E6,$CD,$52,$2A,$CD,$4D,$25 ; $2521
        DB      $CD,$54,$31,$11,$10,$09,$CD,$50,$25,$CD,$A9,$2D,$01,$06,$00,$CD ; $2531
        DB      $8A,$2E,$18,$A3,$7A,$2F,$57,$7B,$2F,$5F,$13,$C9,$11,$09,$07,$DD ; $2541
        DB      $21,$E6,$4E,$62,$6B,$DD,$4E,$03,$DD,$46,$05,$C9,$06,$00 ; $2551

NATIVE_255F:
        LD      A,($4F0D)
        BIT     6,A
        RET     NZ
        LD      A,B
        CP      $0F
        RET     Z
        LD      A,($4EC3)
        LD      HL,$4EE6
        OR      (HL)
        LD      HL,$4EF8
        OR      (HL)
        LD      HL,$4ED5
        OR      (HL)
        RLA
        JR      C,NATIVE_2592
        LD      A,($4EE7)
        LD      HL,$4EF9
        OR      (HL)
        JR      NZ,NATIVE_2592
        LD      HL,$4F0D
        BIT     5,(HL)
        JR      Z,NATIVE_2592
        SET     4,(HL)
        SET     6,(HL)
        JP      NATIVE_3184

NATIVE_2592:
        LD      A,$01
        LD      ($4FD6),A
        LD      A,($4E60)
        AND     $B0
        CP      $80
        RET     NZ

;*******************************************************************************
; Select a native address using BIOS INDEXW.
;*******************************************************************************

OBJECT_INDEX_DISPATCH:
        RST     $08
        RST     $38
        DB      INDEXW+1
        DW      OBJECT_DISPATCH_TABLE
        EX      DE,HL
        JP      (HL)

;*******************************************************************************
; Four indexed native destinations.
;*******************************************************************************

OBJECT_DISPATCH_TABLE:
        DW      $26F9
        DW      $25AE
        DW      $2957
        DW      $23E9

NATIVE_25AE:
        SET     1,B
        LD      IX,$4EE6
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_255F
        LD      A,(IX+$01)
        AND     A
        JP      Z,NATIVE_255F
        LD      A,($4F11)
        RST     $38
        DB      INDEXW+1
        DW      $25E2
        RST     $38
        DB      RANGED+1,$00
        AND     E
        ADD     A,D
        CALL    NATIVE_2728
        LD      (IX+$05),A
        LD      (IX+$03),$93
        LD      (IX+$00),$80
        LD      HL,$4F40
        SET     3,(HL)
        RET
        DB      $0F,$25,$0F,$24,$1F,$13,$3F,$0C,$54,$97,$2F,$55,$24,$26,$56,$9B ; $25E2
        DB      $2F,$57,$28,$26,$58,$9F,$2F,$59,$2C,$26,$5A,$A3,$2F,$5B,$30,$26 ; $25F2
        DB      $4F,$BA,$2E,$50,$9D,$2E,$51,$1E,$26,$41,$49,$26,$06,$89,$22,$42 ; $2602
        DB      $5D,$25,$43,$C1,$2A,$0E,$DD,$21,$04,$DD,$21,$C0,$FF,$11,$FF,$C3 ; $2612
        DB      $EE,$33,$1E,$01,$18,$0A,$1E,$02,$18,$06,$1E,$03,$18,$02,$1E,$04 ; $2622
        DB      $3A,$25,$4F,$BB,$C0,$21,$60,$4E,$CB,$6E,$23,$28,$04,$78,$E6,$08 ; $2632
        DB      $47,$7E,$E6,$F0,$B0,$77,$C9,$21,$12,$4F,$CB,$CE,$C9,$01,$89,$22 ; $2642
        DB      $51,$56,$26,$C0,$FF,$11,$0F,$C9 ; $2652

;*******************************************************************************
; Update indexed coordinates and record flags.
;*******************************************************************************

OBJECT_UPDATE_COORDINATES:
        PUSH    HL
        POP     IY
        PUSH    IX
        POP     HL
        ADD     HL,BC
        PUSH    HL
        BIT     4,(HL)
        JR      NZ,NATIVE_2669
        LD      C,$05
        ADD     HL,BC

NATIVE_2669:
        PUSH    HL
        PUSH    IY
        POP     HL
        LD      C,A
        ADD     HL,BC
        ADD     HL,BC
        EX      (SP),HL
        CALL    NATIVE_2683
        EX      (SP),HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        POP     HL
        INC     HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        POP     HL
        SET     5,(HL)
        SET     7,(HL)
        RET

NATIVE_2683:
        LD      A,E
        AND     $03
        OR      $20
        INC     HL
        LD      (HL),A
        CALL    NATIVE_2E45
        INC     HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        RET
        DB      $21,$C4,$4A,$0E,$04,$06,$03,$E5,$EB,$CF,$28,$FD,$FF,$5D,$F5,$26 ; $2692
        DB      $EB,$11,$28,$00,$77,$19,$77,$19,$77,$19,$77,$1E,$C8,$19,$10,$E8 ; $26A2
        DB      $E1,$23,$0D,$20,$E0,$C9,$21,$54,$40,$0E,$08,$06,$10,$E5,$D9,$E1 ; $26B2
        DB      $FF,$77,$00,$E6,$07,$3C,$47,$11,$28,$00,$19,$10,$FD,$CF,$3C,$47 ; $26C2
        DB      $CF,$28,$FD,$07,$07,$10,$FC,$77,$D9,$23,$23,$10,$E0,$11,$20,$01 ; $26D2
        DB      $19,$0D,$20,$D7,$C9,$21,$10,$4F,$06,$03,$FF,$77,$00,$E6,$FB,$77 ; $26E2
        DB      $23,$10,$F7,$C9,$A0,$A5,$AF ; $26F2

NATIVE_26F9:
        SET     2,B
        LD      IX,$4EF8
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_255F
        LD      A,(IX+$01)
        AND     A
        JP      Z,NATIVE_255F
        LD      HL,$4F42
        SET     4,(HL)
        RST     $38
        DB      RANGED+1,$00
        AND     $3F
        ADD     A,$0C
        CALL    NATIVE_2728
        LD      (IX+$04),A
        LD      (IX+$03),$93
        LD      (IX+$00),$80
        RET

NATIVE_2728:
        LD      B,A
        SUB     $27
        CP      $0A
        LD      A,B
        RET     NC
        ADD     A,$0B
        RET
        DB      $CD,$53,$28,$47,$DD,$4E,$06,$CB,$79,$C0,$CB,$78,$C8,$CB,$70,$C2 ; $2732
        DB      $EB,$27,$CB,$68,$C2,$06,$28,$CB,$59,$C2,$06,$28,$E6,$0C,$57,$DD ; $2742
        DB      $7E,$04,$FE,$2E,$38,$04,$D6,$5C,$ED,$44,$D6,$12,$1E,$77,$38,$0E ; $2752
        DB      $D6,$06,$1E,$57,$38,$08,$D6,$06,$1E,$37,$38,$02,$1E,$17,$DD,$7E ; $2762
        DB      $03,$BB,$30,$02,$CB,$E0,$CB,$60,$20,$14,$16,$0C,$FE,$38,$38,$0E ; $2772
        DB      $16,$08,$FE,$58,$38,$08,$16,$04,$FE,$78,$38,$02,$16,$00,$78,$E6 ; $2782
        DB      $F3,$B2,$DD,$77,$00,$78,$E6,$0C,$BA,$28,$03,$DD,$35,$04,$7A,$1F ; $2792
        DB      $1F,$FF,$5D,$6B,$28,$CB,$60,$28,$02,$ED,$44,$5F,$17,$16,$00,$30 ; $27A2
        DB      $01,$15,$2A,$FA,$4E,$19,$7C,$CB,$60,$16,$94,$28,$02,$16,$90,$BA ; $27B2
        DB      $30,$39,$DD,$BE,$03,$22,$FA,$4E,$C8,$CD,$44,$2A,$DD,$7E,$00,$E6 ; $27C2
        DB      $0F,$DD,$5E,$03,$DD,$56,$04,$01,$06,$00,$DD,$CB,$00,$76,$21,$18 ; $27D2
        DB      $39,$28,$03,$21,$38,$39,$C3,$5A,$26,$DD,$CB,$06,$9E,$DD,$36,$05 ; $27E2
        DB      $04,$DD,$34,$00,$DD,$7E,$00,$E6,$03,$20,$D1,$DD,$36,$00,$00,$DD ; $27F2
        DB      $CB,$06,$FE,$C9,$DD,$35,$01,$20,$08,$21,$0D,$4F,$CB,$CE,$CD,$74 ; $2802
        DB      $28,$CD,$97,$2B,$21,$41,$4F,$CB,$E6,$CD,$52,$2A,$CD,$32,$28,$CD ; $2812
        DB      $54,$31,$CD,$46,$28,$CD,$A9,$2D,$01,$07,$00,$CD,$8A,$2E,$18,$9C ; $2822
        DB      $CD,$53,$28,$1F,$1F,$E6,$03,$FF,$5B,$63,$28,$62,$6B,$DD,$4E,$03 ; $2832
        DB      $DD,$46,$04,$C9,$CD,$53,$28,$1F,$1F,$E6,$03,$FF,$5B,$5B,$28,$18 ; $2842
        DB      $EA,$DD,$21,$F8,$4E,$DD,$7E,$00,$C9,$0D,$09,$0F,$09,$11,$09,$13 ; $2852
        DB      $09,$06,$03,$08,$05,$0A,$07,$0C,$09,$F8,$F0,$E8,$E0,$21,$7B,$28 ; $2862
        DB      $18,$03,$21,$80,$28,$F3,$C3,$C4,$33,$20,$DE,$06,$85,$28,$20,$DE ; $2872
        DB      $06,$8D,$28,$01,$06,$3F,$3F,$FF,$FF,$3F,$3F,$01,$06,$22,$22,$88 ; $2882
        DB      $88,$22,$11,$19,$7D,$21,$05,$E7,$28,$17,$B8,$00,$C8,$05,$F2,$28 ; $2892
        DB      $35,$23,$00,$4C,$4D,$29,$05,$16,$29,$35,$0A,$36,$54,$40,$29,$05 ; $28A2
        DB      $60,$2E,$7B,$01,$42,$4F,$05,$23,$29,$05,$E7,$28,$35,$1E,$0C,$D4 ; $28B2
        DB      $4A,$29,$05,$60,$2E,$7B,$01,$41,$4F,$05,$27,$29,$05,$E7,$28,$7B ; $28C2
        DB      $80,$DE,$4F,$37,$40,$00,$04,$01,$25,$4F,$05,$6C,$2B,$7B,$08,$12 ; $28D2
        DB      $4F,$05,$AF,$2B,$08,$F3,$FF,$1B,$00,$40,$20,$0F,$00,$C3,$90,$36 ; $28E2
        DB      $21,$36,$4F,$CB,$6E,$CB,$AE,$C0,$06,$04,$3A,$F3,$4F,$3C,$4F,$21 ; $28F2
        DB      $25,$4F,$7E,$3C,$B9,$38,$02,$3E,$01,$77,$CD,$B2,$2E,$7E,$A7,$C0 ; $2902
        DB      $10,$E8,$FF,$78,$0E,$48,$11,$48,$19,$3A,$25,$4F,$F6,$30,$FF,$32 ; $2912
        DB      $C9,$16,$60,$18,$02,$16,$34,$FF,$51,$02,$D5,$CD,$93,$36,$D1,$3A ; $2922
        DB      $25,$4F,$C6,$0F,$4F,$ED,$78,$CB,$67,$C0,$15,$20,$EA,$C9,$47,$45 ; $2932
        DB      $54,$20,$52,$45,$41,$44,$59,$00,$47,$4F,$00,$50,$4C,$41,$59,$45 ; $2942
        DB      $52,$00,$55,$50,$00 ; $2952

NATIVE_2957:
        SET     3,B
        LD      IX,$4ED5
        BIT     7,(IX+$00)
        JP      NZ,NATIVE_255F
        LD      A,($4F0D)
        BIT     5,A
        JP      NZ,NATIVE_255F
        LD      HL,$4F42
        SET     2,(HL)
        LD      (IX+$04),$2E
        LD      (IX+$02),$8C
        LD      (IX+$00),$80
        JP      NATIVE_2AC1
        DB      $DD,$21,$D5,$4E,$DD,$4E,$06,$CB,$79,$C0,$DD,$46,$00,$CB,$78,$C8 ; $2980
        DB      $CB,$70,$C2,$07,$2A,$CB,$68,$C2,$22,$2A,$CB,$59,$C2,$22,$2A,$0E ; $2990
        DB      $00,$2A,$D6,$4E,$7C,$CD,$6E,$2A,$19,$11,$40,$FF,$19,$7C,$FE,$A0 ; $29A0
        DB      $30,$67,$DD,$BE,$02,$28,$01,$0C,$22,$D6,$4E,$2A,$D8,$4E,$DD,$7E ; $29B0
        DB      $00,$E6,$0C,$11,$00,$00,$28,$0A,$11,$C0,$FF,$D6,$04,$28,$03,$11 ; $29C0
        DB      $40,$00,$19,$7C,$FE,$08,$38,$41,$FE,$58,$30,$3D,$DD,$BE,$04,$28 ; $29D0
        DB      $01,$0C,$22,$D8,$4E,$0D,$F8,$CD,$44,$2A,$DD,$7E,$00,$E6,$03,$DD ; $29E0
        DB      $5E,$02,$DD,$56,$04,$01,$06,$00,$DD,$CB,$00,$76,$21,$F8,$38,$28 ; $29F0
        DB      $03,$21,$00,$39,$C3,$5A,$26,$DD,$CB,$06,$9E,$DD,$36,$05,$04,$DD ; $2A00
        DB      $34,$00,$DD,$7E,$00,$E6,$03,$20,$D1,$DD,$36,$00,$00,$DD,$CB,$06 ; $2A10
        DB      $FE,$C9,$21,$42,$4F,$CB,$DE,$CD,$52,$2A,$CD,$5D,$2A,$CD,$54,$31 ; $2A20
        DB      $21,$13,$09,$11,$0F,$09,$CD,$63,$2A,$CD,$A9,$2D,$01,$05,$00,$CD ; $2A30
        DB      $8A,$2E,$18,$A6,$78,$E6,$FC,$4F,$78,$3C,$E6,$03,$B1,$DD,$77,$00 ; $2A40
        DB      $47,$C9,$DD,$7E,$00,$E6,$F0,$F6,$40,$DD,$77,$00,$C9,$21,$0C,$09 ; $2A50
        DB      $11,$08,$05,$DD,$21,$D5,$4E,$DD,$4E,$02,$DD,$46,$04,$C9,$D9,$16 ; $2A60
        DB      $00,$CD,$8F,$2A,$21,$9E,$2A,$19,$0F,$0F,$0F,$E6,$1F,$FF,$5C,$5F ; $2A70
        DB      $3A,$11,$4F,$3C,$21,$00,$00,$19,$3D,$20,$FC,$E5,$D9,$D1,$C9,$21 ; $2A80
        DB      $36,$4F,$CB,$7E,$5A,$C0,$1E,$08,$CB,$76,$C8,$1E,$10,$C9,$01,$01 ; $2A90
        DB      $01,$01,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03 ; $2AA0
        DB      $03,$03,$04,$04,$04,$04,$05,$05,$06,$07,$08,$09,$0A,$0C,$10,$15 ; $2AB0
        DB      $20 ; $2AC0

NATIVE_2AC1:
        LD      IX,$4E60
        LD      A,(IX+$00)
        AND     $90
        CP      $80
        RET     NZ
        LD      IY,$4ED5
        BIT     7,(IY+$00)
        RET     Z
        RST     $08
        AND     $01
        INC     A
        LD      ($4FD7),A
        LD      C,$00
        LD      A,(IX+$03)
        CP      (IY+$02)
        JR      NC,NATIVE_2AF7
        LD      A,(IX+$05)
        SUB     (IY+$04)
        JR      Z,NATIVE_2AF7
        BIT     7,E
        LD      C,$04
        JR      C,NATIVE_2AF7
        LD      C,$08

NATIVE_2AF7:
        LD      A,(IY+$00)
        AND     $F3
        OR      C
        LD      (IY+$00),A
        LD      A,(IY+$02)
        CP      $10
        RET     C
        CP      (IX+$03)
        RET     C
        LD      A,(IY+$04)
        SUB     (IX+$05)
        ADD     A,$0A
        CP      $14
        RET     NC
        CALL    NATIVE_2FF7
        RET     NZ
        LD      HL,$4F40
        SET     6,(HL)
        LD      A,(IY+$02)
        SUB     $04
        LD      (IX+$01),A
        LD      A,(IY+$04)
        ADD     A,$03
        LD      (IX+$02),A
        LD      (IX+$00),$8E
        RET

NATIVE_2B33:
        LD      HL,$4F0E
        LD      A,($4E61)
        LD      C,A
        RRA
        RRA
        CALL    NATIVE_2B41
        LD      A,C
        INC     HL

NATIVE_2B41:
        AND     $03
        JR      NZ,NATIVE_2B51
        LD      A,(HL)
        AND     A
        RET     Z
        RLA
        LD      A,$01
        JR      C,NATIVE_2B4F
        LD      A,$FF

NATIVE_2B4F:
        JR      NATIVE_2B62

NATIVE_2B51:
        DEC     A
        LD      A,(HL)
        RLA
        JR      NZ,NATIVE_2B5D
        CALL    NC,NATIVE_2B59

NATIVE_2B59:
        LD      A,$FF
        JR      NATIVE_2B62

NATIVE_2B5D:
        CALL    C,NATIVE_2B60

NATIVE_2B60:
        LD      A,$01

NATIVE_2B62:
        ADD     A,(HL)
        CP      $21
        JR      C,NATIVE_2B6A
        CP      $E0
        RET     C

NATIVE_2B6A:
        LD      (HL),A
        RET

NATIVE_2B6C:
        LD      HL,$400C
        LD      DE,$3940
        CALL    $33D1
        LD      HL,$4F25
        CALL    NATIVE_2EB2
        LD      A,(HL)
        LD      E,$28
        LD      C,$04
        JR      NATIVE_2B9E
        DB      $21,$44,$40,$11,$F6,$3B,$CD,$D1,$33,$21,$22,$40,$11,$56,$3C,$CD ; $2B82
        DB      $D1,$33,$CD,$A6,$2B,$3A,$F9,$4E,$1E,$80,$0E,$08 ; $2B92

NATIVE_2B9E:
        OR      $30
        LD      D,$00
        DI
        RST     $38
        DB      $32
        RET
        DB      $3A,$E7,$4E,$1E,$68,$0E,$0C,$18,$EF,$DD,$21,$60,$4E,$DD,$36,$00 ; $2BA6
        DB      $E0,$DD,$36,$03,$04,$DD,$36,$05,$0F,$DD,$36,$06,$02,$AF,$32,$0E ; $2BB6
        DB      $4F,$32,$0F,$4F,$DD,$77,$01,$C9,$DD,$36,$07,$08,$DD,$35,$06,$F2 ; $2BC6
        DB      $25,$2D,$DD,$36,$00,$00,$DD,$CB,$08,$FE,$3E,$02,$32,$DA,$4F,$21 ; $2BD6
        DB      $25,$4F,$CD,$B2,$2E,$35,$C9,$DD,$21,$60,$4E,$DD,$CB,$08,$7E,$C0 ; $2BE6
        DB      $DD,$CB,$00,$7E,$C8,$DD,$CB,$00,$66,$20,$CD,$DD,$CB,$08,$5E,$C4 ; $2BF6
        DB      $71,$2D,$DD,$CB,$00,$6E,$C4,$48,$2D,$21,$00,$00,$54,$5D,$D9,$DD ; $2C06
        DB      $56,$05,$DD,$5E,$03,$DD,$CB,$00,$6E,$C2,$C2,$2C,$3A,$0D,$4F,$CB ; $2C16
        DB      $67,$28,$50,$7B,$D6,$03,$FE,$03,$30,$0F,$7A,$D6,$0E,$FE,$03,$30 ; $2C26
        DB      $08,$21,$0D,$4F,$CB,$A6,$C3,$AF,$2B,$7B,$D6,$04,$F5,$30,$02,$ED ; $2C36
        DB      $44,$5F,$7A,$D6,$0F,$F5,$30,$02,$ED,$44,$67,$BB,$F5,$38,$02,$63 ; $2C46
        DB      $5F,$7C,$A7,$28,$0B,$AF,$6F,$57,$CD,$45,$25,$AF,$3C,$19,$38,$FC ; $2C56
        DB      $6F,$11,$00,$01,$63,$F1,$30,$01,$EB,$F1,$D4,$45,$25,$F1,$D4,$D3 ; $2C66
        DB      $2D,$18,$48,$7B,$FE,$08,$38,$44,$D6,$2E,$30,$02,$ED,$44,$BB,$30 ; $2C76
        DB      $01,$7B,$CD,$6E,$2A,$D9,$3E,$A0,$DD,$96,$03,$4F,$3E,$2E,$DD,$96 ; $2C86
        DB      $05,$F5,$30,$02,$ED,$44,$47,$B9,$F5,$38,$02,$41,$4F,$5A,$78,$CB ; $2C96
        DB      $3F,$28,$10,$81,$0E,$00,$0C,$90,$38,$FC,$41,$7D,$0E,$00,$0C,$90 ; $2CA6
        DB      $38,$FC,$59,$F1,$38,$01,$EB,$F1,$DC,$45,$25,$D9,$0E,$00,$3A,$0E ; $2CB6
        DB      $4F,$CD,$C0,$2D,$D9,$E5,$D9,$D1,$19,$ED,$5B,$62,$4E,$19,$7C,$FE ; $2CC6
        DB      $98,$30,$09,$DD,$BE,$03,$28,$01,$0C,$22,$62,$4E,$3A,$0F,$4F,$CD ; $2CD6
        DB      $C0,$2D,$D9,$D5,$D9,$D1,$19,$ED,$5B,$64,$4E,$19,$7C,$FE,$08,$38 ; $2CE6
        DB      $0D,$FE,$55,$30,$09,$DD,$BE,$05,$28,$01,$0C,$22,$64,$4E,$DD,$CB ; $2CF6
        DB      $00,$76,$DD,$CB,$00,$B6,$20,$02,$0D,$F8,$3A,$0D,$4F,$CB,$67,$20 ; $2D06
        DB      $0E,$DD,$7E,$01,$E6,$0F,$28,$07,$FF,$5D,$9E,$2D,$DD,$77,$06,$DD ; $2D16
        DB      $5E,$03,$DD,$56,$05,$DD,$7E,$06,$01,$08,$00,$21,$B0,$38,$DD,$CB ; $2D26
        DB      $00,$66,$28,$0B,$D5,$FF,$5B,$8F,$2D,$E1,$19,$EB,$21,$C0,$38,$C3 ; $2D36
        DB      $5A,$26,$DD,$7E,$03,$FE,$05,$38,$09,$21,$0D,$4F,$CB,$76,$CB,$B6 ; $2D46
        DB      $20,$0D,$FE,$10,$D8,$DD,$CB,$00,$AE,$21,$12,$4F,$CB,$CE,$C9,$CB ; $2D56
        DB      $56,$CA,$CE,$31,$21,$DE,$4F,$CB,$EE,$18,$EE,$DD,$CB,$08,$9E,$DD ; $2D66
        DB      $CB,$00,$6E,$C0,$3A,$0D,$4F,$CB,$67,$C0,$DD,$CB,$00,$E6,$DD,$36 ; $2D76
        DB      $06,$08,$21,$40,$4F,$CB,$D6,$E1,$C9,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; $2D86
        DB      $FD,$FD,$FD,$FF,$FF,$01,$01,$03,$03,$00,$04,$00,$06,$07,$05,$00 ; $2D96
        DB      $02,$01,$03,$FD,$21,$60,$4E,$79,$FD,$96,$03,$84,$BD,$D0,$78,$FD ; $2DA6
        DB      $96,$05,$82,$BB,$D0,$FD,$CB,$08,$DE,$C9,$21,$0D,$4F,$CB,$66,$21 ; $2DB6
        DB      $00,$00,$C0,$A7,$C8,$F2,$D9,$2D,$ED,$44,$CD,$D9,$2D,$EB,$CD,$45 ; $2DC6
        DB      $25,$EB,$C9,$11,$08,$00,$19,$3D,$20,$FC,$C9 ; $2DD6

NATIVE_2DE1:
        LD      HL,$4F12
        LD      A,(HL)
        AND     A
        RET     Z
        RRA
        JR      C,NATIVE_2E29
        RRA
        LD      DE,$4F40
        JR      C,NATIVE_2E1B
        RRA
        JR      C,NATIVE_2E32
        SET     2,(HL)
        EX      DE,HL
        SET     0,(HL)
        LD      A,$04

NATIVE_2DFA:
        LD      ($4F1F),A
        LD      A,$20
        OUT     ($0C),A
        LD      HL,$0168
        LD      DE,$3860
        LD      C,$13

NATIVE_2E09:
        LD      B,$04

NATIVE_2E0B:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_2E0B
        PUSH    DE
        LD      DE,$0024
        ADD     HL,DE
        POP     DE
        DEC     C
        JR      NZ,NATIVE_2E09
        RET

NATIVE_2E1B:
        LD      (HL),$00
        EX      DE,HL
        SET     1,(HL)
        LD      HL,$4FDE
        SET     6,(HL)
        LD      A,$26
        JR      NATIVE_2DFA

NATIVE_2E29:
        RES     0,(HL)
        SET     2,(HL)
        LD      DE,$7D63
        JR      NATIVE_2E39

NATIVE_2E32:
        RES     2,(HL)
        SET     0,(HL)
        LD      DE,$637D

NATIVE_2E39:
        LD      C,$02
        JR      Z,$2E3F
        LD      C,$06

;*******************************************************************************
; Write D and E to successive output ports.
;*******************************************************************************

WRITE_OUTPUT_PAIR:
        OUT     (C),D
        INC     C
        OUT     (C),E
        RET

NATIVE_2E45:
        PUSH    HL
        SRL     E
        SRL     E
        LD      H,$00
        LD      L,D
        LD      D,H
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,HL
        PUSH    HL
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,DE
        POP     DE
        ADD     HL,DE
        EX      DE,HL
        POP     HL
        RET

;*******************************************************************************
; Restart service: random value masked to two bits
;*******************************************************************************

RST08_RANDOM_2BIT:
        RST     $38
        DB      RANGED+1,$00
        AND     $03
        RET

;*******************************************************************************
; Display packed decimal player values using inline UPI operands.
;*******************************************************************************

DISPLAY_PLAYER_COUNTS:
        RST     $38
        DB      DISNUM+1,$00,$55,$08,$84
        DW      $4F2A
        LD      A,($4FF3)
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$28,$55,$04,$84
        DW      $4F2C
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$50,$55,$0C,$84
        DW      $4F2E
        DEC     A
        RET     Z
        RST     $38
        DB      DISNUM+1,$78,$55,$04,$84
        DW      $4F30
        RET

NATIVE_2E8A:
        CALL    NATIVE_2EAF
        ADD     HL,DE
        LD      A,C
        ADD     A,(HL)
        DAA
        LD      (HL),A
        INC     HL
        LD      A,B
        ADC     A,(HL)
        DAA
        LD      (HL),A
        LD      HL,$4FDE
        SET     7,(HL)
        RET
        DB      $CD,$AF,$2E,$19,$01,$08,$C4,$11,$48,$01,$DD,$21,$0D,$02,$F3,$FF ; $2E9D
        DB      $36,$C9 ; $2EAD

NATIVE_2EAF:
        LD      HL,$4F28

NATIVE_2EB2:
        LD      A,($4F25)
        LD      E,A
        LD      D,$00
        ADD     HL,DE
        RET
        DB      $3A,$25,$4F,$FF,$5D,$1F,$4F,$FF,$77,$00,$E6,$07,$32,$11,$4F,$47 ; $2EBA
        DB      $04,$AF,$37,$17,$10,$FD,$32,$10,$4F,$A6,$20,$EB,$3A,$11,$4F,$FF ; $2ECA
        DB      $5D,$06,$2F,$D3,$01,$CD,$1E,$2F,$CD,$6F,$28,$CD,$74,$28,$3A,$11 ; $2EDA
        DB      $4F,$FF,$5D,$0E,$2F,$32,$E7,$4E,$3A,$11,$4F,$FF,$5D,$16,$2F,$32 ; $2EEA
        DB      $F9,$4E,$AF,$32,$0D,$4F,$CD,$5D,$25,$C3,$82,$2B,$07,$17,$27,$37 ; $2EFA
        DB      $C7,$D7,$E7,$F7,$02,$02,$03,$03,$04,$04,$05,$05,$02,$02,$02,$03 ; $2F0A
        DB      $03,$03,$04,$04 ; $2F1A

NATIVE_2F1E:
        DI
        LD      A,$04
        OUT     ($19),A
        LD      A,$28
        OUT     ($0C),A
        LD      A,($4F11)
        RLCA
        RLCA
        RLCA
        RST     $38
        DB      INDEXB+1
        DW      $2F57
        PUSH    HL
        LD      HL,$0756
        LD      DE,$FFD7
        EXX
        LD      HL,$077E
        LD      DE,$0027
        LD      A,$FF

NATIVE_2F41:
        EX      (SP),HL
        LD      B,(HL)
        INC     HL
        EX      (SP),HL

NATIVE_2F45:
        LD      (HL),A
        INC     HL
        LD      (HL),A
        ADD     HL,DE
        EXX
        LD      (HL),A
        INC     HL
        LD      (HL),A
        ADD     HL,DE
        EXX
        DJNZ    NATIVE_2F45
        SRL     A
        JR      NZ,NATIVE_2F41
        POP     HL
        RET

;*******************************************************************************
; Indexed movement lookup values.
;*******************************************************************************

MOVEMENT_LOOKUP_TABLE:
        DB      $07,$07,$06,$06,$05,$05,$04,$04
        DB      $07,$06,$06,$05,$05,$04,$04,$03
        DB      $06,$06,$05,$05,$04,$04,$03,$03
        DB      $06,$05,$05,$04,$04,$03,$03,$02
        DB      $05,$05,$04,$04,$03,$03,$02,$02
        DB      $04,$04,$04,$03,$03,$03,$02,$01
        DB      $04,$04,$03,$03,$02,$02,$01,$01
        DB      $03,$03,$03,$02,$02,$01,$01,$01
        DB      $1E,$01,$18,$0A,$1E,$02,$18,$06
        DB      $1E,$03,$18,$02,$1E,$04,$3A,$25
        DB      $4F,$BB,$C0,$CB,$60,$C8,$3A,$0D
        DB      $4F,$CB,$67,$C0,$FD,$21,$60,$4E
        DB      $FD,$CB,$00,$66,$C0,$CD,$F7,$2F
        DB      $C0,$FD,$CB,$00,$6E,$C0,$21,$42
        DB      $4F,$CB,$CE,$FD,$7E,$06,$F6,$80
        DB      $DD,$77,$00,$E6,$07,$FF,$5B,$E7
        DB      $2F,$7B,$FD,$86,$03,$DD,$77,$01
        DB      $7A,$FD,$86,$05,$DD,$77,$02,$C9
        DB      $03,$FC,$0A,$FC,$0A,$03,$0A,$0A
        DB      $03,$0A,$FD,$0A,$FC,$03,$FC,$FC

NATIVE_2FF7:
        LD      IX,$4E73
        LD      B,$08
        LD      DE,$000A

NATIVE_3000:
        BIT     7,(IX+$00)
        RET     Z
        ADD     IX,DE
        DJNZ    NATIVE_3000
        RET

NATIVE_300A:
        LD      HL,$4E73
        LD      B,$08

NATIVE_300F:
        CALL    NATIVE_3028
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_300F
        RET

NATIVE_3019:
        LD      HL,$4E76
        LD      B,$08

NATIVE_301E:
        CALL    NATIVE_3084
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_301E
        RET

NATIVE_3028:
        LD      A,(HL)
        AND     $E0
        CP      $80
        RET     NZ
        PUSH    HL
        LD      A,(HL)
        AND     $07
        LD      E,A
        LD      D,$00
        PUSH    HL
        BIT     3,(HL)
        LD      HL,$3074
        ADD     HL,DE
        ADD     HL,DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        JR      Z,NATIVE_3046
        SRA     D
        SRA     E

NATIVE_3046:
        POP     HL
        INC     HL
        LD      A,(HL)
        ADD     A,E
        CP      $A0
        JR      NC,$3070
        LD      (HL),A
        LD      E,A
        INC     HL
        LD      A,(HL)
        ADD     A,D
        CP      $08
        JR      C,$3070
        CP      $5B
        JR      NC,$3070
        LD      (HL),A
        LD      D,A
        INC     HL
        PUSH    HL
        BIT     4,(HL)
        JR      NZ,NATIVE_3066
        INC     HL
        INC     HL
        INC     HL

NATIVE_3066:
        CALL    NATIVE_2683

;*******************************************************************************
; Restore HL and set object status bits.
;*******************************************************************************

OBJECT_RESTORE_FLAGS:
        POP     HL
        SET     5,(HL)
        SET     7,(HL)
        POP     HL
        RET
        POP     HL
        SET     6,(HL)
        RET

;*******************************************************************************
; Eight signed coordinate-delta pairs.
;*******************************************************************************

OBJECT_DELTA_TABLE:
        DB      $00,$FE,$02,$FE,$02,$00,$02,$02
        DB      $00,$02,$FE,$02,$FE,$00,$FE,$FE

NATIVE_3084:
        BIT     7,(HL)
        RET     Z
        RES     7,(HL)
        PUSH    HL
        BIT     6,(HL)
        RES     6,(HL)
        CALL    NZ,$30AC
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,($08)
        CALL    $30AC
        POP     HL
        IN      A,($08)
        AND     A
        RET     Z
        PUSH    HL
        POP     IX
        SET     5,(IX-$03)
        RET

;*******************************************************************************
; Select descriptor offset and initialize a byte through its pointer.
;*******************************************************************************

OBJECT_SET_MAGIC_POINTER:
        BIT     4,(HL)
        LD      DE,$0003
        JR      Z,NATIVE_30B4
        ADD     HL,DE

NATIVE_30B4:
        INC     HL
        LD      A,(HL)
        OUT     ($0C),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        EX      DE,HL
        LD      (HL),$80
        RET
        DB      $FD,$21,$73,$4E,$06,$08,$C5,$CD,$D3,$30,$C1,$11,$0A,$00,$FD,$19 ; $30C0
        DB      $10,$F4,$C9,$FD,$46,$00,$CB,$78,$C8,$FD,$CB,$03,$7E,$C0,$CB,$70 ; $30D0
        DB      $20,$28,$CB,$68,$C8,$FD,$7E,$01,$FE,$98,$38,$27,$21,$0D,$4F,$CB ; $30E0
        DB      $4E,$28,$17,$CB,$6E,$20,$13,$FD,$7E,$02,$D6,$2D,$FE,$02,$30,$0A ; $30F0
        DB      $CB,$EE,$21,$41,$4F,$CB,$DE,$CD,$6F,$28,$FD,$36,$00,$00,$FD,$CB ; $3100
        DB      $03,$FE,$C9,$CD,$94,$23,$CD,$4D,$31,$CD,$4D,$25,$CD,$4D,$31,$CD ; $3110
        DB      $32,$28,$CD,$4D,$31,$CD,$5D,$2A,$CD,$4D,$31,$FD,$CB,$00,$AE,$01 ; $3120
        DB      $09,$07,$DD,$21,$60,$4E,$DD,$7E,$03,$FD,$96,$01,$80,$B9,$D0,$DD ; $3130
        DB      $7E,$05,$FD,$96,$02,$80,$B9,$D0,$DD,$CB,$08,$DE,$C9,$DD,$CB,$00 ; $3140
        DB      $7E,$C8,$18,$19,$FD,$21,$73,$4E,$D9,$06,$08,$11,$0A,$00,$D9,$CD ; $3150
        DB      $68,$31,$D9,$FD,$19,$10,$F7,$C9 ; $3160

;*******************************************************************************
; Compare coordinate differences and set collision/status bits.
;*******************************************************************************

OBJECT_COMPARE_COORDINATES:
        BIT     7,(IY+$00)
        RET     Z
        LD      A,C
        SUB     (IY+$01)
        ADD     A,H
        CP      L
        RET     NC
        LD      A,B
        SUB     (IY+$02)
        ADD     A,D
        CP      E
        RET     NC
        SET     6,(IY+$00)
        SET     5,(IX+$00)
        RET

NATIVE_3184:
        LD      A,$F4
        OUT     ($01),A
        CALL    NATIVE_2F1E
        LD      A,$08
        LD      ($4F12),A
        LD      A,($4F25)
        RST     $38
        DB      INDEXB+1
        DW      $4F1F
        LD      A,($4F10)
        LD      (HL),A
        LD      A,($4F25)
        RST     $38
        DB      INDEXB+1
        DW      $4F31
        INC     (HL)
        PUSH    AF
        RST     $38
        DB      INDEXW+1
        DW      $3212
        LD      B,D
        LD      C,E
        CALL    NATIVE_2E8A
        POP     AF
        LD      HL,$4F40
        CP      $03
        JR      NZ,NATIVE_31CC
        INC     HL
        PUSH    HL
        LD      A,$0F
        LD      ($4FD8),A
        LD      HL,$4F25
        CALL    NATIVE_2EB2
        INC     (HL)
        CALL    NATIVE_2B6C
        LD      HL,$4F0D
        SET     2,(HL)
        POP     HL

NATIVE_31CC:
        SET     5,(HL)
        DI
        LD      A,($4F0D)
        BIT     2,A
        LD      HL,$3222
        JR      Z,NATIVE_31DC
        LD      HL,$3245

NATIVE_31DC:
        LD      DE,$0C20
        LD      C,$64
        RST     $38
        DB      $34
        RST     $38
        DB      STRDIS+1,$24,$1C,$24
        DW      $3229
        RST     $38
        DB      STRDIS+1,$24,$2C,$68
        DW      $3234
        LD      A,($4F25)
        RST     $38
        DB      INDEXB+1
        DW      $4F31
        RST     $38
        DB      INDEXW+1
        DW      $3212
        LD      DE,$3C34
        LD      BC,$8368
        RST     $38
        DB      $36
        LD      A,($4F0D)
        BIT     2,A
        RET     Z
        RST     $38
        DB      STRDIS+1,$24,$52,$2C
        DW      $323A
        RET
        DB      $25,$00,$50,$00,$75,$00,$00,$01,$25,$01,$50,$01,$75,$01,$00,$02 ; $3212
        DB      $50,$4C,$41,$4E,$45,$54,$00,$53,$55,$52,$52,$45,$4E,$44,$45,$52 ; $3222
        DB      $53,$00,$42,$4F,$4E,$55,$53,$00,$45,$58,$54,$52,$41,$20,$53,$48 ; $3232
        DB      $49,$50,$00,$53,$59,$53,$54,$45,$4D,$00,$DD,$21,$C0,$4D,$06,$10 ; $3242
        DB      $C5,$CD,$62,$32,$CD,$E1,$32,$C1,$11,$15,$00,$DD,$19,$10,$F1,$C9 ; $3252
        DB      $DD,$CB,$00,$7E,$C0,$FF,$77,$00,$E6,$3F,$C6,$30,$DD,$77,$04,$D6 ; $3262
        DB      $50,$F5,$30,$02,$ED,$44,$5F,$FF,$77,$00,$E6,$1F,$C6,$12,$DD,$77 ; $3272
        DB      $08,$D6,$22,$F5,$30,$02,$ED,$44,$BB,$38,$0A,$53,$CD,$BE,$32,$57 ; $3282
        DB      $21,$00,$01,$18,$0A,$57,$7B,$CD,$BE,$32,$6B,$67,$11,$00,$01,$F1 ; $3292
        DB      $DC,$D3,$2D,$DD,$75,$05,$DD,$74,$06,$F1,$DC,$45,$25,$DD,$73,$01 ; $32A2
        DB      $DD,$72,$02,$CF,$28,$FD,$F6,$80,$DD,$77,$00,$C9,$ED ; $32B2

;*******************************************************************************
; Shift/add arithmetic using the original register and stack sequence.
;*******************************************************************************

SIGNED_SCALE_HELPER:
        LD      B,H
        LD      C,A
        LD      B,$FF
        LD      E,$00
        LD      H,E
        LD      L,E
        LD      A,$10

NATIVE_32C9:
        EX      DE,HL
        ADD     HL,HL
        EX      DE,HL
        ADC     HL,HL
        PUSH    HL
        ADD     HL,BC
        JR      NC,NATIVE_32D4
        EX      (SP),HL
        INC     DE

NATIVE_32D4:
        POP     HL
        DEC     A
        JR      NZ,NATIVE_32C9
        SRL     E
        SRL     E
        SRL     E
        SRL     E
        RET
        DB      $DD,$CB,$00,$7E,$C8,$DD,$CB,$0A,$7E,$C0,$0E,$00,$DD,$6E,$01,$DD ; $32E1
        DB      $66,$02,$CB,$7C,$11,$00,$02,$C4,$45,$25,$19,$DD,$75,$01,$DD,$74 ; $32F1
        DB      $02,$DD,$5E,$03,$DD,$56,$04,$19,$7C,$FE,$10,$38,$65,$FE,$80,$30 ; $3301
        DB      $61,$DD,$BE,$04,$28,$01,$0C,$DD,$75,$03,$DD,$74,$04,$DD,$6E,$05 ; $3311
        DB      $DD,$66,$06,$CB,$7C,$11,$00,$01,$C4,$45,$25,$19,$DD,$75,$05,$DD ; $3321
        DB      $74,$06,$DD,$5E,$07,$DD,$56,$08,$19,$7C,$FE,$03,$38,$34,$FE,$43 ; $3331
        DB      $30,$30,$DD,$BE,$08,$28,$01,$0C,$DD,$75,$07,$DD,$74,$08,$0D,$F8 ; $3341
        DB      $3A,$13,$4F,$D6,$51,$2F,$1F,$1F,$1F,$E6,$0F,$DD,$77,$09,$DD,$5E ; $3351
        DB      $04,$DD,$56,$08,$DD,$7E,$00,$E6,$03,$01,$0A,$00,$21,$7A,$33,$C3 ; $3361
        DB      $5A,$26,$DD,$36,$00,$00,$DD,$CB,$0A,$FE,$C9,$82,$33,$85,$33,$88 ; $3371
        DB      $33,$01,$01,$40,$01,$01,$80,$01,$01,$C0 ; $3381

NATIVE_338B:
        LD      A,(HL)
        AND     A
        JP      Z,NATIVE_3397
        DEC     (HL)
        RET
        DB      $7E,$A7,$28,$01,$35 ; $3392

NATIVE_3397:
        INC     HL

;*******************************************************************************
; Refresh record flags and handle intercept state.
;*******************************************************************************

REFRESH_RECORD_FLAGS:
        BIT     7,(HL)
        RET     Z
        RES     7,(HL)
        PUSH    HL
        BIT     6,(HL)
        RES     6,(HL)
        CALL    NZ,$33BB
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,($08)
        CALL    $33BB
        POP     HL
        IN      A,($08)
        AND     A
        RET     Z
        SET     3,(HL)

;*******************************************************************************
; Select a descriptor and copy rows using the original stride and alternate registers.
;*******************************************************************************

COPY_PATTERN_ROWS:
        RET
        BIT     4,(HL)
        LD      DE,$0005
        JR      Z,NATIVE_33C3
        ADD     HL,DE

NATIVE_33C3:
        INC     HL
        LD      A,(HL)
        OUT     ($0C),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        PUSH    DE
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        POP     HL
        LD      A,(DE)
        EX      AF,AF'
        LD      A,(DE)
        INC     DE
        SUB     $28
        NEG
        LD      C,A
        LD      A,(DE)
        INC     DE
        EXX
        LD      B,A

NATIVE_33DE:
        EXX
        EX      AF,AF'
        LD      B,A
        EX      AF,AF'

NATIVE_33E2:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_33E2
        LD      (HL),B
        ADD     HL,BC
        EXX
        DJNZ    NATIVE_33DE
        RET
        DB      $DD,$21,$F8,$4E,$DD,$7E,$00,$47,$E6,$C0,$FE,$80,$C0,$78,$1F,$1F ; $33EE
        DB      $E6,$03,$FF,$5D,$8C,$34,$47,$FD,$21,$60,$4E,$DD,$7E,$03,$FD,$96 ; $33FE
        DB      $03,$1E,$00,$30,$07,$80,$38,$04,$CB,$C3,$ED,$44,$57,$FE,$16,$30 ; $340E
        DB      $02,$CB,$D3,$DD,$7E,$04,$FD,$96,$05,$30,$07,$80,$38,$04,$CB,$CB ; $341E
        DB      $ED,$44,$FE,$16,$30,$02,$CB,$DB,$08,$0E,$80,$7B,$E6,$0C,$FE,$0C ; $342E
        DB      $20,$02,$CB,$E9,$08,$CB,$38,$BA,$38,$1F,$CB,$E1,$DD,$7E,$04,$CB ; $343E
        DB      $4B,$28,$06,$80,$80,$C6,$02,$18,$08,$D6,$0A,$CB,$69,$28,$02,$D6 ; $344E
        DB      $08,$57,$DD,$7E,$03,$80,$5F,$18,$1B,$DD,$7E,$03,$CB,$43,$28,$06 ; $345E
        DB      $80,$80,$C6,$06,$18,$08,$D6,$0E,$CB,$69,$28,$02,$D6,$08,$5F,$DD ; $346E
        DB      $7E,$04,$80,$57,$21,$09,$4F,$E5,$CD,$83,$26,$E1,$71,$C9,$02,$04 ; $347E
        DB      $06,$08 ; $348E

;*******************************************************************************
; Advance pattern state and test the intercept register.
;*******************************************************************************

UPDATE_PATTERN_FLAGS:
        LD      A,(HL)
        AND     $07
        JP      Z,NATIVE_3497
        INC     (HL)

NATIVE_3497:
        BIT     3,(HL)
        RES     3,(HL)
        JR      NZ,NATIVE_34B2
        BIT     7,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $81
        LD      (HL),A
        IN      A,($08)
        PUSH    HL
        CALL    NATIVE_34B2
        POP     HL
        IN      A,($08)
        AND     A
        RET     Z
        SET     6,(HL)
        RET

NATIVE_34B2:
        BIT     4,(HL)
        JR      Z,NATIVE_34CB
        LD      DE,$34F4
        BIT     5,(HL)
        LD      A,$08
        JR      Z,NATIVE_34C1
        LD      A,$10

NATIVE_34C1:
        EXX
        LD      B,A
        EXX
        LD      C,$27
        LD      A,$01
        JP      NATIVE_34DE

NATIVE_34CB:
        LD      DE,$34EC
        BIT     5,(HL)
        LD      C,$26
        LD      A,$02
        JR      Z,NATIVE_34DA
        LD      C,$24
        LD      A,$04

NATIVE_34DA:
        EXX
        LD      B,$02
        EXX

NATIVE_34DE:
        EX      AF,AF'
        INC     HL
        LD      A,(HL)
        OUT     ($0C),A
        INC     HL
        LD      A,(HL)
        INC     HL
        LD      H,(HL)
        LD      L,A
        EXX
        JP      $33DE

;*******************************************************************************
; Pattern rendering mode values.
;*******************************************************************************

RENDER_MODE_DATA:
        DB      $A0,$A2,$0A,$08,$0A,$08,$A0,$A2
        DB      $20,$20,$80,$80,$20,$20,$80,$20
        DB      $20,$20,$80,$80,$20,$20,$80,$20

;*******************************************************************************
; Twelve fill bytes preceding the sound event table.
;*******************************************************************************

SOUND_TABLE_FILL:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF
; Bank 1
SOUND_EVENT_00:
        DB      $02
        DW      SOUND_STREAM_3582
SOUND_EVENT_01:
        DB      $01
        DW      SOUND_STREAM_358E
SOUND_EVENT_02:
        DB      $03
        DW      SOUND_STREAM_3645
SOUND_EVENT_03:
        DB      $02
        DW      SOUND_STREAM_35F9
SOUND_EVENT_04:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_05:
        DB      $02
        DW      SOUND_STREAM_35A9
SOUND_EVENT_06:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_07:
        DB      $02
        DW      SOUND_STREAM_3558
; Bank 2
SOUND_EVENT_08:
        DB      $02
        DW      SOUND_STREAM_361D
SOUND_EVENT_09:
        DB      $02
        DW      SOUND_STREAM_35ED
SOUND_EVENT_10:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_11:
        DB      $02
        DW      SOUND_STREAM_3660
SOUND_EVENT_12:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_13:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_14:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_15:
        DB      $02
        DW      SOUND_STREAM_3558
; Bank 3
SOUND_EVENT_16:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_17:
        DB      $03
        DW      SOUND_STREAM_359A
SOUND_EVENT_18:
        DB      $02
        DW      SOUND_STREAM_361D
SOUND_EVENT_19:
        DB      $02
        DW      SOUND_STREAM_3651
SOUND_EVENT_20:
        DB      $02
        DW      SOUND_STREAM_3609
SOUND_EVENT_21:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_22:
        DB      $02
        DW      SOUND_STREAM_3558
SOUND_EVENT_23:
        DB      $02
        DW      SOUND_STREAM_3558

SOUND_STREAM_3558:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_35B5
        DB      SND_YIELD,$1E
        DB      SND_END
        DB      $08,$BD,$35,$0C,$68,$0D,$08,$C5,$35,$0C,$42,$03,$37,$02,$85,$01 ; $355E
        DB      $5E,$0C,$16,$03,$34,$02,$7E,$01,$54,$0C,$34,$03,$3E,$02,$A8,$01 ; $356E
        DB      $6A,$0C,$34,$0D ; $357E

SOUND_STREAM_3582:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_35CD
        DB      SND_MODULATOR_1,$90,$02,$40,$C0,$00,$10
        DB      SND_YIELD,$01

SOUND_STREAM_358E:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_35D5
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$60
        DB      SND_YIELD,$10
        DB      SND_JUMP
        DW      SOUND_STREAM_358E

SOUND_STREAM_359A:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_35DD
        DB      SND_MODULATOR_1,$81,$01,$04,$44,$01,$17
        DB      SND_AUX_COUNTDOWN,$08
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_35A9:
        DB      $08,$E5,$35,$09,$84,$0F,$81,$8D,$01,$14,$0C,$02 ; $35A9

SOUND_REGISTERS_35B5:
        DB      $00,$FF,$0F,$00,$2C,$4F,$37,$20 ; sound register image
        DB      $00,$FC,$0E,$81,$2C,$4F,$37,$30,$00,$FE,$0F,$81,$3E,$A8,$6A,$30 ; $35BD

SOUND_REGISTERS_35CD:
        DB      $00,$77,$07,$00,$30,$40,$20,$80 ; sound register image

SOUND_REGISTERS_35D5:
        DB      $00,$44,$04,$00,$60,$50,$40,$40 ; sound register image

SOUND_REGISTERS_35DD:
        DB      $44,$88,$18,$00,$2A,$25,$20,$40 ; sound register image
        DB      $00,$66,$06,$81,$3E,$4A,$5E,$20 ; $35E5

SOUND_STREAM_35ED:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3625
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$20
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_35F9:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_362D
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$54
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$50
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_3609:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3635
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_15,$00
        DB      SND_PORT_16,$00
        DB      SND_YIELD,$04
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_361D:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_363D
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$20
        DB      SND_END

SOUND_REGISTERS_3625:
        DB      $00,$77,$07,$00,$30,$28,$20,$1E ; sound register image

SOUND_REGISTERS_362D:
        DB      $00,$77,$07,$00,$40,$38,$30,$50 ; sound register image

SOUND_REGISTERS_3635:
        DB      $00,$77,$07,$00,$30,$28,$20,$20 ; sound register image

SOUND_REGISTERS_363D:
        DB      $07,$77,$37,$00,$40,$30,$20,$50 ; sound register image

SOUND_STREAM_3645:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_367F
        DB      SND_MODULATOR_1,$9C,$01,$20,$60,$01,$10
        DB      SND_YIELD,$01

SOUND_STREAM_3651:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_366F
        DB      SND_MODULATOR_1,$81,$01,$20,$40,$01,$10
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_3660:
        DB      SND_WRITE_BLOCK
        DW      SOUND_REGISTERS_3677
        DB      SND_MODULATOR_1,$83,$14,$08,$48,$10,$17
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$40
        DB      SND_END

SOUND_REGISTERS_366F:
        DB      $20,$88,$18,$00,$35,$27,$20,$40 ; sound register image

SOUND_REGISTERS_3677:
        DB      $08,$EE,$3E,$00,$90,$40,$70,$03 ; sound register image

SOUND_REGISTERS_367F:
        DB      $00,$AA,$0A,$00,$28,$13,$14,$14 ; sound register image

;*******************************************************************************
; Fill bytes and sound service entry points.
;*******************************************************************************

SOUND_ENTRY_PREFIX:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF

SOUND_RESET_ENTRY:
        JP      $3769
SOUND_SELECT_ENTRY:
        JP      $3699
SOUND_TICK_ENTRY:
        JP      $37D8

;*******************************************************************************
; Select the pending sound event from three eight-bit event banks.
;*******************************************************************************

SOUND_SELECT_EVENT:
        LD      HL,RAM_SOUND_EVENTS_HIGH
        LD      DE,SOUND_EVENT_16
        PUSH    HL
        CALL    SOUND_SCAN_EVENT_BITS
        POP     HL
        DEC     HL
        LD      DE,SOUND_EVENT_08
        PUSH    HL
        CALL    SOUND_SCAN_EVENT_BITS
        POP     HL
        DEC     HL
        LD      DE,SOUND_EVENT_00
        CALL    SOUND_SCAN_EVENT_BITS
        LD      A,(RAM_SOUND_COUNTDOWN)
        AND     A
        RET     NZ
        JP      SOUND_RESUME

;*******************************************************************************
; Scan the lowest pending bit and compare event priority.
;*******************************************************************************

SOUND_SCAN_EVENT_BITS:
        LD      A,(HL)
        LD      (HL),$00

SOUND_SELECT_36BF:
        SRL     A
        JR      C,SOUND_SELECT_36C9
        INC     DE
        INC     DE
        INC     DE
        JR      NZ,SOUND_SELECT_36BF
        RET

SOUND_SELECT_36C9:
        LD      HL,RAM_SOUND_PRIORITY
        PUSH    HL
        LD      A,(HL)
        DEC     A
        JR      NZ,SOUND_SELECT_36D7
        LD      HL,(RAM_SOUND_STREAM)
        LD      (RAM_SOUND_SAVED_STREAM),HL

SOUND_SELECT_36D7:
        LD      A,(DE)
        INC     HL
        POP     HL
        CP      (HL)
        RET     C
        JR      NZ,SOUND_SELECT_36E4
        LD      A,(RAM_SOUND_AUX_COUNTDOWN)
        AND     A
        RET     NZ
        LD      A,(HL)

SOUND_SELECT_36E4:
        EX      DE,HL
        INC     HL
        LD      C,(HL)
        INC     HL
        LD      B,(HL)
        LD      (RAM_SOUND_STREAM),BC
        LD      (DE),A
        XOR     A
        LD      (RAM_SOUND_COUNTDOWN),A
        LD      (RAM_SOUND_AUX_COUNTDOWN),A
        RET

;*******************************************************************************
; Resume the current sound stream when playback is active.
;*******************************************************************************

SOUND_RESUME:
        LD      A,(RAM_SOUND_PRIORITY)
        AND     A
        RET     Z
        CALL    SOUND_DISABLE_MODULATORS
        LD      HL,(RAM_SOUND_STREAM)
        EX      DE,HL

;*******************************************************************************
; Fetch a sound command through DE and dispatch via its indexed handler.
;*******************************************************************************

SOUND_COMMAND_LOOP:
        LD      HL,SOUND_COMMAND_LOOP
        PUSH    HL
        LD      A,(DE)
        INC     DE
        LD      HL,SOUND_COMMAND_TABLE
        LD      C,A
        LD      B,$00
        ADD     HL,BC
        ADD     HL,BC
        LD      A,(HL)
        INC     HL
        LD      H,(HL)
        LD      L,A
        JP      (HL)

SOUND_DISABLE_MODULATORS:
        XOR     A
        LD      (RAM_SOUND_MODULATOR_1),A
        LD      (RAM_SOUND_MODULATOR_2),A
        RET

SOUND_WRITE_PORT_10:
        LD      C,$10
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_11:
        LD      C,$11
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_12:
        LD      C,$12
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_13:
        LD      C,$13
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_14:
        LD      C,$14
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_15:
        LD      C,$15
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_16:
        LD      C,$16
        JR      SOUND_WRITE_PORT

SOUND_WRITE_PORT_17:
        LD      C,$17

SOUND_WRITE_PORT:
        LD      A,(DE)
        INC     DE
        OUT     (C),A
        RET

SOUND_JUMP_STREAM:
        EX      DE,HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        RET

SOUND_SET_AUX_COUNTDOWN:
        LD      A,(DE)
        LD      (RAM_SOUND_AUX_COUNTDOWN),A
        INC     DE
        RET

SOUND_YIELD:
        POP     HL
        LD      A,(DE)
        LD      (RAM_SOUND_COUNTDOWN),A
        INC     DE
        EX      DE,HL
        LD      (RAM_SOUND_STREAM),HL
        RET

SOUND_END_STREAM:
        POP     HL
        CALL    SOUND_CLEAR_PORTS
        LD      HL,(RAM_SOUND_SAVED_STREAM)
        LD      A,H
        OR      L
        RET     Z
        LD      (RAM_SOUND_STREAM),HL
        LD      A,$01
        LD      (RAM_SOUND_PRIORITY),A
        RET

SOUND_RESET:
        CALL    SOUND_CLEAR_PORTS
        LD      (RAM_SOUND_COUNTDOWN),A
        LD      H,A
        LD      L,A
        LD      (RAM_SOUND_SAVED_STREAM),HL
        RET

SOUND_WRITE_BLOCK:
        LD      BC,$0818
        LD      A,(DE)
        INC     DE
        LD      L,A
        LD      A,(DE)
        INC     DE
        LD      H,A
        OTIR
        RET

SOUND_SETUP_MODULATOR_1:
        LD      HL,RAM_SOUND_MODULATOR_1
        JR      SOUND_3789

SOUND_SETUP_MODULATOR_2:
        LD      HL,RAM_SOUND_MODULATOR_2

SOUND_3789:
        CALL    SOUND_COPY_BYTE
        BIT     2,A
        JR      Z,SOUND_3795
        LD      A,$FF
        LD      (RAM_SOUND_COUNTDOWN),A

SOUND_3795:
        LD      (HL),$01
        INC     HL
        CALL    SOUND_COPY_BYTE
        CALL    SOUND_COPY_BYTE
        CALL    SOUND_COPY_BYTE
        CALL    SOUND_COPY_BYTE
        LD      (HL),$00
        INC     HL

SOUND_COPY_BYTE:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        RET

SOUND_CLEAR_PORTS:
        CALL    SOUND_DISABLE_MODULATORS
        LD      BC,$0818

SOUND_37B2:
        OUT     (C),A
        DJNZ    SOUND_37B2
        LD      (RAM_SOUND_PRIORITY),A
        RET

;*******************************************************************************
; Little-endian native handler addresses indexed by sound command.
;*******************************************************************************

SOUND_COMMAND_TABLE:
        DW      SOUND_WRITE_PORT_10 ; command $00
        DW      SOUND_WRITE_PORT_11 ; command $01
        DW      SOUND_WRITE_PORT_12 ; command $02
        DW      SOUND_WRITE_PORT_13 ; command $03
        DW      SOUND_WRITE_PORT_14 ; command $04
        DW      SOUND_WRITE_PORT_15 ; command $05
        DW      SOUND_WRITE_PORT_16 ; command $06
        DW      SOUND_WRITE_PORT_17 ; command $07
        DW      SOUND_WRITE_BLOCK ; command $08
        DW      SOUND_SETUP_MODULATOR_1 ; command $09
        DW      SOUND_SETUP_MODULATOR_2 ; command $0A
        DW      SOUND_SET_AUX_COUNTDOWN ; command $0B
        DW      SOUND_YIELD ; command $0C
        DW      SOUND_END_STREAM ; command $0D
        DW      SOUND_JUMP_STREAM ; command $0E

; Remaining original bytes.
; Periodic sound update and modulator service.

;*******************************************************************************
; Service the playback countdowns and both modulation records.
;*******************************************************************************

SOUND_TICK:
        LD      A,(RAM_SOUND_PRIORITY)
        AND     A
        RET     Z
        LD      HL,RAM_SOUND_AUX_COUNTDOWN
        LD      A,(HL)
        AND     A
        CALL    NZ,SOUND_DEC_AUX
        INC     HL
        LD      A,(HL)
        AND     A
        RET     Z
        DEC     (HL)
        LD      HL,RAM_SOUND_MODULATOR_1
        CALL    SOUND_UPDATE_MODULATOR
        LD      HL,RAM_SOUND_MODULATOR_2

;*******************************************************************************
; Update one modulation record and write its selected sound port.
;*******************************************************************************

SOUND_UPDATE_MODULATOR:
        BIT     7,(HL)
        RET     Z
        LD      C,(HL)
        LD      E,L
        LD      D,H
        BIT     2,C
        CALL    NZ,SOUND_HOLD_COUNTDOWN
        INC     HL
        DEC     (HL)
        RET     NZ
        PUSH    DE
        INC     HL
        LD      A,(HL)
        DEC     HL
        LD      (HL),A
        INC     HL
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      A,D
        SUB     E
        CP      (HL)
        JR      NC,SOUND_3813
        LD      (HL),$01

SOUND_3813:
        LD      A,(HL)
        BIT     0,C
        JR      Z,SOUND_381A
        NEG

SOUND_381A:
        INC     HL
        BIT     4,C
        JR      NZ,SOUND_384A
        ADD     A,(HL)
        LD      (HL),A
        LD      B,E
        CP      E
        JR      C,SOUND_382F
        LD      B,D
        CP      D
        JR      NC,SOUND_382F

SOUND_3829:
        INC     HL
        LD      C,(HL)
        OUT     (C),A
        POP     DE
        RET

SOUND_382F:
        BIT     1,C
        JR      Z,SOUND_383A
        LD      A,C
        XOR     $01
        EX      (SP),HL
        LD      (HL),A
        EX      (SP),HL
        LD      C,A

SOUND_383A:
        BIT     0,C
        LD      (HL),D
        JR      NZ,SOUND_3840
        LD      (HL),E

SOUND_3840:
        LD      A,B
        BIT     3,C
        JR      Z,SOUND_3848
        DEC     HL
        INC     (HL)
        INC     HL

SOUND_3848:
        JR      SOUND_3829

SOUND_384A:
        LD      A,D
        SUB     E
        LD      B,A
        LD      A,R

SOUND_384F:
        SUB     B
        JP      NC,SOUND_384F
        ADD     A,B
        ADD     A,E
        JR      SOUND_3829

SOUND_HOLD_COUNTDOWN:
        LD      A,$02
        LD      (RAM_SOUND_COUNTDOWN),A
        RET

SOUND_DEC_AUX:
        DEC     (HL)
        RET

;*******************************************************************************
; Byte preceding graphics data.
;*******************************************************************************

GRAPHICS_PREFIX:
        DB      $FF

;*******************************************************************************
; Original 19 four-byte bitmap rows.
;*******************************************************************************

BITMAP_BYTES_3D12:
        DB      $01,$55,$54,$00
        DB      $01,$AA,$A4,$00
        DB      $05,$AA,$A5,$00
        DB      $16,$AA,$A9,$40
        DB      $5A,$BF,$EA,$50
        DB      $6A,$BF,$EA,$90
        DB      $6A,$FA,$FA,$90
        DB      $6B,$FA,$FE,$90
        DB      $6B,$EA,$BE,$90
        DB      $6B,$EA,$BE,$90
        DB      $6B,$EA,$BE,$90
        DB      $6B,$FA,$FE,$90
        DB      $6A,$FA,$FA,$90
        DB      $6A,$BF,$EA,$90
        DB      $5A,$BF,$EA,$50
        DB      $16,$AA,$A9,$40
        DB      $05,$AA,$A5,$00
        DB      $01,$AA,$A4,$00
        DB      $01,$55,$54,$00

;*******************************************************************************
; Four bytes preceding the graphics pointer table.
;*******************************************************************************

GRAPHICS_TABLE_FILL:
        DB      $FF,$FF,$FF,$FF

; Original pattern address table.
PATTERN_POINTER_TABLE:
        DW      PATTERN_3940
        DW      PATTERN_3950
        DW      PATTERN_3960
        DW      PATTERN_396E
        DW      PATTERN_397E
        DW      PATTERN_398E
        DW      PATTERN_399E
        DW      PATTERN_39AC
        DW      PATTERN_39BC
        DW      PATTERN_39DC
        DW      PATTERN_39FC
        DW      PATTERN_3A1C
        DW      PATTERN_3A3C
        DW      PATTERN_3A4E
        DW      PATTERN_3A5C
        DW      PATTERN_3A62
        DW      PATTERN_3A66
        DW      PATTERN_3A7E
        DW      PATTERN_3AB6
        DW      PATTERN_3AFE
        DW      PATTERN_3A6C
        DW      PATTERN_3A8C
        DW      PATTERN_3AC8
        DW      PATTERN_3B1E
        DW      PATTERN_3A72
        DW      PATTERN_3A9A
        DW      PATTERN_3ADA
        DW      PATTERN_3B3E
        DW      PATTERN_3A78
        DW      PATTERN_3AA8
        DW      PATTERN_3AEC
        DW      PATTERN_3B5E
        DW      PATTERN_3B7E
        DW      PATTERN_3B90
        DW      PATTERN_3BA0
        DW      PATTERN_3BB2
        DW      PATTERN_3BC4
        DW      PATTERN_3BC4
        DW      PATTERN_3BD2
        DW      PATTERN_3BD2
        DW      PATTERN_3BE0
        DW      PATTERN_3BE6
        DW      PATTERN_3BEC
        DW      PATTERN_3BE0
        DW      PATTERN_3BF6
        DW      PATTERN_3BF6
        DW      PATTERN_3C02
        DW      PATTERN_3C02
        DW      PATTERN_3C0E
        DW      PATTERN_3C1A
        DW      PATTERN_3C0E
        DW      PATTERN_3C1A
        DW      PATTERN_3C26
        DW      PATTERN_3C26
        DW      PATTERN_3C2A
        DW      PATTERN_3C2A
        DW      PATTERN_3C2E
        DW      PATTERN_3C2E
        DW      PATTERN_3C34
        DW      PATTERN_3C34
        DW      PATTERN_3C3A
        DW      PATTERN_3C3A
        DW      PATTERN_3C48
        DW      PATTERN_3C48
        DW      PATTERN_3C56
        DW      PATTERN_3C56
        DW      PATTERN_3C68
        DW      PATTERN_3C68
        DW      PATTERN_3C7A
        DW      PATTERN_3C80
        DW      PATTERN_3C8E
        DW      PATTERN_3C7A

;*******************************************************************************
; PATTERN_3940
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3940:
        DB      $02,$07 ; Width, height
        DB      $03,$00                                  ; . . . 3 . . . .
        DB      $03,$00                                  ; . . . 3 . . . .
        DB      $0F,$C0                                  ; . . 3 3 3 . . .
        DB      $0E,$C0                                  ; . . 3 2 3 . . .
        DB      $3E,$F0                                  ; . 3 3 2 3 3 . .
        DB      $38,$B0                                  ; . 3 2 . 2 3 . .
        DB      $30,$30                                  ; . 3 . . . 3 . .

;*******************************************************************************
; PATTERN_3950
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3950:
        DB      $02,$07 ; Width, height
        DB      $00,$3C                                  ; . . . . . 3 3 .
        DB      $03,$FC                                  ; . . . 3 3 3 3 .
        DB      $3F,$B0                                  ; . 3 3 3 2 3 . .
        DB      $FA,$F0                                  ; 3 3 2 2 3 3 . .
        DB      $EA,$C0                                  ; 3 2 2 2 3 . . .
        DB      $0B,$C0                                  ; . . 2 3 3 . . .
        DB      $0F,$00                                  ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_3960
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3960:
        DB      $02,$06 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $FC,$00                                  ; 3 3 3 . . . . .
        DB      $2F,$C0                                  ; . 2 3 3 3 . . .
        DB      $0A,$FC                                  ; . . 2 2 3 3 3 .
        DB      $2F,$C0                                  ; . 2 3 3 3 . . .
        DB      $FC,$00                                  ; 3 3 3 . . . . .

;*******************************************************************************
; PATTERN_396E
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_396E:
        DB      $02,$07 ; Width, height
        DB      $0F,$00                                  ; . . 3 3 . . . .
        DB      $0B,$C0                                  ; . . 2 3 3 . . .
        DB      $EA,$C0                                  ; 3 2 2 2 3 . . .
        DB      $FA,$F0                                  ; 3 3 2 2 3 3 . .
        DB      $3F,$B0                                  ; . 3 3 3 2 3 . .
        DB      $03,$FC                                  ; . . . 3 3 3 3 .
        DB      $00,$3C                                  ; . . . . . 3 3 .

;*******************************************************************************
; PATTERN_397E
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_397E:
        DB      $02,$07 ; Width, height
        DB      $30,$30                                  ; . 3 . . . 3 . .
        DB      $38,$B0                                  ; . 3 2 . 2 3 . .
        DB      $3E,$F0                                  ; . 3 3 2 3 3 . .
        DB      $0E,$C0                                  ; . . 3 2 3 . . .
        DB      $0F,$C0                                  ; . . 3 3 3 . . .
        DB      $03,$00                                  ; . . . 3 . . . .
        DB      $03,$00                                  ; . . . 3 . . . .

;*******************************************************************************
; PATTERN_398E
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_398E:
        DB      $02,$07 ; Width, height
        DB      $00,$F0                                  ; . . . . 3 3 . .
        DB      $03,$E0                                  ; . . . 3 3 2 . .
        DB      $03,$AB                                  ; . . . 3 2 2 2 3
        DB      $0F,$AF                                  ; . . 3 3 2 2 3 3
        DB      $0E,$FC                                  ; . . 3 2 3 3 3 .
        DB      $3F,$C0                                  ; . 3 3 3 3 . . .
        DB      $3C,$00                                  ; . 3 3 . . . . .

;*******************************************************************************
; PATTERN_399E
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_399E:
        DB      $02,$06 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $00,$FC                                  ; . . . . 3 3 3 .
        DB      $0F,$E0                                  ; . . 3 3 3 2 . .
        DB      $FE,$80                                  ; 3 3 3 2 2 . . .
        DB      $0F,$E0                                  ; . . 3 3 3 2 . .
        DB      $00,$FC                                  ; . . . . 3 3 3 .

;*******************************************************************************
; PATTERN_39AC
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_39AC:
        DB      $02,$07 ; Width, height
        DB      $F0,$00                                  ; 3 3 . . . . . .
        DB      $FF,$00                                  ; 3 3 3 3 . . . .
        DB      $3B,$F0                                  ; . 3 2 3 3 3 . .
        DB      $3E,$BC                                  ; . 3 3 2 2 3 3 .
        DB      $0E,$AC                                  ; . . 3 2 2 2 3 .
        DB      $0F,$80                                  ; . . 3 3 2 . . .
        DB      $03,$C0                                  ; . . . 3 3 . . .

;*******************************************************************************
; PATTERN_39BC
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_39BC:
        DB      $03,$0A ; Width, height
        DB      $01,$54,$00                              ; . . . 1 1 1 1 . . . . .
        DB      $06,$A9,$00                              ; . . 1 2 2 2 2 1 . . . .
        DB      $10,$00,$40                              ; . 1 . . . . . . 1 . . .
        DB      $60,$00,$90                              ; 1 2 . . . . . . 2 1 . .
        DB      $60,$00,$90                              ; 1 2 . . . . . . 2 1 . .
        DB      $60,$00,$90                              ; 1 2 . . . . . . 2 1 . .
        DB      $60,$00,$90                              ; 1 2 . . . . . . 2 1 . .
        DB      $10,$00,$40                              ; . 1 . . . . . . 1 . . .
        DB      $06,$A9,$00                              ; . . 1 2 2 2 2 1 . . . .
        DB      $01,$54,$00                              ; . . . 1 1 1 1 . . . . .

;*******************************************************************************
; PATTERN_39DC
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_39DC:
        DB      $03,$0A ; Width, height
        DB      $02,$A8,$00                              ; . . . 2 2 2 2 . . . . .
        DB      $09,$56,$00                              ; . . 2 1 1 1 1 2 . . . .
        DB      $25,$55,$80                              ; . 2 1 1 1 1 1 1 2 . . .
        DB      $94,$01,$60                              ; 2 1 1 . . . . 1 1 2 . .
        DB      $94,$01,$60                              ; 2 1 1 . . . . 1 1 2 . .
        DB      $94,$01,$60                              ; 2 1 1 . . . . 1 1 2 . .
        DB      $94,$01,$60                              ; 2 1 1 . . . . 1 1 2 . .
        DB      $25,$55,$80                              ; . 2 1 1 1 1 1 1 2 . . .
        DB      $09,$56,$00                              ; . . 2 1 1 1 1 2 . . . .
        DB      $02,$A8,$00                              ; . . . 2 2 2 2 . . . . .

;*******************************************************************************
; PATTERN_39FC
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_39FC:
        DB      $03,$0A ; Width, height
        DB      $01,$54,$00                              ; . . . 1 1 1 1 . . . . .
        DB      $06,$A9,$00                              ; . . 1 2 2 2 2 1 . . . .
        DB      $1A,$AA,$40                              ; . 1 2 2 2 2 2 2 1 . . .
        DB      $69,$56,$90                              ; 1 2 2 1 1 1 1 2 2 1 . .
        DB      $69,$06,$90                              ; 1 2 2 1 . . 1 2 2 1 . .
        DB      $69,$06,$90                              ; 1 2 2 1 . . 1 2 2 1 . .
        DB      $69,$56,$90                              ; 1 2 2 1 1 1 1 2 2 1 . .
        DB      $1A,$AA,$40                              ; . 1 2 2 2 2 2 2 1 . . .
        DB      $06,$A9,$00                              ; . . 1 2 2 2 2 1 . . . .
        DB      $01,$54,$00                              ; . . . 1 1 1 1 . . . . .

;*******************************************************************************
; PATTERN_3A1C
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3A1C:
        DB      $03,$0A ; Width, height
        DB      $02,$A8,$00                              ; . . . 2 2 2 2 . . . . .
        DB      $09,$56,$00                              ; . . 2 1 1 1 1 2 . . . .
        DB      $25,$55,$80                              ; . 2 1 1 1 1 1 1 2 . . .
        DB      $96,$A9,$60                              ; 2 1 1 2 2 2 2 1 1 2 . .
        DB      $96,$59,$60                              ; 2 1 1 2 1 1 2 1 1 2 . .
        DB      $96,$A9,$60                              ; 2 1 1 2 2 2 2 1 1 2 . .
        DB      $96,$A9,$60                              ; 2 1 1 2 2 2 2 1 1 2 . .
        DB      $25,$55,$80                              ; . 2 1 1 1 1 1 1 2 . . .
        DB      $09,$56,$00                              ; . . 2 1 1 1 1 2 . . . .
        DB      $02,$A8,$00                              ; . . . 2 2 2 2 . . . . .

;*******************************************************************************
; PATTERN_3A3C
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3A3C:
        DB      $02,$08 ; Width, height
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $09,$60                                  ; . . 2 1 1 2 . .
        DB      $25,$98                                  ; . 2 1 1 2 1 2 .
        DB      $9A,$56                                  ; 2 1 2 2 1 1 1 2
        DB      $95,$A6                                  ; 2 1 1 1 2 2 1 2
        DB      $26,$58                                  ; . 2 1 2 1 1 2 .
        DB      $09,$60                                  ; . . 2 1 1 2 . .
        DB      $02,$80                                  ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3A4E
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A4E:
        DB      $02,$06 ; Width, height
        DB      $0A,$00                                  ; . . 2 2 . . . .
        DB      $25,$80                                  ; . 2 1 1 2 . . .
        DB      $80,$60                                  ; 2 . . . 1 2 . .
        DB      $91,$20                                  ; 2 1 . 1 . 2 . .
        DB      $24,$80                                  ; . 2 1 . 2 . . .
        DB      $0A,$00                                  ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3A5C
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A5C:
        DB      $01,$04 ; Width, height
        DB      $28                                      ; . 2 2 .
        DB      $92                                      ; 2 1 . 2
        DB      $86                                      ; 2 . 1 2
        DB      $28                                      ; . 2 2 .

;*******************************************************************************
; PATTERN_3A62
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3A62:
        DB      $01,$02 ; Width, height
        DB      $90                                      ; 2 1 . .
        DB      $60                                      ; 1 2 . .

;*******************************************************************************
; PATTERN_3A66
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A66:
        DB      $01,$04 ; Width, height
        DB      $14                                      ; . 1 1 .
        DB      $5A                                      ; 1 1 2 2
        DB      $59                                      ; 1 1 2 1
        DB      $14                                      ; . 1 1 .

;*******************************************************************************
; PATTERN_3A6C
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A6C:
        DB      $01,$04 ; Width, height
        DB      $14                                      ; . 1 1 .
        DB      $55                                      ; 1 1 1 1
        DB      $69                                      ; 1 2 2 1
        DB      $18                                      ; . 1 2 .

;*******************************************************************************
; PATTERN_3A72
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A72:
        DB      $01,$04 ; Width, height
        DB      $14                                      ; . 1 1 .
        DB      $65                                      ; 1 2 1 1
        DB      $A5                                      ; 2 2 1 1
        DB      $14                                      ; . 1 1 .

;*******************************************************************************
; PATTERN_3A78
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A78:
        DB      $01,$04 ; Width, height
        DB      $24                                      ; . 2 1 .
        DB      $69                                      ; 1 2 2 1
        DB      $55                                      ; 1 1 1 1
        DB      $14                                      ; . 1 1 .

;*******************************************************************************
; PATTERN_3A7E
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A7E:
        DB      $02,$06 ; Width, height
        DB      $0A,$00                                  ; . . 2 2 . . . .
        DB      $2A,$80                                  ; . 2 2 2 2 . . .
        DB      $AB,$E0                                  ; 2 2 2 3 3 2 . .
        DB      $9B,$A0                                  ; 2 1 2 3 2 2 . .
        DB      $2A,$80                                  ; . 2 2 2 2 . . .
        DB      $0A,$00                                  ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3A8C
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A8C:
        DB      $02,$06 ; Width, height
        DB      $0A,$00                                  ; . . 2 2 . . . .
        DB      $26,$80                                  ; . 2 1 2 2 . . .
        DB      $AA,$A0                                  ; 2 2 2 2 2 2 . .
        DB      $AF,$A0                                  ; 2 2 3 3 2 2 . .
        DB      $2B,$80                                  ; . 2 2 3 2 . . .
        DB      $0A,$00                                  ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3A9A
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A9A:
        DB      $02,$06 ; Width, height
        DB      $0A,$00                                  ; . . 2 2 . . . .
        DB      $2A,$80                                  ; . 2 2 2 2 . . .
        DB      $AE,$60                                  ; 2 2 3 2 1 2 . .
        DB      $BE,$A0                                  ; 2 3 3 2 2 2 . .
        DB      $2A,$80                                  ; . 2 2 2 2 . . .
        DB      $0A,$00                                  ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3AA8
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3AA8:
        DB      $02,$06 ; Width, height
        DB      $0A,$00                                  ; . . 2 2 . . . .
        DB      $2E,$80                                  ; . 2 3 2 2 . . .
        DB      $AF,$A0                                  ; 2 2 3 3 2 2 . .
        DB      $AA,$A0                                  ; 2 2 2 2 2 2 . .
        DB      $29,$80                                  ; . 2 2 1 2 . . .
        DB      $0A,$00                                  ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3AB6
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3AB6:
        DB      $02,$08 ; Width, height
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $0A,$A0                                  ; . . 2 2 2 2 . .
        DB      $29,$A8                                  ; . 2 2 1 2 2 2 .
        DB      $A5,$BA                                  ; 2 2 1 1 2 3 2 2
        DB      $A6,$BA                                  ; 2 2 1 2 2 3 2 2
        DB      $2A,$F8                                  ; . 2 2 2 3 3 2 .
        DB      $0A,$A0                                  ; . . 2 2 2 2 . .
        DB      $02,$80                                  ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3AC8
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3AC8:
        DB      $02,$08 ; Width, height
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $0A,$A0                                  ; . . 2 2 2 2 . .
        DB      $29,$68                                  ; . 2 2 1 1 2 2 .
        DB      $AA,$5A                                  ; 2 2 2 2 1 1 2 2
        DB      $AE,$AA                                  ; 2 2 3 2 2 2 2 2
        DB      $2F,$E8                                  ; . 2 3 3 3 2 2 .
        DB      $0A,$A0                                  ; . . 2 2 2 2 . .
        DB      $02,$80                                  ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3ADA
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3ADA:
        DB      $02,$08 ; Width, height
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $0A,$A0                                  ; . . 2 2 2 2 . .
        DB      $2F,$A8                                  ; . 2 3 3 2 2 2 .
        DB      $AE,$9A                                  ; 2 2 3 2 2 1 2 2
        DB      $AE,$5A                                  ; 2 2 3 2 1 1 2 2
        DB      $2A,$68                                  ; . 2 2 2 1 2 2 .
        DB      $0A,$A0                                  ; . . 2 2 2 2 . .
        DB      $02,$80                                  ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3AEC
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3AEC:
        DB      $02,$08 ; Width, height
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $0A,$A0                                  ; . . 2 2 2 2 . .
        DB      $2B,$F8                                  ; . 2 2 3 3 3 2 .
        DB      $AA,$BA                                  ; 2 2 2 2 2 3 2 2
        DB      $A5,$AA                                  ; 2 2 1 1 2 2 2 2
        DB      $29,$68                                  ; . 2 2 1 1 2 2 .
        DB      $0A,$A0                                  ; . . 2 2 2 2 . .
        DB      $02,$80                                  ; . . . 2 2 . . .

;*******************************************************************************
; PATTERN_3AFE
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3AFE:
        DB      $03,$0A ; Width, height
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .
        DB      $03,$FC,$00                              ; . . . 3 3 3 3 . . . . .
        DB      $0F,$7F,$00                              ; . . 3 3 1 3 3 3 . . . .
        DB      $3D,$FB,$C0                              ; . 3 3 1 3 3 2 3 3 . . .
        DB      $F7,$EA,$B0                              ; 3 3 1 3 3 2 2 2 2 3 . .
        DB      $F7,$FA,$F0                              ; 3 3 1 3 3 3 2 2 3 3 . .
        DB      $3D,$7B,$C0                              ; . 3 3 1 1 3 2 3 3 . . .
        DB      $0F,$FF,$00                              ; . . 3 3 3 3 3 3 . . . .
        DB      $03,$FC,$00                              ; . . . 3 3 3 3 . . . . .
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B1E
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B1E:
        DB      $03,$0A ; Width, height
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .
        DB      $03,$FC,$00                              ; . . . 3 3 3 3 . . . . .
        DB      $0F,$5F,$00                              ; . . 3 3 1 1 3 3 . . . .
        DB      $3D,$F7,$C0                              ; . 3 3 1 3 3 1 3 3 . . .
        DB      $FD,$FD,$F0                              ; 3 3 3 1 3 3 3 1 3 3 . .
        DB      $FF,$EF,$F0                              ; 3 3 3 3 3 2 3 3 3 3 . .
        DB      $3E,$AB,$C0                              ; . 3 3 2 2 2 2 3 3 . . .
        DB      $0F,$AF,$00                              ; . . 3 3 2 2 3 3 . . . .
        DB      $03,$EC,$00                              ; . . . 3 3 2 3 . . . . .
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B3E
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B3E:
        DB      $03,$0A ; Width, height
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .
        DB      $03,$FC,$00                              ; . . . 3 3 3 3 . . . . .
        DB      $0F,$FF,$00                              ; . . 3 3 3 3 3 3 . . . .
        DB      $3E,$D7,$C0                              ; . 3 3 2 3 1 1 3 3 . . .
        DB      $FA,$FD,$F0                              ; 3 3 2 2 3 3 3 1 3 3 . .
        DB      $EA,$BD,$F0                              ; 3 2 2 2 2 3 3 1 3 3 . .
        DB      $3E,$F7,$C0                              ; . 3 3 2 3 3 1 3 3 . . .
        DB      $0F,$DF,$00                              ; . . 3 3 3 1 3 3 . . . .
        DB      $03,$FC,$00                              ; . . . 3 3 3 3 . . . . .
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B5E
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3B5E:
        DB      $03,$0A ; Width, height
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .
        DB      $03,$BC,$00                              ; . . . 3 2 3 3 . . . . .
        DB      $0F,$AF,$00                              ; . . 3 3 2 2 3 3 . . . .
        DB      $3E,$AB,$C0                              ; . 3 3 2 2 2 2 3 3 . . .
        DB      $FF,$BF,$F0                              ; 3 3 3 3 2 3 3 3 3 3 . .
        DB      $F7,$F7,$F0                              ; 3 3 1 3 3 3 1 3 3 3 . .
        DB      $3D,$F7,$C0                              ; . 3 3 1 3 3 1 3 3 . . .
        DB      $0F,$5F,$00                              ; . . 3 3 1 1 3 3 . . . .
        DB      $03,$FC,$00                              ; . . . 3 3 3 3 . . . . .
        DB      $00,$F0,$00                              ; . . . . 3 3 . . . . . .

;*******************************************************************************
; PATTERN_3B7E
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3B7E:
        DB      $02,$08 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $00,$00                                  ; . . . . . . . .
        DB      $01,$40                                  ; . . . 1 1 . . .
        DB      $06,$90                                  ; . . 1 2 2 1 . .
        DB      $06,$90                                  ; . . 1 2 2 1 . .
        DB      $01,$40                                  ; . . . 1 1 . . .
        DB      $00,$00                                  ; . . . . . . . .
        DB      $00,$00                                  ; . . . . . . . .

;*******************************************************************************
; PATTERN_3B90
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3B90:
        DB      $02,$07 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $2F,$F8                                  ; . 2 3 3 3 3 2 .
        DB      $2F,$F8                                  ; . 2 3 3 3 3 2 .
        DB      $2A,$A8                                  ; . 2 2 2 2 2 2 .
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $00,$00                                  ; . . . . . . . .

;*******************************************************************************
; PATTERN_3BA0
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3BA0:
        DB      $02,$08 ; Width, height
        DB      $0F,$F0                                  ; . . 3 3 3 3 . .
        DB      $3F,$FC                                  ; . 3 3 3 3 3 3 .
        DB      $F5,$5F                                  ; 3 3 1 1 1 1 3 3
        DB      $F6,$9F                                  ; 3 3 1 2 2 1 3 3
        DB      $F6,$9F                                  ; 3 3 1 2 2 1 3 3
        DB      $F5,$5F                                  ; 3 3 1 1 1 1 3 3
        DB      $3F,$FC                                  ; . 3 3 3 3 3 3 .
        DB      $0F,$F0                                  ; . . 3 3 3 3 . .

;*******************************************************************************
; PATTERN_3BB2
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3BB2:
        DB      $02,$08 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $05,$50                                  ; . . 1 1 1 1 . .
        DB      $15,$54                                  ; . 1 1 1 1 1 1 .
        DB      $14,$14                                  ; . 1 1 . . 1 1 .
        DB      $14,$14                                  ; . 1 1 . . 1 1 .
        DB      $15,$54                                  ; . 1 1 1 1 1 1 .
        DB      $05,$50                                  ; . . 1 1 1 1 . .
        DB      $00,$00                                  ; . . . . . . . .

;*******************************************************************************
; PATTERN_3BC4
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BC4:
        DB      $03,$04 ; Width, height
        DB      $00,$15,$03                              ; . . . . . 1 1 1 . . . 3
        DB      $D7,$D7,$20                              ; 3 1 1 3 3 1 1 3 . 2 . .
        DB      $D7,$D7,$0C                              ; 3 1 1 3 3 1 1 3 . . 3 .
        DB      $00,$15,$01                              ; . . . . . 1 1 1 . . . 1

;*******************************************************************************
; PATTERN_3BD2
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BD2:
        DB      $03,$04 ; Width, height
        DB      $00,$15,$02                              ; . . . . . 1 1 1 . . . 2
        DB      $D7,$D7,$30                              ; 3 1 1 3 3 1 1 3 . 3 . .
        DB      $D7,$D7,$08                              ; 3 1 1 3 3 1 1 3 . . 2 .
        DB      $00,$15,$03                              ; . . . . . 1 1 1 . . . 3

;*******************************************************************************
; PATTERN_3BE0
; 2 bytes/row = 8 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3BE0:
        DB      $02,$02 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $66,$66                                  ; 1 2 1 2 1 2 1 2

;*******************************************************************************
; PATTERN_3BE6
; 2 bytes/row = 8 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3BE6:
        DB      $02,$02 ; Width, height
        DB      $BB,$BA                                  ; 2 3 2 3 2 3 2 2
        DB      $BB,$BA                                  ; 2 3 2 3 2 3 2 2

;*******************************************************************************
; PATTERN_3BEC
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3BEC:
        DB      $02,$04 ; Width, height
        DB      $77,$77                                  ; 1 3 1 3 1 3 1 3
        DB      $40,$01                                  ; 1 . . . . . . 1
        DB      $40,$01                                  ; 1 . . . . . . 1
        DB      $77,$77                                  ; 1 3 1 3 1 3 1 3

;*******************************************************************************
; PATTERN_3BF6
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3BF6:
        DB      $02,$05 ; Width, height
        DB      $1D,$00                                  ; . 1 3 1 . . . .
        DB      $66,$40                                  ; 1 2 1 2 1 . . .
        DB      $DD,$C0                                  ; 3 1 3 1 3 . . .
        DB      $66,$40                                  ; 1 2 1 2 1 . . .
        DB      $1D,$00                                  ; . 1 3 1 . . . .

;*******************************************************************************
; PATTERN_3C02
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3C02:
        DB      $02,$05 ; Width, height
        DB      $2E,$00                                  ; . 2 3 2 . . . .
        DB      $99,$80                                  ; 2 1 2 1 2 . . .
        DB      $EE,$C0                                  ; 3 2 3 2 3 . . .
        DB      $99,$80                                  ; 2 1 2 1 2 . . .
        DB      $2E,$00                                  ; . 2 3 2 . . . .

;*******************************************************************************
; PATTERN_3C0E
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3C0E:
        DB      $02,$05 ; Width, height
        DB      $04,$00                                  ; . . 1 . . . . .
        DB      $1D,$00                                  ; . 1 3 1 . . . .
        DB      $7D,$00                                  ; 1 3 3 1 . . . .
        DB      $1D,$00                                  ; . 1 3 1 . . . .
        DB      $04,$00                                  ; . . 1 . . . . .

;*******************************************************************************
; PATTERN_3C1A
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3C1A:
        DB      $02,$05 ; Width, height
        DB      $80,$80                                  ; 2 . . . 2 . . .
        DB      $22,$00                                  ; . 2 . 2 . . . .
        DB      $08,$00                                  ; . . 2 . . . . .
        DB      $22,$00                                  ; . 2 . 2 . . . .
        DB      $80,$80                                  ; 2 . . . 2 . . .

;*******************************************************************************
; PATTERN_3C26
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3C26:
        DB      $01,$02 ; Width, height
        DB      $D0                                      ; 3 1 . .
        DB      $70                                      ; 1 3 . .

;*******************************************************************************
; PATTERN_3C2A
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3C2A:
        DB      $01,$02 ; Width, height
        DB      $70                                      ; 1 3 . .
        DB      $D0                                      ; 3 1 . .

;*******************************************************************************
; PATTERN_3C2E
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C2E:
        DB      $01,$04 ; Width, height
        DB      $14                                      ; . 1 1 .
        DB      $BE                                      ; 2 3 3 2
        DB      $BE                                      ; 2 3 3 2
        DB      $14                                      ; . 1 1 .

;*******************************************************************************
; PATTERN_3C34
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C34:
        DB      $01,$04 ; Width, height
        DB      $28                                      ; . 2 2 .
        DB      $7D                                      ; 1 3 3 1
        DB      $7D                                      ; 1 3 3 1
        DB      $28                                      ; . 2 2 .

;*******************************************************************************
; PATTERN_3C3A
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C3A:
        DB      $02,$06 ; Width, height
        DB      $0F,$00                                  ; . . 3 3 . . . .
        DB      $35,$C0                                  ; . 3 1 1 3 . . .
        DB      $EF,$B0                                  ; 3 2 3 3 2 3 . .
        DB      $EF,$B0                                  ; 3 2 3 3 2 3 . .
        DB      $35,$C0                                  ; . 3 1 1 3 . . .
        DB      $0F,$00                                  ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_3C48
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C48:
        DB      $02,$06 ; Width, height
        DB      $0F,$00                                  ; . . 3 3 . . . .
        DB      $3A,$C0                                  ; . 3 2 2 3 . . .
        DB      $DF,$70                                  ; 3 1 3 3 1 3 . .
        DB      $DF,$70                                  ; 3 1 3 3 1 3 . .
        DB      $3A,$C0                                  ; . 3 2 2 3 . . .
        DB      $0F,$00                                  ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_3C56
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C56:
        DB      $02,$08 ; Width, height
        DB      $03,$C0                                  ; . . . 3 3 . . .
        DB      $0D,$70                                  ; . . 3 1 1 3 . .
        DB      $3F,$FC                                  ; . 3 3 3 3 3 3 .
        DB      $EE,$7B                                  ; 3 2 3 2 1 3 2 3
        DB      $ED,$BB                                  ; 3 2 3 1 2 3 2 3
        DB      $3F,$FC                                  ; . 3 3 3 3 3 3 .
        DB      $0D,$70                                  ; . . 3 1 1 3 . .
        DB      $03,$C0                                  ; . . . 3 3 . . .

;*******************************************************************************
; PATTERN_3C68
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C68:
        DB      $02,$08 ; Width, height
        DB      $03,$C0                                  ; . . . 3 3 . . .
        DB      $0E,$B0                                  ; . . 3 2 2 3 . .
        DB      $3F,$FC                                  ; . 3 3 3 3 3 3 .
        DB      $DD,$B7                                  ; 3 1 3 1 2 3 1 3
        DB      $DE,$77                                  ; 3 1 3 2 1 3 1 3
        DB      $3F,$FC                                  ; . 3 3 3 3 3 3 .
        DB      $0E,$B0                                  ; . . 3 2 2 3 . .
        DB      $03,$C0                                  ; . . . 3 3 . . .

;*******************************************************************************
; PATTERN_3C7A
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3C7A:
        DB      $01,$04 ; Width, height
        DB      $3C                                      ; . 3 3 .
        DB      $EB                                      ; 3 2 2 3
        DB      $EB                                      ; 3 2 2 3
        DB      $3C                                      ; . 3 3 .

;*******************************************************************************
; PATTERN_3C80
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3C80:
        DB      $02,$06 ; Width, height
        DB      $2A,$80                                  ; . 2 2 2 2 . . .
        DB      $4F,$10                                  ; 1 . 3 3 . 1 . .
        DB      $70,$D0                                  ; 1 3 . . 3 1 . .
        DB      $70,$D0                                  ; 1 3 . . 3 1 . .
        DB      $4F,$10                                  ; 1 . 3 3 . 1 . .
        DB      $2A,$80                                  ; . 2 2 2 2 . . .

;*******************************************************************************
; PATTERN_3C8E
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3C8E:
        DB      $02,$08 ; Width, height
        DB      $15,$54                                  ; . 1 1 1 1 1 1 .
        DB      $8F,$F2                                  ; 2 . 3 3 3 3 . 2
        DB      $B2,$8E                                  ; 2 3 . 2 2 . 3 2
        DB      $B4,$1E                                  ; 2 3 1 . . 1 3 2
        DB      $B4,$1E                                  ; 2 3 1 . . 1 3 2
        DB      $B2,$8E                                  ; 2 3 . 2 2 . 3 2
        DB      $8F,$F2                                  ; 2 . 3 3 3 3 . 2
        DB      $15,$54                                  ; . 1 1 1 1 1 1 .

; ROM fill bytes ($3CA0–$3FFF).
ROM_FILL_3CA0:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
