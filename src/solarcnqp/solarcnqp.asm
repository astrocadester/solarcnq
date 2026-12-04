;*******************************************************************************
; SOLAR CONQUEROR — BALLY ASTROCADE PROTOTYPE  CARTRIDGE
;*******************************************************************************
; Hardware   : Bally Astrocade, Z80, 8 KB cartridge at $2000–$3FFF
; Interpreter: Indexed sound commands; dispatcher $3472
; Original   : solarcnqp.bin — SHA-1 99139da1e5b8a52251033de6902b537d3f9ab6bc
; Build      : zmac v1.3; ./build.sh or build.bat; compare complete 8 KB
; Revision   : v20261204-0013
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
SND_MODULATOR_1                   EQU $08
SND_MODULATOR_2                   EQU $09
SND_AUX_COUNTDOWN                 EQU $0A
SND_YIELD                         EQU $0B
SND_END                           EQU $0C
SND_JUMP                          EQU $0D

        ORG     $2000

;*******************************************************************************
; Cartridge startup metadata and restart vectors
;*******************************************************************************

CART_HEADER:
        DB      $55,$18,$02,$8B,$20,$1C,$20

RST08_VECTOR:
        JP      $0000
RST10_VECTOR:
        JP      $0000
RST18_VECTOR:
        JP      $0000
RST20_VECTOR:
        JP      $0000
RST28_VECTOR:
        JP      $0000
RST30_VECTOR:
        JP      $0000

; Unclassified cartridge regions (incremental RE).
UNCLASSIFIED_2019:
        DB      $00,$95,$20,$FF,$1B,$00,$4F,$B0,$00,$00,$FF,$4B,$8B,$20,$79,$20 ; $2019
        DB      $3E,$80,$18,$02,$3E,$40,$32,$33,$4F,$FF,$4D,$6C,$20,$01,$F3,$4F ; $2029
        DB      $3A,$F3,$4F,$47,$3D,$FE,$04,$30,$F0,$21,$27,$4F,$36,$07,$23,$10 ; $2039
        DB      $FB,$FF,$17,$B8,$00,$08,$F3 ; $2049

;*******************************************************************************
; Interrupt initialization and game entry
;*******************************************************************************

INIT_INTERRUPTS:
        LD      A,$1A
        OUT     ($0D),A
        LD      A,$20
        LD      I,A
        JP      $2106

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
        DW      $207F
        DW      $205B
        DW      $2029
        DW      $2085
        DW      $2060
        DW      $2032
        DW      $0000
        DW      $2067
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
        CALL    NATIVE_20B6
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

NATIVE_20B6:
        LD      A,($4FFF)
        OR      $40
        NOP
        NOP
        LD      HL,$4E6B
        CALL    $2EA5
        CALL    NATIVE_2D5F
        LD      A,($4FEB)
        RRA
        JR      C,NATIVE_20E1
        LD      HL,$4EDE
        CALL    $2EA5
        LD      HL,$4EF0
        CALL    $2EA5
        LD      HL,$4F0D
        CALL    $2FAA
        JP      NATIVE_20F0

NATIVE_20E1:
        CALL    NATIVE_2B30
        LD      HL,$4ECD
        CALL    $2EA5
        LD      HL,$4F01
        CALL    $2EA5

NATIVE_20F0:
        CALL    NATIVE_2D50
        CALL    $3406
        LD      A,($4FFF)
        NOP
        NOP
        JP      $0200
        DB      $63,$7D,$F4,$00,$63,$7D,$F4,$00,$FF,$07,$BD,$26,$FB,$CD,$FE,$2D ; $20FE
        DB      $FF,$43,$2A,$21,$FF,$45,$69,$24,$CD,$F5,$29,$CD,$03,$34,$CD,$46 ; $210E
        DB      $28,$CD,$2E,$21,$CD,$C0,$22,$CD,$95,$25,$18,$E0,$00,$00,$00,$00 ; $211E
        DB      $CD,$1A,$22,$47,$CB,$78,$C8,$DD,$4E,$07,$CB,$79,$C0,$CB,$70,$C2 ; $212E
        DB      $B8,$21,$CB,$68,$C2,$D2,$21,$CB,$59,$C2,$D2,$21,$0E,$00,$2A,$C9 ; $213E
        DB      $4E,$CD,$07,$25,$E5,$78,$E6,$0F,$FF,$5B,$2A,$22,$E6,$03,$FF,$5D ; $214E
        DB      $42,$22,$E1,$19,$BC,$38,$64,$DD,$BE,$03,$28,$01,$0C,$22,$C9,$4E ; $215E
        DB      $2A,$CB,$4E,$CD,$0E,$25,$E5,$78,$E6,$03,$CB,$60,$28,$02,$F6,$04 ; $216E
        DB      $FF,$5B,$32,$22,$E6,$03,$FF,$5D,$BC,$22,$E1,$19,$BC,$38,$3C,$7C ; $217E
        DB      $FE,$09,$38,$37,$DD,$BE,$05,$28,$01,$0C,$22,$CB,$4E,$0D,$F8,$DD ; $218E
        DB      $5E,$03,$DD,$56,$05,$78,$E6,$03,$01,$07,$00,$DD,$CB,$00,$76,$21 ; $219E
        DB      $20,$37,$28,$03,$21,$28,$37,$C3,$CF,$24,$DD,$CB,$07,$9E,$DD,$36 ; $21AE
        DB      $06,$03,$DD,$34,$00,$DD,$CB,$00,$56,$28,$D4,$DD,$36,$00,$00,$DD ; $21BE
        DB      $CB,$07,$FE,$C9,$78,$E6,$03,$47,$C5,$CD,$FD,$21,$CD,$75,$2E,$CD ; $21CE
        DB      $0F,$22,$CD,$19,$2B,$C1,$78,$FF,$5D,$4E,$22,$4F,$04,$AF,$37,$17 ; $21DE
        DB      $10,$FD,$DD,$B6,$01,$DD,$77,$01,$DD,$36,$00,$C0,$C3,$D3,$2B,$CD ; $21EE
        DB      $1A,$22,$E6,$03,$FF,$5B,$46,$22,$62,$6B,$DD,$4E,$03,$DD,$46,$05 ; $21FE
        DB      $C9,$CD,$1A,$22,$E6,$03,$FF,$5B,$22,$22,$18,$EC,$DD,$21,$C7,$4E ; $220E
        DB      $DD,$7E,$00,$C9,$0F,$09,$13,$09,$17,$09,$19,$09,$00,$00,$00,$00 ; $221E
        DB      $00,$00,$00,$00,$00,$01,$80,$00,$40,$00,$20,$00,$00,$FF,$80,$FF ; $222E
        DB      $C0,$FF,$E0,$FF,$9C,$98,$94,$90,$08,$05,$0C,$09,$10,$0D,$14,$11 ; $223E
        DB      $04,$03,$02,$01,$21,$11,$4F,$CB,$C6,$DD,$21,$C7,$4E,$DD,$CB,$00 ; $224E
        DB      $7E,$C2,$D9,$23,$DD,$7E,$01,$FE,$0F,$D2,$D9,$23,$21,$41,$4F,$CB ; $225E
        DB      $CE,$5F,$FF,$77,$00,$E6,$03,$57,$3C,$47,$AF,$37,$17,$10,$FD,$A3 ; $226E
        DB      $20,$F0,$3A,$69,$4E,$FE,$2E,$3E,$09,$30,$07,$7A,$FF,$5D,$BC,$22 ; $227E
        DB      $CB,$E2,$DD,$77,$05,$FF,$77,$8C,$DD,$77,$03,$CD,$B4,$22,$41,$3A ; $228E
        DB      $65,$4E,$CD,$B4,$22,$79,$B8,$3E,$80,$28,$06,$CB,$DF,$38,$02,$EE ; $229E
        DB      $0C,$B2,$DD,$77,$00,$C9 ; $22AE

;*******************************************************************************
; Repeated subtraction by 50.
;*******************************************************************************

DIVIDE_BY_50:
        LD      C,$FF

NATIVE_22B6:
        INC     C
        SUB     $32
        JR      NC,NATIVE_22B6
        RET
        DB      $58,$54,$50,$4C,$DD,$21,$EA,$4E,$DD,$4E,$07,$CB,$79,$C0,$DD,$46 ; $22BC
        DB      $00,$CB,$78,$C8,$CB,$70,$C2,$80,$23,$CB,$68,$C2,$9B,$23,$CB,$59 ; $22CC
        DB      $C2,$9B,$23,$0E,$00,$FD,$21,$60,$4E,$D9,$FD,$7E,$05,$DD,$96,$03 ; $22DC
        DB      $30,$02,$ED,$44,$57,$FD,$7E,$09,$DD,$96,$05,$30,$02,$ED,$44,$67 ; $22EC
        DB      $2E,$40,$5D,$CB,$3C,$28,$0C,$CB,$3A,$20,$F8,$CB,$3D,$CB,$3C,$20 ; $22FC
        DB      $FA,$18,$06,$CB,$3B,$CB,$3A,$20,$FA,$E5,$D9,$D1,$2A,$EC,$4E,$FD ; $230C
        DB      $7E,$05,$94,$DC,$BD,$23,$C6,$04,$FE,$08,$38,$0F,$19,$7C,$FE,$A0 ; $231C
        DB      $30,$64,$DD,$BE,$03,$28,$01,$0C,$22,$EC,$4E,$D9,$D5,$D9,$D1,$2A ; $232C
        DB      $EE,$4E,$FD,$7E,$09,$94,$DC,$BD,$23,$C6,$02,$FE,$04,$38,$13,$19 ; $233C
        DB      $7C,$FE,$08,$38,$41,$FE,$57,$30,$3D,$DD,$BE,$05,$28,$01,$0C,$22 ; $234C
        DB      $EE,$4E,$0D,$F8,$CD,$0B,$29,$DD,$7E,$00,$E6,$03,$DD,$5E,$03,$DD ; $235C
        DB      $56,$05,$01,$07,$00,$DD,$CB,$00,$76,$21,$40,$37,$28,$03,$21,$48 ; $236C
        DB      $37,$C3,$CF,$24,$DD,$CB,$07,$9E,$DD,$36,$06,$04,$DD,$34,$00,$DD ; $237C
        DB      $7E,$00,$E6,$03,$20,$D1,$DD,$36,$00,$00,$DD,$CB,$07,$FE,$C9,$DD ; $238C
        DB      $34,$01,$21,$40,$4F,$CB,$E6,$CD,$19,$29,$CD,$C5,$23,$CD,$75,$2E ; $239C
        DB      $11,$10,$09,$CD,$C8,$23,$CD,$19,$2B,$01,$06,$00,$CD,$D3,$2B,$18 ; $23AC
        DB      $A6,$7A,$2F,$57,$7B,$2F,$5F,$13,$C9,$11,$09,$07,$DD,$21,$EA,$4E ; $23BC
        DB      $62,$6B,$DD,$4E,$03,$DD,$46,$05,$C9,$AF,$32,$11,$4F,$3A,$11,$4F ; $23CC
        DB      $FE,$0F,$C8,$3A,$12,$4F,$CB,$6F,$28,$20,$3A,$EB,$4E,$FE,$04,$38 ; $23DC
        DB      $19,$3A,$C8,$4E,$FE,$0F,$20,$12,$3A,$FD,$4E,$FE,$04,$38,$0B,$21 ; $23EC
        DB      $12,$4F,$CB,$E6,$3E,$02,$32,$D9,$4F,$C9,$FF,$77,$00,$E6,$03,$3C ; $23FC
        DB      $32,$D6,$4F,$3A,$60,$4E,$E6,$B0,$FE,$80,$C0,$FF,$77,$00,$E6,$03 ; $240C

;*******************************************************************************
; Select a native address using BIOS INDEXW.
;*******************************************************************************

OBJECT_INDEX_DISPATCH:
        RST     $38
        DB      INDEXW+1
        DW      OBJECT_DISPATCH_TABLE
        EX      DE,HL
        JP      (HL)

;*******************************************************************************
; Four indexed native destinations.
;*******************************************************************************

OBJECT_DISPATCH_TABLE:
        DW      $255B
        DW      $242A
        DW      $281A
        DW      $2252
        DB      $21,$11,$4F,$CB,$CE,$DD,$21,$EA,$4E,$DD,$CB,$00,$7E,$C2,$D9,$23 ; $242A
        DB      $DD,$7E,$01,$FE,$04,$D2,$D9,$23,$CD,$82,$2C,$E6,$0F,$FF,$5B,$61 ; $243A
        DB      $24,$FF,$77,$00,$A3,$82,$DD,$77,$05,$DD,$36,$03,$93,$DD,$36,$00 ; $244A
        DB      $80,$21,$40,$4F,$CB,$DE,$C9,$0F,$25,$0F,$24,$1F,$13,$3F,$0C,$54 ; $245A
        DB      $E0,$2C,$55,$A1,$24,$56,$E4,$2C,$57,$A5,$24,$58,$E8,$2C,$59,$A9 ; $246A
        DB      $24,$5A,$EC,$2C,$5B,$AD,$24,$4F,$03,$2C,$50,$E6,$2B,$51,$9D,$24 ; $247A
        DB      $41,$BD,$24,$06,$06,$21,$42,$D5,$23,$43,$35,$29,$45,$C3,$24,$44 ; $248A
        DB      $03,$2F,$C0,$FF,$11,$FF,$C9,$1E,$01,$18,$0A,$1E,$02,$18,$06,$1E ; $249A
        DB      $03,$18,$02,$1E,$04,$3A,$26,$4F,$BB,$C0,$21,$61,$4E,$7E,$E6,$F0 ; $24AA
        DB      $B0,$77,$C9,$21,$13,$4F,$CB,$CE,$C9,$21,$33,$4F,$CB,$EE,$21,$24 ; $24BA
        DB      $4F,$34,$C3,$06,$21 ; $24CA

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
        JR      NZ,NATIVE_24DE
        LD      C,$05
        ADD     HL,BC

NATIVE_24DE:
        PUSH    HL
        PUSH    IY
        POP     HL
        LD      C,A
        ADD     HL,BC
        ADD     HL,BC
        EX      (SP),HL
        CALL    NATIVE_24F8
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
        DB      $C9 ; $24F7

NATIVE_24F8:
        LD      A,E
        AND     $03
        OR      $20
        INC     HL
        LD      (HL),A
        CALL    NATIVE_2B94
        INC     HL
        LD      (HL),E
        INC     HL
        LD      (HL),D
        RET
        DB      $7C,$D9,$21,$42,$25,$18,$12,$7C,$D9,$21,$55,$25,$D6,$2E,$38,$07 ; $2507
        DB      $CD,$25,$25,$A7,$ED,$52,$C9,$ED,$44,$CD,$25,$25,$19,$C9,$0F,$0F ; $2517
        DB      $0F,$E6,$1F,$FF,$5C,$5F,$16,$00,$D5,$CD,$82,$2C,$D1,$E6,$0F,$3C ; $2527
        DB      $21,$00,$00,$19,$3D,$20,$FC,$E5,$D9,$D1,$C9,$03,$03,$03,$03,$04 ; $2537
        DB      $04,$04,$04,$05,$05,$06,$07,$08,$09,$0A,$0C,$10,$15,$20,$00,$02 ; $2547
        DB      $02,$02,$02,$02,$21,$11,$4F,$CB,$D6,$DD,$21,$FC,$4E,$DD,$CB,$00 ; $2557
        DB      $7E,$C2,$D9,$23,$DD,$7E,$01,$FE,$04,$D2,$D9,$23,$21,$42,$4F,$CB ; $2567
        DB      $E6,$FF,$77,$00,$E6,$3F,$C6,$0C,$47,$D6,$58,$FE,$08,$78,$30,$02 ; $2577
        DB      $C6,$08,$DD,$77,$04,$DD,$36,$03,$93,$DD,$36,$00,$80,$C9,$CD,$A1 ; $2587
        DB      $26,$47,$DD,$4E,$06,$CB,$79,$C0,$CB,$78,$C8,$CB,$70,$C2,$46,$26 ; $2597
        DB      $CB,$68,$C2,$61,$26,$CB,$59,$C2,$61,$26,$E6,$0C,$57,$DD,$7E,$04 ; $25A7
        DB      $FE,$2E,$38,$04,$D6,$5C,$ED,$44,$D6,$12,$1E,$77,$38,$0E,$D6,$06 ; $25B7
        DB      $1E,$57,$38,$08,$D6,$06,$1E,$37,$38,$02,$1E,$17,$DD,$7E,$03,$BB ; $25C7
        DB      $30,$02,$CB,$E0,$CB,$60,$20,$14,$16,$0C,$FE,$38,$38,$0E,$16,$08 ; $25D7
        DB      $FE,$58,$38,$08,$16,$04,$FE,$78,$38,$02,$16,$00,$78,$E6,$F3,$B2 ; $25E7
        DB      $DD,$77,$00,$1F,$1F,$E6,$03,$FF,$5D,$B9,$26,$CB,$60,$28,$02,$ED ; $25F7
        DB      $44,$5F,$17,$16,$00,$30,$01,$15,$2A,$FE,$4E,$19,$7C,$CB,$60,$16 ; $2607
        DB      $94,$28,$02,$16,$90,$BA,$30,$39,$DD,$BE,$03,$22,$FE,$4E,$C8,$CD ; $2617
        DB      $0B,$29,$DD,$7E,$00,$E6,$0F,$DD,$5E,$03,$DD,$56,$04,$01,$06,$00 ; $2627
        DB      $DD,$CB,$00,$76,$21,$50,$37,$28,$03,$21,$70,$37,$C3,$CF,$24,$DD ; $2637
        DB      $CB,$06,$9E,$DD,$36,$05,$04,$DD,$34,$00,$DD,$7E,$00,$E6,$03,$20 ; $2647
        DB      $D1,$DD,$36,$00,$00,$DD,$CB,$06,$FE,$C9,$DD,$34,$01,$21,$41,$4F ; $2657
        DB      $CB,$E6,$CD,$19,$29,$CD,$80,$26,$CD,$75,$2E,$CD,$94,$26,$CD,$19 ; $2667
        DB      $2B,$01,$07,$00,$CD,$D3,$2B,$18,$A9,$CD,$A1,$26,$1F,$1F,$E6,$03 ; $2677
        DB      $FF,$5B,$B1,$26,$62,$6B,$DD,$4E,$03,$DD,$46,$04,$C9,$CD,$A1,$26 ; $2687
        DB      $1F,$1F,$E6,$03,$FF,$5B,$A9,$26,$18,$EA,$DD,$21,$FC,$4E,$DD,$7E ; $2697
        DB      $00,$C9,$0D,$09,$0F,$09,$11,$09,$13,$09,$06,$03,$08,$05,$0A,$07 ; $26A7
        DB      $0C,$09,$F8,$F0,$E8,$E0,$19,$FE,$20,$05,$66,$27,$05,$16,$27,$05 ; $26B7
        DB      $99,$27,$35,$23,$00,$4C,$F8,$27,$05,$BD,$27,$35,$0A,$36,$54,$EB ; $26C7
        DB      $27,$05,$A9,$2B,$7B,$01,$42,$4F,$05,$CA,$27,$05,$66,$27,$35,$1E ; $26D7
        DB      $0C,$D4,$F5,$27,$05,$A9,$2B,$7B,$01,$41,$4F,$05,$CE,$27,$05,$66 ; $26E7
        DB      $27,$7B,$80,$DE,$4F,$37,$40,$00,$04,$01,$26,$4F,$7B,$08,$13,$4F ; $26F7
        DB      $05,$B9,$29,$05,$83,$29,$7B,$01,$D6,$4F,$7B,$01,$D8,$4F,$08,$21 ; $2707
        DB      $33,$4F,$CB,$6E,$C8,$21,$24,$4F,$7E,$FE,$05,$20,$02,$36,$00,$21 ; $2717
        DB      $40,$4F,$CB,$EE,$FE,$05,$20,$10,$FF,$35,$20,$48,$04,$0D,$28,$08 ; $2727
        DB      $21,$26,$4F,$CD,$FB,$2B,$34,$08,$FF,$5B,$6F,$27,$EB,$0E,$4C,$11 ; $2737
        DB      $1C,$28,$FF,$34,$FF,$5B,$79,$27,$42,$4B,$CD,$D3,$2B,$FF,$35,$04 ; $2747
        DB      $00,$88,$02,$28,$FF,$35,$4C,$28,$4C,$08,$28,$FF,$05,$D2,$27,$F3 ; $2757
        DB      $FF,$1B,$00,$40,$14,$0F,$00,$C3,$00,$34,$85,$27,$89,$27,$8D,$27 ; $2767
        DB      $91,$27,$95,$27,$50,$00,$00,$01,$00,$02,$00,$03,$00,$05,$20,$35 ; $2777
        DB      $30,$00,$31,$30,$30,$00,$32,$30,$30,$00,$33,$30,$30,$00,$35,$30 ; $2787
        DB      $30,$00,$21,$33,$4F,$CB,$6E,$CB,$AE,$C0,$06,$04,$3A,$F3,$4F,$3C ; $2797
        DB      $4F,$21,$26,$4F,$7E,$3C,$B9,$38,$02,$3E,$01,$77,$CD,$FB,$2B,$7E ; $27A7
        DB      $A7,$C0,$10,$E8,$FF,$78,$0E,$48,$11,$48,$19,$3A,$26,$4F,$F6,$30 ; $27B7
        DB      $FF,$32,$C9,$16,$60,$18,$06,$16,$34,$18,$02,$16,$40,$FF,$51,$02 ; $27C7
        DB      $D5,$CD,$03,$34,$D1,$3A,$26,$4F,$C6,$0F,$4F,$ED,$78,$CB,$67,$C0 ; $27D7
        DB      $15,$20,$EA,$C9,$47,$45,$54,$20,$52,$45,$41,$44,$59,$00,$47,$4F ; $27E7
        DB      $00,$50,$4C,$41,$59,$45,$52,$00,$55,$50,$00,$42,$4F,$4E,$55,$53 ; $27F7
        DB      $00,$20,$50,$54,$53,$00,$45,$58,$54,$52,$41,$20,$50,$4C,$41,$59 ; $2807
        DB      $45,$52,$00,$21,$11,$4F,$CB,$DE,$DD,$21,$D9,$4E,$DD,$CB,$00,$7E ; $2817
        DB      $C2,$D9,$23,$3A,$12,$4F,$CB,$6F,$C2,$D9,$23,$21,$42,$4F,$CB,$D6 ; $2827
        DB      $DD,$36,$04,$2E,$DD,$36,$02,$8C,$DD,$36,$00,$80,$C3,$35,$29,$DD ; $2837
        DB      $21,$D9,$4E,$DD,$4E,$06,$CB,$79,$C0,$DD,$46,$00,$CB,$78,$C8,$CB ; $2847
        DB      $70,$C2,$CE,$28,$CB,$68,$C2,$E9,$28,$CB,$59,$C2,$E9,$28,$0E,$00 ; $2857
        DB      $2A,$DA,$4E,$CD,$07,$25,$11,$40,$FF,$19,$7C,$FE,$A0,$30,$6A,$DD ; $2867
        DB      $BE,$02,$28,$01,$0C,$22,$DA,$4E,$2A,$DC,$4E,$CD,$0E,$25,$DD,$7E ; $2877
        DB      $00,$E6,$0C,$11,$00,$00,$28,$0A,$11,$C0,$FF,$D6,$04,$28,$03,$11 ; $2887
        DB      $40,$00,$19,$7C,$FE,$08,$38,$41,$FE,$58,$30,$3D,$DD,$BE,$04,$28 ; $2897
        DB      $01,$0C,$22,$DC,$4E,$0D,$F8,$CD,$0B,$29,$DD,$7E,$00,$E6,$03,$DD ; $28A7
        DB      $5E,$02,$DD,$56,$04,$01,$06,$00,$DD,$CB,$00,$76,$21,$30,$37,$28 ; $28B7
        DB      $03,$21,$38,$37,$C3,$CF,$24,$DD,$CB,$06,$9E,$DD,$36,$05,$04,$DD ; $28C7
        DB      $34,$00,$DD,$7E,$00,$E6,$03,$20,$D1,$DD,$36,$00,$00,$DD,$CB,$06 ; $28D7
        DB      $FE,$C9,$21,$42,$4F,$CB,$DE,$CD,$19,$29,$CD,$24,$29,$CD,$75,$2E ; $28E7
        DB      $21,$13,$09,$11,$0F,$09,$CD,$2A,$29,$CD,$19,$2B,$01,$05,$00,$CD ; $28F7
        DB      $D3,$2B,$18,$A6,$78,$E6,$FC,$4F,$78,$3C,$E6,$03,$B1,$DD,$77,$00 ; $2907
        DB      $47,$C9,$DD,$7E,$00,$E6,$F0,$F6,$40,$DD,$77,$00,$C9,$21,$0C,$09 ; $2917
        DB      $11,$08,$05,$DD,$21,$D9,$4E,$DD,$4E,$02,$DD,$46,$04,$C9,$FD,$21 ; $2927
        DB      $60,$4E,$FD,$7E,$00,$E6,$90,$FE,$80,$C0,$DD,$21,$D9,$4E,$DD,$CB ; $2937
        DB      $00,$7E,$C8,$21,$12,$4F,$CB,$6E,$C0,$FF,$77,$00,$E6,$01,$3C,$32 ; $2947
        DB      $D7,$4F,$0E,$00,$FD,$7E,$05,$DD,$BE,$02,$30,$16,$FD,$7E,$09,$DD ; $2957
        DB      $96,$04,$F5,$D1,$C6,$03,$FE,$06,$38,$08,$CB,$7B,$0E,$04,$20,$02 ; $2967
        DB      $0E,$08,$DD,$7E,$00,$E6,$F3,$B1,$DD,$77,$00,$C9,$21,$26,$4F,$CD ; $2977
        DB      $FB,$2B,$7E,$3D,$C8,$FE,$0D,$38,$02,$3E,$0C,$47,$F3,$3E,$20,$D3 ; $2987
        DB      $0C,$21,$AD,$29,$5E,$23,$16,$00,$E5,$EB,$C5,$11,$78,$37,$CD,$E6 ; $2997
        DB      $2E,$C1,$E1,$10,$EF,$C9,$04,$06,$08,$0A,$0C,$0E,$18,$1A,$1C,$1E ; $29A7
        DB      $20,$22,$DD,$21,$60,$4E,$DD,$36,$00,$E0,$DD,$36,$03,$01,$DD,$36 ; $29B7
        DB      $05,$04,$DD,$36,$07,$01,$DD,$36,$09,$0F,$DD,$36,$0A,$02,$C9,$DD ; $29C7
        DB      $36,$0B,$08,$DD,$35,$0A,$F2,$A9,$2A,$DD,$36,$00,$00,$DD,$CB,$0C ; $29D7
        DB      $FE,$3E,$02,$32,$DA,$4F,$21,$26,$4F,$CD,$FB,$2B,$35,$C9,$DD,$21 ; $29E7
        DB      $60,$4E,$DD,$CB,$0C,$7E,$C0,$DD,$CB,$00,$7E,$C8,$DD,$CB,$00,$66 ; $29F7
        DB      $20,$CD,$DD,$CB,$0C,$5E,$C4,$E7,$2A,$DD,$CB,$00,$6E,$C4,$CD,$2A ; $2A07
        DB      $DD,$7E,$01,$E6,$0F,$47,$0E,$00,$2A,$64,$4E,$7C,$FE,$08,$38,$07 ; $2A17
        DB      $DD,$CB,$00,$6E,$CC,$07,$25,$ED,$5B,$62,$4E,$CB,$50,$28,$08,$ED ; $2A27
        DB      $52,$30,$12,$CB,$90,$18,$18,$CB,$58,$28,$01,$19,$7C,$FE,$98,$38 ; $2A37
        DB      $04,$CB,$98,$18,$0A,$7C,$DD,$BE,$05,$28,$01,$0C,$22,$64,$4E,$2A ; $2A47
        DB      $68,$4E,$DD,$7E,$05,$FE,$08,$38,$07,$DD,$CB,$00,$6E,$CC,$0E,$25 ; $2A57
        DB      $ED,$5B,$66,$4E,$CB,$40,$28,$0B,$ED,$52,$7C,$FE,$08,$30,$12,$CB ; $2A67
        DB      $80,$18,$18,$CB,$48,$28,$0A,$19,$7C,$FE,$55,$38,$04,$CB,$88,$18 ; $2A77
        DB      $0A,$7C,$DD,$BE,$09,$28,$01,$0C,$22,$68,$4E,$DD,$CB,$00,$76,$DD ; $2A87
        DB      $CB,$00,$B6,$20,$02,$0D,$F8,$78,$A7,$28,$07,$FF,$5D,$0E,$2B,$DD ; $2A97
        DB      $77,$0A,$DD,$5E,$05,$DD,$56,$09,$DD,$7E,$0A,$01,$0C,$00,$21,$00 ; $2AA7
        DB      $37,$DD,$CB,$00,$66,$CA,$CF,$24,$D5,$FF,$5B,$FF,$2A,$E1,$19,$EB ; $2AB7
        DB      $21,$10,$37,$C3,$CF,$24,$DD,$7E,$05,$FE,$10,$30,$09,$DD,$7E,$01 ; $2AC7
        DB      $E6,$F8,$DD,$77,$01,$C9,$DD,$CB,$00,$AE,$21,$13,$4F,$CB,$CE,$C9 ; $2AD7
        DB      $DD,$CB,$0C,$9E,$DD,$CB,$00,$6E,$C0,$DD,$CB,$00,$E6,$DD,$36,$0A ; $2AE7
        DB      $08,$21,$40,$4F,$CB,$D6,$E1,$C9,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD ; $2AF7
        DB      $FD,$FD,$FF,$FF,$01,$01,$03,$03,$00,$04,$00,$06,$07,$05,$00,$02 ; $2B07
        DB      $01,$03,$FD,$21,$60,$4E,$79,$FD,$96,$05,$84,$BD,$D0,$78,$FD,$96 ; $2B17
        DB      $09,$82,$BB,$D0,$FD,$CB,$0C,$DE,$C9 ; $2B27

NATIVE_2B30:
        LD      HL,$4F13
        LD      A,(HL)
        AND     A
        RET     Z
        RRA
        JR      C,NATIVE_2B78
        RRA
        LD      DE,$4F40
        JR      C,NATIVE_2B6A
        RRA
        JR      C,NATIVE_2B81
        SET     2,(HL)
        EX      DE,HL
        SET     0,(HL)
        LD      A,$04

NATIVE_2B49:
        LD      ($4FFF),A
        LD      A,$20
        OUT     ($0C),A
        LD      HL,$0168
        LD      DE,$3100
        LD      C,$13

NATIVE_2B58:
        LD      B,$04

NATIVE_2B5A:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_2B5A
        PUSH    DE
        LD      DE,$0024
        ADD     HL,DE
        POP     DE
        DEC     C
        JR      NZ,NATIVE_2B58
        RET

NATIVE_2B6A:
        LD      (HL),$00
        EX      DE,HL
        SET     1,(HL)
        LD      HL,$4FDE
        SET     6,(HL)
        LD      A,$26
        JR      NATIVE_2B49

NATIVE_2B78:
        RES     0,(HL)
        SET     2,(HL)
        LD      DE,$7D63
        JR      NATIVE_2B88

NATIVE_2B81:
        RES     2,(HL)
        SET     0,(HL)
        LD      DE,$637D

NATIVE_2B88:
        LD      C,$02
        JR      Z,$2B8E
        LD      C,$06
        DB      $ED,$51,$0C,$ED,$59,$C9 ; $2B8E

NATIVE_2B94:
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
        DB      $FF,$37,$00,$55,$08,$84,$2B,$4F,$3A,$F3,$4F,$3D,$C8,$FF,$37,$28 ; $2BA9
        DB      $55,$04,$84,$2D,$4F,$3D,$C8,$FF,$37,$50,$55,$0C,$84,$2F,$4F,$3D ; $2BB9
        DB      $C8,$FF,$37,$78,$55,$04,$84,$31,$4F,$C9,$CD,$F8,$2B,$19,$79,$86 ; $2BC9
        DB      $27,$77,$23,$78,$8E,$27,$77,$21,$DE,$4F,$CB,$FE,$C9,$CD,$F8,$2B ; $2BD9
        DB      $19,$01,$08,$C4,$11,$48,$01,$DD,$21,$0D,$02,$F3,$FF,$36,$C9,$21 ; $2BE9
        DB      $29,$4F,$3A,$26,$4F,$5F,$16,$00,$19,$C9,$3E,$5F,$D3,$01,$CD,$82 ; $2BF9
        DB      $2C,$FE,$F0,$3E,$04,$30,$2A,$FF,$77,$00,$47,$0F,$0F,$0F,$E6,$1F ; $2C09
        DB      $D6,$0A,$FE,$0D,$38,$E4,$78,$F6,$07,$D3,$01,$FF,$77,$00,$E6,$03 ; $2C19
        DB      $4F,$47,$04,$3E,$08,$17,$10,$FD,$57,$A6,$20,$EF,$7A,$B6,$E6,$F0 ; $2C29
        DB      $B1,$77,$E6,$0F,$FF,$5B,$97,$2C,$D9,$FF,$5B,$A1,$2C,$EB,$16,$01 ; $2C39
        DB      $F3,$3E,$04,$D3,$19,$3E,$28,$D3,$0C,$0E,$08,$D9,$1A,$13,$D9,$CD ; $2C49
        DB      $8A,$2C,$37,$CB,$12,$0D,$20,$F3,$0E,$08,$D9,$1B,$1A,$D9,$CB,$1A ; $2C59
        DB      $CD,$8A,$2C,$0D,$20,$F4,$CD,$82,$2C,$FE,$04,$28,$06,$21,$D3,$2C ; $2C69
        DB      $C3,$D9,$2E,$21,$12,$4F,$CB,$EE,$C9,$21,$1F,$4F,$CD,$FB,$2B,$7E ; $2C79
        DB      $C9,$47,$72,$23,$72,$D5,$11,$27,$00,$19,$D1,$10,$F5,$C9,$CB,$2C ; $2C89
        DB      $C3,$2C,$BB,$2C,$B3,$2C,$AB,$2C,$EE,$05,$86,$04,$1E,$03,$06,$02 ; $2C99
        DB      $26,$00,$02,$03,$04,$05,$06,$07,$09,$0A,$01,$02,$03,$04,$05,$06 ; $2CA9
        DB      $07,$08,$01,$01,$02,$03,$04,$05,$06,$07,$01,$01,$02,$02,$03,$03 ; $2CB9
        DB      $04,$04,$01,$01,$01,$01,$01,$02,$02,$02,$20,$2E,$07,$D8,$2C,$01 ; $2CC9
        DB      $06,$3F,$3F,$FF,$FF,$3F,$3F,$1E,$01,$18,$0A,$1E,$02,$18,$06,$1E ; $2CD9
        DB      $03,$18,$02,$1E,$04,$3A,$26,$4F,$BB,$C0,$CB,$60,$C8,$3A,$12,$4F ; $2CE9
        DB      $CB,$67,$C0,$FD,$21,$60,$4E,$FD,$CB,$00,$66,$C0,$DD,$21,$77,$4E ; $2CF9
        DB      $06,$08,$11,$0A,$00,$DD,$CB,$00,$7E,$28,$05,$DD,$19,$10,$F6,$C9 ; $2D09
        DB      $FD,$CB,$00,$6E,$C0,$21,$42,$4F,$CB,$CE,$FD,$7E,$0A,$F6,$80,$DD ; $2D19
        DB      $77,$00,$E6,$07,$FF,$5B,$40,$2D,$7B,$FD,$86,$05,$DD,$77,$01,$7A ; $2D29
        DB      $FD,$86,$09,$DD,$77,$02,$C9,$03,$FC,$0A,$FC,$0A,$03,$0A,$0A,$03 ; $2D39
        DB      $0A,$FD,$0A,$FC,$03,$FC,$FC ; $2D49

NATIVE_2D50:
        LD      HL,$4E77
        LD      B,$08

NATIVE_2D55:
        CALL    NATIVE_2D6E
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_2D55
        RET

NATIVE_2D5F:
        LD      HL,$4E7A
        LD      B,$08

NATIVE_2D64:
        CALL    NATIVE_2DC2
        LD      DE,$000A
        ADD     HL,DE
        DJNZ    NATIVE_2D64
        RET

NATIVE_2D6E:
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
        LD      HL,$2DB2
        ADD     HL,DE
        ADD     HL,DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        POP     HL
        INC     HL
        LD      A,(HL)
        ADD     A,E
        CP      $A0
        JR      NC,NATIVE_2DAE
        LD      (HL),A
        LD      E,A
        INC     HL
        LD      A,(HL)
        ADD     A,D
        CP      $08
        JR      C,NATIVE_2DAE
        CP      $5B
        JR      NC,NATIVE_2DAE
        LD      (HL),A
        LD      D,A
        INC     HL
        PUSH    HL
        BIT     4,(HL)
        JR      NZ,NATIVE_2DA4
        INC     HL
        INC     HL
        INC     HL

NATIVE_2DA4:
        CALL    NATIVE_24F8
        POP     HL
        SET     5,(HL)
        SET     7,(HL)
        POP     HL
        RET

NATIVE_2DAE:
        POP     HL
        SET     6,(HL)
        RET
        DB      $00,$FE,$02,$FE,$02,$00,$02,$02,$00,$02,$FE,$02,$FE,$00,$FE,$FE ; $2DB2

NATIVE_2DC2:
        BIT     7,(HL)
        RET     Z
        RES     7,(HL)
        PUSH    HL
        BIT     6,(HL)
        RES     6,(HL)
        CALL    NZ,NATIVE_2DEA
        POP     HL
        BIT     5,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $70
        LD      (HL),A
        PUSH    HL
        IN      A,($08)
        CALL    NATIVE_2DEA
        POP     HL
        IN      A,($08)
        AND     A
        RET     Z
        PUSH    HL
        POP     IX
        SET     5,(IX-$03)
        RET

NATIVE_2DEA:
        BIT     4,(HL)
        LD      DE,$0003
        JR      Z,NATIVE_2DF2
        ADD     HL,DE

NATIVE_2DF2:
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
        DB      $FD,$21,$77,$4E,$06,$08,$C5,$CD,$11,$2E,$C1,$11,$0A,$00,$FD,$19 ; $2DFE
        DB      $10,$F4,$C9,$FD,$46,$00,$CB,$78,$C8,$FD,$CB,$03,$7E,$C0,$CB,$70 ; $2E0E
        DB      $20,$28,$CB,$68,$C8,$FD,$7E,$01,$FE,$98,$38,$27,$21,$12,$4F,$CB ; $2E1E
        DB      $6E,$20,$17,$FD,$7E,$02,$D6,$2F,$FE,$02,$30,$0E,$CB,$EE,$21,$41 ; $2E2E
        DB      $4F,$CB,$DE,$21,$D3,$2C,$F3,$CD,$D9,$2E,$FD,$36,$00,$00,$FD,$CB ; $2E3E
        DB      $03,$FE,$C9,$CD,$FD,$21,$CD,$6E,$2E,$CD,$C5,$23,$CD,$6E,$2E,$CD ; $2E4E
        DB      $80,$26,$CD,$6E,$2E,$CD,$24,$29,$CD,$6E,$2E,$FD,$CB,$00,$AE,$C9 ; $2E5E
        DB      $DD,$CB,$00,$7E,$C8,$18,$19,$FD,$21,$77,$4E,$D9,$06,$08,$11,$0A ; $2E6E
        DB      $00,$D9,$CD,$89,$2E,$D9,$FD,$19,$10,$F7,$C9,$FD,$CB,$00,$7E,$C8 ; $2E7E
        DB      $79,$FD,$96,$01,$84,$BD,$D0,$78,$FD,$96,$02,$82,$BB,$D0,$FD,$CB ; $2E8E
        DB      $00,$F6,$DD,$CB,$00,$EE,$C9 ; $2E9E

;*******************************************************************************
; Decrement a nonzero record counter.
;*******************************************************************************

DECREMENT_RECORD_COUNT:
        LD      A,(HL)
        AND     A
        JP      Z,NATIVE_2EAC
        DEC     (HL)
        RET

NATIVE_2EAC:
        INC     HL
        DB      $CB,$7E,$C8,$CB,$BE,$E5,$CB,$76,$CB,$B6,$C4,$D0,$2E,$E1,$CB,$6E ; $2EAD
        DB      $C8,$7E,$EE,$70,$77,$E5,$DB,$08,$CD,$D0,$2E,$E1,$DB,$08,$A7,$C8 ; $2EBD
        DB      $CB,$DE ; $2ECD

;*******************************************************************************
; Select a descriptor and copy rows using the original stride and alternate registers.
;*******************************************************************************

COPY_PATTERN_ROWS_2ECF:
        RET
        BIT     4,(HL)
        LD      DE,$0005
        JR      Z,NATIVE_2ED8
        ADD     HL,DE

NATIVE_2ED8:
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

NATIVE_2EF3:
        EXX
        EX      AF,AF'
        LD      B,A
        EX      AF,AF'

NATIVE_2EF7:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_2EF7
        LD      (HL),B
        ADD     HL,BC
        EXX
        DJNZ    NATIVE_2EF3
        RET
        DB      $3E,$01,$32,$D8,$4F,$DD,$21,$FC,$4E,$DD,$7E,$00,$47,$E6,$C0,$FE ; $2F03
        DB      $80,$C0,$78,$1F,$1F,$E6,$03,$FF,$5D,$A6,$2F,$47,$FD,$21,$60,$4E ; $2F13
        DB      $DD,$7E,$03,$FD,$96,$05,$1E,$00,$30,$07,$80,$38,$04,$CB,$C3,$ED ; $2F23
        DB      $44,$57,$FE,$16,$30,$02,$CB,$D3,$DD,$7E,$04,$FD,$96,$09,$30,$07 ; $2F33
        DB      $80,$38,$04,$CB,$CB,$ED,$44,$FE,$16,$30,$02,$CB,$DB,$08,$0E,$80 ; $2F43
        DB      $7B,$E6,$0C,$FE,$0C,$20,$02,$CB,$E9,$08,$CB,$38,$BA,$38,$1F,$CB ; $2F53
        DB      $E1,$DD,$7E,$04,$CB,$4B,$28,$06,$80,$80,$C6,$02,$18,$08,$D6,$0A ; $2F63
        DB      $CB,$69,$28,$02,$D6,$08,$57,$DD,$7E,$03,$80,$5F,$18,$1B,$DD,$7E ; $2F73
        DB      $03,$CB,$43,$28,$06,$80,$80,$C6,$06,$18,$08,$D6,$0E,$CB,$69,$28 ; $2F83
        DB      $02,$D6,$08,$5F,$DD,$7E,$04,$80,$57,$21,$0D,$4F,$E5,$CD,$F8,$24 ; $2F93
        DB      $E1,$71,$C9,$02,$04,$06,$08 ; $2FA3

;*******************************************************************************
; Advance pattern state and test the intercept register.
;*******************************************************************************

UPDATE_PATTERN_FLAGS:
        LD      A,(HL)
        AND     $07
        JP      Z,NATIVE_2FB1
        INC     (HL)

NATIVE_2FB1:
        BIT     3,(HL)
        RES     3,(HL)
        JR      NZ,NATIVE_2FCC
        BIT     7,(HL)
        RET     Z
        LD      A,(HL)
        XOR     $81
        LD      (HL),A
        IN      A,($08)
        PUSH    HL
        CALL    NATIVE_2FCC
        POP     HL
        IN      A,($08)
        AND     A
        RET     Z
        SET     6,(HL)
        RET

NATIVE_2FCC:
        BIT     4,(HL)
        JR      Z,NATIVE_2FE5
        LD      DE,$300E
        BIT     5,(HL)
        LD      A,$08
        JR      Z,NATIVE_2FDB
        LD      A,$10

NATIVE_2FDB:
        EXX
        LD      B,A
        EXX
        LD      C,$27
        LD      A,$01
        JP      NATIVE_2FF8

NATIVE_2FE5:
        LD      DE,$3006
        BIT     5,(HL)
        LD      C,$26
        LD      A,$02
        JR      Z,NATIVE_2FF4
        LD      C,$24
        LD      A,$04

NATIVE_2FF4:
        EXX
        LD      B,$02
        EXX

NATIVE_2FF8:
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
        JP      $2EF3
        DB      $A0,$A2,$0A,$08,$0A,$08,$A0,$A2,$20,$20,$80,$80,$20,$20,$80,$20 ; $3006
        DB      $20,$20,$80,$80,$20,$20,$80,$20,$D1,$19,$EB,$E1,$C9,$08,$2B,$A9 ; $3016
        DB      $FF,$37,$00,$55,$08,$84,$2B,$4F,$08,$2B,$B1,$3A,$F3,$4F,$3D,$C8 ; $3026
        DB      $FF,$37,$28,$08,$2B,$B9,$55,$04,$84,$2D,$4F,$3D,$C8,$FF,$08,$2B ; $3036
        DB      $C1,$37,$50,$55,$0C,$84,$2F,$4F,$3D,$08,$2B,$C9,$C8,$FF,$37,$78 ; $3046
        DB      $55,$04,$84,$31,$08,$2B,$D1,$4F,$C9,$CD,$F8,$2B,$19,$79,$86,$08 ; $3056
        DB      $2B,$D9,$27,$77,$23,$78,$8E,$27,$77,$21,$08,$2B,$E1,$DE,$4F,$CB ; $3066
        DB      $FE,$C9,$CD,$F8,$2B,$08,$2B,$E9,$19,$01,$08,$C4,$11,$48,$01,$DD ; $3076
        DB      $08,$2B,$F1,$21,$0D,$02,$F3,$FF,$36,$C9,$21,$08,$2B,$F9,$29,$4F ; $3086
        DB      $3A,$26,$4F,$5F,$16,$00,$02,$2C,$01,$19,$C9,$08,$2C,$03,$3E,$5F ; $3096
        DB      $D3,$01,$CD,$82,$2C,$FE,$08,$2C,$0B,$F0,$3E,$04,$30,$2A,$FF,$77 ; $30A6
        DB      $00,$08,$2C,$13,$47,$0F,$0F,$0F,$E6,$1F,$D6,$0A,$08,$2C,$1B,$FE ; $30B6
        DB      $0D,$38,$E4,$78,$F6,$07,$D3,$08,$2C,$23,$01,$FF,$77,$00,$E6,$03 ; $30C6
        DB      $4F,$47,$08,$2C,$2B,$04,$3E,$08,$17,$10,$FD,$57,$A6,$08,$2C,$33 ; $30D6
        DB      $20,$EF,$7A,$B6,$E6,$F0,$B1,$77,$08,$2C,$3B,$E6,$0F,$FF,$5B,$97 ; $30E6
        DB      $2C,$D9,$FF,$08,$2C,$43,$5B,$A1,$2C,$EB ; $30F6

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
; Bank 1
SOUND_EVENT_00:
        DB      $02
        DW      SOUND_STREAM_31E1
SOUND_EVENT_01:
        DB      $01
        DW      SOUND_STREAM_31F6
SOUND_EVENT_02:
        DB      $03
        DW      SOUND_STREAM_320B
SOUND_EVENT_03:
        DB      $02
        DW      SOUND_STREAM_3235
SOUND_EVENT_04:
        DB      $02
        DW      SOUND_STREAM_32AF
SOUND_EVENT_05:
        DB      $02
        DW      SOUND_STREAM_3298
SOUND_EVENT_06:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_07:
        DB      $02
        DW      SOUND_STREAM_3194
; Bank 2
SOUND_EVENT_08:
        DB      $02
        DW      SOUND_STREAM_31A5
SOUND_EVENT_09:
        DB      $02
        DW      SOUND_STREAM_3220
SOUND_EVENT_10:
        DB      $02
        DW      SOUND_STREAM_32AF
SOUND_EVENT_11:
        DB      $02
        DW      SOUND_STREAM_32C9
SOUND_EVENT_12:
        DB      $02
        DW      SOUND_STREAM_32AF
SOUND_EVENT_13:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_14:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_15:
        DB      $02
        DW      SOUND_STREAM_3194
; Bank 3
SOUND_EVENT_16:
        DB      $02
        DW      SOUND_STREAM_31B7
SOUND_EVENT_17:
        DB      $03
        DW      SOUND_STREAM_327E
SOUND_EVENT_18:
        DB      $02
        DW      SOUND_STREAM_326B
SOUND_EVENT_19:
        DB      $02
        DW      SOUND_STREAM_32AF
SOUND_EVENT_20:
        DB      $02
        DW      SOUND_STREAM_324E
SOUND_EVENT_21:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_22:
        DB      $02
        DW      SOUND_STREAM_3194
SOUND_EVENT_23:
        DB      $02
        DW      SOUND_STREAM_3194

SOUND_STREAM_3194:
        DB      SND_PORT_10,$20
        DB      SND_PORT_11,$37
        DB      SND_PORT_12,$4F
        DB      SND_PORT_13,$2C
        DB      SND_PORT_14,$00
        DB      SND_PORT_15,$0F
        DB      SND_PORT_16,$FF
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_31A5:
        DB      $0C,$00,$30,$01,$37,$02,$4F,$03,$2C,$04,$81,$05,$0E,$06,$FC,$0B ; $31A5
        DB      $68,$0C ; $31B5

SOUND_STREAM_31B7:
        DB      $0C,$00,$30,$06,$FE,$05,$0F,$04,$81,$03,$3E,$02,$A8,$01,$6A,$0B ; $31B7
        DB      $42,$03,$37,$02,$85,$01,$5E,$0B,$16,$03,$34,$02,$7E,$01,$54,$0B ; $31C7
        DB      $34,$03,$3E,$02,$A8,$01,$6A,$0B,$34,$0C ; $31D7

SOUND_STREAM_31E1:
        DB      SND_PORT_10,$80
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$40
        DB      SND_PORT_13,$30
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_MODULATOR_1,$90,$02,$40,$C0,$00,$10
        DB      SND_YIELD,$01

SOUND_STREAM_31F6:
        DB      SND_PORT_10,$40
        DB      SND_PORT_11,$40
        DB      SND_PORT_12,$50
        DB      SND_PORT_13,$60
        DB      SND_PORT_15,$04
        DB      SND_PORT_16,$44
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$60
        DB      SND_YIELD,$10
        DB      SND_JUMP
        DW      SOUND_STREAM_31F6

SOUND_STREAM_320B:
        DB      SND_PORT_10,$14
        DB      SND_PORT_11,$14
        DB      SND_PORT_12,$1E
        DB      SND_PORT_13,$28
        DB      SND_PORT_15,$0A
        DB      SND_PORT_16,$AA
        DB      SND_MODULATOR_1,$9C,$01,$20,$60,$01,$10
        DB      SND_YIELD,$01

SOUND_STREAM_3220:
        DB      SND_PORT_10,$1E
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$28
        DB      SND_PORT_13,$30
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$20
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_3235:
        DB      SND_PORT_10,$50
        DB      SND_PORT_11,$30
        DB      SND_PORT_12,$38
        DB      SND_PORT_13,$40
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$54
        DB      SND_YIELD,$10
        DB      SND_PORT_10,$50
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_324E:
        DB      SND_PORT_10,$20
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$28
        DB      SND_PORT_13,$30
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$10
        DB      SND_PORT_15,$00
        DB      SND_PORT_16,$00
        DB      SND_YIELD,$04
        DB      SND_PORT_15,$07
        DB      SND_PORT_16,$77
        DB      SND_YIELD,$10
        DB      SND_END

SOUND_STREAM_326B:
        DB      SND_PORT_10,$50
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$30
        DB      SND_PORT_13,$40
        DB      SND_PORT_15,$37
        DB      SND_PORT_16,$77
        DB      SND_PORT_17,$07
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$20
        DB      SND_END

SOUND_STREAM_327E:
        DB      SND_PORT_10,$40
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$25
        DB      SND_PORT_13,$2A
        DB      SND_PORT_15,$18
        DB      SND_PORT_16,$88
        DB      SND_PORT_17,$44
        DB      SND_MODULATOR_1,$81,$01,$04,$44,$01,$17
        DB      SND_AUX_COUNTDOWN,$08
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_3298:
        DB      SND_PORT_10,$20
        DB      SND_PORT_11,$5E
        DB      SND_PORT_12,$4A
        DB      SND_PORT_13,$3E
        DB      SND_PORT_14,$81
        DB      SND_PORT_15,$06
        DB      SND_PORT_16,$66
        DB      SND_MODULATOR_1,$84,$0F,$81,$8D,$01,$14
        DB      SND_YIELD,$02

SOUND_STREAM_32AF:
        DB      SND_PORT_10,$40
        DB      SND_PORT_11,$20
        DB      SND_PORT_12,$27
        DB      SND_PORT_13,$35
        DB      SND_PORT_15,$18
        DB      SND_PORT_16,$88
        DB      SND_PORT_17,$20
        DB      SND_MODULATOR_1,$81,$01,$20,$40,$01,$10
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$1E
        DB      SND_END

SOUND_STREAM_32C9:
        DB      SND_PORT_10,$03
        DB      SND_PORT_11,$70
        DB      SND_PORT_12,$40
        DB      SND_PORT_13,$90
        DB      SND_PORT_15,$3E
        DB      SND_PORT_16,$EE
        DB      SND_PORT_17,$08
        DB      SND_MODULATOR_1,$83,$14,$08,$48,$10,$17
        DB      SND_AUX_COUNTDOWN,$10
        DB      SND_YIELD,$40
        DB      SND_END
        DB      $24,$E1,$08,$2D,$A8,$CB,$EE,$CB,$FE,$E1,$C9,$E1,$CB,$08,$2D,$B0 ; $32E3
        DB      $F6,$C9,$00,$FE,$02,$FE,$02,$00,$08,$2D,$B8,$02,$02,$00,$02,$FE ; $32F3
        DB      $02,$FE,$00,$08,$2D,$C0,$FE,$FE,$CB,$7E,$C8,$CB,$BE,$E5,$08,$2D ; $3303
        DB      $C8,$CB,$76,$CB,$B6,$C4,$EA,$2D,$E1,$08,$2D,$D0,$CB,$6E,$C8,$7E ; $3313
        DB      $EE,$70,$77,$E5,$08,$2D,$D8,$DB,$08,$CD,$EA,$2D,$E1,$DB,$08,$08 ; $3323
        DB      $2D,$E0,$A7,$C8,$E5,$DD,$E1,$DD,$CB,$FD,$08,$2D,$E8,$EE,$C9,$CB ; $3333
        DB      $66,$11,$03,$00,$28,$08,$2D,$F0,$01,$19,$23,$7E,$D3,$0C,$23,$5E ; $3343
        DB      $06,$2D,$F8,$23,$56,$EB,$36,$80,$C9,$08,$2D,$FE,$FD,$21,$77,$4E ; $3353
        DB      $06,$08,$C5,$CD,$08,$2E,$06,$11,$2E,$C1,$11,$0A,$00,$FD,$19,$08 ; $3363
        DB      $2E,$0E,$10,$F4,$C9,$FD,$46,$00,$CB,$78,$08,$2E,$16,$C8,$FD,$CB ; $3373
        DB      $03,$7E,$C0,$CB,$70,$08,$2E,$1E,$20,$28,$CB,$68,$C8,$FD,$7E,$01 ; $3383
        DB      $08,$2E,$26,$FE,$98,$38,$27,$21,$12,$4F,$CB,$08,$2E,$2E,$6E,$20 ; $3393
        DB      $17,$FD,$7E,$02,$D6,$2F,$08,$2E,$36,$FE,$02,$30,$0E,$CB,$EE,$21 ; $33A3
        DB      $41,$08,$2E,$3E,$4F,$CB,$DE,$21,$D3,$2C,$F3,$CD,$08,$2E,$46,$D9 ; $33B3
        DB      $2E,$FD,$36,$00,$00,$FD,$CB,$08,$2E,$4E,$03,$FE,$C9,$CD,$FD,$21 ; $33C3
        DB      $CD,$6E,$08,$2E,$56,$2E,$CD,$C5,$23,$CD,$6E,$2E,$CD,$08,$2E,$5E ; $33D3
        DB      $80,$26,$CD,$6E,$2E,$CD,$24,$29,$08,$2E,$66,$CD,$6E,$2E,$FD,$CB ; $33E3
        DB      $00,$AE,$C9,$08,$2E,$6E,$DD,$CB,$00,$7E,$C8,$18,$19,$C3,$DA,$34 ; $33F3
        DB      $C3,$09,$34,$C3,$37,$35 ; $3403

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

SOUND_SELECT_342F:
        SRL     A
        JR      C,SOUND_SELECT_3439
        INC     DE
        INC     DE
        INC     DE
        JR      NZ,SOUND_SELECT_342F
        RET

SOUND_SELECT_3439:
        LD      HL,RAM_SOUND_PRIORITY
        PUSH    HL
        LD      A,(HL)
        DEC     A
        JR      NZ,SOUND_SELECT_3447
        LD      HL,(RAM_SOUND_STREAM)
        LD      (RAM_SOUND_SAVED_STREAM),HL

SOUND_SELECT_3447:
        LD      A,(DE)
        INC     HL
        POP     HL
        CP      (HL)
        RET     C
        JR      NZ,SOUND_SELECT_3454
        LD      A,(RAM_SOUND_AUX_COUNTDOWN)
        AND     A
        RET     NZ
        LD      A,(HL)

SOUND_SELECT_3454:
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
        LD      HL,(RAM_SOUND_SAVED_STREAM)
        LD      A,H
        OR      L
        JR      Z,SOUND_RESET
        CALL    SOUND_DISABLE_MODULATORS
        LD      (RAM_SOUND_STREAM),HL
        LD      A,$01
        LD      (RAM_SOUND_PRIORITY),A
        RET

SOUND_RESET:
        CALL    SOUND_DISABLE_MODULATORS
        LD      (RAM_SOUND_COUNTDOWN),A
        LD      (RAM_SOUND_PRIORITY),A
        LD      H,A
        LD      L,A
        LD      (RAM_SOUND_SAVED_STREAM),HL
        LD      BC,$0818

SOUND_34EB:
        OUT     (C),A
        DJNZ    SOUND_34EB
        RET

SOUND_SETUP_MODULATOR_1:
        LD      HL,RAM_SOUND_MODULATOR_1
        JR      SOUND_34F8

SOUND_SETUP_MODULATOR_2:
        LD      HL,RAM_SOUND_MODULATOR_2

SOUND_34F8:
        CALL    SOUND_COPY_BYTE
        BIT     2,A
        JR      Z,SOUND_3504
        LD      A,$FF
        LD      (RAM_SOUND_COUNTDOWN),A

SOUND_3504:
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
        DW      SOUND_SETUP_MODULATOR_1 ; command $08
        DW      SOUND_SETUP_MODULATOR_2 ; command $09
        DW      SOUND_SET_AUX_COUNTDOWN ; command $0A
        DW      SOUND_YIELD ; command $0B
        DW      SOUND_END_STREAM ; command $0C
        DW      SOUND_JUMP_STREAM ; command $0D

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
        JR      NC,SOUND_3572
        LD      (HL),$01

SOUND_3572:
        LD      A,(HL)
        BIT     0,C
        JR      Z,SOUND_3579
        NEG

SOUND_3579:
        INC     HL
        BIT     4,C
        JR      NZ,SOUND_35A9
        ADD     A,(HL)
        LD      (HL),A
        LD      B,E
        CP      E
        JR      C,SOUND_358E
        LD      B,D
        CP      D
        JR      NC,SOUND_358E

SOUND_3588:
        INC     HL
        LD      C,(HL)
        OUT     (C),A
        POP     DE
        RET

SOUND_358E:
        BIT     1,C
        JR      Z,SOUND_3599
        LD      A,C
        XOR     $01
        EX      (SP),HL
        LD      (HL),A
        EX      (SP),HL
        LD      C,A

SOUND_3599:
        BIT     0,C
        LD      (HL),D
        JR      NZ,SOUND_359F
        LD      (HL),E

SOUND_359F:
        LD      A,B
        BIT     3,C
        JR      Z,SOUND_35A7
        DEC     HL
        INC     (HL)
        INC     HL

SOUND_35A7:
        JR      SOUND_3588

SOUND_35A9:
        LD      A,D
        SUB     E
        LD      B,A
        LD      A,R

SOUND_35AE:
        SUB     B
        JP      NC,SOUND_35AE
        ADD     A,B
        ADD     A,E
        JR      SOUND_3588

SOUND_HOLD_COUNTDOWN:
        LD      A,$02
        LD      (RAM_SOUND_COUNTDOWN),A
        RET

SOUND_DEC_AUX:
        DEC     (HL)
        RET
        DB      $7E,$C8,$08,$2F,$BA,$7E,$EE,$81,$77,$DB,$08,$E5,$CD,$08,$2F,$C2 ; $35BE
        DB      $CC,$2F,$E1,$DB,$08,$A7,$C8,$CB,$08,$2F,$CA,$F6,$C9,$CB,$66,$28 ; $35CE
        DB      $15,$11,$0E,$08,$2F,$D2,$30,$CB,$6E,$3E,$08,$28,$02,$3E,$08,$2F ; $35DE
        DB      $DA,$10,$D9,$47,$D9,$0E,$27,$3E,$01,$08,$2F,$E2,$C3,$F8,$2F,$11 ; $35EE
        DB      $06,$30,$CB,$6E,$08,$2F,$EA,$0E,$26,$3E,$02,$28,$04,$0E,$24,$08 ; $35FE
        DB      $2F,$F2,$3E,$04,$D9,$06,$02,$D9,$08,$23,$08,$2F,$FA,$7E,$D3,$0C ; $360E
        DB      $23,$7E,$23,$66,$6F,$08,$30,$02,$D9,$C3,$F3,$2E,$A0,$A2,$0A,$08 ; $361E
        DB      $08,$30,$0A,$0A,$08,$A0,$A2,$20,$20,$80,$80,$08,$30,$12,$20,$20 ; $362E
        DB      $80,$20,$20,$20,$80,$80,$04,$30,$1A,$20,$20,$80,$20,$00,$45,$4E ; $363E
        DB      $20,$45,$52,$52,$4F,$52,$20,$2D,$20,$45,$4E,$44,$20,$4F,$46,$20 ; $364E
        DB      $44,$49,$52,$45,$43,$54,$4F,$52,$59,$00 ; $365E

; ROM fill bytes ($3668–$36FF).
ROM_FILL_3668:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF

; Original pattern address table.
PATTERN_POINTER_TABLE:
        DW      PATTERN_3778
        DW      PATTERN_3788
        DW      PATTERN_3798
        DW      PATTERN_37A6
        DW      PATTERN_37B6
        DW      PATTERN_37C6
        DW      PATTERN_37D6
        DW      PATTERN_37E4
        DW      PATTERN_37F4
        DW      PATTERN_3814
        DW      PATTERN_3834
        DW      PATTERN_3854
        DW      PATTERN_3874
        DW      PATTERN_3886
        DW      PATTERN_3894
        DW      PATTERN_389A
        DW      PATTERN_389E
        DW      PATTERN_38A4
        DW      PATTERN_38B6
        DW      PATTERN_38DC
        DW      PATTERN_391E
        DW      PATTERN_3930
        DW      PATTERN_3940
        DW      PATTERN_3952
        DW      PATTERN_3964
        DW      PATTERN_3964
        DW      PATTERN_3972
        DW      PATTERN_3972
        DW      PATTERN_3980
        DW      PATTERN_3986
        DW      PATTERN_398C
        DW      PATTERN_3980
        DW      PATTERN_3996
        DW      PATTERN_3996
        DW      PATTERN_39A2
        DW      PATTERN_39A2
        DW      PATTERN_39AE
        DW      PATTERN_39BA
        DW      PATTERN_39AE
        DW      PATTERN_39BA
        DW      PATTERN_39C6
        DW      PATTERN_39C6
        DW      PATTERN_39CA
        DW      PATTERN_39CA
        DW      PATTERN_39CE
        DW      PATTERN_39CE
        DW      PATTERN_39D4
        DW      PATTERN_39D4
        DW      PATTERN_39DA
        DW      PATTERN_39DA
        DW      PATTERN_39E8
        DW      PATTERN_39E8
        DW      PATTERN_39F6
        DW      PATTERN_39F6
        DW      PATTERN_3A08
        DW      PATTERN_3A08
        DW      PATTERN_3A1A
        DW      PATTERN_3A20
        DW      PATTERN_3A2E
        DW      PATTERN_3A1A

;*******************************************************************************
; PATTERN_3778
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3778:
        DB      $02,$07 ; Width, height
        DB      $03,$00                                  ; . . . 3 . . . .
        DB      $03,$00                                  ; . . . 3 . . . .
        DB      $0F,$C0                                  ; . . 3 3 3 . . .
        DB      $0E,$C0                                  ; . . 3 2 3 . . .
        DB      $3E,$F0                                  ; . 3 3 2 3 3 . .
        DB      $38,$B0                                  ; . 3 2 . 2 3 . .
        DB      $30,$30                                  ; . 3 . . . 3 . .

;*******************************************************************************
; PATTERN_3788
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3788:
        DB      $02,$07 ; Width, height
        DB      $00,$3C                                  ; . . . . . 3 3 .
        DB      $03,$FC                                  ; . . . 3 3 3 3 .
        DB      $3F,$B0                                  ; . 3 3 3 2 3 . .
        DB      $FA,$F0                                  ; 3 3 2 2 3 3 . .
        DB      $EA,$C0                                  ; 3 2 2 2 3 . . .
        DB      $0B,$C0                                  ; . . 2 3 3 . . .
        DB      $0F,$00                                  ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_3798
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3798:
        DB      $02,$06 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $FC,$00                                  ; 3 3 3 . . . . .
        DB      $2F,$C0                                  ; . 2 3 3 3 . . .
        DB      $0A,$FC                                  ; . . 2 2 3 3 3 .
        DB      $2F,$C0                                  ; . 2 3 3 3 . . .
        DB      $FC,$00                                  ; 3 3 3 . . . . .

;*******************************************************************************
; PATTERN_37A6
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_37A6:
        DB      $02,$07 ; Width, height
        DB      $0F,$00                                  ; . . 3 3 . . . .
        DB      $0B,$C0                                  ; . . 2 3 3 . . .
        DB      $EA,$C0                                  ; 3 2 2 2 3 . . .
        DB      $FA,$F0                                  ; 3 3 2 2 3 3 . .
        DB      $3F,$B0                                  ; . 3 3 3 2 3 . .
        DB      $03,$FC                                  ; . . . 3 3 3 3 .
        DB      $00,$3C                                  ; . . . . . 3 3 .

;*******************************************************************************
; PATTERN_37B6
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_37B6:
        DB      $02,$07 ; Width, height
        DB      $30,$30                                  ; . 3 . . . 3 . .
        DB      $38,$B0                                  ; . 3 2 . 2 3 . .
        DB      $3E,$F0                                  ; . 3 3 2 3 3 . .
        DB      $0E,$C0                                  ; . . 3 2 3 . . .
        DB      $0F,$C0                                  ; . . 3 3 3 . . .
        DB      $03,$00                                  ; . . . 3 . . . .
        DB      $03,$00                                  ; . . . 3 . . . .

;*******************************************************************************
; PATTERN_37C6
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_37C6:
        DB      $02,$07 ; Width, height
        DB      $00,$F0                                  ; . . . . 3 3 . .
        DB      $03,$E0                                  ; . . . 3 3 2 . .
        DB      $03,$AB                                  ; . . . 3 2 2 2 3
        DB      $0F,$AF                                  ; . . 3 3 2 2 3 3
        DB      $0E,$FC                                  ; . . 3 2 3 3 3 .
        DB      $3F,$C0                                  ; . 3 3 3 3 . . .
        DB      $3C,$00                                  ; . 3 3 . . . . .

;*******************************************************************************
; PATTERN_37D6
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_37D6:
        DB      $02,$06 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $00,$FC                                  ; . . . . 3 3 3 .
        DB      $0F,$E0                                  ; . . 3 3 3 2 . .
        DB      $FE,$80                                  ; 3 3 3 2 2 . . .
        DB      $0F,$E0                                  ; . . 3 3 3 2 . .
        DB      $00,$FC                                  ; . . . . 3 3 3 .

;*******************************************************************************
; PATTERN_37E4
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_37E4:
        DB      $02,$07 ; Width, height
        DB      $F0,$00                                  ; 3 3 . . . . . .
        DB      $FF,$00                                  ; 3 3 3 3 . . . .
        DB      $3B,$F0                                  ; . 3 2 3 3 3 . .
        DB      $3E,$BC                                  ; . 3 3 2 2 3 3 .
        DB      $0E,$AC                                  ; . . 3 2 2 2 3 .
        DB      $0F,$80                                  ; . . 3 3 2 . . .
        DB      $03,$C0                                  ; . . . 3 3 . . .

;*******************************************************************************
; PATTERN_37F4
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_37F4:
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
; PATTERN_3814
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3814:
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
; PATTERN_3834
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3834:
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
; PATTERN_3854
; 3 bytes/row = 12 pixels wide, 10 rows
;*******************************************************************************
PATTERN_3854:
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
; PATTERN_3874
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3874:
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
; PATTERN_3886
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3886:
        DB      $02,$06 ; Width, height
        DB      $0A,$00                                  ; . . 2 2 . . . .
        DB      $25,$80                                  ; . 2 1 1 2 . . .
        DB      $80,$60                                  ; 2 . . . 1 2 . .
        DB      $91,$20                                  ; 2 1 . 1 . 2 . .
        DB      $24,$80                                  ; . 2 1 . 2 . . .
        DB      $0A,$00                                  ; . . 2 2 . . . .

;*******************************************************************************
; PATTERN_3894
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3894:
        DB      $01,$04 ; Width, height
        DB      $28                                      ; . 2 2 .
        DB      $92                                      ; 2 1 . 2
        DB      $86                                      ; 2 . 1 2
        DB      $28                                      ; . 2 2 .

;*******************************************************************************
; PATTERN_389A
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_389A:
        DB      $01,$02 ; Width, height
        DB      $90                                      ; 2 1 . .
        DB      $60                                      ; 1 2 . .

;*******************************************************************************
; PATTERN_389E
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_389E:
        DB      $01,$04 ; Width, height
        DB      $14                                      ; . 1 1 .
        DB      $5A                                      ; 1 1 2 2
        DB      $59                                      ; 1 1 2 1
        DB      $14                                      ; . 1 1 .

;*******************************************************************************
; PATTERN_38A4
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_38A4:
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
; PATTERN_38B6
; 3 bytes/row = 12 pixels wide, 12 rows
;*******************************************************************************
PATTERN_38B6:
        DB      $03,$0C ; Width, height
        DB      $00,$14,$00                              ; . . . . . 1 1 . . . . .
        DB      $00,$55,$00                              ; . . . . 1 1 1 1 . . . .
        DB      $01,$59,$40                              ; . . . 1 1 1 2 1 1 . . .
        DB      $05,$56,$50                              ; . . 1 1 1 1 1 2 1 1 . .
        DB      $15,$55,$94                              ; . 1 1 1 1 1 1 1 2 1 1 .
        DB      $5F,$F5,$95                              ; 1 1 3 3 3 3 1 1 2 1 1 1
        DB      $57,$FD,$55                              ; 1 1 1 3 3 3 3 1 1 1 1 1
        DB      $15,$FD,$54                              ; . 1 1 1 3 3 3 1 1 1 1 .
        DB      $05,$5D,$50                              ; . . 1 1 1 1 3 1 1 1 . .
        DB      $01,$0D,$40                              ; . . . 1 . . 3 1 1 . . .
        DB      $00,$55,$00                              ; . . . . 1 1 1 1 . . . .
        DB      $00,$14,$00                              ; . . . . . 1 1 . . . . .

;*******************************************************************************
; PATTERN_38DC
; 4 bytes/row = 16 pixels wide, 16 rows
;*******************************************************************************
PATTERN_38DC:
        DB      $04,$10 ; Width, height
        DB      $00,$0F,$F0,$00                          ; . . . . . . 3 3 3 3 . . . . . .
        DB      $00,$3F,$FC,$00                          ; . . . . . 3 3 3 3 3 3 . . . . .
        DB      $00,$FF,$EF,$00                          ; . . . . 3 3 3 3 3 2 3 3 . . . .
        DB      $03,$F7,$FB,$C0                          ; . . . 3 3 3 1 3 3 3 2 3 3 . . .
        DB      $0F,$F5,$FA,$F0                          ; . . 3 3 3 3 1 1 3 3 2 2 3 3 . .
        DB      $3F,$57,$FB,$FC                          ; . 3 3 3 1 1 1 3 3 3 2 3 3 3 3 .
        DB      $FF,$F7,$EA,$FF                          ; 3 3 3 3 3 3 1 3 3 2 2 2 3 3 3 3
        DB      $EF,$FF,$FF,$FF                          ; 3 2 3 3 3 3 3 3 3 3 3 3 3 3 3 3
        DB      $EA,$BF,$FF,$FF                          ; 3 2 2 2 2 3 3 3 3 3 3 3 3 3 3 3
        DB      $FE,$AF,$D5,$7F                          ; 3 3 3 2 2 2 3 3 3 1 1 1 1 3 3 3
        DB      $3F,$EF,$57,$FC                          ; . 3 3 3 3 2 3 3 1 1 1 3 3 3 3 .
        DB      $0F,$AD,$57,$F0                          ; . . 3 3 2 2 3 1 1 1 1 3 3 3 . .
        DB      $03,$EF,$5F,$C0                          ; . . . 3 3 2 3 3 1 1 3 3 3 . . .
        DB      $00,$FF,$FF,$00                          ; . . . . 3 3 3 3 3 3 3 3 . . . .
        DB      $00,$3F,$FC,$00                          ; . . . . . 3 3 3 3 3 3 . . . . .
        DB      $00,$0F,$F0,$00                          ; . . . . . . 3 3 3 3 . . . . . .

;*******************************************************************************
; PATTERN_391E
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_391E:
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
; PATTERN_3930
; 2 bytes/row = 8 pixels wide, 7 rows
;*******************************************************************************
PATTERN_3930:
        DB      $02,$07 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $2F,$F8                                  ; . 2 3 3 3 3 2 .
        DB      $2F,$F8                                  ; . 2 3 3 3 3 2 .
        DB      $2A,$A8                                  ; . 2 2 2 2 2 2 .
        DB      $02,$80                                  ; . . . 2 2 . . .
        DB      $00,$00                                  ; . . . . . . . .

;*******************************************************************************
; PATTERN_3940
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3940:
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
; PATTERN_3952
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3952:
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
; PATTERN_3964
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3964:
        DB      $03,$04 ; Width, height
        DB      $00,$15,$03                              ; . . . . . 1 1 1 . . . 3
        DB      $D7,$D7,$20                              ; 3 1 1 3 3 1 1 3 . 2 . .
        DB      $D7,$D7,$0C                              ; 3 1 1 3 3 1 1 3 . . 3 .
        DB      $00,$15,$01                              ; . . . . . 1 1 1 . . . 1

;*******************************************************************************
; PATTERN_3972
; 3 bytes/row = 12 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3972:
        DB      $03,$04 ; Width, height
        DB      $00,$15,$02                              ; . . . . . 1 1 1 . . . 2
        DB      $D7,$D7,$30                              ; 3 1 1 3 3 1 1 3 . 3 . .
        DB      $D7,$D7,$08                              ; 3 1 1 3 3 1 1 3 . . 2 .
        DB      $00,$15,$03                              ; . . . . . 1 1 1 . . . 3

;*******************************************************************************
; PATTERN_3980
; 2 bytes/row = 8 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3980:
        DB      $02,$02 ; Width, height
        DB      $00,$00                                  ; . . . . . . . .
        DB      $66,$66                                  ; 1 2 1 2 1 2 1 2

;*******************************************************************************
; PATTERN_3986
; 2 bytes/row = 8 pixels wide, 2 rows
;*******************************************************************************
PATTERN_3986:
        DB      $02,$02 ; Width, height
        DB      $BB,$BA                                  ; 2 3 2 3 2 3 2 2
        DB      $BB,$BA                                  ; 2 3 2 3 2 3 2 2

;*******************************************************************************
; PATTERN_398C
; 2 bytes/row = 8 pixels wide, 4 rows
;*******************************************************************************
PATTERN_398C:
        DB      $02,$04 ; Width, height
        DB      $77,$77                                  ; 1 3 1 3 1 3 1 3
        DB      $40,$01                                  ; 1 . . . . . . 1
        DB      $40,$01                                  ; 1 . . . . . . 1
        DB      $77,$77                                  ; 1 3 1 3 1 3 1 3

;*******************************************************************************
; PATTERN_3996
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_3996:
        DB      $02,$05 ; Width, height
        DB      $1D,$00                                  ; . 1 3 1 . . . .
        DB      $66,$40                                  ; 1 2 1 2 1 . . .
        DB      $DD,$C0                                  ; 3 1 3 1 3 . . .
        DB      $66,$40                                  ; 1 2 1 2 1 . . .
        DB      $1D,$00                                  ; . 1 3 1 . . . .

;*******************************************************************************
; PATTERN_39A2
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_39A2:
        DB      $02,$05 ; Width, height
        DB      $2E,$00                                  ; . 2 3 2 . . . .
        DB      $99,$80                                  ; 2 1 2 1 2 . . .
        DB      $EE,$C0                                  ; 3 2 3 2 3 . . .
        DB      $99,$80                                  ; 2 1 2 1 2 . . .
        DB      $2E,$00                                  ; . 2 3 2 . . . .

;*******************************************************************************
; PATTERN_39AE
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_39AE:
        DB      $02,$05 ; Width, height
        DB      $04,$00                                  ; . . 1 . . . . .
        DB      $1D,$00                                  ; . 1 3 1 . . . .
        DB      $7D,$00                                  ; 1 3 3 1 . . . .
        DB      $1D,$00                                  ; . 1 3 1 . . . .
        DB      $04,$00                                  ; . . 1 . . . . .

;*******************************************************************************
; PATTERN_39BA
; 2 bytes/row = 8 pixels wide, 5 rows
;*******************************************************************************
PATTERN_39BA:
        DB      $02,$05 ; Width, height
        DB      $80,$80                                  ; 2 . . . 2 . . .
        DB      $22,$00                                  ; . 2 . 2 . . . .
        DB      $08,$00                                  ; . . 2 . . . . .
        DB      $22,$00                                  ; . 2 . 2 . . . .
        DB      $80,$80                                  ; 2 . . . 2 . . .

;*******************************************************************************
; PATTERN_39C6
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_39C6:
        DB      $01,$02 ; Width, height
        DB      $D0                                      ; 3 1 . .
        DB      $70                                      ; 1 3 . .

;*******************************************************************************
; PATTERN_39CA
; 1 bytes/row = 4 pixels wide, 2 rows
;*******************************************************************************
PATTERN_39CA:
        DB      $01,$02 ; Width, height
        DB      $70                                      ; 1 3 . .
        DB      $D0                                      ; 3 1 . .

;*******************************************************************************
; PATTERN_39CE
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_39CE:
        DB      $01,$04 ; Width, height
        DB      $14                                      ; . 1 1 .
        DB      $BE                                      ; 2 3 3 2
        DB      $BE                                      ; 2 3 3 2
        DB      $14                                      ; . 1 1 .

;*******************************************************************************
; PATTERN_39D4
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_39D4:
        DB      $01,$04 ; Width, height
        DB      $28                                      ; . 2 2 .
        DB      $7D                                      ; 1 3 3 1
        DB      $7D                                      ; 1 3 3 1
        DB      $28                                      ; . 2 2 .

;*******************************************************************************
; PATTERN_39DA
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_39DA:
        DB      $02,$06 ; Width, height
        DB      $0F,$00                                  ; . . 3 3 . . . .
        DB      $35,$C0                                  ; . 3 1 1 3 . . .
        DB      $EF,$B0                                  ; 3 2 3 3 2 3 . .
        DB      $EF,$B0                                  ; 3 2 3 3 2 3 . .
        DB      $35,$C0                                  ; . 3 1 1 3 . . .
        DB      $0F,$00                                  ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_39E8
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_39E8:
        DB      $02,$06 ; Width, height
        DB      $0F,$00                                  ; . . 3 3 . . . .
        DB      $3A,$C0                                  ; . 3 2 2 3 . . .
        DB      $DF,$70                                  ; 3 1 3 3 1 3 . .
        DB      $DF,$70                                  ; 3 1 3 3 1 3 . .
        DB      $3A,$C0                                  ; . 3 2 2 3 . . .
        DB      $0F,$00                                  ; . . 3 3 . . . .

;*******************************************************************************
; PATTERN_39F6
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_39F6:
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
; PATTERN_3A08
; 2 bytes/row = 8 pixels wide, 8 rows
;*******************************************************************************
PATTERN_3A08:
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
; PATTERN_3A1A
; 1 bytes/row = 4 pixels wide, 4 rows
;*******************************************************************************
PATTERN_3A1A:
        DB      $01,$04 ; Width, height
        DB      $3C                                      ; . 3 3 .
        DB      $EB                                      ; 3 2 2 3
        DB      $EB                                      ; 3 2 2 3
        DB      $3C                                      ; . 3 3 .

;*******************************************************************************
; PATTERN_3A20
; 2 bytes/row = 8 pixels wide, 6 rows
;*******************************************************************************
PATTERN_3A20:
        DB      $02,$06 ; Width, height
        DB      $2A,$80                                  ; . 2 2 2 2 . . .
        DB      $4F,$10                                  ; 1 . 3 3 . 1 . .
        DB      $70,$D0                                  ; 1 3 . . 3 1 . .
        DB      $70,$D0                                  ; 1 3 . . 3 1 . .
        DB      $4F,$10                                  ; 1 . 3 3 . 1 . .
        DB      $2A,$80                                  ; . 2 2 2 2 . . .

; Pattern: 2 bytes per row, 8 rows.
PATTERN_3A2E:
        DB      $02,$08
        DB      $15,$54
        DB      $8F,$F2
        DB      $B2,$8E
        DB      $B4,$1E
        DB      $B4,$1E
        DB      $B2,$8E
        DB      $8F,$F2
        DB      $15,$54

;*******************************************************************************
; Diagnostic text with track and sector fields.
;*******************************************************************************

DISK_DIAGNOSTIC_TEXT:
        DB      " - TRACK=",$FF,$FF
        DB      " SECTOR=",$FF,$FF,$0D,$0A,$07,$00

; ROM fill bytes ($3A59–$3A7E).
ROM_FILL_3A59:
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        DB      $FF,$FF,$FF,$FF,$FF,$FF
        DB      $7C,$FE,$55,$38,$04,$CB,$88,$18,$0A,$7C,$DD,$BE,$09,$28,$01,$0C ; $3A7F
        DB      $22,$68,$4E,$DD,$CB,$00,$76,$DD,$CB,$00,$B6,$20,$02,$0D,$F8,$78 ; $3A8F
        DB      $A7,$28,$07,$FF,$5D,$0E,$2B,$DD,$77,$0A,$DD,$5E,$05,$DD,$56,$09 ; $3A9F
        DB      $DD,$7E,$0A,$01,$0C,$00,$21,$00,$37,$DD,$CB,$00,$66,$CA,$CF,$24 ; $3AAF
        DB      $D5,$FF,$5B,$FF,$2A,$E1,$19,$EB,$21,$10,$37,$C3,$CF,$24,$DD,$7E ; $3ABF
        DB      $05,$FE,$10,$30,$09,$DD,$7E,$01,$E6,$F8,$DD,$77,$01,$C9,$DD,$CB ; $3ACF
        DB      $00,$AE,$21,$13,$4F,$CB,$CE,$C9,$DD,$CB,$0C,$9E,$DD,$CB,$00,$6E ; $3ADF
        DB      $C0,$DD,$CB,$00,$E6,$DD,$36,$0A,$08,$21,$40,$4F,$CB,$D6,$E1,$C9 ; $3AEF
        DB      $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FF,$FF,$01,$01,$03,$03 ; $3AFF
        DB      $00,$04,$00,$06,$07,$05,$00,$02,$01,$03,$FD,$21,$60,$4E,$79,$FD ; $3B0F
        DB      $96,$05,$84,$BD,$D0,$78,$FD,$96,$09,$82,$BB,$D0,$FD,$CB,$0C,$DE ; $3B1F
        DB      $C9,$21,$13,$4F,$7E,$A7,$C8,$1F,$38,$3F,$1F,$11,$40,$4F,$38,$2B ; $3B2F
        DB      $1F,$38,$3F,$CB,$D6,$EB,$CB,$C6,$3E,$04,$32,$FF,$4F,$3E,$20,$D3 ; $3B3F
        DB      $0C,$21,$68,$01,$11,$00,$31,$0E,$13,$06,$04,$1A,$13,$77,$23,$10 ; $3B4F
        DB      $FA,$D5,$11,$24,$00,$19,$D1,$0D,$20,$EF,$C9,$36,$00,$EB,$CB,$CE ; $3B5F
        DB      $21,$DE,$4F,$CB,$F6,$3E,$26,$18,$D1,$CB,$86,$CB,$D6,$11,$63,$7D ; $3B6F
        DB      $18,$07,$CB,$96,$CB,$C6,$11,$7D,$63,$0E,$02,$28,$02,$0E,$06,$ED ; $3B7F
        DB      $51,$0C,$ED,$59,$C9,$E5,$CB,$3B,$CB,$3B,$26,$00,$6A,$54,$29,$29 ; $3B8F
        DB      $29,$E5,$29,$29,$19,$D1,$19,$EB,$E1,$C9,$FF,$37,$00,$55,$08,$84 ; $3B9F
        DB      $2B,$4F,$3A,$F3,$4F,$3D,$C8,$FF,$37,$28,$55,$04,$84,$2D,$4F,$3D ; $3BAF
        DB      $C8,$FF,$37,$50,$55,$0C,$84,$2F,$4F,$3D,$C8,$FF,$37,$78,$55,$04 ; $3BBF
        DB      $84,$31,$4F,$C9,$CD,$F8,$2B,$19,$79,$86,$27,$77,$23,$78,$8E,$27 ; $3BCF
        DB      $77,$21,$DE,$4F,$CB,$FE,$C9,$CD,$F8,$2B,$19,$01,$08,$C4,$11,$48 ; $3BDF
        DB      $01,$DD,$21,$0D,$02,$F3,$FF,$36,$C9,$21,$29,$4F,$3A,$26,$4F,$5F ; $3BEF
        DB      $16,$00,$19,$C9,$3E,$5F,$D3,$01,$CD,$82,$2C,$FE,$F0,$3E,$04,$30 ; $3BFF
        DB      $2A,$FF,$77,$00,$47,$0F,$0F,$0F,$E6,$1F,$D6,$0A,$FE,$0D,$38,$E4 ; $3C0F
        DB      $78,$F6,$07,$D3,$01,$FF,$77,$00,$E6,$03,$4F,$47,$04,$3E,$08,$17 ; $3C1F
        DB      $10,$FD,$57,$A6,$20,$EF,$7A,$B6,$E6,$F0,$B1,$77,$E6,$0F,$FF,$5B ; $3C2F
        DB      $97,$2C,$D9,$FF,$5B,$A1,$2C,$EB,$16,$01,$F3,$3E,$04,$D3,$19,$3E ; $3C3F
        DB      $28,$D3,$0C,$0E,$08,$D9,$1A,$13,$D9,$CD,$8A,$2C,$37,$CB,$12,$0D ; $3C4F
        DB      $20,$F3,$0E,$08,$D9,$1B,$1A,$D9,$CB,$1A,$CD,$8A,$2C,$0D,$20,$F4 ; $3C5F
        DB      $CD,$82,$2C,$FE,$04,$28,$06,$21,$D3,$2C,$C3,$D9,$2E,$21,$12,$4F ; $3C6F
        DB      $CB,$EE,$C9,$21,$1F,$4F,$CD,$FB,$2B,$7E,$C9,$47,$72,$23,$72,$D5 ; $3C7F
        DB      $11,$27,$00,$19,$D1,$10,$F5,$C9,$CB,$2C,$C3,$2C,$BB,$2C,$B3,$2C ; $3C8F
        DB      $AB,$2C,$EE,$05,$86,$04,$1E,$03,$06,$02,$26,$00,$02,$03,$04,$05 ; $3C9F
        DB      $06,$07,$09,$0A,$01,$02,$03,$04,$05,$06,$07,$08,$01,$01,$02,$03 ; $3CAF
        DB      $04,$05,$06,$07,$01,$01,$02,$02,$03,$03,$04,$04,$01,$01,$01,$01 ; $3CBF
        DB      $01,$02,$02,$02,$20,$2E,$07,$D8,$2C,$01,$06,$3F,$3F,$FF,$FF,$3F ; $3CCF
        DB      $3F,$1E,$01,$18,$0A,$1E,$02,$18,$06,$1E,$03,$18,$02,$1E,$04,$3A ; $3CDF
        DB      $26,$4F,$BB,$C0,$CB,$60,$C8,$3A,$12,$4F,$CB,$67,$C0,$FD,$21,$60 ; $3CEF
        DB      $4E,$FD,$CB,$00,$66,$C0,$DD,$21,$77,$4E,$06,$08,$11,$0A,$00,$DD ; $3CFF
        DB      $CB,$00,$7E,$28,$05,$DD,$19,$10,$F6,$C9,$FD,$CB,$00,$6E,$C0,$21 ; $3D0F
        DB      $42,$4F,$CB,$CE,$FD,$7E,$0A,$F6,$80,$DD,$77,$00,$E6,$07,$FF,$5B ; $3D1F
        DB      $40,$2D,$7B,$FD,$86,$05,$DD,$77,$01,$7A,$FD,$86,$09,$DD,$77,$02 ; $3D2F
        DB      $C9,$03,$FC,$0A,$FC,$0A,$03,$0A,$0A,$03,$0A,$FD,$0A,$FC,$03,$FC ; $3D3F
        DB      $FC,$21,$77,$4E,$06,$08,$CD,$6E,$2D,$11,$0A,$00,$19,$10,$F7,$C9 ; $3D4F
        DB      $21,$7A,$4E,$06,$08,$CD,$C2,$2D,$11,$0A,$00,$19,$10,$F7,$C9,$7E ; $3D5F
        DB      $E6,$E0,$FE,$80,$C0,$E5,$7E,$E6,$07,$5F,$16,$00,$E5,$21,$B2,$2D ; $3D6F
        DB      $19,$19,$5E,$23,$56,$E1,$23,$7E,$83,$FE,$A0,$30,$22,$77,$5F,$23 ; $3D7F
        DB      $7E,$82,$FE,$08,$38,$19,$FE,$5B,$30,$15,$77,$57,$23,$E5,$CB,$66 ; $3D8F
        DB      $20,$03,$23,$23,$23,$CD,$F8,$24,$E1,$CB,$EE,$CB,$FE,$E1,$C9,$E1 ; $3D9F
        DB      $CB,$F6,$C9,$00,$FE,$02,$FE,$02,$00,$02,$02,$00,$02,$FE,$02,$FE ; $3DAF
        DB      $00,$FE,$FE,$CB,$7E,$C8,$CB,$BE,$E5,$CB,$76,$CB,$B6,$C4,$EA,$2D ; $3DBF
        DB      $E1,$CB,$6E,$C8,$7E,$EE,$70,$77,$E5,$DB,$08,$CD,$EA,$2D,$E1,$DB ; $3DCF
        DB      $08,$A7,$C8,$E5,$DD,$E1,$DD,$CB,$FD,$EE,$C9,$CB,$66,$11,$03,$00 ; $3DDF
        DB      $28,$01,$19,$23,$7E,$D3,$0C,$23,$5E,$23,$56,$EB,$36,$80,$C9,$FD ; $3DEF
        DB      $21,$77,$4E,$06,$08,$C5,$CD,$11,$2E,$C1,$11,$0A,$00,$FD,$19,$10 ; $3DFF
        DB      $F4,$C9,$FD,$46,$00,$CB,$78,$C8,$FD,$CB,$03,$7E,$C0,$CB,$70,$20 ; $3E0F
        DB      $28,$CB,$68,$C8,$FD,$7E,$01,$FE,$98,$38,$27,$21,$12,$4F,$CB,$6E ; $3E1F
        DB      $20,$17,$FD,$7E,$02,$D6,$2F,$FE,$02,$30,$0E,$CB,$EE,$21,$41,$4F ; $3E2F
        DB      $CB,$DE,$21,$D3,$2C,$F3,$CD,$D9,$2E,$FD,$36,$00,$00,$FD,$CB,$03 ; $3E3F
        DB      $FE,$C9,$CD,$FD,$21,$CD,$6E,$2E,$CD,$C5,$23,$CD,$6E,$2E,$CD,$80 ; $3E4F
        DB      $26,$CD,$6E,$2E,$CD,$24,$29,$CD,$6E,$2E,$FD,$CB,$00,$AE,$C9,$DD ; $3E5F
        DB      $CB,$00,$7E,$C8,$18,$19,$FD,$21,$77,$4E,$D9,$06,$08,$11,$0A,$00 ; $3E6F
        DB      $D9,$CD,$89,$2E,$D9,$FD,$19,$10,$F7,$C9,$FD,$CB,$00,$7E,$C8,$79 ; $3E7F
        DB      $FD,$96,$01,$84,$BD,$D0,$78,$FD,$96,$02,$82,$BB,$D0,$FD,$CB,$00 ; $3E8F
        DB      $F6,$DD,$CB,$00,$EE,$C9,$7E,$A7,$CA,$AC,$2E,$35,$C9,$23,$CB,$7E ; $3E9F
        DB      $C8,$CB,$BE,$E5,$CB,$76,$CB,$B6,$C4,$D0,$2E,$E1,$CB,$6E,$C8,$7E ; $3EAF
        DB      $EE,$70,$77,$E5,$DB,$08,$CD,$D0,$2E,$E1,$DB,$08,$A7,$C8,$CB,$DE ; $3EBF

;*******************************************************************************
; Select a descriptor and copy rows using the original stride and alternate registers.
;*******************************************************************************

COPY_PATTERN_ROWS_3ECF:
        RET
        BIT     4,(HL)
        LD      DE,$0005
        JR      Z,NATIVE_3ED8
        ADD     HL,DE

NATIVE_3ED8:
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

NATIVE_3EF3:
        EXX
        EX      AF,AF'
        LD      B,A
        EX      AF,AF'

NATIVE_3EF7:
        LD      A,(DE)
        INC     DE
        LD      (HL),A
        INC     HL
        DJNZ    NATIVE_3EF7
        LD      (HL),B
        ADD     HL,BC
        EXX
        DJNZ    NATIVE_3EF3
        RET
        DB      $3E,$01,$32,$D8,$4F,$DD,$21,$FC,$4E,$DD,$7E,$00,$47,$E6,$C0,$FE ; $3F03
        DB      $80,$C0,$78,$1F,$1F,$E6,$03,$FF,$5D,$A6,$2F,$47,$FD,$21,$60,$4E ; $3F13
        DB      $DD,$7E,$03,$FD,$96,$05,$1E,$00,$30,$07,$80,$38,$04,$CB,$C3,$ED ; $3F23
        DB      $44,$57,$FE,$16,$30,$02,$CB,$D3,$DD,$7E,$04,$FD,$96,$09,$30,$07 ; $3F33
        DB      $80,$38,$04,$CB,$CB,$ED,$44,$FE,$16,$30,$02,$CB,$DB,$08,$0E,$80 ; $3F43
        DB      $7B,$E6,$0C,$FE,$0C,$20,$02,$CB,$E9,$08,$CB,$38,$BA,$38,$1F,$CB ; $3F53
        DB      $E1,$DD,$7E,$04,$CB,$4B,$28,$06,$80,$80,$C6,$02,$18,$08,$D6,$0A ; $3F63
        DB      $CB,$69,$28,$02,$D6,$08,$57,$DD,$7E,$03,$80,$5F,$18,$1B,$DD,$7E ; $3F73
        DB      $03,$CB,$43,$28,$06,$80,$80,$C6,$06,$18,$08,$D6,$0E,$CB,$69,$28 ; $3F83
        DB      $02,$D6,$08,$5F,$DD,$7E,$04,$80,$57,$21,$0D,$4F,$E5,$CD,$F8,$24 ; $3F93
        DB      $E1,$71,$C9,$02,$04,$06,$08,$7E,$E6,$07,$CA,$B1,$2F,$34,$CB,$5E ; $3FA3
        DB      $CB,$9E,$20,$15,$CB,$7E,$C8,$7E,$EE,$81,$77,$DB,$08,$E5,$CD,$CC ; $3FB3
        DB      $2F,$E1,$DB,$08,$A7,$C8,$CB,$F6,$C9,$CB,$66,$28,$15,$11,$0E,$30 ; $3FC3
        DB      $CB,$6E,$3E,$08,$28,$02,$3E,$10,$D9,$47,$D9,$0E,$27,$3E,$01,$C3 ; $3FD3
        DB      $F8,$2F,$11,$06,$30,$CB,$6E,$0E,$26,$3E,$02,$28,$04,$0E,$24,$3E ; $3FE3
        DB      $04,$D9,$06,$02,$D9,$08,$23,$7E,$D3,$0C,$23,$7E,$23 ; $3FF3
